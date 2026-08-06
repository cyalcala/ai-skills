#!/usr/bin/env bash
# ============================================================================
#  ai-skills — Universal Setup
#  One command to install 89 Claude Code skills + external tools on any machine.
#  Works on: macOS, Linux, Windows (Git Bash / WSL / MSYS2)
#
#  Usage:
#    git clone https://github.com/cyalcala/ai-skills.git && cd ai-skills && bash setup.sh
#
#  Flags:
#    --skills-only    Skip external tools (codeburn, claude-mem, headroom)
#    --no-registry    Skip npx skills add (keep skills as static copies)
#    --force          Overwrite existing config without backup
#    --quiet          Minimal output
# ============================================================================
set -euo pipefail

# --- Parse flags -----------------------------------------------------------
SKILLS_ONLY=false
NO_REGISTRY=false
FORCE=false
QUIET=false
for arg in "$@"; do
  case "$arg" in
    --skills-only) SKILLS_ONLY=true ;;
    --no-registry) NO_REGISTRY=true ;;
    --force)       FORCE=true ;;
    --quiet)       QUIET=true ;;
    --help|-h)
      sed -n '2,12p' "$0" | sed 's/^# \?//'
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

# --- Locate repo -----------------------------------------------------------
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="$HOME/.claude"

# --- Detect platform -------------------------------------------------------
OS="unknown"
case "$(uname -s)" in
  Darwin*)  OS="macos" ;;
  Linux*)   OS="linux" ;;
  MINGW*|MSYS*|CYGWIN*) OS="windows" ;;
esac

# WSL detection
if [ "$OS" = "linux" ] && grep -qi microsoft /proc/version 2>/dev/null; then
  OS="wsl"
fi

echo -e "${BOLD}ai-skills setup${NC}"
echo -e "Platform: ${CYAN}$OS${NC} | Source: ${CYAN}$REPO_DIR${NC}"
echo -e "Target:   ${CYAN}$CLAUDE_DIR${NC}"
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

# --- 1. Install skills ------------------------------------------------------
echo -e "${BOLD}1/5  Installing 89 skills${NC}"
mkdir -p "$CLAUDE_DIR/skills"

SKILL_COUNT=$(ls -d "$REPO_DIR/skills"/*/ 2>/dev/null | wc -l | tr -d ' ')

# Remove symlinks first (registry-installed skills are symlinks to ~/.agents/)
# so cp doesn't fail trying to overwrite a symlink-to-dir with a real dir
find "$CLAUDE_DIR/skills" -maxdepth 1 -type l -exec rm {} \; 2>/dev/null || true

cp -rf "$REPO_DIR/skills/." "$CLAUDE_DIR/skills/"
ok "$SKILL_COUNT skills copied to $CLAUDE_DIR/skills/"
track_ok "Skills: $SKILL_COUNT installed"
hr

# --- 2. Install config ------------------------------------------------------
echo -e "${BOLD}2/5  Setting up config${NC}"

mkdir -p "$CLAUDE_DIR/superpowers"
cp -rf "$REPO_DIR/config/superpowers/." "$CLAUDE_DIR/superpowers/"
ok "Superpowers hook framework"

# CLAUDE.md — backup if different
backup_if_different() {
  local target="$1" source="$2" label="$3"
  if [ -f "$target" ] && ! $FORCE; then
    if ! diff -q "$target" "$source" >/dev/null 2>&1; then
      local bak="$target.bak-$(date +%Y%m%d%H%M%S)"
      cp "$target" "$bak"
      info "Existing $label backed up to $(basename "$bak")"
    fi
  fi
  cp "$source" "$target"
  ok "$label"
}

backup_if_different "$CLAUDE_DIR/CLAUDE.md" "$REPO_DIR/config/CLAUDE.md" "CLAUDE.md"

# settings.json — patch the hook path for this machine's home directory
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

track_ok "Config: CLAUDE.md + settings.json + superpowers hook"
hr

# --- 3. Registry skills (makes them update-able via npx skills) -------------
echo -e "${BOLD}3/5  Syncing registry skills${NC}"

REGISTRY_SKILLS=(
  "anthropics/skills@frontend-design"
  "anthropics/skills@brand-guidelines"
  "shadcn/ui@shadcn"
  "github/awesome-copilot@excalidraw-diagram-generator"
  "github/awesome-copilot@gsap-framer-scroll-animation"
  "upstash/context7@find-docs"
  "dietrichgebert/ponytail@ponytail"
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
    info "Syncing $short..."
    if npx skills add "$skill" -g -y >/dev/null 2>&1; then
      ((REG_OK++))
    else
      ((REG_FAIL++))
      warn "$short failed (static copy still works)"
    fi
  done
  ok "$REG_OK/${#REGISTRY_SKILLS[@]} registry skills synced"
  [ $REG_FAIL -gt 0 ] && track_warn "Registry: $REG_FAIL skills failed to sync (static copies work)"
  track_ok "Registry: $REG_OK skills synced for auto-updates"
fi
hr

# --- 4. External tools ------------------------------------------------------
echo -e "${BOLD}4/5  Installing external tools${NC}"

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

# --- 5. Verify --------------------------------------------------------------
echo -e "${BOLD}5/5  Verifying installation${NC}"

INSTALLED_COUNT=$(ls -d "$CLAUDE_DIR/skills"/*/ 2>/dev/null | wc -l | tr -d ' ')
ok "$INSTALLED_COUNT skills in $CLAUDE_DIR/skills/"

[ -f "$CLAUDE_DIR/CLAUDE.md" ]      && ok "CLAUDE.md present"      || fail "CLAUDE.md missing"
[ -f "$CLAUDE_DIR/settings.json" ]   && ok "settings.json present"  || fail "settings.json missing"
[ -d "$CLAUDE_DIR/superpowers" ]     && ok "superpowers/ present"   || fail "superpowers/ missing"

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

echo -e "Open Claude Code in any project to start using your skills."
echo -e "Full catalog: ${CYAN}https://github.com/cyalcala/ai-skills/blob/main/CATALOG.md${NC}"
echo ""
