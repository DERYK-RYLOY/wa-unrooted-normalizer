# Build the flashable Magisk zip for WhatsApp Unrooted Normalizer (Windows).
# Usage: pwsh scripts/build.ps1 [-Version 1.1.0]
param(
    [string]$Version = ""
)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $PSScriptRoot
$ModDir = Join-Path $Root "module"
$Dist = Join-Path $Root "dist"

if (-not $Version) {
    $propLine = Select-String -Path (Join-Path $ModDir "module.prop") -Pattern '^version=' | Select-Object -First 1
    if (-not $propLine) { throw "module/module.prop missing version=" }
    $Version = ($propLine.Line -replace '^version=', '') -replace '^v', '' -replace ' .*$', ''
}

$Name = "WA-Unrooted-Normalizer-v$Version.zip"
$Out = Join-Path $Dist $Name

if (-not (Test-Path (Join-Path $ModDir "module.prop"))) { throw "module/module.prop not found" }
if (-not (Test-Path (Join-Path $ModDir "META-INF\com\google\android\update-binary"))) { throw "META-INF update-binary missing" }

New-Item -ItemType Directory -Force -Path $Dist | Out-Null
if (Test-Path $Out) { Remove-Item $Out -Force }

# tar.exe (bsdtar) writes a zip when the -a flag is present and .zip extension is used.
# Run from inside module/ with explicit item names so zip has no top-level folder.
Push-Location $ModDir
try {
    $items = Get-ChildItem -Force | Where-Object { $_.Name -notlike '.*' } | ForEach-Object { $_.Name }
    & tar.exe -a -c -f $Out @items
    if ($LASTEXITCODE -ne 0) { throw "tar.exe failed with exit code $LASTEXITCODE" }
} finally {
    Pop-Location
}

$hash = (Get-FileHash $Out -Algorithm SHA256).Hash.ToLower()
$size = (Get-Item $Out).Length
Write-Host "Built:  $Out"
Write-Host "Size:   $size bytes"
Write-Host "SHA256: $hash"
