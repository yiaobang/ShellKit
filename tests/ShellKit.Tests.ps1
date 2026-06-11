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

Assert-Equal 25 (& '==' '(2 + 3) ^ 2') 'calculator power'
Assert-Equal 1024 (& '==' '2 ** 10') 'calculator double-star power'
Assert-Equal 14 (& '==' '2(3 + 4)') 'calculator implicit multiply before paren'
Assert-Equal 21 (& '==' '(1 + 2)(3 + 4)') 'calculator implicit multiply between parens'
Assert-Equal 256 (& '==' '0xff + 1') 'calculator hex literal'
Assert-Equal 15 (& '==' '0b1010 + 5') 'calculator binary literal'
Assert-Equal 1002 (& '==' '1_000 + 2') 'calculator numeric underscore'
Assert-Equal 6.28318530718 (& '==' '2pi') 'calculator pi implicit multiply'
Assert-Equal 7.389056098931 (& '==' 'e ^ 2') 'calculator e constant'
Assert-Equal 4 (sqrt 16) 'sqrt'
Assert-Equal 0.5 (sin 30) 'sin degrees'
Assert-Equal 3 (log 8 2) 'log base'
Assert-Equal 120 (C 10 3) 'combination'
Assert-Equal 6 (gcd 48 18) 'gcd'

Assert-Equal 'aGVsbG8=' (b64 hello) 'base64 encode'
Assert-Equal 'hello' (fromb64 aGVsbG8=) 'base64 decode'
Assert-Equal 'a%20b%2Bc' (urlenc 'a b+c') 'url encode'
Assert-Equal 'a b+c' (urldec 'a%20b%2Bc') 'url decode'
Assert-Equal '{"a":1}' (minjson '{"a":1}') 'json minify'
Assert-Equal '123' ((jwt 'eyJhbGciOiJub25lIn0.eyJzdWIiOiIxMjMifQ.').Payload.sub) 'jwt decode'

Assert-Equal '900150983cd24fb0d6963f7d28e17f72' (Get-StringHash 'abc' MD5) 'string md5'
Assert-Match (guid) '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' 'guid'
Assert-Match (uuid -NoHyphen) '^[0-9a-f]{32}$' 'uuid no hyphen'
Assert-Equal 12 (randstr 12).Length 'random string length'
Assert-Equal 15 (randhex 15).Length 'random hex length'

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

$listener = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Loopback, 0)
$listener.Start()
try {
    $port = $listener.LocalEndpoint.Port
    Assert-True (tcp 127.0.0.1 $port -Quiet) 'tcp open'
}
finally {
    $listener.Stop()
}

Assert-True ((unix) -is [long]) 'unix seconds'
Assert-True ((unixms) -is [long]) 'unix milliseconds'
Assert-True ($null -ne (now).Utc) 'now utc'
Assert-True ($null -ne (fromunix 1718000000).Local) 'fromunix local'

Write-Host "  Smoke tests passed." -ForegroundColor Gray
