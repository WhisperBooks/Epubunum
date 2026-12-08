(* @abstract(A plain-text debug log for the demo programs: one file per
  program, started afresh at each run, every line written straight to the
  file with the time and the thread.)

  A crash in a library (whisper.cpp, ggml, a GPU runtime, FFmpeg) ends the
  program without a word on screen; the last lines here say what it was
  doing. The previous run's log is kept as .old.

  The file is next to the program's settings (Linux: ~/.config/<program>/,
  Windows: %APPDATA%\<program>\, macOS: ~/Library/Application Support/
  <program>/). Lines can come from any thread. *)
unit uDebugLog;

interface

uses
  System.SysUtils;

{ Starts the log in AFileName: the previous file (if any) becomes
  AFileName + '.old', and the new one begins with the program, the
  platform and the time. Safe to call once; later calls are ignored.
  A log that grows past AMaxBytes goes to .old and a new one starts with
  the same first lines (the version, the build) - for a program left
  running for days (BookManager, zip 740). A file that cannot be renamed
  (Windows, while another program has it open) is copied to .old and
  emptied in place instead, so the limit holds then too (zip 755).
  @param(AFileName  the log file, with its folder (made when missing))
  @param(AMaxBytes  the size at which it goes to .old; 0 = 8 MB) }
procedure DebugLogOpen(const AFileName: string; AMaxBytes: Int64 = 0);

{ Adds a line (or several, split at line breaks) to the log, with the time
  and the thread's id. Does nothing before DebugLogOpen or when the file
  cannot be written. Thread safe.
  @param(AText  the text) }
procedure DebugLog(const AText: string);

{ The log file DebugLogOpen started; '' before that.
  @returns(the file name) }
function DebugLogFile: string;

{ The lines logged since ASeen (zip 694 - BookManager's Log tab shows its
  own log): at most the last DEBUG_RECENT_MAX, each as the file has it.
  ASeen 0 = from the first kept; it is set to the newest line's number.
  Any thread.
  @param(ASeen  the number of the last line already taken)
  @returns(the new lines, oldest first) }
function DebugLogRecent(var ASeen: Int64): TArray<string>;

{ When and from which commit the program was built: 'yyyy-mm-dd hh:nn,
  <commit>' ('+' after the commit: with changes not committed yet), from
  BuildStamp.inc, which tools\buildstamp.bat writes before every build.
  The log's first lines show it.
  @returns(the stamp) }
function BuildStamp: string;

{ Where an address is: on Linux the library (or program) it falls in and
  the offset in that file, from /proc/self/maps - 'libsk4d.so +0x1a2b3c'
  - so a crash in a library can be placed without a debugger (Steam Deck,
  2026-11-17); '' elsewhere or when it cannot be told.
  @param(AAddress  the address)
  @returns(the place) }
function DebugLogWhere(AAddress: Pointer): string;

{ Logs an exception the application did not handle: its class, message,
  address and, on Linux, the library it happened in (DebugLogWhere) - also
  for the address an access violation's message names. For
  Application.OnException (then show it as before).
  @param(E  the exception)
  @param(AAddress  where it was raised (System.ExceptAddr)) }
procedure DebugLogException(E: Exception; AAddress: Pointer);

implementation

uses
  {$IFDEF POSIX}
  // System.SysUtils.DeleteFile's and RenameFile's inline bodies expand
  // only with them (H2443)
  Posix.Unistd, Posix.Stdio,
  {$ENDIF}
  {$IFDEF MSWINDOWS}
  // System.SysUtils.RenameFile's inline body expands only with it (H2443)
  Winapi.Windows,
  {$ENDIF}
  // the version (major.minor.build) on the log's first lines
  uVersion,
  // System.SysUtils: in the interface's uses
  System.Classes, System.SyncObjs;

{$I BuildStamp.inc}

var
  { Guards the file: lines come from several threads. Made at start-up
    and never freed (see the end of the unit). }
  Lock: TCriticalSection;
  { The log file, '' when not started. }
  LogName: string;
  { Its size limit (DebugLogOpen's AMaxBytes, zip 740): past it the file
    goes to .old. }
  LogMax: Int64;
  { The log's first lines (the program, the version, the build ...):
    written again at the top of a log that went on from .old. }
  LogHead: string;

{$IFDEF ANDROID}
{ Android's own log (logcat): bionic's liblog.
  @param(APriority  ANDROID_LOG_INFO and so on)
  @param(ATag  the tag the lines carry)
  @param(AText  the text, UTF-8)
  @returns(what liblog answers) }
function android_log_write(APriority: Integer; ATag, AText: MarshaledAString): Integer; cdecl;
  external 'liblog.so' name '__android_log_write';
{$ENDIF}

const
  { A log grows to this, then goes to .old and a new one starts (zip 397:
    a TV left playing all day wrote without end - never the device's last
    space): the log takes at most twice this. }
  LOG_MAX = Int64(8) * 1024 * 1024;
  {$IFDEF ANDROID}
  { Android's ANDROID_LOG_INFO. }
  ANDROID_INFO = 4;
  { The tag every line carries in logcat (zip 496): adb logcat -s epubunum. }
  LOGCAT_TAG: MarshaledAString = 'epubunum';
  { logcat keeps up to about 4 KB of a line: longer text in pieces. }
  LOGCAT_PIECE = 3000;
  {$ENDIF}

{$IFDEF ANDROID}
{ Every line in logcat too (zip 496): a Fire TV lets neither adb nor
  run-as read the app's folder under Android/data, so the file cannot be
  pulled there; adb logcat -d -v raw -s epubunum gives the same lines.
  @param(AText  the text) }
procedure WriteLogcat(const AText: string);
var
  T: string;
  U: UTF8String;
begin
  T := TrimRight(AText);
  while T <> '' do
  begin
    U := UTF8String(Copy(T, 1, LOGCAT_PIECE));
    Delete(T, 1, LOGCAT_PIECE);
    try
      android_log_write(ANDROID_INFO, LOGCAT_TAG, MarshaledAString(U));
    except
      Exit;
    end;
  end;
end;
{$ENDIF}

{ Appends text to the log file (made when missing): opened, written and
  closed each time, so what is written is in the file even when the next
  instruction kills the process. Under Lock.
  @param(AText  the text)
  @returns(the file's size after it) }
function LogAppend(const AText: string): Int64;
var
  S: TFileStream;
  B: TBytes;
begin
  B := TEncoding.UTF8.GetBytes(AText);
  if FileExists(LogName) then
    S := TFileStream.Create(LogName, fmOpenReadWrite or fmShareDenyNone)
  else
    S := TFileStream.Create(LogName, fmCreate);
  try
    S.Seek(0, soEnd);
    if Length(B) > 0 then
      S.WriteBuffer(B[0], Length(B));
    Result := S.Size;
  finally
    S.Free;
  end;
end;

{ Puts the log's lines into .old (the .old before it goes) and leaves no
  lines in the log. A rename first; when the rename is refused - on
  Windows while another program has the file open: an editor, a log
  viewer, a virus scanner, a second copy of the program - the lines are
  copied to .old and the file is emptied where it is. Before zip 755 a
  refused rename was let pass and tried again at every line while the
  file grew without limit. Under Lock. }
procedure MoveToOld;
var
  S, O: TFileStream;
begin
  // qualified: Winapi.Windows (later in the uses) has its own
  System.SysUtils.DeleteFile(LogName + '.old');
  if System.SysUtils.RenameFile(LogName, LogName + '.old') then
    Exit;
  S := TFileStream.Create(LogName, fmOpenReadWrite or fmShareDenyNone);
  try
    try
      O := TFileStream.Create(LogName + '.old', fmCreate);
      try
        // 0 = the whole stream, from its start
        O.CopyFrom(S, 0);
      finally
        O.Free;
      end;
    except
      // .old not written (the disk full ...): the log is emptied all the
      // same - its limit matters more than its lines
    end;
    S.Size := 0;
  finally
    S.Free;
  end;
end;

procedure WriteRaw(const AText: string);
begin
  {$IFDEF ANDROID}
  WriteLogcat(AText);
  {$ENDIF}
  // full: the lines so far become .old (the last run's .old goes), and a
  // new log starts saying so
  if LogAppend(AText) > LogMax then
  begin
    MoveToOld;
    LogAppend(LogHead + FormatDateTime('hh:nn:ss.zzz', Now) + ' (the log went on from ' +
      ExtractFileName(LogName) + '.old: it had reached ' + IntToStr(LogMax div 1024) + ' KB)' + sLineBreak);
  end;
end;

procedure DebugLogOpen(const AFileName: string; AMaxBytes: Int64);
var
  Plat: string;
begin
  if (Lock = nil) or (LogName <> '') or (AFileName = '') then
    Exit;
  Lock.Acquire;
  try
    try
      ForceDirectories(ExtractFilePath(AFileName));
      LogName := AFileName;
      // the last run's lines to .old - copied and emptied when the file
      // cannot be renamed (zip 755: before, this run went on at its end)
      if FileExists(AFileName) then
        try
          MoveToOld;
        except
          // not even opened (another program denies writing): the lines
          // below fail the same way and this run has no log
        end;
      LogMax := AMaxBytes;
      if LogMax <= 0 then
        LogMax := LOG_MAX;
      {$IF Defined(MSWINDOWS)}
      Plat := 'Windows';
      {$ELSEIF Defined(ANDROID)}
      // (was "unknown" there)
      Plat := 'Android';
      {$ELSEIF Defined(IOS)}
      Plat := 'iOS';
      {$ELSEIF Defined(MACOS)}
      Plat := 'macOS';
      {$ELSEIF Defined(LINUX)}
      Plat := 'Linux';
      {$ELSE}
      Plat := 'unknown';
      {$ENDIF}
      {$IFDEF CPU64BITS}
      Plat := Plat + ' 64-bit';
      {$ENDIF}
      LogHead := Format('%s - debug log, %s, started %s' + sLineBreak + 'Version: %s' + sLineBreak +
        'Build: %s' + sLineBreak + 'Program: %s' + sLineBreak + 'OS: %s' + sLineBreak,
        [ChangeFileExt(ExtractFileName(ParamStr(0)), ''), Plat, FormatDateTime('yyyy-mm-dd hh:nn:ss', Now),
        VersionText, BUILD_STAMP, ParamStr(0), TOSVersion.ToString]);
      WriteRaw(LogHead);
    except
      LogName := '';
    end;
  finally
    Lock.Release;
  end;
end;

const
  { The lines kept in memory for DebugLogRecent (zip 694). }
  DEBUG_RECENT_MAX = 1000;

var
  { The last DEBUG_RECENT_MAX lines, a ring (under Lock): line N is at
    N mod DEBUG_RECENT_MAX. }
  Recent: array[0..DEBUG_RECENT_MAX - 1] of string;
  { The lines logged since the start (under Lock). }
  RecentCount: Int64;

procedure DebugLog(const AText: string);
var
  Lines: TStringList;
  Head, Text: string;
  I: Integer;
begin
  if (Lock = nil) or (LogName = '') then
    Exit;
  Head := FormatDateTime('hh:nn:ss.zzz', Now) + Format(' [%d] ', [TThread.CurrentThread.ThreadID]);
  Lines := TStringList.Create;
  try
    Lines.Text := AText;
    Text := '';
    for I := 0 to Lines.Count - 1 do
      Text := Text + Head + Lines[I] + sLineBreak;
    if Lines.Count = 0 then
      Text := Head + sLineBreak;
  finally
    Lines.Free;
  end;
  Lock.Acquire;
  try
    try
      WriteRaw(Text);
    except
      // a log that cannot be written must not stop the program
    end;
    // kept for DebugLogRecent (zip 694), a line each
    Lines := TStringList.Create;
    try
      Lines.Text := Text;
      for I := 0 to Lines.Count - 1 do
      begin
        Inc(RecentCount);
        Recent[RecentCount mod DEBUG_RECENT_MAX] := Lines[I];
      end;
    finally
      Lines.Free;
    end;
  finally
    Lock.Release;
  end;
end;

function DebugLogFile: string;
begin
  Result := LogName;
end;

function DebugLogRecent(var ASeen: Int64): TArray<string>;
var
  First, N: Int64;
  I: Integer;
begin
  Result := nil;
  if Lock = nil then
    Exit;
  Lock.Acquire;
  try
    First := ASeen + 1;
    if First < RecentCount - DEBUG_RECENT_MAX + 1 then
      First := RecentCount - DEBUG_RECENT_MAX + 1;
    if First < 1 then
      First := 1;
    if First <= RecentCount then
    begin
      SetLength(Result, RecentCount - First + 1);
      I := 0;
      N := First;
      while N <= RecentCount do
      begin
        Result[I] := Recent[N mod DEBUG_RECENT_MAX];
        Inc(I);
        Inc(N);
      end;
    end;
    ASeen := RecentCount;
  finally
    Lock.Release;
  end;
end;

function BuildStamp: string;
begin
  Result := BUILD_STAMP;
end;

{$IF Defined(LINUX) and not Defined(ANDROID)}
{ The whole of /proc/self/maps (its size is 0 until read: read until
  nothing more comes). }
function ReadMaps: string;
var
  S: TFileStream;
  B: TBytes;
  N, Total: Integer;
begin
  Result := '';
  try
    S := TFileStream.Create('/proc/self/maps', fmOpenRead or fmShareDenyNone);
    try
      Total := 0;
      SetLength(B, 262144);
      repeat
        if Total = Length(B) then
          SetLength(B, Length(B) * 2);
        N := S.Read(B[Total], Length(B) - Total);
        Inc(Total, N);
      until N <= 0;
      Result := TEncoding.UTF8.GetString(B, 0, Total);
    finally
      S.Free;
    end;
  except
    Result := '';
  end;
end;
{$ENDIF}

function DebugLogWhere(AAddress: Pointer): string;
{$IF Defined(LINUX) and not Defined(ANDROID)}
var
  L: TStringList;
  I, P: Integer;
  Line, Range, Path: string;
  Parts: TArray<string>;
  A, First, Last, Ofs: UInt64;
{$ENDIF}
begin
  Result := '';
  {$IF Defined(LINUX) and not Defined(ANDROID)}
  if AAddress = nil then
    Exit;
  A := UInt64(NativeUInt(AAddress));
  L := TStringList.Create;
  try
    L.Text := ReadMaps;
    // '7fbf53600000-7fbf53a00000 r-xp 00012000 08:01 1234   /path/lib.so'
    for I := 0 to L.Count - 1 do
    begin
      Line := L[I];
      Parts := Line.Split([' '], TStringSplitOptions.ExcludeEmpty);
      if Length(Parts) < 5 then
        Continue;
      Range := Parts[0];
      P := Pos('-', Range);
      if P = 0 then
        Continue;
      First := UInt64(StrToInt64Def('$' + Copy(Range, 1, P - 1), 0));
      Last := UInt64(StrToInt64Def('$' + Copy(Range, P + 1, MaxInt), 0));
      if (A < First) or (A >= Last) then
        Continue;
      Ofs := UInt64(StrToInt64Def('$' + Parts[2], 0));
      if Length(Parts) >= 6 then
        Path := Parts[5]
      else
        Path := '(anonymous memory)';
      Exit(Format('%s +0x%x (%s)', [ExtractFileName(Path), A - First + Ofs, Path]));
    end;
  finally
    L.Free;
  end;
  {$ENDIF}
end;

procedure DebugLogException(E: Exception; AAddress: Pointer);
var
  Where, Msg, Hex: string;
  P, K: Integer;
  V: Int64;
begin
  Msg := Format('UNHANDLED %s: %s - raised at %p', [E.ClassName, E.Message, AAddress]);
  Where := DebugLogWhere(AAddress);
  if Where <> '' then
    Msg := Msg + ' in ' + Where;
  // an access violation names the faulting instruction itself:
  // 'Access violation at address 00007FBF5378F2B7, accessing ...'
  P := Pos('at address ', E.Message);
  if P > 0 then
  begin
    K := P + Length('at address ');
    Hex := '';
    while (K <= Length(E.Message)) and CharInSet(E.Message[K], ['0'..'9', 'A'..'F', 'a'..'f']) do
    begin
      Hex := Hex + E.Message[K];
      Inc(K);
    end;
    if (Hex <> '') and TryStrToInt64('$' + Hex, V) then
    begin
      Where := DebugLogWhere(Pointer(NativeUInt(V)));
      if Where <> '' then
        Msg := Msg + '; the faulting address is in ' + Where;
    end;
  end;
  DebugLog(Msg);
end;

initialization
  Lock := TCriticalSection.Create;
  // meant to stay (below): not a leak for ReportMemoryLeaksOnShutdown.
  // Windows only: the call exists only there (E2003 on Linux / macOS),
  // and is marked platform (W1002) - as is the leak report itself
  {$IFDEF MSWINDOWS}
  {$WARN SYMBOL_PLATFORM OFF}
  RegisterExpectedMemoryLeak(Lock);
  {$WARN SYMBOL_PLATFORM ON}
  {$ENDIF}

// No finalization: the lock is never freed. A worker thread (whisper.cpp's
// and ggml's lines come from theirs) can be inside DebugLog while the
// program shuts down - between its "Lock = nil" test and Acquire - and a
// freed lock there is an access violation on the way out. The process
// ends anyway; the system takes the lock back.

end.
