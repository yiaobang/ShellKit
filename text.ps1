# ==================================
# text.ps1
# Text, encoding, time, clipboard, and random helpers
# ==================================

function Join-ArgumentText {
    param([string[]]$Value)

    if ($null -eq $Value) {
        return ''
    }

    return ($Value -join ' ')
}

function ConvertTo-Base64 {
<#
.SYNOPSIS
    Encode text as Base64.

.EXAMPLE
    b64 "hello"
#>
    [CmdletBinding()]
    param(
        [Parameter(Position = 0, ValueFromRemainingArguments = $true, ValueFromPipeline = $true)]
        [AllowEmptyString()]
        [string[]]$Text
    )

    process {
        $value = Join-ArgumentText $Text
        $bytes = [System.Text.Encoding]::UTF8.GetBytes($value)
        [Convert]::ToBase64String($bytes)
    }
}
Set-Alias -Name "b64" -Value ConvertTo-Base64

function ConvertFrom-Base64 {
<#
.SYNOPSIS
    Decode Base64 text as UTF-8.

.EXAMPLE
    fromb64 "aGVsbG8="
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0, ValueFromRemainingArguments = $true, ValueFromPipeline = $true)]
        [string[]]$Text
    )

    process {
        $value = (Join-ArgumentText $Text).Trim()
        $bytes = [Convert]::FromBase64String($value)
        [System.Text.Encoding]::UTF8.GetString($bytes)
    }
}
Set-Alias -Name "fromb64" -Value ConvertFrom-Base64

function ConvertTo-UrlEncoded {
<#
.SYNOPSIS
    URL-encode text.

.EXAMPLE
    urlenc "a b+c"
#>
    [CmdletBinding()]
    param(
        [Parameter(Position = 0, ValueFromRemainingArguments = $true, ValueFromPipeline = $true)]
        [AllowEmptyString()]
        [string[]]$Text
    )

    process {
        [System.Uri]::EscapeDataString((Join-ArgumentText $Text))
    }
}
Set-Alias -Name "urlenc" -Value ConvertTo-UrlEncoded

function ConvertFrom-UrlEncoded {
<#
.SYNOPSIS
    URL-decode text.

.EXAMPLE
    urldec "a%20b%2Bc"
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0, ValueFromRemainingArguments = $true, ValueFromPipeline = $true)]
        [string[]]$Text
    )

    process {
        [System.Uri]::UnescapeDataString((Join-ArgumentText $Text))
    }
}
Set-Alias -Name "urldec" -Value ConvertFrom-UrlEncoded

function Read-JsonSource {
    param([string[]]$InputValue)

    $source = Join-ArgumentText $InputValue
    if ([string]::IsNullOrWhiteSpace($source)) {
        throw "请输入 JSON 文本或文件路径"
    }

    if (Test-Path -LiteralPath $source -PathType Leaf) {
        return (Get-Content -LiteralPath $source -Raw -Encoding UTF8)
    }

    return $source
}

function Format-JsonText {
<#
.SYNOPSIS
    Format JSON text or a JSON file.

.EXAMPLE
    json .\package.json

.EXAMPLE
    '{"a":1}' | json
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0, ValueFromRemainingArguments = $true, ValueFromPipeline = $true)]
        [string[]]$InputObject,

        [ValidateRange(1, 100)]
        [int]$Depth = 32
    )

    process {
        $jsonText = Read-JsonSource $InputObject
        $jsonText | ConvertFrom-Json | ConvertTo-Json -Depth $Depth
    }
}
Set-Alias -Name "json" -Value Format-JsonText

function Compress-JsonText {
<#
.SYNOPSIS
    Minify JSON text or a JSON file.

.EXAMPLE
    minjson .\package.json
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0, ValueFromRemainingArguments = $true, ValueFromPipeline = $true)]
        [string[]]$InputObject,

        [ValidateRange(1, 100)]
        [int]$Depth = 32
    )

    process {
        $jsonText = Read-JsonSource $InputObject
        $jsonText | ConvertFrom-Json | ConvertTo-Json -Depth $Depth -Compress
    }
}
Set-Alias -Name "minjson" -Value Compress-JsonText

function ConvertFrom-Base64UrlPart {
    param([string]$Value)

    $base64 = $Value.Replace('-', '+').Replace('_', '/')
    switch ($base64.Length % 4) {
        2 { $base64 += '==' }
        3 { $base64 += '=' }
        1 { throw "Base64Url 格式错误" }
    }

    $bytes = [Convert]::FromBase64String($base64)
    [System.Text.Encoding]::UTF8.GetString($bytes)
}

function ConvertFrom-Jwt {
<#
.SYNOPSIS
    Decode JWT header and payload without validating the signature.

.EXAMPLE
    jwt "eyJ..."
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [string]$Token,

        [switch]$Raw
    )

    process {
        $parts = $Token.Trim() -split '\.'
        if ($parts.Count -lt 2) {
            throw "JWT 至少需要 header 和 payload 两段"
        }

        $headerJson = ConvertFrom-Base64UrlPart $parts[0]
        $payloadJson = ConvertFrom-Base64UrlPart $parts[1]

        if ($Raw) {
            [PSCustomObject]@{
                Header    = $headerJson
                Payload   = $payloadJson
                Signature = if ($parts.Count -gt 2) { $parts[2] } else { '' }
            }
        }
        else {
            [PSCustomObject]@{
                Header    = $headerJson | ConvertFrom-Json
                Payload   = $payloadJson | ConvertFrom-Json
                Signature = if ($parts.Count -gt 2) { $parts[2] } else { '' }
            }
        }
    }
}
Set-Alias -Name "jwt" -Value ConvertFrom-Jwt

function Get-UnixTime {
<#
.SYNOPSIS
    Get the current Unix timestamp in seconds.

.EXAMPLE
    unix
#>
    [CmdletBinding()]
    param()

    [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
}
Set-Alias -Name "unix" -Value Get-UnixTime

function Get-UnixMillisecond {
<#
.SYNOPSIS
    Get the current Unix timestamp in milliseconds.

.EXAMPLE
    unixms
#>
    [CmdletBinding()]
    param()

    [DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds()
}
Set-Alias -Name "unixms" -Value Get-UnixMillisecond

function ConvertFrom-UnixTime {
<#
.SYNOPSIS
    Convert Unix seconds or milliseconds to local and UTC time.

.EXAMPLE
    fromunix 1718000000
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [long]$Timestamp,

        [switch]$Milliseconds
    )

    $dateTimeOffset = if ($Milliseconds -or $Timestamp -gt 9999999999) {
        [DateTimeOffset]::FromUnixTimeMilliseconds($Timestamp)
    }
    else {
        [DateTimeOffset]::FromUnixTimeSeconds($Timestamp)
    }

    [PSCustomObject]@{
        Local = $dateTimeOffset.LocalDateTime
        Utc   = $dateTimeOffset.UtcDateTime
    }
}
Set-Alias -Name "fromunix" -Value ConvertFrom-UnixTime

function Get-CurrentTimeInfo {
<#
.SYNOPSIS
    Show current local time, UTC time, and Unix timestamps.

.EXAMPLE
    now
#>
    [CmdletBinding()]
    param()

    $utcNow = [DateTimeOffset]::UtcNow
    [PSCustomObject]@{
        Local            = $utcNow.LocalDateTime
        Utc              = $utcNow.UtcDateTime
        UnixSeconds      = $utcNow.ToUnixTimeSeconds()
        UnixMilliseconds = $utcNow.ToUnixTimeMilliseconds()
    }
}
Set-Alias -Name "now" -Value Get-CurrentTimeInfo

function Set-TextClipboard {
    param([Parameter(Mandatory = $true)][string]$Text)

    if (Get-Command Set-Clipboard -ErrorAction SilentlyContinue) {
        Set-Clipboard -Value $Text
        return
    }

    $Text | clip.exe
}

function Copy-CurrentPath {
<#
.SYNOPSIS
    Copy the current directory path to the clipboard.

.EXAMPLE
    pwdc
#>
    [CmdletBinding()]
    param(
        [switch]$PassThru
    )

    $value = (Get-Location).Path
    Set-TextClipboard $value
    if ($PassThru) {
        $value
    }
}
Set-Alias -Name "pwdc" -Value Copy-CurrentPath

function Copy-ItemPath {
<#
.SYNOPSIS
    Copy an item absolute path to the clipboard.

.EXAMPLE
    pathc .\package.json
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true)]
        [Alias('FullName')]
        [string]$Path,

        [switch]$PassThru
    )

    process {
        $resolved = Resolve-Path -LiteralPath $Path -ErrorAction Stop
        $value = $resolved.Path
        Set-TextClipboard $value
        if ($PassThru) {
            $value
        }
    }
}
Set-Alias -Name "pathc" -Value Copy-ItemPath

function Copy-ItemName {
<#
.SYNOPSIS
    Copy an item name to the clipboard.

.EXAMPLE
    namec .\package.json
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true)]
        [Alias('FullName')]
        [string]$Path,

        [switch]$PassThru
    )

    process {
        $item = Get-Item -LiteralPath $Path -ErrorAction Stop
        Set-TextClipboard $item.Name
        if ($PassThru) {
            $item.Name
        }
    }
}
Set-Alias -Name "namec" -Value Copy-ItemName

function New-SecureRandomBytes {
    param([Parameter(Mandatory = $true)][int]$Count)

    $bytes = New-Object byte[] $Count
    $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    try {
        $rng.GetBytes($bytes)
        return $bytes
    }
    finally {
        $rng.Dispose()
    }
}

function New-RandomString {
<#
.SYNOPSIS
    Generate a random string.

.EXAMPLE
    randstr 32
#>
    [CmdletBinding()]
    param(
        [Parameter(Position = 0)]
        [ValidateRange(1, 4096)]
        [int]$Length = 32,

        [string]$Alphabet = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789'
    )

    if ([string]::IsNullOrEmpty($Alphabet)) {
        throw "Alphabet 不能为空"
    }

    $bytes = New-SecureRandomBytes -Count $Length
    $chars = New-Object char[] $Length
    for ($i = 0; $i -lt $Length; $i++) {
        $chars[$i] = $Alphabet[$bytes[$i] % $Alphabet.Length]
    }

    -join $chars
}
Set-Alias -Name "randstr" -Value New-RandomString

function New-RandomHex {
<#
.SYNOPSIS
    Generate random hexadecimal text.

.DESCRIPTION
    Length is the number of hex characters, not bytes.

.EXAMPLE
    randhex 16
#>
    [CmdletBinding()]
    param(
        [Parameter(Position = 0)]
        [ValidateRange(1, 4096)]
        [int]$Length = 32
    )

    $byteCount = [Math]::Ceiling($Length / 2)
    $hex = (New-SecureRandomBytes -Count $byteCount | ForEach-Object { $_.ToString('x2') }) -join ''
    $hex.Substring(0, $Length)
}
Set-Alias -Name "randhex" -Value New-RandomHex
