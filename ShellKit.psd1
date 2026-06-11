@{
    RootModule        = 'ShellKit.psm1'
    ModuleVersion     = '1.0.0'
    GUID              = '3bb382c8-6c7d-4d9b-96bb-808260b40664'
    Author            = 'yiaobang'
    CompanyName       = 'Personal'
    Description       = 'A practical PowerShell toolkit with calculator, math helpers, development shortcuts, text helpers, network checks, and file helpers.'
    PowerShellVersion = '5.1'

    FunctionsToExport = @(
        'Open-VSCode', 'Open-Explorer', 'Edit-Profile', 'Edit-Tools', 'Edit-Calculator', 'Edit-Help',
        'Update-Profile', 'Get-CommandPath', 'Test-Network',
        'New-Directory', 'Get-DirectorySize',
        'Get-PortInfo', 'Stop-Port', 'Get-ProcessInfo',
        'Backup-File', 'Expand-ArchiveFile',
        'ConvertTo-Hexadecimal', 'ConvertTo-Binary',
        'Get-FileHashValue', 'Get-SHA256Hash', 'Get-MD5Hash', 'Get-SHA1Hash', 'Get-StringHash',
        'New-GuidText',
        'Invoke-Calculator',
        'Get-Factorial', 'Get-Combination', 'Get-Permutation',
        'Get-GreatestCommonDivisor', 'Get-LeastCommonMultiple',
        'Get-Power', 'Get-SquareRoot',
        'Get-Sine', 'Get-Cosine', 'Get-Tangent',
        'Get-Logarithm', 'Get-Logarithm10', 'Get-NaturalLogarithm',
        'Get-Exponential', 'Get-AbsoluteValue', 'Get-RoundedNumber',
        'ConvertTo-Base64', 'ConvertFrom-Base64',
        'ConvertTo-UrlEncoded', 'ConvertFrom-UrlEncoded',
        'Format-JsonText', 'Compress-JsonText', 'ConvertFrom-Jwt',
        'Get-UnixTime', 'Get-UnixMillisecond', 'ConvertFrom-UnixTime', 'Get-CurrentTimeInfo',
        'Copy-CurrentPath', 'Copy-ItemPath', 'Copy-ItemName',
        'New-RandomString', 'New-RandomHex',
        'Test-TcpPort', 'Test-HttpEndpoint', 'Resolve-HostName', 'Get-LocalIPAddress',
        'Get-YiaobangHelp'
    )

    AliasesToExport = @(
        'c.', 'vscode', 'e.', 'profile', 'toolbox', 'calcbox', 'helpbox',
        'reload', 'Reload-Profile', 'which', 'online',
        'take', 'mkcd', 'du',
        'port', 'kill-port', 'pid-info',
        'bak', 'extract', 'expand',
        'hex', 'bin',
        'hash', 'sha256', 'md5', 'sha1', 'strhash',
        'guid', 'uuid',
        '==',
        'factorial', 'C', 'P', 'gcd', 'lcm',
        'pow', 'sqrt', 'sin', 'cos', 'tan', 'log', 'log10', 'ln', 'exp', 'abs', 'round',
        'b64', 'fromb64', 'urlenc', 'urldec',
        'json', 'minjson', 'jwt',
        'unix', 'unixms', 'fromunix', 'now',
        'pwdc', 'pathc', 'namec',
        'randstr', 'randhex',
        'tcp', 'http', 'dns', 'localip',
        'help'
    )

    CmdletsToExport   = @()
    VariablesToExport = @()
    RequiredModules   = @()

    PrivateData = @{
        PSData = @{
            Tags       = @('powershell', 'tools', 'calculator', 'math', 'text', 'network')
            LicenseUri = 'https://opensource.org/license/mit'
            ProjectUri = ''
        }
    }
}
