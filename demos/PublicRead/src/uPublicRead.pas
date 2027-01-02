{ PublicRead's lookups: what exists, free to use, for each book of a
  reading list.

  For a book (title, author, original language) PublicLookup asks four
  public sources and fills the book's record:

  1. LibriVox (librivox.org/api) - every recording of the book: one call
     for all the author's projects, matched to the title HERE, because
     LibriVox files a title without its article ("Pickwick Papers",
     "Miserables, Volume 1") and its own title search then misses it. Every
     MATCH is kept and MARKED (its language, a single reader or many, a
     dramatic reading, a part of the book, a translation) - none of them
     is left out (owner 2026-12-13: "Keep all, just mark them").
  2. The Internet Archive (archive.org/advancedsearch.php) - how often each
     recording was downloaded (LibriVox's own API has no count; its files
     are the Archive's). The count is the item's whole life, so an old
     recording has had longer to gather it.
  3. Project Gutenberg - the text each finished recording names as its
     source (url_text_source): its catalogue record (cache/epub/N/pgN.rdf)
     gives its title, language, rights and downloads of the last 30 days.
  4. Open Library (openlibrary.org/search.json) - the book's record in an
     open registry: the work, its first year, its editions and ISBNs, and
     whether the registry names one of the Gutenberg texts found.

  THE AIM IS MATCHES (owner 2026-12-13 17:31: "The aim here is to find
  matches so 0 = invalid for match"): a match is a finished recording
  together with the text it was read from. A text no recording names is
  not looked for (Gutenberg's own search is not asked since zip 781). A
  recording that is not finished, names no Gutenberg text, or names one
  Gutenberg does not have, is INVALID and LEFT OUT (zip 782; the owner on
  a project still being recorded: "which is invalid") - only counted, in
  the book's NotFinished and NoText. A book with no match at all is
  reported as such.

  Among the matches PublicLookup chooses nothing: the recordings and the
  texts are sorted by their downloads, most first.

  THE WINNER (PublicPickWinner, the program's --winner; owner 2026-12-13
  17:56: "Most recordings use one specific one. We shall deem that as
  winning the popularity contest and report that text and its
  recordings"): the text most of the book's recordings were read from
  wins, and only it and its recordings are kept. Only a COMPLETE recording
  can stand for a text: a recording of the whole work, or - for a work
  recorded in parts (volumes, books) - a set that has every part: one
  reader's own set first ("If the one recording artist does all three
  books then that is the winner"), else the most downloaded recording of
  each part; such a set's text is all its parts' texts together. Where it
  is hard to choose: a solo reader before several readers before a
  dramatic reading, then the downloads.

  Every answer is kept in a cache folder, a file per address, so a second
  run asks nothing again (Refresh asks anyway), and each request waits
  DelayMs first: these are volunteers' sites.

  Delphi's own units only (System.Net.HttpClient, System.JSON): nothing of
  EpubUnum's packages, no FMX - a window can be put on top later. }
unit uPublicRead;

interface

uses
  System.SysUtils, System.Classes, System.JSON;

const
  { A title that is the book's own, version marks and brackets apart. }
  MATCH_EXACT = 'exact';
  { A title that begins with the book's: a subtitle, a volume, an edition. }
  MATCH_EXTENDED = 'extended';
  { A title that has the book's somewhere inside it. }
  MATCH_CONTAINS = 'contains';
  { A title that is not the book's (a text a recording names all the same). }
  MATCH_OTHER = 'other';
  { Milliseconds waited before each request that is not in the cache. }
  PUBLIC_DELAY_MS = 400;
  { Milliseconds waited before the one second try of a failed request. }
  PUBLIC_RETRY_MS = 2000;
  { Milliseconds a request may take (connecting, and answering). }
  PUBLIC_TIMEOUT_MS = 60000;
  { The most texts looked up for one book. }
  PUBLIC_MAX_TEXTS = 12;
  { The most ISBNs kept of a registry record (it may list hundreds). }
  PUBLIC_MAX_ISBN = 10;
  { The most recordings asked of the Internet Archive in one request. }
  PUBLIC_ARCHIVE_CHUNK = 30;

type
  { Takes a line of progress (a request made, its answer). }
  TPublicLogProc = procedure(const AText: string);

  { One LibriVox recording of a book. }
  TPublicRecording = record
    { LibriVox's project number. }
    Id: Integer;
    { The title as LibriVox has it (no leading article). }
    Title: string;
    { The recording's page on librivox.org. }
    Url: string;
    { How the title stands to the book's: MATCH_EXACT, MATCH_EXTENDED or MATCH_CONTAINS. }
    Match: string;
    { The language read, as LibriVox names it ("English"). }
    Language: string;
    { True when that is the book's original language. }
    OriginalLanguage: Boolean;
    { The version in the title ("version 3" = 3); 1 when none; 0 for "Version X". }
    Version: Integer;
    { True for a dramatic reading (a cast of voices). }
    Dramatic: Boolean;
    { True when the title names a numbered volume, book or part: not the whole work. }
    Part: Boolean;
    { Which part it is (1, 2 ...); 0 for a whole work. }
    PartNumber: Integer;
    { What its parts are called, made one word: 'volume' (vol, band, tome, tomo, teil), 'book' or 'part'; '' for a whole work. }
    PartKind: string;
    { How many different readers its sections have. }
    Readers: Integer;
    { True when one reader reads all of it. }
    Solo: Boolean;
    { LibriVox's number of that one reader; '' when there are several. }
    ReaderId: string;
    { Its sections (audio files). }
    Sections: Integer;
    { Its length in seconds; 0 while it is being recorded. }
    Seconds: Integer;
    { True when LibriVox has finished it: it has a length and is at the
      Internet Archive. A project still being recorded is listed too. }
    Finished: Boolean;
    { The translators LibriVox names (empty for the original). }
    Translators: TArray<string>;
    { The text it was read from, as LibriVox gives it (any site). }
    TextSource: string;
    { The Project Gutenberg number in TextSource; 0 when it has none. }
    GutenbergId: Integer;
    { The Internet Archive's identifier of the recording. }
    ArchiveId: string;
    { Downloads at the Internet Archive, its whole life; -1 when not known. }
    Downloads: Int64;
    { True when PublicPickWinner chose it (alone, or as a part of the winning set). }
    Winner: Boolean;
  end;

  { One Project Gutenberg text of a book. }
  TPublicText = record
    { Project Gutenberg's number. }
    Id: Integer;
    { The title in Gutenberg's catalogue. }
    Title: string;
    { The text's page. }
    Url: string;
    { Its EPUB 3 file. }
    Epub: string;
    { How the title stands to the book's (MATCH_OTHER when it does not). }
    Match: string;
    { The languages of the text, two-letter codes. }
    Languages: TArray<string>;
    { True when the book's original language is among them. }
    OriginalLanguage: Boolean;
    { True when the catalogue names a translator. }
    Translated: Boolean;
    { The authors in the catalogue ("Austen, Jane"). }
    Authors: TArray<string>;
    { The catalogue's rights line ("Public domain in the USA."). }
    Rights: string;
    { The day Gutenberg issued it (yyyy-mm-dd). }
    Issued: string;
    { Downloads in the last 30 days (the catalogue's count); -1 when not known. }
    Downloads30: Int64;
    { How many of the book's finished recordings name this text as their source (1 or more). }
    Recordings: Integer;
  end;

  { A book's record in an open registry (Open Library). }
  TPublicRegistry = record
    { True when a record was found. }
    Found: Boolean;
    { The registry's name. }
    Source: string;
    { The work's key there ("/works/OL66544W"). }
    Work: string;
    { The work's page. }
    Url: string;
    { The title there. }
    Title: string;
    { How that title stands to the book's (MATCH_OTHER when only a text joins them). }
    Match: string;
    { The authors there. }
    Authors: TArray<string>;
    { The first year of publication the registry gives (it is often wrong for old books); 0 when none. }
    FirstPublishYear: Integer;
    { How many editions it lists. }
    Editions: Integer;
    { How many ISBNs it lists. }
    IsbnCount: Integer;
    { The first PUBLIC_MAX_ISBN of them: modern editions' (these books are older than ISBNs). }
    Isbn: TArray<string>;
    { The Project Gutenberg numbers the registry names for the work. }
    GutenbergIds: TArray<Integer>;
    { True when one of them is a text found for the book. }
    GutenbergConfirmed: Boolean;
    { How many LibriVox recordings the registry names for the work. }
    LibrivoxCount: Integer;
  end;

  { The winner of a book's popularity contest (PublicPickWinner). }
  TPublicWinner = record
    { True when there is one: a complete recording, or a complete set of parts. }
    Found: Boolean;
    { Who reads it: 'solo', 'readers' (several) or 'dramatic'. }
    Voice: string;
    { The winning text - several when the work's parts are separate texts. }
    TextIds: TArray<Integer>;
    { The winning recording - several when it is a set of parts, in the parts' order. }
    RecordingIds: TArray<Integer>;
    { How many of the book's matches were read from the winning text: its votes. }
    Votes: Integer;
    { How many matches the book had in all. }
    Matches: Integer;
    { Only with --popular: the downloads it was chosen by (a set's least downloaded part). }
    Downloads: Int64;
  end;

  { A book of the list and what was found for it. }
  TPublicBook = record
    { The book's title, as the list has it. }
    Title: string;
    { Its author. }
    Author: string;
    { Its original language, a two-letter code ("en"). }
    Language: string;
    { The year it was first published. }
    Year: Integer;
    { The style EpubBuilder is to build it in, as the list has it ('play';
      '' = none named: a usual book). }
    Style: string;
    { The matches: the finished recordings whose text was found, most downloaded first. }
    Recordings: TArray<TPublicRecording>;
    { The texts the finished recordings name, most downloaded first. }
    Texts: TArray<TPublicText>;
    { True when the book has a match: a finished recording with its text. }
    Matched: Boolean;
    { Recordings left out because LibriVox has not finished them. }
    NotFinished: Integer;
    { Finished recordings left out: they name no Project Gutenberg text, or one Gutenberg does not have. }
    NoText: Integer;
    { The winner, when PublicPickWinner was asked. }
    Winner: TPublicWinner;
    { Matches PublicPickWinner left out: read from another text, or parts of no complete set. }
    NotWinning: Integer;
    { The registry's record. }
    Registry: TPublicRegistry;
    { What could not be asked (a source and the reason), a line each. }
    Errors: TArray<string>;
  end;

  { Gets addresses by HTTPS, each answer kept in a cache folder. }
  TPublicFetcher = class
  private
    { The cache folder; '' = no cache. }
    FCacheDir: string;
    { The User-Agent sent. }
    FAgent: string;
    { Milliseconds waited before a request. }
    FDelayMs: Integer;
    { True: ask even when the cache has the answer. }
    FRefresh: Boolean;
    { Requests answered by the sites. }
    FFetched: Integer;
    { Requests answered from the cache. }
    FFromCache: Integer;
    { Why the last Get failed. }
    FLastError: string;
    { Told each request and its answer; nil = nobody. }
    FOnLog: TPublicLogProc;
    { Files GetFile fetched. }
    FFilesFetched: Integer;
    { Files GetFile found there already. }
    FFilesKept: Integer;
    { Bytes GetFile fetched. }
    FBytesFetched: Int64;
    { The cache file of an address; '' without a cache. }
    function CacheFile(const AUrl: string): string;
    { Tells FOnLog a line. }
    procedure Log(const AText: string);
  public
    { @param(ACacheDir  the cache folder, made when missing; '' = no cache)
      @param(AAgent  the User-Agent to send) }
    constructor Create(const ACacheDir, AAgent: string);
    { Gets an address: from the cache, else from the site (waiting DelayMs
      first, one more try after a failure). A 404 is an answer: True with
      AText empty.
      @param(AUrl  the whole address, already percent-encoded)
      @param(AText  the answer's text, UTF-8 read)
      @returns(False when the site could not be asked - LastError says why) }
    function Get(const AUrl: string; out AText: string): Boolean;
    { Fetches a file to disk: written beside itself as AFileName + '.part'
      and renamed when whole. A file there already with the size expected
      (any size above 0 when none is expected) is kept, not fetched again;
      a .part shorter than the size expected is GONE ON WITH (a ranged
      request, HTTP 206) - so a run broken off, by Ctrl+C or a lost
      connection, goes on where it stopped, inside a file too. Three
      tries, each going on from what the one before left.
      @param(AUrl  the whole address, already percent-encoded)
      @param(AFileName  where it goes; its folder exists)
      @param(AExpect  its size as the site says, bytes; 0 = not known)
      @param(ABytes  the file's size, bytes)
      @param(AKept  True when it was there already)
      @returns(False when it is not there - LastError says why) }
    function GetFile(const AUrl, AFileName: string; AExpect: Int64; out ABytes: Int64; out AKept: Boolean): Boolean;
    { Milliseconds waited before a request that is not in the cache. }
    property DelayMs: Integer read FDelayMs write FDelayMs;
    { True: ask the sites even when the cache has the answer. }
    property Refresh: Boolean read FRefresh write FRefresh;
    { Requests the sites answered. }
    property Fetched: Integer read FFetched;
    { Requests the cache answered. }
    property FromCache: Integer read FFromCache;
    { Why the last Get or GetFile failed. }
    property LastError: string read FLastError;
    { Files GetFile fetched. }
    property FilesFetched: Integer read FFilesFetched;
    { Files GetFile found there already. }
    property FilesKept: Integer read FFilesKept;
    { Bytes GetFile fetched. }
    property BytesFetched: Int64 read FBytesFetched;
    { Told each request and its answer. }
    property OnLog: TPublicLogProc read FOnLog write FOnLog;
  end;

{ A text in lower case with its accents taken off (e-acute = e, ae = two
  letters); other characters as they are.
  @param(AText  any text)
  @returns(the folded text) }
function PublicFold(const AText: string): string;

{ A title or a name made comparable: folded, apostrophes out, "&" = "and",
  everything but letters and digits a space, one space between words, a
  leading article (English, French, German, Spanish, Italian) dropped.
  @param(AText  a title or a name)
  @returns(its words, a space between them) }
function PublicNorm(const AText: string): string;

{ How a title stands to a book's.
  @param(ATitle  a recording's or a text's title, as its site has it)
  @param(AWanted  PublicNorm of the book's title)
  @returns(MATCH_EXACT, MATCH_EXTENDED, MATCH_CONTAINS, or '' when it is another title) }
function PublicMatch(const ATitle, AWanted: string): string;

{ Percent-encodes a text for an address: UTF-8, everything but letters,
  digits and - _ . ~ as %XX.
  @param(AText  a text)
  @returns(the encoded text) }
function PublicUrlEncode(const AText: string): string;

{ Reads a reading list: a JSON file whose "books" array (or the file's own
  array) has an object per book with "Title", "Author", "Language" and
  "Year" - TheLittleRead.json - and "Style" when EpubBuilder is to build it in
  another than the usual one (Plays.json: "Play"). Raises an exception when the file cannot be
  read or is not such a list.
  @param(AFileName  the list's file)
  @returns(the books, nothing looked up yet) }
function PublicLoadList(const AFileName: string): TArray<TPublicBook>;

{ Looks a book up at LibriVox, the Internet Archive, Project Gutenberg and
  Open Library and fills its Recordings, Texts, Matched, Registry and Errors. A
  source that cannot be asked adds a line to Errors; the others are still
  asked.
  @param(AFetcher  gets the addresses)
  @param(ABook  the book: Title, Author and Language set) }
procedure PublicLookup(AFetcher: TPublicFetcher; var ABook: TPublicBook);

{ Holds the popularity contest among a book's matches (after PublicLookup)
  and keeps only the winning text and the recordings read from it, the
  winner first; ABook.Winner says who won, ABook.NotWinning how many
  matches were left out. The rules are in this unit's first comment. A
  book with no complete recording has no winner (Winner.Found False) and
  keeps nothing. AOnly (the program's --popular; owner 2026-12-13 18:07:
  "we should be able to get a single text and recording", 18:18: "winner
  may not be popular ... popular should be the most downloaded match")
  holds no vote: the most downloaded complete recording wins, whatever
  its text and whoever reads it, and it alone is kept. A set of parts
  counts as its least downloaded part.
  @param(ABook  the book, looked up)
  @param(AOnly  True: the most downloaded match, alone) }
procedure PublicPickWinner(var ABook: TPublicBook; AOnly: Boolean = False);

{ A book and what was found for it as a JSON object (the results file's
  entry; the README lists its names).
  @param(ABook  the book, looked up)
  @returns(a new object, the caller's) }
function PublicBookJson(const ABook: TPublicBook): TJSONObject;

type
  { A file PublicDownload fetched or found there. }
  TPublicFile = record
    { Its address. }
    Url: string;
    { Where it is on disk. }
    FileName: string;
    { Its size, bytes: the site's figure, then the file's own. }
    Bytes: Int64;
    { True when it is there, whole. }
    Ready: Boolean;
    { True when it was there already. }
    Kept: Boolean;
    { Why it is not there. }
    Error: string;
    { What it is: 'epub' or 'm4b'. }
    Kind: string;
  end;
  { A file of a job's Files, in place. }
  PPublicFile = ^TPublicFile;

  { A job for EpubBuilder's queue: one text and the recording(s) read from it. }
  TPublicJob = record
    { The title EpubBuilder's list shows. }
    Title: string;
    { The text's EPUB on disk. }
    Book: string;
    { The recording's .m4b files on disk, in reading order. }
    Audio: TArray<string>;
    { The EPUB EpubBuilder is to write. }
    Output: string;
    { The list's style for it. }
    Style: string;
    { After PublicDownload: True unless a recording's files could not be
      listed. After PublicFetchFiles: True when the EPUB and every .m4b
      are there. }
    Ready: Boolean;
    { The EPUB, then the .m4b files: what happened to each. }
    Files: TArray<TPublicFile>;
  end;

const
  { The folder, under the download folder, EpubBuilder's outputs go to. }
  PUBLIC_OUTPUT_FOLDER = 'output';
  { The queue file's name in the download folder. }
  PUBLIC_QUEUE_NAME = 'PublicRead-queue.json';

{ A title as a file or folder name: the characters Windows refuses and
  control characters out, no dot or space at its end, 80 characters at
  most; never empty.
  @param(AText  a title)
  @returns(the name) }
function PublicSafeName(const AText: string): string;

{ Lists the files of a book's chosen match (PublicPickWinner's, --winner
  or --popular) and FETCHES NONE: for each text its EPUB 3 at Project
  Gutenberg, and the .m4b files of the winning recording(s) read from it,
  at the Internet Archive - all to go into AFolder itself (owner
  2026-12-13 18:30: "the queue and files will all be in the same
  folder"). One job per text (a work whose parts are separate texts
  gives several). PublicFetchFiles fetches them.
  @param(AFetcher  the fetcher (the archive's file lists go through its cache))
  @param(ABook  the book, its winner picked)
  @param(AFolder  the download folder, made when missing)
  @param(AOnLine  told what could not be listed; nil = nobody)
  @returns(the jobs, their Files to fetch) }
function PublicDownload(AFetcher: TPublicFetcher; const ABook: TPublicBook; const AFolder: string;
  AOnLine: TPublicLogProc): TArray<TPublicJob>;

const
  { Files fetched at once when nothing else is asked. }
  PUBLIC_PARALLEL = 4;
  { The most files fetched at once. }
  PUBLIC_PARALLEL_MOST = 8;
  { Milliseconds between the lines that say how far the files coming are. }
  PUBLIC_STATUS_MS = 20000;

{ Fetches every file of the jobs, AThreads at once (owner 2026-12-13
  19:23: "getting the m4bs is super slow" - the archive's servers differ
  from 0.4 to 18 MB/s, and one after another the slow ones hold up the
  rest). A file there already with the right size is kept. Each file is
  told when it is there or has failed, with its speed. Then a job is
  Ready when all its files are.
  @param(AJobs  the jobs of PublicDownload; their Files and Ready are set)
  @param(AAgent  the User-Agent to send)
  @param(AThreads  files at once, 1 to PUBLIC_PARALLEL_MOST)
  @param(ADelayMs  milliseconds a thread waits before each request)
  @param(AOnLine  told a line per file, one thread at a time; nil = nobody)
  @param(AFetched  files fetched)
  @param(AKept  files there already)
  @param(ABytes  bytes fetched) }
procedure PublicFetchFiles(var AJobs: TArray<TPublicJob>; const AAgent: string; AThreads, ADelayMs: Integer;
  AOnLine: TPublicLogProc; out AFetched, AKept: Integer; out ABytes: Int64);

{ The ready jobs as a queue file of EpubBuilder's (uBuilder.LoadQueue).
  Every file is named WITHOUT ITS PATH (owner 2026-12-13 18:30: "don't
  include the path anywhere. This will make transferring everything to
  the Mac easy"): the queue file lies in the folder of the files, and
  EpubBuilder takes a relative name from the queue file's folder. The
  output has the book's own file name, in the subfolder output (18:38:
  "the same name but in a subfolder called output") - "output/<name>".
  @param(AJobs  the jobs; those not Ready are left out)
  @param(AModel  the model every job names, written as given; '' = none)
  @returns(a new object, the caller's) }
function PublicQueueJson(const AJobs: TArray<TPublicJob>; const AModel: string): TJSONObject;

implementation

uses
  System.IOUtils, System.Hash, System.Net.HttpClient, System.Net.URLClient,
  // THTTPClient's inline setters expand only with it (H2443)
  System.NetConsts,
  // the downloads' lock
  System.SyncObjs,
  // TJSONArray's inline Items expands only with it (H2443, zip 780)
  System.Generics.Collections;

const
  { LibriVox's audiobook feed. }
  LIBRIVOX_URL = 'https://librivox.org/api/feed/audiobooks/';
  { The Internet Archive's search. }
  ARCHIVE_URL = 'https://archive.org/advancedsearch.php';
  { Project Gutenberg. }
  GUTENBERG_URL = 'https://www.gutenberg.org/';
  { Open Library. }
  OPEN_LIBRARY_URL = 'https://openlibrary.org';
  { Leading articles LibriVox and the catalogues leave off or move. }
  ARTICLES: array[0..18] of string = ('the', 'a', 'an', 'le', 'la', 'les', 'l', 'der', 'die', 'das', 'el',
    'los', 'las', 'il', 'lo', 'un', 'une', 'ein', 'eine');
  { Words in a title that name a part of a work. }
  PART_WORDS: array[0..8] of string = ('vol', 'volume', 'book', 'part', 'band', 'tome', 'tomo', 'teil', 'buch');

{ --- text ------------------------------------------------------------------ }

{ One character folded: lower case, no accent. }
function FoldChar(C: Char): string;
var
  O: Integer;
begin
  O := Ord(C);
  case O of
    $41..$5A: Result := Chr(O + 32);
    $C0..$C5, $E0..$E5: Result := 'a';
    $C6, $E6: Result := 'ae';
    $C7, $E7: Result := 'c';
    $C8..$CB, $E8..$EB: Result := 'e';
    $CC..$CF, $EC..$EF: Result := 'i';
    $D1, $F1: Result := 'n';
    $D2..$D6, $D8, $F2..$F6, $F8: Result := 'o';
    $D9..$DC, $F9..$FC: Result := 'u';
    $DD, $FD, $FF: Result := 'y';
    $DF: Result := 'ss';
    $152, $153: Result := 'oe';
    // combining accents (a text sent decomposed)
    $300..$36F: Result := '';
  else
    Result := C;
  end;
end;

function PublicFold(const AText: string): string;
var
  I: Integer;
begin
  Result := '';
  for I := 1 to Length(AText) do
    Result := Result + FoldChar(AText[I]);
end;

{ AText with every run of spaces, tabs and line ends as one space, none at its ends. }
function OneSpaced(const AText: string): string;
var
  I: Integer;
  C: Char;
  Gap: Boolean;
begin
  Result := '';
  Gap := False;
  for I := 1 to Length(AText) do
  begin
    C := AText[I];
    if (C = ' ') or (C = #9) or (C = #10) or (C = #13) then
      Gap := Result <> ''
    else
    begin
      if Gap then
        Result := Result + ' ';
      Gap := False;
      Result := Result + C;
    end;
  end;
end;

{ True when AWord is a leading article. }
function IsArticle(const AWord: string): Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 0 to Length(ARTICLES) - 1 do
    if ARTICLES[I] = AWord then
      Exit(True);
end;

function PublicNorm(const AText: string): string;
var
  Folded, Spaced: string;
  I, P: Integer;
  C: Char;
begin
  Folded := PublicFold(AText);
  Spaced := '';
  for I := 1 to Length(Folded) do
  begin
    C := Folded[I];
    if (C = '''') or (C = #$2018) or (C = #$2019) then
      Continue;
    if C = '&' then
      Spaced := Spaced + ' and '
    else if CharInSet(C, ['a'..'z', '0'..'9']) then
      Spaced := Spaced + C
    else
      Spaced := Spaced + ' ';
  end;
  Result := OneSpaced(Spaced);
  P := Pos(' ', Result);
  if (P > 1) and IsArticle(Copy(Result, 1, P - 1)) then
    Result := Copy(Result, P + 1, MaxInt);
end;

{ The last word of a text of words with spaces between ('' of ''). }
function LastWord(const AText: string): string;
var
  T: string;
  P: Integer;
begin
  T := Trim(AText);
  P := LastDelimiter(' ', T);
  Result := Copy(T, P + 1, MaxInt);
end;

{ True when AWord is one of the words of AWords (a PublicNorm text). }
function HasWord(const AWords, AWord: string): Boolean;
begin
  Result := (AWord <> '') and (Pos(' ' + AWord + ' ', ' ' + AWords + ' ') > 0);
end;

{ Finds "version N" (or "Version X") in a title.
  AStart is its first character, AStop the first after it; ANumber is N
  (0 for X). }
function FindVersion(const ATitle: string; out AStart, AStop, ANumber: Integer): Boolean;
var
  L: string;
  P, Q, D: Integer;
begin
  Result := False;
  AStart := 0;
  AStop := 0;
  ANumber := 1;
  L := LowerCase(ATitle);
  P := Pos('version', L);
  while P > 0 do
  begin
    if (P = 1) or not CharInSet(L[P - 1], ['a'..'z']) then
    begin
      Q := P + 7;
      while (Q <= Length(L)) and (L[Q] = ' ') do
        Inc(Q);
      D := Q;
      while (Q <= Length(L)) and (Q - D < 9) and CharInSet(L[Q], ['0'..'9']) do
        Inc(Q);
      if (Q = D) and (Q <= Length(L)) and (L[Q] = 'x') then
        Inc(Q);
      if Q > D then
      begin
        AStart := P;
        AStop := Q;
        ANumber := StrToIntDef(Copy(L, D, Q - D), 0);
        Exit(True);
      end;
    end;
    P := Pos('version', L, P + 7);
  end;
end;

{ A title without its version mark and without what stands in brackets. }
function StripMarks(const ATitle: string): string;
var
  A, B, N, P, Q: Integer;
begin
  Result := ATitle;
  if FindVersion(Result, A, B, N) then
  begin
    while (A > 1) and CharInSet(Result[A - 1], [' ', ',', ';', ':', '-']) do
      Dec(A);
    Delete(Result, A, B - A);
  end;
  P := Pos('(', Result);
  while P > 0 do
  begin
    Q := Pos(')', Result, P);
    if Q = 0 then
      Q := Length(Result);
    Delete(Result, P, Q - P + 1);
    Insert(' ', Result, P);
    P := Pos('(', Result, P);
  end;
end;

function PublicMatch(const ATitle, AWanted: string): string;
var
  Base: string;
begin
  Result := '';
  if AWanted = '' then
    Exit;
  Base := PublicNorm(StripMarks(ATitle));
  if Base = AWanted then
    Result := MATCH_EXACT
  else if Copy(Base, 1, Length(AWanted) + 1) = AWanted + ' ' then
    Result := MATCH_EXTENDED
  else if HasWord(PublicNorm(ATitle), AWanted) then
    Result := MATCH_CONTAINS;
end;

function PublicUrlEncode(const AText: string): string;
var
  Bytes: TBytes;
  I: Integer;
  B: Byte;
begin
  Result := '';
  Bytes := TEncoding.UTF8.GetBytes(AText);
  for I := 0 to Length(Bytes) - 1 do
  begin
    B := Bytes[I];
    if ((B >= Ord('A')) and (B <= Ord('Z'))) or ((B >= Ord('a')) and (B <= Ord('z'))) or
      ((B >= Ord('0')) and (B <= Ord('9'))) or (B = Ord('-')) or (B = Ord('_')) or (B = Ord('.')) or
      (B = Ord('~')) then
      Result := Result + Char(B)
    else
      Result := Result + '%' + IntToHex(B, 2);
  end;
end;

{ LibriVox's name of a language code ('' when not known here). }
function LanguageName(const ACode: string): string;
var
  C: string;
begin
  C := LowerCase(Trim(ACode));
  if C = 'en' then
    Result := 'English'
  else if C = 'fr' then
    Result := 'French'
  else if C = 'de' then
    Result := 'German'
  else if C = 'ru' then
    Result := 'Russian'
  else if C = 'es' then
    Result := 'Spanish'
  else if C = 'it' then
    Result := 'Italian'
  else if C = 'nl' then
    Result := 'Dutch'
  else if C = 'pt' then
    Result := 'Portuguese'
  else if C = 'la' then
    Result := 'Latin'
  else
    Result := '';
end;

{ The digits of AText from AFrom on as a number (at most 9 of them); 0
  when there is none. AStop is the first character after them. }
function NumberAt(const AText: string; AFrom: Integer; out AStop: Integer): Integer;
var
  P: Integer;
begin
  P := AFrom;
  while (P <= Length(AText)) and (P - AFrom < 9) and CharInSet(AText[P], ['0'..'9']) do
    Inc(P);
  AStop := P;
  if P > AFrom then
    Result := StrToIntDef(Copy(AText, AFrom, P - AFrom), 0)
  else
    Result := 0;
end;

{ The Project Gutenberg number in an address (gutenberg.org/ebooks/105,
  /etext/105, /files/105/..., /cache/epub/105/...); 0 when it has none. }
function GutenbergIdOf(const AUrl: string): Integer;
const
  HOST = 'gutenberg.org/';
var
  L: string;
  P, Stop: Integer;
begin
  Result := 0;
  L := LowerCase(AUrl);
  P := Pos(HOST, L);
  if P = 0 then
    Exit;
  Inc(P, Length(HOST));
  while (P <= Length(L)) and CharInSet(L[P], ['a'..'z', '/']) do
    Inc(P);
  Result := NumberAt(L, P, Stop);
end;

{ The Internet Archive's identifier in an address (archive.org/details/ID);
  '' when it has none. Only letters, digits and . _ - are taken. }
function ArchiveIdOf(const AUrl: string): string;
const
  MARK = 'archive.org/details/';
var
  P, Q: Integer;
begin
  Result := '';
  P := Pos(MARK, LowerCase(AUrl));
  if P = 0 then
    Exit;
  Inc(P, Length(MARK));
  Q := P;
  while (Q <= Length(AUrl)) and CharInSet(AUrl[Q], ['A'..'Z', 'a'..'z', '0'..'9', '.', '_', '-']) do
    Inc(Q);
  Result := Copy(AUrl, P, Q - P);
end;

{ An XML text with its entities read (&amp; &lt; &gt; &quot; &apos; and
  numbered ones). }
function XmlDecode(const AText: string): string;
var
  P, Q, Code: Integer;
  Ent: string;
begin
  Result := '';
  P := 1;
  while P <= Length(AText) do
  begin
    if AText[P] = '&' then
    begin
      Q := Pos(';', AText, P);
      if (Q > P + 1) and (Q - P <= 10) then
      begin
        Ent := Copy(AText, P + 1, Q - P - 1);
        Code := 0;
        if Ent = 'amp' then
          Code := Ord('&')
        else if Ent = 'lt' then
          Code := Ord('<')
        else if Ent = 'gt' then
          Code := Ord('>')
        else if Ent = 'quot' then
          Code := Ord('"')
        else if Ent = 'apos' then
          Code := Ord('''')
        else if (Length(Ent) > 2) and (Ent[1] = '#') and ((Ent[2] = 'x') or (Ent[2] = 'X')) then
          Code := StrToIntDef('$' + Copy(Ent, 3, MaxInt), 0)
        else if (Length(Ent) > 1) and (Ent[1] = '#') then
          Code := StrToIntDef(Copy(Ent, 2, MaxInt), 0);
        if (Code > 0) and (Code <= $FFFF) then
        begin
          Result := Result + Char(Code);
          P := Q + 1;
          Continue;
        end;
      end;
    end;
    Result := Result + AText[P];
    Inc(P);
  end;
end;

{ The text of the first element AName of ABody at or after AFrom, entities
  read, trimmed. AStop is the first character after the element; 0 when
  there is no such element (an empty element gives '' and its AStop). }
function XmlTag(const ABody, AName: string; AFrom: Integer; out AStop: Integer): string;
var
  P, Q, R: Integer;
  C: Char;
begin
  Result := '';
  AStop := 0;
  P := AFrom;
  if P < 1 then
    P := 1;
  repeat
    P := Pos('<' + AName, ABody, P);
    if P = 0 then
      Exit;
    Q := P + Length(AName) + 1;
    if Q > Length(ABody) then
      Exit;
    C := ABody[Q];
    if (C = '>') or (C = '/') or (C = ' ') or (C = #9) or (C = #10) or (C = #13) then
      Break;
    P := Q;
  until False;
  Q := Pos('>', ABody, Q);
  if Q = 0 then
    Exit;
  if ABody[Q - 1] = '/' then
  begin
    AStop := Q + 1;
    Exit;
  end;
  R := Pos('</' + AName + '>', ABody, Q);
  if R = 0 then
    Exit;
  Result := Trim(XmlDecode(Copy(ABody, Q + 1, R - Q - 1)));
  AStop := R + Length(AName) + 3;
end;

{ --- JSON ------------------------------------------------------------------ }

{ A JSON text parsed; nil when it is not JSON. The caller frees it. }
function ParseJson(const ABody: string): TJSONValue;
begin
  try
    Result := TJSONObject.ParseJSONValue(ABody);
  except
    Result := nil;
  end;
end;

{ AValue as an object; nil when it is none. }
function AsObject(AValue: TJSONValue): TJSONObject;
begin
  if AValue is TJSONObject then
    Result := TJSONObject(AValue)
  else
    Result := nil;
end;

{ The text of a JSON value: a string's, or a number's digits; '' for
  anything else (nil, null, true / false, an object, an array). A number is
  asked for its own text first: in Delphi TJSONString's Value gave nothing
  for one (zip 779 - every number of the answers read as 0). }
function ValueText(AValue: TJSONValue): string;
begin
  if AValue is TJSONNumber then
    Result := TJSONNumber(AValue).ToString
  else if AValue is TJSONString then
    Result := TJSONString(AValue).Value
  else
    Result := '';
end;

{ The text of member AName of AObj (ValueText); '' when there is none. }
function JStr(AObj: TJSONObject; const AName: string): string;
begin
  if AObj = nil then
    Result := ''
  else
    Result := ValueText(AObj.GetValue(AName));
end;

{ Member AName of AObj as a whole number; 0 when it is none. }
function JInt(AObj: TJSONObject; const AName: string): Int64;
begin
  Result := StrToInt64Def(Trim(JStr(AObj, AName)), 0);
end;

{ Member AName of AObj as an array; nil when it is none. }
function JArr(AObj: TJSONObject; const AName: string): TJSONArray;
var
  V: TJSONValue;
begin
  Result := nil;
  if AObj = nil then
    Exit;
  V := AObj.GetValue(AName);
  if V is TJSONArray then
    Result := TJSONArray(V);
end;

{ Member AName of AObj as an object; nil when it is none. }
function JObj(AObj: TJSONObject; const AName: string): TJSONObject;
begin
  if AObj = nil then
    Result := nil
  else
    Result := AsObject(AObj.GetValue(AName));
end;

{ The strings of array member AName of AObj (numbers as their digits), at
  most AMost of them (0 = all). ACount is how many the array has. }
function JStrings(AObj: TJSONObject; const AName: string; AMost: Integer; out ACount: Integer): TArray<string>;
var
  Arr: TJSONArray;
  I, N: Integer;
begin
  Result := nil;
  ACount := 0;
  Arr := JArr(AObj, AName);
  if Arr = nil then
    Exit;
  ACount := Arr.Count;
  N := 0;
  for I := 0 to Arr.Count - 1 do
  begin
    if (AMost > 0) and (N >= AMost) then
      Break;
    if (Arr.Items[I] is TJSONString) or (Arr.Items[I] is TJSONNumber) then
    begin
      SetLength(Result, N + 1);
      Result[N] := ValueText(Arr.Items[I]);
      Inc(N);
    end;
  end;
end;

{ How many elements array member AName of AObj has; 0 when it is none. }
function JCount(AObj: TJSONObject; const AName: string): Integer;
var
  Arr: TJSONArray;
begin
  Arr := JArr(AObj, AName);
  if Arr = nil then
    Result := 0
  else
    Result := Arr.Count;
end;

{ A JSON array of strings. }
function StringsJson(const AValues: TArray<string>): TJSONArray;
var
  I: Integer;
begin
  Result := TJSONArray.Create;
  for I := 0 to Length(AValues) - 1 do
    Result.Add(AValues[I]);
end;

{ --- files ----------------------------------------------------------------- }

{ A file's text, read as UTF-8 (a byte order mark left out). }
function ReadUtf8(const AFileName: string): string;
begin
  Result := TEncoding.UTF8.GetString(TFile.ReadAllBytes(AFileName));
  if (Result <> '') and (Result[1] = #$FEFF) then
    Delete(Result, 1, 1);
end;

{ Writes a text as UTF-8 with no byte order mark. }
procedure WriteUtf8(const AFileName, AText: string);
begin
  TFile.WriteAllBytes(AFileName, TEncoding.UTF8.GetBytes(AText));
end;

{ --- TPublicFetcher -------------------------------------------------------- }

constructor TPublicFetcher.Create(const ACacheDir, AAgent: string);
begin
  inherited Create;
  FCacheDir := ACacheDir;
  FAgent := AAgent;
  FDelayMs := PUBLIC_DELAY_MS;
  if FCacheDir <> '' then
    ForceDirectories(FCacheDir);
end;

function TPublicFetcher.CacheFile(const AUrl: string): string;
begin
  if FCacheDir = '' then
    Result := ''
  else
    Result := TPath.Combine(FCacheDir, LowerCase(THashMD5.GetHashString(AUrl)) + '.txt');
end;

procedure TPublicFetcher.Log(const AText: string);
var
  Proc: TPublicLogProc;
begin
  Proc := FOnLog;
  if Assigned(Proc) then
    Proc(AText);
end;

function TPublicFetcher.Get(const AUrl: string; out AText: string): Boolean;
var
  Kept: string;
  Client: THTTPClient;
  Resp: IHTTPResponse;
  Attempt, Status: Integer;
begin
  AText := '';
  FLastError := '';
  Kept := CacheFile(AUrl);
  if (not FRefresh) and (Kept <> '') and TFile.Exists(Kept) then
  begin
    AText := ReadUtf8(Kept);
    Inc(FFromCache);
    Log(Format('cache %d bytes  %s', [Length(AText), AUrl]));
    Exit(True);
  end;
  Result := False;
  for Attempt := 1 to 2 do
  begin
    if Attempt = 1 then
    begin
      if FDelayMs > 0 then
        Sleep(FDelayMs);
    end
    else
      Sleep(PUBLIC_RETRY_MS);
    Status := 0;
    try
      Client := THTTPClient.Create;
      try
        Client.UserAgent := FAgent;
        Client.ConnectionTimeout := PUBLIC_TIMEOUT_MS;
        Client.ResponseTimeout := PUBLIC_TIMEOUT_MS;
        Resp := Client.Get(AUrl);
        Status := Resp.StatusCode;
        if Status = 200 then
          AText := Resp.ContentAsString(TEncoding.UTF8);
        Resp := nil;
      finally
        Client.Free;
      end;
    except
      on E: Exception do
        FLastError := E.ClassName + ': ' + E.Message;
    end;
    if Status <> 0 then
      Log(Format('HTTP %d, %d characters  %s', [Status, Length(AText), AUrl]))
    else
      Log(Format('failed (%s)  %s', [FLastError, AUrl]));
    if (Status = 200) or (Status = 404) then
    begin
      Inc(FFetched);
      FLastError := '';
      if Kept <> '' then
        WriteUtf8(Kept, AText);
      Exit(True);
    end;
    if Status <> 0 then
      FLastError := Format('HTTP %d', [Status]);
  end;
end;

{ A file's size, bytes; -1 when it cannot be opened. }
function FileBytes(const AFileName: string): Int64;
var
  Stream: TFileStream;
begin
  Result := -1;
  try
    Stream := TFileStream.Create(AFileName, fmOpenRead or fmShareDenyNone);
    try
      Result := Stream.Size;
    finally
      Stream.Free;
    end;
  except
    on E: Exception do
      Result := -1;
  end;
end;

function TPublicFetcher.GetFile(const AUrl, AFileName: string; AExpect: Int64; out ABytes: Int64;
  out AKept: Boolean): Boolean;
var
  Part: string;
  Client: THTTPClient;
  Resp: IHTTPResponse;
  Stream: TFileStream;
  Attempt, Status: Integer;
  Have: Int64;
begin
  Result := False;
  AKept := False;
  FLastError := '';
  ABytes := 0;
  if TFile.Exists(AFileName) then
  begin
    ABytes := FileBytes(AFileName);
    if (ABytes > 0) and ((AExpect <= 0) or (ABytes = AExpect)) then
    begin
      AKept := True;
      Inc(FFilesKept);
      Log(Format('there %d bytes  %s', [ABytes, AFileName]));
      Exit(True);
    end;
  end;
  Part := AFileName + '.part';
  for Attempt := 1 to 3 do
  begin
    if Attempt = 1 then
    begin
      if FDelayMs > 0 then
        Sleep(FDelayMs);
    end
    else
      Sleep(PUBLIC_RETRY_MS);
    // a part from a run broken off (or the try before) is gone on with,
    // when the whole size is known and the part is short of it
    Have := 0;
    if TFile.Exists(Part) then
    begin
      Have := FileBytes(Part);
      if (AExpect <= 0) or (Have <= 0) or (Have >= AExpect) then
      begin
        System.SysUtils.DeleteFile(Part);
        Have := 0;
      end;
    end;
    Status := 0;
    ABytes := 0;
    try
      if Have > 0 then
        Stream := TFileStream.Create(Part, fmOpenReadWrite or fmShareDenyWrite)
      else
        Stream := TFileStream.Create(Part, fmCreate);
      try
        Client := THTTPClient.Create;
        try
          Client.UserAgent := FAgent;
          Client.ConnectionTimeout := PUBLIC_TIMEOUT_MS;
          Client.ResponseTimeout := PUBLIC_TIMEOUT_MS;
          if Have > 0 then
          begin
            Stream.Seek(Have, soBeginning);
            Resp := Client.GetRange(AUrl, Have, -1, Stream);
          end
          else
            Resp := Client.Get(AUrl, Stream);
          Status := Resp.StatusCode;
          Resp := nil;
        finally
          Client.Free;
        end;
        ABytes := Stream.Size;
      finally
        Stream.Free;
      end;
    except
      on E: Exception do
        FLastError := E.ClassName + ': ' + E.Message;
    end;
    if Status <> 0 then
      Log(Format('HTTP %d, %d bytes (from %d)  %s', [Status, ABytes, Have, AUrl]))
    else
      Log(Format('failed (%s)  %s', [FLastError, AUrl]));
    // the connection broke: what came stays in the part, the next try goes on from it
    if Status = 0 then
      Continue;
    if (Have > 0) and (Status <> 206) then
    begin
      // the server did not go on from the part (200 = the whole file again, 416 = no such range): from the start
      FLastError := Format('HTTP %d to a request for the rest', [Status]);
      System.SysUtils.DeleteFile(Part);
      Continue;
    end;
    if (Status <> 200) and (Status <> 206) then
    begin
      FLastError := Format('HTTP %d', [Status]);
      System.SysUtils.DeleteFile(Part);
      // a 404 does not change by asking again
      if Status = 404 then
        Break;
      Continue;
    end;
    if ABytes <= 0 then
      FLastError := 'an empty file'
    else if (AExpect > 0) and (ABytes < AExpect) then
    begin
      // cut short: the part is kept and gone on with
      FLastError := Format('%d bytes came, %d expected', [ABytes, AExpect]);
      Continue;
    end
    else if (AExpect > 0) and (ABytes > AExpect) then
      FLastError := Format('%d bytes came, %d expected', [ABytes, AExpect])
    else
    begin
      // the old file goes only when the new one is there to take its place
      if TFile.Exists(Part) and TFile.Exists(AFileName) then
        System.SysUtils.DeleteFile(AFileName);
      if not RenameFile(Part, AFileName) then
      begin
        FLastError := 'the file could not be put in place';
        Break;
      end;
      FLastError := '';
      Inc(FFilesFetched);
      Inc(FBytesFetched, ABytes - Have);
      Exit(True);
    end;
    // wrong, not short: nothing of it is of use
    System.SysUtils.DeleteFile(Part);
  end;
  // a short part is left for the next run to go on from
  ABytes := 0;
end;

{ --- the lookups ----------------------------------------------------------- }

{ Adds a line to a book's Errors. }
procedure AddError(var ABook: TPublicBook; const AText: string);
begin
  SetLength(ABook.Errors, Length(ABook.Errors) + 1);
  ABook.Errors[Length(ABook.Errors) - 1] := AText;
end;

{ Counts a Gutenberg number a recording names: AIds are the numbers so far,
  ACites how many recordings name each. }
procedure CiteText(var AIds, ACites: TArray<Integer>; AId, ACount: Integer);
var
  I: Integer;
begin
  for I := 0 to Length(AIds) - 1 do
    if AIds[I] = AId then
    begin
      Inc(ACites[I], ACount);
      Exit;
    end;
  SetLength(AIds, Length(AIds) + 1);
  SetLength(ACites, Length(AIds));
  AIds[Length(AIds) - 1] := AId;
  ACites[Length(AIds) - 1] := ACount;
end;

{ True when recording A comes before B: more downloads first, then the
  older project. }
function RecordingBefore(const A, B: TPublicRecording): Boolean;
begin
  if A.Downloads <> B.Downloads then
    Result := A.Downloads > B.Downloads
  else
    Result := A.Id < B.Id;
end;

{ Sorts recordings, most downloaded first. }
procedure SortRecordings(var AList: TArray<TPublicRecording>);
var
  I, J: Integer;
  T: TPublicRecording;
begin
  for I := 1 to Length(AList) - 1 do
  begin
    T := AList[I];
    J := I - 1;
    while (J >= 0) and RecordingBefore(T, AList[J]) do
    begin
      AList[J + 1] := AList[J];
      Dec(J);
    end;
    AList[J + 1] := T;
  end;
end;

{ Sorts texts, most downloaded first, then the lower number. }
procedure SortTexts(var AList: TArray<TPublicText>);
var
  I, J: Integer;
  T: TPublicText;
begin
  for I := 1 to Length(AList) - 1 do
  begin
    T := AList[I];
    J := I - 1;
    while (J >= 0) and ((T.Downloads30 > AList[J].Downloads30) or
      ((T.Downloads30 = AList[J].Downloads30) and (T.Id < AList[J].Id))) do
    begin
      AList[J + 1] := AList[J];
      Dec(J);
    end;
    AList[J + 1] := T;
  end;
end;

{ A word as a part's number: digits, or a Roman numeral up to xxxix; 0
  when it is neither. }
function PartNumberOf(const AWord: string): Integer;
var
  I, V, Prev, Total: Integer;
begin
  Result := 0;
  if AWord = '' then
    Exit;
  if CharInSet(AWord[1], ['0'..'9']) then
  begin
    if Length(AWord) <= 3 then
      Result := StrToIntDef(AWord, 0);
    Exit;
  end;
  if Length(AWord) > 6 then
    Exit;
  Total := 0;
  Prev := 0;
  for I := Length(AWord) downto 1 do
  begin
    case AWord[I] of
      'i': V := 1;
      'v': V := 5;
      'x': V := 10;
    else
      Exit;
    end;
    if V < Prev then
      Dec(Total, V)
    else
      Inc(Total, V);
    Prev := V;
  end;
  if (Total >= 1) and (Total <= 39) then
    Result := Total;
end;

{ Reads which part of a work a title names ("Vol. 1", "Book 02", "tome
  3", "Tomo IV"): AKind is 'volume', 'book' or 'part', ANumber the part;
  '' and 0 for a whole work. }
procedure ReadPart(const ATitle: string; out AKind: string; out ANumber: Integer);
var
  Words, W, Next: string;
  P, Q, I: Integer;
begin
  AKind := '';
  ANumber := 0;
  Words := PublicNorm(ATitle) + ' ';
  P := 1;
  while P <= Length(Words) do
  begin
    Q := Pos(' ', Words, P);
    if Q = 0 then
      Break;
    W := Copy(Words, P, Q - P);
    P := Q + 1;
    for I := 0 to Length(PART_WORDS) - 1 do
      if PART_WORDS[I] = W then
      begin
        Q := Pos(' ', Words, P);
        if Q = 0 then
          Exit;
        Next := Copy(Words, P, Q - P);
        if PartNumberOf(Next) > 0 then
        begin
          ANumber := PartNumberOf(Next);
          if (W = 'book') or (W = 'buch') then
            AKind := 'book'
          else if W = 'part' then
            AKind := 'part'
          else
            AKind := 'volume';
          Exit;
        end;
      end;
  end;
end;

{ One LibriVox project as a recording of a book whose title it matches
  (AMatch). }
function RecordingOf(AProject: TJSONObject; const AMatch, AOriginal: string): TPublicRecording;
var
  Arr, Rds: TJSONArray;
  O: TJSONObject;
  I, J, A, B, N: Integer;
  Readers: TStringList;
  Person: string;
begin
  Result := Default(TPublicRecording);
  Result.Id := JInt(AProject, 'id');
  Result.Title := JStr(AProject, 'title');
  Result.Url := JStr(AProject, 'url_librivox');
  Result.Match := AMatch;
  Result.Language := JStr(AProject, 'language');
  Result.OriginalLanguage := (AOriginal <> '') and SameText(Result.Language, AOriginal);
  Result.Version := 1;
  if FindVersion(Result.Title, A, B, N) then
    Result.Version := N;
  Result.Dramatic := Pos('dramatic', LowerCase(Result.Title)) > 0;
  Arr := JArr(AProject, 'genres');
  if Arr <> nil then
    for I := 0 to Arr.Count - 1 do
      if Pos('dramatic', LowerCase(JStr(AsObject(Arr.Items[I]), 'name'))) > 0 then
        Result.Dramatic := True;
  ReadPart(Result.Title, Result.PartKind, Result.PartNumber);
  Result.Part := Result.PartNumber > 0;
  Readers := TStringList.Create;
  try
    Readers.Sorted := True;
    Readers.Duplicates := dupIgnore;
    Arr := JArr(AProject, 'sections');
    if Arr <> nil then
      for I := 0 to Arr.Count - 1 do
      begin
        Rds := JArr(AsObject(Arr.Items[I]), 'readers');
        if Rds <> nil then
          for J := 0 to Rds.Count - 1 do
          begin
            Person := JStr(AsObject(Rds.Items[J]), 'reader_id');
            if Person <> '' then
              Readers.Add(Person);
          end;
      end;
    Result.Readers := Readers.Count;
    if Readers.Count = 1 then
      Result.ReaderId := Readers[0];
  finally
    Readers.Free;
  end;
  Result.Solo := Result.Readers = 1;
  Result.Sections := JInt(AProject, 'num_sections');
  Result.Seconds := JInt(AProject, 'totaltimesecs');
  Arr := JArr(AProject, 'translators');
  if Arr <> nil then
    for I := 0 to Arr.Count - 1 do
    begin
      O := AsObject(Arr.Items[I]);
      Person := Trim(JStr(O, 'first_name') + ' ' + JStr(O, 'last_name'));
      if Person <> '' then
      begin
        SetLength(Result.Translators, Length(Result.Translators) + 1);
        Result.Translators[Length(Result.Translators) - 1] := Person;
      end;
    end;
  Result.TextSource := JStr(AProject, 'url_text_source');
  Result.GutenbergId := GutenbergIdOf(Result.TextSource);
  Result.ArchiveId := ArchiveIdOf(JStr(AProject, 'url_iarchive'));
  Result.Finished := (Result.Seconds > 0) and (Result.ArchiveId <> '');
  Result.Downloads := -1;
end;

{ LibriVox: the author's projects, those of the book's title kept. AIds and
  ACites gather the Gutenberg texts the recordings name. }
procedure FindRecordings(AFetcher: TPublicFetcher; var ABook: TPublicBook; var AIds, ACites: TArray<Integer>);
var
  Wanted, Family, Original, Body, How: string;
  Root: TJSONValue;
  Projects, Authors: TJSONArray;
  P: TJSONObject;
  I, J: Integer;
  ByAuthor: Boolean;
  R: TPublicRecording;
begin
  Wanted := PublicNorm(ABook.Title);
  Family := LastWord(PublicNorm(ABook.Author));
  if (Wanted = '') or (Family = '') then
    Exit;
  Original := LanguageName(ABook.Language);
  if not AFetcher.Get(LIBRIVOX_URL + '?author=' + PublicUrlEncode(LastWord(ABook.Author)) +
    '&format=json&extended=1&limit=500', Body) then
  begin
    AddError(ABook, 'LibriVox: ' + AFetcher.LastError);
    Exit;
  end;
  // a 404 = LibriVox has nothing of that author
  if Body = '' then
    Exit;
  Root := ParseJson(Body);
  try
    Projects := JArr(AsObject(Root), 'books');
    if Projects = nil then
    begin
      AddError(ABook, 'LibriVox: the answer is not a list of books');
      Exit;
    end;
    for I := 0 to Projects.Count - 1 do
    begin
      P := AsObject(Projects.Items[I]);
      if P = nil then
        Continue;
      ByAuthor := False;
      Authors := JArr(P, 'authors');
      if Authors <> nil then
        for J := 0 to Authors.Count - 1 do
          if HasWord(PublicNorm(JStr(AsObject(Authors.Items[J]), 'last_name')), Family) then
            ByAuthor := True;
      if not ByAuthor then
        Continue;
      How := PublicMatch(JStr(P, 'title'), Wanted);
      if How = '' then
        Continue;
      R := RecordingOf(P, How, Original);
      SetLength(ABook.Recordings, Length(ABook.Recordings) + 1);
      ABook.Recordings[Length(ABook.Recordings) - 1] := R;
      // only a finished recording makes its text worth asking for
      if R.Finished and (R.GutenbergId > 0) then
        CiteText(AIds, ACites, R.GutenbergId, 1);
    end;
  finally
    Root.Free;
  end;
end;

{ The Internet Archive: the downloads of the book's recordings, some
  PUBLIC_ARCHIVE_CHUNK of them a request. }
procedure FindDownloads(AFetcher: TPublicFetcher; var ABook: TPublicBook);
var
  First, I, N: Integer;
  Query, Body, Id: string;
  Root: TJSONValue;
  Docs: TJSONArray;
  D: TJSONObject;
  J: Integer;
begin
  First := 0;
  while First < Length(ABook.Recordings) do
  begin
    Query := '';
    N := 0;
    I := First;
    while (I < Length(ABook.Recordings)) and (N < PUBLIC_ARCHIVE_CHUNK) do
    begin
      if ABook.Recordings[I].ArchiveId <> '' then
      begin
        if Query <> '' then
          Query := Query + ' OR ';
        Query := Query + ABook.Recordings[I].ArchiveId;
        Inc(N);
      end;
      Inc(I);
    end;
    First := I;
    if N = 0 then
      Continue;
    if not AFetcher.Get(ARCHIVE_URL + '?q=' + PublicUrlEncode('identifier:(' + Query + ')') +
      '&fl%5B%5D=identifier&fl%5B%5D=downloads&rows=100&output=json', Body) then
    begin
      AddError(ABook, 'Internet Archive: ' + AFetcher.LastError);
      Continue;
    end;
    Root := ParseJson(Body);
    try
      Docs := JArr(JObj(AsObject(Root), 'response'), 'docs');
      if Docs = nil then
      begin
        AddError(ABook, 'Internet Archive: the answer has no list');
        Continue;
      end;
      for J := 0 to Docs.Count - 1 do
      begin
        D := AsObject(Docs.Items[J]);
        Id := JStr(D, 'identifier');
        if (Id = '') or (JStr(D, 'downloads') = '') then
          Continue;
        for I := 0 to Length(ABook.Recordings) - 1 do
          if SameText(ABook.Recordings[I].ArchiveId, Id) then
            ABook.Recordings[I].Downloads := JInt(D, 'downloads');
      end;
    finally
      Root.Free;
    end;
  end;
end;

{ One Project Gutenberg text from its catalogue record. False when
  Gutenberg has no such record or could not be asked (an error line then). }
function TextOf(AFetcher: TPublicFetcher; var ABook: TPublicBook; AId: Integer; out AText: TPublicText): Boolean;
var
  Body, Block, Person, Lang: string;
  P, Q, Stop: Integer;
begin
  Result := False;
  AText := Default(TPublicText);
  AText.Id := AId;
  AText.Url := Format('%sebooks/%d', [GUTENBERG_URL, AId]);
  AText.Epub := Format('%sebooks/%d.epub3.images', [GUTENBERG_URL, AId]);
  AText.Downloads30 := -1;
  if not AFetcher.Get(Format('%scache/epub/%d/pg%d.rdf', [GUTENBERG_URL, AId, AId]), Body) then
  begin
    AddError(ABook, Format('Project Gutenberg %d: %s', [AId, AFetcher.LastError]));
    Exit;
  end;
  if Pos('<pgterms:ebook', Body) = 0 then
    Exit;
  AText.Title := OneSpaced(XmlTag(Body, 'dcterms:title', 1, Stop));
  AText.Rights := OneSpaced(XmlTag(Body, 'dcterms:rights', 1, Stop));
  AText.Issued := XmlTag(Body, 'dcterms:issued', 1, Stop);
  Person := XmlTag(Body, 'pgterms:downloads', 1, Stop);
  if Stop > 0 then
    AText.Downloads30 := StrToInt64Def(Person, -1);
  AText.Translated := Pos('<marcrel:trl', Body) > 0;
  // the languages: <rdf:value rdf:datatype=".../RFC4646">en</rdf:value>
  P := Pos('RFC4646">', Body);
  while P > 0 do
  begin
    Q := Pos('<', Body, P);
    if Q = 0 then
      Break;
    Lang := LowerCase(Trim(Copy(Body, P + 9, Q - P - 9)));
    if Lang <> '' then
    begin
      SetLength(AText.Languages, Length(AText.Languages) + 1);
      AText.Languages[Length(AText.Languages) - 1] := Lang;
      if SameText(Lang, Trim(ABook.Language)) then
        AText.OriginalLanguage := True;
    end;
    P := Pos('RFC4646">', Body, Q);
  end;
  // the authors: the first name of every <dcterms:creator>
  P := Pos('<dcterms:creator', Body);
  while P > 0 do
  begin
    Q := Pos('</dcterms:creator>', Body, P);
    if Q = 0 then
      Break;
    Block := Copy(Body, P, Q - P);
    Person := XmlTag(Block, 'pgterms:name', 1, Stop);
    if Person <> '' then
    begin
      SetLength(AText.Authors, Length(AText.Authors) + 1);
      AText.Authors[Length(AText.Authors) - 1] := Person;
    end;
    P := Pos('<dcterms:creator', Body, Q);
  end;
  AText.Match := PublicMatch(AText.Title, PublicNorm(ABook.Title));
  if AText.Match = '' then
    AText.Match := MATCH_OTHER;
  Result := True;
end;

{ Project Gutenberg: the texts the finished recordings name, each from its
  catalogue record; then only the matches are kept - the finished
  recordings whose text was found - and the others counted. }
procedure FindTexts(AFetcher: TPublicFetcher; var ABook: TPublicBook; var AIds, ACites: TArray<Integer>);
var
  I, K: Integer;
  T: TPublicText;
  Kept: TArray<TPublicRecording>;
  Found: Boolean;
begin
  for I := 0 to Length(AIds) - 1 do
  begin
    if I >= PUBLIC_MAX_TEXTS then
      Break;
    if not TextOf(AFetcher, ABook, AIds[I], T) then
      Continue;
    T.Recordings := ACites[I];
    SetLength(ABook.Texts, Length(ABook.Texts) + 1);
    ABook.Texts[Length(ABook.Texts) - 1] := T;
  end;
  SortTexts(ABook.Texts);
  // only the matches stay; what is left out is counted
  ABook.NotFinished := 0;
  ABook.NoText := 0;
  Kept := nil;
  for I := 0 to Length(ABook.Recordings) - 1 do
  begin
    Found := False;
    if ABook.Recordings[I].GutenbergId > 0 then
      for K := 0 to Length(ABook.Texts) - 1 do
        if ABook.Texts[K].Id = ABook.Recordings[I].GutenbergId then
          Found := True;
    if not ABook.Recordings[I].Finished then
      Inc(ABook.NotFinished)
    else if not Found then
      Inc(ABook.NoText)
    else
    begin
      SetLength(Kept, Length(Kept) + 1);
      Kept[Length(Kept) - 1] := ABook.Recordings[I];
    end;
  end;
  ABook.Recordings := Kept;
  ABook.Matched := Length(Kept) > 0;
end;

{ Open Library: the work with the book's title that has the most editions;
  when no title fits, one that names a Gutenberg text found. }
procedure FindRegistry(AFetcher: TPublicFetcher; var ABook: TPublicBook);
var
  Wanted, Body, How: string;
  Root: TJSONValue;
  Docs: TJSONArray;
  D, Best: TJSONObject;
  I, J, K, Count, Editions, BestEditions: Integer;
  Numbers: TArray<string>;
  Confirmed, Titled, BestTitled, BestConfirmed: Boolean;
  BestHow: string;
begin
  Wanted := PublicNorm(ABook.Title);
  if Wanted = '' then
    Exit;
  if not AFetcher.Get(OPEN_LIBRARY_URL + '/search.json?title=' + PublicUrlEncode(ABook.Title) + '&author=' +
    PublicUrlEncode(ABook.Author) + '&limit=10&fields=key,title,author_name,first_publish_year,' +
    'edition_count,isbn,id_project_gutenberg,id_librivox', Body) then
  begin
    AddError(ABook, 'Open Library: ' + AFetcher.LastError);
    Exit;
  end;
  Root := ParseJson(Body);
  try
    Docs := JArr(AsObject(Root), 'docs');
    if Docs = nil then
    begin
      AddError(ABook, 'Open Library: the answer has no list');
      Exit;
    end;
    Best := nil;
    BestEditions := 0;
    BestTitled := False;
    BestConfirmed := False;
    BestHow := '';
    for I := 0 to Docs.Count - 1 do
    begin
      D := AsObject(Docs.Items[I]);
      if D = nil then
        Continue;
      How := PublicMatch(JStr(D, 'title'), Wanted);
      Titled := (How = MATCH_EXACT) or (How = MATCH_EXTENDED);
      Confirmed := False;
      Numbers := JStrings(D, 'id_project_gutenberg', 0, Count);
      for J := 0 to Length(Numbers) - 1 do
        for K := 0 to Length(ABook.Texts) - 1 do
          if StrToIntDef(Trim(Numbers[J]), 0) = ABook.Texts[K].Id then
            Confirmed := True;
      if (How = '') and not Confirmed then
        Continue;
      Editions := JInt(D, 'edition_count');
      // a title that fits before one that does not, then the most editions
      if (Best = nil) or (Titled and not BestTitled) or ((Titled = BestTitled) and (Editions > BestEditions)) then
      begin
        Best := D;
        BestEditions := Editions;
        BestTitled := Titled;
        BestConfirmed := Confirmed;
        BestHow := How;
      end;
    end;
    if Best = nil then
      Exit;
    ABook.Registry := Default(TPublicRegistry);
    ABook.Registry.Found := True;
    ABook.Registry.Source := 'Open Library';
    ABook.Registry.Work := JStr(Best, 'key');
    ABook.Registry.Url := OPEN_LIBRARY_URL + ABook.Registry.Work;
    ABook.Registry.Title := JStr(Best, 'title');
    if BestHow = '' then
      BestHow := MATCH_OTHER;
    ABook.Registry.Match := BestHow;
    ABook.Registry.Authors := JStrings(Best, 'author_name', 0, Count);
    ABook.Registry.FirstPublishYear := JInt(Best, 'first_publish_year');
    ABook.Registry.Editions := BestEditions;
    ABook.Registry.Isbn := JStrings(Best, 'isbn', PUBLIC_MAX_ISBN, Count);
    ABook.Registry.IsbnCount := Count;
    Numbers := JStrings(Best, 'id_project_gutenberg', 0, Count);
    for J := 0 to Length(Numbers) - 1 do
      if StrToIntDef(Trim(Numbers[J]), 0) > 0 then
      begin
        SetLength(ABook.Registry.GutenbergIds, Length(ABook.Registry.GutenbergIds) + 1);
        ABook.Registry.GutenbergIds[Length(ABook.Registry.GutenbergIds) - 1] := StrToIntDef(Trim(Numbers[J]), 0);
      end;
    ABook.Registry.GutenbergConfirmed := BestConfirmed;
    ABook.Registry.LibrivoxCount := JCount(Best, 'id_librivox');
  finally
    Root.Free;
  end;
end;

procedure PublicLookup(AFetcher: TPublicFetcher; var ABook: TPublicBook);
var
  Ids, Cites: TArray<Integer>;
begin
  ABook.Recordings := nil;
  ABook.Texts := nil;
  ABook.Errors := nil;
  ABook.Matched := False;
  ABook.NotFinished := 0;
  ABook.NoText := 0;
  ABook.NotWinning := 0;
  ABook.Winner := Default(TPublicWinner);
  ABook.Registry := Default(TPublicRegistry);
  Ids := nil;
  Cites := nil;
  FindRecordings(AFetcher, ABook, Ids, Cites);
  FindDownloads(AFetcher, ABook);
  SortRecordings(ABook.Recordings);
  FindTexts(AFetcher, ABook, Ids, Cites);
  FindRegistry(AFetcher, ABook);
end;

{ --- the winner ------------------------------------------------------------ }

const
  { A candidate read by one reader. }
  RANK_SOLO = 0;
  { A candidate read by several readers. }
  RANK_READERS = 1;
  { A dramatic reading. }
  RANK_DRAMATIC = 2;

type
  { A complete recording of a book in the contest: one recording of the
    whole work, or a set with every part. }
  TCandidate = record
    { The recordings' places in the book's Recordings, in the parts' order. }
    Recs: TArray<Integer>;
    { The texts they were read from: their numbers, ascending, '+' between. }
    Key: string;
    { RANK_SOLO, RANK_READERS or RANK_DRAMATIC. }
    Rank: Integer;
    { The recordings' downloads added up. }
    Downloads: Int64;
  end;

{ The texts some recordings were read from as a key: their Gutenberg
  numbers, each once, ascending, '+' between. }
function TextKey(const ABook: TPublicBook; const ARecs: TArray<Integer>): string;
var
  Ids: TArray<Integer>;
  I, J, Id, T: Integer;
  Have: Boolean;
begin
  Ids := nil;
  for I := 0 to Length(ARecs) - 1 do
  begin
    Id := ABook.Recordings[ARecs[I]].GutenbergId;
    Have := False;
    for J := 0 to Length(Ids) - 1 do
      if Ids[J] = Id then
        Have := True;
    if not Have then
    begin
      SetLength(Ids, Length(Ids) + 1);
      Ids[Length(Ids) - 1] := Id;
    end;
  end;
  for I := 1 to Length(Ids) - 1 do
  begin
    T := Ids[I];
    J := I - 1;
    while (J >= 0) and (Ids[J] > T) do
    begin
      Ids[J + 1] := Ids[J];
      Dec(J);
    end;
    Ids[J + 1] := T;
  end;
  Result := '';
  for I := 0 to Length(Ids) - 1 do
  begin
    if I > 0 then
      Result := Result + '+';
    Result := Result + IntToStr(Ids[I]);
  end;
end;

{ How many of a book's recordings were read from one of the texts of AKey
  (TextKey's form): a text's votes. }
function KeyVotes(const ABook: TPublicBook; const AKey: string): Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to Length(ABook.Recordings) - 1 do
    if Pos('+' + IntToStr(ABook.Recordings[I].GutenbergId) + '+', '+' + AKey + '+') > 0 then
      Inc(Result);
end;

{ Adds a candidate made of ARecs, unless one with the very same
  recordings is there already. }
procedure AddCandidate(var AList: TArray<TCandidate>; const ABook: TPublicBook; const ARecs: TArray<Integer>;
  ARank: Integer);
var
  I, J: Integer;
  Same: Boolean;
  C: TCandidate;
begin
  for I := 0 to Length(AList) - 1 do
    if Length(AList[I].Recs) = Length(ARecs) then
    begin
      Same := True;
      for J := 0 to Length(ARecs) - 1 do
        if AList[I].Recs[J] <> ARecs[J] then
          Same := False;
      if Same then
        Exit;
    end;
  C := Default(TCandidate);
  C.Recs := Copy(ARecs);
  C.Key := TextKey(ABook, ARecs);
  C.Rank := ARank;
  for I := 0 to Length(ARecs) - 1 do
    if ABook.Recordings[ARecs[I]].Downloads > 0 then
      Inc(C.Downloads, ABook.Recordings[ARecs[I]].Downloads);
  SetLength(AList, Length(AList) + 1);
  AList[Length(AList) - 1] := C;
end;

{ The most downloaded recording of part APart among those of ALanguage
  whose parts are called AKind; -1 when there is none. AReader <> '' takes
  only that solo reader's; ADramatic takes only dramatic readings, else
  none of them. }
function BestPart(const ABook: TPublicBook; const ALanguage, AKind: string; APart: Integer; const AReader: string;
  ADramatic: Boolean): Integer;
var
  I: Integer;
begin
  Result := -1;
  for I := 0 to Length(ABook.Recordings) - 1 do
  begin
    if (ABook.Recordings[I].PartNumber <> APart) or (ABook.Recordings[I].PartKind <> AKind) or
      (ABook.Recordings[I].Language <> ALanguage) or (ABook.Recordings[I].Dramatic <> ADramatic) then
      Continue;
    if (AReader <> '') and (ABook.Recordings[I].ReaderId <> AReader) then
      Continue;
    if (Result < 0) or (ABook.Recordings[I].Downloads > ABook.Recordings[Result].Downloads) then
      Result := I;
  end;
end;

{ A set with every part 1 .. ACount of ALanguage / AKind (BestPart for
  each); nil when a part is missing. }
function PartSet(const ABook: TPublicBook; const ALanguage, AKind: string; ACount: Integer; const AReader: string;
  ADramatic: Boolean): TArray<Integer>;
var
  P, Found: Integer;
begin
  SetLength(Result, ACount);
  for P := 1 to ACount do
  begin
    Found := BestPart(ABook, ALanguage, AKind, P, AReader, ADramatic);
    if Found < 0 then
    begin
      Result := nil;
      Exit;
    end;
    Result[P - 1] := Found;
  end;
end;

{ The candidates a work recorded in parts gives: for every language and
  kind of part, each solo reader's own complete set, the set of the most
  downloaded recording of each part, and the dramatic set. }
procedure AddPartSets(var AList: TArray<TCandidate>; const ABook: TPublicBook);
var
  Seen: TStringList;
  I, J, Count: Integer;
  Group, Reader: string;
  Recs: TArray<Integer>;
  OneReader: Boolean;
begin
  Seen := TStringList.Create;
  try
    for I := 0 to Length(ABook.Recordings) - 1 do
    begin
      if ABook.Recordings[I].PartNumber <= 0 then
        Continue;
      Group := ABook.Recordings[I].Language + '|' + ABook.Recordings[I].PartKind;
      // how many parts the work has: the highest number any recording of the group names
      Count := 0;
      for J := 0 to Length(ABook.Recordings) - 1 do
        if (ABook.Recordings[J].Language = ABook.Recordings[I].Language) and
          (ABook.Recordings[J].PartKind = ABook.Recordings[I].PartKind) and
          (ABook.Recordings[J].PartNumber > Count) then
          Count := ABook.Recordings[J].PartNumber;
      // a solo reader's own set, once for each reader of the group
      Reader := ABook.Recordings[I].ReaderId;
      if (Reader <> '') and (not ABook.Recordings[I].Dramatic) and (Seen.IndexOf(Group + '|' + Reader) < 0) then
      begin
        Seen.Add(Group + '|' + Reader);
        Recs := PartSet(ABook, ABook.Recordings[I].Language, ABook.Recordings[I].PartKind, Count, Reader, False);
        if Recs <> nil then
          AddCandidate(AList, ABook, Recs, RANK_SOLO);
      end;
      if Seen.IndexOf(Group) >= 0 then
        Continue;
      Seen.Add(Group);
      // the most downloaded recording of each part, whoever reads it
      Recs := PartSet(ABook, ABook.Recordings[I].Language, ABook.Recordings[I].PartKind, Count, '', False);
      if Recs <> nil then
      begin
        OneReader := ABook.Recordings[Recs[0]].ReaderId <> '';
        for J := 1 to Length(Recs) - 1 do
          if ABook.Recordings[Recs[J]].ReaderId <> ABook.Recordings[Recs[0]].ReaderId then
            OneReader := False;
        if OneReader then
          AddCandidate(AList, ABook, Recs, RANK_SOLO)
        else
          AddCandidate(AList, ABook, Recs, RANK_READERS);
      end;
      Recs := PartSet(ABook, ABook.Recordings[I].Language, ABook.Recordings[I].PartKind, Count, '', True);
      if Recs <> nil then
        AddCandidate(AList, ABook, Recs, RANK_DRAMATIC);
    end;
  finally
    Seen.Free;
  end;
end;

{ True when candidate A comes before B: a solo reader, then several
  readers, then a dramatic reading; then the more downloaded. }
function CandidateBefore(const A, B: TCandidate): Boolean;
begin
  if A.Rank <> B.Rank then
    Result := A.Rank < B.Rank
  else
    Result := A.Downloads > B.Downloads;
end;

{ What a candidate counts for in --popular: a recording's downloads, a
  set's least downloaded part (so many took all of it). }
function CandidateTaken(const ABook: TPublicBook; const ACandidate: TCandidate): Int64;
var
  I: Integer;
  D: Int64;
begin
  Result := -1;
  for I := 0 to Length(ACandidate.Recs) - 1 do
  begin
    D := ABook.Recordings[ACandidate.Recs[I]].Downloads;
    if D < 0 then
      D := 0;
    if (Result < 0) or (D < Result) then
      Result := D;
  end;
  if Result < 0 then
    Result := 0;
end;

procedure PublicPickWinner(var ABook: TPublicBook; AOnly: Boolean = False);
var
  List, Chosen: TArray<TCandidate>;
  One: TArray<Integer>;
  Kept: TArray<TPublicRecording>;
  KeptTexts: TArray<TPublicText>;
  I, J, K, Votes, BestVotes, Best, Before: Integer;
  C: TCandidate;
  Used: array of Boolean;
  Have: Boolean;
begin
  ABook.Winner := Default(TPublicWinner);
  ABook.NotWinning := 0;
  Before := Length(ABook.Recordings);
  for I := 0 to Length(ABook.Recordings) - 1 do
    ABook.Recordings[I].Winner := False;
  // the candidates: every whole recording, and every complete set of parts
  List := nil;
  SetLength(One, 1);
  for I := 0 to Length(ABook.Recordings) - 1 do
    if ABook.Recordings[I].PartNumber <= 0 then
    begin
      One[0] := I;
      if ABook.Recordings[I].Dramatic then
        AddCandidate(List, ABook, One, RANK_DRAMATIC)
      else if ABook.Recordings[I].Solo then
        AddCandidate(List, ABook, One, RANK_SOLO)
      else
        AddCandidate(List, ABook, One, RANK_READERS);
    end;
  AddPartSets(List, ABook);
  ABook.Winner.Matches := Before;
  if Length(List) = 0 then
  begin
    // only parts of no complete set: nothing wins, nothing is kept
    ABook.NotWinning := Before;
    ABook.Recordings := nil;
    ABook.Texts := nil;
    Exit;
  end;
  // the text most recordings were read from; when two tie, the one with the better candidate
  Best := -1;
  BestVotes := 0;
  if AOnly then
  begin
    // no vote: the most downloaded complete recording, alone
    for I := 0 to Length(List) - 1 do
      if (Best < 0) or (CandidateTaken(ABook, List[I]) > CandidateTaken(ABook, List[Best])) or
        ((CandidateTaken(ABook, List[I]) = CandidateTaken(ABook, List[Best])) and
        CandidateBefore(List[I], List[Best])) then
        Best := I;
    BestVotes := KeyVotes(ABook, List[Best].Key);
    ABook.Winner.Downloads := CandidateTaken(ABook, List[Best]);
    C := List[Best];
    SetLength(List, 1);
    List[0] := C;
    Best := 0;
  end
  else
  for I := 0 to Length(List) - 1 do
  begin
    Votes := KeyVotes(ABook, List[I].Key);
    if (Best < 0) or (Votes > BestVotes) or ((Votes = BestVotes) and CandidateBefore(List[I], List[Best])) then
    begin
      Best := I;
      BestVotes := Votes;
    end;
  end;
  // that text's candidates, the winner first
  Chosen := nil;
  for I := 0 to Length(List) - 1 do
    if List[I].Key = List[Best].Key then
    begin
      SetLength(Chosen, Length(Chosen) + 1);
      Chosen[Length(Chosen) - 1] := List[I];
    end;
  for I := 1 to Length(Chosen) - 1 do
  begin
    C := Chosen[I];
    J := I - 1;
    while (J >= 0) and CandidateBefore(C, Chosen[J]) do
    begin
      Chosen[J + 1] := Chosen[J];
      Dec(J);
    end;
    Chosen[J + 1] := C;
  end;
  ABook.Winner.Found := True;
  ABook.Winner.Votes := BestVotes;
  case Chosen[0].Rank of
    RANK_SOLO: ABook.Winner.Voice := 'solo';
    RANK_READERS: ABook.Winner.Voice := 'readers';
  else
    ABook.Winner.Voice := 'dramatic';
  end;
  SetLength(ABook.Winner.RecordingIds, Length(Chosen[0].Recs));
  for I := 0 to Length(Chosen[0].Recs) - 1 do
  begin
    ABook.Winner.RecordingIds[I] := ABook.Recordings[Chosen[0].Recs[I]].Id;
    ABook.Recordings[Chosen[0].Recs[I]].Winner := True;
  end;
  // keep the recordings of that text's candidates, in the candidates' order, each once
  SetLength(Used, Length(ABook.Recordings));
  for I := 0 to Length(Used) - 1 do
    Used[I] := False;
  Kept := nil;
  for I := 0 to Length(Chosen) - 1 do
    for J := 0 to Length(Chosen[I].Recs) - 1 do
    begin
      K := Chosen[I].Recs[J];
      if Used[K] then
        Continue;
      Used[K] := True;
      SetLength(Kept, Length(Kept) + 1);
      Kept[Length(Kept) - 1] := ABook.Recordings[K];
    end;
  // and the texts they were read from, each with how many of the kept name it
  KeptTexts := nil;
  for I := 0 to Length(ABook.Texts) - 1 do
  begin
    Votes := 0;
    for J := 0 to Length(Kept) - 1 do
      if Kept[J].GutenbergId = ABook.Texts[I].Id then
        Inc(Votes);
    Have := False;
    for J := 0 to Length(Chosen[0].Recs) - 1 do
      if ABook.Recordings[Chosen[0].Recs[J]].GutenbergId = ABook.Texts[I].Id then
        Have := True;
    if not Have then
      Continue;
    SetLength(KeptTexts, Length(KeptTexts) + 1);
    KeptTexts[Length(KeptTexts) - 1] := ABook.Texts[I];
    KeptTexts[Length(KeptTexts) - 1].Recordings := Votes;
    SetLength(ABook.Winner.TextIds, Length(ABook.Winner.TextIds) + 1);
    ABook.Winner.TextIds[Length(ABook.Winner.TextIds) - 1] := ABook.Texts[I].Id;
  end;
  ABook.Recordings := Kept;
  ABook.Texts := KeptTexts;
  ABook.NotWinning := Before - Length(Kept);
end;

function PublicLoadList(const AFileName: string): TArray<TPublicBook>;
var
  Root: TJSONValue;
  List: TJSONArray;
  O: TJSONObject;
  I, N: Integer;
begin
  Result := nil;
  Root := ParseJson(ReadUtf8(AFileName));
  try
    if Root is TJSONArray then
      List := TJSONArray(Root)
    else
      List := JArr(AsObject(Root), 'books');
    if List = nil then
      raise Exception.CreateFmt('%s is not a reading list: no "books" array', [AFileName]);
    N := 0;
    for I := 0 to List.Count - 1 do
    begin
      O := AsObject(List.Items[I]);
      if (O = nil) or (Trim(JStr(O, 'Title')) = '') then
        Continue;
      SetLength(Result, N + 1);
      Result[N] := Default(TPublicBook);
      Result[N].Title := Trim(JStr(O, 'Title'));
      Result[N].Author := Trim(JStr(O, 'Author'));
      Result[N].Language := LowerCase(Trim(JStr(O, 'Language')));
      Result[N].Year := JInt(O, 'Year');
      Result[N].Style := LowerCase(Trim(JStr(O, 'Style')));
      Inc(N);
    end;
  finally
    Root.Free;
  end;
end;

{ A recording as a JSON object. }
function RecordingJson(const R: TPublicRecording): TJSONObject;
begin
  Result := TJSONObject.Create;
  Result.AddPair('id', TJSONNumber.Create(R.Id));
  Result.AddPair('title', R.Title);
  Result.AddPair('url', R.Url);
  Result.AddPair('match', R.Match);
  Result.AddPair('language', R.Language);
  Result.AddPair('originalLanguage', TJSONBool.Create(R.OriginalLanguage));
  Result.AddPair('version', TJSONNumber.Create(R.Version));
  Result.AddPair('dramatic', TJSONBool.Create(R.Dramatic));
  Result.AddPair('part', TJSONBool.Create(R.Part));
  Result.AddPair('readers', TJSONNumber.Create(R.Readers));
  Result.AddPair('solo', TJSONBool.Create(R.Solo));
  Result.AddPair('sections', TJSONNumber.Create(R.Sections));
  Result.AddPair('seconds', TJSONNumber.Create(R.Seconds));
  Result.AddPair('translators', StringsJson(R.Translators));
  Result.AddPair('textSource', R.TextSource);
  Result.AddPair('gutenbergId', TJSONNumber.Create(R.GutenbergId));
  Result.AddPair('archiveId', R.ArchiveId);
  Result.AddPair('downloads', TJSONNumber.Create(R.Downloads));
  Result.AddPair('partNumber', TJSONNumber.Create(R.PartNumber));
  Result.AddPair('reader', R.ReaderId);
  Result.AddPair('winner', TJSONBool.Create(R.Winner));
end;

{ A text as a JSON object. }
function TextJson(const T: TPublicText): TJSONObject;
begin
  Result := TJSONObject.Create;
  Result.AddPair('id', TJSONNumber.Create(T.Id));
  Result.AddPair('title', T.Title);
  Result.AddPair('url', T.Url);
  Result.AddPair('epub', T.Epub);
  Result.AddPair('match', T.Match);
  Result.AddPair('languages', StringsJson(T.Languages));
  Result.AddPair('originalLanguage', TJSONBool.Create(T.OriginalLanguage));
  Result.AddPair('translated', TJSONBool.Create(T.Translated));
  Result.AddPair('authors', StringsJson(T.Authors));
  Result.AddPair('rights', T.Rights);
  Result.AddPair('issued', T.Issued);
  Result.AddPair('downloads30', TJSONNumber.Create(T.Downloads30));
  Result.AddPair('recordings', TJSONNumber.Create(T.Recordings));
end;

{ A registry record as a JSON object. }
function RegistryJson(const G: TPublicRegistry): TJSONObject;
var
  Numbers: TJSONArray;
  I: Integer;
begin
  Result := TJSONObject.Create;
  Result.AddPair('source', G.Source);
  Result.AddPair('work', G.Work);
  Result.AddPair('url', G.Url);
  Result.AddPair('title', G.Title);
  Result.AddPair('match', G.Match);
  Result.AddPair('authors', StringsJson(G.Authors));
  Result.AddPair('firstPublishYear', TJSONNumber.Create(G.FirstPublishYear));
  Result.AddPair('editions', TJSONNumber.Create(G.Editions));
  Result.AddPair('isbnCount', TJSONNumber.Create(G.IsbnCount));
  Result.AddPair('isbn', StringsJson(G.Isbn));
  Numbers := TJSONArray.Create;
  for I := 0 to Length(G.GutenbergIds) - 1 do
    Numbers.AddElement(TJSONNumber.Create(G.GutenbergIds[I]));
  Result.AddPair('gutenbergIds', Numbers);
  Result.AddPair('gutenbergConfirmed', TJSONBool.Create(G.GutenbergConfirmed));
  Result.AddPair('librivoxCount', TJSONNumber.Create(G.LibrivoxCount));
end;

function PublicBookJson(const ABook: TPublicBook): TJSONObject;
var
  Arr: TJSONArray;
  Won: TJSONObject;
  I: Integer;
begin
  Result := TJSONObject.Create;
  Result.AddPair('title', ABook.Title);
  Result.AddPair('author', ABook.Author);
  Result.AddPair('language', ABook.Language);
  Result.AddPair('year', TJSONNumber.Create(ABook.Year));
  Result.AddPair('matched', TJSONBool.Create(ABook.Matched));
  Result.AddPair('notFinished', TJSONNumber.Create(ABook.NotFinished));
  Result.AddPair('noText', TJSONNumber.Create(ABook.NoText));
  Result.AddPair('notWinning', TJSONNumber.Create(ABook.NotWinning));
  if ABook.Winner.Found then
  begin
    Won := TJSONObject.Create;
    Won.AddPair('voice', ABook.Winner.Voice);
    Arr := TJSONArray.Create;
    for I := 0 to Length(ABook.Winner.RecordingIds) - 1 do
      Arr.AddElement(TJSONNumber.Create(ABook.Winner.RecordingIds[I]));
    Won.AddPair('recordings', Arr);
    Arr := TJSONArray.Create;
    for I := 0 to Length(ABook.Winner.TextIds) - 1 do
      Arr.AddElement(TJSONNumber.Create(ABook.Winner.TextIds[I]));
    Won.AddPair('texts', Arr);
    Won.AddPair('votes', TJSONNumber.Create(ABook.Winner.Votes));
    Won.AddPair('matches', TJSONNumber.Create(ABook.Winner.Matches));
    Won.AddPair('downloads', TJSONNumber.Create(ABook.Winner.Downloads));
    Result.AddPair('winner', Won);
  end
  else
    Result.AddPair('winner', TJSONNull.Create);
  Arr := TJSONArray.Create;
  for I := 0 to Length(ABook.Recordings) - 1 do
    Arr.AddElement(RecordingJson(ABook.Recordings[I]));
  Result.AddPair('recordings', Arr);
  Arr := TJSONArray.Create;
  for I := 0 to Length(ABook.Texts) - 1 do
    Arr.AddElement(TextJson(ABook.Texts[I]));
  Result.AddPair('texts', Arr);
  if ABook.Registry.Found then
    Result.AddPair('registry', RegistryJson(ABook.Registry))
  else
    Result.AddPair('registry', TJSONNull.Create);
  Result.AddPair('errors', StringsJson(ABook.Errors));
end;


{ --- the downloads --------------------------------------------------------- }

function PublicSafeName(const AText: string): string;
const
  REFUSED = '\/:*?"<>|';
var
  I: Integer;
  C: Char;
begin
  Result := '';
  for I := 1 to Length(AText) do
  begin
    C := AText[I];
    if (Ord(C) < 32) or (Pos(C, REFUSED) > 0) then
      Continue;
    Result := Result + C;
  end;
  Result := Trim(Result);
  if Length(Result) > 80 then
    Result := Trim(Copy(Result, 1, 80));
  while (Result <> '') and ((Result[Length(Result)] = '.') or (Result[Length(Result)] = ' ')) do
    SetLength(Result, Length(Result) - 1);
  if Result = '' then
    Result := 'book';
end;

{ True when a file name of a site's list can be a file's name here as it
  is: letters, digits, dot, dash, underscore and space only, no dot first. }
function PlainFileName(const AName: string): Boolean;
var
  I: Integer;
  C: Char;
begin
  Result := (AName <> '') and (Length(AName) <= 160) and (AName[1] <> '.');
  for I := 1 to Length(AName) do
  begin
    C := AName[I];
    if not (((C >= 'A') and (C <= 'Z')) or ((C >= 'a') and (C <= 'z')) or ((C >= '0') and (C <= '9')) or
      (C = '.') or (C = '-') or (C = '_') or (C = ' ')) then
      Result := False;
  end;
end;

{ The bit rate a file's name says ("...-48kb...": 48), one of 32, 48, 64,
  96, 128; a number run into it counts by its last two digits ("Part148kb"
  is part 1 at 48); 0 when it says none. }
function NameBitrate(const AName: string): Integer;
var
  L: string;
  P, Q, N: Integer;
begin
  Result := 0;
  L := LowerCase(AName);
  P := Pos('kb', L);
  while P > 0 do
  begin
    Q := P - 1;
    while (Q >= 1) and (L[Q] >= '0') and (L[Q] <= '9') and (P - Q < 5) do
      Dec(Q);
    if Q < P - 1 then
    begin
      N := StrToIntDef(Copy(L, Q + 1, P - Q - 1), 0);
      if (N <> 32) and (N <> 48) and (N <> 64) and (N <> 96) and (N <> 128) then
        N := N mod 100;
      if (N = 32) or (N = 48) or (N = 64) or (N = 96) or (N = 128) then
        Exit(N);
    end;
    P := Pos('kb', L, P + 2);
  end;
end;

{ True when file name A comes before B: letters without case, a run of
  digits as its number ("Part2" before "Part10"). }
function NameBefore(const A, B: string): Boolean;
var
  LA, LB: string;
  I, J, SI, SJ: Integer;
  NA, NB: Int64;
begin
  LA := LowerCase(A);
  LB := LowerCase(B);
  I := 1;
  J := 1;
  while (I <= Length(LA)) and (J <= Length(LB)) do
  begin
    if (LA[I] >= '0') and (LA[I] <= '9') and (LB[J] >= '0') and (LB[J] <= '9') then
    begin
      SI := I;
      while (I <= Length(LA)) and (LA[I] >= '0') and (LA[I] <= '9') and (I - SI < 15) do
        Inc(I);
      SJ := J;
      while (J <= Length(LB)) and (LB[J] >= '0') and (LB[J] <= '9') and (J - SJ < 15) do
        Inc(J);
      NA := StrToInt64Def(Copy(LA, SI, I - SI), 0);
      NB := StrToInt64Def(Copy(LB, SJ, J - SJ), 0);
      if NA <> NB then
        Exit(NA < NB);
    end
    else
    begin
      if LA[I] <> LB[J] then
        Exit(LA[I] < LB[J]);
      Inc(I);
      Inc(J);
    end;
  end;
  Result := (Length(LA) - I) < (Length(LB) - J);
end;

{ The .m4b files of an Internet Archive item (archive.org/metadata/<id>),
  in their names' order; when the names say two bit rates (the same
  audio twice), only the one with the most files - the higher when even.
  AFiles have Url, FileName (the name alone) and Bytes. False with AError
  when the item could not be asked or has none. }
function AudioFilesOf(AFetcher: TPublicFetcher; const AArchiveId: string; out AFiles: TArray<TPublicFile>;
  out AError: string): Boolean;
var
  Body, Name: string;
  Root: TJSONValue;
  List: TJSONArray;
  O: TJSONObject;
  F: TPublicFile;
  All: TArray<TPublicFile>;
  I, J, Rate, Best, BestCount, N: Integer;
begin
  AFiles := nil;
  AError := '';
  Result := False;
  if AArchiveId = '' then
  begin
    AError := 'the recording has no Internet Archive item';
    Exit;
  end;
  if not AFetcher.Get('https://archive.org/metadata/' + PublicUrlEncode(AArchiveId), Body) then
  begin
    AError := 'the Internet Archive item ' + AArchiveId + ': ' + AFetcher.LastError;
    Exit;
  end;
  All := nil;
  Root := ParseJson(Body);
  try
    if Root is TJSONObject then
    begin
      List := JArr(TJSONObject(Root), 'files');
      if List <> nil then
        for I := 0 to List.Count - 1 do
        begin
          if not (List.Items[I] is TJSONObject) then
            Continue;
          O := TJSONObject(List.Items[I]);
          Name := JStr(O, 'name');
          if not SameText(ExtractFileExt(Name), '.m4b') then
            Continue;
          // a name of the site's is a file's name here only when it is plain
          if not PlainFileName(Name) then
            Continue;
          F := Default(TPublicFile);
          F.FileName := Name;
          F.Url := 'https://archive.org/download/' + PublicUrlEncode(AArchiveId) + '/' + PublicUrlEncode(Name);
          F.Bytes := JInt(O, 'size');
          SetLength(All, Length(All) + 1);
          All[Length(All) - 1] := F;
        end;
    end;
  finally
    Root.Free;
  end;
  // two bit rates: the one with the most files, the higher when even
  Best := 0;
  BestCount := 0;
  N := 0;
  for I := 0 to Length(All) - 1 do
  begin
    Rate := NameBitrate(All[I].FileName);
    if Rate = 0 then
      Continue;
    N := 0;
    for J := 0 to Length(All) - 1 do
      if NameBitrate(All[J].FileName) = Rate then
        Inc(N);
    if (N > BestCount) or ((N = BestCount) and (Rate > Best)) then
    begin
      Best := Rate;
      BestCount := N;
    end;
  end;
  for I := 0 to Length(All) - 1 do
  begin
    Rate := NameBitrate(All[I].FileName);
    if (Rate <> 0) and (Rate <> Best) then
      Continue;
    SetLength(AFiles, Length(AFiles) + 1);
    AFiles[Length(AFiles) - 1] := All[I];
  end;
  for I := 1 to Length(AFiles) - 1 do
  begin
    F := AFiles[I];
    J := I - 1;
    while (J >= 0) and NameBefore(F.FileName, AFiles[J].FileName) do
    begin
      AFiles[J + 1] := AFiles[J];
      Dec(J);
    end;
    AFiles[J + 1] := F;
  end;
  if Length(AFiles) = 0 then
    AError := 'the Internet Archive item ' + AArchiveId + ' has no .m4b file'
  else
    Result := True;
end;

{ A size in words: "286 MB", "466 KB". }
function SizeText(ABytes: Int64): string;
begin
  if ABytes >= 10 * 1024 * 1024 then
    Result := Format('%d MB', [ABytes div (1024 * 1024)])
  else if ABytes >= 1024 then
    Result := Format('%d KB', [ABytes div 1024])
  else
    Result := Format('%d bytes', [ABytes]);
end;

{ True when a file begins as a ZIP does (an EPUB is one). }
function BeginsAsZip(const AFileName: string): Boolean;
var
  Stream: TFileStream;
  Head: array[0..1] of Byte;
begin
  Result := False;
  try
    Stream := TFileStream.Create(AFileName, fmOpenRead or fmShareDenyNone);
    try
      if Stream.Read(Head, 2) = 2 then
        Result := (Head[0] = Ord('P')) and (Head[1] = Ord('K'));
    finally
      Stream.Free;
    end;
  except
    on E: Exception do
      Result := False;
  end;
end;

function PublicDownload(AFetcher: TPublicFetcher; const ABook: TPublicBook; const AFolder: string;
  AOnLine: TPublicLogProc): TArray<TPublicJob>;
var
  Folder, Safe, Why: string;
  Job: TPublicJob;
  F: TPublicFile;
  Audio: TArray<TPublicFile>;
  T, R, K: Integer;

  // adds F (FileName the whole path) to Job.Files, to be fetched
  procedure Take(const AKind: string);
  begin
    F.Kind := AKind;
    F.Ready := False;
    SetLength(Job.Files, Length(Job.Files) + 1);
    Job.Files[Length(Job.Files) - 1] := F;
  end;

begin
  Result := nil;
  if not ABook.Winner.Found then
    Exit;
  // everything in the one folder, the queue file too
  Folder := ExpandFileName(AFolder);
  Safe := PublicSafeName(ABook.Title);
  ForceDirectories(Folder);
  ForceDirectories(TPath.Combine(Folder, PUBLIC_OUTPUT_FOLDER));
  for T := 0 to Length(ABook.Texts) - 1 do
  begin
    Job := Default(TPublicJob);
    Job.Ready := True;
    if Length(ABook.Texts) > 1 then
      Job.Title := Format('%s (%d of %d)', [ABook.Title, T + 1, Length(ABook.Texts)])
    else
      Job.Title := ABook.Title;
    Job.Style := ABook.Style;
    // the text
    F := Default(TPublicFile);
    F.Url := ABook.Texts[T].Epub;
    if F.Url = '' then
      F.Url := Format('https://www.gutenberg.org/ebooks/%d.epub3.images', [ABook.Texts[T].Id]);
    F.FileName := TPath.Combine(Folder, Format('%s (Gutenberg %d).epub', [Safe, ABook.Texts[T].Id]));
    Job.Book := F.FileName;
    // the output: the book's own name, in the subfolder
    Job.Output := TPath.Combine(TPath.Combine(Folder, PUBLIC_OUTPUT_FOLDER), ExtractFileName(F.FileName));
    Take('epub');
    // the winning recording(s) read from it, in their order
    for R := 0 to Length(ABook.Recordings) - 1 do
    begin
      if (not ABook.Recordings[R].Winner) or (ABook.Recordings[R].GutenbergId <> ABook.Texts[T].Id) then
        Continue;
      if not AudioFilesOf(AFetcher, ABook.Recordings[R].ArchiveId, Audio, Why) then
      begin
        Job.Ready := False;
        if Assigned(AOnLine) then
          AOnLine(Format('    NOT LISTED  recording %d: %s', [ABook.Recordings[R].Id, Why]));
        Continue;
      end;
      for K := 0 to Length(Audio) - 1 do
      begin
        F := Audio[K];
        F.FileName := TPath.Combine(Folder, Audio[K].FileName);
        SetLength(Job.Audio, Length(Job.Audio) + 1);
        Job.Audio[Length(Job.Audio) - 1] := F.FileName;
        Take('m4b');
      end;
    end;
    if Length(Job.Audio) = 0 then
      Job.Ready := False;
    SetLength(Result, Length(Result) + 1);
    Result[Length(Result) - 1] := Job;
  end;
end;

type
  { What the threads of PublicFetchFiles share. }
  TFetchShared = class
  public
    { Guards Next, the counts and the lines told. }
    Lock: TCriticalSection;
    { Every file to fetch, in the jobs' order. }
    Items: TArray<PPublicFile>;
    { The next of Items to take. }
    Next: Integer;
    { Files done so far (fetched, kept or failed). }
    Done: Integer;
    { Files fetched. }
    Fetched: Integer;
    { Files there already. }
    Kept: Integer;
    { Bytes fetched. }
    Bytes: Int64;
    { The User-Agent. }
    Agent: string;
    { Milliseconds waited before a request. }
    DelayMs: Integer;
    { Told a line per file; nil = nobody. }
    OnLine: TPublicLogProc;
    { Each of Items: 0 waiting, 1 being fetched, 2 done. }
    State: TArray<Byte>;
  end;

  { One of PublicFetchFiles' threads: takes the next file until none is left. }
  TFetchThread = class(TThread)
  private
    { The list and the counts. }
    FShared: TFetchShared;
  protected
    { Fetches files with a fetcher of its own. }
    procedure Execute; override;
  public
    { @param(AShared  the list and the counts; the caller's) }
    constructor Create(AShared: TFetchShared);
  end;

constructor TFetchThread.Create(AShared: TFetchShared);
begin
  FShared := AShared;
  inherited Create(False);
end;

procedure TFetchThread.Execute;
var
  Fetcher: TPublicFetcher;
  P: PPublicFile;
  Got, Before, Came: Int64;
  WasKept: Boolean;
  Started: TDateTime;
  Seconds: Double;
  Line, Speed: string;
  N, Index: Integer;
begin
  Index := -1;
  Fetcher := TPublicFetcher.Create('', FShared.Agent);
  try
    Fetcher.DelayMs := FShared.DelayMs;
    while not Terminated do
    begin
      P := nil;
      FShared.Lock.Enter;
      try
        if FShared.Next < Length(FShared.Items) then
        begin
          P := FShared.Items[FShared.Next];
          Index := FShared.Next;
          FShared.State[Index] := 1;
          Inc(FShared.Next);
        end;
      finally
        FShared.Lock.Leave;
      end;
      if P = nil then
        Break;
      Started := Now;
      Before := Fetcher.BytesFetched;
      Got := 0;
      WasKept := False;
      try
        P^.Ready := Fetcher.GetFile(P^.Url, P^.FileName, P^.Bytes, Got, WasKept);
        if not P^.Ready then
          P^.Error := Fetcher.LastError;
        if P^.Ready and (P^.Kind = 'epub') and not BeginsAsZip(P^.FileName) then
        begin
          // an error page in an EPUB's place
          System.SysUtils.DeleteFile(P^.FileName);
          P^.Ready := False;
          P^.Error := 'what came is not an EPUB';
        end;
      except
        on E: Exception do
        begin
          P^.Ready := False;
          P^.Error := E.ClassName + ': ' + E.Message;
        end;
      end;
      P^.Kept := P^.Ready and WasKept;
      if P^.Ready then
        P^.Bytes := Got;
      // what came now: a file gone on with from its part counts only the rest
      Came := Fetcher.BytesFetched - Before;
      Seconds := (Now - Started) * 86400;
      Speed := '';
      if P^.Ready and (not P^.Kept) and (Seconds >= 1) and (Came >= 1024 * 1024) then
        Speed := Format(', %.1f MB/s', [Came / (1024 * 1024) / Seconds]);
      if P^.Ready and (not P^.Kept) and (Came < Got) then
        Speed := Speed + Format(', %d MB of it now', [Came div (1024 * 1024)]);
      FShared.Lock.Enter;
      try
        Inc(FShared.Done);
        FShared.State[Index] := 2;
        N := FShared.Done;
        if P^.Ready and P^.Kept then
          Inc(FShared.Kept)
        else if P^.Ready then
        begin
          Inc(FShared.Fetched);
          Inc(FShared.Bytes, Came);
        end;
        if not P^.Ready then
          Line := Format('    FAILED   %-5s %s: %s', [P^.Kind, ExtractFileName(P^.FileName), P^.Error])
        else if P^.Kept then
          Line := Format('    there    %-5s %8s  %s', [P^.Kind, SizeText(P^.Bytes), ExtractFileName(P^.FileName)])
        else
          Line := Format('    fetched  %-5s %8s  %s', [P^.Kind, SizeText(P^.Bytes), ExtractFileName(P^.FileName)]);
        if Assigned(FShared.OnLine) then
          FShared.OnLine(Format('%s  (%d of %d%s)', [Line, N, Length(FShared.Items), Speed]));
      finally
        FShared.Lock.Leave;
      end;
    end;
  finally
    Fetcher.Free;
  end;
end;

procedure PublicFetchFiles(var AJobs: TArray<TPublicJob>; const AAgent: string; AThreads, ADelayMs: Integer;
  AOnLine: TPublicLogProc; out AFetched, AKept: Integer; out ABytes: Int64);
var
  Shared: TFetchShared;
  Threads: array of TFetchThread;
  I, K, N, Waited: Integer;
  Line: string;
  Part: Int64;
  Finished: Boolean;
begin
  AFetched := 0;
  AKept := 0;
  ABytes := 0;
  N := AThreads;
  if N < 1 then
    N := 1;
  if N > PUBLIC_PARALLEL_MOST then
    N := PUBLIC_PARALLEL_MOST;
  Shared := TFetchShared.Create;
  try
    Shared.Lock := TCriticalSection.Create;
    Shared.Agent := AAgent;
    Shared.DelayMs := ADelayMs;
    Shared.OnLine := AOnLine;
    // the files in place: the jobs' arrays are not resized while the threads run
    for I := 0 to Length(AJobs) - 1 do
      for K := 0 to Length(AJobs[I].Files) - 1 do
      begin
        SetLength(Shared.Items, Length(Shared.Items) + 1);
        Shared.Items[Length(Shared.Items) - 1] := @AJobs[I].Files[K];
      end;
    if N > Length(Shared.Items) then
      N := Length(Shared.Items);
    SetLength(Shared.State, Length(Shared.Items));
    for I := 0 to Length(Shared.State) - 1 do
      Shared.State[I] := 0;
    SetLength(Threads, N);
    for I := 0 to N - 1 do
      Threads[I] := TFetchThread.Create(Shared);
    // while they work: every PUBLIC_STATUS_MS a line of the files coming, by their .part
    Waited := 0;
    repeat
      Sleep(250);
      Inc(Waited, 250);
      Shared.Lock.Enter;
      try
        Finished := Shared.Done >= Length(Shared.Items);
        if (not Finished) and (Waited >= PUBLIC_STATUS_MS) and Assigned(AOnLine) then
        begin
          Waited := 0;
          Line := '';
          for I := 0 to Length(Shared.Items) - 1 do
            if Shared.State[I] = 1 then
            begin
              Part := FileBytes(Shared.Items[I]^.FileName + '.part');
              if Part < 0 then
                Part := 0;
              if Line <> '' then
                Line := Line + ', ';
              if Shared.Items[I]^.Bytes > 0 then
                Line := Line + Format('%s %d%%', [ExtractFileName(Shared.Items[I]^.FileName),
                  Part * 100 div Shared.Items[I]^.Bytes])
              else
                Line := Line + ExtractFileName(Shared.Items[I]^.FileName);
            end;
          AOnLine(Format('    ...      %d of %d done; coming: %s', [Shared.Done, Length(Shared.Items), Line]));
        end;
      finally
        Shared.Lock.Leave;
      end;
    until Finished;
    for I := 0 to N - 1 do
    begin
      Threads[I].WaitFor;
      Threads[I].Free;
    end;
    AFetched := Shared.Fetched;
    AKept := Shared.Kept;
    ABytes := Shared.Bytes;
    Shared.Lock.Free;
  finally
    Shared.Free;
  end;
  // a job is ready when it could be listed and every file is there
  for I := 0 to Length(AJobs) - 1 do
  begin
    if Length(AJobs[I].Audio) = 0 then
      AJobs[I].Ready := False;
    for K := 0 to Length(AJobs[I].Files) - 1 do
      if not AJobs[I].Files[K].Ready then
        AJobs[I].Ready := False;
  end;
end;

function PublicQueueJson(const AJobs: TArray<TPublicJob>; const AModel: string): TJSONObject;
var
  Jobs, Audio: TJSONArray;
  J: TJSONObject;
  I, K: Integer;
begin
  Result := TJSONObject.Create;
  Result.AddPair('epubBuilderQueue', TJSONNumber.Create(1));
  Jobs := TJSONArray.Create;
  Result.AddPair('jobs', Jobs);
  for I := 0 to Length(AJobs) - 1 do
  begin
    if not AJobs[I].Ready then
      Continue;
    J := TJSONObject.Create;
    // names only: the queue file is in the files' folder
    J.AddPair('book', ExtractFileName(AJobs[I].Book));
    J.AddPair('title', AJobs[I].Title);
    Audio := TJSONArray.Create;
    for K := 0 to Length(AJobs[I].Audio) - 1 do
      Audio.Add(ExtractFileName(AJobs[I].Audio[K]));
    J.AddPair('audio', Audio);
    // '' = whisper.cpp's default device; no deviceDescription: none is looked for
    J.AddPair('model', AModel);
    J.AddPair('device', '');
    // a forward slash: both Windows and the Mac take it
    J.AddPair('output', PUBLIC_OUTPUT_FOLDER + '/' + ExtractFileName(AJobs[I].Output));
    J.AddPair('chapters', TJSONBool.Create(True));
    // kept beside the output by a build before, when it was of this audio and
    // this model; a first build finds none
    J.AddPair('useSavedTranscript', TJSONBool.Create(True));
    J.AddPair('cover', '');
    J.AddPair('language', '');
    J.AddPair('style', AJobs[I].Style);
    J.AddPair('state', 'waiting');
    J.AddPair('note', '');
    Jobs.AddElement(J);
  end;
end;

end.
