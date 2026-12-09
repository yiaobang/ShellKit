[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$ManifestPath
)

$ErrorActionPreference = 'Stop'

function Assert-Equal {
    param(
        [Parameter(Mandatory = $true)]
        $Expected,

        [Parameter(Mandatory = $true)]
        $Actual,

        [Parameter(Mandatory = $true)]
        [string]$Name
    )

    if ($Expected -ne $Actual) {
        throw "[$Name] Expected '$Expected', got '$Actual'."
    }
}

function Assert-True {
    param(
        [Parameter(Mandatory = $true)]
        [bool]$Condition,

        [Parameter(Mandatory = $true)]
        [string]$Name
    )

    if (-not $Condition) {
        throw "[$Name] Expected condition to be true."
    }
}

function Assert-Match {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Value,

        [Parameter(Mandatory = $true)]
        [string]$Pattern,

        [Parameter(Mandatory = $true)]
        [string]$Name
    )

    if ($Value -notmatch $Pattern) {
        throw "[$Name] Value '$Value' does not match '$Pattern'."
    }
}

function Assert-Throws {
    param(
        [Parameter(Mandatory = $true)]
        [scriptblock]$Action,

        [Parameter(Mandatory = $true)]
        [string]$Name
    )

    try {
        & $Action | Out-Null
    }
    catch {
        return
    }

    throw "[$Name] Expected an error, but the call succeeded."
}

Remove-Module ShellKit -Force -ErrorAction SilentlyContinue
Import-Module $ManifestPath -Force

$module = Get-Module ShellKit
Assert-True ($null -ne $module) 'module import'

$approvedVerbs = (Get-Verb).Verb
$unapproved = Get-Command -Module ShellKit -CommandType Function |
    Where-Object {
        $_.Name -notmatch '^[^-]+-[^-]+$' -or
        (($_.Name -split '-', 2)[0] -notin $approvedVerbs)
    }

Assert-Equal 0 @($unapproved).Count 'approved verbs'

# ---------- 计算器 ----------
Assert-Equal 25 (& '==' '(2 + 3) ^ 2') 'calculator power'
Assert-Equal 1024 (& '==' '2 ** 10') 'calculator double-star power'
Assert-Equal 14 (& '==' '2(3 + 4)') 'calculator implicit multiply before paren'
Assert-Equal 21 (& '==' '(1 + 2)(3 + 4)') 'calculator implicit multiply between parens'
Assert-Equal 256 (& '==' '0xff + 1') 'calculator hex literal'
Assert-Equal 15 (& '==' '0b1010 + 5') 'calculator binary literal'
Assert-Equal 1002 (& '==' '1_000 + 2') 'calculator numeric underscore'
Assert-Equal 6.28318530718 (& '==' '2pi') 'calculator pi implicit multiply'
Assert-Equal 7.389056098931 (& '==' 'e ^ 2') 'calculator e constant'

# ---------- 后缀阶乘 ----------
Assert-Equal 1 (& '==' '0!') 'factorial zero'
Assert-Equal 120 (& '==' '5!') 'factorial 5'
Assert-Equal 5040 (& '==' '(3 + 4)!') 'factorial after paren'
Assert-Equal 12 (& '==' '3! + 3!') 'factorial in sum'
Assert-Equal 720 (& '==' '6!') 'factorial 6'
Assert-Equal 36 (& '==' '3! ^ 2') 'factorial binds tighter than power'
Assert-Equal -6 (& '==' '-3!') 'factorial binds tighter than unary minus'
Assert-Throws { & '==' '(-1)!' } 'factorial rejects negative'
Assert-Throws { & '==' '1/0' } 'calculator divide by zero'
Assert-Throws { & '==' '(1 + 2' } 'calculator unbalanced paren'
Assert-Throws { & '==' '2 $ 3' } 'calculator illegal char'
Assert-Throws { & '==' 'sin(30)' } 'calculator rejects function names'

# ---------- 短别名 / 符号 ----------
Assert-Equal 4 (sq 16) 'sqrt alias'
Assert-Equal 1024 (^ 2 10) 'power alias'
Assert-Equal 720 (f! 6) 'factorial alias'
Assert-Equal 6 (sum 1 2 3) 'sum alias'
Assert-Equal 10 (1..4 | sum) 'sum pipeline'
Assert-True ([Math]::Abs((pi) - [Math]::PI) -lt 1e-9) 'pi alias'
Assert-Equal 4 (sqrt 16) 'sqrt'
Assert-Equal 4 (√ 16) 'symbol sqrt still works'
Assert-Equal 6 (∑ 1 2 3) 'symbol sum still works'
Assert-Equal 0.5 (sin 30) 'sin degrees'
Assert-Equal 3 (log 8 2) 'log base'
Assert-Equal 120 (C 10 3) 'combination'
Assert-Equal 6 (gcd 48 18) 'gcd'

# ---------- 统一入口 ----------
Assert-Equal 4 (sk sq 16) 'sk dispatches alias'
Assert-Equal 720 (sk f! 6) 'sk dispatches factorial'
Assert-Equal 0.5 (sk sin 30) 'sk dispatches function'

# ---------- 帮助 ----------
$hijacked = Get-Alias -Name help -ErrorAction SilentlyContinue | Where-Object { $_.Source -eq 'ShellKit' }
Assert-True ($null -eq $hijacked) 'help alias is not hijacked'
foreach ($name in @('sk-help', 'myhelp')) {
    $alias = Get-Alias -Name $name -ErrorAction SilentlyContinue
    Assert-True ($null -ne $alias) "help alias $name exists"
    Assert-Equal 'Show-KitHelp' $alias.Definition "help alias $name target"
}
& { sk-help } 6>$null | Out-Null
& { sk-help f! } 6>$null | Out-Null
& { sk-help no-such-alias } 6>$null | Out-Null

# ---------- 注册表与清单一致性 ----------
$catalog = & (Get-Module ShellKit) { $script:KitCatalog }
$catalogAliases = @(foreach ($entry in $catalog) { @($entry.A) })
$manifestAliases = @((Import-PowerShellDataFile $ManifestPath).AliasesToExport)

$missingInCatalog = @($manifestAliases | Where-Object { $_ -notin $catalogAliases })
$missingInManifest = @($catalogAliases | Where-Object { $_ -notin $manifestAliases })
Assert-Equal 0 $missingInCatalog.Count ("aliases missing in catalog: " + ($missingInCatalog -join ', '))
Assert-Equal 0 $missingInManifest.Count ("aliases missing in manifest: " + ($missingInManifest -join ', '))

$unresolved = @($manifestAliases | Where-Object { $null -eq (Get-Alias -Name $_ -ErrorAction SilentlyContinue) })
Assert-Equal 0 $unresolved.Count ("unresolved aliases: " + ($unresolved -join ', '))

$duplicated = @($catalogAliases | Group-Object | Where-Object { $_.Count -gt 1 } | ForEach-Object { $_.Name })
Assert-Equal 0 $duplicated.Count ("duplicated catalog aliases: " + ($duplicated -join ', '))

# ---------- 文本 / 编码 ----------
Assert-Equal 'aGVsbG8=' (b64 hello) 'base64 encode'
Assert-Equal 'hello' (fromb64 aGVsbG8=) 'base64 decode'
Assert-Equal 'a%20b%2Bc' (urlenc 'a b+c') 'url encode'
Assert-Equal 'a b+c' (urldec 'a%20b%2Bc') 'url decode'
Assert-Equal '{"a":1}' (minjson '{"a":1}') 'json minify'
Assert-Equal '123' ((jwt 'eyJhbGciOiJub25lIn0.eyJzdWIiOiIxMjMifQ.').Payload.sub) 'jwt decode'

# ---------- 哈希 / 随机 ----------
Assert-Equal '900150983cd24fb0d6963f7d28e17f72' (Get-StringHash 'abc' MD5) 'string md5'
Assert-Match (guid) '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' 'guid'
Assert-Match (uuid -NoHyphen) '^[0-9a-f]{32}$' 'uuid no hyphen'
Assert-Equal 12 (randstr 12).Length 'random string length'
Assert-Equal 15 (randhex 15).Length 'random hex length'

$password = New-Password 20
Assert-Equal 20 $password.Length 'password length'
Assert-Match $password '^(?=.*[a-z])(?=.*[A-Z])(?=.*[0-9])(?=.*[!@#$%^&*\-_=+?]).+$' 'password character classes'
Assert-Match (New-Password 8 -NoSymbol) '^[A-Za-z0-9]{8}$' 'password without symbols'

$tempFile = New-TemporaryFile
try {
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($tempFile.FullName, 'abc', $utf8NoBom)
    Assert-Equal 'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad' (sha256 $tempFile.FullName) 'file sha256'
    Assert-Equal '900150983cd24fb0d6963f7d28e17f72' (md5 $tempFile.FullName) 'file md5'
}
finally {
    Remove-Item -LiteralPath $tempFile.FullName -Force -ErrorAction SilentlyContinue
}

# ---------- 文件 / 计时 / 历史 ----------
$tempDir = Join-Path ([System.IO.Path]::GetTempPath()) ("shellkit_" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tempDir -Force | Out-Null
try {
    $fileA = Join-Path $tempDir 'a.txt'
    $fileB = Join-Path $tempDir 'b.txt'
    Set-Content -LiteralPath $fileA -Value "one`ntwo" -Encoding UTF8
    Set-Content -LiteralPath $fileB -Value 'three' -Encoding UTF8
    $subDir = Join-Path $tempDir 'sub'
    New-Item -ItemType Directory -Path $subDir -Force | Out-Null
    Set-Content -LiteralPath (Join-Path $subDir 'c.txt') -Value 'four' -Encoding UTF8

    $zipPath = Join-Path $tempDir 'out.zip'
    zip $zipPath $fileA $fileB $subDir | Out-Null
    Assert-True (Test-Path -LiteralPath $zipPath) 'zip created'
    Add-Type -AssemblyName System.IO.Compression.FileSystem -ErrorAction SilentlyContinue
    $zipEntries = [System.IO.Compression.ZipFile]::OpenRead($zipPath)
    try {
        Assert-Equal 3 $zipEntries.Entries.Count 'zip entry count'
    }
    finally {
        $zipEntries.Dispose()
    }

    Assert-Equal 2 (lc $fileA).行 'line count'
    Assert-Equal 2 @(big 2 $tempDir).Count 'largest file count'
    Assert-Throws { zip $zipPath $fileA } 'zip refuses to overwrite'
}
finally {
    Remove-Item -LiteralPath $tempDir -Recurse -Force -ErrorAction SilentlyContinue
}

Assert-Equal 42 (time { 42 }) 'time passes output through'
Assert-True ($null -eq (hist 'no-such-command-zzz' 6>$null)) 'history search no match'

# ---------- 交互 / 片段 / 图形 ----------
Assert-Equal 4 (spark 1 3 2 5).Length 'spark length'
Assert-Equal '▁▁▁▁' (spark 7 7 7 7) 'spark flat series'
Assert-Equal '▁█' (spark 0 10) 'spark monotonic'
Assert-Throws { timer 0 } 'timer rejects zero'
Assert-Throws { timer 'abc' } 'timer rejects bad duration'

$snipHome = Join-Path ([System.IO.Path]::GetTempPath()) ("shellkit_snip_" + [guid]::NewGuid().ToString('N'))
$oldSnipHome = $env:SHELLKIT_HOME
$env:SHELLKIT_HOME = $snipHome
try {
    snip add answer 'Write-Output 42' 6>$null | Out-Null
    Assert-Equal 42 (snip run answer) 'snippet run'
    Assert-Equal 1 @(snip 6>$null).Count 'snippet list count'

    snip add greet 'Write-Output "hi {}"' 6>$null | Out-Null
    Assert-Equal 'hi bob' (snip run greet bob) 'snippet placeholder'

    Assert-True ($null -eq (snip run no-such-snippet 6>$null)) 'snippet missing is silent'

    snip rm answer 6>$null | Out-Null
    Assert-Equal 1 @(snip 6>$null).Count 'snippet remove'
}
finally {
    $env:SHELLKIT_HOME = $oldSnipHome
    Remove-Item -LiteralPath $snipHome -Recurse -Force -ErrorAction SilentlyContinue
}

$touchDir = Join-Path ([System.IO.Path]::GetTempPath()) ("shellkit_touch_" + [guid]::NewGuid().ToString('N'))
try {
    $touchFile = Join-Path $touchDir 'deep\new.txt'
    touch $touchFile 6>$null | Out-Null
    Assert-True (Test-Path -LiteralPath $touchFile) 'touch creates nested file'
    touch $touchFile 6>$null | Out-Null
}
finally {
    Remove-Item -LiteralPath $touchDir -Recurse -Force -ErrorAction SilentlyContinue
}

# ---------- 网络 / 时间 ----------
$listener = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Loopback, 0)
$listener.Start()
try {
    $port = $listener.LocalEndpoint.Port
    Assert-True (tcp 127.0.0.1 $port -Quiet) 'tcp open'
    Assert-True (@(dns localhost).Count -ge 1) 'dns localhost'
    Assert-True ([bool](dns 127.0.0.1).HostName) 'dns reverse lookup'
}
finally {
    $listener.Stop()
}

Assert-True ((unix) -is [long]) 'unix seconds'
Assert-True ((unixms) -is [long]) 'unix milliseconds'
Assert-True ($null -ne (now).Utc) 'now utc'
Assert-True ($null -ne (fromunix 1718000000).Local) 'fromunix local'

Write-Host "  Smoke tests passed." -ForegroundColor Gray

# ---------- 分数计算 ----------
# ---------- 分数计算 ----------
Assert-Equal '1/2' (& '==' '1/3 + 1/6' -f) 'fraction add'
Assert-Equal '1' (& '==' '(1/2 + 1/3) * 6/5' -f) 'fraction paren multiply'
Assert-Equal '3/4' (& '==' '0.75' -f) 'fraction from decimal'
Assert-Equal '9/4' (& '==' '(2/3) ^ -2' -f) 'fraction negative power'
Assert-Equal '5/24' (& '==' '1/3! + 1/4!' -f) 'fraction with factorial'
Assert-Throws { & '==' '1/0' -f } 'fraction divide by zero'

# ---------- 进制转换 ----------
Assert-Equal '0xFF' (hex 255) 'hex from dec'
Assert-Equal '0x6' (hex 0b110) 'hex from bin'
Assert-Equal '0b1000' (bin 8) 'bin from dec'
Assert-Equal 255 (dec 0xff) 'dec from hex'
Assert-Equal 6 (dec 0b110) 'dec from bin'
Assert-Equal '0x6' (base 0b110 16) 'base positional'
Assert-Equal '0x6' (base 'bin(110)->hex') 'base arrow syntax'
Assert-Equal '255' (base 'hex(ff)->10') 'base arrow to dec'
Assert-Equal '0xFF' (base 255).Hex 'base all formats'
Assert-True (@(env PATH).Count -ge 1) 'env search'
& { path } 6>$null | Out-Null
