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
    Resolve host names to IP addresses.

.EXAMPLE
    dns github.com
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$HostName
    )

    [System.Net.Dns]::GetHostAddresses($HostName) |
        ForEach-Object {
            [PSCustomObject]@{
                HostName      = $HostName
                Address       = $_.IPAddressToString
                AddressFamily = $_.AddressFamily.ToString()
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
