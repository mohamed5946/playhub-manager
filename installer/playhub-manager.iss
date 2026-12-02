; PlayHub Manager — Inno Setup installer script
; Builds the normal Windows setup program: installs to
; C:\Program Files\PlayHub Manager, creates a desktop icon and a
; Start menu entry, plus an uninstaller. Unsigned build (no code
; signing certificate) — Windows SmartScreen will show a warning
; on first run; choose "Run anyway" / "More info".
;
; Compiled in CI with:  iscc installer\playhub-manager.iss
; (run from the repository root, after `flutter build windows --release`)

#define MyAppName "PlayHub Manager"
#define MyAppVersion "1.2.0"
#define MyAppPublisher "PlayHub Manager"
#define MyAppExeName "playhub_manager.exe"

[Setup]
AppId={{8B2E99D4-8FB7-4AD7-A856-765A17A3B3BA}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppVerName={#MyAppName} {#MyAppVersion}
VersionInfoVersion=1.2.0.0
DefaultDirName={autopf}\{#MyAppName}
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
ArchitecturesInstallIn64BitMode=x64
PrivilegesRequired=admin
WizardStyle=modern
UninstallDisplayIcon={app}\{#MyAppExeName}
OutputDir=..
OutputBaseFilename=playhub-manager-setup-v1.2.0-phase1
Compression=lzma2
SolidCompression=yes
; No SetupIconFile: ISCC rejects the Flutter-built exe as an icon
; source ("Resource update error: Icon file is invalid"), so the
; setup program uses Inno Setup's default icon instead.

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "arabic"; MessagesFile: "compiler:Languages\Arabic.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
; Everything produced by `flutter build windows --release`:
; the exe, flutter_windows.dll, data/ and the plugin DLLs.
Source: "..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{commondesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#StringChange(MyAppName, '&', '&&')}}"; Flags: nowait postinstall skipifsilent
