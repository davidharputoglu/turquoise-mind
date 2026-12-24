; TurquoiseMind — script d'installation Windows (Inno Setup 6).
; Compilé par .github/workflows/release.yml :
;   iscc /DMyAppVersion=<version> windows\installer\turquoisemind.iss
; L'installateur laisse choisir le dossier d'installation (page standard)
; et la langue de l'assistant (français, anglais, turc, espagnol, portugais,
; italien ; l'arabe n'existe pas dans Inno Setup, l'anglais est utilisé).

#ifndef MyAppVersion
  #define MyAppVersion "0.1.0"
#endif

#define MyAppName "TurquoiseMind"
#define MyAppPublisher "David HARPUTOGLU"
#define MyAppURL "https://github.com/davidharputoglu/turquoise-mind"
#define MyAppExeName "turquoise_mind.exe"

[Setup]
; Identifiant fixe de l'application (ne pas changer entre deux versions).
AppId={{8F3C2A54-6D7B-4E19-9E2B-3C5D7A1F0B64}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppVerName={#MyAppName} {#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}
AppUpdatesURL={#MyAppURL}
; Installation par utilisateur (pas besoin de droits administrateur) ;
; le dossier reste modifiable dans l'assistant.
DefaultDirName={autopf}\{#MyAppName}
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
OutputDir=..\..\dist
OutputBaseFilename=TurquoiseMind-{#MyAppVersion}-windows-x64-setup
SetupIconFile=..\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
; Affiche la page de choix de la langue (6 langues ci-dessous).
ShowLanguageDialog=auto

[Languages]
Name: "french"; MessagesFile: "compiler:Languages\French.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "turkish"; MessagesFile: "compiler:Languages\Turkish.isl"
Name: "spanish"; MessagesFile: "compiler:Languages\Spanish.isl"
Name: "portuguese"; MessagesFile: "compiler:Languages\Portuguese.isl"
Name: "italian"; MessagesFile: "compiler:Languages\Italian.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "..\..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#StringChange(MyAppName, '&', '&&')}}"; Flags: nowait postinstall skipifsilent
; Relance après une mise à jour silencieuse, sauf si /NORELAUNCH est passé
; (mise à jour appliquée à la fermeture du jeu, sans relance).
Filename: "{app}\{#MyAppExeName}"; Flags: nowait; Check: ShouldRelaunch

[Code]
function HasSwitch(const Name: String): Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 1 to ParamCount do
    if CompareText(ParamStr(I), Name) = 0 then Result := True;
end;

function ShouldRelaunch: Boolean;
begin
  Result := HasSwitch('/UPDATE') and not HasSwitch('/NORELAUNCH');
end;

function InitializeSetup: Boolean;
var
  Waited: Integer;
begin
  Result := True;
  // Mise à jour automatique (/UPDATE) : le jeu est encore ouvert. On attend
  // qu'il se ferme (mutex créé par le lanceur Windows), sans aucune fenêtre.
  // L'installateur est lancé à la fermeture du jeu : 2 minutes suffisent
  // largement. Au-delà, on abandonne : le prochain démarrage réessaiera.
  if HasSwitch('/UPDATE') then
  begin
    Waited := 0;
    while CheckForMutexes('TurquoiseMind.SingleInstance') do
    begin
      if Waited >= 240 then
      begin
        Result := False;
        Exit;
      end;
      Sleep(500);
      Waited := Waited + 1;
    end;
  end;
end;
