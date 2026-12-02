{ @abstract(Books and their audiobooks found in folders dropped on the
  builder's window, and paired.)

  Owner, 2026-12-01: "Add a drop target near Job Queue. A user may drag +
  drop a directory from explorer to that drop target. There may be
  subdirectories so scan down. We want to find matching epub and m4b
  files ... If in doubt don't match." @link(TBookScan) walks the folders
  on a thread of its own and reads each EPUB's package (title, authors -
  TEpubBook.CreateHeader) and each .m4b's tags (title, album, artist - the
  MP4 boxes read directly); @link(MatchFind) pairs them.

  THE RULES. Words are compared, not names: lower case, letters and
  digits, number words as digits ("One" = "1"), leading zeros gone, the
  small words (the, of ...) and the audiobook words (unabridged,
  audiobook, m4b ...) left out. A book and an audio file are candidates
  when EVERY word of the book's title (its main title before ':' or ' - ',
  its whole title or its file name - the best of the three) is in the
  audio's names (its tags, file name, folder and the folder above) AND at
  least half of the audio's own title words (its title tag, album, file
  name or folder - the best) are the book's (title, authors, file name,
  folder). A folder holding exactly one book and one audio is a
  candidate with half of either. The score adds both shares (and a
  little for an author named in the audio's names or for the same
  folder). A pair is made only when each is the other's best by a clear
  margin (MATCH_MARGIN) over every other candidate of either - so two
  editions of one title, or "Dune" against "Dune" and "Dune Messiah"
  equally well, stay unmatched for the user.

  Audio in parts: files of one folder whose names differ only in the
  number after part / pt / disc / disk / cd ("Dune Part 1.m4b", "Dune
  Part 2.m4b") are ONE audio, in that number's order; "Book 1" and
  "Book 2" are two books of a series and stay apart. }
unit uBookMatch;

// TEpubBook: W1029 for its two constructors taking a string (CLAUDE.md)
{$WARN DUPLICATE_CTOR_DTOR OFF}

interface

uses
  System.SysUtils, System.Classes;

type
  { What a file found is. }
  TMatchKind = (
    { An EPUB. }
    mkBook,
    { An audiobook (.m4b), one file or its parts. }
    mkAudio);

  { Words of a name (MatchWords). }
  TMatchWords = TArray<string>;

  { A book or an audiobook found. }
  TMatchItem = record
    { Which it is. }
    Kind: TMatchKind;
    { The EPUB; or the audio files, in reading order. }
    Files: TArray<string>;
    { Its title as read (the book's dc:title, the audio's title tag; ''
      when there is none). }
    Title: string;
    { The folder it lies in. }
    Folder: string;
    { The word lists its title may be (the best one counts). }
    Sources: TArray<TMatchWords>;
    { Every word it is known by. }
    Pool: TMatchWords;
    { The book's authors' words (none for audio). }
    Authors: TMatchWords;
  end;

  { Books and audiobooks. }
  TMatchItems = TArray<TMatchItem>;

  { A book and its audiobook. }
  TMatchPair = record
    { The EPUB. }
    Book: TMatchItem;
    { Its audio. }
    Audio: TMatchItem;
    { How sure (MatchFind's score: about 1 .. 2.4). }
    Score: Double;
  end;

  { Pairs found. }
  TMatchPairs = TArray<TMatchPair>;

  { Walks the folders (and takes the files) given, on its own thread:
    every EPUB and .m4b under them, as Items. OnDone is called on the
    main thread when it ends (also when cancelled); the owner frees it
    (FreeOnTerminate is False). }
  TBookScan = class(TThread)
  private
    { The folders and files dropped. }
    FPaths: TArray<string>;
    { What was found. }
    FItems: TMatchItems;
    { Files left out, and why ("name: copy protected ..."). }
    FNotes: TArray<string>;
    { Folders looked in. }
    FFolders: Integer;
    { Files looked at. }
    FFiles: Integer;
    { Called when done. }
    FOnDone: TNotifyEvent;
    { Lists AFolder's books and audio into ABooks / AAudio and goes down
      into its folders. }
    procedure Walk(const AFolder: string; ADepth: Integer; ABooks, AAudio: TStringList);
    { Takes AFile when it is a book or an audiobook. }
    procedure Take(const AFile: string; ABooks, AAudio: TStringList);
    { Calls OnDone (main thread). }
    procedure Done;
  protected
    { The walk, then the books' packages and the audio's tags read. }
    procedure Execute; override;
  public
    { Not started: set OnDone, then Start. }
    constructor Create(const APaths: TArray<string>);
    { What was found. }
    property Items: TMatchItems read FItems;
    { Files left out, and why. }
    property Notes: TArray<string> read FNotes;
    { Folders looked in. }
    property Folders: Integer read FFolders;
    { Called on the main thread when the walk is done. }
    property OnDone: TNotifyEvent read FOnDone write FOnDone;
  end;

{ AText's words: lower case, letters and digits, number words as digits,
  without leading zeros, the small and the audiobook words left out, each
  once. }
function MatchWords(const AText: string): TMatchWords;

{ AFile is an EPUB (by its extension). }
function MatchIsBook(const AFile: string): Boolean;

{ AFile is an audiobook the matching takes (.m4b). }
function MatchIsAudio(const AFile: string): Boolean;

{ The book AFile as an item: its package read (title, authors).
  @param(ANote  why it is left out, when the result is False)
  @returns(False when it cannot be used: not an EPUB, damaged, copy
    protected, or already a read-along book) }
function MatchBook(const AFile: string; out AItem: TMatchItem; out ANote: string): Boolean;

{ The audio AFiles (one file, or a book's parts in order) as an item: the
  first file's tags read. }
function MatchAudio(const AFiles: TArray<string>): TMatchItem;

{ AFiles (audio) as audiobooks: the parts of one (MatchWords' rules: the
  number after part / pt / disc / disk / cd) together in their order, the
  rest one each. }
function MatchAudioGroups(AFiles: TStrings): TArray<TArray<string>>;

{ The pairs sure enough to build (see the unit's rules); they are taken
  out of AItems, which keeps the rest. }
function MatchFind(var AItems: TMatchItems): TMatchPairs;

implementation

uses
  System.Character, System.IOUtils, System.StrUtils, System.Math,
  Epub.Book;

type
  { An MP4 box's type. }
  TBoxType = array[0..3] of Byte;

const
  { Words a title match leaves out (the builder's Big Picture list
    leaves out the same). }
  SMALL_WORDS: array[0..7] of string = ('the', 'a', 'an', 'of', 'and', 'by', 'in', 'to');
  { Words of file and folder names that say nothing of which book it is. }
  NOISE_WORDS: array[0..16] of string = ('unabridged', 'abridged', 'audiobook', 'audiobooks', 'audio', 'ebook',
    'ebooks', 'epub', 'epubs', 'm4b', 'aax', 'mp3', 'narrated', 'narrator', 'read', 'retail', 'library');
  { Number words, as the digits 1 .. 12. }
  NUMBER_WORDS: array[0..11] of string = ('one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight', 'nine',
    'ten', 'eleven', 'twelve');
  { Words before the number of an audiobook's part. }
  PART_WORDS: array[0..4] of string = ('part', 'pt', 'disc', 'disk', 'cd');
  { A pair is made only when its score is this much above every other
    candidate of the book and of the audio. }
  MATCH_MARGIN = 0.25;
  { How deep under a folder dropped the walk goes. }
  SCAN_DEPTH = 16;
  { The most files looked at in one drop (a whole drive dropped). }
  SCAN_FILES_MAX = 50000;
  { MP4 boxes. }
  BOX_MOOV: TBoxType = ($6D, $6F, $6F, $76);
  { udta. }
  BOX_UDTA: TBoxType = ($75, $64, $74, $61);
  { meta. }
  BOX_META: TBoxType = ($6D, $65, $74, $61);
  { ilst. }
  BOX_ILST: TBoxType = ($69, $6C, $73, $74);
  { data. }
  BOX_DATA: TBoxType = ($64, $61, $74, $61);
  { The title tag: (c)nam. }
  BOX_NAME: TBoxType = ($A9, $6E, $61, $6D);
  { The album tag: (c)alb. }
  BOX_ALBUM: TBoxType = ($A9, $61, $6C, $62);
  { The artist tag: (c)ART. }
  BOX_ARTIST: TBoxType = ($A9, $41, $52, $54);
  { The album artist tag: aART. }
  BOX_ALBUM_ARTIST: TBoxType = ($61, $41, $52, $54);
  { The longest tag read, bytes. }
  TAG_MAX = 1024;

{ AText is digits only (and not empty). }
function AllDigits(const AText: string): Boolean;
var
  C: Char;
begin
  Result := AText <> '';
  for C in AText do
    if not CharInSet(C, ['0'..'9']) then
      Exit(False);
end;

{ AWord as MatchWords keeps it: number words as digits, leading zeros
  gone. }
function NormalWord(const AWord: string): string;
var
  N: Integer;
begin
  Result := AWord;
  N := IndexStr(Result, NUMBER_WORDS);
  if N >= 0 then
    Result := IntToStr(N + 1);
  if AllDigits(Result) then
    while (Length(Result) > 1) and (Result[1] = '0') do
      Delete(Result, 1, 1);
end;

{ AText's words as they are (lower case, NormalWord), nothing left out. }
function RawWords(const AText: string): TMatchWords;
var
  W: string;
  C: Char;
  R: TMatchWords;

  procedure Flush;
  begin
    if W <> '' then
      R := R + [NormalWord(W)];
    W := '';
  end;

begin
  R := nil;
  W := '';
  for C in AText do
    if C.IsLetterOrDigit then
      W := W + C.ToLower
    else
      Flush;
  Flush;
  Result := R;
end;

{ AWords without the ones MatchWords leaves out, each once. }
function KeptWords(const AWords: TMatchWords): TMatchWords;
var
  W: string;
begin
  Result := nil;
  for W in AWords do
  begin
    if (Length(W) < 2) and not AllDigits(W) then
      Continue;
    if (IndexStr(W, SMALL_WORDS) >= 0) or (IndexStr(W, NOISE_WORDS) >= 0) then
      Continue;
    if IndexStr(W, Result) < 0 then
      Result := Result + [W];
  end;
end;

function MatchWords(const AText: string): TMatchWords;
begin
  Result := KeptWords(RawWords(AText));
end;

{ AText up to ':', ' - ', ' (' or ' [' - a title without its subtitle. }
function MainTitle(const AText: string): string;
const
  CUTS: array[0..3] of string = (':', ' - ', ' (', ' [');
var
  S: string;
  P: Integer;
begin
  Result := AText;
  for S in CUTS do
  begin
    P := Pos(S, Result);
    if P > 1 then
      SetLength(Result, P - 1);
  end;
end;

{ AFile's name without its folder and extension. }
function BareName(const AFile: string): string;
begin
  Result := ChangeFileExt(ExtractFileName(AFile), '');
end;

{ AWords and AMore, each word once. }
function Joined(const AWords, AMore: TMatchWords): TMatchWords;
var
  W: string;
begin
  Result := AWords;
  for W in AMore do
    if IndexStr(W, Result) < 0 then
      Result := Result + [W];
end;

{ ASources + [AWords] when AWords is not empty. }
procedure AddSource(var ASources: TArray<TMatchWords>; const AWords: TMatchWords);
begin
  if Length(AWords) > 0 then
    ASources := ASources + [AWords];
end;

function MatchIsBook(const AFile: string): Boolean;
begin
  Result := SameText(ExtractFileExt(AFile), '.epub');
end;

function MatchIsAudio(const AFile: string): Boolean;
begin
  Result := SameText(ExtractFileExt(AFile), '.m4b');
end;

{ MP4 }

{ ACount bytes of AStream from APos (fewer at its end). }
function ReadAt(AStream: TStream; APos: Int64; ACount: Integer): TBytes;
begin
  Result := nil;
  if (APos < 0) or (ACount <= 0) or (APos >= AStream.Size) then
    Exit;
  if APos + ACount > AStream.Size then
    ACount := AStream.Size - APos;
  SetLength(Result, ACount);
  AStream.Position := APos;
  AStream.ReadBuffer(Result[0], ACount);
end;

{ The big-endian 32-bit number at AP. }
function Be32(const AB: TBytes; AP: Integer): Cardinal;
begin
  Result := (Cardinal(AB[AP]) shl 24) or (Cardinal(AB[AP + 1]) shl 16) or (Cardinal(AB[AP + 2]) shl 8) or
    Cardinal(AB[AP + 3]);
end;

{ The child box AType of the box between AFrom and ATo: its content's
  start and end.
  @returns(False when there is none) }
function FindBox(AStream: TStream; AFrom, ATo: Int64; const AType: TBoxType; out AStart, AEnd: Int64): Boolean;
var
  H: TBytes;
  Size: Int64;
  HeaderLen: Integer;
begin
  Result := False;
  AStart := 0;
  AEnd := 0;
  while AFrom + 8 <= ATo do
  begin
    H := ReadAt(AStream, AFrom, 16);
    if Length(H) < 8 then
      Exit;
    Size := Be32(H, 0);
    HeaderLen := 8;
    if (Size = 1) and (Length(H) >= 16) then
    begin
      Size := (Int64(Be32(H, 8)) shl 32) or Be32(H, 12);
      HeaderLen := 16;
    end
    else if Size = 0 then
      Size := ATo - AFrom;
    if Size < HeaderLen then
      Exit;
    if (H[4] = AType[0]) and (H[5] = AType[1]) and (H[6] = AType[2]) and (H[7] = AType[3]) then
    begin
      AStart := AFrom + HeaderLen;
      AEnd := Min(AFrom + Size, ATo);
      Exit(True);
    end;
    Inc(AFrom, Size);
  end;
end;

{ The text of the tag AType in the ilst box between AFrom and ATo (''
  when there is none). }
function TagText(AStream: TStream; AFrom, ATo: Int64; const AType: TBoxType): string;
var
  S, E, S2, E2: Int64;
  B: TBytes;
begin
  Result := '';
  if not FindBox(AStream, AFrom, ATo, AType, S, E) then
    Exit;
  if not FindBox(AStream, S, E, BOX_DATA, S2, E2) then
    Exit;
  // type (4) and locale (4), then the text (UTF-8)
  if (E2 - S2 <= 8) or (E2 - S2 - 8 > TAG_MAX) then
    Exit;
  B := ReadAt(AStream, S2 + 8, E2 - S2 - 8);
  try
    Result := Trim(TEncoding.UTF8.GetString(B));
  except
    Result := '';
  end;
end;

{ AFile's title, album and artist tags ('' each when it has none or
  cannot be read). The artist is the album artist when there is one. }
procedure Mp4Tags(const AFile: string; out ATitle, AAlbum, AArtist: string);
var
  F: TFileStream;
  S, E: Int64;
begin
  ATitle := '';
  AAlbum := '';
  AArtist := '';
  try
    F := TFileStream.Create(AFile, fmOpenRead or fmShareDenyWrite);
    try
      // moov/udta/meta/ilst - meta is a full box (version and flags first)
      if FindBox(F, 0, F.Size, BOX_MOOV, S, E) and FindBox(F, S, E, BOX_UDTA, S, E) and
        FindBox(F, S, E, BOX_META, S, E) and FindBox(F, S + 4, E, BOX_ILST, S, E) then
      begin
        ATitle := TagText(F, S, E, BOX_NAME);
        AAlbum := TagText(F, S, E, BOX_ALBUM);
        AArtist := TagText(F, S, E, BOX_ALBUM_ARTIST);
        if AArtist = '' then
          AArtist := TagText(F, S, E, BOX_ARTIST);
      end;
    finally
      F.Free;
    end;
  except
    // unreadable: the names alone
  end;
end;

{ Items }

function MatchBook(const AFile: string; out AItem: TMatchItem; out ANote: string): Boolean;
var
  Book: TEpubBook;
  Authors: string;
  I: Integer;
begin
  Result := False;
  AItem := Default(TMatchItem);
  ANote := '';
  try
    Book := TEpubBook.CreateHeader(AFile);
    try
      if Book.WrittenBy <> '' then
      begin
        ANote := Format('%s: already a read-along book (made by %s)', [ExtractFileName(AFile), Book.WrittenBy]);
        Exit;
      end;
      AItem.Title := Book.Title;
      Authors := '';
      for I := 0 to Book.Creators.Count - 1 do
        Authors := Authors + ' ' + Book.Creators[I];
    finally
      Book.Free;
    end;
  except
    on E: Exception do
    begin
      // copy protected, damaged, not an EPUB: the library's message
      ANote := E.Message;
      Exit;
    end;
  end;
  AItem.Kind := mkBook;
  AItem.Files := [AFile];
  AItem.Folder := ExtractFileDir(AFile);
  AItem.Authors := MatchWords(Authors);
  AddSource(AItem.Sources, MatchWords(MainTitle(AItem.Title)));
  AddSource(AItem.Sources, MatchWords(AItem.Title));
  AddSource(AItem.Sources, MatchWords(MainTitle(BareName(AFile))));
  AItem.Pool := Joined(Joined(Joined(MatchWords(AItem.Title), AItem.Authors), MatchWords(BareName(AFile))),
    MatchWords(ExtractFileName(AItem.Folder)));
  Result := True;
end;

{ AFile's name words with the part's word and number taken out.
  @param(APart  the part's number (0 when there is none))
  @returns(False when the name has no part number) }
function PartWords(const AFile: string; out AWords: TMatchWords; out APart: Integer): Boolean;
var
  W: TMatchWords;
  I: Integer;
begin
  Result := False;
  AWords := nil;
  APart := 0;
  W := RawWords(BareName(AFile));
  for I := 0 to Length(W) - 2 do
    if (IndexStr(W[I], PART_WORDS) >= 0) and AllDigits(W[I + 1]) and (Length(W[I + 1]) <= 4) then
    begin
      APart := StrToInt(W[I + 1]);
      Delete(W, I, 2);
      AWords := W;
      Exit(True);
    end;
end;

function MatchAudio(const AFiles: TArray<string>): TMatchItem;
var
  Title, Album, Artist, Name: string;
  NameWords: TMatchWords;
  Part: Integer;
begin
  Result := Default(TMatchItem);
  Result.Kind := mkAudio;
  Result.Files := AFiles;
  if Length(AFiles) = 0 then
    Exit;
  Mp4Tags(AFiles[0], Title, Album, Artist);
  // the parts' tags may number the part too ("Dune, Part 1"): its title
  // without that
  if Length(AFiles) > 1 then
  begin
    Title := MainTitle(Title);
    Album := MainTitle(Album);
  end;
  Result.Title := Title;
  if Result.Title = '' then
    Result.Title := Album;
  Result.Folder := ExtractFileDir(AFiles[0]);
  Name := BareName(AFiles[0]);
  if (Length(AFiles) > 1) and PartWords(AFiles[0], NameWords, Part) then
    NameWords := KeptWords(NameWords)
  else
    NameWords := MatchWords(Name);
  AddSource(Result.Sources, MatchWords(Title));
  AddSource(Result.Sources, MatchWords(Album));
  AddSource(Result.Sources, NameWords);
  AddSource(Result.Sources, MatchWords(ExtractFileName(Result.Folder)));
  Result.Pool := Joined(Joined(Joined(Joined(Joined(MatchWords(Title), MatchWords(Album)), NameWords),
    MatchWords(ExtractFileName(Result.Folder))), MatchWords(ExtractFileName(ExtractFileDir(Result.Folder)))),
    MatchWords(Artist));
end;

function MatchAudioGroups(AFiles: TStrings): TArray<TArray<string>>;
var
  Keys: TArray<string>;
  Nums: TArray<Integer>;
  Used: TArray<Boolean>;
  Members: TArray<Integer>;
  Group: TArray<string>;
  W: TMatchWords;
  I, J, K, T: Integer;
begin
  Result := nil;
  SetLength(Keys, AFiles.Count);
  SetLength(Nums, AFiles.Count);
  SetLength(Used, AFiles.Count);
  for I := 0 to AFiles.Count - 1 do
  begin
    Keys[I] := '';
    if PartWords(AFiles[I], W, Nums[I]) then
      Keys[I] := ExtractFileDir(AFiles[I]) + '|' + string.Join(' ', W);
  end;
  for I := 0 to AFiles.Count - 1 do
  begin
    if Used[I] then
      Continue;
    Used[I] := True;
    Members := [I];
    // the other parts of this one (a name without a part number: alone)
    if Keys[I] <> '' then
      for J := I + 1 to AFiles.Count - 1 do
        if not Used[J] and (Keys[J] = Keys[I]) then
        begin
          Used[J] := True;
          Members := Members + [J];
        end;
    // in the parts' order (a few files: insertion)
    for J := 1 to High(Members) do
    begin
      T := Members[J];
      K := J - 1;
      while (K >= 0) and (Nums[Members[K]] > Nums[T]) do
      begin
        Members[K + 1] := Members[K];
        Dec(K);
      end;
      Members[K + 1] := T;
    end;
    Group := nil;
    for J := 0 to High(Members) do
      Group := Group + [AFiles[Members[J]]];
    Result := Result + [Group];
  end;
end;

{ Matching }

{ The share of ASource's words that are in APool (0 .. 1). }
function Share(const ASource, APool: TMatchWords): Double;
var
  W: string;
  N: Integer;
begin
  Result := 0;
  if Length(ASource) = 0 then
    Exit;
  N := 0;
  for W in ASource do
    if IndexStr(W, APool) >= 0 then
      Inc(N);
  Result := N / Length(ASource);
end;

{ The best Share of any of ASources. }
function BestShare(const ASources: TArray<TMatchWords>; const APool: TMatchWords): Double;
var
  S: TMatchWords;
begin
  Result := 0;
  for S in ASources do
    Result := Max(Result, Share(S, APool));
end;

{ ABook and AAudio as a candidate pair: its score (0 = not one).
  @param(ASameFolder  they are the only book and the only audio of one
    folder) }
function PairScore(const ABook, AAudio: TMatchItem; ASameFolder: Boolean): Double;
var
  OfBook, OfAudio: Double;
  W: string;
begin
  Result := 0;
  OfBook := BestShare(ABook.Sources, AAudio.Pool);
  OfAudio := BestShare(AAudio.Sources, ABook.Pool);
  if not (((OfBook >= 1) and (OfAudio >= 0.5)) or (ASameFolder and ((OfBook >= 0.5) or (OfAudio >= 0.5)))) then
    Exit;
  Result := OfBook + OfAudio;
  for W in ABook.Authors do
    if IndexStr(W, AAudio.Pool) >= 0 then
    begin
      Result := Result + 0.1;
      Break;
    end;
  if ASameFolder then
    Result := Result + 0.3;
end;

function MatchFind(var AItems: TMatchItems): TMatchPairs;
var
  Books, Audio: TArray<Integer>;
  Scores: TArray<TArray<Double>>;
  Taken: TArray<Boolean>;
  Rest: TMatchItems;
  Pair: TMatchPair;
  I, J, B, A, Best: Integer;
  S: Double;
  Sure: Boolean;

  { How many items of AKind lie in AFolder. }
  function InFolder(const AFolder: string; AKind: TMatchKind): Integer;
  var
    K: Integer;
  begin
    Result := 0;
    for K := 0 to High(AItems) do
      if (AItems[K].Kind = AKind) and (AItems[K].Folder = AFolder) then
        Inc(Result);
  end;

begin
  Result := nil;
  Books := nil;
  Audio := nil;
  for I := 0 to High(AItems) do
    if AItems[I].Kind = mkBook then
      Books := Books + [I]
    else
      Audio := Audio + [I];
  if (Length(Books) = 0) or (Length(Audio) = 0) then
    Exit;
  SetLength(Scores, Length(Books));
  for B := 0 to High(Books) do
  begin
    SetLength(Scores[B], Length(Audio));
    for A := 0 to High(Audio) do
      Scores[B][A] := PairScore(AItems[Books[B]], AItems[Audio[A]],
        (AItems[Books[B]].Folder = AItems[Audio[A]].Folder) and (InFolder(AItems[Books[B]].Folder, mkBook) = 1) and
        (InFolder(AItems[Audio[A]].Folder, mkAudio) = 1));
  end;
  SetLength(Taken, Length(AItems));
  for B := 0 to High(Books) do
  begin
    Best := 0;
    for A := 1 to High(Audio) do
      if Scores[B][A] > Scores[B][Best] then
        Best := A;
    S := Scores[B][Best];
    if S <= 0 then
      Continue;
    // in doubt, not matched: every other candidate of the book and of the
    // audio well below this one
    Sure := True;
    for J := 0 to High(Audio) do
      if (J <> Best) and (Scores[B][J] > S - MATCH_MARGIN) then
        Sure := False;
    for J := 0 to High(Books) do
      if (J <> B) and (Scores[J][Best] > S - MATCH_MARGIN) then
        Sure := False;
    if not Sure then
      Continue;
    Pair := Default(TMatchPair);
    Pair.Book := AItems[Books[B]];
    Pair.Audio := AItems[Audio[Best]];
    Pair.Score := S;
    Result := Result + [Pair];
    Taken[Books[B]] := True;
    Taken[Audio[Best]] := True;
  end;
  Rest := nil;
  for I := 0 to High(AItems) do
    if not Taken[I] then
      Rest := Rest + [AItems[I]];
  AItems := Rest;
end;

{ TBookScan }

constructor TBookScan.Create(const APaths: TArray<string>);
begin
  inherited Create(True);
  FreeOnTerminate := False;
  FPaths := APaths;
end;

procedure TBookScan.Take(const AFile: string; ABooks, AAudio: TStringList);
begin
  Inc(FFiles);
  if MatchIsBook(AFile) then
    ABooks.Add(AFile)
  else if MatchIsAudio(AFile) then
    AAudio.Add(AFile);
end;

procedure TBookScan.Walk(const AFolder: string; ADepth: Integer; ABooks, AAudio: TStringList);
var
  Names: TArray<string>;
  Name: string;
begin
  if Terminated or (ADepth > SCAN_DEPTH) or (FFiles >= SCAN_FILES_MAX) then
    Exit;
  Inc(FFolders);
  try
    Names := TDirectory.GetFiles(AFolder);
  except
    // a folder that cannot be read: left out
    Names := nil;
  end;
  for Name in Names do
  begin
    if Terminated or (FFiles >= SCAN_FILES_MAX) then
      Exit;
    // macOS' "._" files beside the real ones
    if not ExtractFileName(Name).StartsWith('.') then
      Take(Name, ABooks, AAudio);
  end;
  try
    Names := TDirectory.GetDirectories(AFolder);
  except
    Names := nil;
  end;
  for Name in Names do
    if not ExtractFileName(Name).StartsWith('.') then
      Walk(Name, ADepth + 1, ABooks, AAudio);
end;

procedure TBookScan.Execute;
var
  Books, Audio: TStringList;
  Groups: TArray<TArray<string>>;
  Item: TMatchItem;
  P, Note: string;
  I: Integer;
begin
  Books := TStringList.Create;
  Audio := TStringList.Create;
  try
    try
      for P in FPaths do
        if TDirectory.Exists(P) then
          Walk(ExcludeTrailingPathDelimiter(P), 0, Books, Audio)
        else if FileExists(P) then
          Take(P, Books, Audio);
      if FFiles >= SCAN_FILES_MAX then
        FNotes := FNotes + [Format('only the first %d files were looked at', [SCAN_FILES_MAX])];
      for I := 0 to Books.Count - 1 do
      begin
        if Terminated then
          Break;
        if MatchBook(Books[I], Item, Note) then
          FItems := FItems + [Item]
        else
          FNotes := FNotes + [Note];
      end;
      Groups := MatchAudioGroups(Audio);
      for I := 0 to High(Groups) do
      begin
        if Terminated then
          Break;
        FItems := FItems + [MatchAudio(Groups[I])];
      end;
    except
      on E: Exception do
        FNotes := FNotes + ['the folders could not be read to the end: ' + E.Message];
    end;
  finally
    Audio.Free;
    Books.Free;
  end;
  Queue(Done);
end;

procedure TBookScan.Done;
var
  Handler: TNotifyEvent;
begin
  Handler := FOnDone;
  if Assigned(Handler) then
    Handler(Self);
end;

end.
