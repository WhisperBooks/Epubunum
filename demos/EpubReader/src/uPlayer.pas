(* @abstract(The reader's sound, behind one interface: @link(TReaderPlayer)
  is what uMain plays a book's audio with, whatever plays it underneath.)

  The desktop programs (Windows, macOS, Linux) play through FFmpegAPI's
  TFFmpegAudioPlayer (uPlayerFFmpeg). A phone, a tablet and a TV box decode
  AAC and MP3 themselves, and FFmpeg's libraries are not shipped there
  (owner, 2026-11-18: no FFmpeg on mobile; 2026-11-25: Android first, then
  iOS, both from this program): each gets a player of its own behind this
  class - Android's android.media.MediaPlayer (uPlayerAndroid), iOS's
  AVFoundation AVPlayer (uPlayerIOS, zip 403).

  NOTHING HERE MAKES THE WINDOW WAIT FOR A NETWORK OR A BIG COPY (zip 811 -
  the owner 2026-12-19 11:08: "Shouldn't freeze etc on any device"):
  @link(ReaderPlayerCreate) gives the platform's player inside
  @link(TWaitingPlayer), whose OpenLater has the sound looked for - its
  place in a book on the network, its address, or its copy out of the book
  - in a thread, and whoever plays it opens an address without waiting
  (Android's prepareAsync, iOS's item, a desktop's FFmpeg in a thread).

  Every time is in seconds of the audio file. The methods are called from
  the window's thread. *)
unit uPlayer;

interface

uses
  System.SysUtils, System.Classes, System.SyncObjs;

type
  { What OpenLater is to find: a book's sound, by values only - the book
    itself may be closed while a thread looks. }
  TSoundAsk = record
    { The book's name (a streamed one's address). }
    Book: string;
    { The file its sound is copied out of - the book, or this device's copy
      of it; used with Target. }
    Source: string;
    { The sound's path inside the book; '' = the book is the sound itself: an
      audiobook's file (zip 817). }
    Entry: string;
    { Its entry's place in the book's file: the local header's. }
    HeaderAt: Int64;
    { Its length there, bytes (0: compressed - it can only be copied out). }
    Size: Int64;
    { The file it is copied to for a player of whole files; '' = streamed. }
    Target: string;
  end;

  { True once nobody waits for the sound any more (asked by the thread). }
  TSoundCancelled = function: Boolean of object;

  { Finds the sound, in a thread: gives the file or the http:// address to
    play, raises with the reason when there is none. }
  TSoundFind = function(const AAsk: TSoundAsk; ACancelled: TSoundCancelled): string;

  { The sound of the reader: one audio file at a time, played from a place
    in it, at a speed, with the place being heard told back for the
    highlight. }
  TReaderPlayer = class abstract
  protected
    { Getter of @link(Speed). }
    function GetSpeed: Double; virtual; abstract;
    { Setter of @link(Speed). }
    procedure SetSpeed(AValue: Double); virtual; abstract;
  public
    { Makes AFileName the file that is played (nothing is heard yet).
      @raises(Exception when the file cannot be opened) }
    procedure Open(const AFileName: string); virtual; abstract;
    { Makes AName, a whole audio file that is a book of its own (zip 816:
      an audiobook's - hundreds of MB), the file that is played: a path, or
      an address the platform opens (Android's content://). The window does
      not wait for it where the player can do without: Opening until it is
      ready. Open here.
      @raises(Exception when the file cannot be opened) }
    procedure OpenBookFile(const AName: string); virtual;
    { Makes ASize bytes at AOffset of AFileName the file that is played,
      with no copy made: a book's audio as it lies in the book (stored, not
      compressed). Zip 321: copying 900 MB out of a book froze the phone
      for nine seconds.
      @returns(@false when this player cannot - the caller extracts the
        file and calls Open; the answer here)
      @raises(Exception when it can but the part cannot be opened) }
    function OpenPart(const AFileName: string; AOffset, ASize: Int64): Boolean; virtual;
    { Makes the sound at AUrl (http://) the file that is played, streamed:
      a book streamed from BookManager (zip 392).
      @returns(@false when this player cannot - the caller extracts the
        file and calls Open; the answer here)
      @raises(Exception when it can but the address cannot be opened) }
    function OpenUrl(const AUrl: string): Boolean; virtual;
    { The sound OpenUrl was given is not ready yet (zip 810): Play and
      PlayRange only say where it starts, and it starts by itself when it
      is ready; what goes wrong meanwhile is @link(LastError)'s. Position
      is the place asked for until then.
      @returns(the answer; @false here - a player whose OpenUrl comes back
        when the sound is ready, or that does not tell) }
    function Opening: Boolean; virtual;
    { Lets go of a sound that is still @link(Opening) - the network no
      longer asked for it, no file open then. Nothing otherwise. }
    procedure CancelOpen; virtual;
    { Lets go of a sound that comes over the network, paused or not: its
      connection closed, nothing more asked of its server, no file open
      then (zip 819 - a player that is only paused goes on filling its
      buffer). Nothing for a file of this device, nor here. }
    procedure LetStreamGo; virtual;
    { Has AFind find the sound AAsk is for, in a thread, and plays what it
      gives: Opening meanwhile; what AFind raises is LastError's (zip 811).
      @param(AAsk  the sound)
      @param(AFind  finds it; must touch nothing of the window)
      @returns(@false when this player cannot - the answer here; what
        ReaderPlayerCreate gives can) }
    function OpenLater(const AAsk: TSoundAsk; AFind: TSoundFind): Boolean; virtual;
    { Plays the open file from AFrom to its end. }
    procedure Play(AFrom: Double); virtual; abstract;
    { Plays the open file from AFrom and stops at ATo (a word, a sentence). }
    procedure PlayRange(AFrom, ATo: Double); virtual; abstract;
    { Stops the sound where it is; @link(Resume) goes on from there. }
    procedure Pause; virtual; abstract;
    { Goes on after @link(Pause). }
    procedure Resume; virtual; abstract;
    { The place being HEARD now, for the highlight.
      @returns(seconds into the file) }
    function Position: Double; virtual; abstract;
    { @true once the file (or the range of PlayRange) has been played to its
      end.
      @returns(the answer) }
    function Ended: Boolean; virtual; abstract;
    { What went wrong while playing; '' when nothing did.
      @returns(the message) }
    function LastError: string; virtual; abstract;
    { The file that is open; '' when none is.
      @returns(the file name) }
    function FileName: string; virtual; abstract;
    { What plays the sound, for the log: the library and the output
      ('FFmpeg 8.0 ...; WASAPI, 48000 Hz').
      @returns(the description) }
    function Description: string; virtual; abstract;
    { Why the sound is silent although the player was made ('' when all is
      well) - a sound output that could not be opened.
      @returns(the note) }
    function Note: string; virtual; abstract;
    { The open file's length (zip 439: the lock screen's bar); 0 when not
      known - this base, and a player that does not tell.
      @returns(seconds) }
    function Duration: Double; virtual;
    { The speed, 1 = as recorded; the pitch is kept.
      @raises(Exception when the speed cannot be changed here) }
    property Speed: Double read GetSpeed write SetSpeed;
  end;

  { A sound being looked for: shared by the window's player and the thread
    (counted: the last of the two frees it). }
  ISoundFinding = interface
    ['{6C0E8D52-3F0B-4C57-9B0E-5A1B7D2F8E11}']
    { The looking itself - the thread's. }
    procedure Work;
    { Nobody waits any more. }
    procedure Cancel;
    { It has ended.
      @param(AFound  the file or address ('' when there is none))
      @param(AError  why there is none)
      @returns(@false while it is still looked for) }
    function Done(out AFound, AError: string): Boolean;
  end;

  { The platform's player with a wait in front of it (zip 811): OpenLater.
    While the sound is looked for, what is asked (Play, PlayRange, Pause)
    is kept, and passed on once it is found. Everything else is the
    platform's player's. All of it in the window's thread but the looking;
    the thread is asked whether it is done whenever the place, the end or
    an error is (the reader's timers do, every 100 ms). }
  TWaitingPlayer = class(TReaderPlayer)
  private
    { The platform's player (owned). }
    FInner: TReaderPlayer;
    { The looking under way (nil = none). }
    FFinding: ISoundFinding;
    { No sound of its own yet: one is looked for, was not found, or was
      let go - FInner may still have the one before. }
    FNone: Boolean;
    { What is looked for, for FileName. }
    FName: string;
    { Play or PlayRange was asked for meanwhile (and not paused since). }
    FWant: Boolean;
    { ... from here, seconds. }
    FFrom: Double;
    { ... to here; < 0 = to the end. }
    FTo: Double;
    { Why the sound was not found, or not opened. }
    FError: string;
    { Goes on when the looking has ended. }
    procedure Settle;
    { No looking, no error; the sound is FInner's again. }
    procedure Forget;
  protected
    { Getter of Speed. }
    function GetSpeed: Double; override;
    { Setter of Speed. }
    procedure SetSpeed(AValue: Double); override;
  public
    { Puts the wait in front of AInner (owned from then on). }
    constructor Create(AInner: TReaderPlayer);
    { Frees the platform's player; a looking under way is let go. }
    destructor Destroy; override;
    { As TReaderPlayer. }
    procedure Open(const AFileName: string); override;
    { As TReaderPlayer. }
    procedure OpenBookFile(const AName: string); override;
    { As TReaderPlayer. }
    function OpenPart(const AFileName: string; AOffset, ASize: Int64): Boolean; override;
    { As TReaderPlayer. }
    function OpenUrl(const AUrl: string): Boolean; override;
    { As TReaderPlayer. }
    function Opening: Boolean; override;
    { As TReaderPlayer. }
    procedure CancelOpen; override;
    { As TReaderPlayer. }
    procedure LetStreamGo; override;
    { As TReaderPlayer: @true. }
    function OpenLater(const AAsk: TSoundAsk; AFind: TSoundFind): Boolean; override;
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
    { As TReaderPlayer: the address when it is streamed. }
    function FileName: string; override;
    { As TReaderPlayer. }
    function Description: string; override;
    { As TReaderPlayer. }
    function Note: string; override;
    { As TReaderPlayer. }
    function Duration: Double; override;
  end;

{ Makes the player of this platform, in a @link(TWaitingPlayer).
  @returns(the player)
  @raises(Exception when there is none - FFmpeg's libraries not found on a
    desktop; no player written yet for this platform) }
function ReaderPlayerCreate: TReaderPlayer;

implementation

{$IF Defined(ANDROID)}
uses
  uPlayerAndroid;
{$ELSEIF Defined(IOS)}
uses
  uPlayerIOS;
{$ELSE}
uses
  uPlayerFFmpeg;
{$ENDIF}

procedure TReaderPlayer.OpenBookFile(const AName: string);
begin
  Open(AName);
end;

function TReaderPlayer.OpenPart(const AFileName: string; AOffset, ASize: Int64): Boolean;
begin
  Result := False;
end;

function TReaderPlayer.OpenUrl(const AUrl: string): Boolean;
begin
  Result := False;
end;

function TReaderPlayer.Opening: Boolean;
begin
  Result := False;
end;

procedure TReaderPlayer.CancelOpen;
begin
  // nothing is ever still being opened here
end;

procedure TReaderPlayer.LetStreamGo;
begin
  // nothing comes over a network here
end;

function TReaderPlayer.OpenLater(const AAsk: TSoundAsk; AFind: TSoundFind): Boolean;
begin
  Result := False;
end;

function TReaderPlayer.Duration: Double;
begin
  Result := 0;
end;

type
  { ISoundFinding. }
  TSoundFinding = class(TInterfacedObject, ISoundFinding)
  private
    { Guards the fields below. }
    FLock: TCriticalSection;
    { What is looked for (not changed once made). }
    FAsk: TSoundAsk;
    { Who finds it. }
    FFind: TSoundFind;
    { Nobody waits any more. }
    FCancelled: Boolean;
    { Work has ended. }
    FDone: Boolean;
    { What it gave. }
    FFound: string;
    { What it raised. }
    FError: string;
    { For FFind. }
    function IsCancelled: Boolean;
  public
    { Makes it; nothing runs yet. }
    constructor Create(const AAsk: TSoundAsk; AFind: TSoundFind);
    { Frees the lock. }
    destructor Destroy; override;
    { As ISoundFinding. }
    procedure Work;
    { As ISoundFinding. }
    procedure Cancel;
    { As ISoundFinding. }
    function Done(out AFound, AError: string): Boolean;
  end;

  { The thread a sound is looked for in; frees itself. }
  TSoundFindThread = class(TThread)
  private
    { The looking (counted: kept until the thread ends). }
    FFinding: ISoundFinding;
  protected
    { Does it. }
    procedure Execute; override;
  public
    { Starts at once. }
    constructor Create(const AFinding: ISoundFinding);
  end;

{ TSoundFinding }

constructor TSoundFinding.Create(const AAsk: TSoundAsk; AFind: TSoundFind);
begin
  inherited Create;
  FLock := TCriticalSection.Create;
  FAsk := AAsk;
  FFind := AFind;
end;

destructor TSoundFinding.Destroy;
begin
  FLock.Free;
  inherited;
end;

function TSoundFinding.IsCancelled: Boolean;
begin
  FLock.Enter;
  try
    Result := FCancelled;
  finally
    FLock.Leave;
  end;
end;

procedure TSoundFinding.Work;
var
  Found, Error: string;
begin
  Found := '';
  Error := '';
  try
    Found := FFind(FAsk, IsCancelled);
    if Found = '' then
      Error := 'the sound was not found';
  except
    on E: Exception do
    begin
      Error := E.Message;
      if Error = '' then
        Error := E.ClassName;
    end;
  end;
  FLock.Enter;
  try
    FFound := Found;
    FError := Error;
    FDone := True;
  finally
    FLock.Leave;
  end;
end;

procedure TSoundFinding.Cancel;
begin
  FLock.Enter;
  try
    FCancelled := True;
  finally
    FLock.Leave;
  end;
end;

function TSoundFinding.Done(out AFound, AError: string): Boolean;
begin
  FLock.Enter;
  try
    Result := FDone;
    AFound := FFound;
    AError := FError;
  finally
    FLock.Leave;
  end;
end;

{ TSoundFindThread }

constructor TSoundFindThread.Create(const AFinding: ISoundFinding);
begin
  FFinding := AFinding;
  inherited Create(False);
  FreeOnTerminate := True;
end;

procedure TSoundFindThread.Execute;
begin
  FFinding.Work;
  FFinding := nil;
end;

{ TWaitingPlayer }

constructor TWaitingPlayer.Create(AInner: TReaderPlayer);
begin
  inherited Create;
  FInner := AInner;
  FTo := -1;
end;

destructor TWaitingPlayer.Destroy;
begin
  Forget;
  FInner.Free;
  inherited;
end;

procedure TWaitingPlayer.Forget;
begin
  if FFinding <> nil then
    FFinding.Cancel;
  FFinding := nil;
  FNone := False;
  FName := '';
  FWant := False;
  FFrom := 0;
  FTo := -1;
  FError := '';
end;

function TWaitingPlayer.OpenLater(const AAsk: TSoundAsk; AFind: TSoundFind): Boolean;
begin
  Forget;
  // the sound before: let go, or silent until the new one takes its place
  if FInner.Opening then
    FInner.CancelOpen
  else
    FInner.Pause;
  FNone := True;
  FName := AAsk.Entry;
  FFinding := TSoundFinding.Create(AAsk, AFind);
  TSoundFindThread.Create(FFinding);
  Result := True;
end;

procedure TWaitingPlayer.Settle;
var
  Found, Error: string;
begin
  if (FFinding = nil) or not FFinding.Done(Found, Error) then
    Exit;
  FFinding := nil;
  if Error = '' then
    try
      if SameText(Copy(Found, 1, 7), 'http://') or SameText(Copy(Found, 1, 8), 'https://') then
      begin
        if not FInner.OpenUrl(Found) then
          raise Exception.Create('this player cannot stream');
      end
      else
        FInner.Open(Found);
      FNone := False;
      if FWant then
        if FTo < 0 then
          FInner.Play(FFrom)
        else
          FInner.PlayRange(FFrom, FTo);
    except
      on E: Exception do
      begin
        FNone := True;
        Error := E.Message;
      end;
    end;
  FError := Error;
end;

function TWaitingPlayer.GetSpeed: Double;
begin
  Result := FInner.Speed;
end;

procedure TWaitingPlayer.SetSpeed(AValue: Double);
begin
  FInner.Speed := AValue;
end;

procedure TWaitingPlayer.Open(const AFileName: string);
begin
  Forget;
  FInner.Open(AFileName);
end;

procedure TWaitingPlayer.OpenBookFile(const AName: string);
begin
  Forget;
  FInner.OpenBookFile(AName);
end;

function TWaitingPlayer.OpenPart(const AFileName: string; AOffset, ASize: Int64): Boolean;
begin
  Forget;
  Result := FInner.OpenPart(AFileName, AOffset, ASize);
end;

function TWaitingPlayer.OpenUrl(const AUrl: string): Boolean;
begin
  Forget;
  Result := FInner.OpenUrl(AUrl);
end;

function TWaitingPlayer.Opening: Boolean;
begin
  Settle;
  if FNone then
    Result := FFinding <> nil
  else
    Result := FInner.Opening;
end;

procedure TWaitingPlayer.CancelOpen;
begin
  if FNone then
  begin
    Forget;
    FNone := True;
  end
  else if FInner.Opening then
  begin
    FInner.CancelOpen;
    FNone := True;
  end;
end;

procedure TWaitingPlayer.LetStreamGo;
begin
  // one still looked for, or not found: no longer
  if FNone then
  begin
    Forget;
    FNone := True;
  end;
  FInner.LetStreamGo;
end;

procedure TWaitingPlayer.Play(AFrom: Double);
begin
  Settle;
  if not FNone then
    FInner.Play(AFrom)
  else
  begin
    FWant := True;
    FFrom := AFrom;
    FTo := -1;
  end;
end;

procedure TWaitingPlayer.PlayRange(AFrom, ATo: Double);
begin
  Settle;
  if not FNone then
    FInner.PlayRange(AFrom, ATo)
  else
  begin
    FWant := True;
    FFrom := AFrom;
    FTo := ATo;
  end;
end;

procedure TWaitingPlayer.Pause;
begin
  Settle;
  FWant := False;
  if not FNone then
    FInner.Pause;
end;

procedure TWaitingPlayer.Resume;
begin
  Settle;
  if not FNone then
    FInner.Resume
  else
    FWant := True;
end;

function TWaitingPlayer.Position: Double;
begin
  Settle;
  if not FNone then
    Result := FInner.Position
  else if FFrom > 0 then
    Result := FFrom
  else
    Result := 0;
end;

function TWaitingPlayer.Ended: Boolean;
begin
  Settle;
  if FNone then
    Result := FError <> ''
  else
    Result := FInner.Ended;
end;

function TWaitingPlayer.LastError: string;
begin
  Settle;
  Result := FError;
  if (Result = '') and not FNone then
    Result := FInner.LastError;
end;

function TWaitingPlayer.FileName: string;
begin
  Settle;
  if not FNone then
    Result := FInner.FileName
  else if FFinding <> nil then
    Result := FName
  else
    Result := '';
end;

function TWaitingPlayer.Description: string;
begin
  Result := FInner.Description;
end;

function TWaitingPlayer.Note: string;
begin
  Result := FInner.Note;
end;

function TWaitingPlayer.Duration: Double;
begin
  Settle;
  if FNone then
    Result := 0
  else
    Result := FInner.Duration;
end;

{$IF Defined(ANDROID)}

function ReaderPlayerCreate: TReaderPlayer;
begin
  Result := TWaitingPlayer.Create(TAndroidReaderPlayer.Create);
end;

{$ELSEIF Defined(IOS)}

function ReaderPlayerCreate: TReaderPlayer;
begin
  // AVFoundation's AVPlayer (zip 403)
  Result := TWaitingPlayer.Create(TIOSReaderPlayer.Create);
end;

{$ELSE}

function ReaderPlayerCreate: TReaderPlayer;
begin
  Result := TWaitingPlayer.Create(TFFmpegReaderPlayer.Create);
end;

{$ENDIF}

end.
