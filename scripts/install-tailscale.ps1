$ErrorActionPreference = "Stop"

if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    throw "winget is required to install Tailscale."
}

Write-Host "Installing Tailscale..."
winget install --id Tailscale.Tailscale --exact --accept-package-agreements --accept-source-agreements

$tailscale = "C:\Program Files\Tailscale\tailscale.exe"
if (-not (Test-Path -LiteralPath $tailscale)) {
    throw "Tailscale CLI not found at $tailscale after installation."
}

Write-Host ""
Write-Host "Starting Tailscale login..."
& $tailscale up

Write-Host ""
Write-Host "After login, run this in an Administrator PowerShell:"
Write-Host '  & "C:\Program Files\Tailscale\tailscale.exe" funnel --bg 8787'
