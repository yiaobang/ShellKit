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

$script:KitModuleRoot = if ($PSScriptRoot) {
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
    code (Join-Path $script:KitModuleRoot 'tools.ps1')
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
    $calculatorPath = Join-Path $script:KitModuleRoot 'calculator.ps1'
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
    code (Join-Path $script:KitModuleRoot 'help.ps1')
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
    param([int]$Port)

    if ($Port -eq 0) {
        Write-Host "💡 用法: Get-PortInfo <端口号>" -ForegroundColor Cyan
        return
    }

    $connections = @(Get-NetTCPConnection -LocalPort $Port -ErrorAction SilentlyContinue)
    if ($connections.Count -eq 0) {
        Write-Host "✓ 端口 $Port 未被占用" -ForegroundColor Green
        return
    }

    Write-Host "端口 $Port 被占用:" -ForegroundColor Yellow
    $pids = @($connections | Select-Object -ExpandProperty OwningProcess -Unique)
    foreach ($procId in $pids) {
        $proc = Get-Process -Id $procId -ErrorAction SilentlyContinue
        $states = @($connections | Where-Object { $_.OwningProcess -eq $procId } | Select-Object -ExpandProperty State -Unique) -join ', '
        Write-Host "  • 进程: $(if ($proc) { $proc.ProcessName } else { '[未知]' })  PID: $procId  状态: $states" -ForegroundColor White
    }
}
Set-Alias -Name "port" -Value Get-PortInfo

function Stop-Port {
    param([int]$Port)

    if ($Port -eq 0) {
        Write-Host "💡 用法: Stop-Port <端口号>" -ForegroundColor Cyan
        return
    }

    $connections = @(Get-NetTCPConnection -LocalPort $Port -ErrorAction SilentlyContinue)
    if ($connections.Count -eq 0) {
        Write-Host "✓ 端口 $Port 未被占用" -ForegroundColor Green
        return
    }

    $pids = @($connections | Select-Object -ExpandProperty OwningProcess -Unique)
    foreach ($procId in $pids) {
        try {
            $proc = Get-Process -Id $procId -ErrorAction Stop
            Stop-Process -Id $procId -Force -ErrorAction Stop
            Write-Host "✓ 已释放端口 $Port (关闭进程: $($proc.ProcessName), PID: $procId)" -ForegroundColor Green
        } catch {
            Write-Host "❌ 释放 PID $procId 失败，请尝试以管理员身份运行" -ForegroundColor Red
        }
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
# ================================
# 进制转换工具
# ================================

function ConvertFrom-BaseInput {
    param([Parameter(Mandatory = $true)][string]$Value)

    $s = $Value.Trim().Replace('_', '')
    if ($s -match '^(?i)bin\(([-+]?[01]+)\)$')       { return [Convert]::ToInt64($Matches[1], 2) }
    if ($s -match '^(?i)oct\(([-+]?[0-7]+)\)$')      { return [Convert]::ToInt64($Matches[1], 8) }
    if ($s -match '^(?i)hex\(([-+]?[0-9a-f]+)\)$')   { return [Convert]::ToInt64($Matches[1], 16) }
    if ($s -match '^(?i)dec\(([-+]?\d+)\)$')         { return [long]$Matches[1] }

    $sign = 1L
    if ($s.StartsWith('-')) { $sign = -1L; $s = $s.Substring(1) }
    elseif ($s.StartsWith('+')) { $s = $s.Substring(1) }

    if ($s -match '^(?i)0x([0-9a-f]+)$') { return $sign * [Convert]::ToInt64($Matches[1], 16) }
    if ($s -match '^(?i)0b([01]+)$')     { return $sign * [Convert]::ToInt64($Matches[1], 2) }
    if ($s -match '^(?i)0o([0-7]+)$')    { return $sign * [Convert]::ToInt64($Matches[1], 8) }
    if ($s -match '^\d+$')               { return $sign * [long]$s }

    throw "无法识别的数字格式: $Value（支持十进制、0x/0b/0o 前缀，或 bin()/hex()）"
}

function Format-BaseOutput {
    param([long]$Number, [int]$ToBase)

    $prefix = if ($Number -lt 0) { '-' } else { '' }
    $absVal = [Math]::Abs($Number)
    switch ($ToBase) {
        2  { return "${prefix}0b$([Convert]::ToString($absVal, 2))" }
        8  { return "${prefix}0o$([Convert]::ToString($absVal, 8))" }
        10 { return "$Number" }
        16 { return "${prefix}0x$([Convert]::ToString($absVal, 16).ToUpperInvariant())" }
        default { throw "目标进制仅支持 2 / 8 / 10 / 16" }
    }
}

function ConvertTo-Hexadecimal {
    [CmdletBinding()]
    param([Parameter(Mandatory = $true, Position = 0)][string]$Value)
    Format-BaseOutput (ConvertFrom-BaseInput $Value) 16
}
Set-Alias -Name "hex" -Value ConvertTo-Hexadecimal

function ConvertTo-Binary {
    [CmdletBinding()]
    param([Parameter(Mandatory = $true, Position = 0)][string]$Value)
    Format-BaseOutput (ConvertFrom-BaseInput $Value) 2
}
Set-Alias -Name "bin" -Value ConvertTo-Binary

function ConvertTo-Decimal {
    [CmdletBinding()]
    param([Parameter(Mandatory = $true, Position = 0)][string]$Value)
    ConvertFrom-BaseInput $Value
}
Set-Alias -Name "dec" -Value ConvertTo-Decimal

function Convert-NumberBase {
<#
.SYNOPSIS
    通用进制转换，支持无引号前缀或引号箭头写法。
.EXAMPLE
    base 0b110 16
    base 255 bin
    base "bin(110)->hex"
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)][string]$InputText,
        [Parameter(Position = 1)][string]$To
    )

    if (-not $To -and $InputText -match '^(.+?)\s*->\s*(.+)$') {
        $InputText = $Matches[1].Trim()
        $To = $Matches[2].Trim()
    }

    $num = ConvertFrom-BaseInput $InputText
    if ([string]::IsNullOrWhiteSpace($To)) {
        return [PSCustomObject]@{
            Dec = "$num"
            Hex = Format-BaseOutput $num 16
            Bin = Format-BaseOutput $num 2
            Oct = Format-BaseOutput $num 8
        }
    }

    $targetBase = switch ($To.ToLowerInvariant()) {
        { $_ -in @('2', 'b', 'bin') }  { 2 }
        { $_ -in @('8', 'o', 'oct') }  { 8 }
        { $_ -in @('10', 'd', 'dec') } { 10 }
        { $_ -in @('16', 'x', 'hex') } { 16 }
        default { throw "不支持的目标进制: $To（可用 2/8/10/16 或 bin/oct/dec/hex）" }
    }

    Format-BaseOutput $num $targetBase
}
Set-Alias -Name "base" -Value Convert-NumberBase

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

# ================================
# 目录 / 系统补充
# ================================

function Enter-Home {
<#
.SYNOPSIS
    回到用户主目录

.EXAMPLE
    ~
#>
    Set-Location -Path $HOME
}
Set-Alias -Name "~" -Value Enter-Home

function Set-LocationUp {
<#
.SYNOPSIS
    向上跳 n 级目录

.PARAMETER Level
    上跳层数，默认 1

.EXAMPLE
    up
    up 3          # 别名
#>
    [CmdletBinding()]
    param(
        [Parameter(Position = 0)]
        [ValidateRange(1, 100)]
        [int]$Level = 1
    )

    $path = (Get-Location).Path
    for ($i = 0; $i -lt $Level; $i++) {
        $parent = Split-Path -Path $path -Parent
        if ([string]::IsNullOrEmpty($parent)) { break }
        $path = $parent
    }

    Set-Location -Path $path
    Write-Host "✓ $(Get-Location)" -ForegroundColor Green
}
Set-Alias -Name "up" -Value Set-LocationUp

function Get-SystemOverview {
<#
.SYNOPSIS
    系统概览：系统版本、CPU、内存、磁盘、运行时长

.EXAMPLE
    sys
#>
    [CmdletBinding()]
    param()

    $os = Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction SilentlyContinue
    $cpu = Get-CimInstance -ClassName Win32_Processor -ErrorAction SilentlyContinue | Select-Object -First 1

    Write-Host ""
    Write-Host "  机器    $env:COMPUTERNAME" -ForegroundColor White

    if ($os) {
        Write-Host "  系统    $($os.Caption.Trim())  $($os.Version)" -ForegroundColor White

        $uptime = (Get-Date) - $os.LastBootUpTime
        Write-Host ("  运行    {0} 天 {1} 小时 {2} 分" -f $uptime.Days, $uptime.Hours, $uptime.Minutes) -ForegroundColor White

        $totalGb = [Math]::Round($os.TotalVisibleMemorySize / 1MB, 1)
        $freeGb = [Math]::Round($os.FreePhysicalMemory / 1MB, 1)
        Write-Host "  内存    $totalGb GB，可用 $freeGb GB" -ForegroundColor White
    }

    if ($cpu) {
        Write-Host "  CPU     $($cpu.Name.Trim())  $($cpu.NumberOfCores) 核 $($cpu.NumberOfLogicalProcessors) 线程" -ForegroundColor White
    }

    $disks = @(Get-CimInstance -ClassName Win32_LogicalDisk -Filter "DriveType=3" -ErrorAction SilentlyContinue)
    foreach ($disk in $disks) {
        $freeGb = [Math]::Round($disk.FreeSpace / 1GB, 1)
        $sizeGb = [Math]::Round($disk.Size / 1GB, 1)
        $usedPercent = if ($disk.Size -gt 0) { [Math]::Round(($disk.Size - $disk.FreeSpace) / $disk.Size * 100) } else { 0 }
        Write-Host ("  磁盘    {0} {1}/{2} GB  已用 {3}%" -f $disk.DeviceID, $freeGb, $sizeGb, $usedPercent) -ForegroundColor White
    }

    Write-Host ""
}
Set-Alias -Name "sys" -Value Get-SystemOverview

function New-Password {
<#
.SYNOPSIS
    生成强密码，保证包含大小写字母、数字和符号

.PARAMETER Length
    密码长度，默认 16

.PARAMETER NoSymbol
    不包含特殊符号

.EXAMPLE
    pass 20

.EXAMPLE
    pass 12 -NoSymbol
#>
    [CmdletBinding()]
    param(
        [Parameter(Position = 0)]
        [ValidateRange(4, 256)]
        [int]$Length = 16,

        [switch]$NoSymbol
    )

    $sets = @(
        'abcdefghijkmnopqrstuvwxyz',
        'ABCDEFGHJKLMNPQRSTUVWXYZ',
        '23456789'
    )
    if (-not $NoSymbol) {
        $sets += '!@#$%^&*-_=+?'
    }

    $alphabet = -join $sets
    $bytes = New-SecureRandomBytes -Count ($Length + $sets.Count)

    $chars = New-Object 'System.Collections.Generic.List[char]'
    for ($i = 0; $i -lt $sets.Count; $i++) {
        $set = $sets[$i]
        $chars.Add($set[$bytes[$i] % $set.Length])
    }

    for ($i = $sets.Count; $i -lt $bytes.Length -and $chars.Count -lt $Length; $i++) {
        $chars.Add($alphabet[$bytes[$i] % $alphabet.Length])
    }

    $shuffleBytes = New-SecureRandomBytes -Count $Length
    for ($i = $Length - 1; $i -gt 0; $i--) {
        $j = $shuffleBytes[$i] % ($i + 1)
        $swap = $chars[$i]
        $chars[$i] = $chars[$j]
        $chars[$j] = $swap
    }

    return -join $chars
}
Set-Alias -Name "pass" -Value New-Password

# ================================
# 文件 / 计时 / 历史补充
# ================================

function Format-KitSize {
    param([long]$Bytes)

    if ($Bytes -ge 1GB) { return ('{0:N2} GB' -f ($Bytes / 1GB)) }
    if ($Bytes -ge 1MB) { return ('{0:N2} MB' -f ($Bytes / 1MB)) }
    if ($Bytes -ge 1KB) { return ('{0:N1} KB' -f ($Bytes / 1KB)) }
    return "$Bytes B"
}

function Compress-ItemToZip {
<#
.SYNOPSIS
    把文件或目录打包成 zip

.PARAMETER Destination
    目标 zip 文件名，没有 .zip 后缀会自动补

.PARAMETER Source
    一个或多个文件 / 目录，目录会递归打包

.EXAMPLE
    zip src.zip .\src

.EXAMPLE
    zip out.zip a.txt b.txt .\docs
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$Destination,

        [Parameter(Mandatory = $true, Position = 1, ValueFromRemainingArguments = $true)]
        [string[]]$Source
    )

    Add-Type -AssemblyName System.IO.Compression -ErrorAction SilentlyContinue
    Add-Type -AssemblyName System.IO.Compression.FileSystem -ErrorAction SilentlyContinue

    $dest = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Destination)
    if (-not $dest.ToLowerInvariant().EndsWith('.zip')) { $dest = "$dest.zip" }
    if (Test-Path -LiteralPath $dest) {
        throw "目标已存在: $dest"
    }

    $items = @()
    foreach ($entry in $Source) {
        $hit = @(Resolve-Path -Path $entry -ErrorAction SilentlyContinue)
        if ($hit.Count -eq 0) { throw "找不到: $entry" }
        $items += $hit
    }

    $archive = [System.IO.Compression.ZipFile]::Open($dest, [System.IO.Compression.ZipArchiveMode]::Create)
    $count = 0
    try {
        foreach ($item in $items) {
            $full = $item.ProviderPath
            if (Test-Path -LiteralPath $full -PathType Container) {
                $base = Split-Path -Path $full -Parent
                foreach ($file in @(Get-ChildItem -LiteralPath $full -Recurse -File -Force -ErrorAction SilentlyContinue)) {
                    $relative = $file.FullName.Substring($base.Length).TrimStart('\', '/')
                    [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
                        $archive, $file.FullName, $relative,
                        [System.IO.Compression.CompressionLevel]::Optimal) | Out-Null
                    $count++
                }
            }
            else {
                [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
                    $archive, $full, (Split-Path -Path $full -Leaf),
                    [System.IO.Compression.CompressionLevel]::Optimal) | Out-Null
                $count++
            }
        }
    }
    finally {
        $archive.Dispose()
    }

    $info = Get-Item -LiteralPath $dest
    Write-Host ("✓ {0}  {1} 个文件  {2}" -f $info.Name, $count, (Format-KitSize $info.Length)) -ForegroundColor Green
}
Set-Alias -Name "zip" -Value Compress-ItemToZip

function Get-LargestFile {
<#
.SYNOPSIS
    找出目录里最大的几个文件

.PARAMETER Count
    显示几个，默认 10

.PARAMETER Root
    从哪个目录开始找，默认当前目录

.EXAMPLE
    big

.EXAMPLE
    big 20 D:\projects
#>
    [CmdletBinding()]
    param(
        [Parameter(Position = 0)]
        [ValidateRange(1, 500)]
        [int]$Count = 10,

        [Parameter(Position = 1)]
        [string]$Root = '.'
    )

    $rootPath = (Resolve-Path -LiteralPath $Root -ErrorAction Stop).ProviderPath

    $files = @(Get-ChildItem -LiteralPath $rootPath -Recurse -File -Force -ErrorAction SilentlyContinue |
        Sort-Object -Property Length -Descending |
        Select-Object -First $Count)

    if ($files.Count -eq 0) {
        Write-Host "没有找到文件: $rootPath" -ForegroundColor DarkGray
        return
    }

    foreach ($file in $files) {
        [PSCustomObject]@{
            大小     = Format-KitSize $file.Length
            修改时间 = $file.LastWriteTime.ToString('yyyy-MM-dd HH:mm')
            路径     = $file.FullName.Substring($rootPath.Length).TrimStart('\', '/')
        }
    }
}
Set-Alias -Name "big" -Value Get-LargestFile

function Measure-TextFile {
<#
.SYNOPSIS
    统计文本文件的行数、词数、字符数

.EXAMPLE
    lc .\README.md

.EXAMPLE
    Get-ChildItem *.ps1 | lc
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [string[]]$Path
    )

    process {
        foreach ($entry in $Path) {
            $full = (Resolve-Path -LiteralPath $entry -ErrorAction Stop).ProviderPath
            if (Test-Path -LiteralPath $full -PathType Container) {
                Write-Host "跳过目录: $full" -ForegroundColor DarkYellow
                continue
            }

            $text = [System.IO.File]::ReadAllText($full)
            $lines = [regex]::Matches($text, "\n").Count
            if ($text.Length -gt 0 -and -not $text.EndsWith("`n")) { $lines++ }

            [PSCustomObject]@{
                文件 = Split-Path -Path $full -Leaf
                行   = $lines
                词   = ([regex]::Matches($text, '\S+')).Count
                字符 = $text.Length
                大小 = Format-KitSize (Get-Item -LiteralPath $full).Length
            }
        }
    }
}
Set-Alias -Name "lc" -Value Measure-TextFile

function Measure-CommandTime {
<#
.SYNOPSIS
    给命令计时，命令本身的输出照常显示

.EXAMPLE
    time { Get-ChildItem C:\Windows -Recurse }

.EXAMPLE
    time git status
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0, ValueFromRemainingArguments = $true)]
        [object[]]$Command
    )

    $script = ConvertTo-CommandBlock $Command 'time { Get-Date }'
    if ($null -eq $script) { return }

    $watch = [System.Diagnostics.Stopwatch]::StartNew()
    try {
        & $script
    }
    finally {
        $watch.Stop()
        Write-Host ("用时 {0:N0} ms" -f $watch.Elapsed.TotalMilliseconds) -ForegroundColor DarkGray
    }
}
Set-Alias -Name "time" -Value Measure-CommandTime

function Invoke-Watch {
<#
.SYNOPSIS
    每隔几秒重复执行一条命令，Ctrl+C 退出

.PARAMETER Seconds
    间隔秒数，默认 2

.EXAMPLE
    watch 1 { Get-Date }

.EXAMPLE
    watch 5 { Get-Process | Sort-Object CPU -Descending | Select-Object -First 5 }
#>
    [CmdletBinding()]
    param(
        [Parameter(Position = 0)]
        [ValidateRange(0.2, 3600)]
        [double]$Seconds = 2,

        [Parameter(Position = 1, ValueFromRemainingArguments = $true)]
        [object[]]$Command
    )

    $script = ConvertTo-CommandBlock $Command 'watch 2 { Get-Date }'
    if ($null -eq $script) { return }

    while ($true) {
        Clear-Host
        Write-Host ("watch 每 {0} 秒    {1}" -f $Seconds, (Get-Date -Format 'HH:mm:ss')) -ForegroundColor DarkGray
        Write-Host ''
        try {
            & $script
        }
        catch {
            Write-Host $_.Exception.Message -ForegroundColor Red
        }
        Start-Sleep -Milliseconds ([int]($Seconds * 1000))
    }
}
Set-Alias -Name "watch" -Value Invoke-Watch

function ConvertTo-CommandBlock {
    param(
        [object[]]$Command,
        [string]$Usage
    )

    if (-not $Command -or $Command.Count -eq 0) {
        Write-Host "用法: $Usage" -ForegroundColor DarkGray
        return $null
    }

    if ($Command.Count -eq 1 -and $Command[0] -is [scriptblock]) {
        return $Command[0]
    }

    return [scriptblock]::Create((($Command | ForEach-Object { "$_" }) -join ' '))
}

function Search-History {
<#
.SYNOPSIS
    搜索本次会话执行过的命令

.PARAMETER Pattern
    关键字或正则，不填则列最近几条

.PARAMETER Last
    最多显示几条，默认 20

.EXAMPLE
    hist git

.EXAMPLE
    hist 'docker.*run' -Last 5
#>
    [CmdletBinding()]
    param(
        [Parameter(Position = 0, ValueFromRemainingArguments = $true)]
        [string[]]$Pattern,

        [ValidateRange(1, 500)]
        [int]$Last = 20
    )

    $items = @(Get-History)

    if ($Pattern -and $Pattern.Count -gt 0) {
        $needle = ($Pattern -join ' ')
        try {
            $items = @($items | Where-Object { $_.CommandLine -match $needle })
        }
        catch {
            $items = @($items | Where-Object { $_.CommandLine -like "*$needle*" })
        }
    }

    if ($items.Count -eq 0) {
        Write-Host '没有匹配的历史命令' -ForegroundColor DarkGray
        return
    }

    foreach ($item in ($items | Select-Object -Last $Last)) {
        [PSCustomObject]@{
            Id   = $item.Id
            时间 = $item.StartExecutionTime.ToString('HH:mm:ss')
            命令 = $item.CommandLine
        }
    }
}
Set-Alias -Name "hist" -Value Search-History

function Get-BatteryStatus {
<#
.SYNOPSIS
    电量、充电状态、剩余时间

.EXAMPLE
    battery
#>
    [CmdletBinding()]
    param()

    $batteries = @(Get-CimInstance -ClassName Win32_Battery -ErrorAction SilentlyContinue)
    if ($batteries.Count -eq 0) {
        Write-Host '没有检测到电池（台式机？）' -ForegroundColor DarkGray
        return
    }

    foreach ($battery in $batteries) {
        $state = switch ($battery.BatteryStatus) {
            1 { '放电中' }
            2 { '接电源' }
            3 { '充电中' }
            4 { '低电量' }
            5 { '电量临界' }
            6 { '充电中' }
            7 { '充电中' }
            8 { '充电中' }
            9 { '充电中' }
            default { "未知($($battery.BatteryStatus))" }
        }

        $remain = '-'
        if ($battery.EstimatedRunTime -and $battery.EstimatedRunTime -lt 71582788) {
            $remain = '{0} 小时 {1} 分' -f [int]($battery.EstimatedRunTime / 60), ($battery.EstimatedRunTime % 60)
        }

        [PSCustomObject]@{
            名称 = $battery.Name
            电量 = "$($battery.EstimatedChargeRemaining)%"
            状态 = $state
            剩余 = $remain
        }
    }
}
Set-Alias -Name "battery" -Value Get-BatteryStatus

# ================================
# 交互 / 片段 / 倒计时 / 图形
# ================================

function Select-Interactive {
<#
.SYNOPSIS
    把管道结果变成可选列表：方向键选，回车确认

.EXAMPLE
    Get-ChildItem | pick

.EXAMPLE
    $branch = git branch | pick
#>
    [CmdletBinding()]
    param(
        [Parameter(ValueFromPipeline = $true)]
        [object[]]$InputObject
    )

    begin {
        $items = New-Object 'System.Collections.Generic.List[object]'
    }

    process {
        foreach ($item in $InputObject) {
            if ($null -ne $item) { $items.Add($item) }
        }
    }

    end {
        $count = $items.Count
        if ($count -eq 0) {
            Write-Host '没有可选项' -ForegroundColor DarkGray
            return
        }

        if ([Console]::IsInputRedirected) {
            Write-Host 'pick 需要在交互式控制台里运行，当前输入被重定向了' -ForegroundColor DarkYellow
            return
        }

        $labelOf = {
            param($item)
            if ($item -is [string]) { return $item }
            foreach ($name in @('Name', 'CommandLine', 'Path', 'FullName')) {
                if ($item.PSObject.Properties[$name]) { return "$($item.$name)" }
            }
            return ("$item").Trim()
        }

        $cursor = 0
        $pageSize = 15
        try {
            $pageSize = [Math]::Max(5, [Console]::WindowHeight - 6)
        }
        catch { }

        try {
            while ($true) {
                Clear-Host
                Write-Host ''
                Write-Host ("  ↑↓ 选择   Enter 确认   Esc 取消   {0}/{1}" -f ($cursor + 1), $count) -ForegroundColor DarkGray
                Write-Host ''

                $start = [Math]::Min($cursor, [Math]::Max(0, $count - $pageSize))
                $end = [Math]::Min($count, $start + $pageSize)

                for ($i = $start; $i -lt $end; $i++) {
                    $text = & $labelOf $items[$i]
                    if ($text.Length -gt 110) { $text = $text.Substring(0, 107) + '...' }
                    if ($i -eq $cursor) {
                        Write-Host "  > $text" -ForegroundColor Black -BackgroundColor Cyan
                    }
                    else {
                        Write-Host "    $text" -ForegroundColor Gray
                    }
                }

                $key = $Host.UI.RawUI.ReadKey('NoEcho,IncludeKeyDown')
                switch ($key.VirtualKeyCode) {
                    38 { if ($cursor -gt 0) { $cursor-- } }
                    40 { if ($cursor -lt $count - 1) { $cursor++ } }
                    33 { $cursor = [Math]::Max(0, $cursor - $pageSize) }
                    34 { $cursor = [Math]::Min($count - 1, $cursor + $pageSize) }
                    13 {
                        Clear-Host
                        return $items[$cursor]
                    }
                    27 {
                        Clear-Host
                        return
                    }
                }
            }
        }
        catch {
            Write-Host '当前终端不支持方向键选择（管道或非交互环境）' -ForegroundColor DarkYellow
            Write-Host '可以把结果存成变量再用 pick，或直接在控制台运行' -ForegroundColor DarkGray
        }
    }
}
Set-Alias -Name "pick" -Value Select-Interactive

function Get-KitSnipPath {
    $root = $env:SHELLKIT_HOME
    if ([string]::IsNullOrWhiteSpace($root)) {
        $root = Join-Path $HOME '.shellkit'
    }
    if (-not (Test-Path -LiteralPath $root)) {
        New-Item -ItemType Directory -Path $root -Force | Out-Null
    }
    return (Join-Path $root 'snippets.json')
}

function Read-KitSnipMap {
    $path = Get-KitSnipPath
    $map = @{}

    if (Test-Path -LiteralPath $path) {
        $raw = Get-Content -LiteralPath $path -Raw -ErrorAction SilentlyContinue
        if ($raw -and $raw.Trim()) {
            # PS 5.1 的 ConvertFrom-Json 走管道会把整个数组当成一个对象，先赋值再展开
            $parsed = $raw | ConvertFrom-Json
            foreach ($entry in @($parsed)) {
                if ($entry.name) { $map["$($entry.name)"] = "$($entry.command)" }
            }
        }
    }

    return $map
}

function Save-KitSnipMap {
    param([hashtable]$Map)

    $path = Get-KitSnipPath
    $list = @(foreach ($key in ($Map.Keys | Sort-Object)) {
            [PSCustomObject]@{ name = $key; command = $Map[$key] }
        })

    if ($list.Count -eq 0) {
        '[]' | Set-Content -LiteralPath $path -Encoding UTF8
        return
    }

    ConvertTo-Json -InputObject $list -Depth 4 | Set-Content -LiteralPath $path -Encoding UTF8
}

function Invoke-Snippet {
<#
.SYNOPSIS
    常用命令片段收藏：存一次，以后直接调

.PARAMETER Action
    add / run / rm，或者直接写片段名（显示并复制到剪贴板）

.EXAMPLE
    snip add deploy "scp -r .\dist host:/var/www"

.EXAMPLE
    snip deploy

.EXAMPLE
    snip run deploy

.EXAMPLE
    snip add fav "git log --oneline -{}"
    snip run fav 10
#>
    [CmdletBinding()]
    param(
        [Parameter(Position = 0)]
        [string]$Action,

        [Parameter(Position = 1)]
        [string]$Name,

        [Parameter(Position = 2, ValueFromRemainingArguments = $true)]
        [string[]]$Argument
    )

    $map = Read-KitSnipMap

    if ([string]::IsNullOrWhiteSpace($Action) -or $Action -in @('ls', 'list')) {
        if ($map.Count -eq 0) {
            Write-Host '还没有片段。加一个: snip add deploy "scp -r .\dist host:/var/www"' -ForegroundColor DarkGray
            return
        }
        foreach ($key in ($map.Keys | Sort-Object)) {
            [PSCustomObject]@{ 名称 = $key; 命令 = $map[$key] }
        }
        return
    }

    switch ($Action) {
        'add' {
            if ([string]::IsNullOrWhiteSpace($Name)) {
                Write-Host '用法: snip add <名称> "<命令>"' -ForegroundColor DarkGray
                return
            }
            $command = ($Argument -join ' ').Trim()
            if (-not $command) {
                Write-Host '命令不能为空' -ForegroundColor DarkYellow
                return
            }
            $map[$Name] = $command
            Save-KitSnipMap $map
            Write-Host "✓ 已保存 $Name" -ForegroundColor Green
        }
        'rm' {
            if (-not $map.ContainsKey($Name)) {
                Write-Host "没有这个片段: $Name" -ForegroundColor DarkYellow
                return
            }
            $map.Remove($Name)
            Save-KitSnipMap $map
            Write-Host "✓ 已删除 $Name" -ForegroundColor Green
        }
        'run' {
            if (-not $map.ContainsKey($Name)) {
                Write-Host "没有这个片段: $Name" -ForegroundColor DarkYellow
                return
            }
            $command = $map[$Name]
            $parts = $command -split '\{\}'
            $built = $parts[0]
            for ($i = 1; $i -lt $parts.Count; $i++) {
                $value = ''
                if ($Argument -and $i -le $Argument.Count) { $value = $Argument[$i - 1] }
                $built += $value + $parts[$i]
            }
            & ([scriptblock]::Create($built))
        }
        default {
            if (-not $map.ContainsKey($Action)) {
                Write-Host "没有这个片段: $Action" -ForegroundColor DarkYellow
                return
            }
            $command = $map[$Action]
            Write-Host $command -ForegroundColor White
            try {
                Set-Clipboard -Value $command
                Write-Host '(已复制到剪贴板)' -ForegroundColor DarkGray
            }
            catch { }
        }
    }
}
Set-Alias -Name "snip" -Value Invoke-Snippet

function ConvertTo-Seconds {
    param([string]$Text)

    if ($Text -match '^\s*(\d+(\.\d+)?)\s*([smh]?)\s*$') {
        $value = [double]$Matches[1]
        switch ($Matches[3]) {
            'h' { return [int]($value * 3600) }
            'm' { return [int]($value * 60) }
            default { return [int]$value }
        }
    }

    throw "看不懂时长: $Text    例: 90 / 90s / 5m / 1h"
}

function Start-Countdown {
<#
.SYNOPSIS
    倒计时，结束时响铃并提示

.PARAMETER Time
    时长，支持 90 / 90s / 5m / 1h，默认 5m

.PARAMETER Message
    结束提示语

.EXAMPLE
    timer 5m

.EXAMPLE
    timer 90s "泡面好了"
#>
    [CmdletBinding()]
    param(
        [Parameter(Position = 0)]
        [string]$Time = '5m',

        [Parameter(Position = 1, ValueFromRemainingArguments = $true)]
        [string[]]$Message
    )

    $seconds = ConvertTo-Seconds $Time
    if ($seconds -le 0) { throw '时长必须大于 0' }

    $text = '时间到'
    if ($Message) { $text = ($Message -join ' ') }

    $total = $seconds
    while ($seconds -gt 0) {
        $span = [TimeSpan]::FromSeconds($seconds)
        $bar = '{0:00}:{1:00}:{2:00}' -f [int]$span.TotalHours, $span.Minutes, $span.Seconds
        $percent = [Math]::Round((1 - $seconds / $total) * 100)
        Write-Host ("`r  ⏳ {0}   剩余 {1} 分 {2} 秒   {3}%   " -f $bar, [int]($seconds / 60), ($seconds % 60), $percent) -NoNewline -ForegroundColor Cyan
        Start-Sleep -Seconds 1
        $seconds--
    }

    Write-Host ''
    for ($i = 0; $i -lt 3; $i++) {
        [Console]::Beep(880, 180)
        Start-Sleep -Milliseconds 120
    }
    Write-Host "  ⏰ $text" -ForegroundColor Green
}
Set-Alias -Name "timer" -Value Start-Countdown

function Show-Sparkline {
<#
.SYNOPSIS
    一串数字变成一行柱状图

.EXAMPLE
    spark 1 5 3 8 2

.EXAMPLE
    1..30 | ForEach-Object { Get-Random } | spark
#>
    [CmdletBinding()]
    param(
        [Parameter(Position = 0, ValueFromRemainingArguments = $true, ValueFromPipeline = $true)]
        [double[]]$Value
    )

    begin {
        $numbers = New-Object 'System.Collections.Generic.List[double]'
    }

    process {
        foreach ($item in $Value) { $numbers.Add($item) }
    }

    end {
        if ($numbers.Count -eq 0) { return '' }

        $blocks = @('▁', '▂', '▃', '▄', '▅', '▆', '▇', '█')
        $min = ($numbers | Measure-Object -Minimum).Minimum
        $max = ($numbers | Measure-Object -Maximum).Maximum
        $range = $max - $min

        $line = New-Object System.Text.StringBuilder
        foreach ($number in $numbers) {
            if ($range -eq 0) {
                [void]$line.Append($blocks[0])
            }
            else {
                $index = [int][Math]::Round(($number - $min) / $range * ($blocks.Count - 1))
                [void]$line.Append($blocks[$index])
            }
        }

        return $line.ToString()
    }
}
Set-Alias -Name "spark" -Value Show-Sparkline

function New-EmptyFile {
<#
.SYNOPSIS
    新建空文件；已存在就更新时间

.EXAMPLE
    touch a.txt

.EXAMPLE
    touch src\app.js README.md
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0, ValueFromRemainingArguments = $true)]
        [string[]]$Path
    )

    foreach ($entry in $Path) {
        $full = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($entry)
        if (Test-Path -LiteralPath $full) {
            (Get-Item -LiteralPath $full).LastWriteTime = Get-Date
            Write-Host "✓ 更新时间 $entry" -ForegroundColor DarkGray
            continue
        }

        $parent = Split-Path -Path $full -Parent
        if ($parent -and -not (Test-Path -LiteralPath $parent)) {
            New-Item -ItemType Directory -Path $parent -Force | Out-Null
        }
        New-Item -ItemType File -Path $full -Force | Out-Null
        Write-Host "✓ 新建 $entry" -ForegroundColor Green
    }
}
Set-Alias -Name "touch" -Value New-EmptyFile

function Get-PathEntry {
<#
.SYNOPSIS
    逐行查看 PATH，标出失效路径和重复项，支持按关键字过滤

.EXAMPLE
    path
    path java
#>
    [CmdletBinding()]
    param(
        [Parameter(Position = 0)]
        [string]$Filter
    )

    $seen = @{}
    $index = 0
    foreach ($entry in ($env:PATH -split ';')) {
        $p = $entry.Trim()
        if ([string]::IsNullOrEmpty($p)) { continue }
        $index++

        if ($Filter -and $p -notlike "*$Filter*") { continue }

        $exists = Test-Path -LiteralPath $p
        $key = $p.TrimEnd('\').ToLowerInvariant()
        $dup = $seen.ContainsKey($key)
        $seen[$key] = $true

        $tag = if (-not $exists) { '[缺失]' } elseif ($dup) { '[重复]' } else { '      ' }
        $color = if (-not $exists) { 'Red' } elseif ($dup) { 'Yellow' } else { 'Gray' }
        Write-Host ("  {0,2}. {1} {2}" -f $index, $tag, $p) -ForegroundColor $color
    }
}
Set-Alias -Name "path" -Value Get-PathEntry

function Get-EnvironmentVariable {
<#
.SYNOPSIS
    搜索环境变量（匹配名称或值），不填关键字则列出全部

.EXAMPLE
    env
    env java
#>
    [CmdletBinding()]
    param(
        [Parameter(Position = 0)]
        [string]$Pattern
    )

    $items = Get-ChildItem Env: | Sort-Object Name
    if (-not [string]::IsNullOrWhiteSpace($Pattern)) {
        $items = $items | Where-Object { $_.Name -like "*$Pattern*" -or $_.Value -like "*$Pattern*" }
    }

    $items | Select-Object Name, Value
}
Set-Alias -Name "env" -Value Get-EnvironmentVariable
