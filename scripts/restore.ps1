# Restore this skill backup onto a fresh Windows machine.
# Run from anywhere; paths are resolved relative to this script and $HOME.
$ErrorActionPreference = "Stop"

$RepoDir = Split-Path -Parent $PSScriptRoot
$ClaudeDir = Join-Path $HOME ".claude"

Write-Host "Restoring Claude Code skill setup from $RepoDir into $ClaudeDir"

New-Item -ItemType Directory -Force -Path $ClaudeDir | Out-Null

# 1. Skills
$SkillsDir = Join-Path $ClaudeDir "skills"
New-Item -ItemType Directory -Force -Path $SkillsDir | Out-Null
Copy-Item -Path (Join-Path $RepoDir "skills\*") -Destination $SkillsDir -Recurse -Force
$count = (Get-ChildItem (Join-Path $RepoDir "skills") -Directory).Count
Write-Host "  - skills\ restored ($count skills)"

# 2. Superpowers hook framework
$SuperpowersDir = Join-Path $ClaudeDir "superpowers"
New-Item -ItemType Directory -Force -Path $SuperpowersDir | Out-Null
Copy-Item -Path (Join-Path $RepoDir "config\superpowers\*") -Destination $SuperpowersDir -Recurse -Force
Write-Host "  - superpowers\ hook framework restored"

# 3. CLAUDE.md
$ClaudeMd = Join-Path $ClaudeDir "CLAUDE.md"
if (Test-Path $ClaudeMd) {
    $existing = Get-Content $ClaudeMd -Raw
    $incoming = Get-Content (Join-Path $RepoDir "config\CLAUDE.md") -Raw
    if ($existing -ne $incoming) {
        $backup = "$ClaudeMd.bak-$(Get-Date -Format yyyyMMddHHmmss)"
        Copy-Item $ClaudeMd $backup
        Write-Host "  - existing CLAUDE.md differed, backed up to $backup"
    }
}
Copy-Item (Join-Path $RepoDir "config\CLAUDE.md") $ClaudeMd -Force
Write-Host "  - CLAUDE.md restored"

# 4. settings.json
$SettingsJson = Join-Path $ClaudeDir "settings.json"
if (Test-Path $SettingsJson) {
    $existing = Get-Content $SettingsJson -Raw
    $incoming = Get-Content (Join-Path $RepoDir "config\settings.json") -Raw
    if ($existing -ne $incoming) {
        $backup = "$SettingsJson.bak-$(Get-Date -Format yyyyMMddHHmmss)"
        Copy-Item $SettingsJson $backup
        Write-Host "  - existing settings.json differed, backed up to $backup"
    }
}
Copy-Item (Join-Path $RepoDir "config\settings.json") $SettingsJson -Force
Write-Host "  - settings.json restored (check hook command paths match this machine's username)"

Write-Host ""
Write-Host "Done. Optional next step -- re-sync the 8 registry-sourced skills via the skills.sh CLI"
Write-Host "so they stay update-able (see manifest\skill-lock.json for exact sources):"
Write-Host ""
Write-Host "  npx skills add anthropics/skills@frontend-design -g -y"
Write-Host "  npx skills add anthropics/skills@brand-guidelines -g -y"
Write-Host "  npx skills add shadcn/ui@shadcn -g -y"
Write-Host "  npx skills add github/awesome-copilot@excalidraw-diagram-generator -g -y"
Write-Host "  npx skills add github/awesome-copilot@gsap-framer-scroll-animation -g -y"
Write-Host "  npx skills add upstash/context7@find-docs -g -y"
Write-Host "  npx skills add dietrichgebert/ponytail@ponytail -g -y"
Write-Host ""
Write-Host "External tools (install separately):"
Write-Host "  npm install -g codeburn"
Write-Host "  npx @anthropic/claude-mem install"
Write-Host "  pip install 'headroom-ai[all]'; headroom mcp install"
Write-Host ""
Write-Host "Official Anthropic plugin (install from a fresh terminal):"
Write-Host "  claude plugin marketplace add anthropics/claude-plugins-official"
Write-Host "  # then inside Claude Code: /plugin install claude-code-setup"
