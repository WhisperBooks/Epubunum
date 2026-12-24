(* @abstract(BookManager's books streamed (a TV, an iPhone / iPad, an Android phone since zip 480): the
  finder that hears the BookManagers all the time, the address typed
  watched (iOS), and the look through them - which are paired, which are
  on the network, their lists asked for.)

  Moved out of uMain (zip 427, the third stage of its split, first half -
  owner 2026-11-28 11:25 / 12:53), as it was: StartStreaming,
  StreamTokenFor, StreamLook, StreamFinderChange, StreamFinderBye,
  tmStreamTimer, StreamWatchNoted. What touches the library (its books
  folders, the preparation, the library shown again) stays the form's and
  is reached through the events. An iPhone / iPad finds BookManager by
  Bonjour too (zip 434, uBonjour): what it finds is watched beside the
  address typed. The window's thread only. *)

unit uReaderStreams;

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections, FMX.Types, uLink
  {$IFDEF IOS}, uBonjour{$ENDIF};

const
  { A TV looks for the BookManagers and asks for their books this often
    (zip 392), ms. }
  STREAM_LOOK_MS = 20000;
  { Between those looks, a BookManager gone silent (LINK_GONE_SECONDS) is
    looked for this often, ms - its books go faint about 10 - 12 s after
    it closes (zip 451; with the 20 s look alone it took up to 30 s:
    owner 15:41, "It took many seconds after closing manager for library
    to become unavailable" - 21 s that time). }
  STREAM_GONE_CHECK_MS = 2000;
  { A BookManager that did not prove the pairing, or did not answer, is
    asked again after this long, ms (zip 690 - a pairing just made may not
    have reached its server when it was first asked). }
  PROOF_RETRY_MS = 10000;
  { ... one that speaks an older link, ms (it may have been updated meanwhile). }
  PROOF_OLD_RETRY_MS = 60000;
  { After the network is on again (Resume - zip 772), a BookManager not
    heard yet is not taken as gone for this long: the finder has not heard
    an announcement and the watcher not asked yet (the peers aged out
    while paused), and its books would go faint and its proof be asked
    again for nothing. }
  STREAM_RESUME_GRACE_MS = LINK_GONE_SECONDS * 1000;

type
  { Something changed that the form shows. }
  TReaderStreamsEvent = procedure of object;
  { The tokens this reader holds, token=id a line (the form's
    linkTokens). }
  TReaderTokensEvent = function: string of object;
  { The token for the BookManager AId called AName ('' = not paired) -
    the form's: by its name, or by its id when it was renamed (zip 649).
    @returns(the token) }
  TReaderTokenOfEvent = function(const AId, AName: string): string of object;
  { A paired BookManager is on the network: the form puts its books
    folder ATree in the library when it is not there.
    @returns(@false when its books were taken off the library by hand -
      it is left alone: not asked for its list) }
  TReaderAdoptEvent = function(const AId, AName, AHost: string; APort: Integer; const ATree: string): Boolean
    of object;
  { The server AId says which libraries it has (zip 854; Link-libraries.md
    8): ATrees are their books folders - every one it has, none left out.
    A source of it that is not among them is not there. }
  TReaderLibrariesEvent = procedure(const AId: string; const ATrees: TArray<string>) of object;
  { The books folder ATree's BookManager came back on the network. }
  TReaderTreeEvent = procedure(const ATree: string) of object;
  { A BookManager that serves is heard and this reader is not paired with
    it (zip 638's code-only linking: the form pairs by a ticket of the
    link site when both are in the same account). }
  TReaderPeerEvent = procedure(const AId, AName, AHost: string; APort: Integer) of object;
  { A BookManager told by its id (zip 828: OnPairingGone). }
  TReaderIdEvent = procedure(const AId: string) of object;
  { The addresses the paired BookManagers were last reached at changed:
    AText is them all, id=host:port a line (the form keeps it - zip 671). }
  TReaderKnownEvent = procedure(const AText: string) of object;
  { Look on this network (zip 673): how far it has come - ADone of ATotal
    addresses asked, AFound the BookManagers found ("name at host:port"),
    AFinished at the end (or when stopped). }
  TReaderScanEvent = procedure(ADone, ATotal: Integer; const AFound: TArray<string>; AFinished: Boolean) of object;

  { Where a paired BookManager's proof stands (zip 690, Link-protocol 12a). }
  TReaderProofState = (
    { Asked; no answer yet. }
    rpAsking,
    { Proved at that address: its books are read, the token sent there. }
    rpProved,
    { It did not prove the pairing: nothing is sent to it. }
    rpRefused,
    { It speaks an older link ("needs updating", 12d): nothing is sent to it. }
    rpOld,
    { It did not answer the question: asked again soon. }
    rpNoAnswer);

  { A paired BookManager's proof, as asked at one address (zip 690). }
  TReaderProof = record
    { host:port asked. }
    Addr: string;
    { The token it was to prove. }
    Token: string;
    { Where it stands. }
    State: TReaderProofState;
    { Which question this is (an answer to an older one is not kept). }
    Serial: Integer;
    { When State was set (TThread.GetTickCount64). }
    Tick: UInt64;
    { Why not, when not proved. }
    Why: string;
  end;

  { Look on this network (zip 673; the owner 2026-12-05 13:21, of the
    system's address dialog: "This dialog goes directly against all
    UI-design rules" - and his choice, "Look on this network", on every
    reader): every address of this device's IPv4 networks (a.b.c.1 - 254,
    not 127.* or 169.254.*) asked for /info on LINK_HTTP_PORT, SCAN_AT_ONCE
    at a time, no token sent. The BookManagers that answer are handed to
    TReaderStreams, which asks them from then on as it asks a BookManager
    heard. }
  TReaderScan = class(TThread)
  private
    { The addresses to ask. }
    FTargets: TArray<string>;
    { The next one to ask (TInterlocked). }
    FNext: Integer;
    { How many have been asked (TInterlocked). }
    FDone: Integer;
    { What answered as BookManager: "name at host". }
    FFound: TArray<string>;
    { Guards FFound / FFoundAddr. }
    FLock: TObject;
    { Told on the window's thread. }
    FOnScan: TReaderScanEvent;
    { Told each BookManager found (host:port), on the window's thread. }
    FOnAddr: TProc<string>;
    { One worker: the next address, until none is left or Terminated. }
    procedure Work;
    { Asks AHost for /info: a BookManager's name, or ''. }
    function Ask(const AHost: string): string;
    { OnAddr queued with its own copy of AAddr (a closure of a loop must
      not share the loop's variable).
      @param(AAddr  host:port) }
    procedure TellAddr(const AAddr: string);
    { OnScan queued with its own copies.
      @param(ADone  asked)
      @param(ATotal  to ask)
      @param(AFound  found)
      @param(AFinished  the end) }
    procedure TellScan(ADone, ATotal: Integer; const AFound: TArray<string>; AFinished: Boolean);
  protected
    { The workers, then the end told. }
    procedure Execute; override;
  public
    { Starts at once.
      @param(AOnScan  how far, on the window's thread)
      @param(AOnAddr  a BookManager found (host:port), on the window's thread) }
    constructor Create(AOnScan: TReaderScanEvent; AOnAddr: TProc<string>);
    { Stops (the workers end within a call's time-out) and waits. }
    destructor Destroy; override;
  end;

  { The BookManagers streamed from (one, the form's, while streaming). }
  TReaderStreams = class
  private
    { Hears the BookManagers all the time. }
    FFinder: TLinkFinder;
    { Looks again now and then (STREAM_LOOK_MS). }
    FTimer: TTimer;
    { The BookManagers reachable at the last look (ids). }
    FUp: TArray<string>;
    { The watch note as last logged (WatchNoted). }
    FWatchSaid: string;
    { BookManager's address as typed ('' = none; iOS). }
    FHost: string;
    { What Bonjour found: 'address:port' a BookManager (iOS; zip 434). }
    FFound: TArray<string>;
    {$IFDEF IOS}
    { Looks for BookManager by Bonjour (_epubunum._tcp). }
    FBonjour: TBonjourBrowser;
    {$ENDIF}
    { Backing field of OnTokens. }
    FOnTokens: TReaderTokensEvent;
    { Backing field of OnAdopt. }
    FOnAdopt: TReaderAdoptEvent;
    { Backing field of OnLibraries. }
    FOnLibraries: TReaderLibrariesEvent;
    { Backing field of OnBack. }
    FOnBack: TReaderTreeEvent;
    { Backing field of OnUnpaired. }
    FOnUnpaired: TReaderPeerEvent;
    { Backing field of OnTokenOf. }
    FOnTokenOf: TReaderTokenOfEvent;
    { Backing field of OnListChanged. }
    FOnListChanged: TReaderStreamsEvent;
    { Backing field of OnUpChanged. }
    FOnUpChanged: TReaderStreamsEvent;
    { Backing field of OnLooked. }
    FOnLooked: TReaderStreamsEvent;
    { Backing field of OnWatchNote. }
    FOnWatchNote: TReaderStreamsEvent;
    { Backing field of OnFinderChange. }
    FOnFinderChange: TNotifyEvent;
    { Backing field of OnBye. }
    FOnBye: TLinkRequestEvent;
    { FTimer's ticks (STREAM_GONE_CHECK_MS each): every STREAM_LOOK_MS a
      look that asks for the lists. }
    FTicks: Integer;
    { Where each paired BookManager was last reached, id=host:port a line
      (zip 671): asked for /info there all the time, so that one whose
      announcements do not reach this device is still heard (the owner's
      MONSTER, 2026-12-05: the Mac's BookManager never heard by UDP, its
      address reached by TCP). }
    FKnown: string;
    { Backing field of OnKnown. }
    FOnKnown: TReaderKnownEvent;
    { What Look on this network found: host:port a BookManager, asked as a
      BookManager heard is (zip 673). }
    FScanned: TArray<string>;
    { Look on this network running (nil: not). }
    FScan: TReaderScan;
    { Each paired BookManager's proof, by its id (lower case; zip 690). }
    FProofs: TDictionary<string, TReaderProof>;
    { Counts the questions asked (TReaderProof.Serial). }
    FProofSerial: Integer;
    { What has been logged of a refusal: id + state a line (once per
      BookManager per run). }
    FProofSaid: TStringList;
    { This instance's number (GStreamsLive while it lives): an answer
      queued after it was freed is dropped. }
    FLive: Integer;
    { Backing field of ReaderId. }
    FReaderId: string;
    { Backing field of OnProved. }
    FOnProved: TReaderStreamsEvent;
    { Backing field of OnPairingGone. }
    FOnPairingGone: TReaderIdEvent;
    { Backing field of Paused (zip 772). }
    FPaused: Boolean;
    { When the network was last on again (TThread.GetTickCount64; Resume):
      STREAM_RESUME_GRACE_MS from then a BookManager not heard yet is not
      gone. }
    FResumedAt: UInt64;
    { A BookManager came, went or moved. }
    procedure FinderChange(Sender: TObject);
    { A BookManager said goodbye. }
    procedure FinderBye(const AText: string);
    { A BookManager heard for the first time (or again after it was gone):
      how, into the log (zip 429). }
    procedure FinderFirstHeard(const AText: string);
    { Every STREAM_GONE_CHECK_MS: Look without asking (a BookManager gone
      silent goes) and OnLooked (a change kept while a menu was open is
      shown), every STREAM_LOOK_MS Look asking again. }
    procedure TimerTick(Sender: TObject);
    { The token this reader holds for the BookManager AId ('' = not
      paired; by its id since zip 697).
      @param(AId  its id)
      @returns(the token) }
    function TokenFor(const AId: string): string;
    { The watch note: logged when it changes, OnWatchNote then. }
    procedure WatchNoted;
    { A BookManager's list came: OnListChanged. }
    procedure ListChanged;
    { The server APeer is asked for its libraries (zip 854), and those new
      or changed for their books. }
    procedure AskLibraries(const APeer: TLinkPeer);
    { APeer answered: its libraries' books folders into the library, their
      lists asked for where ours is not theirs.
      @param(ATrees  the books folders of all it has)
      @param(AChanged  another answer than its last) }
    procedure LibrariesCame(const APeer: TLinkPeer; const ATrees: TArray<string>; AChanged: Boolean);
    { The finder asks the address typed and what Bonjour found (one of
      them once when they are the same address). }
    procedure Rewatch;
    { A paired BookManager reached at AHost:APort: kept as its last
      address (OnKnown, Rewatch) when that is new.
      @param(AId  its id)
      @param(AHost  its address)
      @param(APort  its port) }
    procedure KeepKnown(const AId, AHost: string; APort: Integer);
    { Look on this network found a BookManager at AAddr: asked there from
      now on (a paired one is then kept by KeepKnown at the next look).
      @param(AAddr  host:port) }
    procedure ScanFoundAddr(const AAddr: string);
    { Whether the BookManager AId at AHost:APort has proved the pairing of
      AToken there (zip 690, Link-protocol 12a) - asked in a thread when it
      has not been (or the answer is old enough to ask again); the window's
      thread.
      @param(AId  its id)
      @param(AHost  its address)
      @param(APort  its port)
      @param(AToken  the pairing's token)
      @returns(proved) }
    function Proved(const AId, AHost: string; APort: Integer; const AToken: string): Boolean;
    { Asks AId at AHost:APort to prove the pairing, in a thread;
      ProofAnswered on the window's thread with what it came to. }
    procedure AskProof(const AId, AHost: string; APort: Integer; const AToken: string);
    { A proof's answer (the window's thread): kept, logged, Look, OnProved.
      @param(AKey  the BookManager's id, lower case)
      @param(ASerial  the question's)
      @param(AState  what it came to)
      @param(AWhy  why not) }
    procedure ProofAnswered(const AKey: string; ASerial: Integer; AState: TReaderProofState; const AWhy: string);
    {$IFDEF IOS}
    { Bonjour's find (the window's thread): watched from now on.
      @param(AFound  'address:port' a BookManager; empty = none now) }
    procedure BonjourFound(const AFound: TArray<string>);
    {$ENDIF}
  public
    { Hears the BookManagers (not looking yet: Start).
      @raises(Exception when the finder cannot listen) }
    constructor Create;
    { Stops looking and hearing. }
    destructor Destroy; override;
    { Starts looking (the events set first): every STREAM_LOOK_MS, and an
      iPhone / iPad asks AManagerHost (no broadcast reaches it).
      @param(AManagerHost  BookManager's address as typed; '' = none) }
    procedure Start(const AManagerHost: string);
    { The BookManagers heard, paired, and their lists (AAsk: asked for
      again). }
    procedure Look(AAsk: Boolean);
    { BookManager's typed address asked from now on ('' stops that; the
      old watcher's port forgotten). }
    procedure SetHost(const AHost: string);
    { Bonjour looks again at once (iOS; nothing elsewhere): Get books from
      BookManager with no BookManager heard yet (zip 437). }
    procedure LookAgain;
    { The paired BookManagers' last addresses as kept (id=host:port a line;
      zip 671): asked for /info from now on, wherever announcements reach.
      @param(AText  the settings' "linkHosts") }
    procedure SetKnown(const AText: string);
    { Look on this network (zip 673): every address of this device's
      networks asked for /info; the BookManagers found asked from then on.
      Nothing when it is running already.
      @param(AOnScan  how far it has come, on the window's thread) }
    procedure Scan(AOnScan: TReaderScanEvent);
    { Look on this network stopped (what it found is kept). }
    procedure StopScan;
    { Look on this network is running. }
    function Scanning: Boolean;
    { The network paused (zip 772 - the owner 2026-12-11 19:12: "No Wifi
      while Reading from Reader itself"; Settings' Network while reading):
      no look, no /info asked of anybody, no announcement heard - the
      timer stopped, the watcher ended, the finder deaf. What was known is
      kept for Resume. Nothing when paused already. Look on this network,
      once begun, runs on (the window does not pause while it runs).
      @param(AWhy  for the log) }
    procedure Pause(const AWhy: string);
    { The network on again (Pause undone): announcements heard, the known
      addresses asked, the timer's looks from STREAM_GONE_CHECK_MS on - a
      BookManager not heard again yet is not gone for
      STREAM_RESUME_GRACE_MS. Nothing when not paused.
      @param(AWhy  for the log) }
    procedure Resume(const AWhy: string);
    { Paused (Pause). }
    property Paused: Boolean read FPaused;
    { What the reader says of a paired BookManager's proof (zip 690): ''
      when proved or never asked, else "checking", "needs updating", "could
      not be checked", "not answering".
      @param(AId  its id)
      @returns(the words) }
    function ProofNote(const AId: string): string;
    { This reader's id (the form's linkId): what a BookManager keeps its
      token under, sent with /info to be proved to (zip 690). }
    property ReaderId: string read FReaderId write FReaderId;
    { A BookManager's proof came: the link panel and the library shown
      again. }
    property OnProved: TReaderStreamsEvent read FOnProved write FOnProved;
    { A paired BookManager's proof says it holds no pairing with this reader
      now (zip 828, PicoPanel's handoff 18: ended at the panel; a Delphi
      BookManager forgot it): the form forgets the pairing - it is not asked
      again with the old token - and the BookManager is paired again from
      its row. The window's thread, before Look and OnProved. }
    property OnPairingGone: TReaderIdEvent read FOnPairingGone write FOnPairingGone;
    { The finder (its peers, its watch note). }
    property Finder: TLinkFinder read FFinder;
    { The tokens: asked at every look. }
    property OnTokens: TReaderTokensEvent read FOnTokens write FOnTokens;
    { A paired BookManager heard: its books folder into the library. }
    property OnAdopt: TReaderAdoptEvent read FOnAdopt write FOnAdopt;
    { A server answered which libraries it has (after OnAdopt for each). }
    property OnLibraries: TReaderLibrariesEvent read FOnLibraries write FOnLibraries;
    { A paired BookManager came back: its books that failed are tried
      again. }
    property OnBack: TReaderTreeEvent read FOnBack write FOnBack;
    { At every look, each BookManager heard that is not paired (zip 639:
      paired by a ticket of the link site). }
    property OnUnpaired: TReaderPeerEvent read FOnUnpaired write FOnUnpaired;
    { The token for a BookManager heard (zip 649: by its id too - a
      BookManager renamed stays paired); unassigned, TokenFor its id. }
    property OnTokenOf: TReaderTokenOfEvent read FOnTokenOf write FOnTokenOf;
    { A BookManager's list of books came. }
    property OnListChanged: TReaderStreamsEvent read FOnListChanged write FOnListChanged;
    { A paired BookManager came or went. }
    property OnUpChanged: TReaderStreamsEvent read FOnUpChanged write FOnUpChanged;
    { A timed look is over. }
    property OnLooked: TReaderStreamsEvent read FOnLooked write FOnLooked;
    { The watch note changed (iOS: what the address typed gives). }
    property OnWatchNote: TReaderStreamsEvent read FOnWatchNote write FOnWatchNote;
    { The finder's change, after the look (the link panel's). }
    property OnFinderChange: TNotifyEvent read FOnFinderChange write FOnFinderChange;
    { A BookManager said goodbye (the link panel's). }
    property OnBye: TLinkRequestEvent read FOnBye write FOnBye;
    { A paired BookManager's last address changed (zip 671). }
    property OnKnown: TReaderKnownEvent read FOnKnown write FOnKnown;
  end;

implementation

uses
  System.JSON, System.SyncObjs, IdHTTP, uDebugLog, uStreamBook;

const
  { Look on this network: addresses asked at once (zip 673). }
  SCAN_AT_ONCE = 32;
  { Look on this network: a connection's time-out, ms (a home network
    answers in a few; an address with no device takes all of it). }
  SCAN_CONNECT_MS = 700;
  { Look on this network: /info's answer's time-out, ms. }
  SCAN_READ_MS = 1500;
  { A proof's connection time-out, ms (zip 690). }
  PROOF_CONNECT_MS = 5000;
  { ... its answer's, ms. }
  PROOF_READ_MS = 10000;

var
  { The TReaderStreams living: its FLive (0 = none) - a proof's answer
    queued after it was freed is dropped (zip 690). }
  GStreamsLive: Integer;
  { That TReaderStreams. }
  GStreamsObj: TReaderStreams;
  { Counts the TReaderStreams made. }
  GStreamsMade: Integer;

constructor TReaderScan.Create(AOnScan: TReaderScanEvent; AOnAddr: TProc<string>);
var
  Own: TArray<string>;
  A, Net: string;
  Parts: TArray<string>;
  Nets: TArray<string>;
  I, N: Integer;
  Seen: Boolean;
begin
  FOnScan := AOnScan;
  FOnAddr := AOnAddr;
  FLock := TObject.Create;
  FTargets := nil;
  Nets := nil;
  Own := LinkLocalAddresses.Split([' '], TStringSplitOptions.ExcludeEmpty);
  for A in Own do
  begin
    if A.StartsWith('127.') or A.StartsWith('169.254.') then
      Continue;
    Parts := A.Split(['.']);
    if Length(Parts) <> 4 then
      Continue;
    Net := Parts[0] + '.' + Parts[1] + '.' + Parts[2] + '.';
    Seen := False;
    for I := 0 to High(Nets) do
      if Nets[I] = Net then
        Seen := True;
    if Seen then
      Continue;
    Nets := Nets + [Net];
    for N := 1 to 254 do
      if Net + IntToStr(N) <> A then
        FTargets := FTargets + [Net + IntToStr(N)];
  end;
  FreeOnTerminate := False;
  inherited Create(False);
end;

destructor TReaderScan.Destroy;
begin
  // stops and waits first; nothing it queued runs after it is gone
  Terminate;
  WaitFor;
  TThread.RemoveQueuedEvents(Self);
  FLock.Free;
  inherited;
end;

function TReaderScan.Ask(const AHost: string): string;
var
  Http: TIdHTTP;
  Answer: TStringStream;
  Capped: TLinkGrowStream;
  V: TJSONValue;
  App, Name, Nick: string;
begin
  Result := '';
  Http := TIdHTTP.Create(nil);
  Answer := TStringStream.Create('', TEncoding.UTF8);
  // never more than /info is (zip 660)
  Capped := TLinkGrowStream.Create(Answer);
  Capped.Limit := LINK_INFO_MAX;
  try
    Http.ConnectTimeout := SCAN_CONNECT_MS;
    Http.ReadTimeout := SCAN_READ_MS;
    Http.HandleRedirects := False;
    try
      // no token: /info is anybody's (link 2 will add its nonce)
      Http.Get(Format('http://%s:%d/info', [AHost, LINK_HTTP_PORT]), Capped);
    except
      // nobody there, or not the link
      Exit;
    end;
    V := TJSONObject.ParseJSONValue(Answer.DataString);
    try
      if not (V is TJSONObject) then
        Exit;
      App := '';
      Name := '';
      Nick := '';
      TJSONObject(V).TryGetValue<string>('app', App);
      TJSONObject(V).TryGetValue<string>('name', Name);
      TJSONObject(V).TryGetValue<string>('nick', Nick);
      if App <> LINK_APP_MANAGER then
        Exit;
      if Nick <> '' then
        Name := Nick;
      if Name = '' then
        Name := LINK_APP_MANAGER;
      Result := LinkTidy(Name);
    finally
      V.Free;
    end;
  finally
    Capped.Free;
    Answer.Free;
    Http.Free;
  end;
end;

procedure TReaderScan.TellAddr(const AAddr: string);
var
  Addr: string;
  OnAddr: TProc<string>;
begin
  Addr := AAddr;
  OnAddr := FOnAddr;
  TThread.Queue(Self,
    procedure
    begin
      if Assigned(OnAddr) then
        OnAddr(Addr);
    end);
end;

procedure TReaderScan.TellScan(ADone, ATotal: Integer; const AFound: TArray<string>; AFinished: Boolean);
var
  Done, Total: Integer;
  Found: TArray<string>;
  Finished: Boolean;
  OnScan: TReaderScanEvent;
begin
  Done := ADone;
  Total := ATotal;
  Found := Copy(AFound);
  Finished := AFinished;
  OnScan := FOnScan;
  TThread.Queue(Self,
    procedure
    begin
      if Assigned(OnScan) then
        OnScan(Done, Total, Found, Finished);
    end);
end;

procedure TReaderScan.Work;
var
  I: Integer;
  Host, Name, Addr: string;
begin
  while not Terminated do
  begin
    I := TInterlocked.Increment(FNext) - 1;
    if I > High(FTargets) then
      Break;
    Host := FTargets[I];
    Name := Ask(Host);
    TInterlocked.Increment(FDone);
    if (Name = '') or Terminated then
      Continue;
    Addr := Format('%s:%d', [Host, LINK_HTTP_PORT]);
    TMonitor.Enter(FLock);
    try
      FFound := FFound + [Name + ' at ' + Host];
    finally
      TMonitor.Exit(FLock);
    end;
    DebugLog('stream: look on this network - BookManager "' + Name + '" answers at ' + Addr);
    TellAddr(Addr);
  end;
end;

procedure TReaderScan.Execute;
var
  Workers: TArray<TThread>;
  I, Total: Integer;
  Found: TArray<string>;
  Running: Boolean;
  Tick: UInt64;
begin
  Total := Length(FTargets);
  DebugLog(Format('stream: look on this network - %d address(es) asked for /info on port %d, %d at a time',
    [Total, LINK_HTTP_PORT, SCAN_AT_ONCE]));
  Workers := nil;
  for I := 1 to SCAN_AT_ONCE do
  begin
    Workers := Workers + [TThread.CreateAnonymousThread(
      procedure
      begin
        Work;
      end)];
    Workers[High(Workers)].FreeOnTerminate := False;
    Workers[High(Workers)].Start;
  end;
  Tick := 0;
  repeat
    Sleep(100);
    Running := False;
    for I := 0 to High(Workers) do
      if not Workers[I].Finished then
        Running := True;
    // how far, every half second
    Inc(Tick);
    if Running and (Tick mod 5 = 0) then
    begin
      TMonitor.Enter(FLock);
      try
        Found := Copy(FFound);
      finally
        TMonitor.Exit(FLock);
      end;
      TellScan(FDone, Total, Found, False);
    end;
  until not Running;
  for I := 0 to High(Workers) do
  begin
    Workers[I].WaitFor;
    Workers[I].Free;
  end;
  TMonitor.Enter(FLock);
  try
    Found := Copy(FFound);
  finally
    TMonitor.Exit(FLock);
  end;
  DebugLog(Format('stream: look on this network - done: %d of %d asked, %d BookManager(s) found', [FDone, Total,
    Length(Found)]));
  TellScan(FDone, Total, Found, True);
end;

constructor TReaderStreams.Create;
begin
  inherited Create;
  FProofs := TDictionary<string, TReaderProof>.Create;
  FProofSaid := TStringList.Create;
  Inc(GStreamsMade);
  FLive := GStreamsMade;
  GStreamsLive := FLive;
  GStreamsObj := Self;
  FFinder := TLinkFinder.Create;
  FFinder.OnChange := FinderChange;
  FFinder.OnBye := FinderBye;
  FFinder.OnFirstHeard := FinderFirstHeard;
end;

destructor TReaderStreams.Destroy;
begin
  // Look on this network: stopped and waited for (zip 673)
  FreeAndNil(FScan);
  {$IFDEF IOS}
  // its thread ends within a second (its own wait)
  FreeAndNil(FBonjour);
  {$ENDIF}
  if FTimer <> nil then
    FTimer.Enabled := False;
  FreeAndNil(FTimer);
  FreeAndNil(FFinder);
  if GStreamsLive = FLive then
  begin
    GStreamsLive := 0;
    GStreamsObj := nil;
  end;
  FProofSaid.Free;
  FProofs.Free;
  inherited;
end;

procedure TReaderStreams.Start(const AManagerHost: string);
begin
  FTimer := TTimer.Create(nil);
  FTimer.Interval := STREAM_GONE_CHECK_MS;
  FTicks := 0;
  FTimer.OnTimer := TimerTick;
  FTimer.Enabled := True;
  DebugLog('stream: listening for BookManager - ' + FFinder.State + '; a paired one''s books are read ' +
    'from it');
  {$IFNDEF IOS}
  // an address typed (Address... in the link panel - every reader since
  // zip 671): asked as well as the announcements heard
  FHost := AManagerHost;
  if AManagerHost <> '' then
  begin
    DebugLog('stream: asking BookManager at "' + AManagerHost + '" every 2 s too');
    Rewatch;
  end;
  {$ENDIF}
  {$IFDEF IOS}
  // what reaches an iPhone / iPad on UDP comes late (zip 438: an
  // announcement 25 s after BookManager closed, its "bye" 40 s after -
  // which ended the link of the BookManager running then): not taken
  FFinder.IgnoreAnnouncements := True;
  DebugLog('stream: announcements on UDP not taken here (they reach an iPad late) - BookManager is heard ' +
    'by Bonjour and the address typed');
  // no broadcast reaches an iPhone / iPad (no multicast entitlement yet):
  // BookManager is asked at the address typed (zip 409) and where Bonjour
  // finds it (zip 434)
  FHost := AManagerHost;
  if AManagerHost = '' then
    DebugLog('stream: no BookManager address typed yet (Get books from BookManager asks for it); Bonjour ' +
      'looks for it')
  else
  begin
    DebugLog('stream: asking BookManager at "' + AManagerHost + '" every 2 s');
    Rewatch;
  end;
  FBonjour := TBonjourBrowser.Create(BonjourFound);
  {$ENDIF}
end;

procedure TReaderStreams.SetHost(const AHost: string);
begin
  FHost := AHost;
  Rewatch;
  FWatchSaid := '';
end;

procedure TReaderStreams.LookAgain;
begin
  {$IFDEF IOS}
  if FBonjour <> nil then
    FBonjour.LookAgain;
  {$ENDIF}
end;

procedure TReaderStreams.SetKnown(const AText: string);
begin
  FKnown := AText;
  Rewatch;
end;

procedure TReaderStreams.Scan(AOnScan: TReaderScanEvent);
begin
  if Scanning then
    Exit;
  FreeAndNil(FScan);
  // (a method with a const parameter is not a TProc<string>: E2010 in 673)
  FScan := TReaderScan.Create(AOnScan,
    procedure(AAddr: string)
    begin
      ScanFoundAddr(AAddr);
    end);
end;

procedure TReaderStreams.StopScan;
begin
  if FScan <> nil then
    FScan.Terminate;
end;

function TReaderStreams.Scanning: Boolean;
begin
  Result := (FScan <> nil) and not FScan.Finished;
end;

procedure TReaderStreams.ScanFoundAddr(const AAddr: string);
var
  A: string;
begin
  for A in FScanned do
    if SameText(A, AAddr) then
      Exit;
  FScanned := FScanned + [AAddr];
  Rewatch;
end;

procedure TReaderStreams.KeepKnown(const AId, AHost: string; APort: Integer);
var
  Lines: TStringList;
  Addr: string;
begin
  if (AId = '') or (AHost = '') or (APort <= 0) then
    Exit;
  Addr := Format('%s:%d', [AHost, APort]);
  Lines := TStringList.Create;
  try
    Lines.Text := FKnown;
    if SameText(Lines.Values[LowerCase(AId)], Addr) then
      Exit;
    Lines.Values[LowerCase(AId)] := Addr;
    // a few: the BookManagers of one home (the oldest kept go first)
    while Lines.Count > 16 do
      Lines.Delete(0);
    FKnown := Lines.Text;
  finally
    Lines.Free;
  end;
  DebugLog(Format('stream: %s - its address %s kept: asked there for /info from now on, whether its ' +
    'announcements reach this device or not', [AId, Addr]));
  Rewatch;
  if Assigned(FOnKnown) then
    FOnKnown(FKnown);
end;

procedure TReaderStreams.Rewatch;
var
  Hosts: TArray<string>;
  F, TypedHost, Addr: string;
  Lines: TStringList;
  I, J: Integer;
  Twice: Boolean;
begin
  // paused (zip 772): nothing asked - Resume watches what is known then
  if FPaused then
    Exit;
  Hosts := nil;
  if FHost <> '' then
    Hosts := [FHost];
  // the typed address without its port ('192.168.1.63:47822')
  TypedHost := FHost;
  if Pos(':', TypedHost) > 0 then
    TypedHost := Copy(TypedHost, 1, Pos(':', TypedHost) - 1);
  for F in FFound do
    if (TypedHost = '') or not SameText(Copy(F, 1, Pos(':', F) - 1), TypedHost) then
      Hosts := Hosts + [F];
  // what Look on this network found (zip 673)
  for F in FScanned do
    if (TypedHost = '') or not SameText(Copy(F, 1, Pos(':', F) - 1), TypedHost) then
      Hosts := Hosts + [F];
  // where each paired BookManager was last reached (zip 671): every
  // reader, not only an iPhone / iPad - announcements are lost on some
  // networks (a Windows PC heard the Pi's and never the Mac's)
  Lines := TStringList.Create;
  try
    Lines.Text := FKnown;
    for I := 0 to Lines.Count - 1 do
    begin
      Addr := Lines.ValueFromIndex[I];
      if (Addr = '') or (Pos(':', Addr) <= 1) then
        Continue;
      Twice := (TypedHost <> '') and SameText(Copy(Addr, 1, Pos(':', Addr) - 1), TypedHost);
      for J := 0 to High(Hosts) do
        if SameText(Hosts[J], Addr) then
          Twice := True;
      if not Twice then
        Hosts := Hosts + [Addr];
    end;
  finally
    Lines.Free;
  end;
  if Length(Hosts) = 0 then
    FFinder.Watch(nil)
  else
    FFinder.Watch(Hosts);
end;

{$IFDEF IOS}
procedure TReaderStreams.BonjourFound(const AFound: TArray<string>);
begin
  FFound := AFound;
  if Length(AFound) = 0 then
    DebugLog('stream: Bonjour finds no BookManager now')
  else
    DebugLog('stream: Bonjour finds BookManager at ' + string.Join(', ', AFound) + ' - asked every 2 s');
  Rewatch;
end;
{$ENDIF}

procedure TReaderStreams.WatchNoted;
var
  Note: string;
begin
  Note := FFinder.WatchNote;
  if Note = FWatchSaid then
    Exit;
  FWatchSaid := Note;
  if Note <> '' then
    DebugLog('stream: ' + Note);
  if Assigned(FOnWatchNote) then
    FOnWatchNote;
end;

function TReaderStreams.TokenFor(const AId: string): string;
var
  Lines: TStringList;
  I: Integer;
  Tokens: string;
begin
  Result := '';
  Tokens := '';
  if Assigned(FOnTokens) then
    Tokens := FOnTokens();
  if (AId = '') or (Tokens = '') then
    Exit;
  // token=id a line (zip 697); the last pairing's is the one BookManager
  // keeps
  Lines := TStringList.Create;
  try
    Lines.Text := Tokens;
    for I := Lines.Count - 1 downto 0 do
      if (Lines.Names[I] <> '') and SameText(Trim(Lines.ValueFromIndex[I]), AId) then
        Exit(Lines.Names[I]);
  finally
    Lines.Free;
  end;
end;

procedure TReaderStreams.ListChanged;
begin
  if Assigned(FOnListChanged) then
    FOnListChanged;
end;

procedure TReaderStreams.AskLibraries(const APeer: TLinkPeer);
var
  Peer: TLinkPeer;
  Live: Integer;
begin
  // the queued call's own copies (this object may be freed first)
  Peer := APeer;
  Live := FLive;
  StreamLibrariesRefresh(Peer.Id, Peer.Changes,
    procedure(ATrees: TArray<string>; AChanged: Boolean)
    begin
      if (GStreamsLive = Live) and (GStreamsObj <> nil) then
        GStreamsObj.LibrariesCame(Peer, ATrees, AChanged);
    end);
end;

procedure TReaderStreams.LibrariesCame(const APeer: TLinkPeer; const ATrees: TArray<string>; AChanged: Boolean);
var
  Tree: string;
begin
  for Tree in ATrees do
  begin
    // its books in the library (the form's books folders); taken off them
    // by hand: not put back, not asked
    if Assigned(FOnAdopt) and not FOnAdopt(APeer.Id, APeer.Name, APeer.Host, APeer.Port, Tree) then
      Continue;
    // its books that failed while it was away: tried again
    if AChanged and Assigned(FOnBack) then
      FOnBack(Tree);
    if StreamListDue(Tree) then
      StreamRefresh(Tree, ListChanged);
  end;
  // the ones it has no more, or that came from another server
  if Assigned(FOnLibraries) then
    FOnLibraries(APeer.Id, ATrees);
  // a library gone, or back with the list we have: shown so
  if AChanged and Assigned(FOnUpChanged) then
    FOnUpChanged;
end;

procedure TReaderStreams.Look(AAsk: Boolean);
var
  P: TLinkPeer;
  Up: TArray<string>;
  Token, Id, Key: string;
  I: Integer;
  Known, Came, Changed, Paired, Grace: Boolean;
  Heard: TArray<string>;
  Keys: TArray<string>;
begin
  // paused (zip 772): no look - nobody asked, nobody taken as gone
  if FPaused then
    Exit;
  // just on again: a BookManager not heard yet stays (the peers aged out
  // while paused)
  Grace := (FResumedAt <> 0) and (TThread.GetTickCount64 - FResumedAt < STREAM_RESUME_GRACE_MS);
  Up := nil;
  Heard := nil;
  for P in FFinder.Peers do
  begin
    // a BookManager that serves (zip 391 on: a port)
    if (P.App <> LINK_APP_MANAGER) or (P.Port <= 0) then
      Continue;
    Heard := Heard + [LowerCase(P.Id)];
    if Assigned(FOnTokenOf) then
      Token := FOnTokenOf(P.Id, P.Name)
    else
      Token := TokenFor(P.Id);
    // link 2 (zip 690, Link-protocol 12a): a paired BookManager proves the
    // pairing at this address before it is sent anything - the token, a
    // call, a ticket; until then (and when it does not, or speaks an
    // older link)
    // its books stay faint
    Paired := Token <> '';
    if Paired and not Proved(P.Id, P.Host, P.Port, Token) then
      Token := '';
    // shown by the name its owner gave it, when it has one (zip 650; the
    // token is still found by its own name and id above)
    StreamServerHeard(P.Id, LinkPeerShown(P), P.Host, P.Port, Token);
    // not paired with this TV: not called - the form may pair by a ticket
    // of the link site (zip 639); paired and not proved: nothing
    if Token = '' then
    begin
      if not Paired and Assigned(FOnUnpaired) then
        FOnUnpaired(P.Id, P.Name, P.Host, P.Port);
      Continue;
    end;
    Up := Up + [P.Id];
    // where it was reached: asked there from now on (zip 671)
    KeepKnown(P.Id, P.Host, P.Port);
    Came := True;
    for I := 0 to High(FUp) do
      if SameText(FUp[I], P.Id) then
        Came := False;
    if Came then
      DebugLog(Format('stream: %s is on the network (%s:%d)', [P.Name, P.Host, P.Port]));
    // which libraries it has (zip 854): every STREAM_LOOK_MS, and at once
    // when it says that they are others; their books after that answer
    if AAsk or Came or StreamLibrariesDue(P.Id, P.Changes) then
      AskLibraries(P);
  end;
  // just on again (zip 772): the ones not heard yet kept as they were
  if Grace then
    for Id in FUp do
    begin
      Known := False;
      for I := 0 to High(Up) do
        if SameText(Up[I], Id) then
          Known := True;
      if not Known then
        Up := Up + [Id];
    end;
  // the ones gone: their books faint until they are back
  Changed := Length(Up) <> Length(FUp);
  for Id in FUp do
  begin
    Known := False;
    for I := 0 to High(Up) do
      if SameText(Up[I], Id) then
        Known := True;
    if not Known then
    begin
      StreamServerLost(Id);
      Changed := True;
      DebugLog('stream: ' + StreamFolderName(StreamTree(Id)) + ' is no longer on the network');
    end;
  end;
  FUp := Up;
  // a BookManager no longer heard proves itself again when it is heard
  // again ("every time a BookManager comes up" - 12a)
  Keys := FProofs.Keys.ToArray;
  if Grace then
    Keys := nil;
  for Key in Keys do
  begin
    Known := False;
    for I := 0 to High(Heard) do
      if Heard[I] = Key then
        Known := True;
    if not Known then
      FProofs.Remove(Key);
  end;
  // the books of one back are prepared again; the library shows who is
  // there
  if Changed and Assigned(FOnUpChanged) then
    FOnUpChanged;
end;

function TReaderStreams.Proved(const AId, AHost: string; APort: Integer; const AToken: string): Boolean;
var
  R: TReaderProof;
  Wait: UInt64;
begin
  Result := False;
  if (AId = '') or (AHost = '') or (APort <= 0) or (AToken = '') then
    Exit;
  // a call refused as "not paired" since (zip 828; uStreamBook): proved
  // again now - its answer says whether the pairing is still held
  if StreamPairDoubted(AId) and FProofs.ContainsKey(LowerCase(AId)) then
  begin
    FProofs.Remove(LowerCase(AId));
    DebugLog(Format('stream: %s refused a call as not paired - its pairing proved again', [AId]));
  end;
  if FProofs.TryGetValue(LowerCase(AId), R) and SameText(R.Addr, Format('%s:%d', [AHost, APort])) and
    (R.Token = AToken) then
  begin
    if R.State = rpProved then
      Exit(True);
    if R.State = rpAsking then
      Exit;
    Wait := PROOF_RETRY_MS;
    if R.State = rpOld then
      Wait := PROOF_OLD_RETRY_MS;
    if TThread.GetTickCount64 - R.Tick < Wait then
      Exit;
  end;
  AskProof(AId, AHost, APort, AToken);
end;

procedure TReaderStreams.AskProof(const AId, AHost: string; APort: Integer; const AToken: string);
var
  R: TReaderProof;
  Key, Id, Host, Token, Me: string;
  Port, Serial, Live: Integer;
begin
  Key := LowerCase(AId);
  if FReaderId = '' then
  begin
    // (the form sets it before Start: never)
    DebugLog('stream: ' + AId + ' not asked to prove the pairing - this reader has no id yet');
    Exit;
  end;
  Inc(FProofSerial);
  R := Default(TReaderProof);
  R.Addr := Format('%s:%d', [AHost, APort]);
  R.Token := AToken;
  R.State := rpAsking;
  R.Serial := FProofSerial;
  R.Tick := TThread.GetTickCount64;
  FProofs.AddOrSetValue(Key, R);
  // the thread's own copies (never this object's fields - it may be freed
  // first)
  Id := AId;
  Host := AHost;
  Port := APort;
  Token := AToken;
  Me := FReaderId;
  Serial := R.Serial;
  Live := FLive;
  TThread.CreateAnonymousThread(
    procedure
    var
      Client: TLinkClient;
      State: TReaderProofState;
      Why: string;
    begin
      Client := nil;
      Why := '';
      try
        try
          Client := TLinkClient.Create(Host, Port, '', '');
          Client.ConnectTimeout := PROOF_CONNECT_MS;
          Client.ReadTimeout := PROOF_READ_MS;
          // a server and its libraries two things (zip 854): one from
          // before that "needs updating"
          Client.NeedLink := LINK_LIBRARIES_VERSION;
          case Client.Prove(Me, Token, Id, Why) of
            lkProved:
              State := rpProved;
            lkOldLink:
              State := rpOld;
          else
            State := rpRefused;
          end;
        except
          on E: Exception do
          begin
            State := rpNoAnswer;
            Why := E.Message;
          end;
        end;
      finally
        Client.Free;
      end;
      TThread.Queue(nil,
        procedure
        begin
          if (GStreamsLive = Live) and (GStreamsObj <> nil) then
            GStreamsObj.ProofAnswered(Key, Serial, State, Why);
        end);
    end).Start;
end;

procedure TReaderStreams.ProofAnswered(const AKey: string; ASerial: Integer; AState: TReaderProofState;
  const AWhy: string);
var
  R: TReaderProof;
  Said: string;
  I: Integer;
begin
  // forgotten (no longer heard) or asked again since: not kept
  if not FProofs.TryGetValue(AKey, R) or (R.Serial <> ASerial) then
    Exit;
  R.State := AState;
  R.Why := AWhy;
  R.Tick := TThread.GetTickCount64;
  FProofs[AKey] := R;
  if AState = rpProved then
  begin
    DebugLog(Format('stream: %s at %s proved our pairing (link 2) - its books are read from there', [AKey,
      R.Addr]));
    // a refusal is told again if it comes again
    for I := FProofSaid.Count - 1 downto 0 do
      if FProofSaid[I].StartsWith(AKey + ' ') then
        FProofSaid.Delete(I);
  end
  else if (AState = rpRefused) and (AWhy = LINK_WHY_NO_PAIRING) and Assigned(FOnPairingGone) then
  begin
    // it holds no pairing with this reader now (zip 828, PicoPanel's
    // handoff 18): forgotten - never asked again and again with the old
    // token (every PROOF_RETRY_MS until zip 828); paired again from its row
    DebugLog(Format('stream: %s at %s holds no pairing with this reader now (ended there) - forgotten here, ' +
      'not asked again with its old token', [AKey, R.Addr]));
    FProofs.Remove(AKey);
    FOnPairingGone(AKey);
  end
  else
  begin
    // once per BookManager per run for each way it fails
    Said := AKey + ' ' + IntToStr(Ord(AState));
    if FProofSaid.IndexOf(Said) < 0 then
    begin
      FProofSaid.Add(Said);
      case AState of
        rpOld:
          DebugLog(Format('stream: %s at %s speaks an older link - needs updating; nothing is sent to it', [AKey,
            R.Addr]));
        rpRefused:
          DebugLog(Format('stream: %s at %s did not prove our pairing - %s; nothing is sent to it (asked ' +
            'again every %d s)', [AKey, R.Addr, AWhy, PROOF_RETRY_MS div 1000]));
      else
        DebugLog(Format('stream: %s at %s - the pairing''s proof not answered (%s); asked again in %d s', [AKey,
          R.Addr, AWhy, PROOF_RETRY_MS div 1000]));
      end;
    end;
  end;
  // proved: its books now (Look sees it come); not: shown as it is
  Look(False);
  if Assigned(FOnProved) then
    FOnProved;
end;

function TReaderStreams.ProofNote(const AId: string): string;
var
  R: TReaderProof;
begin
  Result := '';
  if not FProofs.TryGetValue(LowerCase(AId), R) then
    Exit;
  case R.State of
    rpAsking:
      Result := 'checking';
    rpOld:
      Result := 'needs updating';
    rpRefused:
      Result := 'could not be checked';
    rpNoAnswer:
      Result := 'not answering';
  end;
end;

procedure TReaderStreams.FinderChange(Sender: TObject);
begin
  // an iPhone / iPad: what the typed address gave, if it changed
  WatchNoted;
  Look(False);
  // the link panel's (a TV's link hears through this finder)
  if Assigned(FOnFinderChange) then
    FOnFinderChange(Sender);
end;

procedure TReaderStreams.FinderBye(const AText: string);
begin
  // the link panel's (Look comes with the change after it)
  if Assigned(FOnBye) then
    FOnBye(AText);
end;

procedure TReaderStreams.FinderFirstHeard(const AText: string);
begin
  // which way BookManager was heard, and from where (zip 429: the iPad
  // showed its books with no BookManager running)
  DebugLog('stream: heard ' + AText);
end;

procedure TReaderStreams.Pause(const AWhy: string);
begin
  if FPaused then
    Exit;
  FPaused := True;
  if FTimer <> nil then
    FTimer.Enabled := False;
  // the watcher ended (its call running is waited for - a few seconds at
  // most), the finder deaf
  FFinder.Watch(nil);
  FFinder.SetListening(False);
  DebugLog('stream: network paused - ' + AWhy + ' (' + FFinder.State + ')');
end;

procedure TReaderStreams.Resume(const AWhy: string);
begin
  if not FPaused then
    Exit;
  FPaused := False;
  FResumedAt := TThread.GetTickCount64;
  FFinder.SetListening(True);
  Rewatch;
  FTicks := 0;
  if FTimer <> nil then
    FTimer.Enabled := True;
  DebugLog('stream: network on again - ' + AWhy + ' (' + FFinder.State + ')');
end;

procedure TReaderStreams.TimerTick(Sender: TObject);
begin
  Inc(FTicks);
  // between the looks that ask: only who has gone (no call is made - the
  // finder's peers age out by themselves)
  if FTicks < STREAM_LOOK_MS div STREAM_GONE_CHECK_MS then
  begin
    Look(False);
    // a change kept while a menu was over the library: shown within 2 s
    // of the menu closing, not at the next 20 s look (owner 16:10: "Close
    // menu after waiting and it still takes 10+s for no Manager"; zip 455)
    if Assigned(FOnLooked) then
      FOnLooked;
    Exit;
  end;
  FTicks := 0;
  Look(True);
  if Assigned(FOnLooked) then
    FOnLooked;
end;

end.
