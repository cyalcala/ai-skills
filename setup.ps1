<#
.SYNOPSIS
  ai-skills - Universal Setup (Windows native)
  One command installs every bundled skill into EVERY AI coding tool on this machine:
  Claude Code, Codex CLI, Kimi Code, OpenCode - plus the universal
  ~/.agents/ directory so any future SKILL.md-compatible tool picks them up.

.DESCRIPTION
  Usage:  git clone https://github.com/cyalcala/ai-skills.git; cd ai-skills; .\setup.ps1

.PARAMETER SkillsOnly
  Skip external tools (codeburn, claude-mem, headroom)

.PARAMETER NoRegistry
  Skip npx skills add (keep skills as static copies)

.PARAMETER Force
  Overwrite existing config without backup

.PARAMETER WithOmniroute
  Also install the OmniRoute AI gateway (~1GB) and wire it into OpenCode as an
  additive, localhost-only provider. Off by default (heavy; needs provider keys).
#>
param(
  [switch]$SkillsOnly,
  [switch]$NoRegistry,
  [switch]$Force,
  [switch]$WithOmniroute,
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

# --- Locate repo -------------------------------------------------------------
$RepoDir      = $PSScriptRoot
$ClaudeDir    = Join-Path $HOME ".claude"
$AgentsDir    = Join-Path $HOME ".agents"
$CodexDir     = if ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $HOME ".codex" }
$KimiDir      = if ($env:KIMI_CODE_HOME) { $env:KIMI_CODE_HOME } else { Join-Path $HOME ".kimi-code" }
$OpenCodeDir  = Join-Path $HOME ".config\opencode"

Write-Host "`nai-skills setup" -ForegroundColor White
Write-Host "Platform: Windows | Source: $RepoDir`n"

# --- Detect which AI tools are installed ------------------------------------
# Check both the CLI binary on PATH AND for an existing config dir with real
# content - a tool can be installed/used without its binary being on THIS
# shell's PATH (e.g. invoked via npx, a different shell profile, etc.)
Write-Host "Detecting AI coding tools" -ForegroundColor White

$HasCodex    = ($null -ne (Get-Command codex -ErrorAction SilentlyContinue)) -or
               (Test-Path (Join-Path $CodexDir "config.toml")) -or (Test-Path (Join-Path $CodexDir "auth.json"))
$HasKimi     = ($null -ne (Get-Command kimi -ErrorAction SilentlyContinue)) -or
               (Test-Path (Join-Path $KimiDir "tui.toml")) -or (Test-Path (Join-Path $KimiDir "mcp.json")) -or (Test-Path (Join-Path $KimiDir "config.toml"))
$HasOpenCode = ($null -ne (Get-Command opencode -ErrorAction SilentlyContinue)) -or
               (Test-Path (Join-Path $OpenCodeDir "opencode.json")) -or (Test-Path (Join-Path $OpenCodeDir "opencode.jsonc"))

Write-Ok "Claude Code - target: $ClaudeDir\skills\"
if ($HasCodex)    { Write-Ok   "Codex CLI (detected)    - target: $CodexDir\skills\" }    else { Write-Info "Codex CLI (not detected) - pre-staging: $CodexDir\skills\" }
if ($HasKimi)     { Write-Ok   "Kimi Code (detected)    - target: $KimiDir\skills\" }     else { Write-Info "Kimi Code (not detected) - pre-staging: $KimiDir\skills\" }
if ($HasOpenCode) { Write-Ok   "OpenCode (detected)     - target: $OpenCodeDir\skills\" } else { Write-Info "OpenCode (not detected) - pre-staging: $OpenCodeDir\skills\" }
Write-Info "Universal fallback (any SKILL.md tool) - target: $AgentsDir\skills\"
Write-Host ""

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

# --- Shared helpers -----------------------------------------------------------
function Install-SkillsTo($target, $label) {
  New-Item -ItemType Directory -Force -Path $target | Out-Null
  # Remove existing symlinks first (registry-installed skills are symlinks)
  # but preserve the reserved 'synced' folder (used by Claude Code for synced skills)
  Get-ChildItem $target -ErrorAction SilentlyContinue | Where-Object {
    ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) -and ($_.Name -ne "synced")
  } | Remove-Item -Force -Recurse -ErrorAction SilentlyContinue
  # Copy skills but never overwrite the reserved 'synced' directory
  Get-ChildItem (Join-Path $RepoDir "skills") -Directory | Where-Object { $_.Name -ne "synced" } | ForEach-Object {
    Copy-Item -Path $_.FullName -Destination (Join-Path $target $_.Name) -Recurse -Force
  }
  Write-Ok "$label ($target)"
}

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
  $targetDir = Split-Path $target -Parent
  New-Item -ItemType Directory -Force -Path $targetDir | Out-Null
  Copy-Item $source $target -Force
  Write-Ok $label
}

# --- OmniRoute installer (opt-in via -WithOmniroute) ------------------------
# Encodes the lessons from a painful first install: check disk BEFORE starting,
# serialize npm fetches (the real failure was parallel fetches getting reset),
# verify the linked binary rather than trusting npm's exit code, bind the server
# to loopback, and wire OpenCode by writing the provider block directly (the
# bundled 'omniroute setup-opencode' is broken in 3.8.x with an @/shared error).
function Install-Omniroute {
  Write-Host "Optional  Installing OmniRoute (local AI gateway)" -ForegroundColor White

  if (-not $HasNpm) { Write-Warn "npm required for OmniRoute - skipping"; $ReportWarn.Add("OmniRoute: npm not available"); return }

  # Disk guard: OmniRoute pulls ~1GB and needs temp headroom to extract/build.
  $homeDrive = (Get-Item $HOME).PSDrive.Name
  $freeGB = [math]::Floor((Get-PSDrive $homeDrive).Free / 1GB)
  if ($freeGB -lt 6) {
    Write-Warn "Only ${freeGB}GB free - OmniRoute needs ~3GB plus headroom. Free space and re-run."
    $ReportWarn.Add("OmniRoute: skipped, low disk (${freeGB}GB free, want >=6GB)"); return
  }
  Write-Info "Disk: ${freeGB}GB free - OK"
  Write-Info "OmniRoute recommends Node >=22.22.2 or >=24; runs on older with a warning."

  # Resilient install: ONE connection at a time avoids the ECONNRESET resets
  # that killed parallel fetches. npm caches each success, so re-runs resume.
  Write-Info "Installing omniroute (single-connection fetch; can take ~10 min)..."
  $omniBin = Join-Path $env:APPDATA "npm\omniroute.cmd"
  foreach ($i in 1..3) {
    try { $null = npm install -g omniroute --omit=optional --legacy-peer-deps --no-audit --no-fund --prefer-offline --maxsockets=1 --fetch-retries=6 --fetch-timeout=1200000 2>&1 } catch {}
    if (Test-Path $omniBin) { break }
    Write-Info "attempt $i incomplete - npm cache persists, retrying..."
  }
  if (-not (Test-Path $omniBin)) {
    Write-Fail "OmniRoute install did not complete (network). Re-run '.\setup.ps1 -WithOmniroute' to resume."
    $ReportFail.Add("OmniRoute: install failed (network)"); return
  }
  Write-Ok "omniroute installed"

  # Harden: bind to loopback only. Default is 0.0.0.0 - an unauthenticated
  # gateway exposed to the whole LAN. Not needed for a same-machine setup.
  $omniDir = Join-Path $HOME ".omniroute"
  New-Item -ItemType Directory -Force -Path $omniDir | Out-Null
  $omniEnv = Join-Path $omniDir ".env"
  if (-not (Test-Path $omniEnv)) { New-Item -ItemType File -Path $omniEnv | Out-Null }
  if (-not (Select-String -Path $omniEnv -Pattern "OMNIROUTE_SERVER_HOST" -Quiet -ErrorAction SilentlyContinue)) {
    Add-Content -Path $omniEnv -Value "`n# Bind to localhost only (added by ai-skills setup)`nOMNIROUTE_SERVER_HOST=127.0.0.1" -Encoding utf8
    Write-Ok "Server bound to localhost only (not LAN-exposed)"
  }

  # Wire OpenCode additively via a direct JSON merge (backs up first).
  if ($HasPython) {
    New-Item -ItemType Directory -Force -Path $OpenCodeDir | Out-Null
    $ocCfg = Join-Path $OpenCodeDir "opencode.jsonc"
    if (-not (Test-Path $ocCfg)) {
      Set-Content -Path $ocCfg -Value "{`n  `"`$schema`": `"https://opencode.ai/config.json`"`n}" -Encoding utf8
    }
    $pyFile = [System.IO.Path]::GetTempFileName() + ".py"
    @'
import json, sys, os, io, datetime
p = sys.argv[1]
try:
    raw = io.open(p, encoding='utf-8').read()
    kept = [l for l in raw.splitlines() if not l.lstrip().startswith('//')]
    data = json.loads('\n'.join(kept)) if kept else {}
except Exception:
    raw = ''
    data = {}
data.setdefault('$schema', 'https://opencode.ai/config.json')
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
'@ | Out-File -FilePath $pyFile -Encoding utf8
    python $pyFile $ocCfg 2>$null
    if ($LASTEXITCODE -eq 0) { Write-Ok "OpenCode wired (additive 'omniroute' provider, backed up)" }
    else { Write-Warn "OpenCode auto-wiring skipped - see README for the manual block" }
    Remove-Item $pyFile -ErrorAction SilentlyContinue
  } else {
    Write-Warn "python not found - skipping OpenCode auto-wiring (see README for the manual block)"
  }

  $ReportOk.Add("OmniRoute: installed, localhost-bound, wired into OpenCode")
  Write-Info "Start it:   omniroute serve --daemon      Dashboard: http://localhost:20128"
  Write-Info "Add a key:  omniroute setup --add-provider --provider openai --api-key <KEY>"
  Write-Info "Free now:   the ddgw/* models work with no provider key."
}

# --- 1. Install skills everywhere -------------------------------------------
$SkillCount = (Get-ChildItem (Join-Path $RepoDir "skills") -Directory).Count
Write-Host "1/6  Installing $SkillCount skills to every AI tool" -ForegroundColor White

Install-SkillsTo (Join-Path $ClaudeDir "skills")   "Claude Code"
Install-SkillsTo (Join-Path $CodexDir "skills")    "Codex CLI"
Install-SkillsTo (Join-Path $KimiDir "skills")     "Kimi Code"
Install-SkillsTo (Join-Path $OpenCodeDir "skills") "OpenCode"
Install-SkillsTo (Join-Path $AgentsDir "skills")   "Universal (~/.agents/skills)"

$ReportOk.Add("Skills: $SkillCount skills installed to 4 tools + universal fallback")
Write-Host ""

# --- 2. Install global instructions everywhere ------------------------------
Write-Host "2/6  Installing global instructions" -ForegroundColor White

Backup-IfDifferent (Join-Path $ClaudeDir "CLAUDE.md") (Join-Path $RepoDir "config\CLAUDE.md") "CLAUDE.md (Claude Code)"

Backup-IfDifferent (Join-Path $CodexDir "AGENTS.md")     (Join-Path $RepoDir "config\AGENTS.md") "AGENTS.md (Codex CLI)"
Backup-IfDifferent (Join-Path $KimiDir "AGENTS.md")      (Join-Path $RepoDir "config\AGENTS.md") "AGENTS.md (Kimi Code)"
Backup-IfDifferent (Join-Path $OpenCodeDir "AGENTS.md")  (Join-Path $RepoDir "config\AGENTS.md") "AGENTS.md (OpenCode)"
Backup-IfDifferent (Join-Path $AgentsDir "AGENTS.md")    (Join-Path $RepoDir "config\AGENTS.md") "AGENTS.md (universal)"

$ReportOk.Add("Instructions: CLAUDE.md + AGENTS.md installed to all tools")
Write-Host ""

# --- 3. Claude-specific config (hooks, settings) -----------------------------
Write-Host "3/6  Setting up Claude Code hooks" -ForegroundColor White
Write-Info "Hooks/settings.json are a Claude Code-specific mechanism - no cross-tool"
Write-Info "equivalent exists yet, so this step only applies to Claude Code."

$SuperpowersDir = Join-Path $ClaudeDir "superpowers"
New-Item -ItemType Directory -Force -Path $SuperpowersDir | Out-Null
Copy-Item -Path (Join-Path $RepoDir "config\superpowers\*") -Destination $SuperpowersDir -Recurse -Force
Write-Ok "Superpowers hook framework"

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

$ReportOk.Add("Claude Code: hooks + settings.json configured")
Write-Host ""

# --- 4. Registry skills (makes them update-able, across ALL 4 tools) --------
Write-Host "4/6  Syncing registry skills to all tools" -ForegroundColor White

$RegistrySkills = @(
  "anthropics/skills@frontend-design",
  "anthropics/skills@brand-guidelines",
  "shadcn/ui@shadcn",
  "github/awesome-copilot@excalidraw-diagram-generator",
  "github/awesome-copilot@gsap-framer-scroll-animation",
  "upstash/context7@find-docs",
  "dietrichgebert/ponytail@ponytail",
  "blader/humanizer@humanizer"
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
    Write-Info "Syncing $short to claude-code, codex, kimi-code-cli, opencode..."
    try {
      $null = npx skills add $skill --agent claude-code codex kimi-code-cli opencode -g -y 2>&1
      if ($LASTEXITCODE -eq 0) { $regOk++ } else { $regFail++; Write-Warn "$short failed (static copy from step 1 still works)" }
    } catch { $regFail++; Write-Warn "$short failed (static copy from step 1 still works)" }
  }
  Write-Ok "$regOk/$($RegistrySkills.Count) registry skills synced across all tools"
  if ($regFail -gt 0) { $ReportWarn.Add("Registry: $regFail skills failed to sync (static copies work)") }
  $ReportOk.Add("Registry: $regOk skills synced for auto-updates on all 4 tools")
}
Write-Host ""

# --- 5. External tools -------------------------------------------------------
Write-Host "5/6  Installing external tools" -ForegroundColor White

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

# --- Optional: OmniRoute AI gateway (only with -WithOmniroute) --------------
if ($WithOmniroute) {
  Install-Omniroute
  Write-Host ""
}

# --- 6. Verify ---------------------------------------------------------------
Write-Host "6/6  Verifying installation" -ForegroundColor White

function Test-SkillsDir($dir, $label) {
  $count = (Get-ChildItem $dir -Directory -ErrorAction SilentlyContinue).Count
  if ($count -gt 0) {
    $extra = $count - $SkillCount
    if ($extra -gt 0) {
      Write-Ok "$label`: $count skills ($SkillCount from ai-skills + $extra pre-existing, preserved)"
    } else {
      Write-Ok "$label`: $count skills"
    }
  } else {
    Write-Fail "$label`: no skills found"
  }
}

Test-SkillsDir (Join-Path $ClaudeDir "skills")   "Claude Code"
Test-SkillsDir (Join-Path $CodexDir "skills")    "Codex CLI"
Test-SkillsDir (Join-Path $KimiDir "skills")     "Kimi Code"
Test-SkillsDir (Join-Path $OpenCodeDir "skills") "OpenCode"
Test-SkillsDir (Join-Path $AgentsDir "skills")   "Universal"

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

Write-Host "$SkillCount skills are now live in Claude Code, Codex CLI, Kimi Code, and OpenCode."
Write-Host "Tools not yet installed on this machine are pre-staged - skills will be"
Write-Host "there the moment you install them. Re-run this script anytime to resync."
Write-Host ""
Write-Host "Full catalog: https://github.com/cyalcala/ai-skills/blob/main/CATALOG.md" -ForegroundColor Cyan
Write-Host ""
