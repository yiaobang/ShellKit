[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [ValidatePattern('^\d+\.\d+\.\d+$')]
    [string]$PackageVersion,

    [Parameter(Mandatory)]
    [ValidatePattern('^https://')]
    [string]$InstallerUrl,

    [Parameter(Mandatory)]
    [ValidatePattern('^[A-Fa-f0-9]{64}$')]
    [string]$InstallerSha256,

    [Parameter(Mandatory)]
    [string]$OutputRoot,

    [string]$ReleaseDate = (Get-Date -Format 'yyyy-MM-dd')
)

$ErrorActionPreference = 'Stop'

$packageIdentifier = 'yiaobang.ShellKit'
$publisher = 'yiaobang'
$packageName = 'ShellKit'
$projectUrl = 'https://github.com/yiaobang/ShellKit'
$manifestVersion = '1.10.0'
$appId = '{D448B3D3-0B9E-4264-B490-DAE245DB5D6F}_is1'

$versionDirectory = Join-Path $OutputRoot 'manifests\y\yiaobang\ShellKit'
$versionDirectory = Join-Path $versionDirectory $PackageVersion
New-Item -ItemType Directory -Path $versionDirectory -Force | Out-Null

$versionManifest = @"
# yaml-language-server: `$schema=https://aka.ms/winget-manifest.version.$manifestVersion.schema.json
PackageIdentifier: $packageIdentifier
PackageVersion: $PackageVersion
DefaultLocale: en-US
ManifestType: version
ManifestVersion: $manifestVersion
"@

$installerManifest = @"
# yaml-language-server: `$schema=https://aka.ms/winget-manifest.installer.$manifestVersion.schema.json
PackageIdentifier: $packageIdentifier
PackageVersion: $PackageVersion
InstallerType: inno
Scope: machine
InstallModes:
- interactive
- silent
- silentWithProgress
UpgradeBehavior: install
ReleaseDate: $ReleaseDate
AppsAndFeaturesEntries:
- DisplayName: $packageName
  Publisher: $publisher
  ProductCode: '$appId'
Installers:
- Architecture: x64
  InstallerUrl: $InstallerUrl
  InstallerSha256: $($InstallerSha256.ToUpperInvariant())
ManifestType: installer
ManifestVersion: $manifestVersion
"@

$localeManifest = @"
# yaml-language-server: `$schema=https://aka.ms/winget-manifest.defaultLocale.$manifestVersion.schema.json
PackageIdentifier: $packageIdentifier
PackageVersion: $PackageVersion
PackageLocale: en-US
Publisher: $publisher
PublisherUrl: $projectUrl
PublisherSupportUrl: $projectUrl/issues
PackageName: $packageName
PackageUrl: $projectUrl
License: MIT
LicenseUrl: $projectUrl/blob/main/LICENSE
ShortDescription: A practical PowerShell toolkit for daily command-line work.
Description: ShellKit is a PowerShell module that provides calculator, math, text, hash, network, archive, path, clipboard, and developer shortcut commands for daily terminal work.
Moniker: shellkit
Tags:
- powershell
- command-line
- tools
- calculator
- network
- text
ManifestType: defaultLocale
ManifestVersion: $manifestVersion
"@

Set-Content -Path (Join-Path $versionDirectory "$packageIdentifier.yaml") -Value $versionManifest -Encoding utf8
Set-Content -Path (Join-Path $versionDirectory "$packageIdentifier.installer.yaml") -Value $installerManifest -Encoding utf8
Set-Content -Path (Join-Path $versionDirectory "$packageIdentifier.locale.en-US.yaml") -Value $localeManifest -Encoding utf8

Write-Output $versionDirectory
