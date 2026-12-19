(* @abstract(The desktop's sound for the reader: @link(TFFmpegReaderPlayer)
  is uPlayer's TReaderPlayer over FFmpegAPI's TFFmpegAudioPlayer.)

  What uMain did itself until zip 316: FFmpeg's libraries are loaded (any
  FFmpeg 8 build, GPL or LGPL - its licence is in the description), the
  player is made on them, and every call is handed on unchanged. Windows,
  macOS and Linux only: uPlayer does not use this unit on Android or iOS,
  so FFmpegAPI is not needed to build the reader there. *)
unit uPlayerFFmpeg;

(* A STREAMED SOUND (zip 811; the owner 2026-12-19 11:08: "Shouldn't freeze
  etc on any device"). FFmpeg waits for the network in two places: opening
  the address (zip 484's log: the window stood for 16 s), and - because its
  feeding thread may be inside a read that nothing can cut short - whenever
  a play is stopped for another, a speed or the end (the same log: 6.6 s to
  close). So OpenUrl gives every streamed sound a TFFmpegAudioPlayer of its
  own and a thread of its own (TStreamSound), and only that thread calls
  what may wait: Open, Play, the speed, Free. The window's thread asks, and
  reads the place; asked again before it is done, the last asking counts.
  One let go is silenced at once and freed by its thread when it can be.
  Files on the disk stay with the one player, in the window's thread. *)

interface

uses
  System.SysUtils, System.Classes, System.SyncObjs,
  FFmpeg.API, FFmpeg.Player,
  uPlayer;

type
  { FFmpeg's libraries, kept until the last sound that uses them is freed
    (one let go may still be waiting for the network; zip 811). }
  IFFmpegHold = interface
    ['{0C7B5A0E-52D4-4B1C-8E0B-1C9E5B6A7D21}']
    { The libraries. }
    function Lib: TFFmpegLibrary;
    { A streamed sound's thread begins (1) or ends (-1). }
    procedure Count(AStep: Integer);
    { The threads that have not ended. }
    function Threads: Integer;
  end;

  { A streamed sound: the window's side and its thread's (counted: the last
    of the two frees it). }
  IStreamSound = interface
    ['{7E1F2A90-6B3C-4D58-A1F7-92C0D4E8B632}']
    { The thread's work, until Drop. }
    procedure Work;
    { Plays from AFrom to ATo seconds (ATo <= AFrom: to the end). }
    procedure Ask(AFrom, ATo: Double);
    { Plays at AValue from now on. }
    procedure AskSpeed(AValue: Double);
    { Silent where it is (@true), or on from there. }
    procedure SetPaused(AValue: Boolean);
    { Not wanted any more: silent at once, freed by its thread. }
    procedure Drop;
    { The place heard, or asked for and not heard yet, seconds. }
    function Place: Double;
    { Nothing of what was asked for last is heard yet. }
    function Waiting: Boolean;
    { Played to the end. }
    function Ended: Boolean;
    { What went wrong, without the address (it carries the pairing's
      proof); '' = nothing. }
    function Error: string;
  end;

  { TReaderPlayer played by FFmpeg (streamed; WASAPI / PulseAudio / the
    Mac's output; Position is the sound being heard). }
  TFFmpegReaderPlayer = class(TReaderPlayer)
  private
    { FFmpeg's libraries. }
    FHold: IFFmpegHold;
    { The player of files on the disk. }
    FPlayer: TFFmpegAudioPlayer;
    { The streamed sound (nil = a file is played). }
    FStream: IStreamSound;
    { Its address. }
    FUrl: string;
    { Lets the streamed sound go. }
    procedure DropStream;
  protected
    { Getter of Speed. }
    function GetSpeed: Double; override;
    { Setter of Speed (raises without avfilter: 1x only). }
    procedure SetSpeed(AValue: Double); override;
  public
    { Loads FFmpeg (the program's folder, then the system) and makes the
      player.
      @raises(Exception when FFmpeg's libraries are not found) }
    constructor Create;
    { Frees the player, then the libraries. }
    destructor Destroy; override;
    { As TReaderPlayer. }
    procedure Open(const AFileName: string); override;
    { As TReaderPlayer: FFmpeg opens the address itself (its http protocol -
      a web library's audio through the reader's own /slice on 127.0.0.1,
      zip 484; FFmpeg asks it for byte ranges when it seeks). Comes back at
      once: in the sound's own thread (zip 811). }
    function OpenUrl(const AUrl: string): Boolean; override;
    { As TReaderPlayer: a streamed sound opened, or sought, and not heard
      yet. }
    function Opening: Boolean; override;
    { As TReaderPlayer. }
    procedure CancelOpen; override;
    { As TReaderPlayer. }
    procedure LetStreamGo; override;
    { As TReaderPlayer. }
    procedure Play(AFrom: Double); override;
    { As TReaderPlayer. }
    procedure PlayRange(AFrom, ATo: Double); override;
    { As TReaderPlayer. }
    procedure Pause; override;
    { As TReaderPlayer. }
    procedure Resume; override;
    { As TReaderPlayer. }
    function Position: Double; override;
    { As TReaderPlayer. }
    function Ended: Boolean; override;
    { As TReaderPlayer: the open file's (a streamed sound's is not asked
      for: 0). }
    function Duration: Double; override;
    { As TReaderPlayer. }
    function LastError: string; override;
    { As TReaderPlayer. }
    function FileName: string; override;
    { FFmpeg's description and the sound output's, on two lines. }
    function Description: string; override;
    { The player's OutputNote. }
    function Note: string; override;
  end;

implementation

uses
  uDebugLog;

const
  { A place this far past the one asked for, seconds: it is heard. }
  HEARD = 0.02;
  { The program closing waits this long, ms, for the streamed sounds let go
    to be freed; one still waiting for the network then is left to the
    system. }
  CLOSE_WAIT_MS = 1500;
  { A streamed sound's thread looks this often, ms, without being woken. }
  IDLE_MS = 1000;

type
  { IFFmpegHold. }
  TFFmpegHold = class(TInterfacedObject, IFFmpegHold)
  private
    { The libraries (owned). }
    FLib: TFFmpegLibrary;
    { Guards FThreads. }
    FLock: TCriticalSection;
    { The threads that have not ended. }
    FThreads: Integer;
  public
    { Loads FFmpeg.
      @raises(Exception when its libraries are not found) }
    constructor Create;
    { Unloads it. }
    destructor Destroy; override;
    { As IFFmpegHold. }
    function Lib: TFFmpegLibrary;
    { As IFFmpegHold. }
    procedure Count(AStep: Integer);
    { As IFFmpegHold. }
    function Threads: Integer;
  end;

  { IStreamSound. }
  TStreamSound = class(TInterfacedObject, IStreamSound)
  private
    { FFmpeg. }
    FHold: IFFmpegHold;
    { The address. }
    FUrl: string;
    { Guards the fields below; held only for what comes back at once. }
    FLock: TCriticalSection;
    { Wakes the thread: something was asked. }
    FWake: TEvent;
    { The player, once the address is open (the thread's, which frees it);
      the window's side uses it only while FBusy is not set. }
    FPlayer: TFFmpegAudioPlayer;
    { The thread is inside a call that may wait. }
    FBusy: Boolean;
    { A play is asked for and not begun. }
    FAsked: Boolean;
    { ... from here, seconds (kept: the place until it is heard). }
    FFrom: Double;
    { ... to here (0 = the end). }
    FTo: Double;
    { The speed asked for. }
    FSpeed: Double;
    { What was asked for last has been heard. }
    FHeard: Boolean;
    { Silent meanwhile. }
    FPaused: Boolean;
    { Let go. }
    FDropped: Boolean;
    { The place last read, seconds. }
    FPlace: Double;
    { What went wrong in the thread. }
    FError: string;
    { The window's side may use FPlayer now (under FLock). }
    function Idle: Boolean;
    { AText without the address. }
    function Plain(const AText: string): string;
  public
    { Makes it for AUrl at speed ASpeed; nothing runs yet. }
    constructor Create(const AHold: IFFmpegHold; const AUrl: string; ASpeed: Double);
    { Frees the lock and the event. }
    destructor Destroy; override;
    { As IStreamSound. }
    procedure Work;
    { As IStreamSound. }
    procedure Ask(AFrom, ATo: Double);
    { As IStreamSound. }
    procedure AskSpeed(AValue: Double);
    { As IStreamSound. }
    procedure SetPaused(AValue: Boolean);
    { As IStreamSound. }
    procedure Drop;
    { As IStreamSound. }
    function Place: Double;
    { As IStreamSound. }
    function Waiting: Boolean;
    { As IStreamSound. }
    function Ended: Boolean;
    { As IStreamSound. }
    function Error: string;
  end;

  { A streamed sound's thread; frees itself. }
  TStreamSoundThread = class(TThread)
  private
    { The sound (counted: kept until the thread ends). }
    FSound: IStreamSound;
    { FFmpeg, told when the thread ends. }
    FHold: IFFmpegHold;
  protected
    { Its work. }
    procedure Execute; override;
  public
    { Starts at once. }
    constructor Create(const ASound: IStreamSound; const AHold: IFFmpegHold);
  end;

{ TFFmpegHold }

constructor TFFmpegHold.Create;
begin
  inherited Create;
  FLock := TCriticalSection.Create;
  FLib := TFFmpegLibrary.Create('');
end;

destructor TFFmpegHold.Destroy;
begin
  FreeAndNil(FLib);
  FLock.Free;
  inherited;
end;

function TFFmpegHold.Lib: TFFmpegLibrary;
begin
  Result := FLib;
end;

procedure TFFmpegHold.Count(AStep: Integer);
begin
  FLock.Enter;
  try
    Inc(FThreads, AStep);
  finally
    FLock.Leave;
  end;
end;

function TFFmpegHold.Threads: Integer;
begin
  FLock.Enter;
  try
    Result := FThreads;
  finally
    FLock.Leave;
  end;
end;

{ TStreamSoundThread }

constructor TStreamSoundThread.Create(const ASound: IStreamSound; const AHold: IFFmpegHold);
begin
  FSound := ASound;
  FHold := AHold;
  FHold.Count(1);
  inherited Create(False);
  FreeOnTerminate := True;
end;

procedure TStreamSoundThread.Execute;
begin
  try
    FSound.Work;
  finally
    FSound := nil;
    FHold.Count(-1);
    FHold := nil;
  end;
end;

{ TStreamSound }

constructor TStreamSound.Create(const AHold: IFFmpegHold; const AUrl: string; ASpeed: Double);
begin
  inherited Create;
  FHold := AHold;
  FUrl := AUrl;
  FSpeed := ASpeed;
  FLock := TCriticalSection.Create;
  FWake := TEvent.Create(nil, False, False, '');
  // until the address is open
  FBusy := True;
end;

destructor TStreamSound.Destroy;
begin
  FWake.Free;
  FLock.Free;
  inherited;
end;

function TStreamSound.Plain(const AText: string): string;
begin
  Result := StringReplace(AText, FUrl, 'its sound', [rfReplaceAll]);
end;

function TStreamSound.Idle: Boolean;
begin
  Result := (FPlayer <> nil) and not FBusy and not FAsked;
end;

procedure TStreamSound.Work;
var
  P: TFFmpegAudioPlayer;
  Play, Gone: Boolean;
  From, Till, Speed: Double;
  Began: Cardinal;
begin
  P := nil;
  Began := TThread.GetTickCount;
  try
    try
      // an output of its own: a sound let go may still hold the one before
      P := TFFmpegAudioPlayer.Create(FHold.Lib);
      P.Open(FUrl);
      DebugLog(Format('sound: its address open after %d ms', [Cardinal(TThread.GetTickCount - Began)]));
      FLock.Enter;
      try
        FPlayer := P;
      finally
        FLock.Leave;
      end;
      repeat
        FLock.Enter;
        try
          Gone := FDropped;
          Play := FAsked;
          From := FFrom;
          Till := FTo;
          Speed := FSpeed;
          FAsked := False;
          FBusy := not Gone and (Play or (Abs(P.Speed - Speed) > 0.001));
        finally
          FLock.Leave;
        end;
        if Gone then
          Break;
        if FBusy then
        begin
          // what may wait for the network, with nothing locked. The speed
          // alone plays on from the same place; before a play it only
          // counts for it
          if Play then
            P.Stop;
          P.Speed := Speed;
          if Play then
            P.PlayRange(From, Till);
          FLock.Enter;
          try
            FBusy := False;
            if FPaused or FDropped then
              P.Pause;
          finally
            FLock.Leave;
          end;
        end
        else
          FWake.WaitFor(IDLE_MS);
      until False;
    except
      on E: Exception do
      begin
        FLock.Enter;
        try
          FError := Plain(E.Message);
          FBusy := False;
        finally
          FLock.Leave;
        end;
        DebugLog('sound: ' + Plain(E.Message));
      end;
    end;
  finally
    FLock.Enter;
    try
      FPlayer := nil;
    finally
      FLock.Leave;
    end;
    Began := TThread.GetTickCount;
    P.Free;
    DebugLog(Format('sound: the streamed sound let go in %d ms', [Cardinal(TThread.GetTickCount - Began)]));
  end;
end;

procedure TStreamSound.Ask(AFrom, ATo: Double);
begin
  if AFrom < 0 then
    AFrom := 0;
  FLock.Enter;
  try
    // the sound before this place: not heard on while the thread seeks
    if Idle then
      FPlayer.Pause;
    FAsked := True;
    FFrom := AFrom;
    FTo := ATo;
    FPlace := AFrom;
    FHeard := False;
    FPaused := False;
  finally
    FLock.Leave;
  end;
  FWake.SetEvent;
end;

procedure TStreamSound.AskSpeed(AValue: Double);
begin
  FLock.Enter;
  try
    FSpeed := AValue;
  finally
    FLock.Leave;
  end;
  FWake.SetEvent;
end;

procedure TStreamSound.SetPaused(AValue: Boolean);
begin
  FLock.Enter;
  try
    FPaused := AValue;
    if Idle then
      if AValue then
        FPlayer.Pause
      else
        FPlayer.Resume;
  finally
    FLock.Leave;
  end;
end;

procedure TStreamSound.Drop;
begin
  FLock.Enter;
  try
    FDropped := True;
    if Idle then
      FPlayer.Pause;
  finally
    FLock.Leave;
  end;
  FWake.SetEvent;
end;

function TStreamSound.Place: Double;
begin
  FLock.Enter;
  try
    if Idle then
      FPlace := FPlayer.Position;
    Result := FPlace;
  finally
    FLock.Leave;
  end;
end;

function TStreamSound.Waiting: Boolean;
begin
  FLock.Enter;
  try
    if not FHeard and Idle then
      FHeard := (FPlayer.Position > FFrom + HEARD) or FPlayer.Ended or (FPlayer.LastError <> '');
    Result := not FHeard and not FPaused and (FError = '');
  finally
    FLock.Leave;
  end;
end;

function TStreamSound.Ended: Boolean;
begin
  FLock.Enter;
  try
    Result := (FError <> '') or (Idle and FPlayer.Ended);
  finally
    FLock.Leave;
  end;
end;

function TStreamSound.Error: string;
begin
  FLock.Enter;
  try
    Result := FError;
    if (Result = '') and Idle then
      Result := Plain(FPlayer.LastError);
  finally
    FLock.Leave;
  end;
end;

{ TFFmpegReaderPlayer }

constructor TFFmpegReaderPlayer.Create;
begin
  inherited Create;
  FHold := TFFmpegHold.Create;
  FPlayer := TFFmpegAudioPlayer.Create(FHold.Lib);
end;

destructor TFFmpegReaderPlayer.Destroy;
var
  Began: Cardinal;
begin
  DropStream;
  FreeAndNil(FPlayer);
  if FHold <> nil then
  begin
    Began := TThread.GetTickCount;
    while (FHold.Threads > 0) and (Cardinal(TThread.GetTickCount - Began) < CLOSE_WAIT_MS) do
      Sleep(10);
    if FHold.Threads > 0 then
      DebugLog(Format('sound: %d streamed sound(s) still waiting for the network - left to the system',
        [FHold.Threads]));
  end;
  FHold := nil;
  inherited;
end;

procedure TFFmpegReaderPlayer.DropStream;
begin
  if FStream <> nil then
    FStream.Drop;
  FStream := nil;
  FUrl := '';
end;

function TFFmpegReaderPlayer.GetSpeed: Double;
begin
  Result := FPlayer.Speed;
end;

procedure TFFmpegReaderPlayer.SetSpeed(AValue: Double);
begin
  // the file player's first, with no file playing: it checks the speed and
  // loads the filters here (raises without them) - the stream's thread then
  // finds them loaded
  FPlayer.Speed := AValue;
  if FStream <> nil then
    FStream.AskSpeed(FPlayer.Speed);
end;

procedure TFFmpegReaderPlayer.Open(const AFileName: string);
begin
  DropStream;
  FPlayer.Open(AFileName);
end;

function TFFmpegReaderPlayer.OpenUrl(const AUrl: string): Boolean;
begin
  DropStream;
  FPlayer.Stop;
  FUrl := AUrl;
  FStream := TStreamSound.Create(FHold, AUrl, FPlayer.Speed);
  TStreamSoundThread.Create(FStream, FHold);
  Result := True;
end;

function TFFmpegReaderPlayer.Opening: Boolean;
begin
  Result := (FStream <> nil) and FStream.Waiting;
end;

procedure TFFmpegReaderPlayer.CancelOpen;
begin
  if Opening then
    DropStream;
end;

procedure TFFmpegReaderPlayer.LetStreamGo;
begin
  DropStream;
end;

procedure TFFmpegReaderPlayer.Play(AFrom: Double);
begin
  if FStream <> nil then
    FStream.Ask(AFrom, 0)
  else
    FPlayer.Play(AFrom);
end;

procedure TFFmpegReaderPlayer.PlayRange(AFrom, ATo: Double);
begin
  if FStream <> nil then
    FStream.Ask(AFrom, ATo)
  else
    FPlayer.PlayRange(AFrom, ATo);
end;

procedure TFFmpegReaderPlayer.Pause;
begin
  if FStream <> nil then
    FStream.SetPaused(True)
  else
    FPlayer.Pause;
end;

procedure TFFmpegReaderPlayer.Resume;
begin
  if FStream <> nil then
    FStream.SetPaused(False)
  else
    FPlayer.Resume;
end;

function TFFmpegReaderPlayer.Position: Double;
begin
  if FStream <> nil then
    Result := FStream.Place
  else
    Result := FPlayer.Position;
end;

function TFFmpegReaderPlayer.Ended: Boolean;
begin
  if FStream <> nil then
    Result := FStream.Ended
  else
    Result := FPlayer.Ended;
end;

function TFFmpegReaderPlayer.Duration: Double;
begin
  if FStream <> nil then
    Result := 0
  else
    Result := FPlayer.Duration;
end;

function TFFmpegReaderPlayer.LastError: string;
begin
  if FStream <> nil then
    Result := FStream.Error
  else
    Result := FPlayer.LastError;
end;

function TFFmpegReaderPlayer.FileName: string;
begin
  if FStream <> nil then
    Result := FUrl
  else
    Result := FPlayer.FileName;
end;

function TFFmpegReaderPlayer.Description: string;
begin
  Result := FHold.Lib.Description + sLineBreak + 'Sound output: ' + FPlayer.Output.Description;
end;

function TFFmpegReaderPlayer.Note: string;
begin
  Result := FPlayer.OutputNote;
end;

end.
