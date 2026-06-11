[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$manifestPath = Join-Path $root 'ShellKit.psd1'
$testPath = Join-Path $root 'tests\ShellKit.Tests.ps1'

if (-not (Test-Path -LiteralPath $manifestPath)) {
    throw "Module manifest not found: $manifestPath"
}

if (-not (Test-Path -LiteralPath (Join-Path $root 'LICENSE'))) {
    throw "Root LICENSE is missing."
}

if (-not (Test-Path -LiteralPath (Join-Path $root 'README.md'))) {
    throw "Root README.md is missing."
}

Write-Host "Testing module manifest..." -ForegroundColor Cyan
$manifest = Test-ModuleManifest -Path $manifestPath
Write-Host "  $($manifest.Name) $($manifest.Version) [$($manifest.Guid)]" -ForegroundColor Gray

Write-Host "Running smoke tests..." -ForegroundColor Cyan
& $testPath -ManifestPath $manifestPath

Write-Host "Build checks passed." -ForegroundColor Green
