; CellMemo Inno Setup スクリプト (777Labs)
; 注意: 日本語表示のため必ず UTF-8 (BOM付き: EF BB BF) + CRLF で保存すること

#define MyAppName "CellMemo"
#define MyAppVersion "1.1.0"
#define MyAppPublisher "777Labs"
#define MyAppExeName "CellMemo.exe"

[Setup]
; アプリ固有のGUID（公開後のバージョンアップでも絶対に変更しないこと。開き波括弧のみ二重 {{ にする）
AppId={{A1D09046-C3B5-43E2-91F8-4F8B747E743E}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppVerName={#MyAppName} v{#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={autopf}\777Labs\{#MyAppName}
DefaultGroupName=777Labs\{#MyAppName}
AllowNoIcons=yes
PrivilegesRequired=admin
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
CloseApplications=yes
RestartApplications=no
AppMutex=Global\CellMemo_SingleInstance_Mutex_8F9A2B1C,Local\CellMemo_SingleInstance_Mutex_8F9A2B1C
SetupIconFile=..\assets\icon.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
OutputDir=..\dist
OutputBaseFilename=CellMemo_Setup_v{#MyAppVersion}
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
DisableProgramGroupPage=yes
ChangesAssociations=yes

[Languages]
Name: "japanese"; MessagesFile: "compiler:Languages\Japanese.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked
Name: "associatecsv"; Description: ".csv / .tsv ファイルの「プログラムから開く」に {#MyAppName} を登録する"; GroupDescription: "ファイルの関連付け:"; Flags: unchecked

[Files]
Source: "..\publish\*"; DestDir: "{app}"; Excludes: "*.pdb"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "..\LICENSE"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{group}\{#MyAppName} をアンインストール"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Registry]
Root: HKLM; Subkey: "Software\Classes\777Labs.CellMemo.1"; ValueType: string; ValueName: ""; ValueData: "CellMemo Spreadsheet Document"; Flags: uninsdeletekey; Tasks: associatecsv
Root: HKLM; Subkey: "Software\Classes\777Labs.CellMemo.1\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\{#MyAppExeName},0"; Tasks: associatecsv
Root: HKLM; Subkey: "Software\Classes\777Labs.CellMemo.1\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#MyAppExeName}"" ""%1"""; Tasks: associatecsv
Root: HKLM; Subkey: "Software\Classes\Applications\{#MyAppExeName}"; ValueType: string; ValueName: "FriendlyAppName"; ValueData: "{#MyAppName}"; Flags: uninsdeletekey; Tasks: associatecsv
Root: HKLM; Subkey: "Software\Classes\Applications\{#MyAppExeName}\SupportedTypes"; ValueType: string; ValueName: ".csv"; ValueData: ""; Tasks: associatecsv
Root: HKLM; Subkey: "Software\Classes\Applications\{#MyAppExeName}\SupportedTypes"; ValueType: string; ValueName: ".tsv"; ValueData: ""; Tasks: associatecsv
Root: HKLM; Subkey: "Software\Classes\Applications\{#MyAppExeName}\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#MyAppExeName}"" ""%1"""; Tasks: associatecsv
Root: HKLM; Subkey: "Software\Classes\.csv\OpenWithProgids"; ValueType: string; ValueName: "777Labs.CellMemo.1"; ValueData: ""; Flags: uninsdeletevalue; Tasks: associatecsv
Root: HKLM; Subkey: "Software\Classes\.tsv\OpenWithProgids"; ValueType: string; ValueName: "777Labs.CellMemo.1"; ValueData: ""; Flags: uninsdeletevalue; Tasks: associatecsv

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#StringChange(MyAppName, '&', '&&')}}"; Flags: nowait postinstall skipifsilent runasoriginaluser

[Code]
procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  UserDataDir: string;
begin
  if (CurUninstallStep = usPostUninstall) and (not UninstallSilent) then
  begin
    UserDataDir := ExpandConstant('{localappdata}\777Labs\{#MyAppName}');
    if DirExists(UserDataDir) then
    begin
      if MsgBox(
        'ユーザー領域に保存されている設定ファイル・セッション履歴・ログ' + #13#10 +
        '（' + UserDataDir + '）も一緒に削除しますか？' + #13#10#13#10 +
        '※ 再インストール時に設定や履歴を引き継ぐ場合は「いいえ」を選択してください。',
        mbConfirmation, MB_YESNO or MB_DEFBUTTON2) = IDYES then
      begin
        DelTree(UserDataDir, True, True, True);
      end;
    end;
  end;
end;
