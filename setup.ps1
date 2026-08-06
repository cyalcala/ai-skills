<#
.SYNOPSIS
  ai-skills — Universal Setup (Windows native)
  One command to install 89 Claude Code skills + external tools.

.DESCRIPTION
  Usage:  git clone https://github.com/cyalcala/ai-skills.git; cd ai-skills; .\setup.ps1

.PARAMETER SkillsOnly
  Skip external tools (codeburn, claude-mem, headroom)

.PARAMETER NoRegistry
  Skip npx skills add (keep skills as static copies)

.PARAMETER Force
  Overwrite existing config without backup
#>
param(
  [switch]$SkillsOnly,
  [switch]$NoRegistry,
  [switch]$Force,
  [switch]$Quiet
)

$ErrorActionPreference = "Stop"

# --- Helpers ---------------------------------------------------------------
function Write-Ok($msg)   { Write-Host "  [ok] $msg" -ForegroundColor Green }
function Write-Warn($msg) { Write-Host "  [!!] $msg" -ForegroundColor Yellow }
function Write-Fail($msg) { Write-Host "  [FAIL] $msg" -ForegroundColor Red }
function Write-Info($msg) { if (-not $Quiet) { Write-Host "  ... $msg" -ForegroundColor Cyan } }

$ReportOk   = [System.Collections.Generic.List[string]]::new()
$ReportWarn = [System.Collections.Generic.List[string]]::new()
$ReportFail = [System.Collections.Generic.List[string]]::new()

# --- Locate repo -----------------------------------------------------------
$RepoDir  = $PSScriptRoot
$ClaudeDir = Join-Path $HOME ".claude"

Write-Host "`nai-skills setup" -ForegroundColor White
Write-Host "Platform: Windows | Source: $RepoDir"
Write-Host "Target:   $ClaudeDir`n"

# --- Check prerequisites ---------------------------------------------------
Write-Host "Checking prerequisites" -ForegroundColor White

$HasNode   = $null -ne (Get-Command node -ErrorAction SilentlyContinue)
$HasNpm    = $null -ne (Get-Command npm -ErrorAction SilentlyContinue)
$HasNpx    = $null -ne (Get-Command npx -ErrorAction SilentlyContinue)
$HasPip    = $null -ne (Get-Command pip -ErrorAction SilentlyContinue)
$HasPython = $null -ne (Get-Command python -ErrorAction SilentlyContinue)

if ($HasNode) { Write-Ok "node $(node --version)" } else { Write-Warn "node not found" }
if ($HasNpm)  { Write-Ok "npm $(npm --version 2>$null)" } else { Write-Warn "npm not found" }
if ($HasPip)  { Write-Ok "pip found" } else { Write-Warn "pip not found (needed for headroom)" }
Write-Host ""

# --- 1. Install skills ------------------------------------------------------
Write-Host "1/5  Installing 89 skills" -ForegroundColor White

$SkillsDir = Join-Path $ClaudeDir "skills"
New-Item -ItemType Directory -Force -Path $SkillsDir | Out-Null
Copy-Item -Path (Join-Path $RepoDir "skills\*") -Destination $SkillsDir -Recurse -Force

$SkillCount = (Get-ChildItem (Join-Path $RepoDir "skills") -Directory).Count
Write-Ok "$SkillCount skills copied to $SkillsDir"
$ReportOk.Add("Skills: $SkillCount installed")
Write-Host ""

# --- 2. Install config ------------------------------------------------------
Write-Host "2/5  Setting up config" -ForegroundColor White

$SuperpowersDir = Join-Path $ClaudeDir "superpowers"
New-Item -ItemType Directory -Force -Path $SuperpowersDir | Out-Null
Copy-Item -Path (Join-Path $RepoDir "config\superpowers\*") -Destination $SuperpowersDir -Recurse -Force
Write-Ok "Superpowers hook framework"

function Backup-IfDifferent($target, $source, $label) {
  if ((Test-Path $target) -and (-not $Force)) {
    $existingContent = Get-Content $target -Raw -ErrorAction SilentlyContinue
    $incomingContent = Get-Content $source -Raw
    if ($existingContent -ne $incomingContent) {
      $bak = "$target.bak-$(Get-Date -Format yyyyMMddHHmmss)"
      Copy-Item $target $bak
      Write-Info "Existing $label backed up to $(Split-Path $bak -Leaf)"
    }
  }
  Copy-Item $source $target -Force
  Write-Ok $label
}

Backup-IfDifferent (Join-Path $ClaudeDir "CLAUDE.md") (Join-Path $RepoDir "config\CLAUDE.md") "CLAUDE.md"

# Patch settings.json hook paths for this machine
$SettingsSource = Join-Path $RepoDir "config\settings.json"
$PatchedHookPath = $false

if ($HasPython) {
  $HomePath = $HOME.Replace('\', '/')
  $TempSettings = [System.IO.Path]::GetTempFileName()
  try {
    $pyScript = @"
import json, sys
home = '$HomePath'
with open(r'$SettingsSource') as f:
    data = json.load(f)
hooks = data.get('hooks', {})
for event, matchers in hooks.items():
    for matcher in matchers:
        for hook in matcher.get('hooks', []):
            cmd = hook.get('command', '')
            if '.claude/superpowers/' in cmd:
                hook['command'] = 'node "' + home + '/.claude/superpowers/session-start-hook.mjs"'
with open(r'$TempSettings', 'w') as f:
    json.dump(data, f, indent=2)
    f.write('\n')
"@
    python -c $pyScript 2>$null
    if ($LASTEXITCODE -eq 0) {
      Backup-IfDifferent (Join-Path $ClaudeDir "settings.json") $TempSettings "settings.json (hook paths patched for this machine)"
      $PatchedHookPath = $true
    }
  } catch {}
  Remove-Item $TempSettings -ErrorAction SilentlyContinue
}

if (-not $PatchedHookPath) {
  Backup-IfDifferent (Join-Path $ClaudeDir "settings.json") $SettingsSource "settings.json (check hook paths match this machine)"
  $ReportWarn.Add("Hook paths in settings.json may need manual adjustment")
}

$ReportOk.Add("Config: CLAUDE.md + settings.json + superpowers hook")
Write-Host ""

# --- 3. Registry skills -----------------------------------------------------
Write-Host "3/5  Syncing registry skills" -ForegroundColor White

$RegistrySkills = @(
  "anthropics/skills@frontend-design",
  "anthropics/skills@brand-guidelines",
  "shadcn/ui@shadcn",
  "github/awesome-copilot@excalidraw-diagram-generator",
  "github/awesome-copilot@gsap-framer-scroll-animation",
  "upstash/context7@find-docs",
  "dietrichgebert/ponytail@ponytail"
)

if ($NoRegistry) {
  Write-Info "Skipped (-NoRegistry). Skills work as static copies."
  $ReportWarn.Add("Registry skills: static copies only")
} elseif (-not $HasNpx) {
  Write-Warn "npx not found - skipping registry sync. Skills work as static copies."
  $ReportWarn.Add("Registry skills: npx not available")
} else {
  $regOk = 0; $regFail = 0
  foreach ($skill in $RegistrySkills) {
    $short = ($skill -split '@')[-1]
    Write-Info "Syncing $short..."
    try {
      $null = npx skills add $skill -g -y 2>&1
      if ($LASTEXITCODE -eq 0) { $regOk++ } else { $regFail++; Write-Warn "$short failed (static copy still works)" }
    } catch { $regFail++; Write-Warn "$short failed (static copy still works)" }
  }
  Write-Ok "$regOk/$($RegistrySkills.Count) registry skills synced"
  if ($regFail -gt 0) { $ReportWarn.Add("Registry: $regFail skills failed to sync (static copies work)") }
  $ReportOk.Add("Registry: $regOk skills synced for auto-updates")
}
Write-Host ""

# --- 4. External tools -------------------------------------------------------
Write-Host "4/5  Installing external tools" -ForegroundColor White

if ($SkillsOnly) {
  Write-Info "Skipped (-SkillsOnly)"
  $ReportWarn.Add("External tools: skipped by flag")
} else {
  # Codeburn
  if ($HasNpm) {
    Write-Info "Installing codeburn (token analytics)..."
    try {
      $null = npm install -g codeburn 2>&1
      $cbVer = npx codeburn --version 2>$null
      Write-Ok "codeburn v$cbVer"
      $ReportOk.Add("Codeburn: v$cbVer")
    } catch {
      Write-Fail "codeburn install failed"
      $ReportFail.Add("Codeburn: npm install failed")
    }
  } else {
    Write-Warn "npm not found - skipping codeburn"
    $ReportWarn.Add("Codeburn: npm not available")
  }

  # Claude-mem
  if ($HasNpx) {
    Write-Info "Installing claude-mem (background memory)..."
    try {
      $null = npx @anthropic/claude-mem install 2>&1
      Write-Ok "claude-mem installed"
      $ReportOk.Add("Claude-mem: installed (run 'npx claude-mem start' to activate)")
    } catch {
      Write-Warn "claude-mem install had issues (may still work)"
      $ReportWarn.Add("Claude-mem: install had warnings")
    }
  } else {
    Write-Warn "npx not found - skipping claude-mem"
    $ReportWarn.Add("Claude-mem: npx not available")
  }

  # Headroom
  if ($HasPip) {
    Write-Info "Installing headroom (context compression)..."
    try {
      $null = pip install --user "headroom-ai[all]" 2>&1
      Write-Ok "headroom installed"
      $ReportOk.Add("Headroom: installed")

      if (-not $env:CLAUDECODE) {
        Write-Info "Registering headroom MCP server..."
        try {
          $null = headroom mcp install 2>&1
          if ($LASTEXITCODE -eq 0) {
            Write-Ok "headroom MCP registered"
            $ReportOk.Add("Headroom MCP: registered")
          } else {
            $ReportWarn.Add("Headroom MCP: run 'headroom mcp install' manually")
          }
        } catch {
          $ReportWarn.Add("Headroom MCP: run 'headroom mcp install' manually")
        }
      } else {
        $ReportWarn.Add("Headroom MCP: run 'headroom mcp install' from a fresh terminal")
      }
    } catch {
      Write-Fail "headroom install failed"
      $ReportFail.Add("Headroom: pip install failed")
    }
  } else {
    Write-Warn "pip not found - skipping headroom"
    $ReportWarn.Add("Headroom: pip/python not available")
  }
}
Write-Host ""

# --- 5. Verify ---------------------------------------------------------------
Write-Host "5/5  Verifying installation" -ForegroundColor White

$InstalledCount = (Get-ChildItem (Join-Path $ClaudeDir "skills") -Directory -ErrorAction SilentlyContinue).Count
Write-Ok "$InstalledCount skills in $ClaudeDir\skills\"

if (Test-Path (Join-Path $ClaudeDir "CLAUDE.md"))    { Write-Ok "CLAUDE.md present" }    else { Write-Fail "CLAUDE.md missing" }
if (Test-Path (Join-Path $ClaudeDir "settings.json")) { Write-Ok "settings.json present" } else { Write-Fail "settings.json missing" }
if (Test-Path (Join-Path $ClaudeDir "superpowers"))    { Write-Ok "superpowers\ present" } else { Write-Fail "superpowers\ missing" }

Write-Host ""

# --- Status report ----------------------------------------------------------
Write-Host "========================================" -ForegroundColor White
Write-Host "  Setup Complete" -ForegroundColor White
Write-Host "========================================`n" -ForegroundColor White

if ($ReportOk.Count -gt 0) {
  Write-Host "Ready:" -ForegroundColor Green
  foreach ($item in $ReportOk) { Write-Host "  + $item" -ForegroundColor Green }
  Write-Host ""
}

if ($ReportWarn.Count -gt 0) {
  Write-Host "Needs attention:" -ForegroundColor Yellow
  foreach ($item in $ReportWarn) { Write-Host "  ! $item" -ForegroundColor Yellow }
  Write-Host ""
}

if ($ReportFail.Count -gt 0) {
  Write-Host "Failed:" -ForegroundColor Red
  foreach ($item in $ReportFail) { Write-Host "  x $item" -ForegroundColor Red }
  Write-Host ""
}

Write-Host "Open Claude Code in any project to start using your skills."
Write-Host "Full catalog: https://github.com/cyalcala/ai-skills/blob/main/CATALOG.md" -ForegroundColor Cyan
Write-Host ""
