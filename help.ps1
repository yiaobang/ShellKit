# ==================================
# help.ps1
# 命令注册表 + 统一入口 + 帮助
# ==================================

<#
    单一注册表：帮助输出和 sk 分发都由它驱动。
    加命令时只改这里，build.ps1 会校验注册表与导出别名是否一致。
#>

$script:KitCatalog = @(
    # ---------- 入门 ----------
    @{ A = @('sk');                C = '入门'; D = '统一入口：sk <别名> <参数>'; U = 'sk sin 30' }
    @{ A = @('sk-help', 'myhelp'); C = '入门'; D = '查看帮助：全部别名或单个别名'; U = 'sk-help 或 sk-help sin' }

    # ---------- 编辑器 ----------
    @{ A = @('c.', 'vscode');      C = '编辑器'; D = 'VS Code 打开当前目录' }
    @{ A = @('e.');                C = '编辑器'; D = '资源管理器打开当前目录' }
    @{ A = @('profile');           C = '编辑器'; D = '编辑 PowerShell profile' }
    @{ A = @('toolbox');           C = '编辑器'; D = '编辑 tools.ps1' }
    @{ A = @('calcbox');           C = '编辑器'; D = '编辑 calculator.ps1' }
    @{ A = @('helpbox');           C = '编辑器'; D = '编辑 help.ps1' }

    # ---------- 系统 ----------
    @{ A = @('reload', 'Reload-Profile'); C = '系统'; D = '重新加载 profile' }
    @{ A = @('which');             C = '系统'; D = '查看命令路径'; U = 'which python' }
    @{ A = @('online');            C = '系统'; D = '测试网络连通' }
    @{ A = @('~');                 C = '系统'; D = '回到用户主目录' }
    @{ A = @('sys');               C = '系统'; D = '系统概览：OS / CPU / 内存 / 磁盘' }
    @{ A = @('time');              C = '系统'; D = '给命令计时'; U = 'time { git status }' }
    @{ A = @('watch');             C = '系统'; D = '定时重复执行，Ctrl+C 停'; U = 'watch 2 { Get-Date }' }
    @{ A = @('hist');              C = '系统'; D = '搜索历史命令'; U = 'hist git' }
    @{ A = @('battery');           C = '系统'; D = '电量 / 充电状态 / 剩余时间' }
    @{ A = @('path'); C = '系统'; D = '逐行查看 PATH，标出缺失/重复'; U = 'path   path java' }
    @{ A = @('env');  C = '系统'; D = '搜索环境变量';                 U = 'env java' }

    # ---------- 目录 ----------
    @{ A = @('take', 'mkcd');      C = '目录'; D = '建目录并进入'; U = 'take my-app' }
    @{ A = @('up');                C = '目录'; D = '向上 n 级目录'; U = 'up 3' }
    @{ A = @('du');                C = '目录'; D = '统计子目录大小' }

    # ---------- 端口 / 进程 ----------
    @{ A = @('port');              C = '端口/进程'; D = '查端口占用'; U = 'port 3000' }
    @{ A = @('kill-port');         C = '端口/进程'; D = '释放端口'; U = 'kill-port 3000' }
    @{ A = @('pid-info');          C = '端口/进程'; D = '进程详情'; U = 'pid-info 1234' }

    # ---------- 文件 ----------
    @{ A = @('bak');               C = '文件'; D = '带时间戳备份'; U = 'bak a.txt' }
    @{ A = @('touch');             C = '文件'; D = '新建空文件或更新时间'; U = 'touch a.txt' }
    @{ A = @('extract', 'expand'); C = '文件'; D = '解压 zip / 7z / rar / tar'; U = 'extract a.zip' }
    @{ A = @('zip');               C = '文件'; D = '打包成 zip'; U = 'zip src.zip .\src' }
    @{ A = @('big');               C = '文件'; D = '最大的几个文件'; U = 'big 20' }
    @{ A = @('lc');                C = '文件'; D = '行数 / 词数 / 字符数'; U = 'lc .\README.md' }

    # ---------- 哈希 / ID ----------
    @{ A = @('hash');              C = '哈希/ID'; D = '文件哈希，默认 SHA256'; U = 'hash a.zip MD5' }
    @{ A = @('sha256');            C = '哈希/ID'; D = '文件 SHA256'; U = 'sha256 a.zip' }
    @{ A = @('md5');               C = '哈希/ID'; D = '文件 MD5'; U = 'md5 a.zip' }
    @{ A = @('sha1');              C = '哈希/ID'; D = '文件 SHA1'; U = 'sha1 a.zip' }
    @{ A = @('strhash');           C = '哈希/ID'; D = '字符串哈希'; U = 'strhash hello MD5' }
    @{ A = @('guid', 'uuid');      C = '哈希/ID'; D = '生成 GUID / UUID'; U = 'uuid -NoHyphen' }

    # ---------- 进制 ----------
    @{ A = @('hex');               C = '进制'; D = '转为十六进制（支持 0b/0o/十进制）'; U = 'hex 255   hex 0b110' }
    @{ A = @('bin');               C = '进制'; D = '转为二进制（支持 0x/0o/十进制）';   U = 'bin 8     bin 0xff' }
    @{ A = @('dec');               C = '进制'; D = '转为十进制（支持 0x/0b/0o）';       U = 'dec 0xff  dec 0b110' }
    @{ A = @('base');              C = '进制'; D = '通用进制转换，无目标则显示全进制';  U = 'base 0b110 16   base "bin(110)->hex"' }

    # ---------- 随机 ----------
    @{ A = @('randstr');           C = '随机'; D = '随机字符串'; U = 'randstr 32' }
    @{ A = @('randhex');           C = '随机'; D = '随机十六进制'; U = 'randhex 16' }
    @{ A = @('pass');              C = '随机'; D = '强密码，含大小写数字符号'; U = 'pass 20' }

    # ---------- 计算器 ----------
    @{ A = @('=='); C = '计算器'; D = '表达式求值，支持 ! 阶乘与 -f 精确分数'; U = '== "(2 + 3) ^ 2"   == 1/3 + 1/6 -f' }

    # ---------- 数学 ----------
    @{ A = @('f!', 'factorial');   C = '数学'; D = '阶乘'; U = 'f! 6    == 6!' }
    @{ A = @('C');                 C = '数学'; D = '组合数'; U = 'C 10 3' }
    @{ A = @('P');                 C = '数学'; D = '排列数'; U = 'P 10 3' }
    @{ A = @('gcd');               C = '数学'; D = '最大公约数'; U = 'gcd 48 18' }
    @{ A = @('lcm');               C = '数学'; D = '最小公倍数'; U = 'lcm 4 6' }
    @{ A = @('sq', 'sqrt');        C = '数学'; D = '平方根'; U = 'sq 16' }
    @{ A = @('^');                 C = '数学'; D = '幂运算'; U = '^ 2 10' }
    @{ A = @('sum');               C = '数学'; D = '求和'; U = 'sum 1 2 3' }
    @{ A = @('pi');                C = '数学'; D = '圆周率' }
    @{ A = @('pow');               C = '数学'; D = '幂运算，同 ^'; U = 'pow 2 10' }
    @{ A = @('sin');               C = '数学'; D = '正弦，默认角度制'; U = 'sin 30' }
    @{ A = @('cos');               C = '数学'; D = '余弦，默认角度制'; U = 'cos 60' }
    @{ A = @('tan');               C = '数学'; D = '正切，默认角度制'; U = 'tan 45' }
    @{ A = @('log');               C = '数学'; D = '对数，默认底 10'; U = 'log 8 2' }
    @{ A = @('log10');             C = '数学'; D = '常用对数' }
    @{ A = @('ln');                C = '数学'; D = '自然对数' }
    @{ A = @('exp');               C = '数学'; D = 'e 的 x 次方' }
    @{ A = @('abs');               C = '数学'; D = '绝对值' }
    @{ A = @('round');             C = '数学'; D = '四舍五入'; U = 'round 3.14159 2' }

    # ---------- 符号别名（可用，但不在列表里占位） ----------
    @{ A = @('√');                 C = '数学'; D = '平方根，同 sq'; U = '√ 16'; H = $true }
    @{ A = @('∑');                 C = '数学'; D = '求和，同 sum'; U = '∑ 1 2 3'; H = $true }
    @{ A = @('π');                 C = '数学'; D = '圆周率，同 pi'; H = $true }

    # ---------- 文本 / 编码 ----------
    @{ A = @('b64');               C = '文本'; D = 'Base64 编码'; U = 'b64 hello' }
    @{ A = @('fromb64');           C = '文本'; D = 'Base64 解码'; U = 'fromb64 aGVsbG8=' }
    @{ A = @('urlenc');            C = '文本'; D = 'URL 编码'; U = 'urlenc "a b+c"' }
    @{ A = @('urldec');            C = '文本'; D = 'URL 解码'; U = 'urldec "a%20b"' }
    @{ A = @('json');              C = '文本'; D = '格式化 JSON'; U = 'json .\package.json' }
    @{ A = @('minjson');           C = '文本'; D = '压缩 JSON'; U = 'minjson .\data.json' }
    @{ A = @('jwt');               C = '文本'; D = '解码 JWT，不验签'; U = 'jwt "eyJ..."' }

    # ---------- 时间 ----------
    @{ A = @('unix');              C = '时间'; D = 'Unix 秒时间戳' }
    @{ A = @('unixms');            C = '时间'; D = 'Unix 毫秒时间戳' }
    @{ A = @('fromunix');          C = '时间'; D = '时间戳转时间'; U = 'fromunix 1718000000' }
    @{ A = @('now');               C = '时间'; D = '本地 / UTC / Unix 时间' }

    # ---------- 剪贴板 ----------
    @{ A = @('pwdc');              C = '剪贴板'; D = '复制当前目录路径' }
    @{ A = @('pathc');             C = '剪贴板'; D = '复制文件绝对路径'; U = 'pathc a.txt' }
    @{ A = @('namec');             C = '剪贴板'; D = '复制文件名'; U = 'namec a.txt' }

    # ---------- 网络 ----------
    @{ A = @('tcp');               C = '网络'; D = 'TCP 连通测试'; U = 'tcp github.com 443' }
    @{ A = @('http');              C = '网络'; D = 'HTTP 状态'; U = 'http https://example.com' }
    @{ A = @('dns');               C = '网络'; D = '域名查 IP，IP 反查域名，可一次多个'; U = 'dns github.com 8.8.8.8' }
    @{ A = @('localip');           C = '网络'; D = '本机 IPv4 地址' }
    @{ A = @('ip');                C = '网络'; D = '公网 IP 和归属地' }
    @{ A = @('dl');                C = '网络'; D = '下载文件'; U = 'dl https://example.com/a.zip' }
    @{ A = @('serve');             C = '网络'; D = '把目录跑成静态站点'; U = 'serve 8000 .\dist' }

    # ---------- 效率 ----------
    @{ A = @('pick');              C = '效率'; D = '管道里用方向键选一项'; U = 'Get-ChildItem | pick' }
    @{ A = @('snip');              C = '效率'; D = '命令片段收藏：add / run / rm'; U = 'snip add deploy "scp -r .\dist host:/x"' }
    @{ A = @('timer');             C = '效率'; D = '倒计时，结束响铃'; U = 'timer 5m   timer 90s "泡面好了"' }
    @{ A = @('spark');             C = '效率'; D = '一串数字变一行柱状图'; U = 'spark 1 5 3 8 2' }
)

$script:KitCommonParameters = @(
    'Verbose', 'Debug', 'ErrorAction', 'WarningAction', 'InformationAction', 'ProgressAction',
    'ErrorVariable', 'WarningVariable', 'InformationVariable', 'OutVariable', 'OutBuffer',
    'PipelineVariable', 'WhatIf', 'Confirm'
)

function Get-KitCatalog {
<#
.SYNOPSIS
    返回命令注册表。
#>
    return $script:KitCatalog
}

function Find-KitEntry {
    param([string]$Name)

    foreach ($entry in $script:KitCatalog) {
        foreach ($alias in @($entry.A)) {
            if ($alias -eq $Name) {
                return [pscustomobject]@{
                    Alias       = $alias
                    Description = $entry.D
                    Category    = $entry.C
                    Usage       = $entry.U
                }
            }
        }
    }

    return $null
}

function Get-KitAliasName {
    param($Entry)

    return (@($Entry.A) -join ' / ')
}

function Get-KitDisplayWidth {
    param([string]$Text)

    $w = 0
    foreach ($ch in $Text.ToCharArray()) {
        # 中文及全角符号占 2 列，ASCII 占 1 列
        $w += if ([int]$ch -gt 127) { 2 } else { 1 }
    }
    return $w
}

function Show-KitHelp {
<#
.SYNOPSIS
    列出所有别名，或查看单个别名的用法。
#>
    [CmdletBinding()]
    param(
        [Parameter(Position = 0)]
        [string]$Name
    )

    if ([string]::IsNullOrWhiteSpace($Name)) {
        Write-Host ''
        Write-Host '  ShellKit 通用工具箱' -ForegroundColor Cyan
        Write-Host '  sk <别名> <参数>' -NoNewline -ForegroundColor White
        Write-Host ' 直接调用，' -NoNewline -ForegroundColor DarkGray
        Write-Host 'sk-help <别名>' -NoNewline -ForegroundColor White
        Write-Host ' 看用法' -ForegroundColor DarkGray

        $winWidth = 100
        try {
            if ($Host.UI.RawUI.WindowSize.Width -gt 0) {
                $winWidth = $Host.UI.RawUI.WindowSize.Width
            }
        } catch { }

        $cols = if ($winWidth -ge 156) { 3 } elseif ($winWidth -ge 96) { 2 } else { 1 }
        $colWidth = if ($cols -gt 1) { [Math]::Floor(($winWidth - 4) / $cols) } else { 0 }

        # 按分类分组（保持注册表原有顺序）
        $groups = New-Object 'System.Collections.Generic.List[object]'
        $currentCat = $null
        $currentItems = $null
        foreach ($entry in $script:KitCatalog) {
            if ($entry.H) { continue }
            if ($entry.C -ne $currentCat) {
                $currentCat = $entry.C
                $currentItems = New-Object 'System.Collections.Generic.List[object]'
                $groups.Add([pscustomobject]@{ Category = $currentCat; Items = $currentItems }) | Out-Null
            }
            $currentItems.Add($entry) | Out-Null
        }

        foreach ($group in $groups) {
            Write-Host ''
            Write-Host "  $($group.Category)" -ForegroundColor Green

            $items = $group.Items
            $aliasWidth = 0
            foreach ($item in $items) {
                $w = Get-KitDisplayWidth (Get-KitAliasName $item)
                if ($w -gt $aliasWidth) { $aliasWidth = $w }
            }
            $aliasWidth = [Math]::Min($aliasWidth + 2, 18)

            for ($i = 0; $i -lt $items.Count; $i += $cols) {
                Write-Host '    ' -NoNewline
                for ($c = 0; $c -lt $cols; $c++) {
                    $idx = $i + $c
                    if ($idx -ge $items.Count) { break }

                    $item = $items[$idx]
                    $aliasText = Get-KitAliasName $item
                    $aliasPad = [Math]::Max(2, $aliasWidth - (Get-KitDisplayWidth $aliasText))
                    $descText = $item.D

                    Write-Host ($aliasText + (' ' * $aliasPad)) -NoNewline -ForegroundColor White
                    Write-Host $descText -NoNewline -ForegroundColor DarkGray

                    if ($c -lt ($cols - 1) -and ($idx + 1) -lt $items.Count) {
                        $used = (Get-KitDisplayWidth $aliasText) + $aliasPad + (Get-KitDisplayWidth $descText)
                        $gap = [Math]::Max(3, $colWidth - $used)
                        Write-Host (' ' * $gap) -NoNewline
                    }
                }
                Write-Host ''
            }
        }

        Write-Host ''
        Write-Host '  全键盘可打: sq 16   ^ 2 10   sum 1 2 3   f! 6   pi' -ForegroundColor DarkGray
        Write-Host '  表达式支持后缀阶乘与分数: == 6!   == 1/3 + 1/6 -f' -ForegroundColor DarkGray
        Write-Host ''
        return
    }

    $hit = Find-KitEntry $Name
    if ($null -eq $hit) {
        Write-Host ''
        Write-Host "  未找到别名 '$Name'" -ForegroundColor Red

        $suggestions = @(
            foreach ($entry in $script:KitCatalog) {
                foreach ($alias in @($entry.A)) {
                    if ($alias -like "*$Name*" -or $Name -like "*$alias*") { $alias }
                }
            }
        ) | Select-Object -First 6

        if (@($suggestions).Count -gt 0) {
            Write-Host ('  相近: ' + (@($suggestions) -join ', ')) -ForegroundColor Yellow
        }
        Write-Host '  输入 sk-help 看全部别名' -ForegroundColor DarkGray
        Write-Host ''
        return
    }

    Write-Host ''
    Write-Host "  $($hit.Alias)" -ForegroundColor Cyan
    Write-Host "  $($hit.Description)" -ForegroundColor White
    Write-Host "  分类: $($hit.Category)" -ForegroundColor DarkGray

    if (-not [string]::IsNullOrWhiteSpace($hit.Usage)) {
        Write-Host "  示例: $($hit.Usage)" -ForegroundColor DarkGray
    }

    $command = Get-Command -Name $hit.Alias -ErrorAction SilentlyContinue
    if ($null -ne $command -and $null -ne $command.Parameters) {
        $names = @(
            $command.Parameters.Keys |
                Where-Object { $_ -notin $script:KitCommonParameters } |
                Sort-Object
        )
        if ($names.Count -gt 0) {
            Write-Host "  参数: $($names -join ', ')" -ForegroundColor DarkGray
        }
    }

    Write-Host ''
}

function Invoke-Kit {
<#
.SYNOPSIS
    统一入口，按别名分发到具体命令。

.DESCRIPTION
    sk <别名> <参数...>

.EXAMPLE
    sk f! 6

.EXAMPLE
    sk sin 30
#>
    [CmdletBinding()]
    param(
        [Parameter(Position = 0)]
        [string]$Command,

        [Parameter(Position = 1, ValueFromRemainingArguments = $true)]
        [object[]]$ArgumentList
    )

    if ([string]::IsNullOrWhiteSpace($Command)) {
        Show-KitHelp
        return
    }

    $keyword = $Command.ToLowerInvariant()
    if ($keyword -in @('help', '?', '-h', '--help', '/?', '-?')) {
        $target = @($ArgumentList) | Select-Object -First 1
        Show-KitHelp -Name ([string]$target)
        return
    }

    $alias = Get-Alias -Name $Command -ErrorAction SilentlyContinue |
        Where-Object { $_.Source -eq 'ShellKit' } |
        Select-Object -First 1

    if ($null -eq $alias) {
        Write-Host "  未找到别名 '$Command'" -ForegroundColor Red

        $suggestions = @(
            Get-Alias |
                Where-Object { $_.Source -eq 'ShellKit' -and $_.Name -like "$Command*" } |
                Select-Object -ExpandProperty Name -First 6
        )

        if ($suggestions.Count -gt 0) {
            Write-Host ('  相近: ' + ($suggestions -join ', ')) -ForegroundColor Yellow
        }
        Write-Host '  输入 sk-help 看全部别名' -ForegroundColor DarkGray
        return
    }

    $arguments = @()
    if ($null -ne $ArgumentList) { $arguments = @($ArgumentList) }

    & $alias.Definition @arguments
}

Set-Alias -Name 'sk' -Value Invoke-Kit
Set-Alias -Name 'sk-help' -Value Show-KitHelp
Set-Alias -Name 'myhelp' -Value Show-KitHelp
