# ==================================
# tools.ps1
# 🛠️ 常用开发工具集 (PowerShell 规范命名)
# ==================================

<#
.SYNOPSIS
    ShellKit 工具集 - 日常开发必备
    所有函数遵循 PowerShell Verb-Noun 命名规范

.DESCRIPTION
    包含以下工具类别：
    • VSCode 快捷命令
    • 系统管理工具
    • 端口 / 进程工具
    • 文件操作工具
    • 编程辅助工具

.NOTES
    删除了有风险的命令：
    ❌ kill-dir (太危险，容易误删整个盘)
    ❌ clean-all (一手滑可能删除缓存导致程序崩溃)
#>

$script:YiaobangToolsModuleRoot = if ($PSScriptRoot) {
    $PSScriptRoot
}
else {
    Split-Path -Parent $MyInvocation.MyCommand.Path
}

# ================================
# VSCode / Editor 快捷命令
# ================================

function Open-VSCode {
<#
.SYNOPSIS
    用 VSCode 打开当前目录

.EXAMPLE
    Open-VSCode
    c.           # 别名
#>
    code .
}
Set-Alias -Name "c." -Value Open-VSCode
Set-Alias -Name "vscode" -Value Open-VSCode

function Open-Explorer {
<#
.SYNOPSIS
    用资源管理器打开当前目录

.EXAMPLE
    Open-Explorer
    e.           # 别名
#>
    explorer .
}
Set-Alias -Name "e." -Value Open-Explorer

function Edit-Profile {
<#
.SYNOPSIS
    打开 PowerShell Profile 进行编辑

.EXAMPLE
    Edit-Profile
    profile      # 别名
#>
    code $PROFILE
}
Set-Alias -Name "profile" -Value Edit-Profile

function Edit-Tools {
<#
.SYNOPSIS
    打开 tools.ps1 进行编辑

.EXAMPLE
    Edit-Tools
    toolbox      # 别名
#>
    code (Join-Path $script:YiaobangToolsModuleRoot 'tools.ps1')
}
Set-Alias -Name "toolbox" -Value Edit-Tools

function Edit-Calculator {
<#
.SYNOPSIS
    打开 calculator.ps1 进行编辑

.EXAMPLE
    Edit-Calculator
    calcbox      # 别名
#>
    $calculatorPath = Join-Path $script:YiaobangToolsModuleRoot 'calculator.ps1'
    code $calculatorPath
}
Set-Alias -Name "calcbox" -Value Edit-Calculator

function Edit-Help {
<#
.SYNOPSIS
    打开 help.ps1 进行编辑

.EXAMPLE
    Edit-Help
    helpbox      # 别名
#>
    code (Join-Path $script:YiaobangToolsModuleRoot 'help.ps1')
}
Set-Alias -Name "helpbox" -Value Edit-Help

# ================================
# 系统管理工具
# ================================

function Update-Profile {
<#
.SYNOPSIS
    重新加载 PowerShell 配置

.EXAMPLE
    Update-Profile
    reload      # 别名
#>
    . $PROFILE
    Write-Host "✓ Profile 已重新加载" -ForegroundColor Green
}
Set-Alias -Name "reload" -Value Update-Profile
Set-Alias -Name "Reload-Profile" -Value Update-Profile

function Get-CommandPath {
<#
.SYNOPSIS
    查看命令的路径和类型

.PARAMETER Command
    命令名称

.EXAMPLE
    Get-CommandPath python
    which node           # 别名
#>
    param([string]$Command)

    Get-Command $Command -ErrorAction SilentlyContinue |
    Select-Object -Property CommandType, Source
}
Set-Alias -Name "which" -Value Get-CommandPath

function Test-Network {
<#
.SYNOPSIS
    快速检查网络连接

.EXAMPLE
    Test-Network
    online      # 别名
#>
    if (Test-Connection -ComputerName 1.1.1.1 -Count 1 -Quiet) {
        Write-Host "🌐 网络畅通" -ForegroundColor Green
    } else {
        Write-Host "❌ 网络断开" -ForegroundColor Red
    }
}
Set-Alias -Name "online" -Value Test-Network

# ================================
# 目录操作工具
# ================================

function New-Directory {
<#
.SYNOPSIS
    创建目录并直接进入

.DESCRIPTION
    相当于 Linux: mkdir <dir> && cd <dir>

.PARAMETER Folder
    目录名称

.EXAMPLE
    New-Directory myproject
    take test/subfolder      # 别名
    mkcd my-app              # 别名
#>
    param([string]$Folder)

    if ([string]::IsNullOrEmpty($Folder)) {
        Write-Host "💡 用法: New-Directory <目录名>" -ForegroundColor Cyan
        return
    }

    New-Item -ItemType Directory -Force -Path $Folder | Out-Null
    Set-Location $Folder
    Write-Host "✓ 已创建并进入: $(Get-Location)" -ForegroundColor Green
}

# 别名
Set-Alias -Name "take" -Value New-Directory
Set-Alias -Name "mkcd" -Value New-Directory

function Get-DirectorySize {
<#
.SYNOPSIS
    查看当前目录各文件夹大小

.DESCRIPTION
    显示子目录的总大小，按降序排列

.EXAMPLE
    Get-DirectorySize
    du               # 别名
#>
    Write-Host "🔍 正在计算各文件夹大小..." -ForegroundColor Cyan

    Get-ChildItem -Directory -ErrorAction SilentlyContinue |
    ForEach-Object {
        $size = (Get-ChildItem $_.FullName -Recurse -File -ErrorAction SilentlyContinue |
        Measure-Object -Property Length -Sum).Sum

        [PSCustomObject]@{
            "文件夹"    = $_.Name
            "大小(MB)" = [Math]::Round($size / 1MB, 2)
            "大小(GB)" = [Math]::Round($size / 1GB, 2)
        }
    } |
    Sort-Object "大小(MB)" -Descending |
    Format-Table -AutoSize
}
Set-Alias -Name "du" -Value Get-DirectorySize

# ================================
# 端口 / 进程工具
# ================================

function Get-PortInfo {
<#
.SYNOPSIS
    查看端口占用情况

.PARAMETER Port
    端口号

.EXAMPLE
    Get-PortInfo 8080
    port 3000            # 别名
#>
    param([int]$Port)

    if ($Port -eq 0) {
        Write-Host "💡 用法: Get-PortInfo <端口号>" -ForegroundColor Cyan
        return
    }

    $connection = Get-NetTCPConnection -LocalPort $Port -ErrorAction SilentlyContinue

    if ($connection) {
        $proc = Get-Process -Id $connection.OwningProcess -ErrorAction SilentlyContinue
        Write-Host "端口 $Port 被占用:" -ForegroundColor Yellow
        Write-Host "  • 进程: $($proc.ProcessName)" -ForegroundColor White
        Write-Host "  • PID: $($connection.OwningProcess)" -ForegroundColor Gray
        Write-Host "  • 状态: $($connection.State)" -ForegroundColor Gray
    } else {
        Write-Host "✓ 端口 $Port 未被占用" -ForegroundColor Green
    }
}
Set-Alias -Name "port" -Value Get-PortInfo

function Stop-Port {
<#
.SYNOPSIS
    强制释放被占用的端口

.PARAMETER Port
    端口号

.EXAMPLE
    Stop-Port 8080
    kill-port 3000      # 别名
#>
    param([int]$Port)

    if ($Port -eq 0) {
        Write-Host "💡 用法: Stop-Port <端口号>" -ForegroundColor Cyan
        return
    }

    $connection = Get-NetTCPConnection -LocalPort $Port -ErrorAction SilentlyContinue

    if ($connection) {
        try {
            $proc = Get-Process -Id $connection.OwningProcess
            Stop-Process -Id $connection.OwningProcess -Force
            Write-Host "✓ 已释放端口 $Port (关闭进程: $($proc.ProcessName))" -ForegroundColor Green
        } catch {
            Write-Host "❌ 释放失败，请尝试以管理员身份运行" -ForegroundColor Red
        }
    } else {
        Write-Host "✓ 端口 $Port 未被占用" -ForegroundColor Green
    }
}
Set-Alias -Name "kill-port" -Value Stop-Port

function Get-ProcessInfo {
<#
.SYNOPSIS
    查看进程的详细信息

.PARAMETER PID
    进程 ID

.EXAMPLE
    Get-ProcessInfo 1284
    pid-info 8080        # 别名
#>
    param(
        [Parameter(Position = 0)]
        [Alias('PID')]
        [int]$ProcessId
    )

    if ($ProcessId -eq 0) {
        Write-Host "💡 用法: Get-ProcessInfo <PID号>" -ForegroundColor Cyan
        return
    }

    $proc = Get-Process -Id $ProcessId -ErrorAction SilentlyContinue

    if ($proc) {
        Write-Host "📊 进程 [$($proc.ProcessName)] 的详细信息：" -ForegroundColor Cyan
        Write-Host "  • PID: $($proc.Id)" -ForegroundColor White
        Write-Host "  • 内存: $([Math]::Round($proc.WorkingSet64 / 1MB, 2)) MB" -ForegroundColor Yellow
        Write-Host "  • CPU 时间: $([Math]::Round($proc.TotalProcessorTime.TotalSeconds, 2)) 秒" -ForegroundColor Yellow
        Write-Host "  • 路径: $(if ($proc.Path) { $proc.Path } else { '[系统进程]' })" -ForegroundColor Gray
    } else {
        Write-Host "❌ 未找到 PID $ProcessId 的进程" -ForegroundColor Red
    }
}
Set-Alias -Name "pid-info" -Value Get-ProcessInfo

# ================================
# 文件操作工具
# ================================

function Backup-File {
<#
.SYNOPSIS
    备份文件

.DESCRIPTION
    自动添加时间戳后缀，生成 .bak 文件

.PARAMETER File
    文件路径

.EXAMPLE
    Backup-File config.json
    bak app.py                # 别名
#>
    param([string]$File)

    if ([string]::IsNullOrEmpty($File)) {
        Write-Host "💡 用法: Backup-File <文件名>" -ForegroundColor Cyan
        return
    }

    if (Test-Path $File) {
        $timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
        $backup = "$File.$timestamp.bak"
        Copy-Item $File $backup
        Write-Host "✓ 已备份: $backup" -ForegroundColor Green
    } else {
        Write-Host "❌ 找不到文件: $File" -ForegroundColor Red
    }
}
Set-Alias -Name "bak" -Value Backup-File

function Expand-ArchiveFile {
<#
.SYNOPSIS
    自动解压缩文件

.DESCRIPTION
    支持：.zip, .7z, .rar, .tar.gz, .tar

.PARAMETER File
    压缩包文件名

.EXAMPLE
    Expand-ArchiveFile archive.zip
    extract backup.7z            # 别名
#>
    param([string]$File)

    if ([string]::IsNullOrEmpty($File)) {
        Write-Host "💡 用法: Expand-ArchiveFile <压缩包文件>" -ForegroundColor Cyan
        return
    }

    if (-not (Test-Path $File)) {
        Write-Host "❌ 找不到文件: $File" -ForegroundColor Red
        return
    }

    switch -Regex ($File.ToLower()) {
        '\.zip$' {
            Expand-Archive -Path $File -DestinationPath . -Force
            Write-Host "✓ ZIP 解压完成" -ForegroundColor Green
        }
        '\.7z$' {
            & 7z x $File
            Write-Host "✓ 7Z 解压完成" -ForegroundColor Green
        }
        '\.rar$' {
            & 7z x $File
            Write-Host "✓ RAR 解压完成" -ForegroundColor Green
        }
        '\.tar\.gz$|\.tgz$' {
            tar -zxvf $File
            Write-Host "✓ TAR.GZ 解压完成" -ForegroundColor Green
        }
        '\.tar$' {
            tar -xvf $File
            Write-Host "✓ TAR 解压完成" -ForegroundColor Green
        }
        default {
            Write-Host "❌ 不支持该文件格式: $File" -ForegroundColor Red
        }
    }
}
Set-Alias -Name "extract" -Value Expand-ArchiveFile

# ================================
# 进制转换工具
# ================================

function ConvertTo-Hexadecimal {
<#
.SYNOPSIS
    十进制转十六进制

.EXAMPLE
    ConvertTo-Hexadecimal 255
    hex 16                        # 别名
#>
    param([int]$num)
    "0x{0:X}" -f $num
}
Set-Alias -Name "hex" -Value ConvertTo-Hexadecimal

function ConvertTo-Binary {
<#
.SYNOPSIS
    十进制转二进制

.EXAMPLE
    ConvertTo-Binary 8
    bin 255           # 别名
#>
    param([int]$num)
    [Convert]::ToString($num, 2)
}
Set-Alias -Name "bin" -Value ConvertTo-Binary

# ================================
# 哈希 / ID 工具
# ================================

function Get-FileHashValue {
<#
.SYNOPSIS
    计算文件哈希值

.DESCRIPTION
    默认返回小写哈希字符串。使用 -Detailed 返回 Get-FileHash 的完整对象。

.PARAMETER Path
    文件路径，支持管道输入。

.PARAMETER Algorithm
    哈希算法，默认 SHA256。

.EXAMPLE
    Get-FileHashValue .\app.zip
    hash .\app.zip -Algorithm MD5
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true)]
        [Alias('FullName')]
        [string[]]$Path,

        [Parameter(Position = 1)]
        [ValidateSet('SHA1', 'SHA256', 'SHA384', 'SHA512', 'MD5')]
        [string]$Algorithm = 'SHA256',

        [switch]$Detailed
    )

    process {
        foreach ($item in $Path) {
            $resolvedPaths = Resolve-Path -LiteralPath $item -ErrorAction Stop
            foreach ($resolvedPath in $resolvedPaths) {
                $result = Get-FileHash -LiteralPath $resolvedPath.Path -Algorithm $Algorithm
                if ($Detailed) {
                    $result
                }
                else {
                    $result.Hash.ToLowerInvariant()
                }
            }
        }
    }
}
Set-Alias -Name "hash" -Value Get-FileHashValue

function Get-SHA256Hash {
<#
.SYNOPSIS
    计算文件 SHA256

.EXAMPLE
    sha256 .\app.zip
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true)]
        [Alias('FullName')]
        [string[]]$Path,

        [switch]$Detailed
    )

    process {
        Get-FileHashValue -Path $Path -Algorithm SHA256 -Detailed:$Detailed
    }
}
Set-Alias -Name "sha256" -Value Get-SHA256Hash

function Get-MD5Hash {
<#
.SYNOPSIS
    计算文件 MD5

.EXAMPLE
    md5 .\app.zip
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true)]
        [Alias('FullName')]
        [string[]]$Path,

        [switch]$Detailed
    )

    process {
        Get-FileHashValue -Path $Path -Algorithm MD5 -Detailed:$Detailed
    }
}
Set-Alias -Name "md5" -Value Get-MD5Hash

function Get-SHA1Hash {
<#
.SYNOPSIS
    计算文件 SHA1

.EXAMPLE
    sha1 .\app.zip
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true)]
        [Alias('FullName')]
        [string[]]$Path,

        [switch]$Detailed
    )

    process {
        Get-FileHashValue -Path $Path -Algorithm SHA1 -Detailed:$Detailed
    }
}
Set-Alias -Name "sha1" -Value Get-SHA1Hash

function Get-StringHash {
<#
.SYNOPSIS
    计算字符串哈希值

.DESCRIPTION
    使用 UTF-8 编码计算字符串哈希。默认算法为 SHA256。

.EXAMPLE
    strhash "hello"
    Get-StringHash "hello" -Algorithm MD5
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [AllowEmptyString()]
        [string[]]$Text,

        [Parameter(Position = 1)]
        [ValidateSet('SHA1', 'SHA256', 'SHA384', 'SHA512', 'MD5')]
        [string]$Algorithm = 'SHA256',

        [switch]$Detailed
    )

    process {
        foreach ($value in $Text) {
            $hasher = [System.Security.Cryptography.HashAlgorithm]::Create($Algorithm)
            try {
                $bytes = [System.Text.Encoding]::UTF8.GetBytes($value)
                $hashBytes = $hasher.ComputeHash($bytes)
                $hashText = ($hashBytes | ForEach-Object { $_.ToString('x2') }) -join ''

                if ($Detailed) {
                    [PSCustomObject]@{
                        Algorithm = $Algorithm
                        Text      = $value
                        Hash      = $hashText
                    }
                }
                else {
                    $hashText
                }
            }
            finally {
                if ($hasher) {
                    $hasher.Dispose()
                }
            }
        }
    }
}
Set-Alias -Name "strhash" -Value Get-StringHash

function New-GuidText {
<#
.SYNOPSIS
    生成 GUID/UUID 字符串

.PARAMETER NoHyphen
    输出不带连字符的 32 位格式。

.PARAMETER Braces
    输出带花括号的格式。

.PARAMETER Upper
    输出大写。

.EXAMPLE
    guid
    uuid -NoHyphen
    New-GuidText -Braces -Upper
#>
    [CmdletBinding(DefaultParameterSetName = 'Default')]
    param(
        [Parameter(ParameterSetName = 'NoHyphen')]
        [switch]$NoHyphen,

        [Parameter(ParameterSetName = 'Braces')]
        [switch]$Braces,

        [switch]$Upper
    )

    $format = if ($NoHyphen) {
        'N'
    }
    elseif ($Braces) {
        'B'
    }
    else {
        'D'
    }

    $value = [guid]::NewGuid().ToString($format)
    if ($Upper) {
        return $value.ToUpperInvariant()
    }

    return $value
}
Set-Alias -Name "guid" -Value New-GuidText
Set-Alias -Name "uuid" -Value New-GuidText
