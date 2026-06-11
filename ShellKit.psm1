# ==================================
# ShellKit.psm1
# PowerShell module entrypoint
# ==================================

$moduleRoot = Split-Path -Parent $MyInvocation.MyCommand.Path

$scriptFiles = @(
    'calculator.ps1',
    'tools.ps1',
    'text.ps1',
    'network.ps1',
    'archive.ps1',
    'help.ps1'
)

foreach ($scriptFile in $scriptFiles) {
    $path = Join-Path $moduleRoot $scriptFile
    if (Test-Path $path) {
        . $path
    }
    else {
        Write-Warning "无法加载脚本: $path"
    }
}
