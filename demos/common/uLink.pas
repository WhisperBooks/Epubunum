(* @abstract(The link between EpubBuilder and the programs that talk to it -
  BookManager (sends books and audio, receives the books made, shows the
  progress and the log) and EpubReader (copies the books made).)

  Owner, 2026-11-20: "Builder should be connectable to by Reader so Reader
  can get local copies of Transcribed epubs", a BookManager drop target
  ("drag a book to it and builder sticks it in books, drag audio -> audio,
  drag folder - send right bits to right locations"), "space-aware ... so
  we don't fill up the users build drive", and TSteamAPI's remote logger
  was "hard to connect to" - so nothing is typed:

  @unorderedList(
    @item(@bold(Found by itself): a builder says where it is every two
      seconds (UDP broadcast, port LINK_DISCOVERY_PORT, a line of JSON);
      @link(TLinkFinder) lists the builders heard. iOS hears no broadcast
      without Apple's multicast entitlement: there an address is typed and
      asked for /info instead (@link(TLinkFinder.Watch), zip 409).)
    @item(@bold(HTTP) (Indy - works on Linux and in Steam's runtime): the
      builder's @link(TLinkServer) on LINK_HTTP_PORT or the next free
      port; @link(TLinkClient) calls it.)
    @item(@bold(Paired once): a program asks (/pair), the builder shows a
      6-digit code, the program sends it back (/pair/confirm) and gets a
      token, kept on both sides. Every other call but /info needs it
      (header X-Link-Token).)
    @item(@bold(Space): an upload is checked first (/upload/check) and again
      when it starts: it never leaves less than LINK_RESERVE free on the
      drive it goes to.))

  Calls (JSON unless a file):
  @unorderedList(
    @item(GET /info - who it is (no token needed);)
    @item(POST /pair?client=NAME&id=ID, POST /pair/confirm?client=NAME&id=ID&code=N;)
    @item(POST /pair/ticket?client=NAME&ticket=T - pairing without the
      code, for two installations of one account of the link site
      (uLinkSite): the token at once, when @link(TLinkServer.TicketCheck)
      says the ticket is good; 404 when the builder takes none
      (@link(TLinkServer.TakesTickets));)
    @item(GET /space - the books and audio folders and their free space;)
    @item(GET /books - the books made (the output folders);)
    @item(GET /book?path=P&offset=N - one of them, from byte N; with
      &length=L only L bytes from N (zip 391: a TV reads a streamed book
      by blocks; at most LINK_RANGE_MAX);)
    @item(GET /slice?path=P&offset=N&length=L[&type=T][&token=K] - bytes N
      to N + L of a book as a file of its own (the audio stored inside an
      EPUB) and its HTTP Range requests answered (206): a player streams
      it. The token may be in the query: a player sets no headers (zip
      391);)
    @item(POST /upload/check and POST /upload - a file into Books, Audio
      or Covers (headers X-Link-Kind book / audio / cover, X-Link-Name,
      X-Link-Dir,
      X-Link-Size); written as .part, put in place when whole;)
    @item(GET /status - the progress (what the builder last set);)
    @item(GET /log?from=N - the log lines from N on.)) *)
unit uLink;

interface

uses
  System.SysUtils, System.Classes, System.SyncObjs, System.JSON, System.Generics.Collections, IdGlobal,
  IdContext, IdCustomHTTPServer, IdHTTPServer, IdHeaderList, IdUDPServer, IdUDPClient, IdSocketHandle,
  IdHTTP, IdComponent;

const
  { The builders say where they are on this UDP port. }
  LINK_DISCOVERY_PORT = 47820;
  { The builder's HTTP port (or one of the next nine, when taken). }
  LINK_HTTP_PORT = 47821;
  { The link's version (in /info and the announcements). 2 since zip 690:
    /info proves a pairing (notes/Link-protocol.md 12a) - a reader of link
    2 sends nothing to a server of link 1. }
  LINK_VERSION = 2;
  { Space an upload never takes: building needs room too (2 GiB). }
  LINK_RESERVE = Int64(2) * 1024 * 1024 * 1024;
  { A builder not heard for this long (s) leaves the finder's list. }
  LINK_GONE_SECONDS = 10;
  { A pairing code works this long (minutes). }
  LINK_PAIR_MINUTES = 5;
  { Wrong codes that end a pairing code. }
  LINK_PAIR_TRIES = 5;
  { After a code ended by wrong codes no new one is offered for this long
    (s), doubled each time it happens again, up to LINK_PAIR_WAIT_MAX. }
  LINK_PAIR_WAIT = 30;
  { The longest such wait (s). }
  LINK_PAIR_WAIT_MAX = 3600;
  { OnClient tells of each paired program at most this often (ms). }
  LINK_CLIENT_EVERY_MS = 5000;
  { The app name EpubBuilder announces (TLinkPeer.App). }
  LINK_APP_BUILDER = 'EpubBuilder';
  { The app name EpubReader announces on a phone, to be sent books
    (zip 354: BookManager's Send to phone; only books, into the reader's
    own Books folder). }
  LINK_APP_READER = 'EpubReader';
  { The app name BookManager says itself under (zip 357: a TLinkBeacon, so
    a phone that links can answer it directly - port 0, no server). }
  LINK_APP_MANAGER = 'BookManager';
  { Space an upload to a phone never takes (500 MiB): the phone needs room
    for itself. }
  LINK_RESERVE_PHONE = Int64(500) * 1024 * 1024;
  { How long a call waits for the connection, ms (a builder on a
    computer answers at once). }
  LINK_CONNECT_MS = 5000;
  { ... to a phone (zip 356): the owner's Pixel took 45 - 60 s to take a
    first connection from the computer (its Wi-Fi or the router drop the
    first tries; TCP tries again after 1, 3, 7, 15 s ...). }
  LINK_CONNECT_PHONE_MS = 30000;
  { The buffers of a transfer, bytes (zip 369: 1 MiB - Indy's default 32 KiB
    and the phone's 32-KiB writes held a phone to ~10 - 15 MB/s on Wi-Fi). }
  LINK_BUFFER = 1024 * 1024;
  { Tickets refused in a minute before no more are looked at for the
    rest of it (each one looked at is a call to the link site). }
  LINK_TICKET_TRIES = 5;
  { The most bytes one /book call with a length gives (zip 391: a
    streamed book's blocks). }
  LINK_RANGE_MAX = 16 * 1024 * 1024;
  { Tickets refused in a minute, whoever sent them, before none is looked
    at (zip 659): LINK_TICKET_TRIES is what ONE address has. }
  LINK_TICKET_TRIES_ALL = 30;
  { The list of /books is made again when it is this old, ms (zip 659: it
    was made - every folder walked - for every call). }
  LINK_BOOKS_MS = 15000;
  { Sub folders of a library folder are followed this deep. }
  LINK_BOOKS_DEPTH = 32;
  { While a pairing code is still good, OnPairCode is told of it again at
    most this often, ms (zip 659: every /pair of anybody told it). }
  LINK_PAIR_SHOW_MS = 10000;
  { The most bytes kept of the body of a call that is no upload (zip 659:
    Indy kept all of it in memory - no call but /upload needs a body). }
  LINK_BODY_MAX = 64 * 1024;
  { The connections taken at a time. }
  LINK_CONNECTIONS = 100;
  { How long a caller may take to send the next part of its call, ms. }
  LINK_READ_MS = 120000;
  { OnRequest lines waiting for the main thread before more are dropped
    (zip 659: calls that need no token filled its queue). }
  LINK_QUEUE_MOST = 200;
  { The most bytes a client takes of a JSON answer (zip 660: a list of
    many thousand books is a few megabytes). }
  LINK_ANSWER_MAX = 32 * 1024 * 1024;
  { ... of /info, asked of any address heard or typed. }
  LINK_INFO_MAX = 64 * 1024;
  { The link that first proves a pairing (zip 690, Link-protocol 12a): a
    server below it is sent nothing (12d). }
  LINK_PROOF_VERSION = 2;
  { The first link in which a server and its libraries are two things
    (notes/Link-libraries.md, zip 854): what the reader wants of a server
    it streams from. The programs' own servers here (the reader's link
    panel, EpubBuilder) still say LINK_VERSION. }
  LINK_LIBRARIES_VERSION = 3;
  { What Prove says of a server that holds no pairing with the caller -
    LinkSessionFor raises "not paired - ..." for it (zip 698): the caller
    forgets the pairing and pairs again, as after link 1's 401. In the
    interface since zip 828: the reader's proofs (uReaderStreams) forget a
    pairing on it too. }
  LINK_WHY_NO_PAIRING = 'holds no pairing with this program';
  { How long a link 2 session lasts unused, s (zip 692, Link-protocol 12b):
    each call that uses it gives it this long again. }
  LINK_SESSION_LASTS = 600;
  { The sessions IN USE a server keeps per caller (the newest). }
  LINK_SESSIONS_PER_CLIENT = 4;
  { The sessions no call has used yet that a server keeps per caller
    (zip 745): counted apart - /info is anybody's to ask, and with one
    count for both a stranger's /info pushed out the session a reader was
    using (notes/book-server.md 4.25). }
  LINK_SESSIONS_PENDING = 4;
  { The nonces a session takes: then it is gone (the caller proves itself
    again) - a server's memory is not filled by one caller. }
  LINK_SESSION_NONCES_MAX = 100000;

type
  { A builder heard (TLinkFinder). }
  TLinkPeer = record
    { The builder's own id (it stays when its address changes). }
    Id: string;
    { LINK_APP_BUILDER or LINK_APP_READER ('' from an old builder:
      a builder). }
    App: string;
    { The machine's name. }
    Name: string;
    { The name its owner gave it to be shown by ("Bedroom server"; zip
      650 - announcements' and /info's "nick"; '' = none: Name is shown).
      Only shown - nothing finds it by this (LinkPeerShown). }
    Nick: string;
    { Its address. }
    Host: string;
    { Its HTTP port. }
    Port: Integer;
    { When it was last heard. }
    Seen: TDateTime;
    { When it last answered at the address asked (Watch), 0 = never: Seen
      is of an announcement too (zip 840). }
    Answered: TDateTime;
    { Announcements' and /info's "changes" (zip 854, Link-libraries 6):
      another whenever the server's /libraries would answer otherwise.
      Only compared with the last one; '' before link 3. }
    Changes: string;
  end;

  { The builders heard. }
  TLinkPeerArray = array of TLinkPeer;

  { What a server's /info came to when asked to prove a pairing
    (TLinkClient.Prove, zip 690 - Link-protocol 12a). }
  TLinkProof = (
    { It holds the pairing, and proved it at the address called. }
    lkProved,
    { It did not prove it: no proof, a wrong one, another id. }
    lkNotProved,
    { It speaks a link before the one wanted (TLinkClient.NeedLink): nothing
      is sent to it. }
    lkOldLink);

  { The builder shows a pairing code: AClient asked, ACode is the code. }
  TLinkPairCodeEvent = procedure(const AClient, ACode: string) of object;
  { A program was paired: what its token is kept under (AClient - its id
    when it gave one, zip 697; else its name), the name it gave (AName, to
    show) and the token (to keep). }
  TLinkPairedEvent = procedure(const AClient, AName, AToken: string) of object;
  { The code offered to AClient no longer works, without a pairing:
    AWhy (five wrong codes). }
  TLinkPairEndedEvent = procedure(const AClient, AWhy: string) of object;
  { A file was received: 'book' or 'audio', and where it is now. }
  TLinkReceivedEvent = procedure(const AKind, AFileName: string) of object;
  { Asks whether ATicket, handed over by a program that wants to pair
    without the code, is good (the link site says - uLinkSite's
    TLinkSite.Check). Called in one of the server's threads; it may take
    as long as the site does.
    @param(AClient what the site calls the program, when it is good)
    @param(AClientId its install id, as the site names it (zip 695: the
      pairing is kept under it - book-server.md 4.1))
    @param(ASecret the ticket's secret ('' = a site of before; zip 695 -
      Link-protocol 12c))
    @param(AWhy why not, when it is not)
    @returns(True when the program may be paired) }
  TLinkTicketCheck = reference to function(const ATicket: string; out AClient, AClientId, ASecret,
    AWhy: string): Boolean;
  { A call came: what and from where (for the debug log). }
  TLinkRequestEvent = procedure(const AText: string) of object;
  { A paired program called (OnClient, zip 424): AId is its token's line's
    value (BookManager keeps the program's id there), AName the name it
    gave (X-Link-Client; '' when none - a player's /slice), AAddress where
    the call came from. }
  TLinkClientEvent = procedure(const AId, AName, AAddress: string) of object;
  { An offered book was taken - or refused (OnTaken, zip 441): AId is the
    taker's token's line's value (BookManager: the reader's id), APath the
    book, AError why it was not taken ('' = taken, whole). }
  TLinkTakenEvent = procedure(const AId, APath, AError: string) of object;
  { An upload's progress: the file's name, its place in the sender's batch
    ('2/3'; '' = not said), bytes done of ATotal. }
  TLinkUploadProgressEvent = procedure(const AName, ABatch: string; ADone, ATotal: Int64) of object;

  { A link 2 session a server gave (zip 692, Link-protocol 12b): whose,
    when last used, the nonces used with it. }
  TLinkSession = class
  public
    { The caller's id (lower case). }
    Client: string;
    { When it was last used (TThread.GetTickCount64). }
    Tick: UInt64;
    { The nonces used with it. }
    Nonces: TDictionary<string, Byte>;
    { A call with a good proof has used it (zip 745): until then it is
      one of LINK_SESSIONS_PENDING, and gives way to no session in use. }
    Proved: Boolean;
    { An empty one. }
    constructor Create;
    { Frees the nonces. }
    destructor Destroy; override;
  end;

  { The builder's side: says where it is, answers the calls. Its events
    come on the main thread. }
  TLinkServer = class
  private
    { The HTTP server. }
    FHttp: TIdHTTPServer;
    { Says where the builder is every two seconds. }
    FAnnouncer: TThread;
    { Guards the fields below (the server's threads read them). }
    FLock: TCriticalSection;
    { The builder's id (kept in its settings by the caller). }
    FId: string;
    { LINK_APP_BUILDER or LINK_APP_READER. }
    FApp: string;
    { Backing field of Reserve. }
    FReserve: Int64;
    { The machine's name. }
    FName: string;
    { The HTTP port in use (0 = not started). }
    FPort: Integer;
    { The books folder. }
    FBooks: string;
    { The audio folder. }
    FAudio: string;
    { The covers folder (pictures named as a book: its cover). }
    FCovers: string;
    { The folders the books made are in. }
    FOutputs: TArray<string>;
    { The progress, as JSON. }
    FStatus: string;
    { The last log lines. }
    FLog: TStringList;
    { The number of the first line in FLog. }
    FLogBase: Integer;
    { The paired programs: token=id (token=name: a program that gave no
      id when it paired - zip 697). }
    FTokens: TStringList;
    { The pairing code offered now ('' = none). }
    FPairCode: string;
    { The program it was offered to. }
    FPairClient: string;
    { Its id when it gave one (zip 697; '' = none): its token is kept
      under it. }
    FPairClientId: string;
    { Until when the code is good. }
    FPairUntil: TDateTime;
    { Wrong codes sent for FPairCode. }
    FPairWrong: Integer;
    { Codes ended by wrong codes since the last pairing that worked. }
    FPairBurnt: Integer;
    { No new code is offered before this (0 = no wait). }
    FPairBlockedUntil: TDateTime;
    { The last code was refused on the builder (RefusePair): its program is
      told so. }
    FPairRefused: Boolean;
    { Backing field of TicketCheck. }
    FTicketCheck: TLinkTicketCheck;
    { Backing field of TakesTickets (under FLock). }
    FTakesTickets: Boolean;
    { Backing field of Nick (under FLock). }
    FNick: string;
    { Tickets sent to the site since FTicketSince that were refused, or
      are not answered yet (zip 746: counted before the site is asked,
      taken back for a good one). }
    FTicketWrong: Integer;
    { When the minute FTicketWrong counts in began. }
    FTicketSince: TDateTime;
    { Backing field of OnPairEnded. }
    FOnPairEnded: TLinkPairEndedEvent;
    { Backing field of OnPairCode. }
    FOnPairCode: TLinkPairCodeEvent;
    { Backing field of OnPaired. }
    FOnPaired: TLinkPairedEvent;
    { Backing field of OnReceived. }
    FOnReceived: TLinkReceivedEvent;
    { Backing field of OnRequest. }
    FOnRequest: TLinkRequestEvent;
    { Backing field of Announcing. }
    FAnnouncing: Boolean;
    { Backing field of OnUploadProgress. }
    FOnUploadProgress: TLinkUploadProgressEvent;
    { Backing field of OnBye. }
    FOnBye: TLinkRequestEvent;
    { Addresses the announcement also goes to directly (SetDirect; under
      FLock). }
    FDirect: TArray<string>;
    { Backing field of Broadcasting. }
    FBroadcasting: Boolean;
    { Backing field of OnClient. }
    FOnClient: TLinkClientEvent;
    { When OnClient was last queued for each token (ms; under FLock). }
    FClientTicks: TDictionary<string, UInt64>;
    { The books offered (zip 441): id=path a line, the id a paired
      program's (its token's line's value) - /books tells it of them, it
      may read them with /book wherever they are (under FLock). }
    FOffers: TStringList;
    { Backing field of OnTaken. }
    FOnTaken: TLinkTakenEvent;
    { The "books" array of /books as text, as last made ('' = none yet;
      under FLock; zip 659). }
    FBooksText: string;
    { When it was made (TThread.GetTickCount64; under FLock). }
    FBooksTick: UInt64;
    { Counts SetFolders: a walk begun before one is not kept (under
      FLock). }
    FBooksGeneration: Integer;
    { One walk through the folders at a time. }
    FBooksScan: TCriticalSection;
    { When OnPairCode was last told of the code offered (ms; under
      FLock). }
    FPairShownTick: UInt64;
    { The same count as FTicketWrong, by the address the tickets came
      from (under FLock). }
    FTicketFrom: TDictionary<string, Integer>;
    { The link 2 sessions given, by session (under FLock; zip 692). }
    FSessions: TObjectDictionary<string, TLinkSession>;
    { TakesTickets' getter. }
    function GetTakesTickets: Boolean;
    { Nick's getter. }
    function GetNick: string;
    { Nick's setter. }
    procedure SetNick(const AValue: string);
    { TakesTickets' setter. }
    procedure SetTakesTickets(AValue: Boolean);
    { Answers a call. }
    procedure CommandGet(AContext: TIdContext; ARequestInfo: TIdHTTPRequestInfo;
      AResponseInfo: TIdHTTPResponseInfo);
    { An upload's body goes straight into its .part file. }
    procedure CreatePostStream(AContext: TIdContext; AHeaders: TIdHeaderList; var VPostStream: TStream);
    { A connection came: its buffers LINK_BUFFER. }
    procedure Connected(AContext: TIdContext);
    { The token sent is a paired program's. }
    function TokenOk(const AToken: string): Boolean;
    { Checks an upload's headers: the file it goes to ('' and AWhy when it
      may not), its folder and size.
      @param(AToken  the caller's token - X-Link-Token, or the pairing's
        a link 2 session stands for (zip 692)) }
    function UploadTarget(AHeaders: TIdHeaderList; const AToken: string; out AFolder: string;
      out ASize: Int64; out AWhy: string): string;
    { The JSON of /books: the books made, and those offered to the caller
      (AToken's; "offers", zip 441). }
    function BooksJson(const AToken: string): string;
    { The file APath may be sent to the holder of AToken: an EPUB in an
      output folder, or one offered to it (zip 441). Not one whose name,
      or a folder's on the way down from the output folder, begins with a
      dot; not a file that is itself a link (macOS, Linux); not a path
      with a #0 in it (zip 744).
      @param(APath  the path as the caller sent it)
      @param(AToken  the caller's token)
      @param(AFull  the path that was looked at, whole - THE ONE TO OPEN,
        never APath: ExpandFileName takes ".." out as text, the system
        follows a linked folder first and goes up from where it leads
        (zip 744); '' when the answer is False)
      @returns(whether it may be sent) }
    function MayGet(const APath, AToken: string; out AFull: string): Boolean;
    { The announcement (a line of JSON). }
    function Announcement: string;
    { The value of AToken's line (BookManager: the program's id) when it
      is a paired program's and OnClient was not told of it in the last
      LINK_CLIENT_EVERY_MS; else ''. Any thread. }
    function ClientToTell(const AToken: string): string;
    { The "books" array of /books, as JSON text: every .epub of the
      output folders and their sub folders - made again when it is older
      than LINK_BOOKS_MS, a folder or a file that cannot be read left out
      (zip 659). Any thread; one walk at a time. }
    function BooksText: string;
    { The token of the program whose id is AClient (the last pairing's:
      token=id lines, as /pair/confirm and /pair/ticket keep them; zip 690
      - /info's proof); '' when none. Any thread. }
    function TokenOfClient(const AClient: string): string;
    { A new link 2 session for AClient (zip 692): kept, and every one
      unused for LINK_SESSION_LASTS forgotten. It is one no call has used
      yet: the oldest of AClient's such beyond LINK_SESSIONS_PENDING go -
      never one in use (zip 745). Any thread.
      @returns(the session - a nonce) }
    function NewSession(const AClient: string): string;
    { The pairing's token a link 2 session stands for, when ASession is
      AClient's and still lasts. ONLY LOOKED AT (zip 745): the session
      is not given its time again and no nonce is taken - that is
      SessionUse's, after the call's proof was good. Any thread.
      @param(AErr  why not: "session gone", "not paired")
      @returns(the token; '' = not) }
    function SessionToken(const ASession, AClient: string; out AErr: string): string;
    { A call with a good proof uses the session ASession of AClient (zip
      745), all under one lock: ANonce is looked for AND kept ('' = none
      - a /slice), the session lasts LINK_SESSION_LASTS again and counts
      as in use - the oldest of AClient's in use beyond
      LINK_SESSIONS_PER_CLIENT go, never this one. Before, the nonce was
      looked for under one lock and kept under another (two copies of a
      call sent at once both passed), and the session was given its time
      again before the proof was checked. Any thread.
      @param(AErr  why not: "session gone", "used again")
      @returns(False when the call is refused) }
    function SessionUse(const ASession, AClient, ANonce: string; out AErr: string): Boolean;
    { The token a call's link 2 proof stands for (zip 692, Link-protocol
      12b): X-Link-Id / -Session / -Nonce / -Proof over the method and the
      target as sent, or a /slice's id / session / proof in its address.
      '' when the call carries none, or AErr why it is refused. }
    function CallToken(ARequestInfo: TIdHTTPRequestInfo; out AErr: string): string;
    { An upload's headers' link 2 session looked at before its body comes
      (no proof yet - the call's own is checked when it has come): the
      token it stands for, '' when none. }
    function HeaderSessionToken(AHeaders: TIdHeaderList): string;
  public
    { Not started yet (Start).
      @param(AApp  LINK_APP_BUILDER or LINK_APP_READER)
      @param(AName  the machine's name)
      @param(AId  the builder's id, kept between runs) }
    constructor Create(const AApp, AName, AId: string);
    { Stops and frees. }
    destructor Destroy; override;
    { Listens (LINK_HTTP_PORT or the next free one) and says where it is.
      @returns(what was done, for the log) }
    function Start: string;
    { Stops listening and saying. }
    procedure Stop;
    { The announcement also goes straight to these addresses (a phone: the
      BookManagers it hears) - a unicast packet makes the computer learn
      the phone's address, so its first connection is not lost (zip 357;
      the owner's Pixel took 45 - 60 s to take one otherwise). }
    procedure SetDirect(const AHosts: TArray<string>);
    { The addresses of SetDirect (any thread). }
    function Direct: TArray<string>;
    { The folders: books, audio, covers and those the books made are in. }
    procedure SetFolders(const ABooks, AAudio, ACovers: string; const AOutputs: TArray<string>);
    { The progress, as JSON (sent by /status). }
    procedure SetStatus(const AJson: string);
    { A log line (sent by /log). }
    procedure AddLog(const ALine: string);
    { The paired programs, token=id a line (token=name: one from before
      zip 697; from the settings). }
    procedure SetTokens(const AText: string);
    { The paired programs, token=id a line (token=name: one from before
      zip 697; to keep). }
    function TokensText: string;
    { The code offered is refused (the builder's Refuse connection): the
      program asking is told so; it may ask again. }
    procedure RefusePair;
    { The books offered: id=path a line (the id as the tokens' lines have
      it - BookManager: a reader's). A paired program sees its own in
      /books ("offers": path, name, size), reads them with /book and says
      POST /taken?path=P[&error=E]: the line goes, OnTaken comes (zip 441:
      BookManager's Send to a reader that only streams - an iPad, a TV -
      whose own link is off). Any thread. }
    procedure SetOffers(const AText: string);
    { The HTTP port in use (0 = not listening). }
    property Port: Integer read FPort;
    { Space an upload never takes, bytes (LINK_RESERVE at first; a phone:
      LINK_RESERVE_PHONE). Set before Start. }
    property Reserve: Int64 read FReserve write FReserve;
    { Says whether a ticket is good (/pair/ticket). Not set: the builder
      takes no tickets, and pairing is by the code only. Set it before
      Start (it is not changed while the server runs: TakesTickets is). }
    property TicketCheck: TLinkTicketCheck read FTicketCheck write FTicketCheck;
    { Tickets are taken now (False at first): the builder is in an account
      of the link site. /info says so; /pair/ticket answers 404 while it
      is False. May be changed at any time, from any thread. }
    property TakesTickets: Boolean read GetTakesTickets write SetTakesTickets;
    { The name to be SHOWN by (zip 650; "Bedroom server"): announced and in
      /info as "nick" when not ''; the name and the id stay what programs
      know it by. May be changed at any time, from any thread - the next
      announcement carries it. }
    property Nick: string read GetNick write SetNick;
    { A program asks to pair: show the code. }
    property OnPairCode: TLinkPairCodeEvent read FOnPairCode write FOnPairCode;
    { A program was paired: keep the tokens (TokensText). }
    property OnPaired: TLinkPairedEvent read FOnPaired write FOnPaired;
    { The code offered stopped working without a pairing (five wrong
      codes): take the code away. }
    property OnPairEnded: TLinkPairEndedEvent read FOnPairEnded write FOnPairEnded;
    { A file was received. }
    property OnReceived: TLinkReceivedEvent read FOnReceived write FOnReceived;
    { Every call that comes: 'GET /info from 192.168.1.10' (on the main
      thread; set before Start). }
    property OnRequest: TLinkRequestEvent read FOnRequest write FOnRequest;
    { A paired program called - at most once every LINK_CLIENT_EVERY_MS
      for each (on the main thread; set before Start). BookManager: a
      reader streaming its books is here (zip 424). }
    property OnClient: TLinkClientEvent read FOnClient write FOnClient;
    { An offered book was taken or refused (POST /taken; on the main
      thread; set before Start). }
    property OnTaken: TLinkTakenEvent read FOnTaken write FOnTaken;
    { Says where it is every two seconds (True at first). A phone sets it
      False while the app is not in front: Android takes the network away
      then (the announcement fails with Socket Error # 1), and the phone
      shows as not heard. Read by the announcer's thread. }
    property Announcing: Boolean read FAnnouncing write FAnnouncing;
    { The announcement is broadcast as well as sent to the SetDirect
      addresses (True at first). An iPhone / iPad sets it False before
      Start (zip 409): without Apple's multicast entitlement iOS refuses
      every broadcast, and only the unicast copies to a typed BookManager
      can arrive. }
    property Broadcasting: Boolean read FBroadcasting write FBroadcasting;
    { An upload's progress, at most twice a second and at its end (on the
      main thread; set before Start). }
    property OnUploadProgress: TLinkUploadProgressEvent read FOnUploadProgress write FOnUploadProgress;
    { A paired program says it is closing (POST /bye): its name (on the
      main thread; zip 371 - the phone's link panel closes when
      BookManager does). }
    property OnBye: TLinkRequestEvent read FOnBye write FOnBye;
  end;

  { Says that a program with no server is here (BookManager: its name and
    id, port 0), every two seconds, so a phone that links can answer it
    directly (TLinkServer.SetDirect). }
  TLinkBeacon = class(TThread)
  private
    { The announcement. }
    FText: string;
  protected
    { Broadcasts until terminated. }
    procedure Execute; override;
  public
    { Starts at once.
      @param(AApp  LINK_APP_MANAGER)
      @param(AName  the machine's name)
      @param(AId  the program's id, kept between runs) }
    constructor Create(const AApp, AName, AId: string);
  end;

  { Lists the builders heard on the network (their announcements). Its
    event comes on the main thread. }
  TLinkFinder = class
  private
    { Hears the announcements. }
    FUdp: TIdUDPServer;
    { Guards FPeers. }
    FLock: TCriticalSection;
    { The builders heard. }
    FPeers: TLinkPeerArray;
    { Backing field of OnChange. }
    FOnChange: TNotifyEvent;
    { Backing field of State. }
    FState: string;
    { Backing field of OnFirstHeard. }
    FOnFirstHeard: TLinkRequestEvent;
    { Backing field of OnBye. }
    FOnBye: TLinkRequestEvent;
    { Asks the watched addresses (Watch) for /info; nil = none. }
    FWatcher: TThread;
    { What the watcher found last (under FLock; WatchNote). }
    FWatchNote: string;
    { Backing field of IgnoreAnnouncements. }
    FIgnoreAnnouncements: Boolean;
    { Watched addresses that could not be reached, and how many times
      running (under FLock; Reached). }
    FSilent: TDictionary<string, Integer>;
    { The watcher asked an address (any thread; zip 842). One that cannot
      be reached WATCH_SILENT times running is gone at once, and its
      announcements are not believed until it answers: a Fire TV went on
      getting them for 34 - 41 s after the PicoPanel was unplugged.
      @param(AHost  the address, as Watch was given it, without the port)
      @param(AYes  somebody is there - it answered, or refused the port) }
    procedure Reached(const AHost: string; AYes: Boolean);
    { An announcement came. }
    procedure UdpRead(AThread: TIdUDPListenerThread; const AData: TIdBytes; ABinding: TIdSocketHandle);
    { A program is here (an announcement, or a watched address answering):
      into the list, its events queued (any thread).
      @param(APeer  the program)
      @param(AHow  how it was heard, for OnFirstHeard (zip 429): 'an
        announcement from 192.168.1.63', 'answered at the address asked') }
    procedure Heard(const APeer: TLinkPeer; const AHow: string);
    { The watcher's finding (any thread): kept, OnChange when it is new. }
    procedure SetWatchNote(const ANote: string);
    { The discovery socket, made and not bound yet: shared on macOS / iOS
      too (zip 738) - SO_REUSEPORT, which BSD asks of EVERY program on the
      port (SO_REUSEADDR, ReuseSocket's, is enough on Windows and Linux).
      TIdUDPServer.OnBeforeBind's handler (the server's event, not the
      binding's - zip 739), called after the socket is made and before it
      is bound.
      @param(AHandle  the binding) }
    procedure SharePort(AHandle: TIdSocketHandle);
  public
    { Listens at once. }
    constructor Create;
    { Stops and frees. }
    destructor Destroy; override;
    { The builders heard in the last LINK_GONE_SECONDS. }
    function Peers: TLinkPeerArray;
    { Asks these addresses for /info every two seconds and takes a
      BookManager that answers as heard (zip 409: an iPhone / iPad hears no
      broadcast without Apple's multicast entitlement, so the user types
      BookManager's address). An address is 'host' (ports LINK_HTTP_PORT
      to LINK_HTTP_PORT + 9 tried, the one found first next time) or
      'host:port'. An empty list stops asking. One that stops answering
      goes from Peers after LINK_GONE_SECONDS, as a silent one does. Call
      on the main thread (it may wait a few seconds for the call running). }
    procedure Watch(const AHosts: TArray<string>);
    { Stops hearing announcements (False) or hears them again (True; the
      first state, Create's): a reader reading along with its network
      paused (zip 772 - the owner 2026-12-11 19:12: "No Wifi while Reading
      from Reader itself"). State says which. Call on the main thread.
      @param(AOn  hear them) }
    procedure SetListening(AOn: Boolean);
    { What the watcher found last, for the panel and the log ('' = not
      watching): 'BookManager "BookManager on PC" answers at 192.168.1.91:
      47822', '192.168.1.91 does not answer (...)'. Any thread. }
    function WatchNote: string;
    { A builder came, went or moved (called on the main thread; also call
      Peers now and then: one that stops saying goes quietly). }
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
    { Whether it listens, for the log ('listening on UDP 47820', or why
      not). }
    property State: string read FState;
    { Announcements heard on UDP are dropped - programs are heard only
      through Watch (zip 438: an iPad got BookManager's announcements and
      its "bye" 13 - 40 s late, a BookManager closed long before taken as
      there, a running one's link ended by an old goodbye). Set it before
      the first announcement can matter; any thread may read it. }
    property IgnoreAnnouncements: Boolean read FIgnoreAnnouncements write FIgnoreAnnouncements;
    { The first time a program not in the list is heard: 'BookManager
      "BookManager on PC" (192.168.1.91:47821), first heard - an
      announcement from 192.168.1.91' (on the main thread; for the log -
      zip 364, the ~60 s before BookManager and a phone hear each other;
      zip 429 says how: a reader showed BookManager's books with none
      running). A program gone from the list (LINK_GONE_SECONDS) is told
      again when it is back. }
    property OnFirstHeard: TLinkRequestEvent read FOnFirstHeard write FOnFirstHeard;
    { A program said goodbye (an announcement with "bye": LinkSayBye): its
      app and name, 'BookManager "BookManager on PC"' (on the main thread);
      it leaves the list at once. }
    property OnBye: TLinkRequestEvent read FOnBye write FOnBye;
  end;

  { A download's file as it is written (zip 516; Indy's and the reader's
    web downloads): never sized ahead. Indy and THTTPClient set a
    stream's size to the whole answer's before they read the body; on a
    FAT memory card or USB drive (no sparse files) Android fills that
    size with zeros first - 523 MB took 95 s on the Shield's stick before
    the first byte, the bytes then written again. Writes, reads and seeks
    go to the file; a size that would grow it is ignored (the file grows
    as the bytes come), a smaller one is kept. The bytes written are
    counted and told (zip 529 - one stream for every whole-book fetch;
    uStreamBook's TCountingStream went into it). }
  TLinkGrowStream = class(TStream)
  private
    { The file (not owned). }
    FFile: TStream;
    { The bytes there: the file's when wrapped + those written since. }
    FCount: Int64;
    { Told FCount after each write (nil: nobody). }
    FOnBytes: TProc<Int64>;
    { Backing field of Limit. }
    FLimit: Int64;
  protected
    { A smaller size: the file's; a bigger one: ignored. }
    procedure SetSize(const NewSize: Int64); override;
  public
    { For AFile.
      @param(AFile  the file - freed by the caller)
      @param(AStart  the bytes in it already (the count's start))
      @param(AOnBytes  told the count after each write (nil: nobody)) }
    constructor Create(AFile: TStream; AStart: Int64 = 0; const AOnBytes: TProc<Int64> = nil);
    { Read from the file. }
    function Read(var Buffer; Count: Longint): Longint; override;
    { Written to the file, counted and told. }
    function Write(const Buffer; Count: Longint): Longint; override;
    { The file's position. }
    function Seek(const Offset: Int64; Origin: TSeekOrigin): Int64; override;
    { The most bytes the file may come to hold (0 = any number; zip 660):
      a write past it raises ELinkError and writes nothing - what the
      other end sends is never trusted to stop where it said. }
    property Limit: Int64 read FLimit write FLimit;
  end;

  { Called with the bytes done and the whole (0 = not known). }
  TLinkProgress = reference to procedure(ADone, ATotal: Int64);

  { The other programs' side: calls a builder. Blocking - use it from a
    thread for files. Raises ELinkError with the builder's message (or
    with what went wrong on the way), ELinkCancelled after Cancel. }
  TLinkClient = class
  private
    { The builder's address. }
    FHost: string;
    { Its port. }
    FPort: Integer;
    { The token from pairing ('' = not paired). }
    FToken: string;
    { This program's name, sent when pairing. }
    FClient: string;
    { The progress callback of the transfer running. }
    FProgress: TLinkProgress;
    { The size of the transfer running. }
    FTotal: Int64;
    { The bytes of a download already there (resumed). }
    FOffset: Int64;
    { The direction FProgress counts (wmRead: a download, wmWrite: an
      upload's body). }
    FWorkMode: TWorkMode;
    { Cancel was called: the call running stops, the next ones do not
      start. }
    FCancel: Boolean;
    { Guards FHttp (Cancel comes from another thread). }
    FLock: TCriticalSection;
    { The HTTP client of the call running (nil = none): Cancel disconnects
      it, which also ends a call stuck on a silent network. }
    FHttp: TIdHTTP;
    { Backing field of Skipped. }
    FSkipped: Boolean;
    { Backing field of ConnectTimeout. }
    FConnectTimeout: Integer;
    { Backing field of Batch. }
    FBatch: string;
    { Backing field of Library_. }
    FLibrary: string;
    { Backing field of NeedLink. }
    FNeedLink: Integer;
    { Backing field of ReadTimeout. }
    FReadTimeout: Integer;
    { Link 2 (UseLink2, zip 692): this program's id ('' = link 1: the
      token is sent). }
    FMyId: string;
    { Link 2: the server's id (the session's key). }
    FPeerId: string;
    { Link 2: the session the last call was signed with. }
    FSessionUsed: string;
    { A new HTTP client with the token (AToken False: none - /info, zip
      690: a token sent there goes to whoever answers; link 2: never - the
      call is signed, Sign). }
    function NewHttp(AToken: Boolean = True): TIdHTTP;
    { Link 2 (zip 692): AHttp's call AMethod ATarget signed - the session
      (LinkSessionFor: kept, or the server asked to prove the pairing) and
      a new nonce. Nothing in link 1.
      @raises(ELinkError when the server does not prove the pairing) }
    procedure Sign(AHttp: TIdHTTP; const AMethod, ATarget: string);
    { Whether E is the server's "session gone" to a link 2 call: then the
      session is forgotten (the next call proves the pairing again). }
    function SessionGone(E: Exception): Boolean;
    { The call running is AHttp's (nil: none now) - for Cancel. }
    procedure Running(AHttp: TIdHTTP);
    { Raises ELinkCancelled when Cancel was called. }
    procedure CheckCancel;
    { Indy's work event: FProgress (and Cancel). }
    procedure Work(ASender: TObject; AWorkMode: TWorkMode; AWorkCount: Int64);
    { Indy's work-begin event: a download's size, as soon as it is known. }
    procedure WorkBegin(ASender: TObject; AWorkMode: TWorkMode; AWorkCountMax: Int64);
    { The exception to raise for E, raised in an HTTP call: the builder's
      message, ELinkCancelled after Cancel, else what went wrong and
      where. }
    function Failure(E: Exception): Exception;
    { GET APath: the answer's JSON (raises with the builder's message).
      @param(ALimit  the most bytes taken of the answer)
      @param(AToken  the token sent (False: none - /info)) }
    function GetJson(const APath: string; ALimit: Int64 = LINK_ANSWER_MAX; AToken: Boolean = True): TJSONObject;
    { POST APath with no body: the answer's JSON. }
    function PostJson(const APath: string): TJSONObject;
  public
    { A client for the builder at AHost:APort.
      @param(AClient  this program's name, e.g. 'BookManager on PC') }
    constructor Create(const AHost: string; APort: Integer; const AClient, AToken: string);
    { Frees. }
    destructor Destroy; override;
    { Stops the call running (from any thread): it raises ELinkCancelled.
      A download's .part file stays (the next try goes on from it). }
    procedure Cancel;
    { /info: the builder's JSON (the caller frees it). No token is sent
      (zip 690). }
    function Info: TJSONObject;
    { Asks the server to prove the pairing (zip 690, Link-protocol 12a):
      /info?client=AMyId&nonce=N, no token sent; its "proof" checked
      against the address and port called (a name is resolved first and
      its IPv4 address called). Blocks: call it in a thread.
      @param(AMyId  this program's id - what the server keeps the token
        under)
      @param(AToken  the pairing's token)
      @param(APeerId  the server's id as heard)
      @param(AWhy  why not, when not proved)
      @returns(what it came to)
      @raises(ELinkError when it does not answer) }
    function Prove(const AMyId, AToken, APeerId: string; out AWhy: string): TLinkProof;
    { Calls with link 2's proofs from now on (zip 692, Link-protocol 12b):
      the token is never sent, each call is signed with a session the
      server gave this program (kept for the program's run, by APeerId).
      @param(AMyId  this program's id)
      @param(APeerId  the server's id) }
    procedure UseLink2(const AMyId, APeerId: string);
    { Says this program is closing (POST /bye; paired only) - a phone's link
      panel closes. }
    procedure Bye;
    { Asks to pair: the builder shows a code.
      @param(AMyId  this program's id (zip 697): the builder keeps the
        token under it - what link 2 proves the pairing by; '' = none
        given, kept under the name) }
    procedure PairAsk(const AMyId: string = '');
    { Sends the code shown: the token (also kept in Token).
      @param(ACode  the code)
      @param(AMyId  this program's id, as given to PairAsk) }
    function PairConfirm(const ACode: string; const AMyId: string = ''): string;
    { Pairs without a code: hands over ATicket, which the link site gave
      this program for that builder (uLinkSite's TLinkSite.Ticket, asked
      with the id of the builder's /info). Link 2 (zip 695, Link-protocol
      12c): with a nonce; the answer carries no token but a proof - the
      token is made here from the ticket's secret, as the builder made it.
      @param(ATicket  the ticket)
      @param(ASecret  the ticket's secret, as the site gave it)
      @param(AMyId  this program's install id at the site)
      @param(APeerId  the builder's id (its /info's))
      @returns(the token, also kept in Token)
      @raises(ELinkError when the builder does not prove it made the same
        token, or answers with a token - it, or the site, needs updating) }
    function PairTicket(const ATicket, ASecret, AMyId, APeerId: string): string;
    { /space (the caller frees it). }
    function Space: TJSONObject;
    { /libraries (link 3; the caller frees it). }
    function Libraries: TJSONObject;
    { /books - of Library_, when it is set (the caller frees it). }
    function Books: TJSONObject;
    { /status (the caller frees it). }
    function Status: TJSONObject;
    { /log from line AFrom (the caller frees it). }
    function Log(AFrom: Integer): TJSONObject;
    { Downloads the book APath (as /books gives it) to AFileName - going on
      from a .part file of an earlier try, when that .part is this book's
      (LinkPartIs: the same path and size) and not longer than it. Zip 660:
      never more than AExpected bytes are written; the answer must begin
      where it was asked to (X-Link-Offset); an .epub taken up again must
      end as an EPUB does (LinkLooksWhole) - else the .part goes and the
      next try begins anew.
      @param(APath  the book's path at the server)
      @param(AFileName  the file it becomes)
      @param(AProgress  told the bytes (nil: nobody))
      @param(AExpected  the book's size as its list gave it (-1 = not
        known: any size, and a .part is gone on from as before))
      @raises(ELinkError when it did not arrive whole) }
    procedure Download(const APath, AFileName: string; const AProgress: TLinkProgress; AExpected: Int64 = -1);
    { An offered book (/books' "offers") taken - AError '' - or refused
      (POST /taken, zip 441).
      @returns(@true when the server knew the offer) }
    function Taken(const APath, AError: string): Boolean;
    { Sends AFileName as AKind ('book' / 'audio' / 'cover') into the folder
      ADir of its kind ('' = the folder itself; '/' between names).
      Checked first (/upload/check): refused there, nothing is sent; the
      same file (name and size) there already is not sent again unless
      AReplace (Skipped says so).
      @returns(where the builder put it, or has it) }
    function Upload(const AKind, AFileName, ADir: string; AReplace: Boolean; const AProgress: TLinkProgress): string;
    { The token from pairing. }
    property Token: string read FToken;
    { The last Upload sent nothing: the builder has that file already. }
    property Skipped: Boolean read FSkipped;
    { How long a call waits for the connection, ms (LINK_CONNECT_MS at
      first; a phone: LINK_CONNECT_PHONE_MS). }
    property ConnectTimeout: Integer read FConnectTimeout write FConnectTimeout;
    { The library whose books are asked for (Books, Download; zip 854,
      Link-libraries 7): its id goes into the call. '' = none named, as
      before link 3 (BookManager's calls to EpubBuilder). }
    property Library_: string read FLibrary write FLibrary;
    { The lowest link a server must speak for Prove (LINK_PROOF_VERSION at
      first; the reader's: LINK_LIBRARIES_VERSION). }
    property NeedLink: Integer read FNeedLink write FNeedLink;
    { The next Upload's place in its batch, '2/3' ('' = not said): the
      phone shows it with its progress. }
    property Batch: string read FBatch write FBatch;
    { How long a call waits for an answer, ms (60000 at first; a goodbye
      on closing: a few seconds). }
    property ReadTimeout: Integer read FReadTimeout write FReadTimeout;
  end;

  { A link call that did not work, with the builder's reason. }
  ELinkError = class(Exception);

  { A link call stopped by TLinkClient.Cancel. }
  ELinkCancelled = class(ELinkError);

{ The free space of the drive AFolder is on, bytes (-1 = not known). }
function LinkFreeSpace(const AFolder: string): Int64;

{ This machine's network's broadcast address, taken as a /24 ('192.168.1.255'
  for 192.168.1.118; '' when not known): the announcements go there as well
  as to 255.255.255.255, which some routers and phones pass unreliably
  (zip 357 - the Pixel was heard after 1.8 s once, 55 s the next time). On
  a larger network the address is an ordinary one and the copy is lost -
  harmless. Found by "connecting" a UDP socket (nothing is sent). }
function LinkNetworkBroadcast: string;

{ This machine's IPv4 address on the network it reaches others through
  ('192.168.1.91'; '' when not known) - the one an iPhone or iPad types to
  find BookManager (zip 409). Found as LinkNetworkBroadcast finds it: a
  computer with virtual adapters has others too (LinkLocalAddresses). }
function LinkPrimaryAddress: string;

{ How a program heard is shown to its user (zip 650): the name its owner
  gave it ("nick"), else its own name.
  @param(APeer  the program heard)
  @returns(the name to show) }
function LinkPeerShown(const APeer: TLinkPeer): string;

{ Says goodbye on the network: an announcement with "bye" (AApp, AName,
  AId, port 0) to 255.255.255.255, LinkBroadcastTargets and AHosts directly
  - a program that hears it drops this one at once (TLinkFinder.OnBye).
  Sent twice; returns at once. }
procedure LinkSayBye(const AApp, AName, AId: string; const AHosts: TArray<string>);

{ This machine's IPv4 addresses, space-separated (for the log: a computer
  with virtual adapters - Hyper-V, WSL, a VPN - may send its broadcasts out
  of one of those). }
function LinkLocalAddresses: string;

{ The broadcast addresses the announcements go to besides 255.255.255.255:
  LinkNetworkBroadcast and each local IPv4 address's x.y.z.255 (a /24
  taken), without loopback and link-local ones. A computer with virtual
  adapters sends 255.255.255.255 out of one of them (the owner's PC:
  BookManager heard its own beacon "from 192.168.239.1", a VMware
  adapter - zip 366); a copy to each network's own address reaches the
  real one too. }
function LinkBroadcastTargets: TArray<string>;

{ 'book', 'audio', 'cover' (a picture) or '' for a file name (by its
  extension). }
function LinkKindOf(const AFileName: string): string;

{ Whether the file AFile, found below the folder ATop, is a book as
  /books lists them and /book serves them (zip 749): an .epub (any
  case), no name on the way from ATop to it that begins with a dot (a
  Mac's "._Title.epub", ".Trash-1000"), and not itself a link
  (LinkIsFileLink). For whoever walks a library folder by itself -
  BookManager's window did, and showed, sent and offered what the server
  refuses.
  @param(ATop  the folder walked ('' = only the file's own name is
    looked at))
  @param(AFile  the file, its whole path)
  @returns(True when it is a book) }
function LinkIsBookFile(const ATop, AFile: string): Boolean;

{ A name a caller gave, safe to keep, show and write to a settings file
  (zip 659): one line - a control character is a blank - of at most 80
  characters.
  @param(AText  what the caller said)
  @returns(the name) }
function LinkTidy(const AText: string): string;

{ HMAC-SHA256 (zip 690, Link-protocol 12): the key and the text as their
  UTF-8 bytes (both ASCII in the link).
  @param(AKey  the key - a token's 32 hex digits)
  @param(AText  what is signed)
  @returns(64 lower-case hex digits) }
function LinkHmac(const AKey, AText: string): string;

{ A nonce (zip 690) - and since zip 748 a pairing's token too: 32
  lower-case hex digits from the system's secure random source
  (/dev/urandom; Windows: BCryptGenRandom - a GUID's before zip 748, as
  still where the system gives none).
  @returns(the nonce) }
function LinkNonce: string;

{ Whether AText is a nonce as LinkNonce makes them (32 hex digits).
  @param(AText  what a caller sent)
  @returns(the answer) }
function LinkIsNonce(const AText: string): Boolean;

{ Whether AText is a program's id as the link uses them (zip 697): a
  UUID - 32 hex digits, with or without its four '-' (no braces).
  @param(AText  the text)
  @returns(the answer) }
function LinkIsId(const AText: string): Boolean;

{ The proof a server of link 2 gives in /info (Link-protocol 12a):
  HMAC(token, "link2 server <server id> <caller id> <nonce> <address>"),
  the ids and the token lower case.
  @param(AToken  the pairing's token)
  @param(AServerId  the server's id)
  @param(AClientId  the caller's id)
  @param(ANonce  the caller's nonce)
  @param(AAddress  the address and port the call came in on as the
    server's socket has it ("192.168.1.20:47821"))
  @returns(the proof) }
function LinkServerProof(const AToken, AServerId, AClientId, ANonce, AAddress: string): string;

{ Whether AText is an address the link may ask (zip 691 - the owner
  2026-12-06 15:04: "I shouldn't be able to type an invalid IP address and
  have it continue"): 'host' or 'host:port' (port 1 - 65535); a host
  written in numbers and dots must be an IPv4 address (four numbers 0 -
  255, not 0.x.x.x, not multicast or broadcast); any other host a name
  (letters, digits and '-' in labels of 1 - 63, at most 253 in all, its
  first label not numbers alone). Every address typed, kept or watched
  goes through it (TLinkFinder.Watch drops the others).
  @param(AText  the address)
  @param(AWhy  why not, for the user and the log)
  @returns(the answer) }
function LinkAddressOk(const AText: string; out AWhy: string): Boolean;

{ A pairing's token made from a ticket's secret (zip 695, Link-protocol
  12c): the first 32 hex digits of HMAC(secret, "link2 token " + server id
  + " " + client id), the ids lower case - both ends make it, it is never
  sent.
  @param(ASecret  the ticket's secret)
  @param(AServerId  the server's id)
  @param(AClientId  the client's install id)
  @returns(the token) }
function LinkTicketToken(const ASecret, AServerId, AClientId: string): string;

{ What a server answers a link 2 /pair/ticket with: HMAC(K, "link2 paired
  " + nonce) - it made the same token.
  @param(AToken  K)
  @param(ANonce  the client's nonce)
  @returns(the proof) }
function LinkPairedProof(const AToken, ANonce: string): string;

{ A call's target as both ends sign it (zip 692, Link-protocol 12b): the
  path and query with each %XX made its byte (UTF-8); '+' left as it is.
  @param(AText  the path and query as sent)
  @returns(the text signed) }
function LinkUnescape(const AText: string): string;

{ A link 2 call's proof: HMAC(K, "link2 call " + session + " " + nonce +
  " " + method + " " + the target, LinkUnescape'd).
  @param(AToken  K)
  @param(ASession  the session)
  @param(ANonce  the call's nonce)
  @param(AMethod  GET, POST)
  @param(ATarget  the path and query as sent)
  @returns(the proof) }
function LinkCallProof(const AToken, ASession, ANonce, AMethod, ATarget: string): string;

{ A link 2 /slice's proof: HMAC(K, "link2 slice " + session + " " + path +
  " " + offset + " " + length) - the path as it is (not escaped), the
  numbers in decimal.
  @param(AToken  K)
  @param(ASession  the session)
  @param(APath  the book's path)
  @param(AOffset  the slice's offset, as in the address)
  @param(ALength  its length, as in the address)
  @returns(the proof) }
function LinkSliceProof(const AToken, ASession, APath, AOffset, ALength: string): string;

{ A link 3 /slice's proof (zip 854, Link-libraries 7): HMAC(K, "link3
  slice " + session + " " + library + " " + path + " " + offset + " " +
  length).
  @param(AToken  the pairing's token)
  @param(ASession  the session)
  @param(ALibrary  the library's id)
  @param(APath  the book's path, from the library's root)
  @param(AOffset  the offset as sent)
  @param(ALength  the length as sent)
  @returns(64 hex digits) }
function LinkLibrarySliceProof(const AToken, ASession, ALibrary, APath, AOffset, ALength: string): string;

{ The session this program holds with the server APeerId (zip 692; ''
  = none). Any thread.
  @param(APeerId  the server's id)
  @param(AMyId  this program's id)
  @returns(the session) }
function LinkSessionOf(const APeerId, AMyId: string): string;

{ Keeps a session the server APeerId gave (its /info proved the pairing).
  Any thread.
  @param(APeerId  the server's id)
  @param(AMyId  this program's id)
  @param(ASession  the session) }
procedure LinkKeepSession(const APeerId, AMyId, ASession: string);

{ Forgets the session ASession with APeerId (a newer one kept is left).
  Any thread.
  @param(APeerId  the server's id)
  @param(AMyId  this program's id)
  @param(ASession  the session) }
procedure LinkForgetSession(const APeerId, AMyId, ASession: string);

{ The session to call APeerId at AHost:APort with: the one kept, else the
  server is asked to prove the pairing (/info, a few seconds at most) and
  its session kept. Blocks when it asks. Any thread.
  @param(AHost  its address)
  @param(APort  its port)
  @param(AMyId  this program's id)
  @param(AToken  the pairing's token)
  @param(APeerId  the server's id)
  @returns(the session)
  @raises(ELinkError when it does not prove the pairing or gives none) }
function LinkSessionFor(const AHost: string; APort: Integer; const AMyId, AToken, APeerId: string): string;

{ Signs a link 2 call (zip 692): X-Link-Id, X-Link-Session, X-Link-Nonce
  (a new one), X-Link-Proof set in AHeaders, X-Link-Token taken out.
  @param(AHeaders  the call's headers)
  @param(AMyId  this program's id)
  @param(AToken  the pairing's token)
  @param(ASession  the session)
  @param(AMethod  GET, POST)
  @param(ATarget  the path and query as sent) }
procedure LinkSignHeaders(AHeaders: TIdHeaderList; const AMyId, AToken, ASession, AMethod, ATarget: string);

{ A media type a caller or a list names, safe in a header (zip 659; in
  the interface since zip 660 - the reader's own /slice): 'audio/mp4'
  when it is none or has anything but letters, digits and the few signs
  a type has.
  @param(AType  the type as it came)
  @returns(the type to send) }
function LinkSafeType(const AType: string): string;

{ Whether the unfinished download APart (a .part file) is the one of AId
  - what was being fetched, in a line (the address or path and the size):
  the file APart + '.id' beside it says so (zip 660: a .part was gone on
  from whatever book it was of - another build of the book, the right
  size at the end and the wrong bytes).
  @param(APart  the .part file)
  @param(AId  what is fetched now)
  @returns(APart is there and is AId's) }
function LinkPartIs(const APart, AId: string): Boolean;

{ Marks the unfinished download APart as AId's (LinkPartIs); '' takes
  the mark away (the download ended, or its .part was deleted).
  @param(APart  the .part file)
  @param(AId  what is fetched ('' = nothing any more)) }
procedure LinkPartMark(const APart, AId: string);

{ Whether a file ends as an EPUB (a ZIP) does: the end-of-central-
  directory record in its last 66 KiB (zip 660: a download put together
  from two tries is checked by it - the wrong bytes at the right size
  do not have it there).
  @param(AFileName  the file)
  @returns(it does; False too when it cannot be read) }
function LinkLooksWhole(const AFileName: string): Boolean;

{ Makes a file its owner's only to read and write (0600) where files have
  such rights - a settings file with tokens and the link site's key in it
  (zip 659). Nothing on Windows: a user's folders are the user's there.
  @param(AFileName  the file) }
procedure LinkPrivateFile(const AFileName: string);

{ Puts the file ATemp in the place of AFileName in one step (zip 747): a
  settings file is written beside itself and then put there - written
  over itself, a power cut in the middle left half a file, and the
  tokens and the link site's key were gone with the other half. Whoever
  reads AFileName finds the old file or the new one, whole. Both in one
  folder. ATemp's bytes are asked onto the disk first (zip 751: fsync,
  FlushFileBuffers - after a power cut the name was the new file's and
  the bytes could be nobody's). Raises EOSError when it cannot be put
  there (ATemp stays).
  @param(ATemp  the file just written)
  @param(AFileName  the file it becomes; need not be there yet) }
procedure LinkReplaceFile(const ATemp, AFileName: string);

implementation

uses
  {$IFDEF MSWINDOWS} Winapi.Windows, {$ENDIF}
  // Android's RTL has no statvfs (declared below, from its libc: Posix.Base's
  // libc names the library)
  {$IF Defined(POSIX) and not Defined(ANDROID)} Posix.SysStatvfs, {$ENDIF}
  // (and since zip 751 fsync, on every POSIX system)
  {$IFDEF POSIX} Posix.Base, {$ENDIF}
  // chmod (LinkPrivateFile)
  {$IFDEF POSIX} Posix.SysStat, {$ENDIF}
  System.IOUtils, System.StrUtils, System.DateUtils, System.NetEncoding, System.Diagnostics, System.Math,
  // the machine's addresses (LinkLocalAddresses)
  IdStack,
  // the transfers' buffers
  IdIOHandler, IdIOHandlerStack, IdTCPConnection,
  // Id_WSAECONNREFUSED: a watched address's port with nobody on it
  IdStackConsts,
  // EIdReadTimeout: a watched address connected to, and busy (zip 842)
  IdExceptionCore,
  // HMAC-SHA256 (zip 690, Link-protocol 12)
  System.Hash;

const
  { Book files. }
  BOOK_EXTS: array[0..4] of string = ('.epub', '.mobi', '.prc', '.azw', '.azw3');
  { Audio files. }
  AUDIO_EXTS: array[0..8] of string = ('.m4b', '.m4a', '.aax', '.mp3', '.wav', '.flac', '.ogg', '.opus', '.aac');
  { Pictures (covers). }
  COVER_EXTS: array[0..4] of string = ('.jpg', '.jpeg', '.png', '.webp', '.gif');
  { Log lines kept for /log. }
  LOG_KEEP = 5000;
  { A watched address (TLinkFinder.Watch) is asked this often (ms). }
  WATCH_EVERY_MS = 2000;
  { How long its connection may take (ms): on the home network an answer
    or a refusal comes at once; longer means it is not there. }
  WATCH_CONNECT_MS = 1500;
  { How long its /info may take (ms). }
  WATCH_READ_MS = 3000;
  { A watched address not reached this many times running is not there,
    whatever its announcements say (zip 842): 9 - 15 s, by how many others
    are being asked. Three, for a panel too busy to answer once. }
  WATCH_SILENT = 3;

type
  { An upload's .part file: where it goes when whole, and how big. }
  TLinkPartStream = class(TBufferedFileStream)
  public
    { The .part file. }
    PartName: string;
    { The file it becomes. }
    FinalName: string;
    { 'book' or 'audio'. }
    Kind: string;
    { The size it must reach. }
    Size: Int64;
    { Whose upload (its OnUploadProgress). }
    Server: TLinkServer;
    { Its place in the sender's batch ('2/3'). }
    Batch: string;
    { Bytes written. }
    Done: Int64;
    { When the progress was last told (TThread.GetTickCount64). }
    LastTick: UInt64;
    { When the first bytes came (0 = none yet). }
    FirstTick: UInt64;
    { Time spent writing them to storage, ms (zip 370: the network or the
      storage - which holds a phone's uploads to ~12 MB/s?). }
    WriteMs: Double;
    { The .part is to stay when the stream is freed (/upload: it is whole
      and is put in place). Not set: freed, it is deleted - a connection
      that broke left its .part for ever (zip 660). }
    Keep: Boolean;
    { Writes, and tells the progress now and then. Never past Size (zip
      660: the room was checked for Size, and whatever came was written). }
    function Write(const Buffer; Count: Longint): Longint; override;
    { Closes the file; deletes it unless Keep. }
    destructor Destroy; override;
  end;

  { An upload refused: its body is read and dropped. }
  TLinkRefusedStream = class(TStream)
  public
    { Why. }
    Why: string;
    { Drops the bytes. }
    function Write(const Buffer; Count: Longint): Longint; override;
    { Nothing to read. }
    function Read(var Buffer; Count: Longint): Longint; override;
    { Always 0. }
    function Seek(const Offset: Int64; Origin: TSeekOrigin): Int64; override;
  end;

  { The body of a call that is no upload (zip 659): its first
    LINK_BODY_MAX bytes are kept (a form's values, for Indy to read), the
    rest is dropped - and it is never sized ahead, which Indy does by the
    length the caller says. }
  TLinkSmallStream = class(TStream)
  private
    { The bytes kept. }
    FKept: TMemoryStream;
  protected
    { The bytes kept. }
    function GetSize: Int64; override;
    { A smaller size only: a bigger one is ignored. }
    procedure SetSize(const NewSize: Int64); override;
  public
    { Nothing kept yet. }
    constructor Create;
    { Frees the bytes. }
    destructor Destroy; override;
    { Reads what was kept. }
    function Read(var Buffer; Count: Longint): Longint; override;
    { Keeps what there is room for; says all was written. }
    function Write(const Buffer; Count: Longint): Longint; override;
    { Moves within what was kept. }
    function Seek(const Offset: Int64; Origin: TSeekOrigin): Int64; override;
  end;

  { A window of a file, read as a file of its own (/slice, zip 391; /book
    from an offset, zip 659): bytes AStart to AStart + ALength - 1 of the
    file, read from position 0. }
  TLinkWindowStream = class(TStream)
  private
    { The file (owned). }
    FFile: TFileStream;
    { The window's first byte in the file. }
    FStart: Int64;
    { The window's length. }
    FLength: Int64;
    { The position in the window. }
    FPos: Int64;
  protected
    { The window's length. }
    function GetSize: Int64; override;
  public
    { Opens AFileName (read only) for its window.
      @param(AFileName  the file)
      @param(AStart  the window's first byte)
      @param(ALength  its length) }
    constructor Create(const AFileName: string; AStart, ALength: Int64);
    { Frees the file. }
    destructor Destroy; override;
    { Reads within the window. }
    function Read(var Buffer; Count: Longint): Longint; override;
    { Refused: read only. }
    function Write(const Buffer; Count: Longint): Longint; override;
    { Moves within the window. }
    function Seek(const Offset: Int64; Origin: TSeekOrigin): Int64; override;
  end;

  { Says where the builder is every two seconds. }
  TLinkAnnouncer = class(TThread)
  private
    { Whose announcement. }
    FServer: TLinkServer;
  protected
    { Broadcasts until terminated. }
    procedure Execute; override;
  public
    { For AServer. }
    constructor Create(AServer: TLinkServer);
  end;

  { TLinkFinder.Watch's thread: asks each address for /info, every two
    seconds, and hands a BookManager that answers to the finder. }
  TLinkWatcher = class(TThread)
  private
    { Whose. }
    FFinder: TLinkFinder;
    { The addresses, as given. }
    FHosts: TArray<string>;
    { The port each answered on last (0 = not yet). }
    FPorts: TArray<Integer>;
    { Guards FHttp (TerminatedSet comes from another thread). }
    FLock: TCriticalSection;
    { The call running (nil = none): disconnected when terminated, so
      Watch and the finder's end do not wait for its time-out. }
    FHttp: TIdHTTP;
    { Asks address AIndex (its ports, the last one first).
      @returns(what was found, for the note) }
    function Ask(AIndex: Integer): string;
    { GET http://AHost:APort/info - the answer's JSON (the caller frees it;
      nil when it is not JSON). Raises what Indy raises. }
    function GetInfo(const AHost: string; APort: Integer): TJSONObject;
  protected
    { Asks until terminated. }
    procedure Execute; override;
    { The call running is cut. }
    procedure TerminatedSet; override;
  public
    { Starts at once. }
    constructor Create(AFinder: TLinkFinder; const AHosts: TArray<string>);
    { Frees. }
    destructor Destroy; override;
  end;

var
  { OnRequest lines queued for the main thread and not yet run, of every
    server of the program (a queued line counts itself down: it touches
    no server). }
  GLinkQueued: Integer = 0;
  { The link 2 sessions this program holds (zip 692): "peer id|my id" =
    session a line, under GLinkSessionsLock. }
  GLinkSessions: TStringList;
  { Guards GLinkSessions. }
  GLinkSessionsLock: TCriticalSection;

function TLinkRefusedStream.Write(const Buffer; Count: Longint): Longint;
begin
  Result := Count;
end;

constructor TLinkSmallStream.Create;
begin
  inherited Create;
  FKept := TMemoryStream.Create;
end;

destructor TLinkSmallStream.Destroy;
begin
  FKept.Free;
  inherited;
end;

function TLinkSmallStream.GetSize: Int64;
begin
  Result := FKept.Size;
end;

procedure TLinkSmallStream.SetSize(const NewSize: Int64);
begin
  if (NewSize >= 0) and (NewSize < FKept.Size) then
    FKept.Size := NewSize;
end;

function TLinkSmallStream.Read(var Buffer; Count: Longint): Longint;
begin
  Result := FKept.Read(Buffer, Count);
end;

function TLinkSmallStream.Write(const Buffer; Count: Longint): Longint;
var
  Room: Int64;
begin
  // said to be written whole: the caller's body is read to its end
  Result := Count;
  Room := Int64(LINK_BODY_MAX) - FKept.Size;
  if (Count <= 0) or (Room <= 0) then
    Exit;
  FKept.Position := FKept.Size;
  if Count > Room then
    FKept.Write(Buffer, Longint(Room))
  else
    FKept.Write(Buffer, Count);
end;

function TLinkSmallStream.Seek(const Offset: Int64; Origin: TSeekOrigin): Int64;
begin
  Result := FKept.Seek(Offset, Origin);
end;

constructor TLinkWindowStream.Create(const AFileName: string; AStart, ALength: Int64);
begin
  inherited Create;
  FFile := TFileStream.Create(AFileName, fmOpenRead or fmShareDenyWrite);
  FStart := AStart;
  FLength := ALength;
end;

destructor TLinkWindowStream.Destroy;
begin
  FFile.Free;
  inherited;
end;

function TLinkWindowStream.GetSize: Int64;
begin
  Result := FLength;
end;

function TLinkWindowStream.Read(var Buffer; Count: Longint): Longint;
var
  Left: Int64;
begin
  Result := 0;
  Left := FLength - FPos;
  if (Count <= 0) or (Left <= 0) then
    Exit;
  if Count > Left then
    Count := Longint(Left);
  FFile.Position := FStart + FPos;
  Result := FFile.Read(Buffer, Count);
  if Result > 0 then
    Inc(FPos, Result);
end;

function TLinkWindowStream.Write(const Buffer; Count: Longint): Longint;
begin
  raise EStreamError.Create('a slice of a book is read only');
end;

function TLinkWindowStream.Seek(const Offset: Int64; Origin: TSeekOrigin): Int64;
begin
  case Origin of
    soBeginning:
      FPos := Offset;
    soCurrent:
      FPos := FPos + Offset;
    soEnd:
      FPos := FLength + Offset;
  end;
  if FPos < 0 then
    FPos := 0;
  if FPos > FLength then
    FPos := FLength;
  Result := FPos;
end;

constructor TLinkGrowStream.Create(AFile: TStream; AStart: Int64; const AOnBytes: TProc<Int64>);
begin
  inherited Create;
  FFile := AFile;
  FCount := AStart;
  FOnBytes := AOnBytes;
end;

procedure TLinkGrowStream.SetSize(const NewSize: Int64);
begin
  if NewSize < FFile.Size then
    FFile.Size := NewSize;
end;

function TLinkGrowStream.Read(var Buffer; Count: Longint): Longint;
begin
  Result := FFile.Read(Buffer, Count);
end;

function TLinkGrowStream.Write(const Buffer; Count: Longint): Longint;
begin
  // (checked before the bytes are written: Count <= FLimit - FCount)
  if (FLimit > 0) and (Count > FLimit - FCount) then
    raise ELinkError.CreateFmt('more bytes came than were to come (%d): stopped', [FLimit]);
  Result := FFile.Write(Buffer, Count);
  Inc(FCount, Result);
  if Assigned(FOnBytes) then
    FOnBytes(FCount);
end;

function TLinkGrowStream.Seek(const Offset: Int64; Origin: TSeekOrigin): Int64;
begin
  Result := FFile.Seek(Offset, Origin);
end;

{ A Range header's "bytes=A-B" / "bytes=A-" / "bytes=-N" for a file of
  ALength bytes: the first and last byte asked for (False: no range, or
  one that cannot be met - the whole is sent).
  @param(ARange  the header's value)
  @param(ALength  the file's length)
  @param(AFirst  the first byte)
  @param(ALast  the last byte)
  @returns(a range to send) }
function ParseByteRange(const ARange: string; ALength: Int64; out AFirst, ALast: Int64): Boolean;
var
  S, A, B: string;
  P: Integer;
  N: Int64;
begin
  Result := False;
  AFirst := 0;
  ALast := ALength - 1;
  S := Trim(ARange);
  if not StartsText('bytes=', S) or (ALength <= 0) then
    Exit;
  S := Trim(Copy(S, 7, MaxInt));
  // one range only (a player asks for one)
  P := Pos(',', S);
  if P > 0 then
    S := Copy(S, 1, P - 1);
  P := Pos('-', S);
  if P = 0 then
    Exit;
  A := Trim(Copy(S, 1, P - 1));
  B := Trim(Copy(S, P + 1, MaxInt));
  if A = '' then
  begin
    // the last N bytes - N looked at before anything is taken from the
    // length with it (zip 746: the least Int64 wrapped round)
    N := StrToInt64Def(B, 0);
    if N <= 0 then
      Exit;
    if N >= ALength then
      AFirst := 0
    else
      AFirst := ALength - N;
  end
  else
  begin
    AFirst := StrToInt64Def(A, -1);
    if B <> '' then
      ALast := StrToInt64Def(B, -1);
  end;
  if ALast > ALength - 1 then
    ALast := ALength - 1;
  Result := (AFirst >= 0) and (AFirst <= ALast);
end;

function TLinkRefusedStream.Read(var Buffer; Count: Longint): Longint;
begin
  Result := 0;
end;

function TLinkRefusedStream.Seek(const Offset: Int64; Origin: TSeekOrigin): Int64;
begin
  Result := 0;
end;

{$IFDEF ANDROID}
type
  { bionic's struct statvfs (64-bit: every field 8 bytes, then
    __f_reserved[6]; the spare room is more than that, to be safe). }
  TAndroidStatVfs = record
    { Block size. }
    f_bsize: NativeUInt;
    { Fragment size (the unit of the counts). }
    f_frsize: NativeUInt;
    { Blocks in all. }
    f_blocks: NativeUInt;
    { Free blocks. }
    f_bfree: NativeUInt;
    { Free blocks an app may use. }
    f_bavail: NativeUInt;
    { Files in all. }
    f_files: NativeUInt;
    { Free file slots. }
    f_ffree: NativeUInt;
    { ... an app may use. }
    f_favail: NativeUInt;
    { The file system's id. }
    f_fsid: NativeUInt;
    { Mount flags. }
    f_flag: NativeUInt;
    { Longest name. }
    f_namemax: NativeUInt;
    { Reserved (and room to spare). }
    f_spare: array[0..15] of UInt32;
  end;

{ libc's statvfs (Android's RTL declares none, zip 355). }
function android_statvfs(APath: MarshaledAString; var ABuf: TAndroidStatVfs): Integer; cdecl;
  external libc name 'statvfs';
{$ENDIF}

function LinkFreeSpace(const AFolder: string): Int64;
{$IF Defined(MSWINDOWS)}
var
  Free, Total: Int64;
begin
  Result := -1;
  if GetDiskFreeSpaceEx(PChar(IncludeTrailingPathDelimiter(AFolder)), Free, Total, nil) then
    Result := Free;
end;
{$ELSEIF Defined(ANDROID)}
var
  S: TAndroidStatVfs;
  M: TMarshaller;
begin
  Result := -1;
  FillChar(S, SizeOf(S), 0);
  if android_statvfs(MarshaledAString(M.AsAnsi(AFolder, CP_UTF8).ToPointer), S) = 0 then
    Result := Int64(S.f_bavail) * Int64(S.f_frsize);
end;
{$ELSE}
{$IFDEF POSIX}
var
  S: _statvfs;
  M: TMarshaller;
begin
  Result := -1;
  if statvfs(MarshaledAString(M.AsAnsi(AFolder, CP_UTF8).ToPointer), S) = 0 then
    Result := Int64(S.f_bavail) * Int64(S.f_frsize);
end;
{$ELSE}
begin
  Result := -1;
end;
{$ENDIF}
{$ENDIF}

function LinkPrimaryAddress: string;
var
  Udp: TIdUDPClient;
  IP: string;
begin
  Result := '';
  Udp := TIdUDPClient.Create(nil);
  try
    try
      // TEST-NET-1: never reached - the route to it says which address
      // the network is on
      Udp.Host := '192.0.2.1';
      Udp.Port := 9;
      Udp.IPVersion := Id_IPv4;
      Udp.Connect;
      IP := Udp.Binding.IP;
      if (Length(IP.Split(['.'])) = 4) and (IP <> '0.0.0.0') and not IP.StartsWith('127.') then
        Result := IP;
    except
      // no network now
    end;
  finally
    Udp.Free;
  end;
end;

function LinkNetworkBroadcast: string;
var
  Parts: TArray<string>;
begin
  Result := '';
  Parts := LinkPrimaryAddress.Split(['.']);
  if Length(Parts) = 4 then
    Result := Format('%s.%s.%s.255', [Parts[0], Parts[1], Parts[2]]);
end;

function LinkLocalAddresses: string;
var
  L: TIdStackLocalAddressList;
  I: Integer;
begin
  Result := '';
  TIdStack.IncUsage;
  try
    try
      L := TIdStackLocalAddressList.Create;
      try
        GStack.GetLocalAddressList(L);
        for I := 0 to L.Count - 1 do
          if L[I].IPVersion = Id_IPv4 then
            Result := Trim(Result + ' ' + L[I].IPAddress);
      finally
        L.Free;
      end;
    except
      on E: Exception do
        Result := '(not known: ' + E.Message + ')';
    end;
  finally
    TIdStack.DecUsage;
  end;
end;

function LinkPeerShown(const APeer: TLinkPeer): string;
begin
  Result := Trim(APeer.Nick);
  if Result = '' then
    Result := APeer.Name;
end;

procedure LinkSayBye(const AApp, AName, AId: string; const AHosts: TArray<string>);
var
  O: TJSONObject;
  Text, Host: string;
  Udp: TIdUDPClient;
  I: Integer;
begin
  O := TJSONObject.Create;
  try
    O.AddPair('link', TJSONNumber.Create(LINK_VERSION));
    O.AddPair('app', AApp);
    O.AddPair('name', AName);
    O.AddPair('id', AId);
    O.AddPair('port', TJSONNumber.Create(0));
    O.AddPair('bye', TJSONBool.Create(True));
    Text := O.ToJSON;
  finally
    O.Free;
  end;
  Udp := TIdUDPClient.Create(nil);
  try
    Udp.BroadcastEnabled := True;
    // twice: a datagram may be lost
    for I := 1 to 2 do
    begin
      try
        Udp.Broadcast(Text, LINK_DISCOVERY_PORT, '255.255.255.255', IndyTextEncoding_UTF8);
      except
        // no network
      end;
      for Host in LinkBroadcastTargets + AHosts do
      try
        Udp.Send(Host, LINK_DISCOVERY_PORT, Text, IndyTextEncoding_UTF8);
      except
        // next
      end;
    end;
  finally
    Udp.Free;
  end;
end;

function LinkBroadcastTargets: TArray<string>;
var
  A, Net: string;
  Parts: TArray<string>;
begin
  Result := nil;
  Net := LinkNetworkBroadcast;
  if Net <> '' then
    Result := [Net];
  for A in LinkLocalAddresses.Split([' ']) do
  begin
    Parts := A.Split(['.']);
    if (Length(Parts) <> 4) or (Parts[0] = '127') or ((Parts[0] = '169') and (Parts[1] = '254')) then
      Continue;
    Net := Format('%s.%s.%s.255', [Parts[0], Parts[1], Parts[2]]);
    if IndexStr(Net, Result) < 0 then
      Result := Result + [Net];
  end;
end;

function LinkKindOf(const AFileName: string): string;
var
  Ext: string;
begin
  Ext := LowerCase(ExtractFileExt(AFileName));
  if IndexText(Ext, BOOK_EXTS) >= 0 then
    Result := 'book'
  else if IndexText(Ext, AUDIO_EXTS) >= 0 then
    Result := 'audio'
  else if IndexText(Ext, COVER_EXTS) >= 0 then
    Result := 'cover'
  else
    Result := '';
end;

{ Bytes as lower-case hex digits. }
function LinkHex(const ABytes: TBytes): string;
const
  DIGITS: string = '0123456789abcdef';
var
  I: Integer;
begin
  SetLength(Result, Length(ABytes) * 2);
  for I := 0 to High(ABytes) do
  begin
    Result[I * 2 + 1] := DIGITS[(ABytes[I] shr 4) + 1];
    Result[I * 2 + 2] := DIGITS[(ABytes[I] and $0F) + 1];
  end;
end;

function LinkHmac(const AKey, AText: string): string;
var
  Data, Key: TBytes;
begin
  Data := TEncoding.UTF8.GetBytes(AText);
  Key := TEncoding.UTF8.GetBytes(AKey);
  Result := LinkHex(THashSHA2.GetHMACAsBytes(Data, Key));
end;

{$IFDEF MSWINDOWS}
{ bcrypt.dll's BCryptGenRandom under a name of its own (zip 748): ACount
  random bytes into ABuffer; 0 = done. With AFlags 2
  (BCRYPT_USE_SYSTEM_PREFERRED_RNG) it takes no algorithm (nil). Windows
  7 and later.
  @param(AAlgorithm  nil)
  @param(ABuffer  where the bytes go)
  @param(ACount  how many)
  @param(AFlags  2)
  @returns(0 when the bytes are there) }
function LinkWinRandom(AAlgorithm: Pointer; ABuffer: PByte; ACount, AFlags: Cardinal): Integer; stdcall;
  external 'bcrypt.dll' name 'BCryptGenRandom';
{$ENDIF}

{ ACount bytes of the system's secure random source (zip 748,
  notes/book-server.md 4.29): /dev/urandom on Linux, macOS, Android and
  iOS, BCryptGenRandom on Windows. What a pairing's token, a pairing
  code and a nonce are made of: a GUID - which they came from - is
  promised to be unique, not to be a secret.
  @param(ACount  how many)
  @returns(the bytes; nil when the system gave none) }
function LinkRandom(ACount: Integer): TBytes;
{$IFDEF POSIX}
var
  F: TFileStream;
{$ENDIF}
begin
  Result := nil;
  if ACount < 1 then
    Exit;
  SetLength(Result, ACount);
  {$IFDEF MSWINDOWS}
  if LinkWinRandom(nil, @Result[0], Cardinal(ACount), 2) <> 0 then
    Result := nil;
  {$ENDIF}
  {$IFDEF POSIX}
  try
    F := TFileStream.Create('/dev/urandom', fmOpenRead or fmShareDenyNone);
    try
      if F.Read(Result[0], ACount) <> ACount then
        Result := nil;
    finally
      F.Free;
    end;
  except
    Result := nil;
  end;
  {$ENDIF}
end;

function LinkNonce: string;
var
  Bytes: TBytes;
  G: TGUID;
begin
  Bytes := LinkRandom(16);
  if Length(Bytes) = 16 then
    Exit(LinkHex(Bytes));
  // the system gave none: a GUID's digits, as before zip 748
  G := TGUID.NewGuid;
  Result := LowerCase(G.ToString.Replace('{', '').Replace('}', '').Replace('-', ''));
end;

function LinkIsNonce(const AText: string): Boolean;
var
  C: Char;
begin
  if Length(AText) <> 32 then
    Exit(False);
  for C in AText do
    if not CharInSet(C, ['0'..'9', 'a'..'f', 'A'..'F']) then
      Exit(False);
  Result := True;
end;

function LinkIsId(const AText: string): Boolean;
var
  S: string;
begin
  // 32 hex digits, or a UUID's 36 with '-' at 9, 14, 19 and 24
  if Length(AText) = 36 then
  begin
    if (AText[9] <> '-') or (AText[14] <> '-') or (AText[19] <> '-') or (AText[24] <> '-') then
      Exit(False);
    S := AText.Replace('-', '');
  end
  else
    S := AText;
  Result := LinkIsNonce(S);
end;

function LinkServerProof(const AToken, AServerId, AClientId, ANonce, AAddress: string): string;
begin
  Result := LinkHmac(LowerCase(AToken), 'link2 server ' + LowerCase(AServerId) + ' ' + LowerCase(AClientId) + ' ' +
    LowerCase(ANonce) + ' ' + AAddress);
end;

{ Whether AHost is an IPv4 address written out (a.b.c.d). }
function LinkIsIPv4(const AHost: string): Boolean;
var
  Parts: TArray<string>;
  P: string;
  N: Integer;
begin
  Parts := AHost.Split(['.']);
  if Length(Parts) <> 4 then
    Exit(False);
  for P in Parts do
    if (P = '') or (Length(P) > 3) or not TryStrToInt(P, N) or (N < 0) or (N > 255) or
      not CharInSet(P[1], ['0'..'9']) then
      Exit(False);
  Result := True;
end;

{ AHost's IPv4 address (a name resolved; an address as it is).
  @raises(ELinkError when the name has none) }
function LinkIPv4Of(const AHost: string): string;
begin
  if LinkIsIPv4(AHost) then
    Exit(AHost);
  TIdStack.IncUsage;
  try
    try
      Result := GStack.ResolveHost(AHost, Id_IPv4);
    except
      on E: Exception do
        raise ELinkError.CreateFmt('%s: no address - %s', [AHost, E.Message]);
    end;
  finally
    TIdStack.DecUsage;
  end;
  if not LinkIsIPv4(Result) then
    raise ELinkError.CreateFmt('%s: no IPv4 address', [AHost]);
end;

function LinkAddressOk(const AText: string; out AWhy: string): Boolean;
var
  Host, PortText, LabelText: string;
  Labels, Parts: TArray<string>;
  Numeric: Boolean;
  C: Char;
  Port, First: Integer;
begin
  Result := False;
  AWhy := '';
  Host := AText;
  if Host = '' then
  begin
    AWhy := 'no address';
    Exit;
  end;
  if Host.Trim <> Host then
  begin
    AWhy := 'spaces around it';
    Exit;
  end;
  // a port after the last ':' (one only: no IPv6 on the link)
  PortText := '';
  Parts := Host.Split([':']);
  if Length(Parts) > 2 then
  begin
    AWhy := 'more than one '':'' (IPv6 addresses are not used)';
    Exit;
  end;
  if Length(Parts) = 2 then
  begin
    Host := Parts[0];
    PortText := Parts[1];
    if (PortText = '') or (Length(PortText) > 5) or not TryStrToInt(PortText, Port) or (Port < 1) or
      (Port > 65535) or not CharInSet(PortText[1], ['0'..'9']) then
    begin
      AWhy := Format('"%s" is not a port (1 - 65535)', [PortText]);
      Exit;
    end;
  end;
  if Host = '' then
  begin
    AWhy := 'no host before the port';
    Exit;
  end;
  // numbers and dots only: an IPv4 address or nothing
  Numeric := True;
  for C in Host do
    if not CharInSet(C, ['0'..'9', '.']) then
      Numeric := False;
  if Numeric then
  begin
    if not LinkIsIPv4(Host) then
    begin
      AWhy := Format('"%s" is not an IP address (four numbers 0 - 255 between dots)', [Host]);
      Exit;
    end;
    First := StrToInt(Host.Split(['.'])[0]);
    if (First = 0) or (First >= 224) then
    begin
      AWhy := Format('"%s" is not a computer''s address', [Host]);
      Exit;
    end;
    Exit(True);
  end;
  // a name
  if Length(Host) > 253 then
  begin
    AWhy := 'the name is too long';
    Exit;
  end;
  Labels := Host.Split(['.']);
  for LabelText in Labels do
  begin
    if (LabelText = '') or (Length(LabelText) > 63) or (LabelText[1] = '-') or
      (LabelText[Length(LabelText)] = '-') then
    begin
      AWhy := Format('"%s" is not a computer''s name or address', [Host]);
      Exit;
    end;
    for C in LabelText do
      if not CharInSet(C, ['0'..'9', 'a'..'z', 'A'..'Z', '-']) then
      begin
        AWhy := Format('"%s" is not a computer''s name or address', [Host]);
        Exit;
      end;
  end;
  // "192.1668.1.164x": a mistyped address, not a name
  Numeric := True;
  for C in Labels[0] do
    if not CharInSet(C, ['0'..'9']) then
      Numeric := False;
  if Numeric then
  begin
    AWhy := Format('"%s" is not an IP address (four numbers 0 - 255 between dots)', [Host]);
    Exit;
  end;
  Result := True;
end;

function LinkUnescape(const AText: string): string;
var
  Bytes: TBytes;
  I, N, V: Integer;
  Raw: TBytes;
begin
  // as UTF-8 bytes: %XX is one byte of them
  Raw := TEncoding.UTF8.GetBytes(AText);
  SetLength(Bytes, Length(Raw));
  N := 0;
  I := 0;
  while I < Length(Raw) do
  begin
    if (Raw[I] = Ord('%')) and (I + 2 < Length(Raw)) and
      TryStrToInt('$' + Char(Raw[I + 1]) + Char(Raw[I + 2]), V) then
    begin
      Bytes[N] := V;
      Inc(I, 3);
    end
    else
    begin
      Bytes[N] := Raw[I];
      Inc(I);
    end;
    Inc(N);
  end;
  SetLength(Bytes, N);
  Result := TEncoding.UTF8.GetString(Bytes);
end;

{ An install id as the link site writes it: lower case, without braces
  (as uLinkSite's LinkSiteId - uLink does not use uLinkSite). }
function LinkSiteIdOf(const AId: string): string;
begin
  Result := LowerCase(Trim(AId)).Replace('{', '').Replace('}', '');
end;

function LinkTicketToken(const ASecret, AServerId, AClientId: string): string;
begin
  Result := Copy(LinkHmac(LowerCase(ASecret), 'link2 token ' + LowerCase(AServerId) + ' ' + LowerCase(AClientId)),
    1, 32);
end;

function LinkPairedProof(const AToken, ANonce: string): string;
begin
  Result := LinkHmac(LowerCase(AToken), 'link2 paired ' + LowerCase(ANonce));
end;

function LinkCallProof(const AToken, ASession, ANonce, AMethod, ATarget: string): string;
begin
  Result := LinkHmac(LowerCase(AToken), 'link2 call ' + LowerCase(ASession) + ' ' + LowerCase(ANonce) + ' ' +
    UpperCase(AMethod) + ' ' + LinkUnescape(ATarget));
end;

function LinkSliceProof(const AToken, ASession, APath, AOffset, ALength: string): string;
begin
  Result := LinkHmac(LowerCase(AToken), 'link2 slice ' + LowerCase(ASession) + ' ' + APath + ' ' + AOffset + ' ' +
    ALength);
end;

function LinkLibrarySliceProof(const AToken, ASession, ALibrary, APath, AOffset, ALength: string): string;
begin
  Result := LinkHmac(LowerCase(AToken), 'link3 slice ' + LowerCase(ASession) + ' ' + LowerCase(ALibrary) + ' ' + APath +
    ' ' + AOffset + ' ' + ALength);
end;

{ GLinkSessions' key for a server and this program. }
function LinkSessionKey(const APeerId, AMyId: string): string;
begin
  Result := LowerCase(APeerId) + '|' + LowerCase(AMyId);
end;

function LinkSessionOf(const APeerId, AMyId: string): string;
begin
  Result := '';
  if (APeerId = '') or (AMyId = '') then
    Exit;
  GLinkSessionsLock.Enter;
  try
    Result := GLinkSessions.Values[LinkSessionKey(APeerId, AMyId)];
  finally
    GLinkSessionsLock.Leave;
  end;
end;

procedure LinkKeepSession(const APeerId, AMyId, ASession: string);
begin
  if (APeerId = '') or (AMyId = '') or (ASession = '') then
    Exit;
  GLinkSessionsLock.Enter;
  try
    GLinkSessions.Values[LinkSessionKey(APeerId, AMyId)] := ASession;
  finally
    GLinkSessionsLock.Leave;
  end;
end;

procedure LinkForgetSession(const APeerId, AMyId, ASession: string);
var
  Key: string;
begin
  Key := LinkSessionKey(APeerId, AMyId);
  GLinkSessionsLock.Enter;
  try
    if (ASession = '') or (GLinkSessions.Values[Key] = ASession) then
      GLinkSessions.Values[Key] := '';
  finally
    GLinkSessionsLock.Leave;
  end;
end;

function LinkSessionFor(const AHost: string; APort: Integer; const AMyId, AToken, APeerId: string): string;
var
  Client: TLinkClient;
  Why: string;
begin
  Result := LinkSessionOf(APeerId, AMyId);
  if Result <> '' then
    Exit;
  Client := TLinkClient.Create(AHost, APort, '', '');
  try
    Client.ConnectTimeout := LINK_CONNECT_MS;
    Client.ReadTimeout := 10000;
    if Client.Prove(AMyId, AToken, APeerId, Why) <> lkProved then
    begin
      // it forgot the pairing (its settings reset, paired again elsewhere):
      // said as link 1's 401 says it, so the caller pairs again (zip 698)
      if Why = LINK_WHY_NO_PAIRING then
        raise ELinkError.CreateFmt('not paired - %s:%d %s', [AHost, APort, Why]);
      raise ELinkError.CreateFmt('%s:%d did not prove our pairing - %s', [AHost, APort, Why]);
    end;
  finally
    Client.Free;
  end;
  Result := LinkSessionOf(APeerId, AMyId);
  if Result = '' then
    raise ELinkError.CreateFmt('%s:%d proved our pairing but gave no session - it needs updating', [AHost,
      APort]);
end;

procedure LinkSignHeaders(AHeaders: TIdHeaderList; const AMyId, AToken, ASession, AMethod, ATarget: string);
var
  Nonce: string;
begin
  Nonce := LinkNonce;
  AHeaders.Values['X-Link-Token'] := '';
  AHeaders.Values['X-Link-Id'] := LowerCase(AMyId);
  AHeaders.Values['X-Link-Session'] := ASession;
  AHeaders.Values['X-Link-Nonce'] := Nonce;
  AHeaders.Values['X-Link-Proof'] := LinkCallProof(AToken, ASession, Nonce, AMethod, ATarget);
end;

function LinkTidy(const AText: string): string;
var
  C: Char;
begin
  Result := '';
  for C in AText do
    if C < ' ' then
      Result := Result + ' '
    else
      Result := Result + C;
  Result := Trim(Result);
  if Length(Result) > 80 then
    SetLength(Result, 80);
end;

{$IFDEF POSIX}
{ libc's fsync under a name of its own (zip 751; Posix.Unistd has it,
  and a sleep that would take Sleep's place in this unit): what was
  written to the open file AHandle is on its disk when it returns.
  @param(AHandle  the open file)
  @returns(0 when done) }
function LinkFsync(AHandle: Integer): Integer; cdecl; external libc name _PU + 'fsync';
{$ENDIF}

procedure LinkReplaceFile(const ATemp, AFileName: string);
var
  Handle: THandle;
begin
  // the new file's bytes on the disk before its name is (zip 751,
  // notes/book-server.md 4.28 b); a file that cannot be opened for it is
  // put in place as before
  Handle := FileOpen(ATemp, fmOpenReadWrite or fmShareDenyNone);
  if Handle <> INVALID_HANDLE_VALUE then
  try
    {$IFDEF MSWINDOWS}
    FlushFileBuffers(Handle);
    {$ENDIF}
    {$IFDEF POSIX}
    LinkFsync(Integer(Handle));
    {$ENDIF}
  finally
    FileClose(Handle);
  end;
  {$IFDEF MSWINDOWS}
  // (RenameFile does not take a file's place on Windows)
  if not MoveFileEx(PChar(ATemp), PChar(AFileName), MOVEFILE_REPLACE_EXISTING or MOVEFILE_WRITE_THROUGH) then
    RaiseLastOSError;
  {$ELSE}
  // rename(2): the name is the new file's from one moment to the next
  if not System.SysUtils.RenameFile(ATemp, AFileName) then
    RaiseLastOSError;
  {$ENDIF}
end;

procedure LinkPrivateFile(const AFileName: string);
{$IFDEF POSIX}
var
  M: TMarshaller;
begin
  chmod(MarshaledAString(M.AsAnsi(AFileName, CP_UTF8).ToPointer), S_IRUSR or S_IWUSR);
end;
{$ELSE}
begin
  // (a user's settings folder is the user's own)
end;
{$ENDIF}

{ What a caller says it is (/pair's client), safe as a name AND as the
  key a pairing is kept under (zip 659): LinkTidy, and no '=' - the
  pairings are kept name=value a line, and a line break or an '=' in a
  name made lines of the caller's own. }
function SafeClient(const AClient: string): string;
begin
  Result := LinkTidy(AClient).Replace('=', '_');
end;

{ A media type a caller asks its answer to be sent as (/slice's type),
  safe in a header (zip 659): 'audio/mp4' when it is none, or anything
  but letters, digits and the few signs a type has. }
function SafeType(const AType: string): string;
var
  C: Char;
begin
  Result := Trim(AType);
  if (Result = '') or (Length(Result) > 100) then
    Exit('audio/mp4');
  for C in Result do
    if not CharInSet(C, ['A'..'Z', 'a'..'z', '0'..'9', '/', '+', '-', '.', '_', ';', '=', ' ']) then
      Exit('audio/mp4');
end;

function LinkSafeType(const AType: string): string;
begin
  Result := SafeType(AType);
end;

function LinkPartIs(const APart, AId: string): Boolean;
begin
  Result := False;
  try
    Result := FileExists(APart) and FileExists(APart + '.id') and
      (Trim(TFile.ReadAllText(APart + '.id', TEncoding.UTF8)) = Trim(AId));
  except
    // not to be read: not known to be this one's
  end;
end;

procedure LinkPartMark(const APart, AId: string);
begin
  try
    if AId = '' then
    begin
      if FileExists(APart + '.id') then
        TFile.Delete(APart + '.id');
    end
    else
      TFile.WriteAllText(APart + '.id', Trim(AId), TEncoding.UTF8);
  except
    // not marked: the next try begins anew
  end;
end;

function LinkLooksWhole(const AFileName: string): Boolean;
const
  { A ZIP's end record (22 bytes) and the longest comment after it. }
  TAIL = 22 + 65535;
var
  F: TFileStream;
  Buf: TBytes;
  N, I: Integer;
begin
  Result := False;
  try
    F := TFileStream.Create(AFileName, fmOpenRead or fmShareDenyNone);
    try
      if F.Size < 22 then
        Exit;
      N := Integer(Min(F.Size, Int64(TAIL)));
      SetLength(Buf, N);
      F.Position := F.Size - N;
      F.ReadBuffer(Buf[0], N);
    finally
      F.Free;
    end;
    // 'PK' 5 6, from the end
    for I := N - 22 downto 0 do
      if (Buf[I] = $50) and (Buf[I + 1] = $4B) and (Buf[I + 2] = 5) and (Buf[I + 3] = 6) then
        Exit(True);
  except
    // not to be read
  end;
end;

{ Whether two secrets are the same, in a time that does not tell where
  they differ (zip 659: the pairing code was compared with <>). }
function SameSecret(const A, B: string): Boolean;
var
  I, Diff: Integer;
begin
  if (Length(A) <> Length(B)) or (A = '') then
    Exit(False);
  Diff := 0;
  for I := 1 to Length(A) do
    Diff := Diff or (Ord(A[I]) xor Ord(B[I]));
  Result := Diff = 0;
end;

{ A file or folder name made safe: no folders, no '..', no characters
  file systems refuse ('' when nothing is left). }
function SafeName(const AName: string): string;
var
  C: Char;
begin
  Result := '';
  for C in AName do
    if CharInSet(C, ['/', '\', ':', '*', '?', '"', '<', '>', '|']) or (C < ' ') then
      Result := Result + '_'
    else
      Result := Result + C;
  Result := Trim(Result);
  if (Result = '.') or (Result = '..') then
    Result := '';
end;

{ A new 6-digit pairing code. From the system's secure random source, as
  the tokens are (LinkRandom, zip 748; a GUID's first bits where the
  system gives none): Random is a small generator seeded with the time,
  which whoever knows about when the program started can follow. }
function NewPairCode: string;
var
  Bytes: TBytes;
  N: Cardinal;
begin
  Bytes := LinkRandom(4);
  if Length(Bytes) = 4 then
    N := Cardinal(Bytes[0]) or (Cardinal(Bytes[1]) shl 8) or (Cardinal(Bytes[2]) shl 16) or
      (Cardinal(Bytes[3]) shl 24)
  else
    N := TGUID.NewGuid.D1;
  Result := Format('%.6d', [Integer(N mod 1000000)]);
end;

{ A sub folder path made safe ('a/b' -> 'a' + delimiter + 'b'). }
function SafeDir(const ADir: string): string;
var
  Part, P: string;
begin
  Result := '';
  for Part in ADir.Replace('\', '/').Split(['/']) do
  begin
    P := SafeName(Part);
    if P <> '' then
      Result := IncludeTrailingPathDelimiter(Result) + P;
  end;
  if (Result <> '') and (Result[1] = PathDelim) then
    Delete(Result, 1, 1);
end;

{ Whether AFile is itself a link (zip 744): a link named x.epub in a
  library folder was listed and served as whatever it led to - the
  settings file, with every token, too. A linked FOLDER is still gone
  into (a library on a linked SD card - notes/book-server.md 4.9); this
  is asked of the book's own file. macOS, Linux, Android, iOS: lstat.
  Windows (zip 750 - the owner 2026-12-08 03:23: "Will build Windows";
  as bookmanagerd's uLibrary does): the file's own entry (FindFirstFile)
  is a reparse point whose tag is a link's - a symbolic link (A000000C),
  a junction (A0000003), WSL's link (A000001D). OneDrive's files are
  reparse points of other tags and stay books. An entry that cannot be
  read there is no book: True.
  @param(AFile  the file, its whole path)
  @returns(True when it is a link) }
function LinkIsFileLink(const AFile: string): Boolean;
{$IFDEF POSIX}
var
  M: TMarshaller;
  Info: _stat;
begin
  Result := (lstat(MarshaledAString(M.AsAnsi(AFile, CP_UTF8).ToPointer), Info) = 0) and
    ((Info.st_mode and S_IFMT) = S_IFLNK);
end;
{$ELSE}
{$IFDEF MSWINDOWS}
var
  Data: TWin32FindData;
  Found: THandle;
  Tag: Cardinal;
begin
  Found := Winapi.Windows.FindFirstFile(PChar(AFile), Data);
  if Found = INVALID_HANDLE_VALUE then
    Exit(True);
  Winapi.Windows.FindClose(Found);
  // (winnt.h: dwReserved0 is the reparse tag when the attribute is set)
  Tag := Data.dwReserved0;
  Result := ((Data.dwFileAttributes and FILE_ATTRIBUTE_REPARSE_POINT) <> 0) and
    ((Tag = $A000000C) or (Tag = $A0000003) or (Tag = $A000001D));
end;
{$ELSE}
begin
  Result := False;
end;
{$ENDIF}
{$ENDIF}

{ Whether a part of APath below the folder ATop has a name that begins
  with a dot (zip 744): the "._Title.epub" a Mac writes beside every file
  on a volume that is not its own kind is no book, and ".Trash-1000"
  holds the ones thrown away - neither is listed, so neither is served.
  @param(ATop  a library folder, whole, with its delimiter at the end)
  @param(APath  a path that begins with ATop)
  @returns(True when a file's or a folder's name on the way begins with
    a dot) }
function LinkDotBelow(const ATop, APath: string): Boolean;
var
  Part: string;
begin
  Result := False;
  for Part in Copy(APath, Length(ATop) + 1, MaxInt).Split([PathDelim]) do
    if Part.StartsWith('.') then
      Exit(True);
end;

function LinkIsBookFile(const ATop, AFile: string): Boolean;
var
  Top: string;
begin
  Result := False;
  if not SameText(ExtractFileExt(AFile), '.epub') or ExtractFileName(AFile).StartsWith('.') then
    Exit;
  if ATop <> '' then
  begin
    Top := IncludeTrailingPathDelimiter(ATop);
    if AFile.StartsWith(Top) and LinkDotBelow(Top, AFile) then
      Exit;
  end;
  Result := not LinkIsFileLink(AFile);
end;

{ The query value AName of a call: Indy's Params, else read from the query
  itself (a POST with no form body may leave Params empty). }
function QueryValue(ARequestInfo: TIdHTTPRequestInfo; const AName: string): string;
var
  Pair: string;
  P: Integer;
begin
  Result := ARequestInfo.Params.Values[AName];
  if Result <> '' then
    Exit;
  for Pair in ARequestInfo.QueryParams.Split(['&']) do
  begin
    P := Pos('=', Pair);
    if (P > 0) and SameText(Copy(Pair, 1, P - 1), AName) then
      Exit(TNetEncoding.URL.Decode(Copy(Pair, P + 1, MaxInt)));
  end;
end;

{ A JSON error. }
procedure SendError(AResponseInfo: TIdHTTPResponseInfo; ACode: Integer; const AText: string);
var
  O: TJSONObject;
begin
  O := TJSONObject.Create;
  try
    O.AddPair('ok', TJSONBool.Create(False));
    O.AddPair('error', AText);
    AResponseInfo.ResponseNo := ACode;
    AResponseInfo.ContentType := 'application/json; charset=utf-8';
    AResponseInfo.ContentText := O.ToJSON;
  finally
    O.Free;
  end;
end;

{ A JSON answer (AJson freed). }
procedure SendJson(AResponseInfo: TIdHTTPResponseInfo; AJson: TJSONObject);
begin
  try
    AResponseInfo.ResponseNo := 200;
    AResponseInfo.ContentType := 'application/json; charset=utf-8';
    AResponseInfo.ContentText := AJson.ToJSON;
  finally
    AJson.Free;
  end;
end;

function TLinkPartStream.Write(const Buffer; Count: Longint): Longint;
const
  { At most this often, ms. }
  EVERY_MS = 500;
var
  Tick: UInt64;
  Name, B: string;
  D, T: Int64;
  Event: TLinkUploadProgressEvent;
  W: TStopwatch;
begin
  if FirstTick = 0 then
    FirstTick := TThread.GetTickCount64;
  // (checked before the bytes are written: Count <= Size - Done)
  if Count > Size - Done then
    raise EStreamError.CreateFmt('more than the %d bytes it said: stopped', [Size]);
  W := TStopwatch.StartNew;
  Result := inherited Write(Buffer, Count);
  WriteMs := WriteMs + W.Elapsed.TotalMilliseconds;
  Inc(Done, Result);
  if (Server = nil) or not Assigned(Server.FOnUploadProgress) then
    Exit;
  Tick := TThread.GetTickCount64;
  if (Tick - LastTick < EVERY_MS) and (Done < Size) then
    Exit;
  LastTick := Tick;
  Name := ExtractFileName(FinalName);
  B := Batch;
  D := Done;
  T := Size;
  Event := Server.FOnUploadProgress;
  TThread.Queue(nil,
    procedure
    begin
      Event(Name, B, D, T);
    end);
end;

destructor TLinkPartStream.Destroy;
var
  Part: string;
  Kept: Boolean;
begin
  Part := PartName;
  Kept := Keep;
  inherited;
  if not Kept and (Part <> '') then
    try
      if FileExists(Part) then
        TFile.Delete(Part);
    except
      // in use still: left
    end;
end;

{ TLinkBeacon }

constructor TLinkBeacon.Create(const AApp, AName, AId: string);
var
  O: TJSONObject;
begin
  O := TJSONObject.Create;
  try
    O.AddPair('link', TJSONNumber.Create(LINK_VERSION));
    O.AddPair('app', AApp);
    O.AddPair('name', AName);
    O.AddPair('id', AId);
    O.AddPair('port', TJSONNumber.Create(0));
    FText := O.ToJSON;
  finally
    O.Free;
  end;
  FreeOnTerminate := False;
  inherited Create(False);
end;

procedure TLinkBeacon.Execute;
var
  Udp: TIdUDPClient;
  I, Round_: Integer;
  Net: string;
  Nets: TArray<string>;
begin
  Udp := TIdUDPClient.Create(nil);
  try
    Udp.BroadcastEnabled := True;
    Round_ := 0;
    Nets := nil;
    while not Terminated do
    begin
      // the networks' own broadcast addresses, looked at every 30 s
      // (Wi-Fi changed)
      if Round_ mod 15 = 0 then
        Nets := LinkBroadcastTargets;
      Inc(Round_);
      try
        Udp.Broadcast(FText, LINK_DISCOVERY_PORT, '255.255.255.255', IndyTextEncoding_UTF8);
      except
        // no network now: next time
      end;
      for Net in Nets do
      try
        Udp.Broadcast(FText, LINK_DISCOVERY_PORT, Net, IndyTextEncoding_UTF8);
      except
        // next time
      end;
      for I := 1 to 20 do
        if not Terminated then
          Sleep(100);
    end;
  finally
    Udp.Free;
  end;
end;

{ TLinkAnnouncer }

constructor TLinkAnnouncer.Create(AServer: TLinkServer);
begin
  FServer := AServer;
  FreeOnTerminate := False;
  inherited Create(False);
end;

procedure TLinkAnnouncer.Execute;
var
  Udp: TIdUDPClient;
  I, Round_: Integer;
  Host, Net: string;
  Nets: TArray<string>;
  Broadcasting: Boolean;
begin
  // read once: set before Start (an iPhone / iPad sends unicast only)
  Broadcasting := FServer.Broadcasting;
  Udp := TIdUDPClient.Create(nil);
  try
    Udp.BroadcastEnabled := Broadcasting;
    Round_ := 0;
    Nets := nil;
    while not Terminated do
    begin
      // the networks' own broadcast addresses, looked at every 30 s
      // (Wi-Fi changed)
      if Broadcasting and (Round_ mod 15 = 0) then
        Nets := LinkBroadcastTargets;
      Inc(Round_);
      if FServer.Announcing then
      begin
        if Broadcasting then
        begin
          try
            Udp.Broadcast(FServer.Announcement, LINK_DISCOVERY_PORT, '255.255.255.255', IndyTextEncoding_UTF8);
          except
            // no network now (asleep, cable out): next time
          end;
          for Net in Nets do
          try
            Udp.Broadcast(FServer.Announcement, LINK_DISCOVERY_PORT, Net, IndyTextEncoding_UTF8);
          except
            // next time
          end;
        end;
        // and straight to each BookManager heard (SetDirect)
        for Host in FServer.Direct do
        try
          Udp.Send(Host, LINK_DISCOVERY_PORT, FServer.Announcement, IndyTextEncoding_UTF8);
        except
          // gone: next time
        end;
      end;
      for I := 1 to 20 do
        if not Terminated then
          Sleep(100);
    end;
  finally
    Udp.Free;
  end;
end;

{ TLinkServer }

constructor TLinkServer.Create(const AApp, AName, AId: string);
begin
  inherited Create;
  FApp := AApp;
  FName := AName;
  FId := AId;
  FReserve := LINK_RESERVE;
  FAnnouncing := True;
  FBroadcasting := True;
  FLock := TCriticalSection.Create;
  FLog := TStringList.Create;
  FTokens := TStringList.Create;
  FClientTicks := TDictionary<string, UInt64>.Create;
  FOffers := TStringList.Create;
  FBooksScan := TCriticalSection.Create;
  FTicketFrom := TDictionary<string, Integer>.Create;
  FSessions := TObjectDictionary<string, TLinkSession>.Create([doOwnsValues]);
  FStatus := '{"busy":false}';
end;

destructor TLinkServer.Destroy;
begin
  Stop;
  FTokens.Free;
  FClientTicks.Free;
  FOffers.Free;
  FTicketFrom.Free;
  FSessions.Free;
  FBooksScan.Free;
  FLog.Free;
  FLock.Free;
  inherited;
end;

function TLinkServer.Start: string;
var
  P: Integer;
  B: TIdSocketHandle;
begin
  Stop;
  FHttp := TIdHTTPServer.Create(nil);
  FHttp.OnCommandGet := CommandGet;
  FHttp.OnCreatePostStream := CreatePostStream;
  FHttp.OnConnect := Connected;
  FHttp.ParseParams := True;
  FHttp.KeepAlive := False;
  // not without end (zip 659)
  FHttp.MaxConnections := LINK_CONNECTIONS;
  for P := LINK_HTTP_PORT to LINK_HTTP_PORT + 9 do
  begin
    try
      FHttp.Bindings.Clear;
      B := FHttp.Bindings.Add;
      B.IP := '0.0.0.0';
      B.Port := P;
      B.IPVersion := Id_IPv4;
      FHttp.Active := True;
      FPort := P;
      Break;
    except
      FHttp.Active := False;
    end;
  end;
  if FPort = 0 then
  begin
    FreeAndNil(FHttp);
    Exit(Format('link: no free port from %d to %d - BookManager and EpubReader cannot connect',
      [LINK_HTTP_PORT, LINK_HTTP_PORT + 9]));
  end;
  FAnnouncer := TLinkAnnouncer.Create(Self);
  Result := Format('link: BookManager and EpubReader can connect (port %d; found by itself on the network, ' +
    'UDP %d)', [FPort, LINK_DISCOVERY_PORT]);
end;

procedure TLinkServer.Stop;
begin
  if FAnnouncer <> nil then
  begin
    FAnnouncer.Terminate;
    FAnnouncer.WaitFor;
    FreeAndNil(FAnnouncer);
  end;
  if FHttp <> nil then
  begin
    try
      FHttp.Active := False;
    except
      // stopping anyway
    end;
    FreeAndNil(FHttp);
  end;
  FPort := 0;
end;

procedure TLinkServer.Connected(AContext: TIdContext);
begin
  try
    AContext.Connection.IOHandler.RecvBufferSize := LINK_BUFFER;
    AContext.Connection.IOHandler.SendBufferSize := LINK_BUFFER;
    // a caller that says nothing more does not hold its thread for ever
    // (zip 659)
    AContext.Connection.IOHandler.ReadTimeout := LINK_READ_MS;
  except
    // Indy's defaults
  end;
end;

procedure TLinkServer.SetDirect(const AHosts: TArray<string>);
begin
  FLock.Enter;
  try
    FDirect := Copy(AHosts);
  finally
    FLock.Leave;
  end;
end;

function TLinkServer.Direct: TArray<string>;
begin
  FLock.Enter;
  try
    Result := Copy(FDirect);
  finally
    FLock.Leave;
  end;
end;

function TLinkServer.Announcement: string;
var
  O: TJSONObject;
  Nick: string;
begin
  O := TJSONObject.Create;
  try
    O.AddPair('link', TJSONNumber.Create(LINK_VERSION));
    O.AddPair('app', FApp);
    O.AddPair('name', FName);
    // the name to be shown by, when its owner gave one (zip 650)
    Nick := GetNick;
    if Nick <> '' then
      O.AddPair('nick', Nick);
    O.AddPair('id', FId);
    O.AddPair('port', TJSONNumber.Create(FPort));
    Result := O.ToJSON;
  finally
    O.Free;
  end;
end;

procedure TLinkServer.SetFolders(const ABooks, AAudio, ACovers: string; const AOutputs: TArray<string>);
begin
  FLock.Enter;
  try
    FBooks := ABooks;
    FAudio := AAudio;
    FCovers := ACovers;
    FOutputs := Copy(AOutputs);
    // the list of /books is made again at the next call
    FBooksText := '';
    Inc(FBooksGeneration);
  finally
    FLock.Leave;
  end;
end;

procedure TLinkServer.SetStatus(const AJson: string);
begin
  FLock.Enter;
  try
    FStatus := AJson;
  finally
    FLock.Leave;
  end;
end;

procedure TLinkServer.AddLog(const ALine: string);
begin
  FLock.Enter;
  try
    FLog.Add(ALine);
    while FLog.Count > LOG_KEEP do
    begin
      FLog.Delete(0);
      Inc(FLogBase);
    end;
  finally
    FLock.Leave;
  end;
end;

procedure TLinkServer.SetTokens(const AText: string);
begin
  FLock.Enter;
  try
    FTokens.Text := AText;
  finally
    FLock.Leave;
  end;
end;

function TLinkServer.TokensText: string;
begin
  FLock.Enter;
  try
    Result := FTokens.Text;
  finally
    FLock.Leave;
  end;
end;

function TLinkServer.GetNick: string;
begin
  FLock.Enter;
  try
    Result := FNick;
  finally
    FLock.Leave;
  end;
end;

procedure TLinkServer.SetNick(const AValue: string);
begin
  FLock.Enter;
  try
    FNick := Trim(AValue);
  finally
    FLock.Leave;
  end;
end;

function TLinkServer.GetTakesTickets: Boolean;
begin
  FLock.Enter;
  try
    Result := FTakesTickets;
  finally
    FLock.Leave;
  end;
end;

procedure TLinkServer.SetTakesTickets(AValue: Boolean);
begin
  FLock.Enter;
  try
    FTakesTickets := AValue;
  finally
    FLock.Leave;
  end;
end;

procedure TLinkServer.SetOffers(const AText: string);
begin
  FLock.Enter;
  try
    FOffers.Text := AText;
  finally
    FLock.Leave;
  end;
end;

procedure TLinkServer.RefusePair;
begin
  FLock.Enter;
  try
    FPairCode := '';
    FPairRefused := True;
  finally
    FLock.Leave;
  end;
end;

function TLinkServer.ClientToTell(const AToken: string): string;
var
  I: Integer;
  Now_, Last: UInt64;
begin
  Result := '';
  if Length(AToken) < 16 then
    Exit;
  Now_ := TThread.GetTickCount64;
  FLock.Enter;
  try
    I := FTokens.IndexOfName(AToken);
    if I < 0 then
      Exit;
    if FClientTicks.TryGetValue(AToken, Last) and (Now_ - Last < LINK_CLIENT_EVERY_MS) then
      Exit;
    FClientTicks.AddOrSetValue(AToken, Now_);
    Result := FTokens.ValueFromIndex[I];
  finally
    FLock.Leave;
  end;
end;

{ TLinkSession }

constructor TLinkSession.Create;
begin
  inherited Create;
  Nonces := TDictionary<string, Byte>.Create;
end;

destructor TLinkSession.Destroy;
begin
  Nonces.Free;
  inherited;
end;

{ TLinkServer }

function TLinkServer.NewSession(const AClient: string): string;
var
  Key, Oldest: string;
  Pair: TPair<string, TLinkSession>;
  Gone: TArray<string>;
  Now, OldestTick: UInt64;
  Count: Integer;
begin
  Result := LinkNonce;
  Now := TThread.GetTickCount64;
  FLock.Enter;
  try
    // the ones unused too long go; of the caller's that no call has used
    // yet, the oldest beyond the newest LINK_SESSIONS_PENDING - 1 (this
    // one makes the last). One in use is never pushed out from here (zip
    // 745): /info is anybody's to ask
    Gone := nil;
    for Pair in FSessions do
      if Now - Pair.Value.Tick > UInt64(LINK_SESSION_LASTS) * 1000 then
        Gone := Gone + [Pair.Key];
    for Key in Gone do
      FSessions.Remove(Key);
    repeat
      Count := 0;
      Oldest := '';
      OldestTick := High(UInt64);
      for Pair in FSessions do
        if (Pair.Value.Client = AClient) and not Pair.Value.Proved then
        begin
          Inc(Count);
          if Pair.Value.Tick < OldestTick then
          begin
            OldestTick := Pair.Value.Tick;
            Oldest := Pair.Key;
          end;
        end;
      if (Count >= LINK_SESSIONS_PENDING) and (Oldest <> '') then
        FSessions.Remove(Oldest);
    until (Count < LINK_SESSIONS_PENDING) or (Oldest = '');
    FSessions.Add(Result, TLinkSession.Create);
    FSessions[Result].Client := AClient;
    FSessions[Result].Tick := Now;
  finally
    FLock.Leave;
  end;
end;

function TLinkServer.SessionToken(const ASession, AClient: string; out AErr: string): string;
var
  Session: TLinkSession;
  Now: UInt64;
begin
  Result := '';
  AErr := '';
  Now := TThread.GetTickCount64;
  FLock.Enter;
  try
    if not FSessions.TryGetValue(LowerCase(ASession), Session) or (Session.Client <> LowerCase(AClient)) then
    begin
      AErr := 'session gone';
      Exit;
    end;
    if Now - Session.Tick > UInt64(LINK_SESSION_LASTS) * 1000 then
    begin
      FSessions.Remove(LowerCase(ASession));
      AErr := 'session gone';
      Exit;
    end;
  finally
    FLock.Leave;
  end;
  // found by the caller's id, never by a name (12b). Nothing of the
  // session is changed here (zip 745): the proof is not checked yet
  Result := TokenOfClient(AClient);
  if Result = '' then
    AErr := 'not paired';
end;

function TLinkServer.SessionUse(const ASession, AClient, ANonce: string; out AErr: string): Boolean;
var
  Session: TLinkSession;
  Pair: TPair<string, TLinkSession>;
  Key, Oldest: string;
  Now, OldestTick: UInt64;
  Count: Integer;
begin
  Result := False;
  AErr := '';
  Key := LowerCase(ASession);
  Now := TThread.GetTickCount64;
  FLock.Enter;
  try
    if not FSessions.TryGetValue(Key, Session) or (Session.Client <> LowerCase(AClient)) then
    begin
      AErr := 'session gone';
      Exit;
    end;
    if ANonce <> '' then
    begin
      if Session.Nonces.ContainsKey(LowerCase(ANonce)) then
      begin
        AErr := 'used again';
        Exit;
      end;
      // one caller does not fill this program's memory: proved again
      if Session.Nonces.Count >= LINK_SESSION_NONCES_MAX then
      begin
        FSessions.Remove(Key);
        AErr := 'session gone';
        Exit;
      end;
      // looked for and kept under the one lock: of two copies of a call
      // sent at once, one finds it here
      Session.Nonces.Add(LowerCase(ANonce), 0);
    end;
    Session.Tick := Now;
    if not Session.Proved then
    begin
      Session.Proved := True;
      // one more in use: the caller's oldest in use beyond the newest
      // LINK_SESSIONS_PER_CLIENT go - never this one
      repeat
        Count := 0;
        Oldest := '';
        OldestTick := High(UInt64);
        for Pair in FSessions do
          if Pair.Value.Proved and (Pair.Value.Client = Session.Client) then
          begin
            Inc(Count);
            if (Pair.Key <> Key) and (Pair.Value.Tick < OldestTick) then
            begin
              OldestTick := Pair.Value.Tick;
              Oldest := Pair.Key;
            end;
          end;
        if (Count > LINK_SESSIONS_PER_CLIENT) and (Oldest <> '') then
          FSessions.Remove(Oldest);
      until (Count <= LINK_SESSIONS_PER_CLIENT) or (Oldest = '');
    end;
    Result := True;
  finally
    FLock.Leave;
  end;
end;

function TLinkServer.CallToken(ARequestInfo: TIdHTTPRequestInfo; out AErr: string): string;
var
  H: TIdHeaderList;
  Session, Client, Nonce, Proof, Target, Want, Raw: string;
  First, Last: Integer;
begin
  Result := '';
  AErr := '';
  try
    H := ARequestInfo.RawHeaders;
    Session := H.Values['X-Link-Session'];
    if Session <> '' then
    begin
      Client := LowerCase(SafeClient(H.Values['X-Link-Id']));
      Nonce := H.Values['X-Link-Nonce'];
      Proof := LowerCase(H.Values['X-Link-Proof']);
      // the target exactly as the request line has it ("GET /books?x
      // HTTP/1.1")
      Raw := ARequestInfo.RawHTTPCommand;
      First := Pos(' ', Raw);
      Last := Raw.LastIndexOf(' ') + 1;
      if (First > 0) and (Last > First) then
        Target := Copy(Raw, First + 1, Last - First - 1)
      else
      begin
        Target := ARequestInfo.Document;
        if ARequestInfo.QueryParams <> '' then
          Target := Target + '?' + ARequestInfo.QueryParams;
      end;
      if (Client = '') or not LinkIsNonce(Nonce) or (Length(Proof) <> 64) then
      begin
        AErr := 'not paired';
        Exit;
      end;
      // the session and the token only looked at first: a wrong proof
      // uses no nonce up and keeps no session alive (zip 745)
      Result := SessionToken(Session, Client, AErr);
      if Result = '' then
        Exit;
      Want := LinkCallProof(Result, Session, Nonce, ARequestInfo.Command, Target);
      if not SameSecret(Proof, Want) then
      begin
        Result := '';
        AErr := 'not paired';
        Exit;
      end;
      // the proof is good: the nonce looked for and kept in one step
      if not SessionUse(Session, Client, Nonce, AErr) then
        Result := '';
      Exit;
    end;
    // a player's /slice: in its address (a player sets no headers)
    Session := QueryValue(ARequestInfo, 'session');
    if (Session <> '') and SameText(ARequestInfo.Document, '/slice') then
    begin
      Client := LowerCase(SafeClient(QueryValue(ARequestInfo, 'id')));
      Proof := LowerCase(QueryValue(ARequestInfo, 'proof'));
      if (Client = '') or (Length(Proof) <> 64) then
      begin
        AErr := 'not paired';
        Exit;
      end;
      Result := SessionToken(Session, Client, AErr);
      if Result = '' then
        Exit;
      Want := LinkSliceProof(Result, Session, QueryValue(ARequestInfo, 'path'), QueryValue(ARequestInfo,
        'offset'), QueryValue(ARequestInfo, 'length'));
      if not SameSecret(Proof, Want) then
      begin
        Result := '';
        AErr := 'not paired';
      end
      // a slice has no nonce: the session is in use, and lasts again
      else if not SessionUse(Session, Client, '', AErr) then
        Result := '';
    end;
  except
    // (a target that is not text): refused
    Result := '';
    AErr := 'not paired';
  end;
end;

function TLinkServer.HeaderSessionToken(AHeaders: TIdHeaderList): string;
var
  Err: string;
begin
  Result := '';
  if AHeaders.Values['X-Link-Session'] = '' then
    Exit;
  Result := SessionToken(AHeaders.Values['X-Link-Session'], LowerCase(SafeClient(AHeaders.Values['X-Link-Id'])),
    Err);
end;

function TLinkServer.TokenOfClient(const AClient: string): string;
var
  I: Integer;
begin
  Result := '';
  if AClient = '' then
    Exit;
  FLock.Enter;
  try
    // the last pairing's: the one the program holds
    for I := FTokens.Count - 1 downto 0 do
      if (Length(FTokens.Names[I]) >= 16) and SameText(FTokens.ValueFromIndex[I], AClient) then
        Exit(FTokens.Names[I]);
  finally
    FLock.Leave;
  end;
end;

function TLinkServer.TokenOk(const AToken: string): Boolean;
begin
  if Length(AToken) < 16 then
    Exit(False);
  FLock.Enter;
  try
    Result := FTokens.IndexOfName(AToken) >= 0;
  finally
    FLock.Leave;
  end;
end;

function TLinkServer.UploadTarget(AHeaders: TIdHeaderList; const AToken: string; out AFolder: string;
  out ASize: Int64; out AWhy: string): string;
var
  Kind, Name, Dir, Base, Folder: string;
  Free: Int64;
  N: Integer;
begin
  Result := '';
  AFolder := '';
  ASize := StrToInt64Def(AHeaders.Values['X-Link-Size'], -1);
  AWhy := '';
  if not TokenOk(AToken) then
  begin
    AWhy := 'not paired';
    Exit;
  end;
  Kind := LowerCase(AHeaders.Values['X-Link-Kind']);
  Name := SafeName(TNetEncoding.URL.Decode(AHeaders.Values['X-Link-Name']));
  Dir := SafeDir(TNetEncoding.URL.Decode(AHeaders.Values['X-Link-Dir']));
  if Name = '' then
  begin
    AWhy := 'no file name';
    Exit;
  end;
  if ASize < 0 then
  begin
    AWhy := 'no size given';
    Exit;
  end;
  FLock.Enter;
  try
    if Kind = 'book' then
      Base := FBooks
    else if Kind = 'audio' then
      Base := FAudio
    else if Kind = 'cover' then
      Base := FCovers
    else
      Base := '';
  finally
    FLock.Leave;
  end;
  if Base = '' then
  begin
    // a phone takes books only (no folder for audio or pictures)
    if (Kind = 'book') or (Kind = 'audio') or (Kind = 'cover') then
      AWhy := Format('%s takes no %s files', [FApp, Kind])
    else
      AWhy := 'not a book, audio or picture file';
    Exit;
  end;
  if LinkKindOf(Name) <> Kind then
  begin
    AWhy := Format('%s is not a %s file', [Name, Kind]);
    Exit;
  end;
  Folder := Base;
  if Dir <> '' then
    Folder := TPath.Combine(Base, Dir);
  ForceDirectories(Folder);
  // never fills the drive the builder works on
  Free := LinkFreeSpace(Folder);
  if (Free >= 0) and (ASize + FReserve > Free) then
  begin
    AWhy := Format('not enough space: %s needs %.1f GB, %.1f GB free and %.1f GB kept free on %s',
      [Name, ASize / 1E9, Free / 1E9, FReserve / 1E9, FApp]);
    Exit;
  end;
  // the same file there already: kept; another of that name: numbered
  Result := TPath.Combine(Folder, Name);
  N := 1;
  while FileExists(Result) and (TFile.GetSize(Result) <> ASize) do
  begin
    Inc(N);
    Result := TPath.Combine(Folder, Format('%s (%d)%s', [ChangeFileExt(Name, ''), N, ExtractFileExt(Name)]));
  end;
  AFolder := Folder;
end;

procedure TLinkServer.CreatePostStream(AContext: TIdContext; AHeaders: TIdHeaderList; var VPostStream: TStream);
var
  Target, Folder, Why, Token: string;
  Size: Int64;
  S: TLinkPartStream;
  R: TLinkRefusedStream;
begin
  // only an upload's body goes to a file (X-Link-Upload: /upload/check
  // sends the same headers with no body); other calls are small
  // - a few bytes of them kept, the rest dropped (zip 659: left to Indy,
  // all of whatever anybody sent was kept in memory)
  if AHeaders.Values['X-Link-Upload'] <> '1' then
  begin
    VPostStream := TLinkSmallStream.Create;
    Exit;
  end;
  // (link 2: its session looked at; the proof when the call has come)
  Token := AHeaders.Values['X-Link-Token'];
  if Token = '' then
    Token := HeaderSessionToken(AHeaders);
  Target := UploadTarget(AHeaders, Token, Folder, Size, Why);
  if Target = '' then
  begin
    R := TLinkRefusedStream.Create;
    R.Why := Why;
    VPostStream := R;
    Exit;
  end;
  try
    // written a megabyte at a time (a phone's storage is slow with small
    // writes)
    S := TLinkPartStream.Create(Target + '.part', fmCreate, LINK_BUFFER);
    S.PartName := Target + '.part';
    S.FinalName := Target;
    S.Kind := LowerCase(AHeaders.Values['X-Link-Kind']);
    S.Size := Size;
    S.Server := Self;
    S.Batch := AHeaders.Values['X-Link-Batch'];
    VPostStream := S;
  except
    on E: Exception do
    begin
      R := TLinkRefusedStream.Create;
      R.Why := 'cannot write ' + Target + ': ' + E.Message;
      VPostStream := R;
    end;
  end;
end;

function TLinkServer.MayGet(const APath, AToken: string; out AFull: string): Boolean;
var
  F, Full, Top, Id: string;
  I: Integer;
  IsLink: Boolean;
begin
  Result := False;
  AFull := '';
  // (a #0: the system reads a name to its first #0, ExtractFileExt the
  // whole text - "Notes.txt" + #0 + ".epub" was an .epub here and
  // Notes.txt to FileExists and TFileStream - zip 744)
  if (Pos(#0, APath) > 0) or not SameText(ExtractFileExt(APath), '.epub') then
    Exit;
  // the path whole, and from here on THIS text only - what is looked at
  // is what is opened (zip 744: FileExists and TFileStream had the path
  // as it came, with its ".." for the system to walk)
  Full := ExpandFileName(APath);
  if not FileExists(Full) then
    Exit;
  IsLink := LinkIsFileLink(Full);
  FLock.Enter;
  try
    if not IsLink then
      for F in FOutputs do
        if F <> '' then
        begin
          Top := IncludeTrailingPathDelimiter(ExpandFileName(F));
          if StartsText(Top, Full) and not LinkDotBelow(Top, Full) then
          begin
            AFull := Full;
            Exit(True);
          end;
        end;
    // offered to this caller (zip 441), from wherever it is
    Id := FTokens.Values[AToken];
    if Id <> '' then
      for I := 0 to FOffers.Count - 1 do
        if SameText(FOffers.Names[I], Id) and SameFileName(ExpandFileName(FOffers.ValueFromIndex[I]), Full) then
        begin
          AFull := Full;
          Exit(True);
        end;
  finally
    FLock.Leave;
  end;
end;

function TLinkServer.BooksText: string;
var
  Folders: TArray<string>;
  Generation, Turn: Integer;
  Fresh: Boolean;
  Books: TJSONArray;
  Seen: TStringList;
  Folder, Made: string;

  { The book AFile of the library folder AFolder into the list; one
    that is gone or cannot be read is left out. }
  procedure AddBook(const AFile, AFolder: string);
  var
    O: TJSONObject;
    Full: string;
  begin
    if not SameText(ExtractFileExt(AFile), '.epub') then
      Exit;
    // no book: a name that begins with a dot (a Mac's "._Title.epub"),
    // a file that is itself a link - what MayGet does not serve is not
    // listed (zip 744)
    if ExtractFileName(AFile).StartsWith('.') or LinkIsFileLink(AFile) then
      Exit;
    Full := ExpandFileName(AFile);
    if Seen.IndexOf(Full) >= 0 then
      Exit;
    O := TJSONObject.Create;
    try
      O.AddPair('path', AFile);
      O.AddPair('name', ExtractFileName(AFile));
      O.AddPair('folder', AFolder);
      O.AddPair('size', TJSONNumber.Create(TFile.GetSize(AFile)));
      O.AddPair('modified', DateToISO8601(TFile.GetLastWriteTime(AFile), False));
      // what a reader may do with it (zip 473, notes/Link-protocol.md
      // section 7): kept whole on the device (Download book) - "always"
      // or "never", more later; read from here by blocks. The owner's
      // own books: always, and streamed
      O.AddPair('downloadable', 'always');
      O.AddPair('streamable', TJSONBool.Create(True));
    except
      O.Free;
      Exit;
    end;
    Seen.Add(Full);
    Books.AddElement(O);
  end;

  { The books of ADir and, ADepth levels further, of its sub folders. A
    folder that cannot be read costs its own books, not the list (zip
    659: one such folder and /books answered 500). }
  procedure Walk(const ADir, AFolder: string; ADepth: Integer);
  var
    F, D: string;
  begin
    try
      for F in TDirectory.GetFiles(ADir) do
        AddBook(F, AFolder);
    except
      // not to be read: the next
    end;
    if ADepth <= 0 then
      Exit;
    try
      for D in TDirectory.GetDirectories(ADir) do
        // (not a folder whose name begins with a dot: .Trash-1000 - zip 744)
        if not ExtractFileName(D).StartsWith('.') then
          Walk(D, AFolder, ADepth - 1);
    except
      // not to be read: the next
    end;
  end;

begin
  FLock.Enter;
  try
    Fresh := (FBooksText <> '') and (TThread.GetTickCount64 - FBooksTick < LINK_BOOKS_MS);
    Result := FBooksText;
  finally
    FLock.Leave;
  end;
  if Fresh then
    Exit;
  FBooksScan.Enter;
  try
    // a walk the folders were set under is made again; the third is kept
    // whatever happened (somebody waits for a list)
    for Turn := 1 to 3 do
    begin
      // whoever waited here finds the list another caller just made
      FLock.Enter;
      try
        Fresh := (FBooksText <> '') and (TThread.GetTickCount64 - FBooksTick < LINK_BOOKS_MS);
        Result := FBooksText;
        Folders := Copy(FOutputs);
        Generation := FBooksGeneration;
      finally
        FLock.Leave;
      end;
      if Fresh then
        Break;
      Books := TJSONArray.Create;
      Seen := TStringList.Create;
      try
        Seen.CaseSensitive := False;
        Seen.Sorted := True;
        for Folder in Folders do
          if (Folder <> '') and TDirectory.Exists(Folder) then
            Walk(Folder, Folder, LINK_BOOKS_DEPTH);
        Made := Books.ToJSON;
      finally
        Seen.Free;
        Books.Free;
      end;
      Result := Made;
      FLock.Enter;
      try
        Fresh := (Generation = FBooksGeneration) or (Turn = 3);
        if Fresh then
        begin
          FBooksText := Made;
          FBooksTick := TThread.GetTickCount64;
        end;
      finally
        FLock.Leave;
      end;
      if Fresh then
        Break;
    end;
  finally
    FBooksScan.Leave;
  end;
end;

function TLinkServer.BooksJson(const AToken: string): string;
var
  A: TJSONArray;
  O: TJSONObject;
  F, Id: string;
  Offered: TArray<string>;
  I: Integer;
begin
  Offered := nil;
  FLock.Enter;
  try
    Id := FTokens.Values[AToken];
    if Id <> '' then
      for I := 0 to FOffers.Count - 1 do
        if SameText(FOffers.Names[I], Id) then
          Offered := Offered + [FOffers.ValueFromIndex[I]];
  finally
    FLock.Leave;
  end;
  // the books offered to this caller (zip 441) - never kept: they are
  // the caller's own
  A := TJSONArray.Create;
  try
    for F in Offered do
      if FileExists(F) then
      begin
        O := TJSONObject.Create;
        try
          O.AddPair('path', F);
          O.AddPair('name', ExtractFileName(F));
          O.AddPair('size', TJSONNumber.Create(TFile.GetSize(F)));
        except
          // gone since it was offered: left out
          O.Free;
          Continue;
        end;
        A.AddElement(O);
      end;
    // the books made: the list kept (BooksText, zip 659)
    Result := '{"books":' + BooksText + ',"offers":' + A.ToJSON + '}';
  finally
    A.Free;
  end;
end;

procedure TLinkServer.CommandGet(AContext: TIdContext; ARequestInfo: TIdHTTPRequestInfo;
  AResponseInfo: TIdHTTPResponseInfo);
var
  Doc, Token, Client, Code, Path, Kind, Final: string;
  O, B: TJSONObject;
  A: TJSONArray;
  From, I, Last: Integer;
  Offset, Size: Int64;
  F: TFileStream;
  Part: TLinkPartStream;
  Folder, Why, BooksDir, AudioDir: string;
  Ended: Boolean;
  Ticket, Named: string;
  // (zip 695: a link 2 pairing by ticket)
  NamedId, Secret, PairNonce: string;
  TicketOk: TLinkTicketCheck;
  Good: Boolean;
  // (zip 746: the minute a ticket was counted in, and whether its
  // address was counted too - for taking a good one back)
  TicketSince: TDateTime;
  TicketCounted: Boolean;
  Said: string;
  RequestEvent: TLinkRequestEvent;
  Took, WriteSecs: Double;
  Stats: string;
  ByeEvent: TLinkRequestEvent;
  ByeName: string;
  TakenEvent: TLinkTakenEvent;
  TakenId, TakenPath, TakenWhy: string;
  FlushWatch: TStopwatch;
  CodeEvent: TLinkPairCodeEvent;
  EndedEvent: TLinkPairEndedEvent;
  PairedEvent: TLinkPairedEvent;
  ReceivedEvent: TLinkReceivedEvent;
  // (not Last: CommandGet has an Integer Last for /log - E2004, zip 393)
  RangeLen, RangeFirst, RangeLast: Int64;
  Block: TMemoryStream;
  Window: TLinkWindowStream;
  ClientEvent: TLinkClientEvent;
  ClientId, ClientName, ClientFrom: string;
  // (zip 659)
  Shown: Boolean;
  Tick: UInt64;
  Caller: string;
  // (zip 690: /info's proof)
  ProofClient, Nonce, PairToken, Here: string;
  // (zip 692: why a link 2 call was refused)
  LinkErr: string;
  // (zip 697: the id a program pairing by code gave; not ClientId - a
  // closure queued above may hold that one)
  PairId, PairName: string;
  // (zip 744: the path MayGet looked at - the one /book and /slice open)
  Checked: string;
begin
  Doc := LowerCase(ARequestInfo.Document);
  Token := ARequestInfo.RawHeaders.Values['X-Link-Token'];
  // a player sets no headers: its address carries the token (/slice, zip
  // 391)
  if Token = '' then
    Token := QueryValue(ARequestInfo, 'token');
  // link 2 (zip 692, Link-protocol 12b): the call signed with a session -
  // the pairing's token it stands for (the token itself never sent)
  LinkErr := '';
  if Token = '' then
    Token := CallToken(ARequestInfo, LinkErr);
  // every call, for the debug log (a phone: did it reach us at all?)
  // (the events below are copied before they are queued: the server may
  // be freed before the queue runs - a phone's link ends with Done while
  // BookManager's calls are on their way; reading the freed server's
  // fields was an access violation, zip 360)
  // (no more than LINK_QUEUE_MOST of them wait for the main thread: the
  // rest are not told - calls that need no token came faster than a
  // window logs them, zip 659)
  if Assigned(FOnRequest) then
  begin
    if TInterlocked.Increment(GLinkQueued) > LINK_QUEUE_MOST then
      TInterlocked.Decrement(GLinkQueued)
    else
    begin
      Said := Format('%s %s from %s', [ARequestInfo.Command, LinkTidy(ARequestInfo.Document),
        ARequestInfo.RemoteIP]);
      RequestEvent := FOnRequest;
      TThread.Queue(nil,
        procedure
        begin
          TInterlocked.Decrement(GLinkQueued);
          RequestEvent(Said);
        end);
    end;
  end;
  // a paired program called: its program is told who (zip 424 - a reader
  // streaming BookManager's books), at most every few seconds; the
  // closure's own variables
  if Assigned(FOnClient) and (Token <> '') then
  begin
    ClientId := ClientToTell(Token);
    if ClientId <> '' then
    begin
      // one line, 80 characters: it is shown and kept in a settings file
      // (zip 659 - a line break in it made lines of the caller's own there)
      ClientName := LinkTidy(TNetEncoding.URL.Decode(ARequestInfo.RawHeaders.Values['X-Link-Client']));
      ClientFrom := ARequestInfo.RemoteIP;
      ClientEvent := FOnClient;
      TThread.Queue(nil,
        procedure
        begin
          ClientEvent(ClientId, ClientName, ClientFrom);
        end);
    end;
  end;
  try
    // who it is: no token needed
    if Doc = '/info' then
    begin
      O := TJSONObject.Create;
      O.AddPair('link', TJSONNumber.Create(LINK_VERSION));
      O.AddPair('app', FApp);
      O.AddPair('name', FName);
      // the name to be shown by (zip 650)
      if GetNick <> '' then
        O.AddPair('nick', GetNick);
      O.AddPair('id', FId);
      // link 2 (zip 690, Link-protocol 12a): the caller says who it is and
      // gives a nonce - the pairing is proved, bound to the address the
      // call came in on as this socket has it (never the Host header: a
      // relay passing a reader's nonce on gets a proof of the wrong address)
      ProofClient := LowerCase(SafeClient(QueryValue(ARequestInfo, 'client')));
      Nonce := QueryValue(ARequestInfo, 'nonce');
      if ProofClient <> '' then
      begin
        PairToken := '';
        if LinkIsNonce(Nonce) then
          PairToken := TokenOfClient(ProofClient);
        O.AddPair('paired', TJSONBool.Create(PairToken <> ''));
        if PairToken <> '' then
        begin
          Here := Format('%s:%d', [AContext.Binding.IP, AContext.Binding.Port]);
          O.AddPair('proof', LinkServerProof(PairToken, FId, ProofClient, Nonce, Here));
          // the calls' session (12b, zip 692)
          O.AddPair('session', NewSession(ProofClient));
          O.AddPair('lasts', TJSONNumber.Create(LINK_SESSION_LASTS));
        end;
      end
      else
        // link 1's: the token sent is good (taken until link 1 is turned
        // off - 12d; ReaderTVOS and ReaderVega ask so)
        O.AddPair('paired', TJSONBool.Create(TokenOk(Token)));
      // it takes a ticket of the link site in place of the code
      O.AddPair('ticket', TJSONBool.Create(Assigned(FTicketCheck) and TakesTickets));
      SendJson(AResponseInfo, O);
      Exit;
    end;
    // pairing: the builder shows a code, the program sends it back
    if Doc = '/pair' then
    begin
      Client := SafeClient(QueryValue(ARequestInfo, 'client'));
      if Client = '' then
        Client := ARequestInfo.RemoteIP;
      // its id (zip 697): its token is kept under it - a program's name is
      // anybody's, and the id is what link 2 proves a pairing by
      PairId := LowerCase(Trim(QueryValue(ARequestInfo, 'id')));
      if not LinkIsId(PairId) then
        PairId := '';
      Shown := False;
      Tick := TThread.GetTickCount64;
      // /pair needs no token, so anyone on the network can call it: a new
      // call never gives a fresh code (and five fresh guesses) while one
      // is still good, and after a code was ended by wrong codes none is
      // offered for a while - else the code is guessed by asking again
      I := 0;
      FLock.Enter;
      try
        // a wait long over is forgotten: the next wrong codes begin at
        // 30 s again (zip 659 - it only ever grew until a pairing worked)
        if (FPairBurnt > 0) and (Now > IncSecond(FPairBlockedUntil, LINK_PAIR_WAIT_MAX)) then
          FPairBurnt := 0;
        Ended := Now < FPairBlockedUntil;
        if Ended then
          I := SecondsBetween(FPairBlockedUntil, Now) + 1
        else if (FPairCode <> '') and (Now <= FPairUntil) then
        begin
          // the code offered is still good: it stays, with its wrong codes
          // - and is shown again only now and then (zip 659: every call
          // of anybody on the network opened a box)
          Client := FPairClient;
          Shown := Tick - FPairShownTick >= LINK_PAIR_SHOW_MS;
        end
        else
        begin
          FPairCode := NewPairCode;
          FPairClient := Client;
          FPairClientId := PairId;
          FPairUntil := IncMinute(Now, LINK_PAIR_MINUTES);
          FPairWrong := 0;
          FPairRefused := False;
          Shown := True;
        end;
        if Shown then
          FPairShownTick := Tick;
        Code := FPairCode;
      finally
        FLock.Leave;
      end;
      if Ended then
      begin
        SendError(AResponseInfo, 429, Format('too many wrong codes: ask again in %d s', [I]));
        Exit;
      end;
      if Shown and Assigned(FOnPairCode) then
      begin
        CodeEvent := FOnPairCode;
        TThread.Queue(nil,
          procedure
          begin
            CodeEvent(Client, Code);
          end);
      end;
      O := TJSONObject.Create;
      O.AddPair('ok', TJSONBool.Create(True));
      O.AddPair('message', 'Type the code ' + FApp + ' shows');
      SendJson(AResponseInfo, O);
      Exit;
    end;
    if Doc = '/pair/confirm' then
    begin
      Client := SafeClient(QueryValue(ARequestInfo, 'client'));
      Code := Trim(QueryValue(ARequestInfo, 'code'));
      PairId := '';
      Ended := False;
      FLock.Enter;
      try
        if FPairRefused then
          Why := 'the connection was refused on ' + FApp
        else if (FPairCode = '') or (Now > FPairUntil) then
        begin
          FPairCode := '';
          Why := 'no code is offered now: ask again';
        end
        else if not SameSecret(Code, FPairCode) then
        begin
          Inc(FPairWrong);
          Why := 'wrong code';
          if FPairWrong >= LINK_PAIR_TRIES then
          begin
            FPairCode := '';
            Ended := True;
            // the next code waits: 30 s, 1 min, 2 min ... an hour
            if FPairBurnt < 16 then
              Inc(FPairBurnt);
            FPairBlockedUntil := IncSecond(Now,
              Min(Int64(LINK_PAIR_WAIT) shl (FPairBurnt - 1), Int64(LINK_PAIR_WAIT_MAX)));
            Why := 'wrong code five times: ask again';
            if Client = '' then
              Client := FPairClient;
          end;
        end
        else
        begin
          Why := '';
          FPairCode := '';
          FPairBurnt := 0;
          // (zip 748: from the system's random source, not a GUID's digits)
          Token := LinkNonce;
          if Client = '' then
            Client := FPairClient;
          // kept under the id the program gave when it asked (zip 697),
          // else - a program from before - under its name
          PairId := FPairClientId;
          if PairId <> '' then
            FTokens.Add(Token + '=' + PairId)
          else
            FTokens.Add(Token + '=' + Client);
        end;
      finally
        FLock.Leave;
      end;
      if Ended and Assigned(FOnPairEnded) then
      begin
        EndedEvent := FOnPairEnded;
        if Assigned(EndedEvent) then
          TThread.Queue(nil,
            procedure
            begin
              EndedEvent(Client, 'wrong code five times');
            end);
      end;
      if Why <> '' then
      begin
        SendError(AResponseInfo, 403, Why);
        Exit;
      end;
      // what the token is kept under, and the name to show
      PairName := Client;
      if PairId = '' then
        PairId := Client;
      if Assigned(FOnPaired) then
      begin
        PairedEvent := FOnPaired;
        if Assigned(PairedEvent) then
          TThread.Queue(nil,
            procedure
            begin
              PairedEvent(PairId, PairName, Token);
            end);
      end;
      O := TJSONObject.Create;
      O.AddPair('ok', TJSONBool.Create(True));
      O.AddPair('token', Token);
      SendJson(AResponseInfo, O);
      Exit;
    end;
    // pairing without the code: a ticket of the link site, which says
    // whether the program is one of the same account's
    if Doc = '/pair/ticket' then
    begin
      TicketOk := FTicketCheck;
      if not Assigned(TicketOk) or not TakesTickets then
      begin
        SendError(AResponseInfo, 404, FApp + ' takes no tickets: pair with the code');
        Exit;
      end;
      Client := SafeClient(QueryValue(ARequestInfo, 'client'));
      Ticket := Trim(QueryValue(ARequestInfo, 'ticket'));
      Caller := ARequestInfo.RemoteIP;
      // what the site's tickets look like (64 characters): nothing else
      // is sent to it, and what is not sent counts for nothing (zip 659:
      // five lines of anything a minute kept everybody's tickets out)
      if Length(Ticket) <> 64 then
      begin
        SendError(AResponseInfo, 403, 'the ticket is not good');
        Exit;
      end;
      // link 2 (zip 695, Link-protocol 12c): the caller's nonce - it gets
      // a proof, never the token. (Looked at before the ticket is counted
      // - zip 746: what is not sent to the site counts for nothing)
      PairNonce := LowerCase(QueryValue(ARequestInfo, 'nonce'));
      if (PairNonce <> '') and not LinkIsNonce(PairNonce) then
      begin
        SendError(AResponseInfo, 403, 'the nonce is not one');
        Exit;
      end;
      // each ticket looked at is a call to the site: not without end -
      // LINK_TICKET_TRIES refused a minute for one address,
      // LINK_TICKET_TRIES_ALL for all of them. COUNTED HERE, BEFORE THE
      // SITE IS ASKED, and taken back below for a good one (zip 746: it
      // was counted when the site had answered - any number of tickets
      // sent at once were all under the limit, and all asked)
      TicketCounted := False;
      FLock.Enter;
      try
        if SecondsBetween(Now, FTicketSince) >= 60 then
        begin
          FTicketSince := Now;
          FTicketWrong := 0;
          FTicketFrom.Clear;
        end;
        TicketSince := FTicketSince;
        if not FTicketFrom.TryGetValue(Caller, I) then
          I := 0;
        Ended := (FTicketWrong >= LINK_TICKET_TRIES_ALL) or (I >= LINK_TICKET_TRIES);
        if not Ended then
        begin
          Inc(FTicketWrong);
          // (more addresses than are counted apart: the count of all
          // holds them)
          if FTicketFrom.ContainsKey(Caller) then
          begin
            FTicketFrom[Caller] := I + 1;
            TicketCounted := True;
          end
          else if FTicketFrom.Count < 64 then
          begin
            FTicketFrom.Add(Caller, 1);
            TicketCounted := True;
          end;
        end;
      finally
        FLock.Leave;
      end;
      if Ended then
      begin
        SendError(AResponseInfo, 429, 'too many tickets refused: wait a minute');
        Exit;
      end;
      Why := '';
      Named := '';
      NamedId := '';
      Secret := '';
      try
        Good := TicketOk(Ticket, Named, NamedId, Secret, Why);
      except
        on E: Exception do
        begin
          Good := False;
          Why := E.Message;
        end;
      end;
      if not Good then
      begin
        // (it is counted already)
        if Why = '' then
          Why := 'the ticket is not good';
        SendError(AResponseInfo, 403, Why);
        Exit;
      end;
      // a good ticket counts for nothing: taken back - unless the minute
      // it was counted in is over, and its counts with it
      FLock.Enter;
      try
        if FTicketSince = TicketSince then
        begin
          if FTicketWrong > 0 then
            Dec(FTicketWrong);
          if TicketCounted and FTicketFrom.TryGetValue(Caller, I) and (I > 0) then
            FTicketFrom[Caller] := I - 1;
        end;
      finally
        FLock.Leave;
      end;
      if PairNonce <> '' then
      begin
        // link 2: kept under the install id the SITE names (never what the
        // caller says - book-server.md 4.1), the token made from the
        // ticket's secret here as at the caller
        NamedId := LowerCase(SafeClient(NamedId));
        if (NamedId = '') or (Length(Secret) <> 64) then
        begin
          SendError(AResponseInfo, 403, 'the link site gave no secret for the ticket - it needs updating');
          Exit;
        end;
        Client := NamedId;
        PairName := SafeClient(Named);
        if PairName = '' then
          PairName := Client;
        Token := LinkTicketToken(Secret, FId, NamedId);
        FLock.Enter;
        try
          FTokens.Add(Token + '=' + Client);
        finally
          FLock.Leave;
        end;
        if Assigned(FOnPaired) then
        begin
          PairedEvent := FOnPaired;
          if Assigned(PairedEvent) then
            TThread.Queue(nil,
              procedure
              begin
                PairedEvent(Client, PairName, Token);
              end);
        end;
        O := TJSONObject.Create;
        O.AddPair('ok', TJSONBool.Create(True));
        O.AddPair('proof', LinkPairedProof(Token, PairNonce));
        SendJson(AResponseInfo, O);
        Exit;
      end;
      // link 1 (ReaderTVOS, ReaderVega until they are updated): the token
      // in the answer
      if Client = '' then
        Client := SafeClient(Named);
      if Client = '' then
        Client := ARequestInfo.RemoteIP;
      // (zip 748: from the system's random source, not a GUID's digits)
      Token := LinkNonce;
      FLock.Enter;
      try
        FTokens.Add(Token + '=' + Client);
      finally
        FLock.Leave;
      end;
      if Assigned(FOnPaired) then
      begin
        PairedEvent := FOnPaired;
        if Assigned(PairedEvent) then
          TThread.Queue(nil,
            procedure
            begin
              PairedEvent(Client, Client, Token);
            end);
      end;
      O := TJSONObject.Create;
      O.AddPair('ok', TJSONBool.Create(True));
      O.AddPair('token', Token);
      SendJson(AResponseInfo, O);
      Exit;
    end;
    // everything else: paired programs only
    if not TokenOk(Token) then
    begin
      // a link 2 call's own reason: "session gone" is asked for again
      // (12b)
      if LinkErr <> '' then
        SendError(AResponseInfo, 401, LinkErr)
      else
        SendError(AResponseInfo, 401, 'not paired - pair with this ' + FApp + ' first');
      Exit;
    end;
    if Doc = '/space' then
    begin
      FLock.Enter;
      try
        BooksDir := FBooks;
        AudioDir := FAudio;
      finally
        FLock.Leave;
      end;
      O := TJSONObject.Create;
      B := TJSONObject.Create;
      B.AddPair('folder', BooksDir);
      B.AddPair('free', TJSONNumber.Create(LinkFreeSpace(BooksDir)));
      O.AddPair('books', B);
      B := TJSONObject.Create;
      B.AddPair('folder', AudioDir);
      B.AddPair('free', TJSONNumber.Create(LinkFreeSpace(AudioDir)));
      O.AddPair('audio', B);
      O.AddPair('reserve', TJSONNumber.Create(FReserve));
      SendJson(AResponseInfo, O);
      Exit;
    end;
    if Doc = '/books' then
    begin
      AResponseInfo.ContentType := 'application/json; charset=utf-8';
      AResponseInfo.ContentText := BooksJson(Token);
      Exit;
    end;
    if Doc = '/book' then
    begin
      Path := QueryValue(ARequestInfo, 'path');
      Offset := StrToInt64Def(QueryValue(ARequestInfo, 'offset'), 0);
      RangeLen := StrToInt64Def(QueryValue(ARequestInfo, 'length'), -1);
      if not MayGet(Path, Token, Checked) then
      begin
        SendError(AResponseInfo, 404, 'no such book');
        Exit;
      end;
      F := TFileStream.Create(Checked, fmOpenRead or fmShareDenyWrite);
      Size := F.Size;
      if (Offset < 0) or (Offset > Size) then
        Offset := 0;
      // a block of a streamed book (zip 391): exactly those bytes, held in
      // memory (at most LINK_RANGE_MAX)
      if RangeLen >= 0 then
      begin
        try
          RangeLen := Min(Min(RangeLen, Int64(LINK_RANGE_MAX)), Size - Offset);
          Block := TMemoryStream.Create;
          try
            F.Position := Offset;
            if RangeLen > 0 then
              Block.CopyFrom(F, RangeLen);
            Block.Position := 0;
          except
            Block.Free;
            raise;
          end;
        finally
          F.Free;
        end;
        AResponseInfo.ResponseNo := 200;
        AResponseInfo.ContentType := 'application/octet-stream';
        AResponseInfo.CustomHeaders.Values['X-Link-Size'] := IntToStr(Size);
        AResponseInfo.CustomHeaders.Values['X-Link-Offset'] := IntToStr(Offset);
        AResponseInfo.ContentStream := Block;
        AResponseInfo.ContentLength := Block.Size;
        AResponseInfo.FreeContentStream := True;
        Exit;
      end;
      // the book from there to its end, as a window that BEGINS there
      // (zip 659), as /slice has it. Indy sends a stream from its first
      // byte whatever its position (its IOHandler.Write - from memory,
      // not seen here): with the file itself a download taken up again
      // (offset > 0, TLinkClient.Download's .part) would get the book's
      // FIRST bytes for its last - the right size, the wrong content
      F.Free;
      Window := TLinkWindowStream.Create(Checked, Offset, Size - Offset);
      AResponseInfo.ResponseNo := 200;
      AResponseInfo.ContentType := 'application/epub+zip';
      AResponseInfo.CustomHeaders.Values['X-Link-Size'] := IntToStr(Size);
      AResponseInfo.CustomHeaders.Values['X-Link-Offset'] := IntToStr(Offset);
      AResponseInfo.ContentStream := Window;
      AResponseInfo.ContentLength := Size - Offset;
      AResponseInfo.FreeContentStream := True;
      Exit;
    end;
    // bytes N to N + L of a book as a file of its own - the audio stored in
    // it - with HTTP ranges: a TV's player streams it (zip 391)
    if Doc = '/slice' then
    begin
      Path := QueryValue(ARequestInfo, 'path');
      Offset := StrToInt64Def(QueryValue(ARequestInfo, 'offset'), -1);
      RangeLen := StrToInt64Def(QueryValue(ARequestInfo, 'length'), -1);
      if not MayGet(Path, Token, Checked) then
      begin
        SendError(AResponseInfo, 404, 'no such book');
        Exit;
      end;
      Size := TFile.GetSize(Checked);
      // (two numbers of a caller are never added before they are
      // checked: Offset + RangeLen wrapped round for a huge offset and
      // passed - zip 659)
      if (Offset < 0) or (RangeLen <= 0) or (Offset > Size) or (RangeLen > Size - Offset) then
      begin
        SendError(AResponseInfo, 416, 'no such part of the book');
        Exit;
      end;
      // (a type's own characters only: it goes into a header - zip 659)
      Kind := SafeType(QueryValue(ARequestInfo, 'type'));
      AResponseInfo.ContentType := Kind;
      AResponseInfo.CustomHeaders.Values['Accept-Ranges'] := 'bytes';
      // the part asked for: a window that ends where it ends (Indy sends a
      // stream to its end)
      if ParseByteRange(ARequestInfo.RawHeaders.Values['Range'], RangeLen, RangeFirst, RangeLast) then
      begin
        Window := TLinkWindowStream.Create(Checked, Offset + RangeFirst, RangeLast - RangeFirst + 1);
        AResponseInfo.ResponseNo := 206;
        AResponseInfo.CustomHeaders.Values['Content-Range'] := Format('bytes %d-%d/%d', [RangeFirst, RangeLast,
          RangeLen]);
        AResponseInfo.ContentLength := RangeLast - RangeFirst + 1;
      end
      else
      begin
        Window := TLinkWindowStream.Create(Checked, Offset, RangeLen);
        AResponseInfo.ResponseNo := 200;
        AResponseInfo.ContentLength := RangeLen;
      end;
      AResponseInfo.ContentStream := Window;
      AResponseInfo.FreeContentStream := True;
      Exit;
    end;
    if Doc = '/upload/check' then
    begin
      Final := UploadTarget(ARequestInfo.RawHeaders, Token, Folder, Size, Why);
      if Final = '' then
      begin
        SendError(AResponseInfo, 507, Why);
        Exit;
      end;
      O := TJSONObject.Create;
      O.AddPair('ok', TJSONBool.Create(True));
      O.AddPair('file', Final);
      O.AddPair('there', TJSONBool.Create(FileExists(Final)));
      SendJson(AResponseInfo, O);
      Exit;
    end;
    if Doc = '/upload' then
    begin
      if ARequestInfo.PostStream is TLinkRefusedStream then
      begin
        SendError(AResponseInfo, 507, TLinkRefusedStream(ARequestInfo.PostStream).Why);
        Exit;
      end;
      if not (ARequestInfo.PostStream is TLinkPartStream) then
      begin
        SendError(AResponseInfo, 400, 'no file sent');
        Exit;
      end;
      Part := TLinkPartStream(ARequestInfo.PostStream);
      Size := Part.Size;
      Final := Part.FinalName;
      Path := Part.PartName;
      Kind := Part.Kind;
      if Part.Seek(0, soEnd) <> Size then
      begin
        ARequestInfo.PostStream := nil;
        // (freed without Keep: its .part goes with it - zip 660)
        Part.Free;
        if FileExists(Path) then
          TFile.Delete(Path);
        SendError(AResponseInfo, 400, 'the file did not arrive whole');
        Exit;
      end;
      // for the log: how long the body took to come, and how much of that
      // was writing it (the rest is the network)
      Took := (TThread.GetTickCount64 - Part.FirstTick) / 1000;
      WriteSecs := Part.WriteMs / 1000;
      ARequestInfo.PostStream := nil;
      FlushWatch := TStopwatch.StartNew;
      // whole: it stays, to be put in place below
      Part.Keep := True;
      Part.Free;
      WriteSecs := WriteSecs + FlushWatch.Elapsed.TotalSeconds;
      if Assigned(FOnRequest) and (Took > 0) then
      begin
        // (its own variable: Said is captured by the call's first line,
        // which may not have run yet)
        Stats := Format('upload of %s: %.1f MB in %.1f s (%.1f MB/s); writing it took %.1f s of that (%.0f %%)',
          [ExtractFileName(Final), Size / 1E6, Took, Size / 1E6 / Took, WriteSecs, WriteSecs * 100 / Took]);
        RequestEvent := FOnRequest;
        TThread.Queue(nil,
          procedure
          begin
            RequestEvent(Stats);
          end);
      end;
      if FileExists(Final) then
        // the same file (same name and size): the new copy replaces it
        TFile.Delete(Final);
      TFile.Move(Path, Final);
      if Assigned(FOnReceived) then
      begin
        ReceivedEvent := FOnReceived;
        if Assigned(ReceivedEvent) then
          TThread.Queue(nil,
            procedure
            begin
              ReceivedEvent(Kind, Final);
            end);
      end;
      O := TJSONObject.Create;
      O.AddPair('ok', TJSONBool.Create(True));
      O.AddPair('file', Final);
      SendJson(AResponseInfo, O);
      Exit;
    end;
    // an offered book taken, or refused (zip 441)
    if Doc = '/taken' then
    begin
      Path := QueryValue(ARequestInfo, 'path');
      Why := QueryValue(ARequestInfo, 'error');
      TakenEvent := nil;
      FLock.Enter;
      try
        Named := FTokens.Values[Token];
        Good := False;
        for I := FOffers.Count - 1 downto 0 do
          if (Named <> '') and SameText(FOffers.Names[I], Named) and
            SameFileName(FOffers.ValueFromIndex[I], Path) then
          begin
            FOffers.Delete(I);
            Good := True;
          end;
        if Good then
          TakenEvent := FOnTaken;
      finally
        FLock.Leave;
      end;
      // its own copies (CLAUDE.md, queued closures)
      TakenId := Named;
      TakenPath := Path;
      TakenWhy := Why;
      if Assigned(TakenEvent) then
        TThread.Queue(nil,
          procedure
          begin
            TakenEvent(TakenId, TakenPath, TakenWhy);
          end);
      O := TJSONObject.Create;
      O.AddPair('ok', TJSONBool.Create(Good));
      SendJson(AResponseInfo, O);
      Exit;
    end;
    if Doc = '/bye' then
    begin
      // a paired program is closing: its name, for the event
      FLock.Enter;
      try
        Named := FTokens.Values[Token];
      finally
        FLock.Leave;
      end;
      // its own variables: RequestEvent and Said are captured by the
      // call's first queued line (a captured variable is shared)
      ByeEvent := FOnBye;
      ByeName := Named;
      if Assigned(ByeEvent) then
        TThread.Queue(nil,
          procedure
          begin
            ByeEvent(ByeName);
          end);
      O := TJSONObject.Create;
      O.AddPair('ok', TJSONBool.Create(True));
      SendJson(AResponseInfo, O);
      Exit;
    end;
    if Doc = '/status' then
    begin
      FLock.Enter;
      try
        AResponseInfo.ContentText := FStatus;
      finally
        FLock.Leave;
      end;
      AResponseInfo.ContentType := 'application/json; charset=utf-8';
      Exit;
    end;
    if Doc = '/log' then
    begin
      From := StrToIntDef(QueryValue(ARequestInfo, 'from'), 0);
      O := TJSONObject.Create;
      A := TJSONArray.Create;
      FLock.Enter;
      try
        if From < FLogBase then
          From := FLogBase;
        Last := FLogBase + FLog.Count;
        for I := From to Last - 1 do
          A.Add(FLog[I - FLogBase]);
      finally
        FLock.Leave;
      end;
      O.AddPair('from', TJSONNumber.Create(From));
      O.AddPair('next', TJSONNumber.Create(Last));
      O.AddPair('lines', A);
      SendJson(AResponseInfo, O);
      Exit;
    end;
    SendError(AResponseInfo, 404, 'no such call: ' + ARequestInfo.Document);
  except
    on E: Exception do
      SendError(AResponseInfo, 500, E.Message);
  end;
end;

{ TLinkFinder }

constructor TLinkFinder.Create;
var
  B: TIdSocketHandle;
begin
  inherited Create;
  FLock := TCriticalSection.Create;
  FSilent := TDictionary<string, Integer>.Create;
  FUdp := TIdUDPServer.Create(nil);
  FUdp.ThreadedEvent := True;
  FUdp.OnUDPRead := UdpRead;
  FUdp.BroadcastEnabled := True;
  B := FUdp.Bindings.Add;
  B.IP := '0.0.0.0';
  B.Port := LINK_DISCOVERY_PORT;
  B.IPVersion := Id_IPv4;
  // the reader and BookManager on one machine both listen
  B.ReuseSocket := rsTrue;
  // ... on a Mac too (zip 738 - the owner 2026-12-07 14:58, the Steam
  // reader beside BookManager on the Mac mini: "NOT listening on UDP
  // 47820: Could not bind socket.", nothing heard)
  FUdp.OnBeforeBind := SharePort;
  try
    FUdp.Active := True;
    FState := Format('listening on UDP %d', [LINK_DISCOVERY_PORT]);
  except
    // the port taken without sharing: nothing is heard (a typed address
    // still works)
    on E: Exception do
      FState := Format('NOT listening on UDP %d: %s', [LINK_DISCOVERY_PORT, E.Message]);
  end;
end;

procedure TLinkFinder.SetListening(AOn: Boolean);
begin
  if FUdp.Active = AOn then
    Exit;
  try
    FUdp.Active := AOn;
    if AOn then
      FState := Format('listening on UDP %d', [LINK_DISCOVERY_PORT])
    else
      FState := Format('not listening on UDP %d (paused)', [LINK_DISCOVERY_PORT]);
  except
    on E: Exception do
      FState := Format('NOT listening on UDP %d: %s', [LINK_DISCOVERY_PORT, E.Message]);
  end;
end;

procedure TLinkFinder.SharePort(AHandle: TIdSocketHandle);
{$IFDEF MACOS}
const
  // <sys/socket.h> on Darwin (macOS and iOS)
  SO_REUSEPORT_DARWIN = $0200;
{$ENDIF}
begin
  {$IFDEF MACOS}
  try
    AHandle.SetSockOpt(Id_SOL_SOCKET, SO_REUSEPORT_DARWIN, Id_SO_True);
  except
    // not shared: the bind says so when the port is taken
  end;
  {$ENDIF}
end;

destructor TLinkFinder.Destroy;
begin
  // the watcher calls Heard: gone before the list and its lock
  Watch(nil);
  try
    FUdp.Active := False;
  except
    // ending anyway
  end;
  FUdp.Free;
  FSilent.Free;
  FLock.Free;
  inherited;
end;

procedure TLinkFinder.UdpRead(AThread: TIdUDPListenerThread; const AData: TIdBytes; ABinding: TIdSocketHandle);
var
  V: TJSONValue;
  P: TLinkPeer;
  ChangeEvent: TNotifyEvent;
  ByeEvent: TLinkRequestEvent;
  Said: string;
  I: Integer;
  Bye: Boolean;
begin
  // only what Watch hears (zip 438)
  if FIgnoreAnnouncements then
    Exit;
  V := TJSONObject.ParseJSONValue(BytesToString(AData, IndyTextEncoding_UTF8));
  try
    if not (V is TJSONObject) then
      Exit;
    P := Default(TLinkPeer);
    if not TJSONObject(V).TryGetValue<string>('id', P.Id) or (P.Id = '') then
      Exit;
    TJSONObject(V).TryGetValue<string>('app', P.App);
    TJSONObject(V).TryGetValue<string>('name', P.Name);
    TJSONObject(V).TryGetValue<string>('nick', P.Nick);
    TJSONObject(V).TryGetValue<string>('changes', P.Changes);
    TJSONObject(V).TryGetValue<Integer>('port', P.Port);
    // a stranger's words (zip 660): one line each, 80 characters, and no
    // '=' in what is kept name=value a line
    P.Id := LinkTidy(P.Id).Replace('=', '_');
    P.App := LinkTidy(P.App);
    P.Name := LinkTidy(P.Name).Replace('=', '_');
    P.Nick := LinkTidy(P.Nick);
    P.Changes := LinkTidy(P.Changes);
    if (P.Id = '') or (P.Port < 0) or (P.Port > 65535) then
      Exit;
    Bye := False;
    TJSONObject(V).TryGetValue<Boolean>('bye', Bye);
    P.Host := ABinding.PeerIP;
    P.Seen := Now;
    // a BookManager has no server (port 0): heard all the same (a phone
    // answers it directly)
    if (P.Port = 0) and (P.App <> LINK_APP_MANAGER) then
      Exit;
  finally
    V.Free;
  end;
  // goodbye: out of the list at once, and said
  if Bye then
  begin
    FLock.Enter;
    try
      // (only from the address it is heard at - zip 660: anybody's
      // goodbye took a BookManager's books away)
      for I := High(FPeers) downto 0 do
        if (FPeers[I].Id = P.Id) and (FPeers[I].Host = P.Host) then
          Delete(FPeers, I, 1);
    finally
      FLock.Leave;
    end;
    ByeEvent := FOnBye;
    if Assigned(ByeEvent) then
    begin
      Said := Format('%s "%s"', [P.App, P.Name]);
      TThread.Queue(nil,
        procedure
        begin
          ByeEvent(Said);
        end);
    end;
    ChangeEvent := FOnChange;
    if Assigned(ChangeEvent) then
      TThread.Queue(nil,
        procedure
        begin
          ChangeEvent(nil);
        end);
    Exit;
  end;
  Heard(P, 'an announcement from ' + P.Host);
end;

procedure TLinkFinder.Heard(const APeer: TLinkPeer; const AHow: string);
var
  ChangeEvent: TNotifyEvent;
  HeardEvent: TLinkRequestEvent;
  Said: string;
  I, Times: Integer;
  Changed: Boolean;
  P: TLinkPeer;
begin
  P := APeer;
  Changed := True;
  FLock.Enter;
  try
    // an announcement from an address asked and not reached: a late one
    // (zip 842)
    if (P.Answered = 0) and FSilent.TryGetValue(P.Host, Times) and (Times >= WATCH_SILENT) then
      Exit;
    I := 0;
    while (I <= High(FPeers)) and (FPeers[I].Id <> P.Id) do
      Inc(I);
    if I <= High(FPeers) then
    begin
      // the same id from ANOTHER address while the first is still heard is
      // not taken (zip 660): an id and a name are anybody's to say, and a
      // reader calls the address heard last with its token. One that
      // moved is heard again when the old address has gone silent
      if (FPeers[I].Host <> P.Host) and (SecondsBetween(Now, FPeers[I].Seen) <= LINK_GONE_SECONDS) then
        Exit;
      // heard before: a change only when it moved (or is shown by another
      // name now - zip 650), or its libraries are others (zip 854)
      Changed := (FPeers[I].Host <> P.Host) or (FPeers[I].Port <> P.Port) or (FPeers[I].Nick <> P.Nick) or
        (FPeers[I].Changes <> P.Changes);
      if P.Answered = 0 then
        P.Answered := FPeers[I].Answered;
      FPeers[I] := P;
    end
    else
    begin
      FPeers := FPeers + [P];
      // the first time: for the log (copied - see ChangeEvent)
      HeardEvent := FOnFirstHeard;
      if Assigned(HeardEvent) then
      begin
        Said := Format('%s "%s" (%s:%d), first heard - %s', [P.App, P.Name, P.Host, P.Port, AHow]);
        TThread.Queue(nil,
          procedure
          begin
            HeardEvent(Said);
          end);
      end;
    end;
  finally
    FLock.Leave;
  end;
  if Changed and Assigned(FOnChange) then
  begin
    // copied: the finder may be freed before the queue runs (a phone's
    // link ends with Done; zip 360)
    ChangeEvent := FOnChange;
    if Assigned(ChangeEvent) then
      TThread.Queue(nil,
        procedure
        begin
          ChangeEvent(nil);
        end);
  end;
end;

procedure TLinkFinder.Reached(const AHost: string; AYes: Boolean);
var
  ChangeEvent: TNotifyEvent;
  I, Times: Integer;
  Gone: Boolean;
begin
  Gone := False;
  FLock.Enter;
  try
    if AYes then
      FSilent.Remove(AHost)
    else
    begin
      if not FSilent.TryGetValue(AHost, Times) then
        Times := 0;
      Inc(Times);
      FSilent.AddOrSetValue(AHost, Times);
      if Times >= WATCH_SILENT then
        for I := High(FPeers) downto 0 do
          if FPeers[I].Host = AHost then
          begin
            Delete(FPeers, I, 1);
            Gone := True;
          end;
    end;
  finally
    FLock.Leave;
  end;
  // (copied: as Heard's)
  ChangeEvent := FOnChange;
  if Gone and Assigned(ChangeEvent) then
    TThread.Queue(nil,
      procedure
      begin
        ChangeEvent(nil);
      end);
end;

function TLinkFinder.Peers: TLinkPeerArray;
var
  P: TLinkPeer;
begin
  Result := nil;
  FLock.Enter;
  try
    for P in FPeers do
      if SecondsBetween(Now, P.Seen) <= LINK_GONE_SECONDS then
        Result := Result + [P];
    FPeers := Copy(Result);
  finally
    FLock.Leave;
  end;
end;

procedure TLinkFinder.Watch(const AHosts: TArray<string>);
var
  W: TThread;
  Hosts: TArray<string>;
  Refused, Why, H: string;
begin
  // an address that is not one is never asked (zip 691)
  Hosts := nil;
  Refused := '';
  for H in AHosts do
    if LinkAddressOk(H, Why) then
      Hosts := Hosts + [H]
    else
    begin
      if Refused <> '' then
        Refused := Refused + '; ';
      Refused := Refused + Format('"%s" not asked - %s', [LinkTidy(H), Why]);
    end;
  W := FWatcher;
  FWatcher := nil;
  if W <> nil then
  begin
    // its call is cut (TerminatedSet); it queues, never waits on this
    // thread, so waiting for it here cannot lock
    W.Terminate;
    W.WaitFor;
    W.Free;
  end;
  FLock.Enter;
  try
    // counted anew: only an address being asked can be found silent
    FSilent.Clear;
    if Length(Hosts) = 0 then
      FWatchNote := Refused
    else
    begin
      FWatchNote := 'asking ' + string.Join(', ', Hosts);
      if Refused <> '' then
        FWatchNote := FWatchNote + '; ' + Refused;
    end;
  finally
    FLock.Leave;
  end;
  if Length(Hosts) > 0 then
    FWatcher := TLinkWatcher.Create(Self, Hosts);
end;

function TLinkFinder.WatchNote: string;
begin
  FLock.Enter;
  try
    Result := FWatchNote;
  finally
    FLock.Leave;
  end;
end;

procedure TLinkFinder.SetWatchNote(const ANote: string);
var
  Changed: Boolean;
  ChangeEvent: TNotifyEvent;
begin
  FLock.Enter;
  try
    Changed := FWatchNote <> ANote;
    FWatchNote := ANote;
  finally
    FLock.Leave;
  end;
  // the panel shows it: told as a change (copied - zip 360)
  ChangeEvent := FOnChange;
  if Changed and Assigned(ChangeEvent) then
    TThread.Queue(nil,
      procedure
      begin
        ChangeEvent(nil);
      end);
end;

{ TLinkWatcher }

constructor TLinkWatcher.Create(AFinder: TLinkFinder; const AHosts: TArray<string>);
begin
  FFinder := AFinder;
  FHosts := Copy(AHosts);
  SetLength(FPorts, Length(FHosts));
  FLock := TCriticalSection.Create;
  FreeOnTerminate := False;
  inherited Create(False);
end;

destructor TLinkWatcher.Destroy;
begin
  // stops and waits first (TerminatedSet uses the lock)
  inherited;
  FLock.Free;
end;

procedure TLinkWatcher.TerminatedSet;
begin
  inherited;
  FLock.Enter;
  try
    if FHttp <> nil then
    try
      FHttp.Disconnect;
    except
      // ending anyway
    end;
  finally
    FLock.Leave;
  end;
end;

procedure TLinkWatcher.Execute;
var
  I, K: Integer;
  Notes: TArray<string>;
  Note: string;
begin
  while not Terminated do
  begin
    Notes := nil;
    for I := 0 to High(FHosts) do
    begin
      if Terminated then
        Break;
      Note := Ask(I);
      Notes := Notes + [Note];
    end;
    if Terminated then
      Break;
    FFinder.SetWatchNote(string.Join('; ', Notes));
    for K := 1 to WATCH_EVERY_MS div 100 do
      if not Terminated then
        Sleep(100);
  end;
end;

function TLinkWatcher.GetInfo(const AHost: string; APort: Integer): TJSONObject;
var
  Http: TIdHTTP;
  Answer: TStringStream;
  Capped: TLinkGrowStream;
  S: string;
  V: TJSONValue;
begin
  Result := nil;
  S := '';
  Http := TIdHTTP.Create(nil);
  Answer := TStringStream.Create('', TEncoding.UTF8);
  // (never sized by what the other end says, never more than /info is -
  // zip 660)
  Capped := TLinkGrowStream.Create(Answer);
  Capped.Limit := LINK_INFO_MAX;
  try
    Http.ConnectTimeout := WATCH_CONNECT_MS;
    Http.ReadTimeout := WATCH_READ_MS;
    Http.HandleRedirects := False;
    FLock.Enter;
    try
      FHttp := Http;
    finally
      FLock.Leave;
    end;
    try
      if Terminated then
        Exit;
      // into a stream: UTF-8 whatever the answer's header says (as
      // TLinkClient.GetJson)
      Http.Get(Format('http://%s:%d/info', [AHost, APort]), Capped);
      S := Answer.DataString;
    finally
      FLock.Enter;
      try
        FHttp := nil;
      finally
        FLock.Leave;
      end;
    end;
  finally
    Capped.Free;
    Answer.Free;
    Http.Free;
  end;
  V := TJSONObject.ParseJSONValue(S);
  if V is TJSONObject then
    Result := TJSONObject(V)
  else
    V.Free;
end;

function TLinkWatcher.Ask(AIndex: Integer): string;
var
  Host, App, Others, Why: string;
  Fixed, K, P: Integer;
  Ports: TArray<Integer>;
  O: TJSONObject;
  Peer: TLinkPeer;
  Found: Boolean;
begin
  Host := Trim(FHosts[AIndex]);
  // 'host:port' (one colon: no IPv6 here)
  Fixed := 0;
  K := Host.LastIndexOf(':');
  if (K > 0) and (Host.IndexOf(':') = K) then
  begin
    Fixed := StrToIntDef(Copy(Host, K + 2, MaxInt), 0);
    if (Fixed > 0) and (Fixed < 65536) then
      Host := Copy(Host, 1, K)
    else
      Fixed := 0;
  end;
  if Fixed > 0 then
    Ports := [Fixed]
  else
  begin
    // the port it answered on last, first; then the rest of the ten
    Ports := nil;
    if FPorts[AIndex] > 0 then
      Ports := [FPorts[AIndex]];
    for P := LINK_HTTP_PORT to LINK_HTTP_PORT + 9 do
      if P <> FPorts[AIndex] then
        Ports := Ports + [P];
  end;
  Others := '';
  for P in Ports do
  begin
    if Terminated then
      Exit('');
    try
      O := GetInfo(Host, P);
    except
      on E: Exception do
      begin
        // nobody on that port (the host is there): the next one. Another
        // program's HTTP answering 404: the next one too
        if (E is EIdSocketError) and (EIdSocketError(E).LastError = Id_WSAECONNREFUSED) then
          Continue;
        if E is EIdHTTPProtocolException then
          Continue;
        // not reached at all (asleep, another network, the name not
        // known): no use trying the other ports this round. Connected and
        // no answer in time is a busy one, not one gone (zip 842)
        if not (E is EIdReadTimeout) and not Terminated then
          FFinder.Reached(Host, False);
        // (Indy's text has a line break in it: one line here)
        Why := Trim(StringReplace(StringReplace(E.Message, #13, ' ', [rfReplaceAll]), #10, ' ',
          [rfReplaceAll]));
        Why := StringReplace(Why, '  ', ' ', [rfReplaceAll]);
        // iOS refuses a local address until its "local network" question
        // is answered Allow (2026-11-28 10:48: "No route to host", then a
        // timeout, then the answer 47 s later)
        if Pos('No route to host', Why) > 0 then
          Why := Why + ' - on an iPhone or iPad: has EpubReader been allowed the local network? ' +
            '(Settings > Privacy & Security > Local Network)';
        Exit(Format('%s does not answer (%s)', [Host, Why]));
      end;
    end;
    if O = nil then
      Continue;
    Found := False;
    Peer := Default(TLinkPeer);
    try
      App := '';
      O.TryGetValue<string>('app', App);
      O.TryGetValue<string>('id', Peer.Id);
      O.TryGetValue<string>('name', Peer.Name);
      O.TryGetValue<string>('nick', Peer.Nick);
      O.TryGetValue<string>('changes', Peer.Changes);
      // as an announcement's (zip 660)
      App := LinkTidy(App);
      Peer.Id := LinkTidy(Peer.Id).Replace('=', '_');
      Peer.Name := LinkTidy(Peer.Name).Replace('=', '_');
      Peer.Nick := LinkTidy(Peer.Nick);
      Peer.Changes := LinkTidy(Peer.Changes);
      if (App = LINK_APP_MANAGER) and (Peer.Id <> '') then
        Found := True
      else
        // EpubBuilder on the same computer, say: not this
        Others := Trim(Others + Format(' %s on port %d', [App, P]));
    finally
      O.Free;
    end;
    if not Found then
      Continue;
    Peer.App := App;
    Peer.Host := Host;
    Peer.Port := P;
    Peer.Seen := Now;
    Peer.Answered := Peer.Seen;
    FPorts[AIndex] := P;
    FFinder.Reached(Host, True);
    FFinder.Heard(Peer, 'answered at the address asked');
    Exit(Format('BookManager "%s" answers at %s:%d', [Peer.Name, Host, P]));
  end;
  // the machine is there (the ports refused): its announcements count
  FFinder.Reached(Host, True);
  if Fixed > 0 then
    Result := Format('no BookManager answers at %s:%d', [Host, Fixed])
  else
    Result := Format('no BookManager answers at %s (ports %d - %d)', [Host, LINK_HTTP_PORT, LINK_HTTP_PORT + 9]);
  if Others <> '' then
    Result := Result + ' - there: ' + Others;
end;

{ TLinkClient }

constructor TLinkClient.Create(const AHost: string; APort: Integer; const AClient, AToken: string);
begin
  inherited Create;
  FHost := AHost;
  FPort := APort;
  FClient := AClient;
  FToken := AToken;
  FConnectTimeout := LINK_CONNECT_MS;
  FNeedLink := LINK_PROOF_VERSION;
  FReadTimeout := 60000;
  FLock := TCriticalSection.Create;
end;

destructor TLinkClient.Destroy;
begin
  FLock.Free;
  inherited;
end;

function TLinkClient.NewHttp(AToken: Boolean): TIdHTTP;
begin
  Result := TIdHTTP.Create(nil);
  // a megabyte at a time both ways (books are hundreds of megabytes)
  Result.IOHandler := TIdIOHandlerStack.Create(Result);
  Result.IOHandler.RecvBufferSize := LINK_BUFFER;
  Result.IOHandler.SendBufferSize := LINK_BUFFER;
  Result.ConnectTimeout := FConnectTimeout;
  Result.ReadTimeout := FReadTimeout;
  // (link 2: never - the call is signed, Sign)
  if AToken and (FMyId = '') then
    Result.Request.CustomHeaders.Values['X-Link-Token'] := FToken;
  // who calls (zip 436): a streaming reader is named on BookManager's
  // Reader tab by its list calls too, not only by its book blocks
  if FClient <> '' then
    Result.Request.CustomHeaders.Values['X-Link-Client'] := TNetEncoding.URL.Encode(FClient);
  Result.OnWork := Work;
  Result.OnWorkBegin := WorkBegin;
end;

procedure TLinkClient.Running(AHttp: TIdHTTP);
begin
  FLock.Enter;
  try
    FHttp := AHttp;
  finally
    FLock.Leave;
  end;
end;

procedure TLinkClient.Cancel;
begin
  FCancel := True;
  FLock.Enter;
  try
    // a blocked read or write ends when its socket is closed (also when
    // the builder went to sleep mid-transfer and nothing comes any more)
    if FHttp <> nil then
      try
        FHttp.Disconnect;
      except
        // closing anyway
      end;
  finally
    FLock.Leave;
  end;
end;

procedure TLinkClient.CheckCancel;
begin
  if FCancel then
    raise ELinkCancelled.Create('cancelled');
end;

procedure TLinkClient.Work(ASender: TObject; AWorkMode: TWorkMode; AWorkCount: Int64);
begin
  CheckCancel;
  if Assigned(FProgress) and (AWorkMode = FWorkMode) then
    FProgress(FOffset + AWorkCount, FTotal);
end;

procedure TLinkClient.WorkBegin(ASender: TObject; AWorkMode: TWorkMode; AWorkCountMax: Int64);
begin
  CheckCancel;
  // a download: the answer's length is what is left of the book
  if (FWorkMode = wmRead) and (AWorkMode = wmRead) and (AWorkCountMax > 0) then
    FTotal := FOffset + AWorkCountMax;
end;

{ The builder's message from an HTTP error's body. }
function ErrorText(E: EIdHTTPProtocolException): string;
var
  V: TJSONValue;
begin
  Result := E.Message;
  V := TJSONObject.ParseJSONValue(E.ErrorMessage);
  try
    if V is TJSONObject then
      TJSONObject(V).TryGetValue<string>('error', Result);
  finally
    V.Free;
  end;
end;

procedure TLinkClient.Sign(AHttp: TIdHTTP; const AMethod, ATarget: string);
begin
  if FMyId = '' then
    Exit;
  FSessionUsed := LinkSessionFor(FHost, FPort, FMyId, FToken, FPeerId);
  LinkSignHeaders(AHttp.Request.CustomHeaders, FMyId, FToken, FSessionUsed, AMethod, ATarget);
end;

function TLinkClient.SessionGone(E: Exception): Boolean;
begin
  Result := (FMyId <> '') and (E is EIdHTTPProtocolException) and
    (EIdHTTPProtocolException(E).ErrorCode = 401) and
    (Pos('session gone', ErrorText(EIdHTTPProtocolException(E))) > 0);
  if Result then
    LinkForgetSession(FPeerId, FMyId, FSessionUsed);
end;

procedure TLinkClient.UseLink2(const AMyId, APeerId: string);
begin
  FMyId := AMyId;
  FPeerId := APeerId;
end;

function TLinkClient.Failure(E: Exception): Exception;
begin
  // a link 2 session the server forgot: proved again at the next call
  SessionGone(E);
  if FCancel then
    Result := ELinkCancelled.Create('cancelled')
  else if E is EIdHTTPProtocolException then
    Result := ELinkError.Create(ErrorText(EIdHTTPProtocolException(E)))
  else if E is ELinkError then
    Result := ELinkError.Create(E.Message)
  else
    // no answer, connection lost, ...: where, and Indy's words
    Result := ELinkError.CreateFmt('%s:%d: %s', [FHost, FPort, E.Message]);
end;

function TLinkClient.GetJson(const APath: string; ALimit: Int64; AToken: Boolean): TJSONObject;
var
  H: TIdHTTP;
  S: string;
  V: TJSONValue;
  Answer: TStringStream;
  Capped: TLinkGrowStream;
  Again: Boolean;
begin
  S := '';
  Again := False;
  repeat
    CheckCancel;
    H := NewHttp(AToken);
    Answer := TStringStream.Create('', TEncoding.UTF8);
    // (never sized by what the other end says, never more than
    // LINK_ANSWER_MAX - zip 660; /info LINK_INFO_MAX)
    Capped := TLinkGrowStream.Create(Answer);
    Capped.Limit := ALimit;
    try
      Running(H);
      try
        // link 2: signed (zip 692)
        if AToken then
          Sign(H, 'GET', APath);
        // into a stream: UTF-8 whatever the answer's header says
        H.Get(Format('http://%s:%d%s', [FHost, FPort, APath]), Capped);
        S := Answer.DataString;
        Again := False;
      except
        on E: Exception do
          // a session the server forgot: proved again, the call once more
          // (12b)
          if not Again and SessionGone(E) then
            Again := True
          else
            raise Failure(E);
      end;
    finally
      Running(nil);
      Capped.Free;
      Answer.Free;
      H.Free;
    end;
  until not Again;
  V := TJSONObject.ParseJSONValue(S);
  if not (V is TJSONObject) then
  begin
    V.Free;
    raise ELinkError.Create('the builder''s answer is not JSON');
  end;
  Result := TJSONObject(V);
end;

function TLinkClient.PostJson(const APath: string): TJSONObject;
var
  H: TIdHTTP;
  Body, Answer: TStringStream;
  Capped: TLinkGrowStream;
  V: TJSONValue;
  Again: Boolean;
begin
  V := nil;
  Again := False;
  repeat
    CheckCancel;
    H := NewHttp;
    Body := TStringStream.Create('');
    Answer := TStringStream.Create('', TEncoding.UTF8);
    // (as GetJson's - zip 660)
    Capped := TLinkGrowStream.Create(Answer);
    Capped.Limit := LINK_ANSWER_MAX;
    try
      Running(H);
      try
        // link 2: signed (zip 692)
        Sign(H, 'POST', APath);
        H.Post(Format('http://%s:%d%s', [FHost, FPort, APath]), Body, Capped);
        Again := False;
      except
        on E: Exception do
          if not Again and SessionGone(E) then
            Again := True
          else
            raise Failure(E);
      end;
      if not Again then
        V := TJSONObject.ParseJSONValue(Answer.DataString);
    finally
      Running(nil);
      Capped.Free;
      Answer.Free;
      Body.Free;
      H.Free;
    end;
  until not Again;
  if not (V is TJSONObject) then
  begin
    V.Free;
    raise ELinkError.Create('the builder''s answer is not JSON');
  end;
  Result := TJSONObject(V);
end;

function TLinkClient.Info: TJSONObject;
begin
  // no token: whoever answers at this address would have it (zip 690)
  Result := GetJson('/info', LINK_INFO_MAX, False);
end;

function TLinkClient.Prove(const AMyId, AToken, APeerId: string; out AWhy: string): TLinkProof;
var
  Nonce, Got, Want, Id, Addr, Session: string;
  Version: Integer;
  O: TJSONObject;
begin
  AWhy := '';
  // the address called is the one the proof is checked against: a name
  // resolved first, its address called
  FHost := LinkIPv4Of(FHost);
  Nonce := LinkNonce;
  O := GetJson(Format('/info?client=%s&nonce=%s', [TNetEncoding.URL.Encode(LowerCase(AMyId)), Nonce]),
    LINK_INFO_MAX, False);
  try
    Version := O.GetValue<Integer>('link', 0);
    Id := O.GetValue<string>('id', '');
    // (a string only: anything else is no proof)
    Got := '';
    if O.GetValue('proof') is TJSONString then
      Got := TJSONString(O.GetValue('proof')).Value;
    // the calls' session (12b, zip 692) - kept once the proof is good
    Session := O.GetValue<string>('session', '');
  finally
    O.Free;
  end;
  Addr := Format('%s:%d', [FHost, FPort]);
  if Version < FNeedLink then
  begin
    AWhy := Format('speaks link %d - needs updating', [Version]);
    Exit(lkOldLink);
  end;
  Result := lkNotProved;
  if not SameText(Id, APeerId) then
    AWhy := Format('answers at %s as another id (%s)', [Addr, LinkTidy(Id)])
  else if Got = '' then
    AWhy := LINK_WHY_NO_PAIRING
  else
  begin
    Want := LinkServerProof(AToken, Id, AMyId, Nonce, Addr);
    if SameSecret(LowerCase(Got), Want) then
    begin
      Result := lkProved;
      if LinkIsNonce(Session) then
        LinkKeepSession(APeerId, AMyId, LowerCase(Session));
    end
    else
      AWhy := 'its proof is wrong for ' + Addr;
  end;
end;

procedure TLinkClient.Bye;
begin
  PostJson('/bye').Free;
end;

procedure TLinkClient.PairAsk(const AMyId: string);
var
  Id: string;
begin
  Id := '';
  if AMyId <> '' then
    Id := '&id=' + TNetEncoding.URL.Encode(LowerCase(AMyId));
  PostJson('/pair?client=' + TNetEncoding.URL.Encode(FClient) + Id).Free;
end;

function TLinkClient.PairConfirm(const ACode: string; const AMyId: string): string;
var
  O: TJSONObject;
  Id: string;
begin
  Id := '';
  if AMyId <> '' then
    Id := '&id=' + TNetEncoding.URL.Encode(LowerCase(AMyId));
  O := PostJson('/pair/confirm?client=' + TNetEncoding.URL.Encode(FClient) + Id + '&code=' +
    TNetEncoding.URL.Encode(Trim(ACode)));
  try
    Result := '';
    O.TryGetValue<string>('token', Result);
  finally
    O.Free;
  end;
  // (kept token=name a line: one line, no '=' - zip 660)
  Result := LinkTidy(Result).Replace('=', '_');
  if Result = '' then
    raise ELinkError.Create('no token in the builder''s answer');
  FToken := Result;
end;

function TLinkClient.PairTicket(const ATicket, ASecret, AMyId, APeerId: string): string;
var
  O: TJSONObject;
  Nonce, Proof, Sent: string;
begin
  // the ticket's secret is what makes the token: without it nothing is
  // asked (a site of before)
  if Length(ASecret) <> 64 then
    raise ELinkError.Create('the link site gave no secret with the ticket - it needs updating');
  Nonce := LinkNonce;
  O := PostJson('/pair/ticket?client=' + TNetEncoding.URL.Encode(FClient) + '&ticket=' +
    TNetEncoding.URL.Encode(Trim(ATicket)) + '&nonce=' + Nonce);
  try
    Proof := '';
    Sent := '';
    if O.GetValue('proof') is TJSONString then
      Proof := LowerCase(TJSONString(O.GetValue('proof')).Value);
    O.TryGetValue<string>('token', Sent);
  finally
    O.Free;
  end;
  // a token in the answer: a builder of link 1 (zip 695 - not taken)
  if (Proof = '') and (Sent <> '') then
    raise ELinkError.Create('it answered with a token (an older build) - it needs updating');
  Result := LinkTicketToken(ASecret, APeerId, LinkSiteIdOf(AMyId));
  if (Proof = '') or not SameSecret(Proof, LinkPairedProof(Result, Nonce)) then
    raise ELinkError.Create('it did not prove it made the same token');
  FToken := Result;
end;

function TLinkClient.Space: TJSONObject;
begin
  Result := GetJson('/space');
end;

function TLinkClient.Libraries: TJSONObject;
begin
  Result := GetJson('/libraries');
end;

function TLinkClient.Books: TJSONObject;
begin
  if FLibrary <> '' then
    Result := GetJson('/books?library=' + TNetEncoding.URL.Encode(FLibrary))
  else
    Result := GetJson('/books');
end;

function TLinkClient.Taken(const APath, AError: string): Boolean;
var
  O: TJSONObject;
begin
  O := PostJson('/taken?path=' + TNetEncoding.URL.Encode(APath) + '&error=' + TNetEncoding.URL.Encode(AError));
  try
    Result := O.GetValue<Boolean>('ok', False);
  finally
    O.Free;
  end;
end;

function TLinkClient.Status: TJSONObject;
begin
  Result := GetJson('/status');
end;

function TLinkClient.Log(AFrom: Integer): TJSONObject;
begin
  Result := GetJson('/log?from=' + IntToStr(AFrom));
end;

procedure TLinkClient.Download(const APath, AFileName: string; const AProgress: TLinkProgress; AExpected: Int64);
var
  H: TIdHTTP;
  F: TFileStream;
  Grow: TLinkGrowStream;
  Part, PartId, Why, Target: string;
  Began: Int64;
begin
  CheckCancel;
  Part := AFileName + '.part';
  Why := '';
  // a .part is gone on from only when it is THIS book's - the same path
  // and size - and not longer than the book (zip 660: any .part of that
  // name was, and one longer than the book grew by a whole book a try)
  PartId := '';
  if AExpected >= 0 then
  begin
    PartId := Format('%s|%d', [APath, AExpected]);
    if FileExists(Part) and (not LinkPartIs(Part, PartId) or (TFile.GetSize(Part) > AExpected)) then
      TFile.Delete(Part);
    LinkPartMark(Part, PartId);
  end;
  if FileExists(Part) then
    F := TFileStream.Create(Part, fmOpenReadWrite or fmShareDenyWrite)
  else
    F := TFileStream.Create(Part, fmCreate);
  try
    F.Seek(0, soEnd);
    FOffset := F.Size;
    FTotal := 0;
    FWorkMode := wmRead;
    FProgress := AProgress;
    // written as it comes, never sized ahead (TLinkGrowStream, zip 516) -
    // and never more than the book is (zip 660)
    Grow := TLinkGrowStream.Create(F, F.Size);
    if AExpected > 0 then
      Grow.Limit := AExpected;
    H := NewHttp;
    try
      Running(H);
      try
        Target := Format('/book?path=%s&offset=%d', [TNetEncoding.URL.Encode(APath), FOffset]);
        if FLibrary <> '' then
          Target := Target + '&library=' + TNetEncoding.URL.Encode(FLibrary);
        // link 2: signed (zip 692; a session gone is proved again at the
        // next try - Failure)
        Sign(H, 'GET', Target);
        H.Get(Format('http://%s:%d%s', [FHost, FPort, Target]), Grow);
        FTotal := StrToInt64Def(H.Response.RawHeaders.Values['X-Link-Size'], F.Size);
        // where the answer began (zip 660): not where it was asked to -
        // an offset the server did not take answers from 0 - and what
        // was written is not the book
        Began := StrToInt64Def(H.Response.RawHeaders.Values['X-Link-Offset'], FOffset);
        if Began <> FOffset then
          Why := Format('the answer began at byte %d, not at %d where the earlier try stopped', [Began, FOffset]);
      except
        on E: Exception do
          raise Failure(E);
      end;
    finally
      Running(nil);
      H.Free;
      Grow.Free;
      FProgress := nil;
    end;
    if (Why = '') and (F.Size > FTotal) then
      Why := Format('%d bytes are here and the book has %d', [F.Size, FTotal]);
    if (Why = '') and (F.Size <> FTotal) then
      raise ELinkError.CreateFmt('%s did not arrive whole (%d of %d bytes) - try again to go on', [APath,
        F.Size, FTotal]);
  finally
    F.Free;
  end;
  // put together from two tries: it must end as a book does (a server
  // before zip 659 very probably sent the wrong bytes from an offset)
  if (Why = '') and (FOffset > 0) and SameText(ExtractFileExt(AFileName), '.epub') and
    not LinkLooksWhole(Part) then
    Why := 'what the two tries made is not a whole EPUB';
  if Why <> '' then
  begin
    // the .part is not this book: gone, the next try begins anew
    try
      TFile.Delete(Part);
    except
      // in use: the next try finds it is not this book's
    end;
    LinkPartMark(Part, '');
    raise ELinkError.CreateFmt('%s: %s - begun anew at the next try', [APath, Why]);
  end;
  LinkPartMark(Part, '');
  if FileExists(AFileName) then
    TFile.Delete(AFileName);
  TFile.Move(Part, AFileName);
end;

function TLinkClient.Upload(const AKind, AFileName, ADir: string; AReplace: Boolean;
  const AProgress: TLinkProgress): string;
var
  H: TIdHTTP;
  F: TFileStream;
  Answer, Empty: TStringStream;
  V: TJSONValue;
  Base: string;
  There: Boolean;

  procedure Headers(AH: TIdHTTP);
  begin
    AH.Request.CustomHeaders.Values['X-Link-Kind'] := AKind;
    AH.Request.CustomHeaders.Values['X-Link-Name'] := TNetEncoding.URL.Encode(ExtractFileName(AFileName));
    AH.Request.CustomHeaders.Values['X-Link-Dir'] := TNetEncoding.URL.Encode(ADir);
    AH.Request.CustomHeaders.Values['X-Link-Size'] := IntToStr(F.Size);
    if FBatch <> '' then
      AH.Request.CustomHeaders.Values['X-Link-Batch'] := FBatch;
    AH.Request.ContentType := 'application/octet-stream';
  end;

begin
  CheckCancel;
  FSkipped := False;
  Result := '';
  Base := Format('http://%s:%d', [FHost, FPort]);
  F := TFileStream.Create(AFileName, fmOpenRead or fmShareDenyWrite);
  Answer := TStringStream.Create('', TEncoding.UTF8);
  Empty := TStringStream.Create('');
  H := nil;
  try
    // asked first: no gigabyte sent to be refused
    H := NewHttp;
    Running(H);
    Headers(H);
    try
      // link 2: signed (zip 692)
      Sign(H, 'POST', '/upload/check');
      H.Post(Base + '/upload/check', Empty, Answer);
    except
      on E: Exception do
        raise Failure(E);
    end;
    There := False;
    V := TJSONObject.ParseJSONValue(Answer.DataString);
    try
      if V is TJSONObject then
      begin
        TJSONObject(V).TryGetValue<string>('file', Result);
        TJSONObject(V).TryGetValue<Boolean>('there', There);
      end;
    finally
      V.Free;
    end;
    // the same file (name and size) there already
    if There and not AReplace then
    begin
      FSkipped := True;
      Exit;
    end;
    Running(nil);
    FreeAndNil(H);
    H := NewHttp;
    Running(H);
    Headers(H);
    H.Request.CustomHeaders.Values['X-Link-Upload'] := '1';
    Answer.Clear;
    FOffset := 0;
    FTotal := F.Size;
    FWorkMode := wmWrite;
    FProgress := AProgress;
    try
      Sign(H, 'POST', '/upload');
      H.Post(Base + '/upload', F, Answer);
    except
      on E: Exception do
        raise Failure(E);
    end;
    V := TJSONObject.ParseJSONValue(Answer.DataString);
    try
      if V is TJSONObject then
        TJSONObject(V).TryGetValue<string>('file', Result);
    finally
      V.Free;
    end;
  finally
    Running(nil);
    FProgress := nil;
    H.Free;
    Empty.Free;
    Answer.Free;
    F.Free;
  end;
end;

initialization
  Randomize;
  GLinkSessions := TStringList.Create;
  GLinkSessionsLock := TCriticalSection.Create;

finalization
  FreeAndNil(GLinkSessionsLock);
  FreeAndNil(GLinkSessions);

end.
