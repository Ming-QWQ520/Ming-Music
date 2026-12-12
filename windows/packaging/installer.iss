; Windows installer (Inno Setup 6). CI usage:
;   iscc /DAppVersion=3.0.0 /DAppArch=x64 /DSourceDir=<absolute Release directory> \
;     /DOutputBaseFilename=<output base name> windows\packaging\installer.iss

#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif
#ifndef AppArch
  #define AppArch "x64"
#endif
#define AppUserModelId "Ming-QWQ520.MingMusic"

[Setup]
AppId={{6F2C3E2A-6E1B-4C55-9C2A-3D2B0E9A7B10}
AppName=MingMusic
AppVersion={#AppVersion}
AppPublisher=Ming-QWQ520
AppPublisherURL=https://github.com/Ming-QWQ520/Ming-Music
AppSupportURL=https://github.com/Ming-QWQ520/Ming-Music/issues
AppUpdatesURL=https://github.com/Ming-QWQ520/Ming-Music/releases
DefaultDirName={autopf}\MingMusic
DefaultGroupName=MingMusic
DisableProgramGroupPage=yes
LicenseFile=..\..\LICENSE
OutputDir=..\..\dist
#ifdef OutputBaseFilename
OutputBaseFilename={#OutputBaseFilename}
#elif AppArch == "arm64"
OutputBaseFilename=MingMusic-{#AppVersion}-windows-arm64-setup
#elif AppArch == "x64"
OutputBaseFilename=MingMusic-{#AppVersion}-windows-x64-setup
#else
#error Unsupported AppArch; expected x64 or arm64
#endif
SetupIconFile=..\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\ming_music.exe
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
#if AppArch == "arm64"
; Inno Setup 6.3 architecture identifier for native Arm64 Windows.
ArchitecturesAllowed=arm64
ArchitecturesInstallIn64BitMode=arm64
#elif AppArch == "x64"
; x64compatible also permits x64 emulation on Arm64 Windows, preserving the
; behavior of existing x64 installers.
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
#else
#error Unsupported AppArch; expected x64 or arm64
#endif
PrivilegesRequiredOverridesAllowed=dialog
CloseApplications=yes

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
#ifdef SourceDir
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
#elif AppArch == "arm64"
Source: "..\..\build\windows\arm64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
#elif AppArch == "x64"
Source: "..\..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
#else
#error Unsupported AppArch; expected x64 or arm64
#endif

[Icons]
Name: "{autoprograms}\MingMusic"; Filename: "{app}\ming_music.exe"; AppUserModelID: "{#AppUserModelId}"
Name: "{autodesktop}\MingMusic"; Filename: "{app}\ming_music.exe"; AppUserModelID: "{#AppUserModelId}"; Tasks: desktopicon

[Registry]
Root: HKCU; Subkey: "Software\Classes\AppUserModelId\{#AppUserModelId}"; ValueType: string; ValueName: "DisplayName"; ValueData: "MingMusic"; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\AppUserModelId\{#AppUserModelId}"; ValueType: string; ValueName: "IconUri"; ValueData: "{app}\data\flutter_assets\assets\app_icon.png"; Flags: uninsdeletekey

[Run]
Filename: "{app}\ming_music.exe"; Description: "{cm:LaunchProgram,MingMusic}"; Flags: nowait postinstall skipifsilent
