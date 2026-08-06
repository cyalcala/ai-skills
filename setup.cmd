@echo off
:: ai-skills setup launcher for Windows
:: Double-click this file or run from cmd.exe
:: Detects Git Bash or falls back to PowerShell

where bash >nul 2>&1 && (
  echo Using Git Bash...
  bash "%~dp0setup.sh" %*
  goto :done
)

echo Using PowerShell...
powershell -ExecutionPolicy Bypass -File "%~dp0setup.ps1" %*

:done
pause
