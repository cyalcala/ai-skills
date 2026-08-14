param(
    [Parameter(Mandatory=$true)]
    [ValidateSet("agent-skills", "superpowers")]
    [string]$System
)

$settingsPath = "$env:USERPROFILE\.claude\settings.json"
$settings = Get-Content $settingsPath -Raw | ConvertFrom-Json

$hooks = $settings.hooks.SessionStart[0].hooks[0]

switch ($System) {
    "agent-skills" {
        $hooks.command = "node `"$env:USERPROFILE/.claude/agent-skills/session-start-hook.mjs`""
        Write-Host "Switched to agent-skills (addyosmani). Next session will use using-agent-skills."
    }
    "superpowers" {
        $hooks.command = "node `"$env:USERPROFILE/.claude/superpowers/session-start-hook.mjs`""
        Write-Host "Switched to superpowers (obra). Next session will use using-superpowers."
    }
}

$settings | ConvertTo-Json -Depth 10 | Set-Content $settingsPath -Encoding utf8
Write-Host "Updated: $settingsPath"
