param(
    [Parameter(Mandatory = $false)]
    [string]$HomeDir = ""
)

$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent

if ([string]::IsNullOrWhiteSpace($HomeDir)) {
    $HomeDir = Join-Path $root "data"
}

& uvx --from $root gembridge stop --home $HomeDir
