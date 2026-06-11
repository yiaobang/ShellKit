#define MyAppName "ShellKit"
#define MyAppPublisher "yiaobang"
#define MyAppURL "https://github.com/yiaobang/ShellKit"
#define MyAppVersion GetEnv("SHELLKIT_VERSION")

#if MyAppVersion == ""
  #define MyAppVersion "1.0.0"
#endif

[Setup]
AppId={{D448B3D3-0B9E-4264-B490-DAE245DB5D6F}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppVerName={#MyAppName} {#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}/issues
AppUpdatesURL={#MyAppURL}/releases
DefaultDirName={autopf}\WindowsPowerShell\Modules\ShellKit
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
DisableDirPage=yes
OutputDir=..\dist
OutputBaseFilename=ShellKit-{#MyAppVersion}-Setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
PrivilegesRequired=admin
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
UninstallDisplayName={#MyAppName}
LicenseFile=..\LICENSE
VersionInfoVersion={#MyAppVersion}
VersionInfoCompany={#MyAppPublisher}
VersionInfoDescription={#MyAppName} PowerShell module installer
VersionInfoProductName={#MyAppName}
VersionInfoProductVersion={#MyAppVersion}

[Files]
Source: "..\ShellKit.psd1"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\ShellKit.psm1"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\calculator.ps1"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\tools.ps1"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\text.ps1"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\network.ps1"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\archive.ps1"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\help.ps1"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\README.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\LICENSE"; DestDir: "{app}"; Flags: ignoreversion

[Run]
Filename: "powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -Command ""Import-Module '{app}\ShellKit.psd1' -Force; Get-Module ShellKit | Out-Null"""; Flags: runhidden
