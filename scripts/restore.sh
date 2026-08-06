#!/usr/bin/env bash
# Restore this skill backup onto a fresh machine.
# Run from anywhere; paths below are absolute to $HOME.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CLAUDE_DIR="$HOME/.claude"

echo "Restoring Claude Code skill setup from $REPO_DIR into $CLAUDE_DIR"

mkdir -p "$CLAUDE_DIR"

# 1. Skills — copy every skill folder (real files, not symlinks)
mkdir -p "$CLAUDE_DIR/skills"
cp -rf "$REPO_DIR/skills/." "$CLAUDE_DIR/skills/"
echo "  - skills/ restored ($(ls "$REPO_DIR/skills" | wc -l) skills)"

# 2. Superpowers hook framework (drives the SessionStart skill-priming hook)
mkdir -p "$CLAUDE_DIR/superpowers"
cp -rf "$REPO_DIR/config/superpowers/." "$CLAUDE_DIR/superpowers/"
echo "  - superpowers/ hook framework restored"

# 3. CLAUDE.md — back up any existing one first, don't silently clobber
if [ -f "$CLAUDE_DIR/CLAUDE.md" ] && ! diff -q "$CLAUDE_DIR/CLAUDE.md" "$REPO_DIR/config/CLAUDE.md" >/dev/null 2>&1; then
  cp "$CLAUDE_DIR/CLAUDE.md" "$CLAUDE_DIR/CLAUDE.md.bak-$(date +%Y%m%d%H%M%S)"
  echo "  - existing CLAUDE.md differed, backed up before overwrite"
fi
cp "$REPO_DIR/config/CLAUDE.md" "$CLAUDE_DIR/CLAUDE.md"
echo "  - CLAUDE.md restored"

# 4. settings.json — same caution, this may contain machine-specific hook paths
if [ -f "$CLAUDE_DIR/settings.json" ] && ! diff -q "$CLAUDE_DIR/settings.json" "$REPO_DIR/config/settings.json" >/dev/null 2>&1; then
  cp "$CLAUDE_DIR/settings.json" "$CLAUDE_DIR/settings.json.bak-$(date +%Y%m%d%H%M%S)"
  echo "  - existing settings.json differed, backed up before overwrite"
fi
cp "$REPO_DIR/config/settings.json" "$CLAUDE_DIR/settings.json"
echo "  - settings.json restored (check hook command paths match this machine's username)"

echo ""
echo "Done. Optional next step — re-sync the 8 registry-sourced skills via the skills.sh CLI"
echo "so they stay update-able (see manifest/skill-lock.json for exact sources):"
echo ""
echo "  npx skills add anthropics/skills@frontend-design -g -y"
echo "  npx skills add anthropics/skills@brand-guidelines -g -y"
echo "  npx skills add shadcn/ui@shadcn -g -y"
echo "  npx skills add github/awesome-copilot@excalidraw-diagram-generator -g -y"
echo "  npx skills add github/awesome-copilot@gsap-framer-scroll-animation -g -y"
echo "  npx skills add upstash/context7@find-docs -g -y"
echo "  npx skills add dietrichgebert/ponytail@ponytail -g -y"
echo ""
echo "External tools (install separately):"
echo "  npm install -g codeburn"
echo "  npx @anthropic/claude-mem install"
echo "  pip install \"headroom-ai[all]\" && headroom mcp install"
echo ""
echo "Official Anthropic plugin (install from a fresh terminal):"
echo "  claude plugin marketplace add anthropics/claude-plugins-official"
echo "  # then inside Claude Code: /plugin install claude-code-setup"
