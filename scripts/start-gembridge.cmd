@echo off
chcp 65001 >nul
setlocal
set "ROOT=%~dp0"
if "%~1"=="" (
  echo Usage: start-gembridge.cmd "C:\path\to\your-project" [power^|standard^|readonly]
  pause
  exit /b 1
)
if "%~2"=="" (
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%ROOT%start-gembridge.ps1" -Workspace "%~1"
) else (
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%ROOT%start-gembridge.ps1" -Workspace "%~1" -Mode "%~2"
)
pause
