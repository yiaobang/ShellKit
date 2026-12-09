# ==================================
# network.ps1
# Lightweight network helpers
# ==================================

function Test-TcpPort {
<#
.SYNOPSIS
    Test whether a TCP host:port is reachable.

.EXAMPLE
    tcp github.com 443

.EXAMPLE
    Test-TcpPort 127.0.0.1 3000 -Quiet
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$HostName,

        [Parameter(Mandatory = $true, Position = 1)]
        [ValidateRange(1, 65535)]
        [int]$Port,

        [Parameter(Position = 2)]
        [ValidateRange(100, 60000)]
        [int]$TimeoutMs = 3000,

        [switch]$Quiet
    )

    $client = New-Object System.Net.Sockets.TcpClient
    $timer = [System.Diagnostics.Stopwatch]::StartNew()
    $open = $false
    $errorText = $null

    try {
        $async = $client.BeginConnect($HostName, $Port, $null, $null)
        $completed = $async.AsyncWaitHandle.WaitOne($TimeoutMs, $false)
        if (-not $completed) {
            $errorText = "Timeout"
        }
        else {
            $client.EndConnect($async)
            $open = $client.Connected
        }
    }
    catch {
        $errorText = $_.Exception.Message
    }
    finally {
        $timer.Stop()
        $client.Close()
    }

    if ($Quiet) {
        return $open
    }

    [PSCustomObject]@{
        Host      = $HostName
        Port      = $Port
        Open      = $open
        ElapsedMs = [Math]::Round($timer.Elapsed.TotalMilliseconds, 0)
        Error     = $errorText
    }
}
Set-Alias -Name "tcp" -Value Test-TcpPort

function Test-HttpEndpoint {
<#
.SYNOPSIS
    Test an HTTP endpoint and return status information.

.EXAMPLE
    http https://example.com

.EXAMPLE
    Test-HttpEndpoint https://example.com -Method Get
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [uri]$Uri,

        [Parameter(Position = 1)]
        [ValidateSet('Head', 'Get')]
        [string]$Method = 'Head',

        [ValidateRange(1, 120)]
        [int]$TimeoutSec = 10,

        [switch]$Quiet
    )

    $timer = [System.Diagnostics.Stopwatch]::StartNew()
    $statusCode = $null
    $statusDescription = $null
    $ok = $false
    $errorText = $null

    try {
        $params = @{
            Uri         = $Uri
            Method      = $Method
            TimeoutSec  = $TimeoutSec
            ErrorAction = 'Stop'
        }

        if ($PSVersionTable.PSVersion.Major -lt 6) {
            $params.UseBasicParsing = $true
        }

        $response = Invoke-WebRequest @params
        $statusCode = [int]$response.StatusCode
        $statusDescription = $response.StatusDescription
        $ok = $statusCode -ge 200 -and $statusCode -lt 400
    }
    catch {
        $errorText = $_.Exception.Message
        if ($_.Exception.Response) {
            $statusCode = [int]$_.Exception.Response.StatusCode
            $statusDescription = $_.Exception.Response.StatusDescription
            $ok = $statusCode -ge 200 -and $statusCode -lt 400
        }
    }
    finally {
        $timer.Stop()
    }

    if ($Quiet) {
        return $ok
    }

    [PSCustomObject]@{
        Uri               = $Uri.AbsoluteUri
        Method            = $Method.ToUpperInvariant()
        Ok                = $ok
        StatusCode        = $statusCode
        StatusDescription = $statusDescription
        ElapsedMs         = [Math]::Round($timer.Elapsed.TotalMilliseconds, 0)
        Error             = $errorText
    }
}
Set-Alias -Name "http" -Value Test-HttpEndpoint

function Resolve-HostName {
<#
.SYNOPSIS
    Resolve a domain to IP addresses, or an IP back to a host name.

.EXAMPLE
    dns github.com

.EXAMPLE
    dns github.com baidu.com

.EXAMPLE
    dns 8.8.8.8

.EXAMPLE
    dns
#>
    [CmdletBinding()]
    param(
        [Parameter(Position = 0, ValueFromRemainingArguments = $true)]
        [string[]]$HostName
    )

    $localOnly = $false
    if (-not $HostName -or $HostName.Count -eq 0) {
        Write-Host '用法: dns <域名|IP> [更多...]    例: dns github.com   dns 8.8.8.8' -ForegroundColor DarkGray
        if (-not $env:COMPUTERNAME) { return }
        $HostName = @($env:COMPUTERNAME)
        $localOnly = $true
    }

    foreach ($raw in $HostName) {
        $target = "$raw".Trim()
        if (-not $target) { continue }

        $ip = $null
        if ([System.Net.IPAddress]::TryParse($target, [ref]$ip)) {
            try {
                $entry = [System.Net.Dns]::GetHostEntry($ip)
                [PSCustomObject]@{
                    HostName      = $entry.HostName
                    Address       = $target
                    AddressFamily = $ip.AddressFamily.ToString()
                }
            }
            catch {
                Write-Host "$target 反查失败" -ForegroundColor DarkYellow
            }
            continue
        }

        try {
            [System.Net.Dns]::GetHostAddresses($target) |
                Where-Object { -not $localOnly -or $_.AddressFamily -eq 'InterNetwork' } |
                ForEach-Object {
                    [PSCustomObject]@{
                        HostName      = $target
                        Address       = $_.IPAddressToString
                        AddressFamily = $_.AddressFamily.ToString()
                    }
                }
        }
        catch {
            $reason = $_.Exception.Message
            if ($_.Exception.InnerException) { $reason = $_.Exception.InnerException.Message }
            Write-Host "$target 解析失败: $reason" -ForegroundColor DarkYellow
        }
    }
}
Set-Alias -Name "dns" -Value Resolve-HostName

function Get-LocalIPAddress {
<#
.SYNOPSIS
    List local IPv4 addresses.

.EXAMPLE
    localip
#>
    [CmdletBinding()]
    param(
        [switch]$All
    )

    if (Get-Command Get-NetIPAddress -ErrorAction SilentlyContinue) {
        $items = Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue |
            Where-Object {
                $All -or ($_.IPAddress -notlike '169.254.*' -and $_.IPAddress -ne '127.0.0.1')
            }

        $items |
            Select-Object InterfaceAlias, IPAddress, PrefixLength, AddressState
        return
    }

    [System.Net.Dns]::GetHostAddresses([System.Net.Dns]::GetHostName()) |
        Where-Object { $_.AddressFamily -eq [System.Net.Sockets.AddressFamily]::InterNetwork } |
        ForEach-Object {
            [PSCustomObject]@{
                InterfaceAlias = ''
                IPAddress      = $_.IPAddressToString
                PrefixLength   = ''
                AddressState   = ''
            }
        }
}
Set-Alias -Name "localip" -Value Get-LocalIPAddress

function Get-PublicIPAddress {
<#
.SYNOPSIS
    查出口公网 IP 和归属地

.EXAMPLE
    ip
#>
    [CmdletBinding()]
    param()

    $tls = [System.Net.ServicePointManager]::SecurityProtocol
    if (-not ($tls -band [System.Net.SecurityProtocolType]::Tls12)) {
        [System.Net.ServicePointManager]::SecurityProtocol = $tls -bor [System.Net.SecurityProtocolType]::Tls12
    }

    try {
        $info = Invoke-RestMethod -Uri 'https://ipinfo.io/json' -TimeoutSec 8 -ErrorAction Stop
        [PSCustomObject]@{
            IP     = $info.ip
            城市   = $info.city
            地区   = $info.region
            国家   = $info.country
            运营商 = $info.org
        }
        return
    }
    catch {
        $firstError = $_.Exception.Message
    }

    try {
        $fallback = Invoke-RestMethod -Uri 'https://api.ipify.org?format=json' -TimeoutSec 8 -ErrorAction Stop
        [PSCustomObject]@{ IP = $fallback.ip }
    }
    catch {
        Write-Host "获取公网 IP 失败: $firstError" -ForegroundColor DarkYellow
    }
}
Set-Alias -Name "ip" -Value Get-PublicIPAddress

function Save-RemoteFile {
<#
.SYNOPSIS
    下载文件，默认存到当前目录，文件名跟着 URL 走

.EXAMPLE
    dl https://example.com/a.zip

.EXAMPLE
    dl https://example.com/a.zip D:\tmp\b.zip
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$Uri,

        [Parameter(Position = 1)]
        [string]$Destination
    )

    $uriObject = [uri]$Uri
    $leaf = [System.IO.Path]::GetFileName($uriObject.AbsolutePath)
    if ([string]::IsNullOrEmpty($leaf)) { $leaf = 'download.bin' }

    if (-not $Destination) {
        $Destination = Join-Path (Get-Location).Path $leaf
    }

    $dest = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Destination)
    if (Test-Path -LiteralPath $dest -PathType Container) {
        $dest = Join-Path $dest $leaf
    }

    $watch = [System.Diagnostics.Stopwatch]::StartNew()
    try {
        Invoke-WebRequest -Uri $Uri -OutFile $dest -UseBasicParsing -ErrorAction Stop
    }
    catch {
        throw "下载失败: $($_.Exception.Message)"
    }
    $watch.Stop()

    $info = Get-Item -LiteralPath $dest
    Write-Host ("✓ {0}  {1}  {2:N1}s" -f $info.Name, (Format-KitSize $info.Length), $watch.Elapsed.TotalSeconds) -ForegroundColor Green
}
Set-Alias -Name "dl" -Value Save-RemoteFile

function Start-StaticServer {
<#
.SYNOPSIS
    把当前目录当静态网站跑起来，Ctrl+C 停止

.PARAMETER Port
    端口，默认 8000

.PARAMETER Root
    站点根目录，默认当前目录

.PARAMETER Open
    启动后自动打开浏览器

.EXAMPLE
    serve

.EXAMPLE
    serve 3000 .\dist -Open
#>
    [CmdletBinding()]
    param(
        [Parameter(Position = 0)]
        [ValidateRange(1, 65535)]
        [int]$Port = 8000,

        [Parameter(Position = 1)]
        [string]$Root = '.',

        [switch]$Open
    )

    $rootPath = (Resolve-Path -LiteralPath $Root -ErrorAction Stop).ProviderPath
    $prefix = "http://localhost:$Port/"
    $listener = New-Object System.Net.HttpListener
    $listener.Prefixes.Add($prefix)

    try {
        $listener.Start()
    }
    catch {
        throw "端口 $Port 启动失败: $($_.Exception.Message)"
    }

    $mime = @{
        '.html'  = 'text/html; charset=utf-8'
        '.htm'   = 'text/html; charset=utf-8'
        '.css'   = 'text/css; charset=utf-8'
        '.js'    = 'application/javascript; charset=utf-8'
        '.mjs'   = 'application/javascript; charset=utf-8'
        '.json'  = 'application/json; charset=utf-8'
        '.svg'   = 'image/svg+xml'
        '.png'   = 'image/png'
        '.jpg'   = 'image/jpeg'
        '.jpeg'  = 'image/jpeg'
        '.gif'   = 'image/gif'
        '.webp'  = 'image/webp'
        '.ico'   = 'image/x-icon'
        '.woff'  = 'font/woff'
        '.woff2' = 'font/woff2'
        '.ttf'   = 'font/ttf'
        '.txt'   = 'text/plain; charset=utf-8'
        '.md'    = 'text/plain; charset=utf-8'
        '.pdf'   = 'application/pdf'
        '.mp4'   = 'video/mp4'
        '.wasm'  = 'application/wasm'
    }

    Write-Host ''
    Write-Host "  服务中  $rootPath" -ForegroundColor Green
    Write-Host "  地址    $prefix" -ForegroundColor Green
    Write-Host "  停止    Ctrl+C" -ForegroundColor DarkGray
    Write-Host ''

    if ($Open) { Start-Process $prefix }

    try {
        while ($listener.IsListening) {
            $context = $listener.GetContext()
            $request = $context.Request
            $response = $context.Response
            $status = 200

            try {
                $relative = [System.Uri]::UnescapeDataString($request.Url.AbsolutePath).TrimStart('/')
                $target = if ($relative) { Join-Path $rootPath $relative.Replace('/', '\') } else { $rootPath }
                $fullTarget = [System.IO.Path]::GetFullPath($target)
                $rootWithSep = $rootPath.TrimEnd('\') + '\'

                if (-not $fullTarget.Equals($rootPath, [System.StringComparison]::OrdinalIgnoreCase) -and
                    -not $fullTarget.StartsWith($rootWithSep, [System.StringComparison]::OrdinalIgnoreCase)) {
                    $status = 403
                    $response.StatusCode = 403
                    $response.Close()
                    continue
                }

                if (Test-Path -LiteralPath $fullTarget -PathType Container) {
                    $index = Join-Path $fullTarget 'index.html'
                    if (Test-Path -LiteralPath $index) {
                        $fullTarget = $index
                    }
                    else {
                        $status = 200
                        $rows = @()
                        if ($relative) {
                            $rows += '<tr><td><a href="../">../</a></td><td>-</td></tr>'
                        }
                        $entries = @(Get-ChildItem -LiteralPath $fullTarget -Force -ErrorAction SilentlyContinue |
                            Sort-Object @{ Expression = { $_.PSIsContainer }; Descending = $true }, Name)

                        foreach ($entry in $entries) {
                            $name = [System.Net.WebUtility]::HtmlEncode($entry.Name)
                            $href = [System.Uri]::EscapeDataString($entry.Name)
                            $size = '-'
                            if ($entry.PSIsContainer) {
                                $href = "$href/"
                                $name = "$name/"
                            }
                            else {
                                $size = Format-KitSize $entry.Length
                            }
                            $rows += "<tr><td><a href=""$href"">$name</a></td><td>$size</td></tr>"
                        }

                        $title = [System.Net.WebUtility]::HtmlEncode("/$relative")
                        $html = @"
<!doctype html>
<meta charset="utf-8">
<title>$title</title>
<style>
body{font-family:"Segoe UI",system-ui,sans-serif;margin:2rem;color:#222}
h3{font-weight:600}
td{padding:3px 24px 3px 0;font-size:14px}
a{text-decoration:none;color:#0366d6}
a:hover{text-decoration:underline}
</style>
<h3>$title</h3>
<table>$($rows -join "`n")</table>
"@

                        $bytes = [System.Text.Encoding]::UTF8.GetBytes($html)
                        $response.ContentType = 'text/html; charset=utf-8'
                        $response.ContentLength64 = $bytes.Length
                        $response.OutputStream.Write($bytes, 0, $bytes.Length)
                        $response.Close()
                        Write-Host ("  {0} /{1}  200" -f $request.HttpMethod, $relative) -ForegroundColor DarkGray
                        continue
                    }
                }

                if (-not (Test-Path -LiteralPath $fullTarget -PathType Leaf)) {
                    $status = 404
                    $response.StatusCode = 404
                    $body = [System.Text.Encoding]::UTF8.GetBytes("404  /$relative")
                    $response.ContentType = 'text/plain; charset=utf-8'
                    $response.OutputStream.Write($body, 0, $body.Length)
                    $response.Close()
                    Write-Host ("  {0} /{1}  404" -f $request.HttpMethod, $relative) -ForegroundColor DarkYellow
                    continue
                }

                $extension = [System.IO.Path]::GetExtension($fullTarget).ToLowerInvariant()
                $contentType = if ($mime.ContainsKey($extension)) { $mime[$extension] } else { 'application/octet-stream' }
                $bytes = [System.IO.File]::ReadAllBytes($fullTarget)
                $response.ContentType = $contentType
                $response.ContentLength64 = $bytes.Length
                $response.OutputStream.Write($bytes, 0, $bytes.Length)
                $response.Close()
                Write-Host ("  {0} /{1}  200  {2}" -f $request.HttpMethod, $relative, $contentType) -ForegroundColor DarkGray
            }
            catch {
                try {
                    $response.StatusCode = 500
                    $response.Close()
                }
                catch { }
                Write-Host ("  {0} /{1}  500  {2}" -f $request.HttpMethod, $relative, $_.Exception.Message) -ForegroundColor DarkYellow
            }
        }
    }
    finally {
        $listener.Stop()
        $listener.Close()
        Write-Host ''
        Write-Host '  已停止' -ForegroundColor DarkGray
    }
}
Set-Alias -Name "serve" -Value Start-StaticServer
