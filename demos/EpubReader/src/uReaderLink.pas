(* @abstract(Get books from BookManager: the link's server (BookManager
  pairs, sends books, says goodbye), its finder (each BookManager heard is
  answered directly) and what the link panel says - its status, the
  pairing code, the book being received, the books received.)

  Moved out of uMain (zip 430, the third stage of its split, second half
  - owner 2026-11-28 11:25 / 12:53), as it was: StartLinkServer's
  server and finder, DropPartFiles, LinkFinderChange, LinkUploadProgress,
  LinkPairCode, LinkPaired, LinkPairEnded, LinkRequest, LinkReceived and
  the panel's fields. The panel itself (the menu's box, Refuse / Cancel
  / Done), the settings, the library and the TV's streaming stay the
  form's and are reached through the events. ONE OBJECT FOR THE FORM'S
  LIFE: Stop frees the server and the finder, the object stays - an event
  they queued before (a call that came just before Done) finds FServer
  nil and does nothing, as the form's handlers did with FLink nil. The
  window's thread only. *)

unit uReaderLink;

interface

uses
  System.SysUtils, System.Classes, uLink;

const
  { An iPhone / iPad broadcasts its announcement on the network only once
    Apple has given the app its multicast entitlement (zip 409: not yet -
    iOS refuses every broadcast without it). Until then BookManager hears
    it by the unicast copies sent to the address typed. (uMain's until
    zip 430.) }
  IOS_BROADCAST = False;

type
  { Something for the form (the panel shown, again ...). }
  TReaderLinkEvent = procedure of object;
  { Something for the form, with a text (the tokens, a client, a file). }
  TReaderLinkTextEvent = procedure(const AText: string) of object;
  { A BookManager was paired: its id (what its token is kept under - zip
    697; its name when it gave no id, a BookManager from before) and its
    name. }
  TReaderLinkPairedEvent = procedure(const AId, AName: string) of object;

  { The link: from Get books from BookManager to Done, Cancel,
    BookManager's goodbye or the app left, again and again (Start / Stop);
    the form's for its whole life. }
  TReaderLink = class(TComponent)
  private
    { The server BookManager calls (nil: not started, or it could not
      start - Status says why). }
    FServer: TLinkServer;
    { Hears the BookManagers while linking (each is answered directly:
      FServer.SetDirect); nil when the streaming finder hears them (a TV,
      an iPhone / iPad: FStreamFinder). }
    FFinder: TLinkFinder;
    { The streaming finder the link hears through (not owned; nil =
      FFinder). }
    FStreamFinder: TLinkFinder;
    { The panel's words for this device ('TV', 'device', 'computer' - a
      phone's or tablet's 'device' since zips 774 - 775). }
    FDeviceWord: string;
    { Backing field of Status. }
    FStatus: string;
    { Backing field of Code. }
    FCode: string;
    { Backing field of CodeFor. }
    FCodeFor: string;
    { Backing field of Progress. }
    FProgress: string;
    { Backing field of Received. }
    FReceived: Integer;
    { Backing field of Last. }
    FLast: string;
    { BookManagers heard while linking (their addresses, for the log). }
    FHeard: string;
    { Backing field of Active. }
    FActive: Boolean;
    { Backing field of OnShow. }
    FOnShow: TReaderLinkEvent;
    { Backing field of OnRefresh. }
    FOnRefresh: TReaderLinkEvent;
    { Backing field of OnTokens. }
    FOnTokens: TReaderLinkTextEvent;
    { Backing field of OnPaired. }
    FOnPaired: TReaderLinkPairedEvent;
    { Backing field of OnReceived. }
    FOnReceived: TReaderLinkTextEvent;
    { Backing field of OnBye. }
    FOnBye: TLinkRequestEvent;
    { OnShow, when set. }
    procedure DoShow;
    { OnRefresh, when set. }
    procedure DoRefresh;
    { Deletes the .part files a cut-off transfer left in the Books folder
      (Done or Cancel while a book came: the connection closed before the
      link could).
      @param(AFolder  the Books folder) }
    procedure DropPartFiles(const AFolder: string);
    { A book's progress. }
    procedure ServerUploadProgress(const AName, ABatch: string; ADone, ATotal: Int64);
    { A BookManager asks to pair: the code in the panel, with Refuse. }
    procedure ServerPairCode(const AClient, ACode: string);
    { A BookManager was paired: its token kept (token=id; zip 697).
      @param(AClient  what the token is kept under: its id)
      @param(AName  its name)
      @param(AToken  the token) }
    procedure ServerPaired(const AClient, AName, AToken: string);
    { The code shown no longer works (five wrong codes). }
    procedure ServerPairEnded(const AClient, AWhy: string);
    { A book arrived: in the library. }
    procedure ServerReceived(const AKind, AFileName: string);
    { A call came to the link (the debug log). }
    procedure ServerRequest(const AText: string);
    { A PAIRED BookManager called (the server's OnClient - its token was
      good): in touch (zip 660 - any call of anybody said so before). }
    procedure ServerClient(const AId, AName, AAddress: string);
  public
    { Stops (the form's end: the form owns it - TComponent - and frees it
      with itself). }
    destructor Destroy; override;
    { Ends the link: no more announcing, no more uploads (the state stays:
      Received, Status ... until the next Start). }
    procedure Stop;
    { Starts the link (the events set first): the server, and the finder
      unless AStreamFinder hears the BookManagers already.
      @param(AName  this reader's name on the link ("iPad"))
      @param(AId  this reader's id (kept: BookManager knows it by it))
      @param(ABooksFolder  where books come (FBooksFolder))
      @param(ATokens  the BookManagers paired, token=id a line - zip 697)
      @param(ADeviceWord  'TV', 'device', 'computer' - for the panel)
      @param(AStreamFinder  the streaming finder (a TV, an iPhone / iPad),
        nil = a finder of the link's own)
      @param(AManagerHost  BookManager's typed address (for the log))
      @returns(@false when it could not start - Status says why) }
    function Start(const AName, AId, ABooksFolder, ATokens, ADeviceWord: string; AStreamFinder: TLinkFinder;
      const AManagerHost: string): Boolean;
    { BookManagers heard: answered directly (the link's own finder, or the
      streaming one's change through the form). }
    procedure FinderChange(Sender: TObject);
    { The panel's Refuse: BookManager is told, the link stays. }
    procedure Refuse;
    { The server runs (Start worked, not stopped). }
    function Running: Boolean;
    { The BookManagers paired as the form keeps them now (zip 821): a
      pairing the READER made while the link runs - by the code a library
      shows, by a ticket of the link site - or one forgotten. The server
      held the tokens of its Start; without this it did not take that
      BookManager's calls, and the next pairing asked of it gave the form
      its own list back, without that token. Nothing when it does not run
      (the next Start is given the tokens).
      @param(ATokens  token=id a line) }
    procedure SetTokens(const ATokens: string);
    { What the panel says now. }
    property Status: string read FStatus write FStatus;
    { The pairing code shown ('' = none). }
    property Code: string read FCode;
    { Who asked for the code. }
    property CodeFor: string read FCodeFor;
    { The book being received, in words ('' = none). }
    property Progress: string read FProgress;
    { Books received since the link started. }
    property Received: Integer read FReceived;
    { The last book received (its name). }
    property Last: string read FLast;
    { Something happened on the link (paired, a call of a paired
      BookManager, a book): Done may be chosen (owner 17:33: "DONE ...
      should be disabled until something happens"). }
    property Active: Boolean read FActive;
    { The panel shown (again). }
    property OnShow: TReaderLinkEvent read FOnShow write FOnShow;
    { The panel shown again if it is showing. }
    property OnRefresh: TReaderLinkEvent read FOnRefresh write FOnRefresh;
    { A pairing: the tokens to keep (token=id a line; zip 697). }
    property OnTokens: TReaderLinkTextEvent read FOnTokens write FOnTokens;
    { A BookManager was paired (its id and name), after the tokens and the
      status (a TV streams it from now on: the form may say so in
      Status). }
    property OnPaired: TReaderLinkPairedEvent read FOnPaired write FOnPaired;
    { A book arrived (its file), before the panel is shown again. }
    property OnReceived: TReaderLinkTextEvent read FOnReceived write FOnReceived;
    { BookManager said goodbye (a call, or on the network: set before
      Start). }
    property OnBye: TLinkRequestEvent read FOnBye write FOnBye;
  end;

implementation

uses
  System.Math, System.IOUtils, uDebugLog, uBookStore;

destructor TReaderLink.Destroy;
begin
  Stop;
  inherited;
end;

procedure TReaderLink.Stop;
begin
  FreeAndNil(FFinder);
  FreeAndNil(FServer);
end;

procedure TReaderLink.DoShow;
begin
  if Assigned(FOnShow) then
    FOnShow;
end;

procedure TReaderLink.DoRefresh;
begin
  if Assigned(FOnRefresh) then
    FOnRefresh;
end;

function TReaderLink.Running: Boolean;
begin
  Result := FServer <> nil;
end;

procedure TReaderLink.SetTokens(const ATokens: string);
begin
  if FServer <> nil then
    FServer.SetTokens(ATokens);
end;

function TReaderLink.Start(const AName, AId, ABooksFolder, ATokens, ADeviceWord: string; AStreamFinder: TLinkFinder;
  const AManagerHost: string): Boolean;
var
  Said: string;
begin
  Result := False;
  FDeviceWord := ADeviceWord;
  FStreamFinder := AStreamFinder;
  FStatus := '';
  FCode := '';
  FProgress := '';
  FReceived := 0;
  FLast := '';
  FHeard := '';
  FActive := False;
  try
    FServer := TLinkServer.Create(LINK_APP_READER, AName, AId);
    // books only, into the reader's own Books folder; /books lists it
    FServer.SetFolders(ABooksFolder, '', '', [ABooksFolder]);
    // (the store's reserve - never the last space, zip 397 - when more)
    FServer.Reserve := Max(LINK_RESERVE_PHONE, STORE_RESERVE);
    FServer.SetTokens(ATokens);
    FServer.OnPairCode := ServerPairCode;
    FServer.OnPaired := ServerPaired;
    FServer.OnPairEnded := ServerPairEnded;
    FServer.OnReceived := ServerReceived;
    FServer.OnRequest := ServerRequest;
    FServer.OnClient := ServerClient;
    FServer.OnUploadProgress := ServerUploadProgress;
    FServer.OnBye := FOnBye;
    {$IFDEF IOS}
    // no broadcast without Apple's multicast entitlement: only the copies
    // sent to the address typed (FServer.SetDirect) can arrive (zip 409)
    FServer.Broadcasting := IOS_BROADCAST;
    {$ENDIF}
    Said := FServer.Start;
    DebugLog(Format('link: started - EpubReader as "%s" - %s', [AName, Said]));
    if FServer.Port = 0 then
      FStatus := Said
    else
      FStatus := 'Waiting for BookManager on your computer (on the same Wi-Fi): open its Reader ' +
        'tab and choose this ' + ADeviceWord + ' there.';
    // a book cut off last time (Done mid-transfer: its .part stays)
    DropPartFiles(ABooksFolder);
    // BookManager says it is here: answered directly (a TV hears them
    // all the time already: its finder - zip 392)
    if FStreamFinder = nil then
    begin
      FFinder := TLinkFinder.Create;
      FFinder.OnChange := FinderChange;
      FFinder.OnBye := FOnBye;
      DebugLog('link: the finder is ' + FFinder.State + '; this device''s addresses: ' + LinkLocalAddresses +
        '; announcing to 255.255.255.255 and ' + string.Join(' ', LinkBroadcastTargets));
    end
    else
    begin
      if FServer.Broadcasting then
        DebugLog('link: the streaming finder hears BookManager; this ' + ADeviceWord + '''s addresses: ' +
          LinkLocalAddresses + '; announcing to 255.255.255.255 and ' + string.Join(' ', LinkBroadcastTargets))
      else
      begin
        // the address typed, and where Bonjour finds it (zip 434)
        if AManagerHost = '' then
          Said := 'finds BookManager by Bonjour'
        else
          Said := 'asks BookManager at "' + AManagerHost + '" and where Bonjour finds it';
        DebugLog('link: the streaming finder ' + Said + '; this ' + ADeviceWord + '''s addresses: ' +
          LinkLocalAddresses + '; announcing to the BookManagers heard only (no broadcast here)');
      end;
      FinderChange(nil);
    end;
    Result := True;
  except
    on E: Exception do
    begin
      DebugLog('link: not started - ' + E.ClassName + ': ' + E.Message);
      FreeAndNil(FFinder);
      FreeAndNil(FServer);
      FStatus := 'The link could not start: ' + E.Message;
    end;
  end;
end;

procedure TReaderLink.DropPartFiles(const AFolder: string);
var
  F: string;
  N: Integer;
begin
  N := 0;
  try
    if TDirectory.Exists(AFolder) then
      for F in TDirectory.GetFiles(AFolder, '*.part', TSearchOption.soAllDirectories) do
      try
        TFile.Delete(F);
        Inc(N);
      except
        // in use: next time
      end;
  except
    on E: Exception do
      DebugLog('link: .part files not looked through - ' + E.Message);
  end;
  if N > 0 then
    DebugLog(Format('link: %d unfinished book(s) of a cut-off transfer deleted', [N]));
end;

procedure TReaderLink.FinderChange(Sender: TObject);
var
  P: TLinkPeer;
  Hosts: TArray<string>;
  Heard: string;
  Finder: TLinkFinder;
begin
  // a TV's link hears through the TV's finder (zip 392)
  Finder := FFinder;
  if Finder = nil then
    Finder := FStreamFinder;
  if (FServer = nil) or (Finder = nil) then
    Exit;
  Hosts := nil;
  Heard := '';
  for P in Finder.Peers do
    if P.App = LINK_APP_MANAGER then
    begin
      Hosts := Hosts + [P.Host];
      Heard := Heard + P.Name + ' (' + P.Host + ') ';
    end;
  FServer.SetDirect(Hosts);
  if Heard <> FHeard then
  begin
    FHeard := Heard;
    if Heard <> '' then
      DebugLog('link: heard ' + Trim(Heard) + ' - answered directly');
    // the panel names the BookManagers heard and says where the pairing is
    // asked from (zip 560: with "BookManager on pi5" heard - a server with
    // no window - the panel still said "open its Reader tab", and the
    // owner cancelled it after 4 s); only while it waits - not over a
    // code, "Paired with" or "In touch"
    if (FCode = '') and not FActive and ((Pos('Waiting for BookManager', FStatus) = 1) or
      (Pos('On this network: ', FStatus) = 1)) then
    begin
      if Heard <> '' then
        FStatus := 'On this network: ' + Trim(Heard) + '. Choose this ' + FDeviceWord + ' there - ' +
          'BookManager''s Reader tab; a BookManager server with no window: its admin program''s Devices ' +
          'tab, Ask it to pair. The code to type there is then shown here.'
      else
        FStatus := 'Waiting for BookManager on your computer (on the same Wi-Fi): open its Reader ' +
          'tab and choose this ' + FDeviceWord + ' there.';
      DoRefresh;
    end;
  end;
end;

procedure TReaderLink.Refuse;
begin
  // BookManager is told, the link stays
  if FServer <> nil then
    FServer.RefusePair;
  DebugLog('link: pairing refused here');
  FCode := '';
  FStatus := 'Refused. Waiting for BookManager...';
end;

procedure TReaderLink.ServerUploadProgress(const AName, ABatch: string; ADone, ATotal: Int64);
var
  Of_: string;
begin
  if FServer = nil then
    Exit;
  Of_ := '';
  if Pos('/', ABatch) > 1 then
    Of_ := Format(', book %s of %s', [Copy(ABatch, 1, Pos('/', ABatch) - 1),
      Copy(ABatch, Pos('/', ABatch) + 1, MaxInt)]);
  if ATotal > 0 then
    FProgress := Format('Receiving "%s"%s - %d %% (%.0f of %.0f MB)', [ChangeFileExt(AName, ''), Of_,
      Round(ADone * 100 / ATotal), ADone / 1E6, ATotal / 1E6])
  else
    FProgress := Format('Receiving "%s"%s', [ChangeFileExt(AName, ''), Of_]);
  DoRefresh;
end;

procedure TReaderLink.ServerPairCode(const AClient, ACode: string);
begin
  // the link ended meanwhile (Done / Cancel): nothing to show
  if FServer = nil then
    Exit;
  DebugLog('link: ' + AClient + ' asks to pair - the code shown');
  FCode := ACode;
  FCodeFor := AClient;
  DoShow;
end;

procedure TReaderLink.ServerPaired(const AClient, AName, AToken: string);
begin
  if FServer = nil then
    Exit;
  if Assigned(FOnTokens) then
    FOnTokens(FServer.TokensText);
  DebugLog(Format('link: paired with %s (kept under %s)', [AName, AClient]));
  FCode := '';
  FActive := True;
  FStatus := 'Paired with ' + AName + ': drop books on its Reader tab, or Send all new. They ' +
    'come into the library as they arrive.';
  // a TV: the BookManager's books streamed from now on (the form's)
  if Assigned(FOnPaired) then
    FOnPaired(AClient, AName);
  DoShow;
end;

procedure TReaderLink.ServerPairEnded(const AClient, AWhy: string);
begin
  if FServer = nil then
    Exit;
  DebugLog('link: pairing with ' + AClient + ' ended - ' + AWhy);
  FCode := '';
  FStatus := Format('The code for %s no longer works (%s). Press Pair... in BookManager to try again.',
    [AClient, AWhy]);
  DoRefresh;
end;

procedure TReaderLink.ServerRequest(const AText: string);
begin
  DebugLog('link: ' + AText);
end;

procedure TReaderLink.ServerClient(const AId, AName, AAddress: string);
begin
  // the first call of a paired BookManager: in touch (not after the link
  // ended - a call that came just before Done). Its token was good: a
  // call of anybody on the network - /info needs none - no longer says
  // so (zip 660)
  if (FServer <> nil) and (FCode = '') and (Pos('Paired with', FStatus) <> 1) and
    (Pos('In touch', FStatus) <> 1) then
  begin
    FStatus := 'In touch with BookManager (' + AAddress + '): drop books on its Reader tab, or Send all new.';
    FActive := True;
    DoRefresh;
  end;
end;

procedure TReaderLink.ServerReceived(const AKind, AFileName: string);
begin
  DebugLog(Format('link: received %s %s (%d bytes)', [AKind, AFileName, TFile.GetSize(AFileName)]));
  Inc(FReceived);
  FActive := True;
  FLast := ChangeFileExt(ExtractFileName(AFileName), '');
  FProgress := '';
  // the library shows it now, behind the panel (the form's)
  if Assigned(FOnReceived) then
    FOnReceived(AFileName);
  if FServer <> nil then
    DoShow;
end;

end.
