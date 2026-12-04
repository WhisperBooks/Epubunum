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
  System.SysUtils, System.Classes, FMX.Types, uLink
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

type
  { Something changed that the form shows. }
  TReaderStreamsEvent = procedure of object;
  { The tokens this reader holds, token=name a line (the form's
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
  { The books folder ATree's BookManager came back on the network. }
  TReaderTreeEvent = procedure(const ATree: string) of object;
  { A BookManager that serves is heard and this reader is not paired with
    it (zip 638's code-only linking: the form pairs by a ticket of the
    link site when both are in the same account). }
  TReaderPeerEvent = procedure(const AId, AName, AHost: string; APort: Integer) of object;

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
    { The token this reader gave the BookManager AName when they paired
      ('' = not paired).
      @param(AName  "BookManager on PC")
      @returns(the token) }
    function TokenFor(const AName: string): string;
    { The watch note: logged when it changes, OnWatchNote then. }
    procedure WatchNoted;
    { A BookManager's list came: OnListChanged. }
    procedure ListChanged;
    { The finder asks the address typed and what Bonjour found (one of
      them once when they are the same address). }
    procedure Rewatch;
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
    { The finder (its peers, its watch note). }
    property Finder: TLinkFinder read FFinder;
    { The tokens: asked at every look. }
    property OnTokens: TReaderTokensEvent read FOnTokens write FOnTokens;
    { A paired BookManager heard: its books folder into the library. }
    property OnAdopt: TReaderAdoptEvent read FOnAdopt write FOnAdopt;
    { A paired BookManager came back: its books that failed are tried
      again. }
    property OnBack: TReaderTreeEvent read FOnBack write FOnBack;
    { At every look, each BookManager heard that is not paired (zip 639:
      paired by a ticket of the link site). }
    property OnUnpaired: TReaderPeerEvent read FOnUnpaired write FOnUnpaired;
    { The token for a BookManager heard (zip 649: by its id too - a
      BookManager renamed stays paired); unassigned, TokenFor its name. }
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
  end;

implementation

uses
  uDebugLog, uStreamBook;

constructor TReaderStreams.Create;
begin
  inherited Create;
  FFinder := TLinkFinder.Create;
  FFinder.OnChange := FinderChange;
  FFinder.OnBye := FinderBye;
  FFinder.OnFirstHeard := FinderFirstHeard;
end;

destructor TReaderStreams.Destroy;
begin
  {$IFDEF IOS}
  // its thread ends within a second (its own wait)
  FreeAndNil(FBonjour);
  {$ENDIF}
  if FTimer <> nil then
    FTimer.Enabled := False;
  FreeAndNil(FTimer);
  FreeAndNil(FFinder);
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

procedure TReaderStreams.Rewatch;
var
  Hosts: TArray<string>;
  F, TypedHost: string;
begin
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

function TReaderStreams.TokenFor(const AName: string): string;
var
  Lines: TStringList;
  I: Integer;
  Tokens: string;
begin
  Result := '';
  Tokens := '';
  if Assigned(FOnTokens) then
    Tokens := FOnTokens();
  if (AName = '') or (Tokens = '') then
    Exit;
  // token=name a line; the last pairing's is the one BookManager keeps
  Lines := TStringList.Create;
  try
    Lines.Text := Tokens;
    for I := Lines.Count - 1 downto 0 do
      if (Lines.Names[I] <> '') and SameText(Lines.ValueFromIndex[I], AName) then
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

procedure TReaderStreams.Look(AAsk: Boolean);
var
  P: TLinkPeer;
  Up: TArray<string>;
  Token, Tree, Id: string;
  I: Integer;
  Known, Came, Changed: Boolean;
begin
  Up := nil;
  for P in FFinder.Peers do
  begin
    // a BookManager that serves (zip 391 on: a port)
    if (P.App <> LINK_APP_MANAGER) or (P.Port <= 0) then
      Continue;
    if Assigned(FOnTokenOf) then
      Token := FOnTokenOf(P.Id, P.Name)
    else
      Token := TokenFor(P.Name);
    // shown by the name its owner gave it, when it has one (zip 650; the
    // token is still found by its own name and id above)
    StreamServerHeard(P.Id, LinkPeerShown(P), P.Host, P.Port, Token);
    // not paired with this TV: not called - the form may pair by a ticket
    // of the link site (zip 639)
    if Token = '' then
    begin
      if Assigned(FOnUnpaired) then
        FOnUnpaired(P.Id, P.Name, P.Host, P.Port);
      Continue;
    end;
    Up := Up + [P.Id];
    Tree := StreamTree(P.Id);
    // its books in the library (the form's books folders); taken off them
    // by hand: not put back, not asked
    if Assigned(FOnAdopt) and not FOnAdopt(P.Id, P.Name, P.Host, P.Port, Tree) then
      Continue;
    Came := True;
    for I := 0 to High(FUp) do
      if SameText(FUp[I], P.Id) then
        Came := False;
    if Came then
    begin
      DebugLog(Format('stream: %s is on the network (%s:%d)', [P.Name, P.Host, P.Port]));
      // its books that failed while it was away: tried again
      if Assigned(FOnBack) then
        FOnBack(Tree);
    end;
    if AAsk or Came then
      StreamRefresh(Tree, ListChanged);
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
  // the books of one back are prepared again; the library shows who is
  // there
  if Changed and Assigned(FOnUpChanged) then
    FOnUpChanged;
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
