(* @abstract(Android's sound for the reader: @link(TAndroidReaderPlayer) is
  uPlayer's TReaderPlayer over android.media.MediaPlayer.)

  Android decodes a book's audio itself (AAC in m4b / m4a, MP3), so no
  FFmpeg is shipped (owner, 2026-11-18). MediaPlayer is reached through
  Delphi's JNI bridge with imports of THIS unit's own (the few methods
  used, under names of their own), so that nothing depends on which of them
  a Delphi version's Androidapi.JNI.Media happens to have.

  What MediaPlayer does not do, and how it is done here:
  - a RANGE (PlayRange: a word, a sentence): there is no "stop at"; the
    place is looked at whenever the reader asks for Position or Ended
    (its play timer does, many times a second) and the sound paused at
    the range's end - so a range ends a timer's step late at most;
  - the SPEED: PlaybackParams.setSpeed (Android 6, API 23); setting it
    STARTS a prepared player, so it is only set while playing, and kept
    for the next start otherwise. The pitch is kept (setPitch 1);
  - a SEEK is not done at once: for a moment getCurrentPosition still says
    the old place - Position answers the place asked for meanwhile.

  A STREAMED SOUND (OpenUrl) IS NEVER WAITED FOR (zip 810): prepare comes
  back only when enough of it has come over the network, and called in the
  window's thread it stopped the window for as long - on a slow network
  past the 5 s after which Android closes an app that does not answer a
  key (the Shield, 2026-12-19). So OpenUrl asks with prepareAsync; Play and
  PlayRange keep the place (FPendingFrom) and Android's OnPrepared starts
  it there. Android calls the listeners in the thread the player was made
  in - the window's. A player with a network behind it is given back in a
  thread of its own (LetGo): its release may wait for the connection. A
  local file or a part of one is prepared at once, as before.

  Android only: an empty unit elsewhere. Phone, tablet and Android TV
  (Shield, Fire TV) alike. Called from the window's thread. *)
unit uPlayerAndroid;

interface

{$IFDEF ANDROID}

uses
  System.SysUtils, System.Classes,
  Androidapi.JNIBridge, Androidapi.JNI.JavaTypes, Androidapi.Helpers,
  // a book of a books folder (a content:// address): opened by Android
  Androidapi.JNI.GraphicsContentViewText, Androidapi.JNI.Net, Androidapi.JNI.Os,
  // the listeners of a streamed sound (zip 810): OnPrepared, OnError
  Androidapi.JNI.Media,
  uPlayer;

type
  JEpubPlaybackParams = interface;

  { android.media.PlaybackParams: the class side. }
  JEpubPlaybackParamsClass = interface(JObjectClass)
    ['{5C1B0E53-7C0E-4A0B-9B58-2A9E1F4C7D11}']
    { new PlaybackParams(). }
    function init: JEpubPlaybackParams; cdecl;
  end;

  { android.media.PlaybackParams (API 23): speed and pitch of a player. }
  [JavaSignature('android/media/PlaybackParams')]
  JEpubPlaybackParams = interface(JObject)
    ['{8E2F6A14-33B9-4D5E-8A70-6B1C9D2E4F32}']
    { The speed, 1 = as recorded. }
    function setSpeed(speed: Single): JEpubPlaybackParams; cdecl;
    { The pitch, 1 = unchanged. }
    function setPitch(pitch: Single): JEpubPlaybackParams; cdecl;
  end;

  { The import of android.media.PlaybackParams. }
  TJEpubPlaybackParams = class(TJavaGenericImport<JEpubPlaybackParamsClass, JEpubPlaybackParams>)
  end;

  JEpubMediaPlayer = interface;

  { android.media.MediaPlayer: the class side. }
  JEpubMediaPlayerClass = interface(JObjectClass)
    ['{A3D94C27-51E8-4F06-B2C1-7E5A0F3B9D43}']
    { new MediaPlayer(). }
    function init: JEpubMediaPlayer; cdecl;
  end;

  { android.media.MediaPlayer: the methods the reader uses. }
  [JavaSignature('android/media/MediaPlayer')]
  JEpubMediaPlayer = interface(JObject)
    ['{D47B1E90-6A2C-4B83-9F15-2C8E7A4D0B54}']
    { The file to play, by its path. }
    procedure setDataSource(path: JString); cdecl; overload;
    { A part of an open file to play: length bytes at offset. }
    procedure setDataSource(fd: JFileDescriptor; offset: Int64; length: Int64); cdecl; overload;
    { Makes the player ready and comes back when it is: FOR A LOCAL FILE
      ONLY (at once) - an address is waited for over the network. }
    procedure prepare; cdecl;
    { Makes the player ready, coming back at once: OnPrepared says when. }
    procedure prepareAsync; cdecl;
    { Whom to tell when prepareAsync is done (nil = nobody). }
    procedure setOnPreparedListener(listener: JMediaPlayer_OnPreparedListener); cdecl;
    { Whom to tell what went wrong (nil = nobody). }
    procedure setOnErrorListener(listener: JMediaPlayer_OnErrorListener); cdecl;
    { Plays, or goes on. }
    procedure start; cdecl;
    { Stops where it is. }
    procedure pause; cdecl;
    { Back to the state before setDataSource. }
    procedure reset; cdecl;
    { Gives the player's resources back. }
    procedure release; cdecl;
    { Goes to a place, milliseconds (the nearest sync frame before it). }
    procedure seekTo(msec: Integer); cdecl; overload;
    { Goes to a place, milliseconds, by a mode (API 26; 3 = the closest
      frame). }
    procedure seekTo(msec: Int64; mode: Integer); cdecl; overload;
    { The place, milliseconds. }
    function getCurrentPosition: Integer; cdecl;
    { The file's length, milliseconds. }
    function getDuration: Integer; cdecl;
    { Sound is being played. }
    function isPlaying: Boolean; cdecl;
    { Speed and pitch (API 23). Starts a prepared player. }
    procedure setPlaybackParams(params: JEpubPlaybackParams); cdecl;
  end;

  { The import of android.media.MediaPlayer. }
  TJEpubMediaPlayer = class(TJavaGenericImport<JEpubMediaPlayerClass, JEpubMediaPlayer>)
  end;

  TAndroidReaderPlayer = class;

  { Android says a streamed sound is ready (zip 810). }
  TAndroidPrepared = class(TJavaLocal, JMediaPlayer_OnPreparedListener)
  private
    { The player told (not owned; it takes this listener off the Java
      player before it lets go of it). }
    FOwner: TAndroidReaderPlayer;
  public
    { Makes it for AOwner. }
    constructor Create(AOwner: TAndroidReaderPlayer);
    { Android's call. }
    procedure onPrepared(mp: JMediaPlayer); cdecl;
  end;

  { Android says a streamed sound failed - while it was opened or later
    (zip 810). }
  TAndroidFailed = class(TJavaLocal, JMediaPlayer_OnErrorListener)
  private
    { As TAndroidPrepared's. }
    FOwner: TAndroidReaderPlayer;
  public
    { Makes it for AOwner. }
    constructor Create(AOwner: TAndroidReaderPlayer);
    { Android's call.
      @returns(@true: taken - Android does not call it the sound's end) }
    function onError(mp: JMediaPlayer; what: Integer; extra: Integer): Boolean; cdecl;
  end;

  { TReaderPlayer played by Android's MediaPlayer. }
  TAndroidReaderPlayer = class(TReaderPlayer)
  private
    { The player (nil until a file is opened). }
    FPlayer: JEpubMediaPlayer;
    { The open file ('' = none). }
    FFileName: string;
    { The file's length, seconds. }
    FDuration: Double;
    { The speed asked for. }
    FSpeed: Double;
    { Sound is meant to be heard (between a start and a pause / the end). }
    FPlaying: Boolean;
    { The file, or the range, has been played to its end. }
    FEnded: Boolean;
    { Where PlayRange stops, seconds; < 0 = at the file's end. }
    FRangeEnd: Double;
    { The place last asked for, seconds, and when (GetTickCount). }
    FSeekTarget: Double;
    { When the last start was (GetTickCount). }
    FStartTick: Cardinal;
    { What went wrong while playing. }
    FLastError: string;
    { The player's sound is an address (OpenUrl): a network behind it - or
      an audiobook's file (OpenBookFile), made ready in the same way. }
    FFromUrl: Boolean;
    { It is an audiobook's file, for what LastError says. }
    FIsFile: Boolean;
    { prepareAsync asked, OnPrepared not come yet. }
    FOpening: Boolean;
    { A start asked for before the sound was ready: from here, seconds
      (< 0 = none). }
    FPendingFrom: Double;
    { The place last heard, seconds: where a sound that failed was (the
      player itself is not asked then - it raises, or fails again). }
    FLastPlace: Double;
    { When OpenUrl asked (GetTickCount), for the log. }
    FOpenTick: Cardinal;
    { The listeners of a streamed sound - kept: Java does not keep them. }
    FPrepared: JMediaPlayer_OnPreparedListener;
    { ... }
    FFailed: JMediaPlayer_OnErrorListener;
    { No file open and nothing remembered of the last one; the player made,
      or put back to before its file. }
    procedure Forget;
    { Goes to AFrom and plays, at the speed. }
    procedure StartAt(AFrom: Double);
    { Sets the speed on the playing player. }
    procedure ApplySpeed;
    { The player's own place, seconds - the place asked for while a seek
      is still on its way. }
    function Place: Double;
    { Ends a range that has been played through, and sees the file's end. }
    procedure Watch;
    { The streamed player given back in a thread of its own, its listeners
      taken off first (here, in the thread they are called in: none is
      called after). No player then. }
    procedure LetGo;
    { OnPrepared: the length, and the start asked for meanwhile. }
    procedure IsPrepared;
    { OnError: kept as LastError, the sound stopped where it was.
      @param(AWhat  MediaPlayer's MEDIA_ERROR_...)
      @param(AExtra  what exactly (MEDIA_ERROR_IO ..., or the system's)) }
    procedure HasFailed(AWhat, AExtra: Integer);
  protected
    { Getter of Speed. }
    function GetSpeed: Double; override;
    { Setter of Speed. }
    procedure SetSpeed(AValue: Double); override;
  public
    { Makes the object; the player itself comes with the first file. }
    constructor Create;
    { Gives the player back. }
    destructor Destroy; override;
    { As TReaderPlayer. }
    procedure Open(const AFileName: string); override;
    { As TReaderPlayer: comes back at once, Opening until Android has read
      what it needs (a long book's tables); a books folder's file by its
      address. }
    procedure OpenBookFile(const AName: string); override;
    { As TReaderPlayer: MediaPlayer plays a part of a file (as it does a
      sound inside an APK), so a book's stored audio needs no copy. }
    function OpenPart(const AFileName: string; AOffset, ASize: Int64): Boolean; override;
    { As TReaderPlayer: MediaPlayer streams http itself, asking for byte
      ranges as it seeks (BookManager's /slice answers them). Comes back
      at once: Opening until Android has enough of it (zip 810). }
    function OpenUrl(const AUrl: string): Boolean; override;
    { As TReaderPlayer. }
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
    { As TReaderPlayer. }
    function LastError: string; override;
    { As TReaderPlayer: 0 until the sound is ready. }
    function Duration: Double; override;
    { As TReaderPlayer. }
    function FileName: string; override;
    { 'Android MediaPlayer (Android <version>)'. }
    function Description: string; override;
    { '' - Android has no separate sound output to fail. }
    function Note: string; override;
  end;

{$ENDIF}

implementation

{$IFDEF ANDROID}

uses
  uDebugLog;

const
  { MediaPlayer.SEEK_CLOSEST: the frame nearest the place, not the sync
    frame before it. }
  SEEK_CLOSEST = 3;
  { For this long after a seek or a start, milliseconds, the player may
    still say the old place, or that it is not playing. }
  SETTLE_MS = 400;
  { A place this far from the one asked for, seconds, is the old place. }
  SETTLE_FAR = 0.75;

{ TAndroidPrepared }

constructor TAndroidPrepared.Create(AOwner: TAndroidReaderPlayer);
begin
  inherited Create;
  FOwner := AOwner;
end;

procedure TAndroidPrepared.onPrepared(mp: JMediaPlayer);
begin
  FOwner.IsPrepared;
end;

{ TAndroidFailed }

constructor TAndroidFailed.Create(AOwner: TAndroidReaderPlayer);
begin
  inherited Create;
  FOwner := AOwner;
end;

function TAndroidFailed.onError(mp: JMediaPlayer; what: Integer; extra: Integer): Boolean;
begin
  FOwner.HasFailed(what, extra);
  Result := True;
end;

{ Gives APlayer back in a thread (a routine of its own: the closure keeps
  its own copy).
  @param(APlayer  the player nobody uses any more) }
procedure ReleaseInThread(const APlayer: JEpubMediaPlayer);
var
  Old: JEpubMediaPlayer;
begin
  Old := APlayer;
  TThread.CreateAnonymousThread(
    procedure
    var
      From: Cardinal;
    begin
      From := TThread.GetTickCount;
      try
        Old.release;
        DebugLog(Format('sound: the streamed player given back in %d ms', [Cardinal(TThread.GetTickCount - From)]));
      except
        on E: Exception do
          DebugLog('sound: the streamed player not given back - ' + E.Message);
      end;
      // the Java reference dropped here, while the thread is Java's too
      Old := nil;
    end).Start;
end;

{ TAndroidReaderPlayer }

constructor TAndroidReaderPlayer.Create;
begin
  inherited Create;
  FSpeed := 1;
  FRangeEnd := -1;
  FSeekTarget := -1;
  FPendingFrom := -1;
end;

destructor TAndroidReaderPlayer.Destroy;
begin
  if FFromUrl then
    LetGo;
  if FPlayer <> nil then
    try
      FPlayer.release;
    except
      // the program is closing: nothing to do about it
    end;
  FPlayer := nil;
  inherited;
end;

function TAndroidReaderPlayer.GetSpeed: Double;
begin
  Result := FSpeed;
end;

procedure TAndroidReaderPlayer.ApplySpeed;
begin
  if (FPlayer = nil) or not TOSVersion.Check(6) then
    Exit;
  FPlayer.setPlaybackParams(TJEpubPlaybackParams.JavaClass.init.setSpeed(FSpeed).setPitch(1));
end;

procedure TAndroidReaderPlayer.SetSpeed(AValue: Double);
begin
  if AValue <= 0 then
    Exit;
  FSpeed := AValue;
  // setting it starts a prepared player: only while playing (the next
  // start sets it otherwise)
  if FPlaying and (FPendingFrom < 0) then
    ApplySpeed;
end;

procedure TAndroidReaderPlayer.LetGo;
var
  Old: JEpubMediaPlayer;
begin
  Old := FPlayer;
  FPlayer := nil;
  FFromUrl := False;
  FIsFile := False;
  if Old <> nil then
  begin
    try
      Old.setOnPreparedListener(nil);
      Old.setOnErrorListener(nil);
      // not heard beside the next one until the thread gets to it
      if FPlaying and not FOpening then
        Old.pause;
    except
      on E: Exception do
        DebugLog('sound: the streamed player not stopped - ' + E.Message);
    end;
    ReleaseInThread(Old);
  end;
  FOpening := False;
  FPrepared := nil;
  FFailed := nil;
end;

procedure TAndroidReaderPlayer.IsPrepared;
begin
  // (called by Java: nothing may be raised out of here)
  if not FOpening then
    Exit;
  FOpening := False;
  try
    FDuration := FPlayer.getDuration / 1000;
    DebugLog(Format('sound: ready after %d ms, %.1f s long', [Cardinal(TThread.GetTickCount - FOpenTick),
      FDuration]));
    if FPlaying and (FPendingFrom >= 0) then
      StartAt(FPendingFrom);
  except
    on E: Exception do
    begin
      DebugLog('sound: not started - ' + E.Message);
      FLastError := E.Message;
      FPlaying := False;
      FEnded := True;
    end;
  end;
end;

procedure TAndroidReaderPlayer.HasFailed(AWhat, AExtra: Integer);
const
  // MediaPlayer's MEDIA_ERROR_...
  ERROR_SERVER_DIED = 100;
  ERROR_IO = -1004;
  ERROR_MALFORMED = -1007;
  ERROR_UNSUPPORTED = -1010;
  ERROR_TIMED_OUT = -110;
var
  Why: string;
begin
  case AExtra of
    ERROR_IO: Why := 'the network or the server';
    ERROR_MALFORMED, ERROR_UNSUPPORTED: Why := 'not a sound Android plays';
    ERROR_TIMED_OUT: Why := 'no answer in time';
  else
    Why := 'Android''s player';
  end;
  if AWhat = ERROR_SERVER_DIED then
    Why := 'Android''s sound service ended';
  if FPendingFrom >= 0 then
    FLastPlace := FPendingFrom;
  DebugLog(Format('sound: failed (%d, %d) at %.3f s, %s', [AWhat, AExtra, FLastPlace, Why]));
  // the first says it
  if (FLastError = '') and FIsFile then
  begin
    if AExtra = ERROR_IO then
      Why := 'it could not be read';
    FLastError := Format('the file could not be played - %s (%d, %d)', [Why, AWhat, AExtra]);
  end;
  if FLastError = '' then
    FLastError := Format('the sound could not be streamed - %s (%d, %d)', [Why, AWhat, AExtra]);
  FOpening := False;
  FPendingFrom := -1;
  FPlaying := False;
  FEnded := True;
end;

procedure TAndroidReaderPlayer.Forget;
begin
  if FFromUrl then
    LetGo;
  FPendingFrom := -1;
  FLastPlace := 0;
  FPlaying := False;
  FEnded := False;
  FRangeEnd := -1;
  FSeekTarget := -1;
  FLastError := '';
  FFileName := '';
  FDuration := 0;
  if FPlayer = nil then
    FPlayer := TJEpubMediaPlayer.JavaClass.init
  else
    FPlayer.reset;
end;

procedure TAndroidReaderPlayer.Open(const AFileName: string);
begin
  Forget;
  FPlayer.setDataSource(StringToJString(AFileName));
  FPlayer.prepare;
  FDuration := FPlayer.getDuration / 1000;
  FFileName := AFileName;
end;

procedure TAndroidReaderPlayer.OpenBookFile(const AName: string);
const
  // "to its end": what MediaPlayer.setDataSource(fd) itself passes on
  WHOLE_FILE = Int64($7FFFFFFFFFFFFFF);
var
  Pfd: JParcelFileDescriptor;
begin
  Forget;
  // (let go of in a thread, as a streamed sound: it may not be ready yet)
  FFromUrl := True;
  FIsFile := True;
  FOpenTick := TThread.GetTickCount;
  FPrepared := TAndroidPrepared.Create(Self);
  FFailed := TAndroidFailed.Create(Self);
  FPlayer.setOnPreparedListener(FPrepared);
  FPlayer.setOnErrorListener(FFailed);
  if AName.StartsWith('content://', True) then
  begin
    Pfd := TAndroidHelper.Context.getContentResolver.openFileDescriptor(TJnet_Uri.JavaClass.parse(
      StringToJString(AName)), StringToJString('r'));
    if Pfd = nil then
      raise Exception.Create('Android did not open the audiobook''s file');
    try
      // (the player keeps a descriptor of its own)
      FPlayer.setDataSource(Pfd.getFileDescriptor, 0, WHOLE_FILE);
    finally
      Pfd.close;
    end;
  end
  else
    FPlayer.setDataSource(StringToJString(AName));
  FPlayer.prepareAsync;
  FOpening := True;
  FFileName := AName;
end;

function TAndroidReaderPlayer.OpenPart(const AFileName: string; AOffset, ASize: Int64): Boolean;
var
  Stream: JFileInputStream;
  Pfd: JParcelFileDescriptor;
begin
  Forget;
  // the player keeps a descriptor of its own: ours is closed once it is
  // ready
  if AFileName.StartsWith('content://', True) then
  begin
    // a book of a books folder (zip 347): its path may not be opened -
    // Android opens it by its address
    Pfd := TAndroidHelper.Context.getContentResolver.openFileDescriptor(TJnet_Uri.JavaClass.parse(
      StringToJString(AFileName)), StringToJString('r'));
    if Pfd = nil then
      raise Exception.Create('Android did not open the book''s audio');
    try
      FPlayer.setDataSource(Pfd.getFileDescriptor, AOffset, ASize);
      FPlayer.prepare;
    finally
      Pfd.close;
    end;
  end
  else
  begin
    Stream := TJFileInputStream.JavaClass.init(StringToJString(AFileName));
    try
      FPlayer.setDataSource(Stream.getFD, AOffset, ASize);
      FPlayer.prepare;
    finally
      Stream.close;
    end;
  end;
  FDuration := FPlayer.getDuration / 1000;
  FFileName := AFileName;
  Result := True;
end;

function TAndroidReaderPlayer.OpenUrl(const AUrl: string): Boolean;
begin
  Forget;
  FFromUrl := True;
  FOpenTick := TThread.GetTickCount;
  FPrepared := TAndroidPrepared.Create(Self);
  FFailed := TAndroidFailed.Create(Self);
  FPlayer.setOnPreparedListener(FPrepared);
  FPlayer.setOnErrorListener(FFailed);
  FPlayer.setDataSource(StringToJString(AUrl));
  // at once (zip 810): IsPrepared goes on when Android has enough of it
  FPlayer.prepareAsync;
  FOpening := True;
  FFileName := AUrl;
  Result := True;
end;

function TAndroidReaderPlayer.Opening: Boolean;
begin
  Result := FOpening;
end;

procedure TAndroidReaderPlayer.CancelOpen;
begin
  if FOpening then
    Forget;
end;

procedure TAndroidReaderPlayer.LetStreamGo;
begin
  if FFromUrl and not FIsFile then
    Forget;
end;

procedure TAndroidReaderPlayer.StartAt(AFrom: Double);
var
  Ms: Int64;
begin
  if (FPlayer = nil) or (FFileName = '') then
    Exit;
  if AFrom < 0 then
    AFrom := 0;
  // a streamed sound not ready yet: IsPrepared starts it
  if FOpening then
  begin
    FPendingFrom := AFrom;
    FEnded := False;
    FPlaying := True;
    Exit;
  end;
  FPendingFrom := -1;
  FLastPlace := AFrom;
  Ms := Round(AFrom * 1000);
  if TOSVersion.Check(8) then
    FPlayer.seekTo(Ms, SEEK_CLOSEST)
  else
    FPlayer.seekTo(Integer(Ms));
  FSeekTarget := AFrom;
  FEnded := False;
  FPlayer.start;
  FStartTick := TThread.GetTickCount;
  FPlaying := True;
  if FSpeed <> 1 then
    ApplySpeed;
end;

procedure TAndroidReaderPlayer.Play(AFrom: Double);
begin
  FRangeEnd := -1;
  StartAt(AFrom);
end;

procedure TAndroidReaderPlayer.PlayRange(AFrom, ATo: Double);
begin
  FRangeEnd := ATo;
  StartAt(AFrom);
end;

procedure TAndroidReaderPlayer.Pause;
begin
  if (FPlayer = nil) or not FPlaying then
    Exit;
  FPlaying := False;
  // (a start still waiting stays the place: Resume asks for it again)
  if FPendingFrom < 0 then
    FPlayer.pause;
end;

procedure TAndroidReaderPlayer.Resume;
begin
  if (FPlayer = nil) or (FFileName = '') or FPlaying then
    Exit;
  // asked for before the sound was ready, and not started yet
  if FPendingFrom >= 0 then
  begin
    StartAt(FPendingFrom);
    Exit;
  end;
  FEnded := False;
  FPlayer.start;
  FStartTick := TThread.GetTickCount;
  FPlaying := True;
  if FSpeed <> 1 then
    ApplySpeed;
end;

function TAndroidReaderPlayer.Place: Double;
begin
  // not started yet: where it will; failed: where it was
  if FPendingFrom >= 0 then
    Exit(FPendingFrom);
  if FOpening or (FFromUrl and (FLastError <> '')) then
    Exit(FLastPlace);
  Result := FPlayer.getCurrentPosition / 1000;
  // a seek still on its way: the player says the old place for a moment
  if (FSeekTarget >= 0) then
  begin
    if (Cardinal(TThread.GetTickCount - FStartTick) < SETTLE_MS) and (Abs(Result - FSeekTarget) > SETTLE_FAR) then
      Result := FSeekTarget
    else
      FSeekTarget := -1;
  end;
  FLastPlace := Result;
end;

procedure TAndroidReaderPlayer.Watch;
var
  P: Double;
begin
  if (FPlayer = nil) or not FPlaying or (FPendingFrom >= 0) then
    Exit;
  try
    P := Place;
    // the range has been played through: stop there
    if (FRangeEnd >= 0) and (P >= FRangeEnd) then
    begin
      FPlayer.pause;
      FPlaying := False;
      FEnded := True;
      Exit;
    end;
    // the file's end: the player stops by itself (not asked in the first
    // moment after a start, when it may not say "playing" yet)
    if (Cardinal(TThread.GetTickCount - FStartTick) >= SETTLE_MS) and not FPlayer.isPlaying then
    begin
      FPlaying := False;
      FEnded := True;
    end;
  except
    on E: Exception do
    begin
      FLastError := E.Message;
      FPlaying := False;
      FEnded := True;
    end;
  end;
end;

function TAndroidReaderPlayer.Position: Double;
begin
  Result := 0;
  if (FPlayer = nil) or (FFileName = '') then
    Exit;
  Watch;
  try
    Result := Place;
  except
    on E: Exception do
      FLastError := E.Message;
  end;
end;

function TAndroidReaderPlayer.Ended: Boolean;
begin
  Watch;
  Result := FEnded;
end;

function TAndroidReaderPlayer.LastError: string;
begin
  Result := FLastError;
end;

function TAndroidReaderPlayer.Duration: Double;
begin
  Result := FDuration;
end;

function TAndroidReaderPlayer.FileName: string;
begin
  Result := FFileName;
end;

function TAndroidReaderPlayer.Description: string;
begin
  Result := Format('Android MediaPlayer (Android %d.%d)', [TOSVersion.Major, TOSVersion.Minor]);
end;

function TAndroidReaderPlayer.Note: string;
begin
  Result := '';
end;

{ Registers this unit's Java imports with the JNI bridge. }
procedure RegisterTypes;
begin
  TRegTypes.RegisterType('uPlayerAndroid.JEpubPlaybackParams', TypeInfo(uPlayerAndroid.JEpubPlaybackParams));
  TRegTypes.RegisterType('uPlayerAndroid.JEpubMediaPlayer', TypeInfo(uPlayerAndroid.JEpubMediaPlayer));
end;

initialization
  RegisterTypes;

{$ENDIF}

end.
