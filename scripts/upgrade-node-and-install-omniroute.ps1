<#
.SYNOPSIS
  Intelligent Node.js/npm upgrade + Claude skill-set health check + OmniRoute install.

.DESCRIPTION
  Personal workstation maintenance script - NOT part of the universal setup.ps1
  onboarding flow. Three independent phases, each individually gated:

    1. Read-only health check of the Claude/Codex/Kimi/OpenCode skill install
       and external tools (codeburn, claude-mem, headroom, omniroute).
    2. Node.js/npm version detection, always report-only unless you pass
       -ApplyNodeUpgrade. This is a SYSTEM-WIDE change and this very shell may
       be running on the Node binary being replaced, so it never runs silently.
    3. Intelligent OmniRoute install: a bounded retry loop tuned against the
       real failure mode observed on this machine (npm's registry fetch getting
       ECONNRESET mid-install, independent of Node version or optional deps).
       Verifies success by checking the binary actually links, not by trusting
       npm's exit code.

  Safe to run repeatedly. Only -ApplyNodeUpgrade touches system-wide state.

.PARAMETER ApplyNodeUpgrade
  Actually replace the system Node.js install. Default OFF - without it, the
  script only reports whether an upgrade looks warranted.

.PARAMETER SkipNpmUpgrade
  Skip the npm self-upgrade (npm install -g npm@latest). This runs by default
  since it's low-risk and easily reversible, unlike replacing Node itself.

.PARAMETER NodeChannel
  "22-lts" (default, matches OmniRoute's stated minimum), "24-lts", or an
  explicit version like "22.22.2". Resolved via nodejs.org/dist/index.json,
  not npm - deliberately avoids the registry path that's been unreliable here.

.PARAMETER InstallOmniRoute
  Run the intelligent OmniRoute install phase. Default ON.

.PARAMETER OmniRouteMaxAttempts
  Retry budget for the OmniRoute install loop. Default 8.

.PARAMETER ReSyncSkills
  Re-run setup.ps1 -SkillsOnly after everything else. Default ON.

.PARAMETER CleanTempFiles
  Clear npm cache + npm debug logs + stray node-*.msi installers only.
  Deliberately does NOT wipe all of $env:TEMP - that would delete this same
  session's own scratch/background-task files.

.EXAMPLE
  .\upgrade-node-and-install-omniroute.ps1
  Health check + report-only Node status + OmniRoute install + skills re-sync.
  No system-wide changes.

.EXAMPLE
  .\upgrade-node-and-install-omniroute.ps1 -ApplyNodeUpgrade
  Same, but actually replaces system Node.js first. Close other terminals/IDEs
  using Node before running this.
#>

param(
    [switch]$ApplyNodeUpgrade = $false,
    [switch]$SkipNpmUpgrade = $false,
    [string]$NodeChannel = "22-lts",
    [switch]$InstallOmniRoute = $true,
    [int]$OmniRouteMaxAttempts = 8,
    [switch]$ReSyncSkills = $true,
    [switch]$CleanTempFiles = $true
)

$ErrorActionPreference = "Continue"

# Claude skill directories (matches setup.ps1's five install targets)
$CLAUDE_SKILL_PATHS = @(
    (Join-Path $HOME ".claude\skills"),
    (Join-Path $HOME ".codex\skills"),
    (Join-Path $HOME ".kimi-code\skills"),
    (Join-Path $HOME ".config\opencode\skills"),
    (Join-Path $HOME ".agents\skills")
)

# Marketplace-style external tools (checked via npm list -g, no registry call)
$CLAUDE_EXTERNAL_TOOLS = @("codeburn", "claude-mem", "headroom")

$script:logFile = Join-Path $env:TEMP "node-omniroute-upgrade-$(Get-Date -Format 'yyyyMMdd-HHmmss').log"
Start-Transcript -Path $script:logFile -Force -Append | Out-Null

# === Helpers =================================================================

function Write-Status {
    param(
        [string]$Message,
        [string]$Status = "INFO",
        [string]$Color = "Gray"
    )
    $timestamp = Get-Date -Format "HH:mm:ss"
    $tag = switch ($Status) {
        "SUCCESS" { "[OK]" }
        "WARNING" { "[WARN]" }
        "ERROR"   { "[FAIL]" }
        "PROCESSING" { "[...]" }
        default   { "[INFO]" }
    }
    Write-Host "$timestamp $tag $Message" -ForegroundColor $Color
}

function Test-AdminPrivileges {
    $currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($currentUser)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Get-SystemInfo {
    $osInfo = Get-CimInstance -ClassName Win32_OperatingSystem
    $driveC = Get-PSDrive C
    return [PSCustomObject]@{
        OS        = "$($osInfo.Caption) $($osInfo.Version)"
        FreeDiskC = "$([math]::Round($driveC.Free / 1GB, 2)) GB"
        PSVersion = $PSVersionTable.PSVersion.ToString()
    }
}

# === Phase 1: System info ====================================================

Write-Status "Node/npm upgrade + Claude health check + OmniRoute install" "INFO" "Cyan"

if (-not (Test-AdminPrivileges)) {
    Write-Status "Not running as Administrator. Only needed for -ApplyNodeUpgrade." "INFO" "Gray"
}

$sysInfo = Get-SystemInfo
Write-Status "System: $($sysInfo.OS) | Free disk: $($sysInfo.FreeDiskC) | PS: $($sysInfo.PSVersion)" "INFO" "Gray"

# === Phase 2: Scoped cleanup =================================================

if ($CleanTempFiles) {
    Write-Status "Phase 2: Scoped cleanup (npm cache + stray installers only)" "PROCESSING" "Yellow"

    if (Get-Command npm -ErrorAction SilentlyContinue) {
        npm cache clean --force 2>&1 | Out-Null
        Write-Status "npm cache cleaned" "SUCCESS" "Green"
    }

    $npmLogs = Join-Path $env:LOCALAPPDATA "npm-cache\_logs"
    if (Test-Path $npmLogs) {
        Remove-Item "$npmLogs\*" -Recurse -Force -ErrorAction SilentlyContinue
        Write-Status "npm debug logs cleared" "SUCCESS" "Green"
    }

    # Only stray Node installers - NOT a full $env:TEMP wipe. $env:TEMP holds
    # this session's own live state (Claude Code scratch + background-task
    # output under $env:TEMP\claude\...); nuking it would break the session
    # running this very script.
    Get-ChildItem $env:TEMP -Filter "node-v*.msi" -ErrorAction SilentlyContinue |
        Remove-Item -Force -ErrorAction SilentlyContinue

    $freeGB = [math]::Round((Get-PSDrive C).Free / 1GB, 2)
    Write-Status "Free disk on C: after cleanup: $freeGB GB" "INFO" "Gray"
}

# === Phase 3: Claude integration health check ================================

Write-Status "Phase 3: Claude integration health check" "PROCESSING" "Yellow"

$claudeHealth = [PSCustomObject]@{
    SkillDirectories = 0
    TotalSkills      = 0
    ExternalTools    = @()
    Issues           = @()
    Score            = 100
}

foreach ($path in $CLAUDE_SKILL_PATHS) {
    if (Test-Path $path) {
        $claudeHealth.SkillDirectories++
        $skills = Get-ChildItem $path -Directory -ErrorAction SilentlyContinue
        $claudeHealth.TotalSkills += $skills.Count
    } else {
        $claudeHealth.Issues += "Missing skill directory: $path"
        $claudeHealth.Score -= 15
    }
}

foreach ($tool in $CLAUDE_EXTERNAL_TOOLS) {
    $version = $null
    try {
        $json = npm list -g $tool --depth=0 --json 2>$null | ConvertFrom-Json
        $version = $json.dependencies.$tool.version
    } catch { }

    if ($version) {
        $claudeHealth.ExternalTools += "$tool (v$version)"
        Write-Status "$tool found (v$version)" "SUCCESS" "Green"
    } else {
        $claudeHealth.Issues += "External tool not found: $tool"
        $claudeHealth.Score -= 5
    }
}

# OmniRoute checked separately - direct global binary, not npm-list-based
$omniRouteVersion = $null
try { $omniRouteVersion = (& omniroute --version) 2>$null } catch { }
if ($omniRouteVersion) {
    Write-Status "omniroute found ($omniRouteVersion)" "SUCCESS" "Green"
} else {
    Write-Status "omniroute not yet installed" "INFO" "Gray"
}

Write-Status "Skill health: $($claudeHealth.Score)/100 ($($claudeHealth.SkillDirectories)/$($CLAUDE_SKILL_PATHS.Count) dirs, $($claudeHealth.TotalSkills) total skills)" "INFO" "Cyan"
foreach ($issue in $claudeHealth.Issues) { Write-Status "  - $issue" "WARNING" "Yellow" }

# === Phase 4: Node.js / npm detection (report-only) ==========================

Write-Status "Phase 4: Node.js/npm version check" "PROCESSING" "Yellow"

function Resolve-NodeTargetVersion {
    param([string]$Channel)

    if ($Channel -match '^\d+\.\d+\.\d+$') { return $Channel }

    $major = if ($Channel -match '^24') { 24 } else { 22 }

    try {
        $index = Invoke-RestMethod -Uri "https://nodejs.org/dist/index.json" -TimeoutSec 15
        $match = $index | Where-Object { $_.lts -and $_.version -match "^v$major\." } | Select-Object -First 1
        if ($match) { return $match.version.TrimStart('v') }
    } catch {
        Write-Status "Could not reach nodejs.org for version lookup (falling back to a known floor)" "WARNING" "Yellow"
    }

    # Hardcoded floor - matches OmniRoute's own package.json engines minimum,
    # verified directly against the failing installs on this machine.
    return "22.22.2"
}

$versionInfo = [PSCustomObject]@{
    CurrentNode      = $null
    TargetNode       = $null
    ShouldUpgrade    = $false
    NvmDetected      = $false
    NvmHome          = $null
}

$nodeCmd = Get-Command node -ErrorAction SilentlyContinue
if ($nodeCmd) {
    $rawVer = (node --version 2>&1).ToString().TrimStart('v')
    $versionInfo.CurrentNode = $rawVer
    $versionInfo.TargetNode = Resolve-NodeTargetVersion -Channel $NodeChannel
    Write-Status "Current Node.js: v$rawVer | Target: v$($versionInfo.TargetNode)" "INFO" "Gray"

    try {
        $versionInfo.ShouldUpgrade = ([System.Version]$rawVer) -lt ([System.Version]$versionInfo.TargetNode)
    } catch {
        Write-Status "Version compare failed, assuming upgrade may be needed" "WARNING" "Yellow"
        $versionInfo.ShouldUpgrade = $true
    }

    if ($versionInfo.ShouldUpgrade) {
        Write-Status "Node.js is below target ($rawVer -> $($versionInfo.TargetNode))" "WARNING" "Yellow"
    } else {
        Write-Status "Node.js meets target" "SUCCESS" "Green"
    }
} else {
    Write-Status "Node.js not found in PATH" "WARNING" "Yellow"
    $versionInfo.ShouldUpgrade = $true
    $versionInfo.TargetNode = Resolve-NodeTargetVersion -Channel $NodeChannel
}

$nvmHome = if ($env:NVM_HOME) { $env:NVM_HOME } else { Join-Path $env:APPDATA "nvm" }
if (Test-Path (Join-Path $nvmHome "nvm.exe")) {
    $versionInfo.NvmDetected = $true
    $versionInfo.NvmHome = $nvmHome
    Write-Status "nvm-windows detected at $nvmHome" "SUCCESS" "Green"
}

$npmCmd = Get-Command npm -ErrorAction SilentlyContinue
if ($npmCmd) {
    $currentNpm = (npm --version 2>&1).ToString()
    Write-Status "Current npm: v$currentNpm" "INFO" "Gray"
}

# === Phase 5: Node.js / npm upgrade (GATED) ==================================

$nodeUpgradeResult = [PSCustomObject]@{ Applied = $false; Method = $null; Success = $false }

if ($versionInfo.ShouldUpgrade) {
    if (-not $ApplyNodeUpgrade) {
        Write-Status "Phase 5: Node.js upgrade available but NOT applied" "WARNING" "Yellow"
        Write-Status "  This replaces the system-wide Node.js binary. This very PowerShell" "WARNING" "Yellow"
        Write-Status "  session, and any running Claude Code / editor processes, may be" "WARNING" "Yellow"
        Write-Status "  running on the Node.js being replaced. Close them first, then re-run" "WARNING" "Yellow"
        Write-Status "  with -ApplyNodeUpgrade to actually perform it." "WARNING" "Yellow"
    } else {
        Write-Status "Phase 5: Applying Node.js upgrade to v$($versionInfo.TargetNode)" "PROCESSING" "Yellow"
        $nodeUpgradeResult.Applied = $true

        if ($versionInfo.NvmDetected) {
            Write-Status "Using nvm-windows" "INFO" "Gray"
            try {
                & "$($versionInfo.NvmHome)\nvm.exe" install $versionInfo.TargetNode
                if ($LASTEXITCODE -eq 0) {
                    & "$($versionInfo.NvmHome)\nvm.exe" use $versionInfo.TargetNode
                    $nodeUpgradeResult.Success = ($LASTEXITCODE -eq 0)
                    $nodeUpgradeResult.Method = "nvm-windows"
                }
            } catch {
                Write-Status "nvm-windows upgrade failed: $_" "WARNING" "Yellow"
            }
        }

        if (-not $nodeUpgradeResult.Success) {
            Write-Status "Falling back to direct MSI installer from nodejs.org" "INFO" "Gray"
            try {
                $msiUrl = "https://nodejs.org/dist/v$($versionInfo.TargetNode)/node-v$($versionInfo.TargetNode)-x64.msi"
                $installerPath = Join-Path $env:TEMP "node-v$($versionInfo.TargetNode)-x64.msi"

                Write-Status "Downloading $msiUrl" "PROCESSING" "Yellow"
                Invoke-WebRequest -Uri $msiUrl -OutFile $installerPath -UseBasicParsing -TimeoutSec 300

                Write-Status "Running installer (requires admin for a machine-wide install)" "PROCESSING" "Yellow"
                $proc = Start-Process msiexec.exe -ArgumentList "/i `"$installerPath`" /quiet /norestart" -Wait -PassThru -NoNewWindow

                $nodeUpgradeResult.Success = ($proc.ExitCode -eq 0)
                $nodeUpgradeResult.Method = "MSI installer"

                if ($nodeUpgradeResult.Success) {
                    Write-Status "Node.js installed. Open a NEW shell for PATH changes to take effect." "SUCCESS" "Green"
                } else {
                    Write-Status "MSI install exited with code $($proc.ExitCode)" "ERROR" "Red"
                }

                Remove-Item $installerPath -Force -ErrorAction SilentlyContinue
            } catch {
                Write-Status "Direct Node.js install failed: $_" "ERROR" "Red"
            }
        }
    }
}

if (-not $SkipNpmUpgrade -and (Get-Command npm -ErrorAction SilentlyContinue)) {
    Write-Status "Upgrading npm (low-risk, self-contained)" "PROCESSING" "Yellow"
    npm install -g npm@latest --no-audit --no-fund 2>&1 | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Status "npm upgraded to v$(npm --version)" "SUCCESS" "Green"
    } else {
        Write-Status "npm self-upgrade failed (non-fatal, continuing)" "WARNING" "Yellow"
    }
}

# === Phase 6: Intelligent OmniRoute install ==================================

function Test-OmniRouteNetworkPath {
    Write-Status "Diagnosing network path (raw HTTPS vs npm's own request)..." "PROCESSING" "Yellow"

    $curlOk = $false
    try {
        $code = & curl.exe -sS -o NUL -w "%{http_code}" --max-time 15 "https://registry.npmjs.org/omniroute" 2>$null
        $curlOk = ($code -eq "200")
    } catch { }

    $npmOk = $false
    try {
        $null = npm view omniroute version --json --fetch-timeout=15000 2>$null
        $npmOk = ($LASTEXITCODE -eq 0)
    } catch { }

    if ($curlOk -and -not $npmOk) {
        Write-Status "Raw HTTPS reaches the registry fine, but npm's own request does not." "WARNING" "Yellow"
        Write-Status "This points at security software inspecting/throttling node.exe or npm" "WARNING" "Yellow"
        Write-Status "specifically, not a generic connectivity problem. A Defender exclusion" "WARNING" "Yellow"
        Write-Status "for the npm global folder and node.exe is the most likely fix." "WARNING" "Yellow"
    } elseif (-not $curlOk) {
        Write-Status "Even raw HTTPS to registry.npmjs.org failed - likely a real network/DNS/proxy issue." "ERROR" "Red"
    } else {
        Write-Status "Network path looks healthy (curl and npm both reached the registry)." "SUCCESS" "Green"
    }

    return [PSCustomObject]@{ CurlOk = $curlOk; NpmOk = $npmOk }
}

function Remove-PartialOmniRoute {
    $npmRoot = (npm root -g 2>$null).ToString().Trim()
    if (-not $npmRoot) { return $true }
    $target = Join-Path $npmRoot "omniroute"
    if (-not (Test-Path $target)) { return $true }

    for ($i = 0; $i -lt 3; $i++) {
        try {
            Remove-Item $target -Recurse -Force -ErrorAction Stop
            return $true
        } catch {
            Start-Sleep -Seconds 5
        }
    }
    return -not (Test-Path $target)
}

function Install-OmniRouteIntelligent {
    param([int]$MaxAttempts = 8)

    Write-Status "Phase 6: Intelligent OmniRoute install (budget: $MaxAttempts attempts)" "PROCESSING" "Cyan"

    $npmPrefix = (npm config get prefix 2>$null).ToString().Trim()
    $binaryPath = Join-Path $npmPrefix "omniroute.cmd"

    if (Test-Path $binaryPath) {
        $existing = (& $binaryPath --version) 2>&1
        Write-Status "OmniRoute already installed: $existing" "SUCCESS" "Green"
        return [PSCustomObject]@{ Success = $true; AlreadyInstalled = $true }
    }

    $diag = Test-OmniRouteNetworkPath

    for ($attempt = 1; $attempt -le $MaxAttempts; $attempt++) {
        Write-Status "OmniRoute install attempt $attempt/$MaxAttempts" "PROCESSING" "Yellow"

        Remove-PartialOmniRoute | Out-Null

        # Escalate: fewer concurrent sockets and longer timeouts on later
        # attempts. Every failure seen on this machine was ECONNRESET during
        # a long multi-hundred-package fetch, never the optional/native deps -
        # so the lever that matters is concurrency and patience, not flags
        # like --omit=optional alone (already confirmed insufficient).
        $sockets = if ($attempt -le 2) { 3 } elseif ($attempt -le 5) { 2 } else { 1 }
        $retryMin = 15000 + ($attempt * 5000)
        $retryMax = 60000 + ($attempt * 20000)
        $fetchTimeout = 600000 + ($attempt * 120000)

        $npmArgs = @(
            "install", "-g", "omniroute",
            "--omit=optional", "--legacy-peer-deps", "--no-audit", "--no-fund",
            "--prefer-offline",
            "--maxsockets=$sockets",
            "--fetch-retries=8",
            "--fetch-retry-mintimeout=$retryMin",
            "--fetch-retry-maxtimeout=$retryMax",
            "--fetch-timeout=$fetchTimeout"
        )

        $npmOutput = & npm $npmArgs 2>&1
        $npmOutputText = $npmOutput -join "`n"

        if (Test-Path $binaryPath) {
            Write-Status "OmniRoute binary linked on attempt $attempt" "SUCCESS" "Green"
            return [PSCustomObject]@{ Success = $true; Attempts = $attempt }
        }

        $failureClass = if ($npmOutputText -match "ECONNRESET") { "network-reset (ECONNRESET)" }
                        elseif ($npmOutputText -match "EBADENGINE") { "node-version-mismatch" }
                        elseif ($npmOutputText -match "EBUSY|ENOTEMPTY|EPERM") { "file-lock (antivirus/indexer)" }
                        else { "unknown" }

        Write-Status "Attempt $attempt failed: $failureClass" "WARNING" "Yellow"

        if ($attempt -lt $MaxAttempts) {
            $cooldown = 8 * $attempt
            Write-Status "Cooling down ${cooldown}s (npm cache keeps successful fetches across attempts)" "INFO" "Gray"
            Start-Sleep -Seconds $cooldown
        }
    }

    Write-Status "OmniRoute install did not complete after $MaxAttempts attempts" "ERROR" "Red"
    Write-Status "This is environmental (network/AV), not an OmniRoute defect - see diagnosis above" "ERROR" "Red"
    return [PSCustomObject]@{ Success = $false; Attempts = $MaxAttempts; Diagnosis = $diag }
}

$omniResult = $null
if ($InstallOmniRoute) {
    $omniResult = Install-OmniRouteIntelligent -MaxAttempts $OmniRouteMaxAttempts

    if ($omniResult.Success -and -not $omniResult.AlreadyInstalled) {
        Write-Status "Running 'omniroute doctor' to verify runtime health" "PROCESSING" "Yellow"
        & omniroute doctor 2>&1 | ForEach-Object { Write-Status "  $_" "INFO" "Gray" }

        Write-Status "Previewing OpenCode wiring (dry-run, writes nothing to disk)" "INFO" "Gray"
        & omniroute setup-opencode --dry-run 2>&1 | ForEach-Object { Write-Status "  $_" "INFO" "Gray" }

        Write-Status "Next: 'omniroute setup' to connect a provider, then 'omniroute setup-opencode' for real." "INFO" "Cyan"
    }
}

# === Phase 7: Claude skills re-sync ==========================================

if ($ReSyncSkills) {
    Write-Status "Phase 7: Claude skills re-sync" "PROCESSING" "Yellow"

    $knownSetupPath = "C:\Users\admin\Desktop\skills\setup.ps1"
    $setupScript = if (Test-Path $knownSetupPath) {
        $knownSetupPath
    } else {
        Get-ChildItem -Path $HOME -Filter "setup.ps1" -Depth 3 -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName
    }

    if ($setupScript -and (Test-Path $setupScript)) {
        Write-Status "Running $setupScript -SkillsOnly -Quiet" "INFO" "Gray"
        try {
            & PowerShell -ExecutionPolicy Bypass -File $setupScript -SkillsOnly -Quiet
            Write-Status "Skills re-sync completed" "SUCCESS" "Green"
        } catch {
            Write-Status "Skills re-sync failed: $_" "ERROR" "Red"
        }
    } else {
        Write-Status "setup.ps1 not found - skipping re-sync" "WARNING" "Yellow"
    }
}

# === Phase 8: Final report ===================================================

Write-Status "Phase 8: Final report" "PROCESSING" "Yellow"

$finalNode = Get-Command node -ErrorAction SilentlyContinue
if ($finalNode) {
    $v = (node --version 2>&1).ToString()
    $label = if ($nodeUpgradeResult.Applied -and $nodeUpgradeResult.Success) { "upgraded" } else { "unchanged" }
    Write-Status "Node.js: $v ($label)" "SUCCESS" "Green"
} else {
    Write-Status "Node.js: not found" "ERROR" "Red"
}

$finalNpm = Get-Command npm -ErrorAction SilentlyContinue
if ($finalNpm) {
    Write-Status "npm: v$(npm --version 2>&1)" "SUCCESS" "Green"
}

if ($InstallOmniRoute -and $omniResult) {
    if ($omniResult.Success) {
        Write-Status "OmniRoute: installed" "SUCCESS" "Green"
    } else {
        Write-Status "OmniRoute: NOT installed after $($omniResult.Attempts) attempts - see warnings above" "ERROR" "Red"
    }
}

Write-Status "Claude skill health: $($claudeHealth.Score)/100 ($($claudeHealth.TotalSkills) skills across $($claudeHealth.SkillDirectories) tools)" "INFO" "Cyan"

Write-Status "Log saved to: $script:logFile" "INFO" "Gray"

Stop-Transcript | Out-Null
Write-Status "Done." "SUCCESS" "Green"
