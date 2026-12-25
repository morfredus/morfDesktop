; morfDesktop installer (Inno Setup 6). Run by scripts\windows\package-win.ps1, which defines:
;   /DAppVersion=<version>  /DAppVersionNum=<a.b.c.0>  /DStageDir=<folder to install>
; ASCII only and no BOM, like every other text file of the repository.

#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif
#ifndef AppVersionNum
  #define AppVersionNum "0.0.0.0"
#endif
#ifndef StageDir
  #error StageDir must be defined (see package-win.ps1)
#endif

[Setup]
; Never change this identifier: it is how a new version finds and replaces the installed one.
AppId={{1419D0D2-45B5-426C-8CFD-39667E87132E}
AppName=morfDesktop
AppVersion={#AppVersion}
AppVerName=morfDesktop {#AppVersion}
AppPublisher=morfredus
AppPublisherURL=https://morfredus.fr
VersionInfoVersion={#AppVersionNum}
DefaultDirName={autopf}\morfDesktop
DefaultGroupName=morfDesktop
AllowNoIcons=yes
SetupIconFile=..\resources\morfdesktop.ico
UninstallDisplayIcon={app}\morfDesktop.exe
OutputBaseFilename=morfDesktop-{#AppVersion}-win64-setup
Compression=lzma2
SolidCompression=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
; Per-user install by default (no administrator rights); the dialog still offers all users.
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
; Close a running morfDesktop instead of failing on a locked file.
CloseApplications=yes

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "french"; MessagesFile: "compiler:Languages\French.isl"

[Files]
Source: "{#StageDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\morfDesktop"; Filename: "{app}\morfDesktop.exe"; WorkingDir: "{app}"
Name: "{autodesktop}\morfDesktop"; Filename: "{app}\morfDesktop.exe"; WorkingDir: "{app}"; Tasks: desktopicon

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Run]
Filename: "{app}\morfDesktop.exe"; Description: "{cm:LaunchProgram,morfDesktop}"; Flags: nowait postinstall skipifsilent

[Code]
// The user's data (settings under HKCU\Software\morfredus\morfDesktop) is kept
// by default; the question defaults to "No".
procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if (CurUninstallStep = usPostUninstall) and not UninstallSilent then
    if MsgBox(ExpandConstant('{cm:KeepData}'), mbConfirmation, MB_YESNO or MB_DEFBUTTON2) = IDYES then
    begin
      RegDeleteKeyIncludingSubkeys(HKCU, 'Software\morfredus\morfDesktop');
    end;
end;

[CustomMessages]
english.KeepData=Also delete your morfDesktop settings?%n%nChoose No to keep them for a later reinstall.
french.KeepData=Supprimer aussi vos reglages morfDesktop ?%n%nChoisir Non pour les conserver en vue d'une reinstallation.
