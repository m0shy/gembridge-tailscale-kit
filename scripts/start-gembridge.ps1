param(
    [Parameter(Mandatory = $true)]
    [string]$Workspace,

    [Parameter(Mandatory = $false)]
    [string]$HomeDir = "",

    [Parameter(Mandatory = $false)]
    [ValidateSet("power", "standard", "readonly")]
    [string]$Mode = "power"
)

$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent

if (-not (Test-Path -LiteralPath $Workspace)) {
    throw "Workspace not found: $Workspace"
}

if ([string]::IsNullOrWhiteSpace($HomeDir)) {
    $HomeDir = Join-Path $root "data"
}

# Make the Tailscale CLI visible to GemBridge's URL auto-detection.
$tailscaleDir = "C:\Program Files\Tailscale"
if (Test-Path -LiteralPath $tailscaleDir) {
    $env:PATH = "$tailscaleDir;$env:PATH"
}

Write-Host "GemBridge root : $root"
Write-Host "Workspace      : $Workspace"
Write-Host "Home           : $HomeDir"
Write-Host "Mode           : $Mode"
Write-Host ""

$upArgs = @("up", "--home", $HomeDir, "--workspace", $Workspace, "--tunnel", "none")
if ($Mode -eq "standard") {
    $upArgs += "--standard"
} elseif ($Mode -eq "readonly") {
    $upArgs += "--read-only"
}

& uvx --from $root gembridge @upArgs
