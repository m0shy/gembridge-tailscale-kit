param(
    [Parameter(Mandatory = $false)]
    [string]$HomeDir = ""
)

$ErrorActionPreference = "Continue"
$root = Split-Path $PSScriptRoot -Parent

if ([string]::IsNullOrWhiteSpace($HomeDir)) {
    $HomeDir = Join-Path $root "data"
}

Write-Host "=== GemBridge status ==="
& uvx --from $root gembridge status --home $HomeDir

Write-Host ""
Write-Host "=== Tailscale Funnel status ==="
$tailscale = "C:\Program Files\Tailscale\tailscale.exe"
if (Test-Path -LiteralPath $tailscale) {
    & $tailscale funnel status
} else {
    Write-Host "Tailscale CLI not found at $tailscale"
}
