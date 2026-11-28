(* @abstract(The reader in the system's "Open with" list for .epub files:
  Windows' registry for this user, a .desktop file on Linux; nothing
  elsewhere.)

  Moved out of uMain unchanged (zip 416, the first stage of its split -
  owner 2026-11-28 11:25). *)

unit uOpenWith;

interface

{ Puts the reader in the system's "Open with" list for .epub files, for
  this user only (no administrator rights; the default program is left as
  it is - Windows lets only the user choose that, in "Open with > Always").
  Windows: HKCU\Software\Classes - a ProgID EpubUnum.EpubReader with the
  open command, .epub\OpenWithProgids naming it, Applications\
  EpubReader.exe\SupportedTypes; then the shell is told. Linux: a
  .desktop file for application/epub+zip in ~/.local/share/applications
  (through EpubReader.sh when it is next to the program - SteamOS needs
  its ICU set-up). Written only when missing or pointing elsewhere (the
  program moved), so a normal start changes nothing. Returns what was
  done ('' when nothing). }
function RegisterOpenWith: string;

implementation

uses
  {$IFDEF MSWINDOWS}
  Winapi.Windows, Winapi.ShlObj, System.Win.Registry,
  {$ENDIF}
  System.SysUtils, System.IOUtils;

function RegisterOpenWith: string;
const
  PROG_ID = 'EpubUnum.EpubReader';
var
  Exe: string;
  {$IF Defined(MSWINDOWS) or Defined(LINUX)}
  Command: string;
  {$ENDIF}
  {$IFDEF MSWINDOWS}
  Reg: TRegistry;
  {$ENDIF}
  {$IFDEF LINUX}
  Folder, FileName, Launcher, Text: string;
  {$ENDIF}
begin
  Result := '';
  Exe := ParamStr(0);
  {$IFDEF MSWINDOWS}
  Command := '"' + Exe + '" "%1"';
  Reg := TRegistry.Create(KEY_READ or KEY_WRITE);
  try
    Reg.RootKey := HKEY_CURRENT_USER;
    if Reg.OpenKeyReadOnly('Software\Classes\' + PROG_ID + '\shell\open\command') and
      (Reg.ReadString('') = Command) then
      Exit;
    Reg.CloseKey;
    // OpenKeyReadOnly leaves the object's Access at KEY_READ: every write
    // after it failed ("Failed to set data", seen in the debugger at
    // start-up) - writing needs it back
    Reg.Access := KEY_READ or KEY_WRITE;
    if Reg.OpenKey('Software\Classes\' + PROG_ID, True) then
    begin
      Reg.WriteString('', 'EPUB book');
      Reg.CloseKey;
    end;
    if Reg.OpenKey('Software\Classes\' + PROG_ID + '\DefaultIcon', True) then
    begin
      Reg.WriteString('', '"' + Exe + '",0');
      Reg.CloseKey;
    end;
    if Reg.OpenKey('Software\Classes\' + PROG_ID + '\shell\open\command', True) then
    begin
      Reg.WriteString('', Command);
      Reg.CloseKey;
    end;
    if Reg.OpenKey('Software\Classes\.epub\OpenWithProgids', True) then
    begin
      Reg.WriteString(PROG_ID, '');
      Reg.CloseKey;
    end;
    if Reg.OpenKey('Software\Classes\Applications\' + ExtractFileName(Exe) + '\SupportedTypes', True) then
    begin
      Reg.WriteString('.epub', '');
      Reg.CloseKey;
    end;
    if Reg.OpenKey('Software\Classes\Applications\' + ExtractFileName(Exe) + '\shell\open\command', True) then
    begin
      Reg.WriteString('', Command);
      Reg.CloseKey;
    end;
    SHChangeNotify(SHCNE_ASSOCCHANGED, SHCNF_IDLIST, nil, nil);
    Result := 'Added to "Open with" for .epub files';
  finally
    Reg.Free;
  end;
  {$ENDIF}
  {$IFDEF LINUX}
  Launcher := System.IOUtils.TPath.Combine(ExtractFilePath(Exe), 'EpubReader.sh');
  if FileExists(Launcher) then
    Command := '"' + Launcher + '" %f'
  else
    Command := '"' + Exe + '" %f';
  Folder := GetEnvironmentVariable('XDG_DATA_HOME');
  if Folder = '' then
    Folder := System.IOUtils.TPath.Combine(System.IOUtils.TPath.GetHomePath, '.local/share');
  Folder := System.IOUtils.TPath.Combine(Folder, 'applications');
  FileName := System.IOUtils.TPath.Combine(Folder, 'epubreader.desktop');
  Text := '[Desktop Entry]'#10'Type=Application'#10'Name=EpubReader'#10 +
    'Comment=Read EPUB books, read aloud with the words highlighted'#10'Exec=' + Command + #10 +
    'MimeType=application/epub+zip;'#10'Terminal=false'#10'Categories=Office;Viewer;'#10;
  if FileExists(FileName) and (TFile.ReadAllText(FileName) = Text) then
    Exit;
  ForceDirectories(Folder);
  TFile.WriteAllText(FileName, Text);
  Result := 'Added to "Open with" for EPUB books (' + FileName + ')';
  {$ENDIF}
end;

end.
