#!/usr/bin/env bash
# ============================================================================
#  ai-skills — Universal Setup
#  One command installs every bundled skill into EVERY AI coding tool on this machine:
#  Claude Code, Codex CLI, Kimi Code, OpenCode — plus the universal
#  ~/.agents/ directory so any future SKILL.md-compatible tool picks them up.
#
#  Works on: macOS, Linux, Windows (Git Bash / WSL / MSYS2)
#
#  Usage:
#    git clone https://github.com/cyalcala/ai-skills.git && cd ai-skills && bash setup.sh
#
#  Flags:
#    --skills-only    Skip external tools (codeburn, claude-mem, headroom)
#    --no-registry    Skip npx skills add (keep skills as static copies)
#    --force          Overwrite existing config without backup
#    --with-omniroute Also install the OmniRoute AI gateway (~1GB) and wire it
#                     into OpenCode as an additive, localhost-only provider
#    --quiet          Minimal output
# ============================================================================
set -euo pipefail

# --- Parse flags -----------------------------------------------------------
SKILLS_ONLY=false
NO_REGISTRY=false
FORCE=false
QUIET=false
WITH_OMNIROUTE=false
for arg in "$@"; do
  case "$arg" in
    --skills-only)    SKILLS_ONLY=true ;;
    --no-registry)    NO_REGISTRY=true ;;
    --force)          FORCE=true ;;
    --quiet)          QUIET=true ;;
    --with-omniroute) WITH_OMNIROUTE=true ;;
    --help|-h)
      sed -n '2,18p' "$0" | sed 's/^# \?//'
      exit 0 ;;
  esac
done

# --- Helpers ---------------------------------------------------------------
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[0;33m'
CYAN='\033[0;36m'; BOLD='\033[1m'; NC='\033[0m'

ok()   { echo -e "  ${GREEN}[ok]${NC} $1"; }
warn() { echo -e "  ${YELLOW}[!!]${NC} $1"; }
fail() { echo -e "  ${RED}[FAIL]${NC} $1"; }
info() { $QUIET || echo -e "  ${CYAN}...${NC} $1"; }
hr()   { $QUIET || echo ""; }

REPORT_OK=()
REPORT_WARN=()
REPORT_FAIL=()
track_ok()   { REPORT_OK+=("$1"); }
track_warn() { REPORT_WARN+=("$1"); }
track_fail() { REPORT_FAIL+=("$1"); }

# --- Locate repo -------------------------------------------------------------
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="$HOME/.claude"
AGENTS_DIR="$HOME/.agents"
CODEX_DIR="${CODEX_HOME:-$HOME/.codex}"
KIMI_DIR="${KIMI_CODE_HOME:-$HOME/.kimi-code}"
OPENCODE_DIR="$HOME/.config/opencode"

# --- Detect platform -------------------------------------------------------
OS="unknown"
case "$(uname -s)" in
  Darwin*)  OS="macos" ;;
  Linux*)   OS="linux" ;;
  MINGW*|MSYS*|CYGWIN*) OS="windows" ;;
esac
if [ "$OS" = "linux" ] && grep -qi microsoft /proc/version 2>/dev/null; then
  OS="wsl"
fi

echo -e "${BOLD}ai-skills setup${NC}"
echo -e "Platform: ${CYAN}$OS${NC} | Source: ${CYAN}$REPO_DIR${NC}"
hr

# --- Detect which AI tools are installed ------------------------------------
# Check both the CLI binary on PATH AND for an existing config dir with real
# content — a tool can be installed/used without its binary being on THIS
# shell's PATH (e.g. invoked via npx, a different shell profile, etc.)
echo -e "${BOLD}Detecting AI coding tools${NC}"

HAS_CODEX=false; HAS_KIMI=false; HAS_OPENCODE=false
command -v codex >/dev/null 2>&1 && HAS_CODEX=true
{ [ -f "$CODEX_DIR/config.toml" ] || [ -f "$CODEX_DIR/auth.json" ]; } && HAS_CODEX=true

command -v kimi >/dev/null 2>&1 && HAS_KIMI=true
{ [ -f "$KIMI_DIR/tui.toml" ] || [ -f "$KIMI_DIR/mcp.json" ] || [ -f "$KIMI_DIR/config.toml" ]; } && HAS_KIMI=true

command -v opencode >/dev/null 2>&1 && HAS_OPENCODE=true
{ [ -f "$OPENCODE_DIR/opencode.json" ] || [ -f "$OPENCODE_DIR/opencode.jsonc" ]; } && HAS_OPENCODE=true

ok "Claude Code — target: $CLAUDE_DIR/skills/"
$HAS_CODEX     && ok "Codex CLI (detected)    — target: $CODEX_DIR/skills/" \
               || info "Codex CLI (not detected) — pre-staging: $CODEX_DIR/skills/"
$HAS_KIMI      && ok "Kimi Code (detected)     — target: $KIMI_DIR/skills/" \
               || info "Kimi Code (not detected) — pre-staging: $KIMI_DIR/skills/"
$HAS_OPENCODE  && ok "OpenCode (detected)      — target: $OPENCODE_DIR/skills/" \
               || info "OpenCode (not detected) — pre-staging: $OPENCODE_DIR/skills/"
info "Universal fallback (any SKILL.md tool) — target: $AGENTS_DIR/skills/"
hr

# --- Check prerequisites ---------------------------------------------------
echo -e "${BOLD}Checking prerequisites${NC}"

HAS_NODE=false; HAS_NPM=false; HAS_NPX=false; HAS_PIP=false; HAS_PYTHON=false

command -v node  >/dev/null 2>&1 && HAS_NODE=true
command -v npm   >/dev/null 2>&1 && HAS_NPM=true
command -v npx   >/dev/null 2>&1 && HAS_NPX=true
command -v pip   >/dev/null 2>&1 && HAS_PIP=true  || command -v pip3 >/dev/null 2>&1 && HAS_PIP=true
command -v python >/dev/null 2>&1 && HAS_PYTHON=true || command -v python3 >/dev/null 2>&1 && HAS_PYTHON=true

$HAS_NODE && ok "node $(node --version)" || warn "node not found (needed for skills registry + codeburn)"
$HAS_NPM  && ok "npm $(npm --version 2>/dev/null)"  || warn "npm not found"
$HAS_PIP  && ok "pip found"  || warn "pip not found (needed for headroom)"
hr

# --- Shared helper: copy skill folders into a target dir --------------------
install_skills_to() {
  local target="$1" label="$2"
  mkdir -p "$target"
  # Remove symlinks first (registry-installed skills are symlinks) so cp
  # doesn't fail trying to overwrite a symlink-to-dir with a real dir.
  # Preserve the reserved 'synced' folder (used by Claude Code for synced skills).
  find "$target" -maxdepth 1 -type l ! -name "synced" -exec rm {} \; 2>/dev/null || true
  # Copy each skill directory individually, skipping the reserved 'synced' name
  for skill_dir in "$REPO_DIR/skills"/*/; do
    local skill_name
    skill_name="$(basename "$skill_dir")"
    [ "$skill_name" = "synced" ] && continue
    cp -rf "$skill_dir" "$target/$skill_name"
  done
  ok "$label ($target)"
}

backup_if_different() {
  local target="$1" source="$2" label="$3"
  if [ -f "$target" ] && ! $FORCE; then
    if ! diff -q "$target" "$source" >/dev/null 2>&1; then
      local bak="$target.bak-$(date +%Y%m%d%H%M%S)"
      cp "$target" "$bak"
      info "Existing $label backed up to $(basename "$bak")"
    fi
  fi
  mkdir -p "$(dirname "$target")"
  cp "$source" "$target"
  ok "$label"
}

# --- OmniRoute installer (opt-in via --with-omniroute) ----------------------
# Encodes the lessons from a painful first install: check disk BEFORE starting,
# serialize npm fetches (the real failure was parallel fetches getting reset),
# verify the linked binary rather than trusting npm's exit code, bind the server
# to loopback, and wire OpenCode by writing the provider block directly (the
# bundled `omniroute setup-opencode` is broken in 3.8.x with an @/shared error).
install_omniroute() {
  echo -e "${BOLD}Optional  Installing OmniRoute (local AI gateway)${NC}"

  if ! $HAS_NPM; then
    warn "npm required for OmniRoute — skipping"
    track_warn "OmniRoute: npm not available"; return 0
  fi

  # Disk guard: OmniRoute pulls ~1GB and needs temp headroom to extract/build.
  local free_gb
  free_gb=$(df -Pk "$HOME" 2>/dev/null | awk 'NR==2{printf "%d", $4/1024/1024}')
  if [ -n "$free_gb" ] && [ "$free_gb" -lt 6 ]; then
    warn "Only ${free_gb}GB free — OmniRoute needs ~3GB plus headroom. Free space and re-run."
    track_warn "OmniRoute: skipped, low disk (${free_gb}GB free, want >=6GB)"; return 0
  fi
  [ -n "$free_gb" ] && info "Disk: ${free_gb}GB free — OK"
  info "OmniRoute recommends Node >=22.22.2 or >=24; it runs on older with a warning."

  # Resilient install: ONE connection at a time avoids the ECONNRESET resets
  # that killed parallel fetches. npm caches each success, so re-runs resume.
  info "Installing omniroute (single-connection fetch; can take ~10 min)..."
  local i
  for i in 1 2 3; do
    npm install -g omniroute --omit=optional --legacy-peer-deps --no-audit --no-fund \
      --prefer-offline --maxsockets=1 --fetch-retries=6 --fetch-timeout=1200000 >/dev/null 2>&1 || true
    if command -v omniroute >/dev/null 2>&1 || npm ls -g omniroute >/dev/null 2>&1; then break; fi
    info "attempt $i incomplete — npm cache persists, retrying..."
  done
  if ! { command -v omniroute >/dev/null 2>&1 || npm ls -g omniroute >/dev/null 2>&1; }; then
    fail "OmniRoute install did not complete (network). Re-run 'setup.sh --with-omniroute' to resume."
    track_fail "OmniRoute: install failed (network)"; return 0
  fi
  ok "omniroute installed"

  # Harden: bind to loopback only. Default is 0.0.0.0 — an unauthenticated
  # gateway exposed to the whole LAN. Not needed for a same-machine setup.
  mkdir -p "$HOME/.omniroute"; touch "$HOME/.omniroute/.env"
  if ! grep -q "OMNIROUTE_SERVER_HOST" "$HOME/.omniroute/.env" 2>/dev/null; then
    printf '\n# Bind to localhost only (added by ai-skills setup)\nOMNIROUTE_SERVER_HOST=127.0.0.1\n' >> "$HOME/.omniroute/.env"
    ok "Server bound to localhost only (not LAN-exposed)"
  fi

  # Wire OpenCode additively via a direct JSON merge (backs up first).
  local PY=""
  command -v python  >/dev/null 2>&1 && PY=python
  [ -z "$PY" ] && command -v python3 >/dev/null 2>&1 && PY=python3
  if [ -n "$PY" ]; then
    local oc_cfg="$OPENCODE_DIR/opencode.jsonc"
    mkdir -p "$OPENCODE_DIR"
    [ -f "$oc_cfg" ] || printf '{\n  "$schema": "https://opencode.ai/config.json"\n}\n' > "$oc_cfg"
    local oc_arg="$oc_cfg"
    [ "$OS" = "windows" ] && oc_arg="$(cygpath -w "$oc_cfg" 2>/dev/null || echo "$oc_cfg")"
    if "$PY" - "$oc_arg" <<'PYEOF'
import json, sys, os, io, datetime
p = sys.argv[1]
try:
    raw = io.open(p, encoding='utf-8').read()
    kept = [l for l in raw.splitlines() if not l.lstrip().startswith('//')]
    data = json.loads('\n'.join(kept)) if kept else {}
except Exception:
    raw = ''
    data = {}
data.setdefault('provider', {})['omniroute'] = {
    "npm": "@ai-sdk/openai-compatible",
    "name": "OmniRoute (local)",
    "options": {"baseURL": "http://localhost:20128/v1", "apiKey": "omniroute-local"},
    "models": {
        "auto/best-coding":    {"name": "OmniRoute - Best Coding"},
        "auto/best-reasoning": {"name": "OmniRoute - Best Reasoning"},
        "auto/best-fast":      {"name": "OmniRoute - Best Fast"},
        "auto/best-chat":      {"name": "OmniRoute - Best Chat"},
        "auto/cheap":          {"name": "OmniRoute - Cheapest"},
        "auto/best-free":      {"name": "OmniRoute - Best Free"},
        "ddgw/gpt-4o-mini":    {"name": "OmniRoute - GPT-4o-mini (free)"},
        "ddgw/claude-3-5-haiku-20241022": {"name": "OmniRoute - Claude 3.5 Haiku (free)"},
    },
}
if raw:
    try:
        io.open(p + '.bak-' + datetime.datetime.now().strftime('%Y%m%d%H%M%S'), 'w', encoding='utf-8').write(raw)
    except Exception:
        pass
io.open(p, 'w', encoding='utf-8').write(json.dumps(data, indent=2) + '\n')
PYEOF
    then ok "OpenCode wired (additive 'omniroute' provider, backed up)"
    else warn "OpenCode auto-wiring skipped (couldn't parse opencode.jsonc) — see README for the block"
    fi
  else
    warn "python not found — skipping OpenCode auto-wiring (see README for the manual block)"
  fi

  track_ok "OmniRoute: installed, localhost-bound, wired into OpenCode"
  info "Start it:   omniroute serve --daemon      Dashboard: http://localhost:20128"
  info "Add a key:  omniroute setup --add-provider --provider openai --api-key <KEY>"
  info "Free now:   the ddgw/* models work with no provider key."
}

# --- 1. Install skills everywhere -------------------------------------------
SKILL_COUNT=$(ls -d "$REPO_DIR/skills"/*/ 2>/dev/null | wc -l | tr -d ' ')
echo -e "${BOLD}1/6  Installing $SKILL_COUNT skills to every AI tool${NC}"

install_skills_to "$CLAUDE_DIR/skills"    "Claude Code"
install_skills_to "$CODEX_DIR/skills"     "Codex CLI"
install_skills_to "$KIMI_DIR/skills"      "Kimi Code"
install_skills_to "$OPENCODE_DIR/skills"  "OpenCode"
install_skills_to "$AGENTS_DIR/skills"    "Universal (~/.agents/skills)"

track_ok "Skills: $SKILL_COUNT skills installed to 4 tools + universal fallback"
hr

# --- 2. Install global instructions everywhere ------------------------------
echo -e "${BOLD}2/6  Installing global instructions${NC}"

# Claude Code gets its own CLAUDE.md (may contain Claude-specific paths)
backup_if_different "$CLAUDE_DIR/CLAUDE.md" "$REPO_DIR/config/CLAUDE.md" "CLAUDE.md (Claude Code)"

# Everyone else gets the tool-agnostic AGENTS.md (same content, generic paths)
backup_if_different "$CODEX_DIR/AGENTS.md"      "$REPO_DIR/config/AGENTS.md" "AGENTS.md (Codex CLI)"
backup_if_different "$KIMI_DIR/AGENTS.md"       "$REPO_DIR/config/AGENTS.md" "AGENTS.md (Kimi Code)"
backup_if_different "$OPENCODE_DIR/AGENTS.md"   "$REPO_DIR/config/AGENTS.md" "AGENTS.md (OpenCode)"
backup_if_different "$AGENTS_DIR/AGENTS.md"     "$REPO_DIR/config/AGENTS.md" "AGENTS.md (universal)"

track_ok "Instructions: CLAUDE.md + AGENTS.md installed to all tools"
hr

# --- 3. Claude-specific config (hooks, settings) -----------------------------
echo -e "${BOLD}3/6  Setting up Claude Code hooks${NC}"
info "Hooks/settings.json are a Claude Code-specific mechanism — no cross-tool"
info "equivalent exists yet, so this step only applies to Claude Code."

mkdir -p "$CLAUDE_DIR/superpowers"
cp -rf "$REPO_DIR/config/superpowers/." "$CLAUDE_DIR/superpowers/"
ok "Superpowers hook framework"

SETTINGS_SOURCE="$REPO_DIR/config/settings.json"
SETTINGS_TMP=$(mktemp)

if $HAS_PYTHON || command -v python3 >/dev/null 2>&1; then
  PYTHON_CMD="python"
  command -v python >/dev/null 2>&1 || PYTHON_CMD="python3"

  # Convert Git Bash /c/... paths to C:/... for Python on Windows
  PY_SRC="$SETTINGS_SOURCE"
  PY_TMP="$SETTINGS_TMP"
  if [ "$OS" = "windows" ]; then
    PY_SRC="$(cygpath -w "$SETTINGS_SOURCE" 2>/dev/null || echo "$SETTINGS_SOURCE")"
    PY_TMP="$(cygpath -w "$SETTINGS_TMP" 2>/dev/null || echo "$SETTINGS_TMP")"
  fi

  $PYTHON_CMD -c "
import json, os
home = os.path.expanduser('~').replace(chr(92), '/')
src = r'''$PY_SRC'''
tmp = r'''$PY_TMP'''
with open(src) as f:
    data = json.load(f)
hooks = data.get('hooks', {})
for event, matchers in hooks.items():
    for matcher in matchers:
        for hook in matcher.get('hooks', []):
            cmd = hook.get('command', '')
            if '.claude/superpowers/' in cmd:
                hook['command'] = 'node \"' + home + '/.claude/superpowers/session-start-hook.mjs\"'
with open(tmp, 'w') as f:
    json.dump(data, f, indent=2)
    f.write(chr(10))
" 2>/dev/null && {
    backup_if_different "$CLAUDE_DIR/settings.json" "$SETTINGS_TMP" "settings.json (hook paths patched for this machine)"
  } || {
    backup_if_different "$CLAUDE_DIR/settings.json" "$SETTINGS_SOURCE" "settings.json (unpatched — check hook paths manually)"
    track_warn "Hook paths in settings.json may need manual adjustment"
  }
else
  backup_if_different "$CLAUDE_DIR/settings.json" "$SETTINGS_SOURCE" "settings.json (no python — hook paths unpatched)"
  track_warn "Hook paths in settings.json may need manual adjustment"
fi
rm -f "$SETTINGS_TMP"

track_ok "Claude Code: hooks + settings.json configured"
hr

# --- 4. Registry skills (makes them update-able, across ALL 4 tools) --------
echo -e "${BOLD}4/6  Syncing registry skills to all tools${NC}"

REGISTRY_SKILLS=(
  "anthropics/skills@frontend-design"
  "anthropics/skills@brand-guidelines"
  "shadcn/ui@shadcn"
  "github/awesome-copilot@excalidraw-diagram-generator"
  "github/awesome-copilot@gsap-framer-scroll-animation"
  "upstash/context7@find-docs"
  "dietrichgebert/ponytail@ponytail"
  "blader/humanizer@humanizer"
)

if $NO_REGISTRY; then
  info "Skipped (--no-registry). Skills work as static copies."
  track_warn "Registry skills: static copies only (won't auto-update)"
elif ! $HAS_NPX; then
  warn "npx not found — skipping registry sync. Skills work as static copies."
  track_warn "Registry skills: npx not available, static copies only"
else
  REG_OK=0; REG_FAIL=0
  for skill in "${REGISTRY_SKILLS[@]}"; do
    short="${skill##*@}"
    info "Syncing $short to claude-code, codex, kimi-code-cli, opencode..."
    if npx skills add "$skill" --agent claude-code codex kimi-code-cli opencode -g -y >/dev/null 2>&1; then
      ((REG_OK++))
    else
      ((REG_FAIL++))
      warn "$short failed (static copy from step 1 still works)"
    fi
  done
  ok "$REG_OK/${#REGISTRY_SKILLS[@]} registry skills synced across all tools"
  [ $REG_FAIL -gt 0 ] && track_warn "Registry: $REG_FAIL skills failed to sync (static copies work)"
  track_ok "Registry: $REG_OK skills synced for auto-updates on all 4 tools"
fi
hr

# --- 5. External tools ------------------------------------------------------
echo -e "${BOLD}5/6  Installing external tools${NC}"

if $SKILLS_ONLY; then
  info "Skipped (--skills-only)"
  track_warn "External tools: skipped by flag"
else
  # Codeburn
  if $HAS_NPM; then
    info "Installing codeburn (token analytics)..."
    if npm install -g codeburn >/dev/null 2>&1; then
      CODEBURN_VER=$(npx codeburn --version 2>/dev/null || echo "?")
      ok "codeburn v$CODEBURN_VER"
      track_ok "Codeburn: v$CODEBURN_VER"
    else
      fail "codeburn install failed"
      track_fail "Codeburn: npm install failed"
    fi
  else
    warn "npm not found — skipping codeburn"
    track_warn "Codeburn: npm not available"
  fi

  # Claude-mem
  if $HAS_NPX; then
    info "Installing claude-mem (background memory)..."
    if npx @anthropic/claude-mem install </dev/null >/dev/null 2>&1; then
      ok "claude-mem installed"
      track_ok "Claude-mem: installed (run 'npx claude-mem start' to activate)"
    else
      warn "claude-mem install had issues (may still work)"
      track_warn "Claude-mem: install had warnings — try 'npx claude-mem start'"
    fi
  else
    warn "npx not found — skipping claude-mem"
    track_warn "Claude-mem: npx not available"
  fi

  # Headroom
  if $HAS_PIP; then
    PIP_CMD="pip"
    command -v pip >/dev/null 2>&1 || PIP_CMD="pip3"
    info "Installing headroom (context compression)..."
    if $PIP_CMD install --user "headroom-ai[all]" >/dev/null 2>&1; then
      ok "headroom installed"
      track_ok "Headroom: installed"

      # Try MCP registration (fails gracefully inside Claude Code)
      if [ -z "${CLAUDECODE:-}" ]; then
        info "Registering headroom MCP server..."
        if command -v headroom >/dev/null 2>&1 && headroom mcp install >/dev/null 2>&1; then
          ok "headroom MCP registered"
          track_ok "Headroom MCP: registered"
        else
          track_warn "Headroom MCP: run 'headroom mcp install' manually"
        fi
      else
        track_warn "Headroom MCP: run 'headroom mcp install' from a fresh terminal (can't register inside Claude Code)"
      fi
    else
      fail "headroom install failed"
      track_fail "Headroom: pip install failed"
    fi
  else
    warn "pip not found — skipping headroom"
    track_warn "Headroom: pip/python not available"
  fi
fi
hr

# --- Optional: OmniRoute AI gateway (only with --with-omniroute) ------------
if $WITH_OMNIROUTE; then
  install_omniroute
  hr
fi

# --- 6. Verify --------------------------------------------------------------
echo -e "${BOLD}6/6  Verifying installation${NC}"

check_skills_dir() {
  local dir="$1" label="$2"
  local count extra
  count=$(ls -d "$dir"/*/ 2>/dev/null | wc -l | tr -d ' ')
  if [ "$count" -gt 0 ]; then
    extra=$((count - SKILL_COUNT))
    if [ "$extra" -gt 0 ]; then
      ok "$label: $count skills ($SKILL_COUNT from ai-skills + $extra pre-existing, preserved)"
    else
      ok "$label: $count skills"
    fi
  else
    fail "$label: no skills found"
  fi
}

check_skills_dir "$CLAUDE_DIR/skills"   "Claude Code"
check_skills_dir "$CODEX_DIR/skills"    "Codex CLI"
check_skills_dir "$KIMI_DIR/skills"     "Kimi Code"
check_skills_dir "$OPENCODE_DIR/skills" "OpenCode"
check_skills_dir "$AGENTS_DIR/skills"   "Universal"

[ -f "$CLAUDE_DIR/CLAUDE.md" ]     && ok "CLAUDE.md present"      || fail "CLAUDE.md missing"
[ -f "$CLAUDE_DIR/settings.json" ] && ok "settings.json present"  || fail "settings.json missing"
[ -d "$CLAUDE_DIR/superpowers" ]   && ok "superpowers/ present"   || fail "superpowers/ missing"

hr

# --- Status report ----------------------------------------------------------
echo -e "${BOLD}========================================${NC}"
echo -e "${BOLD}  Setup Complete${NC}"
echo -e "${BOLD}========================================${NC}"
echo ""

if [ ${#REPORT_OK[@]} -gt 0 ]; then
  echo -e "${GREEN}Ready:${NC}"
  for item in "${REPORT_OK[@]}"; do echo -e "  ${GREEN}+${NC} $item"; done
  echo ""
fi

if [ ${#REPORT_WARN[@]} -gt 0 ]; then
  echo -e "${YELLOW}Needs attention:${NC}"
  for item in "${REPORT_WARN[@]}"; do echo -e "  ${YELLOW}!${NC} $item"; done
  echo ""
fi

if [ ${#REPORT_FAIL[@]} -gt 0 ]; then
  echo -e "${RED}Failed:${NC}"
  for item in "${REPORT_FAIL[@]}"; do echo -e "  ${RED}x${NC} $item"; done
  echo ""
fi

echo -e "$SKILL_COUNT skills are now live in Claude Code, Codex CLI, Kimi Code, and OpenCode."
echo -e "Tools not yet installed on this machine are pre-staged — skills will be"
echo -e "there the moment you install them. Re-run this script anytime to resync."
echo ""
echo -e "Full catalog: ${CYAN}https://github.com/cyalcala/ai-skills/blob/main/CATALOG.md${NC}"
echo ""
