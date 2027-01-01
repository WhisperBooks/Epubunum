(* @abstract(Books streamed from BookManager: a TV reads them by blocks
  over the link instead of keeping them.)

  Owner, 2026-11-27 15:47: "Next we need to stream to the tv"; 15:5x:
  the TV sees ALL of BookManager's books (its fetch folder) while it runs
  and is paired, and streams them by default (zip 392; BookManager's half,
  its server, is zip 391).

  A streamed book is named by an address of its own,
  bookmanager://ID/PATH - ID the BookManager's id on the link (it stays
  when its address changes), PATH the book's path on that computer, URL-
  encoded - and goes through the reader as a book of a books folder does
  (uBookImport): the BookManager is a "books folder"
  (bookmanager://ID/), its books are listed from the list it gave last
  (StreamBooks - never a call in the window's thread), and a book is read
  through @link(OpenStreamBook): a TStream whose reads are /book calls
  for blocks of STREAM_BLOCK bytes, the last STREAM_BLOCKS_KEPT kept. The
  audio stored in a book is played by the player straight from
  BookManager (@link(StreamAudioUrl): its /slice, with HTTP ranges).

  The BookManagers are told by the reader (@link(StreamServerHeard): its
  announcement, with the token this reader gave it when they paired - the
  same token is the key to its server); their lists are asked for in a
  thread (@link(StreamRefresh)).

  WEB LIBRARIES (zip 471; notes/Link-protocol.md section 10 - the Apple
  TV's since ReaderTVOS zip 37): a library of read-along books on the web
  (WEB_LIBRARIES: Public, https://public.libunum.com/library.json), read
  by HTTPS byte ranges with nothing set up - no pairing, no token. Its
  books are named library://ID/PATH and go through the reader as
  BookManager's do: the library is a "books folder" (library://ID/),
  IsStreamName is true of its books, StreamRefresh asks for its list
  (library.json; a book with no size asked a 1-byte range), and a book is
  read by Range requests of STREAM_BLOCK bytes (System.Net.HttpClient -
  the system's own TLS, no OpenSSL). Its audio (zip 472, owner 2026-11-29
  18:11 - one way for every player): the reader's OWN /slice, an HTTP
  server on 127.0.0.1 (WEB_SLICE_PORT on), which answers the player's
  byte ranges with ranges of the book on the web shifted by the audio's
  offset in it - as BookManager's /slice does from its file. *)

unit uStreamBook;

interface

uses
  System.SysUtils, System.Classes, System.SyncObjs, System.Generics.Collections,
  // TStoreTarget (zip 677)
  uBookStore;

const
  { A streamed book's address begins so. }
  STREAM_SCHEME = 'bookmanager://';
  { Why a download did not end with the book: it was cancelled (zip 514). }
  DOWNLOAD_CANCELLED = 'cancelled';
  { A streamed book is read by blocks of this many bytes (one /book call
    each). }
  STREAM_BLOCK = 512 * 1024;
  { Blocks a streamed book keeps (the newest; 16 MB). }
  STREAM_BLOCKS_KEPT = 32;
  { ... and by this many where few are wanted (StreamFewBytes, zip 872). }
  STREAM_FEW = 16 * 1024;
  { Never taken from the device's free space by a book offered or a copy
    kept (CLAUDE.md: 1 GiB always left; zip 443 - the offers kept 500 MB). }
  STREAM_KEEP_FREE = Int64(1024) * 1024 * 1024;
  { A web library's book's address begins so (zip 471):
    library://ID/PATH. }
  WEB_SCHEME = 'library://';
  { BookManager's library's id (Select Library: BookManager or a web
    library - the Apple TV's "bookmanager"). }
  LIBRARY_BOOKMANAGER = 'bookmanager';
  { The public library's id. }
  LIBRARY_PUBLIC = 'public';
  { The Downloaded library's id (zip 483, owner 2026-11-30 05:13): the
    device's own books - every book read from a file here (downloaded,
    sent by BookManager, a books folder's, the Files app's) - and only
    them; BookManager's and the web libraries' show only their streamed
    books. }
  LIBRARY_DOWNLOADED = 'downloaded';
  { Select library's "Cached" (zip 585; the owner: "same as Downloaded
    but only in cache"): the streamed books - BookManager's and the web
    libraries' - a whole copy of which is kept in StreamCacheFolder
    (StreamHasCopy), so they can be read with their library away. The
    system may empty the cache: a book leaves this library when it does. }
  LIBRARY_CACHED = 'cached';
  { The reader's own /slice for a web library's audio (zip 472) listens on
    127.0.0.1 at the first free port from this one (ten tried; the link's
    are 47821 - 47830). }
  WEB_SLICE_PORT = 47840;

type
  { A web library the reader offers (the directory: built in, one for
    now - owner 2026-11-29 11:50, "no list just an option for now"). }
  TWebLibraryInfo = record
    { Its id: kept in the settings and in its books' names. }
    Id: string;
    { Its name in Select Library and the library's title. }
    Name: string;
    { What it is, in a few words: its row's value in Select library
      (zip 499, owner 2026-11-30 12:32 - the paragraph before left no
      room for the rows on a TV). }
    About: string;
    { Its list's address (library.json; https only). }
    ListUrl: string;
  end;

const
  { The directory (the Apple TV's Libraries.directory, the same words). }
  WEB_LIBRARIES: array[0..0] of TWebLibraryInfo = (
    (Id: LIBRARY_PUBLIC; Name: 'Public';
    About: 'Free older books';
    ListUrl: 'https://public.libunum.com/library.json'));

var
  { The name this reader gives BookManager with each block it asks for
    (X-Link-Client; '' = none): BookManager's Reader tab lists it as paired
    and here while it streams (zip 424). Set once at the start, before any
    book is streamed. }
  StreamClientName: string;
  { This reader's id (its linkId; zip 692): '' = link 1 (the token sent);
    else every call to BookManager carries link 2's proofs and never the
    token (Link-protocol 12b). Set once at the start, before any call. }
  StreamReaderId: string;
  { Where books BookManager offers this reader go (zip 442: Send on
    BookManager's Reader tab while the reader only streams - its own link
    off): the reader's own books folder; '' = offers are not taken. Set
    once, before the first list is asked for. }
  StreamOfferFolder: string;
  { Told (the window's thread) of each offered book taken: its file in
    StreamOfferFolder - the library shows it. Set with StreamOfferFolder. }
  StreamOfferReceived: TProc<string>;
  { Where whole copies of the streamed books played are kept (zip 443):
    the system's cache folder - Android and iOS empty it themselves when
    another app needs the room; '' = no copies kept. Set once, before the
    first book is streamed. }
  StreamCacheFolder: string;
  { Told on the window's thread with a streamed book's address when a
    whole copy of it has been kept (StreamCacheBook done; zip 772): the
    open book reads from the copy from its next block on, and the window
    may pause its network (Settings' Network while reading). nil = nobody.
    Set once, before the first book is streamed. }
  StreamCopyKept: TProc<string>;

{ AName is a streamed book's address (or a BookManager's "folder") - a
  web library's too (library://, zip 471): read from elsewhere by blocks.
  @param(AName  a book's name)
  @returns(the answer) }
function IsStreamName(const AName: string): Boolean;

{ AName is a web library's book (or its "folder"): library://ID/...
  @param(AName  a book's name)
  @returns(the answer) }
function IsWebName(const AName: string): Boolean;

{ The "books folder" of the web library AId: library://ID/.
  @param(AId  its id (LIBRARY_PUBLIC))
  @returns(the folder's name) }
function WebTree(const AId: string): string;

{ The library a streamed book (or "folder") is in: LIBRARY_BOOKMANAGER, a
  web library's id - '' for a book that is not streamed.
  @param(AName  the book)
  @returns(the library's id) }
function StreamLibraryOf(const AName: string): string;

{ A web library of the directory, by its id.
  @param(AId  its id)
  @param(AInfo  the library)
  @returns(it is one) }
function WebLibraryInfo(const AId: string; out AInfo: TWebLibraryInfo): Boolean;

{ The web library ATree's list has come this run (StreamRefresh).
  @param(ATree  library://ID/)
  @returns(the answer) }
function WebListed(const ATree: string): Boolean;

{ What the list of a streamed book's library lets a reader do with it
  (zip 473: "downloadable" / "streamable" in /books and library.json).
  @param(AName  the book)
  @param(ADownloadable  it may be kept whole on the device (Download
    book, a copy in the cache))
  @param(AStreamable  it may be read from there by blocks)
  @returns(its list is known and gives the book - else both are as when
    not given: downloadable and streamable) }
function StreamRights(const AName: string; out ADownloadable, AStreamable: Boolean): Boolean;

{ A streamed book's size: as its list gives it, else its copy kept here's
  (-1: not known).
  @param(AName  the book)
  @returns(bytes) }
function StreamBookSize(const AName: string): Int64;

{ The streamed book AName is being downloaded now (StreamDownloadBook).
  @param(AName  the book)
  @returns(the answer) }
function StreamDownloading(const AName: string): Boolean;

{ How far the download of the streamed book AName has come (zip 512,
  owner 2026-11-30 14:03: "a progress bar should be shown indicating the
  download progress"): the bytes written, told by the download itself as
  each block is written (zip 514, owner 14:16: "Needs a callback so
  progress can be granular" - zip 512 read the .part's size, which a USB
  drive's FUSE kept at 0 until it was closed: "0 or 100 - only options").
  @param(AName  the book)
  @param(ADone  the bytes there)
  @param(ATotal  the book's size)
  @returns(it is being downloaded) }
function StreamDownloadProgress(const AName: string; out ADone, ATotal: Int64): Boolean;

{ Stops the download of the streamed book AName (zip 514, owner 14:15:
  "a Cancel button (and tidy up if pressed)"): its fetching ends (a
  BookManager's connection is closed), its .part is deleted, and
  StreamDownloadBook's AOnDone is told '' and DOWNLOAD_CANCELLED.
  @param(AName  the book) }
procedure StreamDownloadCancel(const AName: string);

{ Download book (zip 474, owner 2026-11-29 19:04): the streamed book AName
  kept whole in AFolder (the reader's own Books folder), in a thread - from
  the copy kept in the cache when there is one, else from its BookManager
  (/book) or its web library (HTTPS ranges); as a .part, put in place when
  whole. Refused when its list does not let it be downloaded, or when it
  would leave less than STREAM_KEEP_FREE free there (checked again in the
  thread). A file of the same name and size there already: done at once;
  another book of that name: " (2)" ... AOnDone in the window's thread.
  @param(AName  the book)
  @param(AFolder  where it goes)
  @param(AOnDone  told the file (and '') when it is in, or '' and why not) }
procedure StreamDownloadBook(const AName, AFolder: string; const AOnDone: TProc<string, string>);

{ The "books folder" of the source AId: bookmanager://ID/. SINCE ZIP 854
  (notes/Link-libraries.md) a books folder is A LIBRARY IN A SERVER, a
  source: its id is StreamSourceId's, LIBRARY@SERVER. A server's own id
  alone names the server (its name, whether it answers) - it has no books.
  @param(AId  the source's id, or a server's)
  @returns(the folder's name) }
function StreamTree(const AId: string): string;

{ The id of the source "library ALibrary in server AServer".
  @param(ALibrary  the library's id)
  @param(AServer  the server's id)
  @returns(LIBRARY@SERVER, lower case) }
function StreamSourceId(const ALibrary, AServer: string): string;

{ The library a source's books folder (or a book of it) is of.
  @param(AName  bookmanager://LIBRARY@SERVER/...)
  @returns(its id; '' for a web library, and for an address from before
    zip 854, which names a server) }
function StreamLibraryId(const AName: string): string;

{ The server a source's books folder (or a book of it) is in.
  @param(AName  bookmanager://LIBRARY@SERVER/...)
  @returns(its id; '' for a web library) }
function StreamServerId(const AName: string): string;

{ A book of the source AFrom as the source ATo has it: the same path in the
  same library, another server.
  @param(AName  the book's address)
  @param(AFrom  the books folder it is in)
  @param(ATo  the books folder of the same library elsewhere)
  @returns(its address there; AName when it is not AFrom's) }
function StreamBookMoved(const AName, AFrom, ATo: string): string;

{ A streamed book's address.
  @param(AId  the BookManager's id)
  @param(APath  the book's path on its computer)
  @returns(bookmanager://ID/PATH) }
function StreamBookName(const AId, APath: string): string;

{ Where streamed book AName lies at its server, as a path of this system
  ('/Audiobooks/Dune/01.mp3'; zip 817: an audiobook's name may be its
  folder's). To read names from, not to open.
  @param(AName  its address)
  @returns(the path) }
function StreamBookPath(const AName: string): string;

{ File AFile in the folder streamed book AName lies in at its server.
  @param(AName  the book's address)
  @param(AFile  a file name)
  @returns(its address, listed there or not) }
function StreamBookBeside(const AName, AFile: string): string;

{ A streamed book's file name ('Night Watch.epub').
  @param(AName  its address)
  @returns(the file name) }
function StreamBookFileName(const AName: string): string;

{ A BookManager "folder"'s name for the library: "BookManager on
  MONSTER" (its id when it was not heard this run).
  @param(ATree  bookmanager://ID/ - or one of its books)
  @returns(the name) }
function StreamFolderName(const ATree: string): string;

{ A streamed book is the BookManager ATree's.
  @param(AName  the book)
  @param(ATree  bookmanager://ID/)
  @returns(the answer) }
function StreamBookIn(const AName, ATree: string): Boolean;

{ A BookManager was heard (the window's thread): where it is now, and the
  token to call it with (the one this reader gave it; '' = not paired -
  it is not called).
  @param(AId  its id)
  @param(AName  "BookManager on MONSTER")
  @param(AHost  its address)
  @param(APort  its server's port)
  @param(AToken  the token) }
procedure StreamServerHeard(const AId, AName, AHost: string; APort: Integer; const AToken: string);

{ A BookManager not heard for a while (or that said goodbye): its books
  are not read until it is heard again (the window's thread).
  @param(AId  its id) }
procedure StreamServerLost(const AId: string);

{ The BookManager of a streamed book (or of a "folder") is on the network
  now, paired, and has answered there (a list came - zip 431: not an
  announcement alone): the book can be read.
  @param(AName  the book, or bookmanager://ID/)
  @returns(the answer) }
function StreamReachable(const AName: string): Boolean;

{ The BookManager ATree has just been heard and is being asked for its
  first list (zip 537: the library is shown when the list comes, not
  before as well).
  @param(ATree  bookmanager://ID/ (a web library's: False))
  @returns(its list is on its way) }
function StreamListing(const ATree: string): Boolean;

{ A call's failure that says "not paired" (zip 828): a 401 "not paired"
  (PicoPanel's for a pairing ended at the panel, but also for a call whose
  proof is wrong), or LinkSessionFor's "not paired - ..." (its proof said
  it holds none). Only a proof forgets a pairing: this asks for one.
  @param(AWhy  the failure's text)
  @returns(the answer) }
function StreamNotPaired(const AWhy: string): Boolean;

{ The BookManager AId refused a call as "not paired" (StreamNotPaired)
  since this was last asked: its pairing is to be proved again before it
  is sent anything more (zip 828). Asking clears it. Any thread.
  @param(AId  its id)
  @returns(the answer) }
function StreamPairDoubted(const AId: string): Boolean;

{ The server AId is to be asked for its libraries (zip 854): it has not been
  since it was heard at this address, or says "changes" AChanges now and
  did not when it was asked last.
  @param(AId  the server's id)
  @param(AChanges  its announcement's or /info's "changes")
  @returns(the answer) }
function StreamLibrariesDue(const AId, AChanges: string): Boolean;

{ Asks the server AId for its libraries, in a thread (one at a time):
  each is a source from then on, one it no longer names is away. AOnDone in
  the window's thread when it answered.
  @param(AId  the server's id)
  @param(AChanges  its "changes", as it was heard)
  @param(AOnDone  told the books folders of the libraries it has now, and
    whether that is another answer than the last) }
procedure StreamLibrariesRefresh(const AId, AChanges: string; const AOnDone: TProc<TArray<string>, Boolean>);

{ The source ATree is to be asked for its books: it is there, its list is
  ready, and it has not come since or is another revision than ours.
  @param(ATree  its books folder)
  @returns(the answer) }
function StreamListDue(const ATree: string): Boolean;

{ What the server AId has now, for its row in the libraries' list.
  @param(AId  the server's id)
  @param(ALibraries  the libraries in it)
  @param(ABooks  their books, as listed)
  @param(AComing  a list is still to come)
  @param(ANote  why it has none, in its own words ("no card"))
  @returns(it has answered) }
function StreamServerHas(const AId: string; out ALibraries, ABooks: Integer; out AComing: Boolean;
  out ANote: string): Boolean;

{ The books of the BookManager ATree, as it gave them last (no call).
  @param(ATree  bookmanager://ID/)
  @param(ANote  '' when a list is known; else why not (not heard, not
    answered) - the books are then not taken for gone)
  @returns(the books' addresses) }
function StreamBooks(const ATree: string; out ANote: string): TArray<string>;

{ Asks the BookManager ATree for its books, in a thread (one at a time);
  AOnDone in the window's thread after, when the list changed.
  @param(ATree  bookmanager://ID/)
  @param(AOnDone  told when the list changed (nil: not told)) }
procedure StreamRefresh(const ATree: string; const AOnDone: TProc);

{ A streamed book, read by blocks from its BookManager (any thread; the
  caller frees it).
  @param(AName  its address)
  @returns(the stream)
  @raises(EStreamError when its BookManager is not known or does not
    answer) }
function OpenStreamBook(const AName: string): TStream;

{ From here a few bytes at a time are read of AStream, far apart (an
  audiobook's tags, uAudioBook's AudioFew; zip 872): what is in no block
  kept is asked for by STREAM_FEW, not by whole blocks. A stream that is no
  streamed book's is left alone.
  @param(AStream  what OpenStreamBook gave, or another)
  @param(AFew  @false: whole blocks again) }
procedure StreamFewBytes(AStream: TStream; AFew: Boolean);

{ The device's own whole copy of a streamed book, kept in
  StreamCacheFolder (zip 443; '' when there is none - or it is not the
  same size as BookManager's book now, and it is dropped). A copy found is
  marked as just used (the last used go first when room is needed).
  @param(AName  the book's address)
  @returns(the copy's file) }
function StreamCachedCopy(const AName: string): string;

{ True when a whole copy of the streamed book AName is in
  StreamCacheFolder (zip 585) - the file is there; nothing is checked
  against its library, dropped or marked as used (StreamCachedCopy does
  that when the book is read).
  @param(AName  the book's address)
  @returns(the answer) }
function StreamHasCopy(const AName: string): Boolean;

{ The file the whole copy of the streamed book AName is (or would be)
  kept in, in StreamCacheFolder - nothing looked at, nothing marked (zip
  669: Clear the cache keeps the open book's).
  @param(AName  the book's address)
  @returns(the file; '' when AName is not streamed or there is no cache) }
function StreamCopyFile(const AName: string): string;

{ The storage places (zip 677 - the storage rule): an offered book is
  taken into the first in their order with room, as a download; a cached
  copy is kept in the first whose cache has room (zip 679), and looked for
  in every one's Cache folder. Set by the window's thread whenever they
  change, read by any. None set: StreamOfferFolder and StreamCacheFolder,
  as before.
  @param(ATargets  the places in their order of use) }
procedure StreamSetStoreTargets(const ATargets: TArray<TStoreTarget>);

{ Keeps a whole copy of the streamed book AName in StreamCacheFolder, in a
  thread, when there is room (zip 443): at most half of what is free
  beyond STREAM_KEEP_FREE, counting the copies there already - the least
  used dropped first to make room. Nothing when there is a copy, one is
  being made, or its BookManager is not on the network. Called when the
  book's sound is HEARD (zip 810; or when it cannot be streamed at all) -
  not when it is asked for: the fetch begins CACHE_START_WAIT_MS after. }
procedure StreamCacheBook(const AName: string);

{ Ends the copy StreamCacheBook is keeping, if one is under way (zip 819 -
  the owner 2026-12-19 14:55: back in the library nothing more is asked of
  the server): its connection closed at once. What came stays, and is gone
  on from when the book is played again. A download the user asked for, and
  a book BookManager sent, go on. The window's thread. }
procedure StreamCacheStop;

{ The background's reads of streamed books (StreamBackground) are refused
  while AOn, the one under way ending with its block (zip 819). }
procedure StreamBackgroundStop(AOn: Boolean);

{ Drops the cache's copy of book AName (zip 497): the book has been
  downloaded into the Books folder, so the copy would only take the room
  twice (a 523 MB book on a Fire TV). Logged; kept when it cannot be
  deleted (Windows: a file still open).
  @param(AName  the book's address) }
procedure StreamDropCopy(const AName: string);

{ The address a player streams ASize bytes at AOffset of a streamed book
  from (its BookManager's /slice; the token in it).
  @param(AName  the book)
  @param(AOffset  the first byte (the audio stored in the book))
  @param(ASize  its length)
  @returns(an http:// address; '' when its BookManager is not known. A
    web library's book: the reader's own /slice on 127.0.0.1 (zip 472) -
    '' when its list has not come or no port was free) }
function StreamAudioUrl(const AName: string; AOffset, ASize: Int64): string;

threadvar
  { This thread prepares books in the background: StreamBackgroundStop is
    for it. }
  StreamBackground: Boolean;

implementation

uses
  System.NetEncoding, System.JSON, System.Math, System.IOUtils, System.Diagnostics, System.Hash, System.Types,
  System.Generics.Defaults, System.Net.HttpClient, System.Net.URLClient, IdHTTP, IdIOHandlerStack, IdGlobal,
  IdContext, IdCustomHTTPServer, IdHTTPServer, IdSocketHandle, IdTCPClient, uLink, uDebugLog,
  // IsAudioBookName (zip 817)
  uAudioBook,
  // the blocks kept for every stream of a book (zip 823)
  uStreamBlocks;

const
  { A download from the cache's copy is copied this many bytes at a time,
    each block told to its bar (zip 514). }
  COPY_BLOCK = 1024 * 1024;
  { A book's copy kept in the cache while it plays (StreamCacheBook) begins
    this long after the sound is heard (ms; until zip 810 after it was
    ASKED for - a slow network's sound was still waiting then; zip 702 - the owner 2026-12-06 19:08,
    the Shield: Ender's Game's voice stopped for 13 s while its 654 MB
    copy came at 50 - 77 MB/s and starved the player's /slice). }
  CACHE_START_WAIT_MS = 10000;
  { ... and comes no faster than this (bytes a second; zip 702): the
    player's stream keeps its share of the network. }
  CACHE_MAX_RATE = Int64(20) * 1024 * 1024;
  { A download whose count has not moved this long is logged, ms (zip 515). }
  DOWNLOAD_STALL_MS = 15000;
  { A download's progress is logged at least this many bytes apart (and
    every tenth of the book). }
  DOWNLOAD_LOG_STEP = 16 * 1024 * 1024;
  { A web library's calls wait this long to connect / for an answer, ms. }
  WEB_TIMEOUT_MS = 20000;
  { DownloadParts' key of a book's cache copy: this + the book (zip 529). }
  CACHE_KEY = 'cache|';
  { DownloadParts' key of an offered book being taken: this + the book. }
  OFFER_KEY = 'offer|';

type
  { A book a BookManager listed. }
  TStreamListed = record
    { Its path there. }
    Path: string;
    { Its size. }
    Size: Int64;
    { May be kept whole on the device (zip 473: "downloadable" is
      "always"). }
    Downloadable: Boolean;
    { May be read from there by blocks ("streamable"; true when not
      given). }
    Streamable: Boolean;
  end;

  { A book a BookManager offers this reader (zip 442). }
  TStreamOffer = record
    { Its path there. }
    Path: string;
    { Its file name, as BookManager gives it. }
    Name: string;
    { Its size. }
    Size: Int64;
  end;

  { A whole book being fetched (zip 514: Download book; zip 529: a cache
    copy and an offered book too - FetchWhole; DownloadParts' objects,
    under ServersLock). }
  TDownState = class
    { The book's size. }
    Size: Int64;
    { The bytes written so far. }
    Done: Int64;
    { Cancel pressed. }
    Cancelled: Boolean;
    { Its BookManager's client while it fetches (closed by a cancel). }
    Client: TLinkClient;
    { Running since the download began (zip 515: the log's times). }
    Watch: TStopwatch;
    { The count at which the next progress line is logged. }
    NextLog: Int64;
    { Watch's milliseconds when the count last moved. }
    MovedMs: Int64;
    { The count when the first bytes came (-1: none yet), and Watch's
      milliseconds then (zip 826): the speed is of what came since - not
      of a part it went on from, nor of the wait before it began. }
    FirstDone, FirstMs: Int64;
    { "no bytes for ..." logged (the next bytes say when they came). }
    StallLogged: Boolean;
    { Watch's milliseconds when Cancel was pressed (-1: not pressed). }
    CancelMs: Int64;
    { What its log lines begin with: "download: Carol.epub", "cache:
      Carol.epub", "stream: Carol.epub" (zip 529 - a cache copy and an
      offered book are counted and logged as a download is). }
    Title: string;
  end;

  { A download cancelled (zip 514). }
  EDownloadCancelled = class(Exception);

  { A BookManager heard. }
  TStreamServer = record
    { Its id: a server's own, or (zip 854) a source's, LIBRARY@SERVER. }
    Id: string;
    { A source's: the server it is in. A server's: its own id. }
    ServerId: string;
    { A source's: its library ('' = this is a server's own record, which
      has no books). }
    LibraryId: string;
    { A source's: its library's name ('' = it has none). }
    LibraryName: string;
    { A source's: the revision its library is at now, and that of the
      books listed. }
    Revision, ListedRevision: string;
    { A source's: the server is still reading the library. }
    Unready: Boolean;
    { A server's: its "changes" when it was asked for its libraries last. }
    AskedChanges: string;
    { A server's: it was asked for them since it was heard here. }
    Asked: Boolean;
    { "BookManager on MONSTER". }
    Name: string;
    { Its address. }
    Host: string;
    { Its server's port. }
    Port: Integer;
    { The token to call it with. }
    Token: string;
    { Its books, as listed last. }
    Books: TArray<TStreamListed>;
    { A list was given. }
    Listed: Boolean;
    { A list is being asked for. }
    Refreshing: Boolean;
    { Why the last ask failed ('' = it did not). }
    Note: string;
    { It has answered (a list came) since it was heard at this address and
      port: only then are its books reachable (zip 431 - an announcement
      alone, with nothing answering, showed them all available). }
    Answered: Boolean;
    { A call was refused as "not paired" since StreamPairDoubted was last
      asked (zip 828). }
    Doubted: Boolean;
  end;

  { A book a web library's list gives (zip 471). }
  TWebListed = record
    { Its path in the list ("a-christmas-carol.epub", or an address). }
    Path: string;
    { Its address (https://...). }
    Url: string;
    { Its size (-1: neither given nor learnt - it cannot be read). }
    Size: Int64;
    { May be kept whole on the device (zip 473: "downloadable" is
      "always"). }
    Downloadable: Boolean;
    { May be read from the web by blocks ("streamable"; true when not
      given). }
    Streamable: Boolean;
  end;

  { A web library of the directory, as this run knows it. }
  TWebLib = record
    { What it is. }
    Info: TWebLibraryInfo;
    { Its books, as its list gave them. }
    Books: TArray<TWebListed>;
    { Its list came this run. }
    Listed: Boolean;
    { Its list is being asked for. }
    Refreshing: Boolean;
    { Why the last ask failed ('' = it did not, or not asked yet). }
    Note: string;
  end;

  { A block of a streamed book kept. }
  TStreamBlock = record
    { Its number (offset div STREAM_BLOCK). }
    Index: Int64;
    { Its bytes. }
    Data: TBytes;
  end;

  { A streamed book read by blocks (/book?path&offset&length). }
  TStreamBookStream = class(TStream)
  private
    { The BookManager's address. }
    FHost: string;
    { Its port. }
    FPort: Integer;
    { The token. }
    FToken: string;
    { The BookManager's id (link 2's session is kept by it; zip 692). }
    FPeerId: string;
    { The library it is in: named in every call (zip 854 - another card's
      book may lie at the same path). }
    FLibraryId: string;
    { The book's path there. }
    FPath: string;
    { Its size. }
    FSize: Int64;
    { Where the next read starts. }
    FPos: Int64;
    { The blocks kept, the newest last. }
    FBlocks: TList<TStreamBlock>;
    { The connection's client. }
    FHttp: TIdHTTP;
    { A web library's book: its address ('' = BookManager's; zip 471). }
    FUrl: string;
    { A web library's book: its client (HTTPS by the system's TLS). }
    FWeb: THTTPClient;
    { The book's address (bookmanager:// or library://; zip 772): its copy
      looked for when one is kept. }
    FName: string;
    { The book's whole copy, read instead of the network once kept (zip
      772; nil = none yet). }
    FCopy: TFileStream;
    { CopiesKeptCount when the copy was last looked for. }
    FCopySeen: Integer;
    { The book as the blocks kept for every stream know it (uStreamBlocks,
      zip 823): its server's id and its path there, or its address on the
      web. }
    FShareKey: string;
    { Blocks this stream asked its server for, and blocks it was given
      from those another stream had fetched (zip 823: said when it is
      freed). }
    FFetched, FShared: Integer;
    { Few bytes are wanted from here on: what is in no block kept is asked
      for by STREAM_FEW (zip 872). }
    FFew: Boolean;
    { The bytes asked for so, the newest last - Index where they begin in
      the book. }
    FParts: TList<TStreamBlock>;
    { How many times they were asked for. }
    FPartsFetched: Integer;
    { The book's whole copy taken when one has been kept since it was last
      looked for (CopiesKeptCount): the blocks read from it from now on. }
    procedure TakeCopy;
    { Block AIndex, if it need not be asked for: this stream's, the whole
      copy's or another stream's.
      @param(AIndex  its number)
      @param(AData  its bytes)
      @returns(@true when it was had) }
    function Held(AIndex: Int64; out AData: TBytes): Boolean;
    { The bytes at FPos, ACount of them wanted: from a part had, else
      STREAM_FEW (or ACount, when more) asked for.
      @param(ACount  how many)
      @param(AWithin  where FPos is in the answer)
      @returns(the bytes) }
    function Part(ACount: Integer; out AWithin: Integer): TBytes;
    { Block AIndex: kept, else asked for.
      @param(AIndex  its number)
      @returns(its bytes) }
    function Block(AIndex: Int64): TBytes;
    { The bytes from AOffset (at most ALength) asked for.
      @param(AOffset  the first byte)
      @param(ALength  how many)
      @param(ASize  the book's size, as the answer says)
      @returns(the bytes) }
    function Fetch(AOffset, ALength: Int64; out ASize: Int64): TBytes;
  protected
    { The book's size. }
    function GetSize: Int64; override;
  public
    { For the book APath of the BookManager at AHost:APort; ASize its
      size when known (-1: asked for).
      @param(AHost  its address)
      @param(APort  its port)
      @param(AToken  the token)
      @param(APeerId  the BookManager's id (link 2))
      @param(ALibraryId  the library the book is in (zip 854))
      @param(APath  the book's path there)
      @param(ASize  its size, or -1) }
    constructor Create(const AHost: string; APort: Integer; const AToken, APeerId, ALibraryId, APath: string;
      ASize: Int64);
    { For a web library's book (zip 471): read by Range requests.
      @param(AUrl  its https:// address)
      @param(ASize  its size (known: the list gave it, or it was asked)) }
    constructor CreateWeb(const AUrl: string; ASize: Int64);
    { Frees the blocks and the client. }
    destructor Destroy; override;
    { Reads from the blocks. }
    function Read(var Buffer; Count: Longint): Longint; override;
    { Refused: read only. }
    function Write(const Buffer; Count: Longint): Longint; override;
    { Moves the position. }
    function Seek(const Offset: Int64; Origin: TSeekOrigin): Int64; override;
  end;

  { A window of a web library's book, read as a file of its own (the
    reader's /slice, zip 472): bytes AStart to AStart + ALength - 1 of the
    book, read from position 0 - by the book's blocks (one Range from the
    web each). }
  TWebWindowStream = class(TStream)
  private
    { The book (owned). }
    FBook: TStreamBookStream;
    { The window's first byte in the book. }
    FStart: Int64;
    { The window's length. }
    FLength: Int64;
    { The position in the window. }
    FPos: Int64;
    { The whole copy of the book kept in the cache, read instead of the
      web when there is one (zip 486; owned; nil = the web). }
    FFile: TFileStream;
  protected
    { The window's length. }
    function GetSize: Int64; override;
  public
    { For the book at AUrl (ASize bytes): its window.
      @param(AUrl  the book's address)
      @param(ASize  its size)
      @param(AStart  the window's first byte)
      @param(ALength  its length) }
    constructor Create(const AUrl: string; ASize, AStart, ALength: Int64);
    { Frees the book. }
    destructor Destroy; override;
    { Reads within the window. }
    function Read(var Buffer; Count: Longint): Longint; override;
    { Refused: read only. }
    function Write(const Buffer; Count: Longint): Longint; override;
    { Moves within the window. }
    function Seek(const Offset: Int64; Origin: TSeekOrigin): Int64; override;
    { For the whole copy AFile of the book kept here: its window, read from
      the device (zip 486 - the web's blocks took 11 s to the first sound on
      a desktop with the copy already in).
      @param(AFile  the copy)
      @param(AStart  the window's first byte)
      @param(ALength  its length)
      @raises(EFOpenError when the copy cannot be opened) }
    constructor CreateFile(const AFile: string; AStart, ALength: Int64);
  end;

  { The reader's own /slice (zip 472): the player on this device asks it
    for a web library's audio by HTTP ranges,
    /slice?book=NAME&offset=N&length=L&type=T&key=K - the key made at the
    start of the run (nothing else on the device can use it). }
  TWebSliceServer = class
  private
    { The server (127.0.0.1 only). }
    FHttp: TIdHTTPServer;
    { Its port (0 = not listening). }
    FPort: Integer;
    { The key every call carries. }
    FKey: string;
    { A call (Indy's thread). }
    procedure CommandGet(AContext: TIdContext; ARequestInfo: TIdHTTPRequestInfo;
      AResponseInfo: TIdHTTPResponseInfo);
  public
    { Listens on 127.0.0.1 from WEB_SLICE_PORT (FPort 0 when no port of ten
      was free). }
    constructor Create;
    { Stops. }
    destructor Destroy; override;
    { The port. }
    property Port: Integer read FPort;
    { The key. }
    property Key: string read FKey;
  end;

var
  { Guards Servers. }
  ServersLock: TCriticalSection;
  { The BookManagers heard, by id. }
  Servers: TDictionary<string, TStreamServer>;
  { The offered books being taken now (their paths at BookManager; under
    ServersLock): a list asked for meanwhile does not take them again. }
  Taking: TStringList;
  { The streamed book whose copy is being made ('' = none; under
    ServersLock): one at a time. }
  Caching: string;
  { Not 0: the background reads nothing from a server (StreamBackgroundStop;
    read and set interlocked). }
  BackgroundStopped: Integer;
  { Counts the whole copies kept this run (StreamCacheBook; TInterlocked):
    an open streamed book looks for its own copy when it changes (zip
    772). }
  CopiesKeptCount: Integer;
  { The web libraries by id (under ServersLock; made from WEB_LIBRARIES
    at the first use - WebLibs). }
  WebLibraries: TDictionary<string, TWebLib>;
  { The books being downloaded now (Download book; under ServersLock). }
  Downloading: TStringList;
  { The whole-book fetches under way: the key (Download book's: the book;
    a cache copy's: CACHE_KEY + the book; an offered book's: OFFER_KEY +
    the book), its TDownState (zip 514; owns them; under ServersLock). }
  DownloadParts: TStringList;
  { Guards SliceServer - not ServersLock: its calls take ServersLock, and
    stopping it waits for them. }
  SliceLock: TCriticalSection;
  { The reader's own /slice (zip 472; under SliceLock; made at the first
    web audio played - WebSlice). }
  SliceServer: TWebSliceServer;

{ The web libraries, made from the directory the first time (under
  ServersLock).
  @returns(them) }
function WebLibs: TDictionary<string, TWebLib>;
var
  L: TWebLib;
  I: Integer;
begin
  if WebLibraries = nil then
  begin
    WebLibraries := TDictionary<string, TWebLib>.Create;
    for I := Low(WEB_LIBRARIES) to High(WEB_LIBRARIES) do
    begin
      L := Default(TWebLib);
      L.Info := WEB_LIBRARIES[I];
      WebLibraries.Add(LowerCase(L.Info.Id), L);
    end;
  end;
  Result := WebLibraries;
end;

function IsStreamName(const AName: string): Boolean;
begin
  Result := AName.StartsWith(STREAM_SCHEME, True) or AName.StartsWith(WEB_SCHEME, True);
end;

function IsWebName(const AName: string): Boolean;
begin
  Result := AName.StartsWith(WEB_SCHEME, True);
end;

function WebTree(const AId: string): string;
begin
  Result := WEB_SCHEME + AId + '/';
end;

function WebLibraryInfo(const AId: string; out AInfo: TWebLibraryInfo): Boolean;
var
  I: Integer;
begin
  for I := Low(WEB_LIBRARIES) to High(WEB_LIBRARIES) do
    if SameText(WEB_LIBRARIES[I].Id, AId) then
    begin
      AInfo := WEB_LIBRARIES[I];
      Exit(True);
    end;
  AInfo := Default(TWebLibraryInfo);
  Result := False;
end;

function StreamTree(const AId: string): string;
begin
  Result := STREAM_SCHEME + AId + '/';
end;

function StreamSourceId(const ALibrary, AServer: string): string;
begin
  Result := LowerCase(ALibrary) + '@' + LowerCase(AServer);
end;

{ The id part of a BookManager's address, cut at its '@'.
  @param(AName  the address)
  @param(ALibrary  before it ('' when there is no '@'))
  @param(AServer  after it, or the whole)
  @returns(it is a BookManager's address) }
function SplitSource(const AName: string; out ALibrary, AServer: string): Boolean;
var
  Id: string;
  P: Integer;
begin
  ALibrary := '';
  AServer := '';
  Result := AName.StartsWith(STREAM_SCHEME, True);
  if not Result then
    Exit;
  Id := Copy(AName, Length(STREAM_SCHEME) + 1, MaxInt);
  P := Pos('/', Id);
  if P > 0 then
    Id := Copy(Id, 1, P - 1);
  P := Pos('@', Id);
  ALibrary := LowerCase(Copy(Id, 1, P - 1));
  AServer := LowerCase(Copy(Id, P + 1, MaxInt));
end;

function StreamLibraryId(const AName: string): string;
var
  Server: string;
begin
  SplitSource(AName, Result, Server);
end;

function StreamServerId(const AName: string): string;
var
  Library_: string;
begin
  SplitSource(AName, Library_, Result);
end;

function StreamBookMoved(const AName, AFrom, ATo: string): string;
begin
  if (AFrom <> '') and AName.StartsWith(AFrom, True) then
    Result := ATo + Copy(AName, Length(AFrom) + 1, MaxInt)
  else
    Result := AName;
end;

function StreamBookName(const AId, APath: string): string;
begin
  Result := StreamTree(AId) + TNetEncoding.URL.Encode(APath);
end;

{ A streamed address taken apart: the BookManager's id and the path (''
  for a "folder").
  @param(AName  the address)
  @param(AId  the id)
  @param(APath  the path)
  @returns(it is a streamed address) }
function SplitName(const AName: string; out AId, APath: string): Boolean;
var
  Rest: string;
  P: Integer;
begin
  AId := '';
  APath := '';
  Result := IsStreamName(AName);
  if not Result then
    Exit;
  // bookmanager://ID/PATH or library://ID/PATH
  if IsWebName(AName) then
    Rest := Copy(AName, Length(WEB_SCHEME) + 1, MaxInt)
  else
    Rest := Copy(AName, Length(STREAM_SCHEME) + 1, MaxInt);
  P := Pos('/', Rest);
  if P = 0 then
  begin
    AId := Rest;
    Exit;
  end;
  AId := Copy(Rest, 1, P - 1);
  APath := TNetEncoding.URL.Decode(Copy(Rest, P + 1, MaxInt));
end;

function StreamBookPath(const AName: string): string;
var
  Id, Path: string;
begin
  SplitName(AName, Id, Path);
  Result := StringReplace(StringReplace(Path, '\', PathDelim, [rfReplaceAll]), '/', PathDelim, [rfReplaceAll]);
  // the same file the same path, with a server that begins it with a / and
  // one that does not
  if not Result.StartsWith(PathDelim) then
    Result := PathDelim + Result;
end;

function StreamBookBeside(const AName, AFile: string): string;
var
  Id, Path: string;
begin
  SplitName(AName, Id, Path);
  Result := Copy(AName, 1, AName.LastDelimiter('/') + 1) +
    TNetEncoding.URL.Encode(Copy(Path, 1, Path.LastDelimiter('\/') + 1) + AFile);
end;

function StreamBookFileName(const AName: string): string;
var
  Id, Path: string;
  P: Integer;
begin
  SplitName(AName, Id, Path);
  // the path is the computer's: Windows' \ or a Mac's /
  P := Path.LastDelimiter('\/');
  if P >= 0 then
    Result := Path.Substring(P + 1)
  else
    Result := Path;
end;

{ How a source is shown (Link-libraries 8), under ServersLock: "Kids' Books
  in Kitchen"; with no name of its own "Kitchen", and "Kitchen - 3f2a" when
  that server has others.
  @param(AId  the source's id)
  @returns(the name; '' when neither it nor its server is known) }
function SourceName(const AId: string): string;
var
  S, Host, Other: TStreamServer;
  Server: string;
  Several: Boolean;
begin
  Result := '';
  if Servers = nil then
    Exit;
  Server := Copy(AId, Pos('@', AId) + 1, MaxInt);
  if Servers.TryGetValue(Server, Host) then
    Result := Host.Name;
  if not Servers.TryGetValue(AId, S) then
    Exit;
  if S.LibraryName <> '' then
  begin
    if Result = '' then
      Exit(S.LibraryName);
    Exit(S.LibraryName + ' in ' + Result);
  end;
  Several := False;
  for Other in Servers.Values do
    if (Other.LibraryId <> '') and (Other.LibraryId <> S.LibraryId) and (Other.Port > 0) and
      SameText(Other.ServerId, Server) then
      Several := True;
  if Several and (Result <> '') then
    Result := Result + ' - ' + Copy(S.LibraryId, 1, 4);
end;

function StreamFolderName(const ATree: string): string;
var
  Id, Path, Shown: string;
  S: TStreamServer;
  Info: TWebLibraryInfo;
begin
  SplitName(ATree, Id, Path);
  // a web library: "Public library"
  if IsWebName(ATree) then
  begin
    if WebLibraryInfo(Id, Info) then
      Exit(Info.Name + ' library');
    Exit('the library ' + Id);
  end;
  Result := 'BookManager ' + Copy(Id, Pos('@', Id) + 1, MaxInt);
  Id := LowerCase(Id);
  ServersLock.Enter;
  try
    // a source's (zip 854)
    if Pos('@', Id) > 0 then
    begin
      Shown := SourceName(Id);
      if Shown <> '' then
        Result := Shown;
    end
    else if (Servers <> nil) and Servers.TryGetValue(Id, S) and (S.Name <> '') then
      Result := S.Name;
  finally
    ServersLock.Leave;
  end;
end;

function StreamBookIn(const AName, ATree: string): Boolean;
begin
  Result := IsStreamName(AName) and AName.StartsWith(ATree, True);
end;

function StreamLibraryOf(const AName: string): string;
var
  Id, Path: string;
begin
  Result := '';
  if not IsStreamName(AName) then
    Exit;
  if not IsWebName(AName) then
    Exit(LIBRARY_BOOKMANAGER);
  SplitName(AName, Id, Path);
  Result := LowerCase(Id);
end;

function WebListed(const ATree: string): Boolean;
var
  Id, Path: string;
  L: TWebLib;
begin
  Result := False;
  if not IsWebName(ATree) then
    Exit;
  SplitName(ATree, Id, Path);
  ServersLock.Enter;
  try
    Result := WebLibs.TryGetValue(LowerCase(Id), L) and L.Listed;
  finally
    ServersLock.Leave;
  end;
end;

{ A web library's book: its address and size, from the list as it came
  this run.
  @param(AName  library://ID/PATH)
  @param(AUrl  its https:// address)
  @param(ASize  its size (-1: not known))
  @returns(the list has come and gives it) }
function FindWebBook(const AName: string; out AUrl: string; out ASize: Int64): Boolean;
var
  Id, Path: string;
  L: TWebLib;
  B: TWebListed;
begin
  AUrl := '';
  ASize := -1;
  Result := False;
  if not IsWebName(AName) or not SplitName(AName, Id, Path) or (Path = '') then
    Exit;
  ServersLock.Enter;
  try
    if not WebLibs.TryGetValue(LowerCase(Id), L) or not L.Listed then
      Exit;
    for B in L.Books do
      if SameText(B.Path, Path) then
      begin
        AUrl := B.Url;
        ASize := B.Size;
        Exit(True);
      end;
  finally
    ServersLock.Leave;
  end;
end;

procedure StreamServerHeard(const AId, AName, AHost: string; APort: Integer; const AToken: string);
var
  S, Source: TStreamServer;
  Id, Key: string;
  Moved: Boolean;
begin
  if AId = '' then
    Exit;
  Id := LowerCase(AId);
  ServersLock.Enter;
  try
    if Servers = nil then
      Servers := TDictionary<string, TStreamServer>.Create;
    if not Servers.TryGetValue(Id, S) then
    begin
      S := Default(TStreamServer);
      S.Id := Id;
      S.ServerId := Id;
    end;
    // somewhere else now: to answer again before its books are reachable
    Moved := not SameText(S.Host, AHost) or (S.Port <> APort);
    if Moved then
    begin
      S.Answered := False;
      S.Asked := False;
    end;
    S.Name := AName;
    S.Host := AHost;
    S.Port := APort;
    S.Token := AToken;
    Servers.AddOrSetValue(Id, S);
    // its sources go where it goes (zip 854); one that is away (no port)
    // stays so until /libraries names it
    for Key in Servers.Keys.ToArray do
    begin
      Source := Servers[Key];
      if (Source.LibraryId = '') or (Source.ServerId <> Id) or (Source.Port <= 0) then
        Continue;
      Source.Host := AHost;
      Source.Port := APort;
      Source.Token := AToken;
      if Moved then
        Source.Answered := False;
      Servers[Key] := Source;
    end;
  finally
    ServersLock.Leave;
  end;
end;

procedure StreamServerLost(const AId: string);
var
  S: TStreamServer;
  Id, Key: string;
begin
  Id := LowerCase(AId);
  ServersLock.Enter;
  try
    if Servers = nil then
      Exit;
    // it and its sources: their lists are kept
    for Key in Servers.Keys.ToArray do
    begin
      S := Servers[Key];
      if S.ServerId <> Id then
        Continue;
      S.Port := 0;
      S.Answered := False;
      S.Asked := False;
      Servers[Key] := S;
    end;
  finally
    ServersLock.Leave;
  end;
end;

var
  { StreamSetStoreTargets' (OfferTargetsLock) - above every routine that
    reads them (a unit's variable is seen only below it: E2003 in 679). }
  OfferTargets: TArray<TStoreTarget>;
  { Guards OfferTargets. }
  OfferTargetsLock: TCriticalSection;

{ The file the copy of the streamed book AName is kept in (its address's
  hash - never a name from the book or BookManager). WITHOUT ITS SERVER
  (zip 854): the library's copy, wherever its card is. }
function CopyFileOf(const AName: string): string;
var
  Name, Library_, Server: string;
begin
  Name := LowerCase(AName);
  if SplitSource(Name, Library_, Server) and (Library_ <> '') then
    Name := STREAM_SCHEME + Library_ + Copy(Name, Length(STREAM_SCHEME) + Length(Library_) + Length(Server) + 2, MaxInt);
  Result := TPath.Combine(StreamCacheFolder, THashMD5.GetHashString(Name) + '.epub');
end;

{ Every place's Cache folder (zip 679): the storage places' (in their
  order), and StreamCacheFolder when it is not among them. }
function CacheFolders: TArray<string>;
var
  T: TStoreTarget;
  Own: Boolean;
begin
  Result := nil;
  Own := False;
  OfferTargetsLock.Enter;
  try
    for T in OfferTargets do
      if T.Cache <> '' then
      begin
        Result := Result + [T.Cache];
        if SameFileName(ExcludeTrailingPathDelimiter(T.Cache), ExcludeTrailingPathDelimiter(StreamCacheFolder)) then
          Own := True;
      end;
  finally
    OfferTargetsLock.Leave;
  end;
  if not Own and (StreamCacheFolder <> '') then
    Result := Result + [StreamCacheFolder];
end;

{ The whole copy of the streamed book AName in whichever place keeps it
  (zip 679), '' when none does. Nothing is checked or marked. ITS NAME IS
  CopyFileOf'S (zip 859): 854 made that one without the server and left
  this one with it - no copy was ever found again. }
function FindCopy(const AName: string): string;
var
  Name, Folder, F: string;
begin
  Result := '';
  if StreamCacheFolder = '' then
    Exit;
  Name := ExtractFileName(CopyFileOf(AName));
  for Folder in CacheFolders do
  begin
    F := TPath.Combine(Folder, Name);
    if FileExists(F) then
      Exit(F);
  end;
end;

procedure StreamSetStoreTargets(const ATargets: TArray<TStoreTarget>);
begin
  OfferTargetsLock.Enter;
  try
    OfferTargets := Copy(ATargets);
  finally
    OfferTargetsLock.Leave;
  end;
end;

function StreamCopyFile(const AName: string): string;
begin
  if (StreamCacheFolder = '') or not IsStreamName(AName) then
    Result := ''
  else
  begin
    // where it is (any place - zip 679), else where it would be here
    Result := FindCopy(AName);
    if Result = '' then
      Result := CopyFileOf(AName);
  end;
end;

function StreamHasCopy(const AName: string): Boolean;
var
  Id, Path: string;
begin
  Result := (StreamCacheFolder <> '') and SplitName(AName, Id, Path) and (Path <> '') and
    (FindCopy(AName) <> '');
end;

function StreamReachable(const AName: string): Boolean;
var
  Id, Path, Url: string;
  S: TStreamServer;
  Size: Int64;
begin
  Result := False;
  if not SplitName(AName, Id, Path) then
    Exit;
  if IsWebName(AName) then
  begin
    // a web library: its list came this run (and gave the book a size)
    if Path = '' then
      Result := WebListed(AName)
    else
      Result := FindWebBook(AName, Url, Size) and (Size > 0);
  end
  else
  begin
    ServersLock.Enter;
    try
      // heard, paired, and it has answered (not an announcement alone)
      // - and a book only of a source: an address from before zip 854 names
      // a server alone, which has none
      Result := (Servers <> nil) and Servers.TryGetValue(LowerCase(Id), S) and (S.Token <> '') and (S.Port > 0) and
        S.Answered and ((Path = '') or (S.LibraryId <> ''));
    finally
      ServersLock.Leave;
    end;
  end;
  // a book (not the "folder") with a copy here: readable without it (zip
  // 443)
  if not Result and (Path <> '') and (StreamCacheFolder <> '') then
    Result := FindCopy(AName) <> '';
end;

function StreamListing(const ATree: string): Boolean;
var
  Id, Path: string;
  S: TStreamServer;
begin
  Result := False;
  if IsWebName(ATree) or not SplitName(ATree, Id, Path) then
    Exit;
  ServersLock.Enter;
  try
    // heard (a port), not answered since, its list asked for: a BookManager
    // just come - not one gone with a call still out
    Result := (Servers <> nil) and Servers.TryGetValue(LowerCase(Id), S) and S.Refreshing and (S.Port > 0) and
      not S.Answered;
  finally
    ServersLock.Leave;
  end;
end;

function StreamNotPaired(const AWhy: string): Boolean;
var
  S: string;
begin
  S := LowerCase(Trim(AWhy));
  Result := (S = 'not paired') or (Copy(S, 1, 13) = 'not paired - ');
end;

function StreamPairDoubted(const AId: string): Boolean;
var
  S: TStreamServer;
begin
  Result := False;
  ServersLock.Enter;
  try
    if (Servers <> nil) and Servers.TryGetValue(LowerCase(AId), S) and S.Doubted then
    begin
      S.Doubted := False;
      Servers[LowerCase(AId)] := S;
      Result := True;
    end;
  finally
    ServersLock.Leave;
  end;
end;

function StreamBooks(const ATree: string; out ANote: string): TArray<string>;
var
  Id, Path: string;
  S: TStreamServer;
  L: TWebLib;
  I: Integer;
begin
  Result := nil;
  SplitName(ATree, Id, Path);
  ServersLock.Enter;
  try
    // a web library: as its list gave them this run
    if IsWebName(ATree) then
    begin
      if not WebLibs.TryGetValue(LowerCase(Id), L) then
      begin
        ANote := 'not a library this reader knows';
        Exit;
      end;
      if not L.Listed then
      begin
        ANote := L.Note;
        if ANote = '' then
          ANote := 'its list not here yet';
        Exit;
      end;
      ANote := '';
      SetLength(Result, Length(L.Books));
      for I := 0 to High(L.Books) do
        Result[I] := WebTree(L.Info.Id) + TNetEncoding.URL.Encode(L.Books[I].Path);
      Exit;
    end;
    if (Servers = nil) or not Servers.TryGetValue(LowerCase(Id), S) then
    begin
      ANote := 'not heard on the network yet';
      Exit;
    end;
    if not S.Listed then
    begin
      ANote := S.Note;
      if ANote = '' then
        ANote := 'its books not listed yet';
      Exit;
    end;
    ANote := '';
    SetLength(Result, Length(S.Books));
    for I := 0 to High(S.Books) do
      Result[I] := StreamBookName(Id, S.Books[I].Path);
  finally
    ServersLock.Leave;
  end;
end;

{ AName as a file name of the books folder: no folders, nothing a file
  system refuses ('' when nothing is left). BookManager's name of the
  file - never a path inside a book. }
function OfferFileName(const AName: string): string;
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

{ Tells AOffer's taker in the window's thread (StreamOfferReceived). }
procedure OfferArrived(const AFileName: string);
var
  Told: TProc<string>;
  F: string;
begin
  Told := StreamOfferReceived;
  F := AFileName;
  if Assigned(Told) then
    TThread.Queue(nil,
      procedure
      begin
        Told(F);
      end);
end;

{ A client for the BookManager AServer (zip 529: the one place one is
  made), named as this reader is to BookManager (StreamClientName;
  "EpubReader" when it has no name yet).
  @param(AServer  the BookManager)
  @returns(the client - the caller frees it) }
function ServerClient(const AServer: TStreamServer): TLinkClient;
var
  Name: string;
begin
  Name := StreamClientName;
  if Name = '' then
    Name := 'EpubReader';
  Result := TLinkClient.Create(AServer.Host, AServer.Port, Name, AServer.Token);
  // link 2 (zip 692): its calls signed, the token never sent
  if StreamReaderId <> '' then
    Result.UseLink2(StreamReaderId, AServer.ServerId);
  // its library's books (zip 854; '' for a server's own calls)
  Result.Library_ := AServer.LibraryId;
end;

{ A fetch's state, not listed yet (the caller adds it to DownloadParts).
  @param(ATitle  its log lines' start)
  @param(ASize  the book's size (-1: not known))
  @returns(the state) }
function NewDownState(const ATitle: string; ASize: Int64): TDownState;
begin
  Result := TDownState.Create;
  Result.Size := ASize;
  Result.Title := ATitle;
  Result.Watch := TStopwatch.StartNew;
  Result.CancelMs := -1;
  Result.FirstDone := -1;
end;

{ A fetch's state listed under AKey (a cache copy's, an offered book's -
  Download book lists its own with Downloading).
  @param(AKey  its key)
  @param(ATitle  its log lines' start)
  @param(ASize  the book's size (-1: not known)) }
procedure FetchBegin(const AKey, ATitle: string; ASize: Int64);
begin
  ServersLock.Enter;
  try
    if DownloadParts.IndexOf(AKey) < 0 then
      DownloadParts.AddObject(AKey, NewDownState(ATitle, ASize));
  finally
    ServersLock.Leave;
  end;
end;

{ The fetch AKey's state dropped (it ended).
  @param(AKey  its key) }
procedure FetchEnd(const AKey: string);
var
  K: Integer;
begin
  ServersLock.Enter;
  try
    K := DownloadParts.IndexOf(AKey);
    if K >= 0 then
      DownloadParts.Delete(K);
  finally
    ServersLock.Leave;
  end;
end;

{ Book ABook fetched whole into ATarget (zip 529 - THE ONE WHOLE-BOOK
  FETCH: an offered book taken, a cache copy kept, Download book): from
  the cache's copy when there is one (copied a block at a time), else
  from a web library by HTTPS ranges, else from its BookManager's /book -
  into ATarget.part, never sized ahead, put in place when whole. The
  bytes are told to the fetch AKey's state (DownloadBytes: progress, the
  log's lines, a cancel), and a BookManager's client is its state's
  while it fetches (a cancel closes it). A thread's.
  @param(ABook  the book (bookmanager://... or library://...))
  @param(ATarget  the file)
  @param(AKey  its state's key in DownloadParts (none there: nothing told))
  @param(AExpected  the book's size when the caller knows it and the list
    may not (an offered book's; -1 = the list's). Never more bytes are
    written than the size known - zip 660)
  @param(AMaxRate  at most this many bytes a second over the network (0 =
    as fast as it comes; zip 702 - the cache's copy while a book plays)
  @raises(Exception when it cannot be fetched, EDownloadCancelled when
    cancelled) }
procedure FetchWhole(const ABook, ATarget, AKey: string; AExpected: Int64 = -1; AMaxRate: Int64 = 0); forward;

{ The books AOffers of the BookManager AServer taken into
  StreamOfferFolder (zip 442), one at a time (a thread's - StreamRefresh's):
  each fetched whole (FetchWhole, zip 529: the cache's copy or
  BookManager's /book into a .part, put in place when whole; counted and
  logged), then BookManager told (POST /taken; why not, when it was not:
  no room - STREAM_KEEP_FREE always left - or the download failed). A
  book there already with the same size is not fetched again. }
procedure TakeOffers(const AServer: TStreamServer; const AOffers: TArray<TStreamOffer>);
var
  Client: TLinkClient;
  Off: TStreamOffer;
  Why: string;
  N: Integer;
  Mine: Boolean;

  { Takes AOffer.
    @returns('' when taken (or here already), else why not) }
  function TakeOne(const AOffer: TStreamOffer): string;
  var
    FileName, Target, Book, Folder, Why: string;
    Room: Int64;
    K: Integer;
    Watch: TStopwatch;
    Targets: TArray<TStoreTarget>;
  begin
    Result := '';
    FileName := OfferFileName(AOffer.Name);
    if (FileName = '') or not SameText(ExtractFileExt(FileName), '.epub') then
      Exit('not an EPUB book');
    // no size said: not taken (zip 660 - the room could not be checked,
    // and it was taken all the same)
    if AOffer.Size < 0 then
      Exit('its size was not said');
    // where: the storage places' order, limits and room (zip 677), as a
    // download - else the offers' folder as before
    Folder := StreamOfferFolder;
    OfferTargetsLock.Enter;
    try
      Targets := Copy(OfferTargets);
    finally
      OfferTargetsLock.Leave;
    end;
    if Length(Targets) > 0 then
    begin
      if not StoreChooseDownload(Targets, AOffer.Size, '', Folder, Why) then
        Exit('no room: ' + Why);
    end;
    ForceDirectories(Folder);
    Target := TPath.Combine(Folder, FileName);
    // here already (the same size): nothing fetched
    if FileExists(Target) and (TFile.GetSize(Target) = AOffer.Size) then
    begin
      DebugLog(Format('stream: %s offers %s - here already', [AServer.Name, FileName]));
      OfferArrived(Target);
      Exit;
    end;
    // another book of that name here: this one beside it
    K := 2;
    while FileExists(Target) do
    begin
      Target := TPath.Combine(Folder, Format('%s (%d)%s', [ChangeFileExt(FileName, ''), K,
        ExtractFileExt(FileName)]));
      Inc(K);
    end;
    // never the device's last space (CLAUDE.md)
    Room := LinkFreeSpace(Folder);
    if (Room >= 0) and (Room - AOffer.Size < STREAM_KEEP_FREE) then
      Exit(Format('no room: %d MB free, %d MB needed, %d MB always left', [Room div (1024 * 1024),
        AOffer.Size div (1024 * 1024), STREAM_KEEP_FREE div (1024 * 1024)]));
    DebugLog(Format('stream: %s offers %s (%d MB) - taking it', [AServer.Name, FileName,
      AOffer.Size div (1024 * 1024)]));
    Watch := TStopwatch.StartNew;
    Book := StreamBookName(AServer.Id, AOffer.Path);
    FetchBegin(OFFER_KEY + Book, 'stream: ' + FileName, AOffer.Size);
    try
      FetchWhole(Book, Target, OFFER_KEY + Book, AOffer.Size);
    finally
      FetchEnd(OFFER_KEY + Book);
    end;
    DebugLog(Format('stream: %s taken in %.1f s - %s', [FileName, Watch.Elapsed.TotalSeconds, Target]));
    OfferArrived(Target);
  end;

begin
  if StreamOfferFolder = '' then
    Exit;
  Client := ServerClient(AServer);
  try
    for Off in AOffers do
    begin
      // being taken by an earlier list's thread: left to it
      ServersLock.Enter;
      try
        Mine := Taking.IndexOf(Off.Path) < 0;
        if Mine then
          Taking.Add(Off.Path);
      finally
        ServersLock.Leave;
      end;
      if not Mine then
        Continue;
      try
        try
          Why := TakeOne(Off);
        except
          on E: Exception do
            Why := E.Message;
        end;
        if Why <> '' then
          DebugLog(Format('stream: %s offers %s - not taken: %s', [AServer.Name, Off.Name, Why]));
        // BookManager told: taken, or why not
        try
          Client.Taken(Off.Path, Why);
        except
          on E: Exception do
            DebugLog('stream: BookManager not told - ' + E.Message);
        end;
      finally
        ServersLock.Enter;
        try
          N := Taking.IndexOf(Off.Path);
          if N >= 0 then
            Taking.Delete(N);
        finally
          ServersLock.Leave;
        end;
      end;
    end;
  finally
    Client.Free;
  end;
end;

{ What a list lets a reader do with a book (zip 473, notes/Link-protocol.md
  sections 7 and 10): "downloadable" - "always" (not given: always) or
  "never"; a value not known yet (a later restriction) is taken as never -
  and "streamable" (not given: true). A book not streamable is not shown
  (owner 2026-11-29 19:07: "if streamable is false hide the book"): left
  out.
  @param(E  the book's entry)
  @param(ADownloadable  it may be kept whole on the device)
  @param(AStreamable  it may be read by blocks)
  @returns(it is shown: streamable) }
function BookRights(E: TJSONObject; out ADownloadable, AStreamable: Boolean): Boolean;
var
  V: TJSONValue;
  Down: string;
begin
  Down := 'always';
  V := E.GetValue('downloadable');
  if V is TJSONString then
    Down := LowerCase(Trim(TJSONString(V).Value));
  ADownloadable := (Down = '') or (Down = 'always');
  AStreamable := True;
  V := E.GetValue('streamable');
  if V is TJSONBool then
    AStreamable := TJSONBool(V).AsBoolean;
  Result := AStreamable;
end;

{ APath percent-encoded for an address's path: what is not a letter, a
  digit or one of - . _ ~ / as %XX of its UTF-8 bytes.
  @param(APath  the path)
  @returns(the encoded path) }
function EncodeUrlPath(const APath: string): string;
var
  Bytes: TBytes;
  B: Byte;
begin
  Result := '';
  Bytes := TEncoding.UTF8.GetBytes(APath);
  for B in Bytes do
    if (B in [Ord('A')..Ord('Z'), Ord('a')..Ord('z'), Ord('0')..Ord('9')]) or
      (B in [Ord('-'), Ord('.'), Ord('_'), Ord('~'), Ord('/')]) then
      Result := Result + Char(B)
    else
      Result := Result + '%' + IntToHex(B, 2);
end;

{ A web book's address from its path in a list: an address of its own, or
  a name beside the list (library.json's folder). HTTPS only (Apple's ATS
  - and nothing goes to the web in the clear).
  @param(APath  the path)
  @param(AListUrl  the list's address)
  @returns(the address; '' when it is not https) }
function WebBookUrl(const APath, AListUrl: string): string;
var
  P: Integer;
begin
  if Pos('://', APath) > 0 then
    Result := APath
  else
  begin
    P := AListUrl.LastDelimiter('/');
    Result := Copy(AListUrl, 1, P + 1) + EncodeUrlPath(APath);
  end;
  if not Result.StartsWith('https://', True) then
    Result := '';
end;

{ A web book's size: a 1-byte range asked, the whole from its
  Content-Range ("bytes 0-0/27390563").
  @param(AClient  the client)
  @param(AUrl  the book)
  @returns(the size; -1 when it is not given) }
function WebSizeOf(AClient: THTTPClient; const AUrl: string): Int64;
var
  Mem: TMemoryStream;
  Resp: IHTTPResponse;
  Range: string;
  P: Integer;
begin
  Result := -1;
  Mem := TMemoryStream.Create;
  try
    try
      Resp := AClient.Get(AUrl, Mem, [TNetHeader.Create('Range', 'bytes=0-0')]);
      if Resp.StatusCode <> 206 then
        Exit;
      Range := Resp.HeaderValue['Content-Range'];
      P := Range.LastDelimiter('/');
      if P >= 0 then
        Result := StrToInt64Def(Trim(Range.Substring(P + 1)), -1);
    except
      on E: Exception do
        DebugLog('stream: ' + AUrl + ' - its size not asked: ' + E.Message);
    end;
  finally
    Mem.Free;
  end;
end;

{ A web library's client, its timeouts set.
  @returns(the client (the caller frees it)) }
function NewWebClient: THTTPClient;
begin
  Result := THTTPClient.Create;
  Result.ConnectionTimeout := WEB_TIMEOUT_MS;
  Result.ResponseTimeout := WEB_TIMEOUT_MS;
end;

{ The web library AId asked for its list (library.json), in a thread -
  unless it is being asked now (StreamRefresh's half for library://).
  AOnDone in the window's thread when the list came and is not what it
  was (or it is its first this run).
  @param(AId  the library's id)
  @param(AOnDone  told when it changed (nil: not told)) }
procedure WebRefresh(const AId: string; const AOnDone: TProc);
var
  Key: string;
  L: TWebLib;
  Done: TProc;
begin
  Done := AOnDone;
  Key := LowerCase(AId);
  ServersLock.Enter;
  try
    if not WebLibs.TryGetValue(Key, L) or L.Refreshing then
      Exit;
    L.Refreshing := True;
    WebLibs[Key] := L;
  finally
    ServersLock.Leave;
  end;
  DebugLog('stream: the ' + L.Info.Name + ' library''s list asked for - ' + L.Info.ListUrl);
  TThread.CreateAnonymousThread(
    procedure
    var
      Client: THTTPClient;
      Resp: IHTTPResponse;
      V, Item: TJSONValue;
      A: TJSONArray;
      E: TJSONObject;
      B: TWebListed;
      Books: TArray<TWebListed>;
      Why, Extra: string;
      Watch: TStopwatch;
      Changed: Boolean;
      Cur: TWebLib;
      I, NoSize: Integer;
    begin
      Books := nil;
      Why := '';
      NoSize := 0;
      Watch := TStopwatch.StartNew;
      try
        Client := NewWebClient;
        try
          Resp := Client.Get(L.Info.ListUrl);
          if Resp.StatusCode <> 200 then
            raise Exception.CreateFmt('HTTP %d', [Resp.StatusCode]);
          V := TJSONObject.ParseJSONValue(Resp.ContentAsString(TEncoding.UTF8));
          try
            if not (V is TJSONObject) or not TJSONObject(V).TryGetValue<TJSONArray>('books', A) then
              raise Exception.Create('its answer is not a list of books');
            for Item in A do
              if Item is TJSONObject then
              begin
                E := TJSONObject(Item);
                B := Default(TWebListed);
                B.Path := E.GetValue<string>('path', '');
                if B.Path = '' then
                  Continue;
                B.Url := WebBookUrl(B.Path, L.Info.ListUrl);
                if B.Url = '' then
                begin
                  DebugLog('stream: ' + B.Path + ' left out - not an https address');
                  Continue;
                end;
                // not streamable: hidden (zip 473)
                if not BookRights(E, B.Downloadable, B.Streamable) then
                begin
                  DebugLog('stream: ' + B.Path + ' left out - not streamable');
                  Continue;
                end;
                B.Size := E.GetValue<Int64>('size', -1);
                // no size in the list: a 1-byte range says it
                if B.Size <= 0 then
                begin
                  B.Size := WebSizeOf(Client, B.Url);
                  if B.Size > 0 then
                    DebugLog(Format('stream: %s - its size asked: %d bytes', [B.Path, B.Size]))
                  else
                  begin
                    DebugLog('stream: ' + B.Path + ' - no size (unavailable)');
                    Inc(NoSize);
                  end;
                end;
                Books := Books + [B];
              end;
          finally
            V.Free;
          end;
        finally
          Client.Free;
        end;
      except
        on Ex: Exception do
          Why := Ex.Message;
      end;
      Changed := False;
      ServersLock.Enter;
      try
        if WebLibs.TryGetValue(Key, Cur) then
        begin
          Cur.Refreshing := False;
          Cur.Note := Why;
          if Why = '' then
          begin
            Changed := not Cur.Listed or (Length(Cur.Books) <> Length(Books));
            if not Changed then
              for I := 0 to High(Books) do
                if not SameText(Books[I].Path, Cur.Books[I].Path) or (Books[I].Size <> Cur.Books[I].Size) or
                  (Books[I].Downloadable <> Cur.Books[I].Downloadable) or
                  (Books[I].Streamable <> Cur.Books[I].Streamable) then
                begin
                  Changed := True;
                  Break;
                end;
            Cur.Books := Books;
            Cur.Listed := True;
          end;
          WebLibs[Key] := Cur;
        end;
      finally
        ServersLock.Leave;
      end;
      if Why <> '' then
        DebugLog(Format('stream: the %s library gave no list - %s (%.1f s)', [L.Info.Name, Why,
          Watch.Elapsed.TotalSeconds]))
      else
      begin
        Extra := '';
        if NoSize > 0 then
          Extra := Format(', %d with no size (unavailable)', [NoSize]);
        DebugLog(Format('stream: the %s library has %d book(s)%s - its books can be read (%.1f s)',
          [L.Info.Name, Length(Books), Extra, Watch.Elapsed.TotalSeconds]));
      end;
      if Changed and Assigned(Done) then
        TThread.Queue(nil,
          procedure
          begin
            Done();
          end);
    end).Start;
end;

type
  { A library as /libraries names it (zip 854). }
  TLibraryNamed = record
    { Its id. }
    Id: string;
    { Its name. }
    Name: string;
    { Its revision. }
    Revision: string;
    { Its list is ready. }
    Ready: Boolean;
  end;

{ The server AServer has the libraries AHere now and no other: under
  ServersLock.
  @param(AServer  its id)
  @param(AHere  the libraries)
  @param(ANote  why there is none)
  @param(ATrees  their books folders)
  @returns(another answer than the last) }
function LibrariesTaken(const AServer: string; const AHere: TArray<TLibraryNamed>; const ANote: string;
  out ATrees: TArray<string>): Boolean;
var
  Host, S: TStreamServer;
  L: TLibraryNamed;
  Id, Key: string;
  I: Integer;
  Here: Boolean;
begin
  Result := False;
  ATrees := nil;
  if not Servers.TryGetValue(AServer, Host) then
    Exit;
  Result := not Host.Answered or (Host.Note <> ANote);
  Host.Answered := Host.Port > 0;
  Host.Note := ANote;
  Servers[AServer] := Host;
  for L in AHere do
  begin
    Id := StreamSourceId(L.Id, AServer);
    SetLength(ATrees, Length(ATrees) + 1);
    ATrees[High(ATrees)] := StreamTree(Id);
    if not Servers.TryGetValue(Id, S) then
    begin
      S := Default(TStreamServer);
      S.Id := Id;
      S.ServerId := AServer;
      S.LibraryId := LowerCase(L.Id);
    end;
    if (S.Port <= 0) or (S.LibraryName <> L.Name) or (S.Unready = L.Ready) then
      Result := True;
    S.LibraryName := L.Name;
    S.Name := Host.Name;
    S.Host := Host.Host;
    S.Port := Host.Port;
    S.Token := Host.Token;
    S.Revision := L.Revision;
    S.Unready := not L.Ready;
    // the list we have is the one it would give: no call for it
    if L.Ready and S.Listed and (S.ListedRevision = L.Revision) and (S.Port > 0) then
    begin
      if not S.Answered then
        Result := True;
      S.Answered := True;
    end;
    if S.Unready then
      S.Note := 'its books are being read there';
    Servers.AddOrSetValue(Id, S);
  end;
  // one it does not name: away, its list kept
  for Key in Servers.Keys.ToArray do
  begin
    S := Servers[Key];
    if (S.LibraryId = '') or (S.ServerId <> AServer) or (S.Port <= 0) then
      Continue;
    Here := False;
    for I := 0 to High(AHere) do
      if SameText(AHere[I].Id, S.LibraryId) then
        Here := True;
    if Here then
      Continue;
    S.Port := 0;
    S.Answered := False;
    Servers[Key] := S;
    Result := True;
  end;
end;

function StreamLibrariesDue(const AId, AChanges: string): Boolean;
var
  S: TStreamServer;
begin
  Result := False;
  ServersLock.Enter;
  try
    if (Servers <> nil) and Servers.TryGetValue(LowerCase(AId), S) then
      Result := not S.Refreshing and (not S.Asked or (S.AskedChanges <> AChanges));
  finally
    ServersLock.Leave;
  end;
end;

function StreamListDue(const ATree: string): Boolean;
var
  Id, Path: string;
  S: TStreamServer;
begin
  Result := False;
  SplitName(ATree, Id, Path);
  ServersLock.Enter;
  try
    if (Servers <> nil) and Servers.TryGetValue(LowerCase(Id), S) then
      Result := (S.LibraryId <> '') and (S.Port > 0) and not S.Unready and
        (not S.Answered or not S.Listed or (S.ListedRevision <> S.Revision));
  finally
    ServersLock.Leave;
  end;
end;

function StreamServerHas(const AId: string; out ALibraries, ABooks: Integer; out AComing: Boolean;
  out ANote: string): Boolean;
var
  S: TStreamServer;
begin
  Result := False;
  ALibraries := 0;
  ABooks := 0;
  AComing := False;
  ANote := '';
  ServersLock.Enter;
  try
    if (Servers = nil) or not Servers.TryGetValue(LowerCase(AId), S) then
      Exit;
    Result := (S.Port > 0) and S.Answered;
    AComing := S.Refreshing and not S.Answered;
    ANote := S.Note;
    for S in Servers.Values do
      if (S.LibraryId <> '') and SameText(S.ServerId, AId) and (S.Port > 0) then
      begin
        Inc(ALibraries);
        if S.Answered then
          Inc(ABooks, Length(S.Books))
        else
          AComing := True;
      end;
  finally
    ServersLock.Leave;
  end;
end;

procedure StreamLibrariesRefresh(const AId, AChanges: string; const AOnDone: TProc<TArray<string>, Boolean>);
var
  S: TStreamServer;
  Done: TProc<TArray<string>, Boolean>;
begin
  // (a parameter is not captured: a copy)
  Done := AOnDone;
  ServersLock.Enter;
  try
    if (Servers = nil) or not Servers.TryGetValue(LowerCase(AId), S) or S.Refreshing or (S.Token = '') or
      (S.Port <= 0) then
      Exit;
    S.Refreshing := True;
    // one that does not answer is asked again at the look that asks all
    // (STREAM_LOOK_MS), not at each
    S.Asked := True;
    S.AskedChanges := AChanges;
    Servers[S.Id] := S;
  finally
    ServersLock.Leave;
  end;
  TThread.CreateAnonymousThread(
    procedure
    var
      Client: TLinkClient;
      O: TJSONObject;
      A: TJSONArray;
      V: TJSONValue;
      L: TLibraryNamed;
      Here: TArray<TLibraryNamed>;
      Trees: TArray<string>;
      Cur: TStreamServer;
      Why, Note: string;
      Doubt, Changed, Answered: Boolean;
    begin
      Here := nil;
      Trees := nil;
      Why := '';
      Note := '';
      try
        Client := ServerClient(S);
        try
          O := Client.Libraries;
          try
            if not O.TryGetValue<TJSONArray>('libraries', A) then
              raise ELinkError.Create('its answer names no libraries');
            for V in A do
              if V is TJSONObject then
              begin
                L := Default(TLibraryNamed);
                L.Id := LowerCase(V.GetValue<string>('id', ''));
                L.Name := LinkTidy(V.GetValue<string>('name', ''));
                L.Revision := LinkTidy(V.GetValue<string>('revision', ''));
                L.Ready := V.GetValue<Boolean>('ready', False);
                // (an id goes into an address: only a real one)
                if LinkIsId(L.Id) then
                  Here := Here + [L];
              end;
            Note := LinkTidy(O.GetValue<string>('note', ''));
          finally
            O.Free;
          end;
        finally
          Client.Free;
        end;
      except
        on Ex: Exception do
          Why := Ex.Message;
      end;
      Doubt := (Why <> '') and (StreamReaderId <> '') and StreamNotPaired(Why);
      if Doubt then
        LinkForgetSession(S.Id, StreamReaderId, '');
      Changed := False;
      Answered := False;
      ServersLock.Enter;
      try
        if Servers.TryGetValue(S.Id, Cur) then
        begin
          Cur.Refreshing := False;
          if Doubt then
            Cur.Doubted := True;
          Servers[S.Id] := Cur;
          // (lost or elsewhere since it was asked: its answer is of then)
          if (Why = '') and (Cur.Port = S.Port) and SameText(Cur.Host, S.Host) then
          begin
            Changed := LibrariesTaken(S.Id, Here, Note, Trees);
            Answered := True;
          end;
        end;
      finally
        ServersLock.Leave;
      end;
      if Doubt then
        DebugLog(Format('stream: %s did not name its libraries - %s; its pairing to be proved again', [S.Name, Why]))
      else if Why <> '' then
        DebugLog(Format('stream: %s did not name its libraries - %s', [S.Name, Why]))
      else if Changed and (Length(Here) = 0) then
        DebugLog(Format('stream: %s has no library now (%s)', [S.Name, Note]))
      else if Changed then
        DebugLog(Format('stream: %s has %d library(s) now: %s', [S.Name, Length(Here), string.Join(', ', Trees)]));
      if Answered and Assigned(Done) then
        TThread.Queue(nil,
          procedure
          begin
            Done(Trees, Changed);
          end);
    end).Start;
end;

procedure StreamRefresh(const ATree: string; const AOnDone: TProc);
var
  Id, Path: string;
  S: TStreamServer;
  Done: TProc;
  TreeName: string;
begin
  // (a parameter is not captured: a copy)
  Done := AOnDone;
  TreeName := ATree;
  SplitName(ATree, Id, Path);
  // a web library: its library.json (zip 471)
  if IsWebName(ATree) then
  begin
    WebRefresh(Id, Done);
    Exit;
  end;
  ServersLock.Enter;
  try
    // (a source: a server's own record has no books - zip 854)
    if (Servers = nil) or not Servers.TryGetValue(LowerCase(Id), S) or (S.LibraryId = '') or S.Refreshing or
      (S.Token = '') or (S.Port <= 0) then
      Exit;
    S.Refreshing := True;
    Servers[S.Id] := S;
  finally
    ServersLock.Leave;
  end;
  TThread.CreateAnonymousThread(
    procedure
    var
      Client: TLinkClient;
      O, E: TJSONObject;
      A: TJSONArray;
      V: TJSONValue;
      Books: TArray<TStreamListed>;
      L: TStreamListed;
      Offers: TArray<TStreamOffer>;
      Off: TStreamOffer;
      Why: string;
      Changed, Doubt, Gone: Boolean;
      Cur, Host: TStreamServer;
      Revision: string;
      I: Integer;
    begin
      Books := nil;
      Offers := nil;
      Why := '';
      try
        // its name with the list (zip 436: BookManager's Reader tab names it)
        Client := ServerClient(S);
        try
          O := Client.Books;
          try
            // of the library asked for, whole (zip 854) - else no list
            Revision := O.GetValue<string>('revision', '');
            if not SameText(O.GetValue<string>('library', ''), S.LibraryId) or not O.TryGetValue<TJSONArray>('books',
              A) then
              raise ELinkError.Create('its answer is not this library''s list');
            for V in A do
                if V is TJSONObject then
                begin
                  E := TJSONObject(V);
                  L := Default(TStreamListed);
                  L.Path := E.GetValue<string>('path', '');
                  L.Size := E.GetValue<Int64>('size', -1);
                  // not streamable: hidden (zip 473)
                  if not BookRights(E, L.Downloadable, L.Streamable) then
                    DebugLog('stream: ' + L.Path + ' left out - not streamable')
                  else if L.Path <> '' then
                    Books := Books + [L];
                end;
            // books offered to this reader (zip 442)
            if O.TryGetValue<TJSONArray>('offers', A) then
              for V in A do
                if V is TJSONObject then
                begin
                  E := TJSONObject(V);
                  Off.Path := E.GetValue<string>('path', '');
                  Off.Name := E.GetValue<string>('name', '');
                  Off.Size := E.GetValue<Int64>('size', -1);
                  if Off.Path <> '' then
                    Offers := Offers + [Off];
                end;
          finally
            O.Free;
          end;
        finally
          Client.Free;
        end;
      except
        on Ex: Exception do
          Why := Ex.Message;
      end;
      // refused as "not paired" (zip 828 - PicoPanel's handoff 18: a
      // pairing ended at the panel; a wrong proof says the same): the
      // session dropped, the pairing proved again before anything more is
      // sent (uReaderStreams' Proved) - and only that proof's answer
      // forgets it, never this
      Doubt := (Why <> '') and (StreamReaderId <> '') and StreamNotPaired(Why);
      if Doubt then
        LinkForgetSession(S.ServerId, StreamReaderId, '');
      // another card is in it since (zip 854: 409): not there - nothing is
      // taken off, and the server is asked for its libraries at the next look
      Gone := Pos('library not here', Why) > 0;
      Changed := False;
      ServersLock.Enter;
      try
        if Servers.TryGetValue(S.Id, Cur) then
        begin
          Cur.Refreshing := False;
          Cur.Note := Why;
          if Gone then
          begin
            Cur.Port := 0;
            Cur.Answered := False;
          end;
          // (the server's pairing is doubted, its libraries asked again)
          if (Doubt or Gone) and Servers.TryGetValue(S.ServerId, Host) then
          begin
            if Doubt then
              Host.Doubted := True;
            if Gone then
              Host.Asked := False;
            Servers[S.ServerId] := Host;
          end;
          if Why = '' then
          begin
            Changed := not Cur.Listed or (Length(Cur.Books) <> Length(Books));
            if not Changed then
              for I := 0 to High(Books) do
                if not SameText(Books[I].Path, Cur.Books[I].Path) or (Books[I].Size <> Cur.Books[I].Size) or
                  (Books[I].Downloadable <> Cur.Books[I].Downloadable) or
                  (Books[I].Streamable <> Cur.Books[I].Streamable) then
                begin
                  Changed := True;
                  Break;
                end;
            Cur.Books := Books;
            Cur.ListedRevision := Revision;
            Cur.Listed := True;
            // its first answer: its books reachable now - the library shown
            // again even when the list is the same as before
            if not Cur.Answered then
              Changed := True;
            Cur.Answered := True;
          end;
          Servers[S.Id] := Cur;
        end;
      finally
        ServersLock.Leave;
      end;
      if Doubt then
        DebugLog(Format('stream: %s gave no list - %s; its pairing to be proved again', [StreamFolderName(TreeName),
          Why]))
      else if Why <> '' then
        DebugLog(Format('stream: %s gave no list - %s', [StreamFolderName(TreeName), Why]))
      else if Changed then
        DebugLog(Format('stream: %s has %d book(s)', [StreamFolderName(TreeName), Length(Books)]));
      if (Changed or Gone) and Assigned(Done) then
        TThread.Queue(nil,
          procedure
          begin
            Done();
          end);
      // the books offered: taken now, one at a time, in this thread (no
      // other list is asked for meanwhile)
      if (Why = '') and (Length(Offers) > 0) then
        TakeOffers(S, Offers);
    end).Start;
end;

{ The BookManager of a streamed book, and the book's path and size there.
  @param(AName  the book)
  @param(AServer  its BookManager)
  @param(APath  the path)
  @param(ASize  the size (-1: not listed))
  @returns(its BookManager is known and may be called) }
function FindServer(const AName: string; out AServer: TStreamServer; out APath: string; out ASize: Int64): Boolean;
var
  Id: string;
  L: TStreamListed;
begin
  ASize := -1;
  Result := False;
  if IsWebName(AName) or not SplitName(AName, Id, APath) or (APath = '') then
    Exit;
  ServersLock.Enter;
  try
    // (a source's: a server alone has no books - zip 854)
    Result := (Servers <> nil) and Servers.TryGetValue(LowerCase(Id), AServer) and (AServer.LibraryId <> '') and
      (AServer.Token <> '') and (AServer.Port > 0);
    if Result then
      for L in AServer.Books do
        if SameText(L.Path, APath) then
        begin
          ASize := L.Size;
          Break;
        end;
  finally
    ServersLock.Leave;
  end;
end;

function StreamRights(const AName: string; out ADownloadable, AStreamable: Boolean): Boolean;
var
  Id, Path: string;
  S: TStreamServer;
  L: TWebLib;
  B: TStreamListed;
  W: TWebListed;
begin
  ADownloadable := True;
  AStreamable := True;
  Result := False;
  if not SplitName(AName, Id, Path) or (Path = '') then
    Exit;
  ServersLock.Enter;
  try
    if IsWebName(AName) then
    begin
      if WebLibs.TryGetValue(LowerCase(Id), L) then
        for W in L.Books do
          if SameText(W.Path, Path) then
          begin
            ADownloadable := W.Downloadable;
            AStreamable := W.Streamable;
            Exit(True);
          end;
    end
    else if (Servers <> nil) and Servers.TryGetValue(LowerCase(Id), S) then
      for B in S.Books do
        if SameText(B.Path, Path) then
        begin
          ADownloadable := B.Downloadable;
          AStreamable := B.Streamable;
          Exit(True);
        end;
  finally
    ServersLock.Leave;
  end;
end;

function StreamBookSize(const AName: string): Int64;
var
  S: TStreamServer;
  Path, Url: string;
begin
  Result := -1;
  if IsWebName(AName) then
    FindWebBook(AName, Url, Result)
  else
    FindServer(AName, S, Path, Result);
  if (Result <= 0) and (StreamCacheFolder <> '') and (FindCopy(AName) <> '') then
    Result := TFile.GetSize(FindCopy(AName));
end;

function StreamDownloading(const AName: string): Boolean;
begin
  ServersLock.Enter;
  try
    Result := Downloading.IndexOf(AName) >= 0;
  finally
    ServersLock.Leave;
  end;
end;

{ The fetch AName (a DownloadParts key) has ADone bytes written (its
  fetching thread): kept for StreamDownloadProgress, logged every tenth
  of the book; cancelled - EDownloadCancelled, which ends the fetching
  where it is. Nothing when AName is not being fetched.
  @param(AName  the fetch's key)
  @param(ADone  the bytes) }
procedure DownloadBytes(const AName: string; ADone: Int64);
const
  MB = 1024 * 1024;
var
  I: Integer;
  Stop: Boolean;
  State: TDownState;
  Ms: Int64;
  Line: string;
begin
  Stop := False;
  Line := '';
  ServersLock.Enter;
  try
    I := DownloadParts.IndexOf(AName);
    if I >= 0 then
    begin
      State := TDownState(DownloadParts.Objects[I]);
      Ms := State.Watch.ElapsedMilliseconds;
      if ADone <> State.Done then
      begin
        // bytes again after a stall that was logged: how long it lasted
        if State.StallLogged then
          Line := Format('bytes again after %.1f s, at %d MB', [(Ms - State.MovedMs) / 1000, ADone div MB]);
        State.StallLogged := False;
        State.MovedMs := Ms;
      end;
      State.Done := ADone;
      // where it began (zip 826 - the Shield's log of 2026-12-20: "37 of 797
      // MB after 10.2 s (3.7 MB/s)" with nothing fetched yet - a copy gone
      // on from a part of 37 MB, 10 s after it was asked for)
      if State.FirstDone < 0 then
      begin
        State.FirstDone := ADone;
        State.FirstMs := Ms;
      end;
      // a line every tenth of the book (zip 515: the log says whether it
      // moves, and how fast)
      if (Line = '') and (ADone >= State.NextLog) then
      begin
        // an offered book's size may not be given
        if State.Size <= 0 then
          Line := Format('%d MB', [ADone div MB])
        // its speed: what came since its first bytes, in the time since
        else if (Ms > State.FirstMs) and (ADone > State.FirstDone) then
          Line := Format('%d of %d MB after %.1f s (%.1f MB/s)', [ADone div MB, State.Size div MB, Ms / 1000,
            (ADone - State.FirstDone) / MB / ((Ms - State.FirstMs) / 1000)])
        else
          Line := Format('%d of %d MB', [ADone div MB, State.Size div MB]);
        State.NextLog := ADone + Max(State.Size div 10, Int64(DOWNLOAD_LOG_STEP));
      end;
      Stop := State.Cancelled;
      if Line <> '' then
        Line := State.Title + ' - ' + Line;
    end;
  finally
    ServersLock.Leave;
  end;
  if Line <> '' then
    DebugLog(Line);
  if Stop then
    raise EDownloadCancelled.Create(DOWNLOAD_CANCELLED);
end;

{ How long ago book AName's download was cancelled (zip 515: the log
  says how long its fetching took to stop).
  @param(AName  the book)
  @returns(milliseconds; -1 = not cancelled) }
function DownloadCancelledFor(const AName: string): Int64;
var
  I: Integer;
  State: TDownState;
begin
  Result := -1;
  ServersLock.Enter;
  try
    I := DownloadParts.IndexOf(AName);
    if I >= 0 then
    begin
      State := TDownState(DownloadParts.Objects[I]);
      if State.Cancelled then
        Result := State.Watch.ElapsedMilliseconds - State.CancelMs;
    end;
  finally
    ServersLock.Leave;
  end;
end;

function StreamDownloadProgress(const AName: string; out ADone, ATotal: Int64): Boolean;
var
  I: Integer;
  State: TDownState;
  Line: string;
begin
  ADone := 0;
  ATotal := 0;
  Line := '';
  ServersLock.Enter;
  try
    Result := Downloading.IndexOf(AName) >= 0;
    I := DownloadParts.IndexOf(AName);
    if I >= 0 then
    begin
      State := TDownState(DownloadParts.Objects[I]);
      ADone := State.Done;
      ATotal := State.Size;
      // the count still (zip 515, owner 16:23 "Looks stuck again"): said
      // once, with where it stopped; DownloadBytes says when it goes on
      if not State.Cancelled and not State.StallLogged and
        (State.Watch.ElapsedMilliseconds - State.MovedMs >= DOWNLOAD_STALL_MS) then
      begin
        State.StallLogged := True;
        Line := Format('no bytes for %d s, at %d of %d MB', [DOWNLOAD_STALL_MS div 1000, ADone div (1024 * 1024),
          ATotal div (1024 * 1024)]);
      end;
    end;
  finally
    ServersLock.Leave;
  end;
  if Line <> '' then
    DebugLog('download: ' + StreamBookFileName(AName) + ' - ' + Line);
end;

procedure StreamDownloadCancel(const AName: string);
var
  I: Integer;
  State: TDownState;
  Line: string;
begin
  Line := '';
  ServersLock.Enter;
  try
    I := DownloadParts.IndexOf(AName);
    if I < 0 then
      Exit;
    State := TDownState(DownloadParts.Objects[I]);
    if State.Cancelled then
      Exit;
    State.Cancelled := True;
    State.CancelMs := State.Watch.ElapsedMilliseconds;
    Line := Format(' - cancel asked for at %d of %d MB', [State.Done div (1024 * 1024), State.Size div (1024 * 1024)]);
    // a BookManager's fetch blocked in a read: its connection closed (the
    // thread takes the client off under this lock before freeing it)
    if State.Client <> nil then
      State.Client.Cancel;
  finally
    ServersLock.Leave;
  end;
  if Line <> '' then
    DebugLog('download: ' + StreamBookFileName(AName) + Line);
end;

function StreamCachedCopy(const AName: string): string;
var
  S: TStreamServer;
  Path, F, Url: string;
  Size: Int64;
  Changed, Down, Stream: Boolean;
begin
  Result := '';
  if (StreamCacheFolder = '') or not IsStreamName(AName) then
    Exit;
  // in whichever place keeps it (zip 679)
  F := FindCopy(AName);
  if F = '' then
    Exit;
  try
    // BookManager's book changed since (another build of it): the copy goes
    // - a web library's too, once its list has come (zip 471)
    if IsWebName(AName) then
      Changed := FindWebBook(AName, Url, Size) and (Size > 0) and (Size <> TFile.GetSize(F))
    else
      Changed := FindServer(AName, S, Path, Size) and (Size >= 0) and (Size <> TFile.GetSize(F));
    if Changed then
    begin
      DebugLog(Format('cache: %s changed at %s - its copy dropped', [StreamBookFileName(AName),
        StreamFolderName(AName)]));
      TFile.Delete(F);
      Exit;
    end;
    // checked before it is used (zip 669; the owner 2026-12-05 12:50: "The
    // cache should be verified before it is used. I manually deleted it on
    // Deck causing a System Exception earlier"): a copy that does not end
    // as a ZIP does is no copy - cut short, or changed by hand (an
    // audiobook's is no ZIP: its size, above - zip 817)
    if not IsAudioBookName(AName) and not LinkLooksWhole(F) then
    begin
      DebugLog(Format('cache: %s - its copy is not whole (%d bytes) - dropped, read from %s instead',
        [StreamBookFileName(AName), TFile.GetSize(F), StreamFolderName(AName)]));
      TFile.Delete(F);
      Exit;
    end;
    // its library no longer lets it be kept here (zip 473): the copy goes
    if StreamRights(AName, Down, Stream) and not Down then
    begin
      DebugLog(Format('cache: %s may not be kept on the device (%s) - its copy dropped',
        [StreamBookFileName(AName), StreamFolderName(AName)]));
      TFile.Delete(F);
      Exit;
    end;
    // used now: the last to go
    TFile.SetLastWriteTime(F, Now);
    Result := F;
  except
    on E: Exception do
      DebugLog('cache: ' + StreamBookFileName(AName) + ' - ' + E.Message);
  end;
end;

procedure StreamDropCopy(const AName: string);
var
  F: string;
  Size: Int64;
begin
  if (StreamCacheFolder = '') or not IsStreamName(AName) then
    Exit;
  // every place's (zip 679: there is one copy, but whichever place has it)
  repeat
    F := FindCopy(AName);
    if F = '' then
      Exit;
    try
      Size := TFile.GetSize(F);
      TFile.Delete(F);
      DebugLog(Format('cache: %s - its copy dropped, the book is downloaded (%d MB back)',
        [StreamBookFileName(AName), Size div (1024 * 1024)]));
    except
      on E: Exception do
      begin
        DebugLog('cache: ' + StreamBookFileName(AName) + ' - its copy kept: ' + E.Message);
        Exit;
      end;
    end;
  until False;
end;

{ The copies kept, the least used first.
  @param(ATotal  their bytes together)
  @returns(the files) }
function CopiesKept(out ATotal: Int64): TArray<string>;
var
  F: string;
begin
  Result := nil;
  ATotal := 0;
  if not TDirectory.Exists(StreamCacheFolder) then
    Exit;
  for F in TDirectory.GetFiles(StreamCacheFolder, '*.epub') do
  begin
    Result := Result + [F];
    Inc(ATotal, TFile.GetSize(F));
  end;
  TArray.Sort<string>(Result, TComparer<string>.Construct(
    function(const X, Y: string): Integer
    begin
      Result := CompareValue(TFile.GetLastWriteTime(X), TFile.GetLastWriteTime(Y));
    end));
end;

{ A web library's book fetched whole into ATarget (a thread's): into
  ATarget.part - from where an earlier one stopped (a Range from its
  size) - put in place when it has ASize bytes.
  @param(AUrl  its address)
  @param(ATarget  the file)
  @param(ASize  its size)
  @raises(Exception when the fetch fails or the size is not ASize) }
procedure WebDownload(const AUrl, ATarget: string; ASize: Int64; const AOnBytes: TProc<Int64> = nil);
var
  Part: string;
  Have: Int64;
  Client: THTTPClient;
  Resp: IHTTPResponse;
  F: TFileStream;
  Counted: TLinkGrowStream;
begin
  Part := ATarget + '.part';
  // a .part of another book, or of this one as it was, is not gone on
  // from (zip 660: uLink's LinkPartIs)
  if FileExists(Part) and not LinkPartIs(Part, Format('%s|%d', [AUrl, ASize])) then
    TFile.Delete(Part);
  LinkPartMark(Part, Format('%s|%d', [AUrl, ASize]));
  Have := 0;
  if FileExists(Part) then
    Have := TFile.GetSize(Part);
  // a .part longer than the book: another book's - begun again
  if Have > ASize then
  begin
    TFile.Delete(Part);
    Have := 0;
  end;
  if Have < ASize then
  begin
    if Have > 0 then
    begin
      F := TFileStream.Create(Part, fmOpenReadWrite or fmShareDenyWrite);
      F.Seek(0, soEnd);
    end
    else
      F := TFileStream.Create(Part, fmCreate);
    // never sized ahead (zip 516), its bytes told as they are written
    // (zip 514: a download's bar)
    Counted := TLinkGrowStream.Create(F, Have, AOnBytes);
    // never more than the book is, whatever comes (zip 660)
    Counted.Limit := ASize;
    try
      Client := NewWebClient;
      try
        Resp := Client.Get(AUrl, Counted, [TNetHeader.Create('Range', Format('bytes=%d-%d', [Have, ASize - 1]))]);
        if Resp.StatusCode <> 206 then
          raise Exception.CreateFmt('HTTP %d (not the bytes from %d)', [Resp.StatusCode, Have]);
      finally
        Client.Free;
      end;
    finally
      Counted.Free;
      F.Free;
    end;
  end;
  Have := TFile.GetSize(Part);
  if Have <> ASize then
    raise Exception.CreateFmt('%d of %d bytes came (kept - the rest asked for next time)', [Have, ASize]);
  LinkPartMark(Part, '');
  if FileExists(ATarget) then
    TFile.Delete(ATarget);
  TFile.Move(Part, ATarget);
end;

{ Holds a fetch to ARate (zip 702): when ADone bytes came sooner than
  ARate allows since AWatch began, the fetch's thread waits the difference
  (a second at most at a time - the sender is held by the network itself).
  @param(AWatch  started when the fetch began)
  @param(ADone  the bytes come so far)
  @param(ARate  bytes a second (0 = no limit)) }
procedure PaceFetch(const AWatch: TStopwatch; ADone, ARate: Int64);
var
  Due, Spent: Int64;
begin
  if (ARate <= 0) or (ADone <= 0) then
    Exit;
  Due := ADone * 1000 div ARate;
  Spent := AWatch.ElapsedMilliseconds;
  if Due > Spent then
    Sleep(Min(Due - Spent, Int64(1000)));
end;

procedure FetchWhole(const ABook, ATarget, AKey: string; AExpected: Int64; AMaxRate: Int64);
var
  Kept, Url, Path, Into: string;
  Size: Int64;
  S: TStreamServer;
  Client: TLinkClient;
  Src, Dst: TFileStream;
  Buf: TBytes;
  N: Integer;
  Key: string;
  // (zip 702: the pace)
  Rate: Int64;
  Paced: TStopwatch;
begin
  Key := AKey;
  Rate := AMaxRate;
  Paced := TStopwatch.StartNew;
  Kept := StreamCachedCopy(ABook);
  // the copy in the cache: copied (a block at a time, each told - zip
  // 514), not fetched again - unless it cannot be opened now (zip 669:
  // deleted by hand since it was looked at): fetched as if there were none
  Src := nil;
  if (Kept <> '') and not SameFileName(Kept, ATarget) then
    try
      Src := TFileStream.Create(Kept, fmOpenRead or fmShareDenyWrite);
    except
      on E: Exception do
      begin
        DebugLog('cache: ' + StreamBookFileName(ABook) + ' - its copy could not be read, fetched instead: ' +
          E.Message);
        Src := nil;
      end;
    end;
  if Src <> nil then
  begin
    try
      Dst := TFileStream.Create(ATarget + '.part', fmCreate);
      try
        SetLength(Buf, COPY_BLOCK);
        repeat
          N := Src.Read(Buf[0], COPY_BLOCK);
          if N > 0 then
          begin
            Dst.WriteBuffer(Buf[0], N);
            DownloadBytes(Key, Dst.Position);
          end;
        until N <= 0;
      finally
        Dst.Free;
      end;
    finally
      Src.Free;
    end;
    if FileExists(ATarget) then
      TFile.Delete(ATarget);
    TFile.Move(ATarget + '.part', ATarget);
  end
  else if IsWebName(ABook) then
  begin
    // a web library's: by HTTPS ranges (zip 471)
    if not FindWebBook(ABook, Url, Size) then
      raise Exception.Create(StreamFolderName(ABook) + ' has not answered');
    if Size <= 0 then
      raise Exception.Create('its size is not known (its library has not answered)');
    WebDownload(Url, ATarget, Size,
      procedure(ABytes: Int64)
      begin
        DownloadBytes(Key, ABytes);
        PaceFetch(Paced, ABytes, Rate);
      end);
  end
  else
  begin
    // a BookManager's: its /book
    if not FindServer(ABook, S, Path, Size) then
      raise Exception.Create('its BookManager is not on the network now');
    // an offered book is not in the list: its offer's size
    if Size < 0 then
      Size := AExpected;
    // an audiobook's copy is kept under a name ending .epub, as every
    // copy; gone on with from a try before under that name, uLink would
    // look at it as an EPUB and throw it away: fetched under its own
    // extension, renamed when whole (zip 819)
    Into := ATarget;
    if IsAudioBookName(ABook) then
    begin
      Into := ChangeFileExt(ATarget, LowerCase(ExtractFileExt(ABook)));
      if not SameFileName(Into, ATarget) and FileExists(ATarget + '.part') then
      begin
        // (0.0.817's)
        TFile.Delete(ATarget + '.part');
        LinkPartMark(ATarget + '.part', '');
      end;
    end;
    Client := ServerClient(S);
    try
      // a cancel closes its connection (StreamDownloadCancel)
      ServersLock.Enter;
      try
        N := DownloadParts.IndexOf(Key);
        if N >= 0 then
          TDownState(DownloadParts.Objects[N]).Client := Client;
      finally
        ServersLock.Leave;
      end;
      Client.Download(Path, Into,
        procedure(ADone, ATotal: Int64)
        begin
          DownloadBytes(Key, ADone);
          PaceFetch(Paced, ADone, Rate);
        end, Size);
      if not SameFileName(Into, ATarget) then
      begin
        if FileExists(ATarget) then
          TFile.Delete(ATarget);
        TFile.Move(Into, ATarget);
      end;
    finally
      ServersLock.Enter;
      try
        N := DownloadParts.IndexOf(Key);
        if (N >= 0) and (TDownState(DownloadParts.Objects[N]).Client = Client) then
          TDownState(DownloadParts.Objects[N]).Client := nil;
      finally
        ServersLock.Leave;
      end;
      Client.Free;
    end;
  end;
end;

{ StreamCopyKept told in the window's thread (a routine of its own, as
  DownloadTell: the copy's thread is an anonymous method; zip 772).
  @param(AName  the book's address) }
procedure CopyKeptTell(const AName: string);
var
  N: string;
begin
  N := AName;
  if Assigned(StreamCopyKept) then
    TThread.Queue(nil,
      procedure
      begin
        if Assigned(StreamCopyKept) then
          StreamCopyKept(N);
      end);
end;

{ Deletes the copies begun and not finished (<MD5>.*.part) in every
  Cache folder, but ATarget's.
  @param(ATarget  the copy about to be fetched) }
procedure DropOtherParts(const ATarget: string);
const
  MD5_LENGTH = 32;
var
  Folder, F, Name: string;
begin
  for Folder in CacheFolders do
    try
      if not TDirectory.Exists(Folder) then
        Continue;
      for F in TDirectory.GetFiles(Folder, '*.part') do
      begin
        Name := ExtractFileName(F);
        if (Pos('.', Name) <> MD5_LENGTH + 1) or SameText(Copy(Name, 1, MD5_LENGTH),
          Copy(ExtractFileName(ATarget), 1, MD5_LENGTH)) then
          Continue;
        TFile.Delete(F);
        LinkPartMark(F, '');
      end;
    except
      on E: Exception do
        DebugLog('cache: a copy begun before not deleted - ' + E.Message);
    end;
end;

procedure StreamCacheStop;
var
  I: Integer;
  State: TDownState;
  Line: string;
begin
  Line := '';
  ServersLock.Enter;
  try
    if Caching = '' then
      Exit;
    I := DownloadParts.IndexOf(CACHE_KEY + Caching);
    if I < 0 then
      Exit;
    State := TDownState(DownloadParts.Objects[I]);
    if State.Cancelled then
      Exit;
    State.Cancelled := True;
    State.CancelMs := State.Watch.ElapsedMilliseconds;
    Line := Format('%s - stopped at %d of %d MB: its book is closed (gone on from there when it is played again)',
      [State.Title, State.Done div (1024 * 1024), State.Size div (1024 * 1024)]);
    // blocked in a read: its connection closed (StreamDownloadCancel)
    if State.Client <> nil then
      State.Client.Cancel;
  finally
    ServersLock.Leave;
  end;
  DebugLog(Line);
end;

procedure StreamBackgroundStop(AOn: Boolean);
begin
  TInterlocked.Exchange(BackgroundStopped, Ord(AOn));
end;

procedure StreamCacheBook(const AName: string);
var
  S: TStreamServer;
  Path, Target, Name, Kept, Url, Book, Folder, Why: string;
  Size, Total, Room, Allowed: Int64;
  Files: TArray<string>;
  F: string;
  Down, Stream: Boolean;
  Targets: TArray<TStoreTarget>;
begin
  if (StreamCacheFolder = '') or not IsStreamName(AName) or (StreamCachedCopy(AName) <> '') then
    Exit;
  // its library does not let it be kept here (zip 473): streamed only
  StreamRights(AName, Down, Stream);
  if not Down then
    Exit;
  // a web library's book: fetched whole from its address (zip 471)
  if IsWebName(AName) then
  begin
    if not FindWebBook(AName, Url, Size) or (Size <= 0) then
      Exit;
  end
  else if not FindServer(AName, S, Path, Size) or (Size <= 0) then
    Exit;
  ServersLock.Enter;
  try
    if Caching <> '' then
      Exit;
    Caching := AName;
  finally
    ServersLock.Leave;
  end;
  Name := StreamBookFileName(AName);
  Target := CopyFileOf(AName);
  // the storage places (zip 679): the first whose cache has room - its
  // own least used copies dropped to make it; none: no copy kept
  OfferTargetsLock.Enter;
  try
    Targets := Copy(OfferTargets);
  finally
    OfferTargetsLock.Leave;
  end;
  if Length(Targets) > 0 then
  begin
    try
      if not StoreChooseCache(Targets, Size, '', Folder, Why) then
      begin
        DebugLog(Format('cache: no copy of %s kept (%d MB) - %s', [Name, Size div (1024 * 1024), Why]));
        ServersLock.Enter;
        try
          Caching := '';
        finally
          ServersLock.Leave;
        end;
        Exit;
      end;
      ForceDirectories(Folder);
      Target := TPath.Combine(Folder, ExtractFileName(Target));
    except
      on E: Exception do
      begin
        DebugLog('cache: ' + Name + ' - ' + E.Message);
        ServersLock.Enter;
        try
          Caching := '';
        finally
          ServersLock.Leave;
        end;
        Exit;
      end;
    end;
  end
  else
  try
    ForceDirectories(StreamCacheFolder);
    // room: half of what is free beyond STREAM_KEEP_FREE, the copies
    // counted in - the least used dropped until this one fits
    Files := CopiesKept(Total);
    Room := LinkFreeSpace(StreamCacheFolder);
    if Room < 0 then
      Room := 0;
    Allowed := (Room + Total - STREAM_KEEP_FREE) div 2;
    for F in Files do
    begin
      if Total + Size <= Allowed then
        Break;
      Kept := F;
      Dec(Total, TFile.GetSize(Kept));
      TFile.Delete(Kept);
      DebugLog('cache: a copy dropped to make room - ' + ExtractFileName(Kept));
    end;
    if Total + Size > Allowed then
    begin
      DebugLog(Format('cache: no copy of %s kept - %d MB, room for %d MB (half the free space beyond %d MB)',
        [Name, Size div (1024 * 1024), Max(Allowed - Total, Int64(0)) div (1024 * 1024),
        STREAM_KEEP_FREE div (1024 * 1024)]));
      ServersLock.Enter;
      try
        Caching := '';
      finally
        ServersLock.Leave;
      end;
      Exit;
    end;
  except
    on E: Exception do
    begin
      DebugLog('cache: ' + Name + ' - ' + E.Message);
      ServersLock.Enter;
      try
        Caching := '';
      finally
        ServersLock.Leave;
      end;
      Exit;
    end;
  end;
  DebugLog(Format('cache: keeping a copy of %s (%d MB) here - from in %d s, at most %d MB/s (the sound first)',
    [Name, Size div (1024 * 1024), CACHE_START_WAIT_MS div 1000, CACHE_MAX_RATE div (1024 * 1024)]));
  // counted and logged as a download is (zip 529: a big book's copy said
  // nothing until it was in)
  Book := AName;
  // what came of other books' copies, stopped when they were closed: one
  // book's at a time, or they would fill the place uncounted (zip 819)
  DropOtherParts(Target);
  FetchBegin(CACHE_KEY + Book, 'cache: ' + Name, Size);
  TThread.CreateAnonymousThread(
    procedure
    var
      Watch: TStopwatch;
    begin
      try
        try
          // the sound first (zip 702): the player's stream has begun (it
          // was heard before this was called, zip 810) and buffers more
          // before the copy takes any of the network
          Watch := TStopwatch.StartNew;
          while Watch.ElapsedMilliseconds < CACHE_START_WAIT_MS do
          begin
            // (stopped meanwhile: StreamCacheStop)
            if DownloadCancelledFor(CACHE_KEY + Book) >= 0 then
              raise EDownloadCancelled.Create(DOWNLOAD_CANCELLED);
            Sleep(100);
          end;
          Watch := TStopwatch.StartNew;
          FetchWhole(Book, Target, CACHE_KEY + Book, -1, CACHE_MAX_RATE);
          DebugLog(Format('cache: %s kept here (%.1f s) - read from this copy from now on', [Name,
            Watch.Elapsed.TotalSeconds]));
          // the open book's stream looks for it at its next block; the
          // window told (zip 772)
          TInterlocked.Increment(CopiesKeptCount);
          CopyKeptTell(Book);
        except
          on E: Exception do
            // (stopped: said when it was asked for)
            if DownloadCancelledFor(CACHE_KEY + Book) < 0 then
              DebugLog('cache: no copy of ' + Name + ' - ' + E.Message);
        end;
      finally
        FetchEnd(CACHE_KEY + Book);
        ServersLock.Enter;
        try
          Caching := '';
        finally
          ServersLock.Leave;
        end;
      end;
    end).Start;
end;

{ Download book's answer told in the window's thread (a routine of its
  own: an anonymous method cannot call a nested one).
  @param(ADone  whom to tell (nil: nobody))
  @param(AFile  the file ('' when not downloaded))
  @param(AWhy  why not ('' when it is in)) }
procedure DownloadTell(const ADone: TProc<string, string>; const AFile, AWhy: string);
var
  Told: TProc<string, string>;
  F, W: string;
begin
  Told := ADone;
  F := AFile;
  W := AWhy;
  if Assigned(Told) then
    TThread.Queue(nil,
      procedure
      begin
        Told(F, W);
      end);
end;

procedure StreamDownloadBook(const AName, AFolder: string; const AOnDone: TProc<string, string>);
var
  Done: TProc<string, string>;
  Book, Folder, FileName, Why: string;
  Down, Stream: Boolean;
  Size, Room: Int64;
begin
  Done := AOnDone;
  Book := AName;
  Folder := AFolder;
  Why := '';
  Size := StreamBookSize(Book);
  FileName := OfferFileName(StreamBookFileName(Book));
  StreamRights(Book, Down, Stream);
  if not IsStreamName(Book) then
    Why := 'it is on this device already'
  else if not Down then
    Why := 'its library does not let it be kept on a device'
  else if (FileName = '') or not SameText(ExtractFileExt(FileName), '.epub') then
    Why := 'not an EPUB book'
  else if Size <= 0 then
    Why := 'its size is not known (its library has not answered)'
  else if Folder = '' then
    Why := 'this reader has no Books folder';
  // the room, before anything is fetched (owner 19:04: "check space
  // before download then proceed if OK or refuse")
  if Why = '' then
  begin
    ForceDirectories(Folder);
    Room := LinkFreeSpace(Folder);
    if (Room >= 0) and (Room - Size < STREAM_KEEP_FREE) then
      Why := Format('no room: %d MB free, %d MB needed, %d MB always left free', [Room div (1024 * 1024),
        Size div (1024 * 1024), STREAM_KEEP_FREE div (1024 * 1024)]);
  end;
  if Why = '' then
  begin
    ServersLock.Enter;
    try
      if Downloading.IndexOf(Book) >= 0 then
        Why := 'it is being downloaded already'
      else
      begin
        Downloading.Add(Book);
        // its progress and its cancel (zip 514)
        DownloadParts.AddObject(Book, NewDownState('download: ' + StreamBookFileName(Book), Size));
      end;
    finally
      ServersLock.Leave;
    end;
  end;
  if Why <> '' then
  begin
    DebugLog('download: ' + StreamBookFileName(Book) + ' not downloaded - ' + Why);
    DownloadTell(Done, '', Why);
    Exit;
  end;
  DebugLog(Format('download: %s (%d MB) from %s into %s', [FileName, Size div (1024 * 1024),
    StreamFolderName(Book), Folder]));
  TThread.CreateAnonymousThread(
    procedure
    var
      Target, Bad: string;
      K: Integer;
      Free_: Int64;
      Watch: TStopwatch;
      Made: Boolean;
      Since: Int64;
    begin
      Target := '';
      Bad := '';
      Made := False;
      Watch := TStopwatch.StartNew;
      try
        try
          Target := TPath.Combine(Folder, FileName);
          // there already, the same size: nothing fetched
          if not (FileExists(Target) and (TFile.GetSize(Target) = Size)) then
          begin
            // another book of that name: this one beside it
            K := 2;
            while FileExists(Target) do
            begin
              Target := TPath.Combine(Folder, Format('%s (%d)%s', [ChangeFileExt(FileName, ''), K,
                ExtractFileExt(FileName)]));
              Inc(K);
            end;
            // the room again (another download may have taken it)
            Free_ := LinkFreeSpace(Folder);
            if (Free_ >= 0) and (Free_ - Size < STREAM_KEEP_FREE) then
              raise Exception.Create('no room now (1 GB is always left free)');
            // the cache's copy, a web library or BookManager (zip 529)
            FetchWhole(Book, Target, Book);
            Made := True;
            // cancelled, yet the fetching ended whole (nothing came between
            // Cancel and its end): not kept either (zip 515)
            if DownloadCancelledFor(Book) >= 0 then
              raise EDownloadCancelled.Create(DOWNLOAD_CANCELLED);
          end;
          DebugLog(Format('download: %s is on this device (%.1f s) - %s', [FileName, Watch.Elapsed.TotalSeconds,
            Target]));
        except
          on E: Exception do
          begin
            Bad := E.Message;
            // cancelled (however the fetching ended): its .part goes (owner
            // 14:15: "tidy up if pressed"), and the book if this download
            // made it
            Since := DownloadCancelledFor(Book);
            if Since >= 0 then
            begin
              Bad := DOWNLOAD_CANCELLED;
              try
                if (Target <> '') and FileExists(Target + '.part') then
                  TFile.Delete(Target + '.part');
                if Target <> '' then
                  LinkPartMark(Target + '.part', '');
                if Made and (Target <> '') and FileExists(Target) then
                  TFile.Delete(Target);
              except
                on E2: Exception do
                  DebugLog('download: ' + FileName + ' - its .part could not be deleted: ' + E2.Message);
              end;
              DebugLog(Format('download: %s not downloaded - cancelled (the fetching stopped %.1f s after Cancel)',
                [FileName, Since / 1000]));
            end
            else
              DebugLog('download: ' + FileName + ' not downloaded - ' + Bad);
          end;
        end;
      finally
        ServersLock.Enter;
        try
          K := Downloading.IndexOf(Book);
          if K >= 0 then
            Downloading.Delete(K);
        finally
          ServersLock.Leave;
        end;
        FetchEnd(Book);
      end;
      if Bad <> '' then
        DownloadTell(Done, '', Bad)
      else
        DownloadTell(Done, Target, '');
    end).Start;
end;

function OpenStreamBook(const AName: string): TStream;
var
  S: TStreamServer;
  Path, Copy_, Url: string;
  Size: Int64;
  Book: TStreamBookStream;
begin
  // the device's own copy first (zip 443) - read from its server when it
  // cannot be opened now (zip 669: deleted by hand)
  Copy_ := StreamCachedCopy(AName);
  if Copy_ <> '' then
    try
      Exit(TFileStream.Create(Copy_, fmOpenRead or fmShareDenyWrite));
    except
      on E: Exception do
        DebugLog('cache: ' + StreamBookFileName(AName) + ' - its copy could not be opened, read from ' +
          StreamFolderName(AName) + ' instead: ' + E.Message);
    end;
  // a web library's book: by ranges from its address (zip 471)
  if IsWebName(AName) then
  begin
    if not FindWebBook(AName, Url, Size) or (Size <= 0) then
      raise EStreamError.Create(StreamBookFileName(AName) + ': ' + StreamFolderName(AName) +
        ' has not answered (no internet?)');
    Book := TStreamBookStream.CreateWeb(Url, Size);
    Book.FName := AName;
    Exit(Book);
  end;
  if not FindServer(AName, S, Path, Size) then
    raise EStreamError.Create(StreamBookFileName(AName) + ': its BookManager is not on the network now');
  Book := TStreamBookStream.Create(S.Host, S.Port, S.Token, S.ServerId, S.LibraryId, Path, Size);
  // its copy taken when one is kept while it is read (zip 772)
  Book.FName := AName;
  Result := Book;
end;

procedure StreamFewBytes(AStream: TStream; AFew: Boolean);
begin
  if AStream is TStreamBookStream then
    TStreamBookStream(AStream).FFew := AFew;
end;

{ The reader's own /slice answers a connection now (iOS may take a
  listening socket away while the app is in the background).
  @param(APort  its port)
  @returns(the answer) }
function SliceAnswers(APort: Integer): Boolean;
var
  Client: TIdTCPClient;
begin
  Result := False;
  Client := TIdTCPClient.Create(nil);
  try
    Client.Host := '127.0.0.1';
    Client.Port := APort;
    Client.ConnectTimeout := 1000;
    try
      Client.Connect;
      Result := True;
      Client.Disconnect;
    except
      // not answering
    end;
  finally
    Client.Free;
  end;
end;

{ The reader's own /slice, started the first time (zip 472) - and again
  when it no longer answers.
  @returns(it; its Port 0 when it could not listen) }
function WebSlice: TWebSliceServer;
begin
  SliceLock.Enter;
  try
    // not listening (no port was free), or no longer answering: again
    if (SliceServer <> nil) and ((SliceServer.Port = 0) or not SliceAnswers(SliceServer.Port)) then
    begin
      if SliceServer.Port > 0 then
        DebugLog(Format('slice: 127.0.0.1:%d no longer answers - started again', [SliceServer.Port]));
      FreeAndNil(SliceServer);
    end;
    if SliceServer = nil then
    begin
      SliceServer := TWebSliceServer.Create;
      if SliceServer.Port > 0 then
        DebugLog(Format('slice: the web libraries'' audio is played through 127.0.0.1:%d (this reader''s ' +
          'own /slice, ranges fetched from the web)', [SliceServer.Port]))
      else
        DebugLog(Format('slice: no free port from %d to %d on 127.0.0.1 - a web library''s audio plays ' +
          'only from its copy kept here', [WEB_SLICE_PORT, WEB_SLICE_PORT + 9]));
    end;
    Result := SliceServer;
  finally
    SliceLock.Leave;
  end;
end;

function StreamAudioUrl(const AName: string; AOffset, ASize: Int64): string;
var
  S: TStreamServer;
  Path, Url, Session, Kind: string;
  Size: Int64;
  Slice: TWebSliceServer;
begin
  Result := '';
  // (iOS goes by it; an .mp3 audiobook is no MP4 - zip 817)
  Kind := 'audio/mp4';
  if SameText(ExtractFileExt(AName), '.mp3') then
    Kind := 'audio/mpeg';
  // a web library's book: no /slice there - the reader's own (zip 472)
  if IsWebName(AName) then
  begin
    if not FindWebBook(AName, Url, Size) or (Size <= 0) or (AOffset < 0) or (ASize <= 0) or
      (AOffset > Size) or (ASize > Size - AOffset) then
      Exit;
    Slice := WebSlice;
    if Slice.Port <= 0 then
      Exit;
    Result := Format('http://127.0.0.1:%d/slice?book=%s&offset=%d&length=%d&type=%s&key=%s',
      [Slice.Port, TNetEncoding.URL.Encode(AName), AOffset, ASize, Kind, Slice.Key]);
    Exit;
  end;
  if not FindServer(AName, S, Path, Size) then
    Exit;
  // (the form sets it before anything is streamed: never)
  if StreamReaderId = '' then
    Exit;
  // link 2 (zip 692, Link-protocol 12b): the player's address carries the
  // session and this slice's proof - never the token (the session kept
  // from the BookManager's proof; asked for when there is none)
  try
    Session := LinkSessionFor(S.Host, S.Port, StreamReaderId, S.Token, S.ServerId);
  except
    on E: Exception do
    begin
      DebugLog('stream: no address to play ' + Path + ' from - ' + E.Message);
      Exit;
    end;
  end;
  Result := Format('http://%s:%d/slice?library=%s&path=%s&offset=%d&length=%d&type=%s&id=%s&session=%s&proof=%s',
    [S.Host, S.Port, S.LibraryId, TNetEncoding.URL.Encode(Path), AOffset, ASize, Kind, TNetEncoding.URL.Encode(LowerCase(
    StreamReaderId)), Session, LinkLibrarySliceProof(S.Token, Session, S.LibraryId, Path, IntToStr(AOffset),
    IntToStr(ASize))]);
end;

{ TStreamBookStream }

constructor TStreamBookStream.Create(const AHost: string; APort: Integer; const AToken, APeerId, ALibraryId,
  APath: string; ASize: Int64);
var
  Size: Int64;
begin
  inherited Create;
  FHost := AHost;
  FPort := APort;
  FToken := AToken;
  FPeerId := APeerId;
  FLibraryId := ALibraryId;
  FPath := APath;
  FBlocks := TList<TStreamBlock>.Create;
  FParts := TList<TStreamBlock>.Create;
  FHttp := TIdHTTP.Create(nil);
  FHttp.IOHandler := TIdIOHandlerStack.Create(FHttp);
  FHttp.ConnectTimeout := LINK_CONNECT_MS;
  FHttp.ReadTimeout := 30000;
  // link 2 (zip 692): each block's call signed in Fetch - the token never
  // sent
  if StreamReaderId = '' then
    FHttp.Request.CustomHeaders.Values['X-Link-Token'] := FToken;
  // who is reading: BookManager lists it as paired and here (zip 424)
  if StreamClientName <> '' then
    FHttp.Request.CustomHeaders.Values['X-Link-Client'] := TNetEncoding.URL.Encode(StreamClientName);
  FSize := ASize;
  // not listed: the answer to a first byte says it
  if FSize < 0 then
  begin
    Fetch(0, 1, Size);
    FSize := Size;
  end;
  // the same book to every stream of it (zip 823): by its BookManager's
  // id - which stays when its address changes - and its path there
  if APeerId <> '' then
    FShareKey := 'bm|' + ALibraryId + '@' + APeerId + '|' + APath
  else
    FShareKey := Format('bm|%s:%d|%s', [AHost, APort, APath]);
end;

constructor TStreamBookStream.CreateWeb(const AUrl: string; ASize: Int64);
begin
  inherited Create;
  FUrl := AUrl;
  FPath := AUrl;
  FBlocks := TList<TStreamBlock>.Create;
  FParts := TList<TStreamBlock>.Create;
  FWeb := NewWebClient;
  FSize := ASize;
  FShareKey := 'web|' + AUrl;
end;

destructor TStreamBookStream.Destroy;
begin
  // what this opening cost its server, and what the openings before it
  // saved (zip 823 - PicoPanel's handoff 16: the same blocks asked three
  // and four times in a minute, a stream each; the server's log had it,
  // the reader's did not)
  if FFetched + FShared + FPartsFetched > 0 then
    DebugLog(Format('stream: %s read - %d block(s) and %d small part(s) asked of its server, %d block(s) had from ' +
      'those kept', [Copy(FPath, LastDelimiter('/\', FPath) + 1, MaxInt), FFetched, FPartsFetched, FShared]));
  FCopy.Free;
  FWeb.Free;
  FHttp.Free;
  FBlocks.Free;
  FParts.Free;
  inherited;
end;

function TStreamBookStream.GetSize: Int64;
begin
  Result := FSize;
end;

function TStreamBookStream.Fetch(AOffset, ALength: Int64; out ASize: Int64): TBytes;
var
  Mem: TMemoryStream;
  Capped: TLinkGrowStream;
  Resp: IHTTPResponse;
  Target, Session: string;
  Again: Boolean;
begin
  if StreamBackground and (TInterlocked.CompareExchange(BackgroundStopped, 0, 0) <> 0) then
    raise EStreamError.Create('not read from its server while the library shows');
  Session := '';
  Mem := TMemoryStream.Create;
  try
    // a web library's book: a Range - 206 and exactly those bytes (zip 471)
    if FUrl <> '' then
    begin
      try
        Resp := FWeb.Get(FUrl, Mem, [TNetHeader.Create('Range', Format('bytes=%d-%d', [AOffset,
          AOffset + ALength - 1]))]);
      except
        on E: Exception do
          raise EStreamError.CreateFmt('the library did not give the book''s bytes at %d: %s', [AOffset,
            E.Message]);
      end;
      if Resp.StatusCode <> 206 then
        raise EStreamError.CreateFmt('the library did not give the book''s bytes at %d: HTTP %d', [AOffset,
          Resp.StatusCode]);
      ASize := FSize;
      SetLength(Result, Mem.Size);
      if Mem.Size > 0 then
        Move(Mem.Memory^, Result[0], Mem.Size);
      Exit;
    end;
    // never sized by what the answer says, never more than was asked for
    // (zip 660)
    Target := Format('/book?library=%s&path=%s&offset=%d&length=%d', [FLibraryId, TNetEncoding.URL.Encode(FPath),
      AOffset, ALength]);
    Again := False;
    repeat
      Mem.Clear;
      Capped := TLinkGrowStream.Create(Mem);
      try
        Capped.Limit := Max(ALength, Int64(1));
        try
          // link 2 (zip 692): this call signed
          if StreamReaderId <> '' then
          begin
            Session := LinkSessionFor(FHost, FPort, StreamReaderId, FToken, FPeerId);
            LinkSignHeaders(FHttp.Request.CustomHeaders, StreamReaderId, FToken, Session, 'GET', Target);
          end;
          FHttp.Get(Format('http://%s:%d%s', [FHost, FPort, Target]), Capped);
          Again := False;
        except
          on E: Exception do
            // a session BookManager forgot: proved again, the block once
            // more (12b)
            if not Again and (StreamReaderId <> '') and (E is EIdHTTPProtocolException) and
              (EIdHTTPProtocolException(E).ErrorCode = 401) and
              (Pos('session gone', EIdHTTPProtocolException(E).ErrorMessage) > 0) then
            begin
              LinkForgetSession(FPeerId, StreamReaderId, Session);
              Again := True;
            end
            else
              raise EStreamError.CreateFmt('BookManager did not give the book''s bytes at %d: %s', [AOffset,
                E.Message]);
        end;
      finally
        Capped.Free;
      end;
    until not Again;
    ASize := StrToInt64Def(FHttp.Response.RawHeaders.Values['X-Link-Size'], -1);
    SetLength(Result, Mem.Size);
    if Mem.Size > 0 then
      Move(Mem.Memory^, Result[0], Mem.Size);
  finally
    Mem.Free;
  end;
end;

function TStreamBookStream.Held(AIndex: Int64; out AData: TBytes): Boolean;
var
  I: Integer;
  B: TStreamBlock;
begin
  Result := True;
  for I := FBlocks.Count - 1 downto 0 do
    if FBlocks[I].Index = AIndex then
    begin
      B := FBlocks[I];
      // the newest last
      if I < FBlocks.Count - 1 then
      begin
        FBlocks.Delete(I);
        FBlocks.Add(B);
      end;
      AData := B.Data;
      Exit;
    end;
  B.Index := AIndex;
  // a whole copy kept since the book was opened (zip 772): read from it -
  // the network no longer needed for the book's text and pictures
  if (FCopy = nil) and (FName <> '') and (FCopySeen <> TInterlocked.CompareExchange(CopiesKeptCount, 0, 0)) then
    TakeCopy;
  if FCopy <> nil then
  begin
    SetLength(B.Data, Min(Int64(STREAM_BLOCK), FSize - AIndex * STREAM_BLOCK));
    FCopy.Position := AIndex * STREAM_BLOCK;
    if Length(B.Data) > 0 then
      FCopy.ReadBuffer(B.Data[0], Length(B.Data));
  end
  // fetched by another stream of this book a moment ago (zip 823: the
  // book is opened for its first page, whole, for a page's pictures, for
  // where its sound begins - each a stream, and each asked the server for
  // the book's directory and first files again): had from there
  else if SharedBlockFind(FShareKey, FSize, AIndex, B.Data) then
    Inc(FShared)
  else
    Exit(False);
  if FBlocks.Count >= STREAM_BLOCKS_KEPT then
    FBlocks.Delete(0);
  FBlocks.Add(B);
  AData := B.Data;
end;

function TStreamBookStream.Block(AIndex: Int64): TBytes;
var
  B: TStreamBlock;
  Size: Int64;
begin
  if Held(AIndex, Result) then
    Exit;
  B.Index := AIndex;
  B.Data := Fetch(AIndex * STREAM_BLOCK, Min(Int64(STREAM_BLOCK), FSize - AIndex * STREAM_BLOCK), Size);
  Inc(FFetched);
  // ... and kept for the next one
  SharedBlockKeep(FShareKey, FSize, AIndex, B.Data);
  if FBlocks.Count >= STREAM_BLOCKS_KEPT then
    FBlocks.Delete(0);
  FBlocks.Add(B);
  Result := B.Data;
end;

function TStreamBookStream.Part(ACount: Integer; out AWithin: Integer): TBytes;
var
  I: Integer;
  B: TStreamBlock;
  Size: Int64;
begin
  for I := FParts.Count - 1 downto 0 do
    if (FPos >= FParts[I].Index) and (FPos < FParts[I].Index + Length(FParts[I].Data)) then
    begin
      AWithin := Integer(FPos - FParts[I].Index);
      Exit(FParts[I].Data);
    end;
  B.Index := FPos;
  B.Data := Fetch(FPos, Min(Int64(Min(Max(ACount, STREAM_FEW), STREAM_BLOCK)), FSize - FPos), Size);
  Inc(FPartsFetched);
  if FParts.Count >= STREAM_BLOCKS_KEPT then
    FParts.Delete(0);
  FParts.Add(B);
  AWithin := 0;
  Result := B.Data;
end;

procedure TStreamBookStream.TakeCopy;
var
  F: string;
begin
  FCopySeen := TInterlocked.CompareExchange(CopiesKeptCount, 0, 0);
  F := FindCopy(FName);
  if F = '' then
    Exit;
  try
    // the same book only (BookManager's may have changed meanwhile)
    if TFile.GetSize(F) <> FSize then
      Exit;
    FCopy := TFileStream.Create(F, fmOpenRead or fmShareDenyWrite);
    DebugLog('cache: ' + StreamBookFileName(FName) + ' - the open book read from its copy from now on');
  except
    on E: Exception do
      DebugLog('cache: ' + StreamBookFileName(FName) + ' - its copy could not be opened, read from ' +
        StreamFolderName(FName) + ' still: ' + E.Message);
  end;
end;

function TStreamBookStream.Read(var Buffer; Count: Longint): Longint;
var
  Data: TBytes;
  Index: Int64;
  Within, Take: Integer;
  Dest: PByte;
begin
  Result := 0;
  Dest := @Buffer;
  while (Count > 0) and (FPos < FSize) do
  begin
    Index := FPos div STREAM_BLOCK;
    // less than a block: an Integer
    Within := Integer(FPos mod STREAM_BLOCK);
    if not FFew then
      Data := Block(Index)
    else if not Held(Index, Data) then
      Data := Part(Count, Within);
    Take := Min(Count, Length(Data) - Within);
    if Take <= 0 then
      Break;
    Move(Data[Within], Dest^, Take);
    Inc(Dest, Take);
    Inc(FPos, Take);
    Inc(Result, Take);
    Dec(Count, Take);
  end;
end;

function TStreamBookStream.Write(const Buffer; Count: Longint): Longint;
begin
  raise EStreamError.Create('a streamed book is read only');
end;

function TStreamBookStream.Seek(const Offset: Int64; Origin: TSeekOrigin): Int64;
begin
  case Origin of
    soBeginning:
      FPos := Offset;
    soCurrent:
      FPos := FPos + Offset;
    soEnd:
      FPos := FSize + Offset;
  end;
  if FPos < 0 then
    FPos := 0;
  Result := FPos;
end;

{ TWebWindowStream }

constructor TWebWindowStream.Create(const AUrl: string; ASize, AStart, ALength: Int64);
begin
  inherited Create;
  FBook := TStreamBookStream.CreateWeb(AUrl, ASize);
  FStart := AStart;
  FLength := ALength;
end;

constructor TWebWindowStream.CreateFile(const AFile: string; AStart, ALength: Int64);
begin
  inherited Create;
  FFile := TFileStream.Create(AFile, fmOpenRead or fmShareDenyNone);
  FStart := AStart;
  FLength := ALength;
end;

destructor TWebWindowStream.Destroy;
begin
  FFile.Free;
  FBook.Free;
  inherited;
end;

function TWebWindowStream.GetSize: Int64;
begin
  Result := FLength;
end;

function TWebWindowStream.Read(var Buffer; Count: Longint): Longint;
var
  Left: Int64;
begin
  Result := 0;
  Left := FLength - FPos;
  if (Count <= 0) or (Left <= 0) then
    Exit;
  if Count > Left then
    Count := Longint(Left);
  // the copy here (zip 486), else the web's blocks
  if FFile <> nil then
  begin
    FFile.Position := FStart + FPos;
    Result := FFile.Read(Buffer, Count);
  end
  else
  begin
    FBook.Position := FStart + FPos;
    Result := FBook.Read(Buffer, Count);
  end;
  if Result > 0 then
    Inc(FPos, Result);
end;

function TWebWindowStream.Write(const Buffer; Count: Longint): Longint;
begin
  raise EStreamError.Create('a slice of a book is read only');
end;

function TWebWindowStream.Seek(const Offset: Int64; Origin: TSeekOrigin): Int64;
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
  Result := FPos;
end;

{ TWebSliceServer }

{ One byte range of a call ("bytes=A-B", "bytes=A-", "bytes=-N"; the first
  of several), within ALength bytes (uLink's ParseByteRange, the same).
  @param(ARange  the Range header)
  @param(ALength  the slice's length)
  @param(AFirst  the first byte)
  @param(ALast  the last byte)
  @returns(a range that can be given) }
function SliceRange(const ARange: string; ALength: Int64; out AFirst, ALast: Int64): Boolean;
var
  S, A, B: string;
  P: Integer;
begin
  Result := False;
  AFirst := 0;
  ALast := ALength - 1;
  S := Trim(ARange);
  if not S.StartsWith('bytes=', True) or (ALength <= 0) then
    Exit;
  S := Trim(Copy(S, 7, MaxInt));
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
    AFirst := ALength - StrToInt64Def(B, 0);
    if AFirst < 0 then
      AFirst := 0;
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

{ A call's query value AName (Indy's Params, else the query itself).
  @param(ARequestInfo  the call)
  @param(AName  the value's name)
  @returns(the value; '' = none) }
function SliceQuery(ARequestInfo: TIdHTTPRequestInfo; const AName: string): string;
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

constructor TWebSliceServer.Create;
var
  P: Integer;
  B: TIdSocketHandle;
begin
  inherited Create;
  // (zip 752: from the system's random source - uLink.LinkNonce, 32 hex
  // digits as before; it was a GUID's digits)
  FKey := LinkNonce;
  FHttp := TIdHTTPServer.Create(nil);
  FHttp.OnCommandGet := CommandGet;
  FHttp.ParseParams := True;
  FHttp.KeepAlive := False;
  for P := WEB_SLICE_PORT to WEB_SLICE_PORT + 9 do
  begin
    try
      FHttp.Bindings.Clear;
      B := FHttp.Bindings.Add;
      // this device only
      B.IP := '127.0.0.1';
      B.Port := P;
      B.IPVersion := Id_IPv4;
      FHttp.Active := True;
      FPort := P;
      Break;
    except
      FHttp.Active := False;
    end;
  end;
end;

destructor TWebSliceServer.Destroy;
begin
  if FHttp <> nil then
  begin
    try
      FHttp.Active := False;
    except
      // stopping anyway
    end;
    FreeAndNil(FHttp);
  end;
  inherited;
end;

procedure TWebSliceServer.CommandGet(AContext: TIdContext; ARequestInfo: TIdHTTPRequestInfo;
  AResponseInfo: TIdHTTPResponseInfo);
var
  Name, Url, Kind, Kept: string;
  Offset, Len, Size, First, Last: Int64;
begin
  AResponseInfo.ContentType := 'text/plain';
  if (ARequestInfo.Document <> '/slice') or (SliceQuery(ARequestInfo, 'key') <> FKey) then
  begin
    AResponseInfo.ResponseNo := 404;
    AResponseInfo.ContentText := 'not here';
    Exit;
  end;
  Name := SliceQuery(ARequestInfo, 'book');
  Offset := StrToInt64Def(SliceQuery(ARequestInfo, 'offset'), -1);
  Len := StrToInt64Def(SliceQuery(ARequestInfo, 'length'), -1);
  // the book as its library's list gave it this run
  if not FindWebBook(Name, Url, Size) or (Size <= 0) then
  begin
    AResponseInfo.ResponseNo := 404;
    AResponseInfo.ContentText := 'no such book (its library has not answered)';
    Exit;
  end;
  // (two numbers of a caller are never added before they are checked -
  // zip 660, as uLink's /slice in 659)
  if (Offset < 0) or (Len <= 0) or (Offset > Size) or (Len > Size - Offset) then
  begin
    AResponseInfo.ResponseNo := 416;
    AResponseInfo.ContentText := 'no such part of the book';
    Exit;
  end;
  // (a type's own characters only: it goes into a header)
  Kind := LinkSafeType(SliceQuery(ARequestInfo, 'type'));
  AResponseInfo.ContentType := Kind;
  AResponseInfo.CustomHeaders.Values['Accept-Ranges'] := 'bytes';
  // the part asked for, read from the web as the player takes it (Indy
  // sends a stream to its end - the player closing the connection ends it)
  // - from the whole copy in the cache once it is there (zip 486)
  if SliceRange(ARequestInfo.RawHeaders.Values['Range'], Len, First, Last) then
    AResponseInfo.ResponseNo := 206
  else
  begin
    AResponseInfo.ResponseNo := 200;
    First := 0;
    Last := Len - 1;
  end;
  if AResponseInfo.ResponseNo = 206 then
    AResponseInfo.CustomHeaders.Values['Content-Range'] := Format('bytes %d-%d/%d', [First, Last, Len]);
  AResponseInfo.ContentLength := Last - First + 1;
  Kept := '';
  try
    Kept := StreamCachedCopy(Name);
    if Kept <> '' then
      AResponseInfo.ContentStream := TWebWindowStream.CreateFile(Kept, Offset + First, Last - First + 1);
  except
    on E: Exception do
    begin
      DebugLog('slice: the copy of ' + StreamBookFileName(Name) + ' not read - ' + E.Message);
      Kept := '';
    end;
  end;
  if Kept = '' then
    AResponseInfo.ContentStream := TWebWindowStream.Create(Url, Size, Offset + First, Last - First + 1);
  AResponseInfo.FreeContentStream := True;
  // each call (zip 486: what the player asks for, and how often - the
  // first sound took 11 - 16 s on a desktop)
  if Kept <> '' then
    Kind := 'the copy here'
  else
    Kind := 'the web';
  DebugLog(Format('slice: %s bytes %d-%d (%d) of the audio - from %s', [StreamBookFileName(Name), First, Last,
    Last - First + 1, Kind]));
end;

initialization
  ServersLock := TCriticalSection.Create;
  OfferTargetsLock := TCriticalSection.Create;
  SliceLock := TCriticalSection.Create;
  Taking := TStringList.Create;
  Taking.CaseSensitive := False;
  Downloading := TStringList.Create;
  DownloadParts := TStringList.Create;
  DownloadParts.OwnsObjects := True;
  Downloading.CaseSensitive := False;

finalization
  SliceServer.Free;
  SliceLock.Free;
  Servers.Free;
  WebLibraries.Free;
  Taking.Free;
  Downloading.Free;
  DownloadParts.Free;
  ServersLock.Free;
  OfferTargetsLock.Free;

end.
