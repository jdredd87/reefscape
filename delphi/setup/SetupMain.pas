unit SetupMain;

{ Installs, updates and removes the Reefscape screensaver for the current Windows user.

  Installing puts these in place (nothing needs administrator rights):
    %LOCALAPPDATA%\Programs\Reefscape\Reefscape.scr        the screensaver
    %LOCALAPPDATA%\Programs\Reefscape\ReefscapeSetup.exe   a copy of this program: the uninstaller
    Start menu > Reefscape screensaver                      chooses Reefscape and opens Screen Saver Settings
    an entry under Settings > Apps > Installed apps

  Command line:
    (nothing)     ask, then install or update
    /uninstall    ask, then remove
    /silent       no questions and no messages (with or without /uninstall); the exit code is 0 when it worked
    /select       with /silent: also make Reefscape the current screensaver }

interface

procedure RunSetup;

implementation

uses
  Winapi.Windows, Winapi.ShlObj, Winapi.ActiveX, Winapi.ShellAPI,
  System.SysUtils, System.Classes, System.IOUtils, System.Zip, System.UITypes, System.Win.Registry, System.Win.ComObj,
  Vcl.Forms, Vcl.Dialogs;

const
  Title = 'Reefscape Setup';
  ScrName = 'Reefscape.scr';
  UninstKey = 'Software\Microsoft\Windows\CurrentVersion\Uninstall\Reefscape';
  SettingsKey = 'Software\Reefscape';
  DesktopKey = 'Control Panel\Desktop';
  SaverValue = 'SCRNSAVE.EXE';
  HomePage = 'https://github.com/jdredd87/reefscape';

var
  Silent: Boolean;

function InstallDir: string;
begin
  Result := TPath.Combine(GetEnvironmentVariable('LOCALAPPDATA'), 'Programs\Reefscape');
end;

function ScrPath: string;
begin
  Result := TPath.Combine(InstallDir, ScrName);
end;

function UninstallerPath: string;
begin
  Result := TPath.Combine(InstallDir, 'ReefscapeSetup.exe');
end;

function ShortcutPath: string;
begin
  Result := TPath.Combine(GetEnvironmentVariable('APPDATA'),
    'Microsoft\Windows\Start Menu\Programs\Reefscape screensaver.lnk');
end;

function SystemFile(const Name: string): string;
var
  Buf: array [0 .. MAX_PATH] of Char;
begin
  GetSystemDirectory(Buf, MAX_PATH);
  Result := TPath.Combine(Buf, Name);
end;

{ this program's own version, e.g. 1.0.1 }
function OwnVersion: string;
var
  Size, Handle, Len: DWORD;
  Buf: TBytes;
  Info: PVSFixedFileInfo;
begin
  Result := '';
  Size := GetFileVersionInfoSize(PChar(ParamStr(0)), Handle);
  if Size = 0 then Exit;
  SetLength(Buf, Size);
  if GetFileVersionInfo(PChar(ParamStr(0)), 0, Size, Buf) and VerQueryValue(Buf, '\', Pointer(Info), Len) then
    Result := Format('%d.%d.%d', [HiWord(Info.dwFileVersionMS), LoWord(Info.dwFileVersionMS),
      HiWord(Info.dwFileVersionLS)]);
end;

function InstalledVersion: string;
var
  Reg: TRegistry;
begin
  Result := '';
  Reg := TRegistry.Create(KEY_READ);
  try
    if Reg.OpenKeyReadOnly(UninstKey) and FileExists(ScrPath) then
    begin
      Result := Reg.ReadString('DisplayVersion');
      if Result = '' then Result := '?';
    end;
  finally
    Reg.Free;
  end;
end;

function LongPath(const Path: string): string;
var
  Buf: array [0 .. 1023] of Char;
  N: DWORD;
begin
  N := GetLongPathName(PChar(Path), Buf, Length(Buf));
  if (N > 0) and (N < DWORD(Length(Buf))) then Result := Buf else Result := Path;
end;

{ Windows keeps the chosen screensaver as a short (8.3) path }
function ShortPath(const Path: string): string;
var
  Buf: array [0 .. 1023] of Char;
  N: DWORD;
begin
  N := GetShortPathName(PChar(Path), Buf, Length(Buf));
  if (N > 0) and (N < DWORD(Length(Buf))) then Result := Buf else Result := Path;
end;

{ is our Reefscape.scr the screensaver that is chosen right now? }
function IsCurrentSaver: Boolean;
var
  Reg: TRegistry;
begin
  Result := False;
  Reg := TRegistry.Create(KEY_READ);
  try
    if Reg.OpenKeyReadOnly(DesktopKey) and Reg.ValueExists(SaverValue) then
      Result := SameText(LongPath(Reg.ReadString(SaverValue)), LongPath(ScrPath));
  finally
    Reg.Free;
  end;
end;

{ What "Install" in a .scr file's right-click menu does: chooses it and opens Screen Saver Settings. }
procedure ChooseSaver;
begin
  ShellExecute(0, 'open', PChar(SystemFile('rundll32.exe')),
    PChar('desk.cpl,InstallScreenSaver ' + ShortPath(ScrPath)), nil, SW_SHOWNORMAL);
end;

procedure MakeShortcut;
var
  Link: IShellLink;
begin
  Link := CreateComObject(CLSID_ShellLink) as IShellLink;
  OleCheck(Link.SetPath(PChar(SystemFile('rundll32.exe'))));
  OleCheck(Link.SetArguments(PChar('desk.cpl,InstallScreenSaver ' + ShortPath(ScrPath))));
  OleCheck(Link.SetIconLocation(PChar(ScrPath), 0));
  OleCheck(Link.SetDescription('Use Reefscape as your screensaver and open Screen Saver Settings'));
  ForceDirectories(ExtractFilePath(ShortcutPath));
  OleCheck((Link as IPersistFile).Save(PChar(ShortcutPath), True));
end;

procedure Install;
var
  Res: TResourceStream;
  Zip: TZipFile;
  Data: TBytes;
  Reg: TRegistry;
  Size: Int64;
begin
  if not ForceDirectories(InstallDir) then
    raise Exception.Create('Could not create the folder ' + InstallDir);

  // the screensaver is carried in this program as a zip
  Res := TResourceStream.Create(HInstance, 'PAYLOAD', RT_RCDATA);
  Zip := TZipFile.Create;
  try
    Zip.Open(Res, zmRead);
    Zip.Read(ScrName, Data);
  finally
    Zip.Free;
    Res.Free;
  end;
  try
    TFile.WriteAllBytes(ScrPath, Data);
  except
    on E: Exception do
      raise Exception.Create('Could not write ' + ScrPath + '.'#13#10#13#10 +
        'If Reefscape is running or Screen Saver Settings is open, close it and try again.'#13#10#13#10 +
        '(' + E.Message + ')');
  end;

  // a copy of this program stays behind as the uninstaller
  if not SameText(LongPath(ParamStr(0)), LongPath(UninstallerPath)) then
    if not CopyFile(PChar(ParamStr(0)), PChar(UninstallerPath), False) then RaiseLastOSError;

  MakeShortcut;

  Size := Length(Data) + TFile.GetSize(UninstallerPath);
  Reg := TRegistry.Create;
  try
    if not Reg.OpenKey(UninstKey, True) then raise Exception.Create('Could not register the uninstaller');
    Reg.WriteString('DisplayName', 'Reefscape screensaver');
    Reg.WriteString('DisplayVersion', OwnVersion);
    Reg.WriteString('Publisher', 'Steven Chesser');
    Reg.WriteString('DisplayIcon', ScrPath);
    Reg.WriteString('InstallLocation', InstallDir);
    Reg.WriteString('URLInfoAbout', HomePage);
    Reg.WriteString('UninstallString', '"' + UninstallerPath + '" /uninstall');
    Reg.WriteString('QuietUninstallString', '"' + UninstallerPath + '" /uninstall /silent');
    Reg.WriteInteger('EstimatedSize', Size div 1024);
    Reg.WriteInteger('NoModify', 1);
    Reg.WriteInteger('NoRepair', 1);
  finally
    Reg.Free;
  end;
end;

procedure Uninstall;
var
  Reg: TRegistry;
  Cmd: string;
  SI: TStartupInfo;
  PI: TProcessInformation;
begin
  // if Reefscape is the chosen screensaver, Windows goes back to none
  if IsCurrentSaver then
  begin
    Reg := TRegistry.Create;
    try
      if Reg.OpenKey(DesktopKey, False) then Reg.DeleteValue(SaverValue);
    finally
      Reg.Free;
    end;
  end;

  if FileExists(ScrPath) and not DeleteFile(ScrPath) then
    raise Exception.Create('Could not remove ' + ScrPath + '.'#13#10#13#10 +
      'If Reefscape is running or Screen Saver Settings is open, close it and try again.');
  DeleteFile(ShortcutPath);

  Reg := TRegistry.Create;
  try
    Reg.DeleteKey(UninstKey);
    Reg.DeleteKey(SettingsKey);   // the saved settings
  finally
    Reg.Free;
  end;

  if SameText(LongPath(ParamStr(0)), LongPath(UninstallerPath)) then
  begin
    // a running program cannot delete itself: a hidden command does it a moment after we have gone
    Cmd := Format('"%s" /c ping -n 3 127.0.0.1 >nul & del /q "%s" & rmdir "%s"',
      [SystemFile('cmd.exe'), UninstallerPath, InstallDir]);
    UniqueString(Cmd);
    SI := Default(TStartupInfo);
    SI.cb := SizeOf(SI);
    if CreateProcess(nil, PChar(Cmd), nil, nil, False, CREATE_NO_WINDOW, nil, PChar(TPath.GetTempPath), SI, PI) then
    begin
      CloseHandle(PI.hThread);
      CloseHandle(PI.hProcess);
    end;
  end
  else
  begin
    DeleteFile(UninstallerPath);
    RemoveDir(InstallDir);
  end;
end;

procedure Say(const Text: string; Icon: Cardinal = MB_ICONINFORMATION);
begin
  if not Silent then MessageBox(0, PChar(Text), Title, MB_OK or Icon);
end;

{ the one window of the installer; returns False when the user backs out }
function AskInstall(out Choose, Remove: Boolean): Boolean;
const
  IdInstall = 100;
  IdRemove = 101;
var
  Dlg: TTaskDialog;
  Had: string;
  Button: TTaskDialogBaseButtonItem;
begin
  Had := InstalledVersion;
  Dlg := TTaskDialog.Create(nil);
  try
    Dlg.Caption := Title;
    Dlg.MainIcon := tdiNone;
    Dlg.CustomMainIcon := Application.Icon;
    Dlg.Flags := [tfUseHiconMain, tfAllowDialogCancellation, tfVerificationFlagChecked, tfPositionRelativeToWindow];
    if Had = '' then
      Dlg.Title := 'Install the Reefscape screensaver'
    else if Had = OwnVersion then
      Dlg.Title := 'Reefscape ' + Had + ' is already installed'
    else
      Dlg.Title := 'Update Reefscape ' + Had + ' to ' + OwnVersion;
    Dlg.Text := 'Reefscape ' + OwnVersion + ': a living coral reef for your screen, with fish, sharks, turtles, ' +
      'jellyfish and a diver, and day and night following your clock.'#13#10#13#10 +
      'It is installed for your Windows account only, so no administrator rights are needed. ' +
      'You can remove it at any time under Settings > Apps > Installed apps.';
    Dlg.ExpandButtonCaption := 'Where it goes';
    Dlg.ExpandedText := InstallDir + #13#10'A shortcut "Reefscape screensaver" is added to the Start menu.';
    Dlg.VerificationText := 'Make Reefscape my screensaver now (opens Screen Saver Settings, to set the wait time)';
    Dlg.CommonButtons := [tcbCancel];
    Button := Dlg.Buttons.Add;
    if Had = '' then Button.Caption := 'Install'
    else if Had = OwnVersion then Button.Caption := 'Install again'
    else Button.Caption := 'Update';
    Button.ModalResult := IdInstall;
    Button.Default := True;
    if Had <> '' then
    begin
      Button := Dlg.Buttons.Add;
      Button.Caption := 'Remove';
      Button.ModalResult := IdRemove;
    end;
    Result := Dlg.Execute and ((Dlg.ModalResult = IdInstall) or (Dlg.ModalResult = IdRemove));
    Remove := Dlg.ModalResult = IdRemove;
    Choose := tfVerificationFlagChecked in Dlg.Flags;
  finally
    Dlg.Free;
  end;
end;

procedure RunSetup;
var
  Choose, Remove: Boolean;
begin
  Silent := FindCmdLineSwitch('silent', True);
  Remove := FindCmdLineSwitch('uninstall', True);
  Choose := FindCmdLineSwitch('select', True);
  Application.Initialize;
  Application.Title := Title;
  CoInitialize(nil);
  try
    try
      if (not Silent) and (not Remove) then
        if not AskInstall(Choose, Remove) then Exit;

      if Remove then
      begin
        if (not Silent) and (MessageBox(0, 'Remove the Reefscape screensaver and its saved settings from this account?',
          Title, MB_YESNO or MB_ICONQUESTION) <> IDYES) then Exit;
        Uninstall;
        Say('Reefscape has been removed.');
      end
      else
      begin
        Install;
        if Choose then
          ChooseSaver
        else
          Say('Reefscape is installed.'#13#10#13#10 +
            'To use it, open "Reefscape screensaver" in the Start menu: it chooses Reefscape and opens ' +
            'Screen Saver Settings.');
      end;
    except
      on E: Exception do
      begin
        ExitCode := 1;
        Say(E.Message, MB_ICONERROR);
      end;
    end;
  finally
    CoUninitialize;
  end;
end;

end.
