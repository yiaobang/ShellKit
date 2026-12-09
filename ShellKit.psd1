@{
    RootModule        = 'ShellKit.psm1'
    ModuleVersion     = '1.3.0'
    GUID              = '3bb382c8-6c7d-4d9b-96bb-808260b40664'
    Author            = 'ShellKit Contributors'
    CompanyName       = 'ShellKit'
    Copyright         = '(c) ShellKit Contributors. MIT License.'
    Description       = 'A practical PowerShell toolbox: expression calculator with factorial, symbol math helpers, text encoding, hashing, clipboard, network checks, and daily command-line shortcuts behind one entry point.'
    PowerShellVersion = '5.1'

    FunctionsToExport = @(
        'Invoke-Kit', 'Show-KitHelp',
        'Open-VSCode', 'Open-Explorer', 'Edit-Profile', 'Edit-Tools', 'Edit-Calculator', 'Edit-Help',
        'Update-Profile', 'Get-CommandPath', 'Test-Network', 'Enter-Home', 'Get-SystemOverview',
        'New-Directory', 'Set-LocationUp', 'Get-DirectorySize',
        'Get-PortInfo', 'Stop-Port', 'Get-ProcessInfo',
        'Backup-File', 'Expand-ArchiveFile', 'Compress-ItemToZip', 'Get-LargestFile',
        'Measure-TextFile', 'Measure-CommandTime', 'Invoke-Watch', 'Search-History', 'Get-BatteryStatus',
        'Select-Interactive', 'Invoke-Snippet', 'Start-Countdown', 'Show-Sparkline', 'New-EmptyFile',
        'ConvertTo-Hexadecimal', 'ConvertTo-Binary',
        'Get-FileHashValue', 'Get-SHA256Hash', 'Get-MD5Hash', 'Get-SHA1Hash', 'Get-StringHash',
        'New-GuidText', 'New-Password',
        'Invoke-Calculator',
        'Get-Factorial', 'Get-Combination', 'Get-Permutation',
        'Get-GreatestCommonDivisor', 'Get-LeastCommonMultiple',
        'Get-Power', 'Get-SquareRoot', 'Get-Sum', 'Get-PiConstant',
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
        'Get-PublicIPAddress', 'Save-RemoteFile', 'Start-StaticServer',
        'ConvertTo-Decimal', 'Convert-NumberBase','Get-PathEntry', 'Get-EnvironmentVariable'
    )

    AliasesToExport = @(
        'sk', 'sk-help', 'myhelp',
        'c.', 'vscode', 'e.', 'profile', 'toolbox', 'calcbox', 'helpbox',
        'reload', 'Reload-Profile', 'which', 'online', '~', 'sys',
        'take', 'mkcd', 'up', 'du',
        'port', 'kill-port', 'pid-info',
        'bak', 'extract', 'expand', 'zip', 'big', 'lc', 'touch',
        'time', 'watch', 'hist', 'battery',
        'pick', 'snip', 'timer', 'spark',
        'hex', 'bin',
        'hash', 'sha256', 'md5', 'sha1', 'strhash',
        'guid', 'uuid', 'pass',
        '==',
        'f!', 'factorial', 'C', 'P', 'gcd', 'lcm',
        'sq', 'sqrt', '^', 'sum', 'pi',
        '√', '∑', 'π',
        'pow', 'sin', 'cos', 'tan', 'log', 'log10', 'ln', 'exp', 'abs', 'round',
        'b64', 'fromb64', 'urlenc', 'urldec',
        'json', 'minjson', 'jwt',
        'unix', 'unixms', 'fromunix', 'now',
        'pwdc', 'pathc', 'namec',
        'randstr', 'randhex',
        'tcp', 'http', 'dns', 'localip', 'ip', 'dl', 'serve',
        'dec', 'base','path', 'env'
    )

    CmdletsToExport   = @()
    VariablesToExport = @()
    RequiredModules   = @()

    PrivateData = @{
        PSData = @{
            Tags       = @('powershell', 'toolbox', 'tools', 'calculator', 'math', 'text', 'network')
            LicenseUri = 'https://opensource.org/license/mit'
            ProjectUri = ''
        }
    }
}
