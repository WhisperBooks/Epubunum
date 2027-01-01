(* @abstract(An audiobook - an .m4b / .m4a, or one or many .mp3 files - its
  title, author, narrator, chapters and length, read out of the files.)

  The owner, 2026-12-19 13:35: "I want to extend the capabilities of reader
  to also play AudioBooks ... If an m4b is used then good chapter info can
  be retrieved. mp3 will be more difficult - even the name of the book may
  be problematic." What is read, and in which order it is believed:

  @unorderedList(
    @item(M4B / M4A: the tags (ilst) and the chapters - the QuickTime
      chapter track or Nero's 'chpl' list, whichever has more (a 'chpl'
      holds 255 at most);)
    @item(MP3: the ID3v2 tags (2.2, 2.3, 2.4; ID3v1 when there is nothing
      else). Its chapters: CHAP frames; else OverDrive's markers (a public
      library's mp3s); else EACH FILE IS A CHAPTER;)
    @item(an MP3 BOOK OF MANY FILES: the files beside the one opened that
      belong to it - the same album tag, or, with no album, names that
      differ only in their numbers ("Dune 01.mp3", "Dune 02.mp3") or that
      all begin with one ("01 - Arrakis.mp3"). In their order: disc and
      track number when every file has its own, else the names', numbers
      counted as numbers (2 before 10);)
    @item(the book's NAME: the album; with none, a single file's title or
      its file name, many files' folder ("Disc 1", "CD 2": the folder
      above it). "(Unabridged)" is left out.)
  )

  A BOOK IS NAMED BY ITS FIRST FILE (Parts[0]), whichever one was opened
  (zip 816): the reader's library keeps it by that name.

  A file may be something else than a path (Android's content:// address):
  AudioOpener opens it and AudioPathOf says where it lies, for its name and
  its folder's.

  Times are in seconds. A place in the book is counted from the start of
  its first file; PartAt and PlaceIn turn it into a file and a place there.

  No FFmpeg and nothing of a window: every platform, any thread. *)
unit uAudioBook;

{$IFDEF FPC}{$MODE DELPHI}{$H+}{$ENDIF}

interface

uses
  {$IFDEF FPC}SysUtils, Classes{$ELSE}System.SysUtils, System.Classes{$ENDIF};

type
  { One file of an audiobook. }
  TAudioPart = record
    { The file. }
    FileName: string;
    { Where it starts in the book, seconds. }
    Start: Double;
    { Its length, seconds (0 = not known). }
    Duration: Double;
  end;

  { One chapter. }
  TAudioChapter = record
    { Its name ('Chapter 3' when the file gives none). }
    Title: string;
    { Where it starts in the book, seconds. }
    Start: Double;
    { Its length, seconds. }
    Duration: Double;
  end;

  { What one file says of itself: what a book is made of. }
  TAudioFacts = record
    { The file. }
    FileName: string;
    { Its length, seconds. }
    Duration: Double;
    { Its own title. }
    Title: string;
    { The book it is of. }
    Album: string;
    { The track's artist. }
    Artist: string;
    { The album's. }
    AlbumArtist: string;
    { The composer (often the narrator in audiobooks). }
    Composer: string;
    { The narrator, where a tag names one. }
    Narrator: string;
    { The genre. }
    Genre: string;
    { What the book is about (an .m4b's long or short description, or its
      comment), as written: it may hold markup (zip 863). }
    About: string;
    { The year (0 = none). }
    Year: Integer;
    { The track's number (0 = none). }
    Track: Integer;
    { The disc's (0 = none). }
    Disc: Integer;
    { Its chapters; their Start is in this file. }
    Chapters: TArray<TAudioChapter>;
    { Where they are from. }
    From: string;
  end;

  { Opens a file of an audiobook for reading. }
  TAudioOpen = function(const AName: string): TStream;
  { A file given by TAudioOpen is read: its stream was freed. }
  TAudioClose = procedure(const AName: string);
  { Where a file lies, as a path ('/primary/Audiobooks/Dune/01.mp3'). }
  TAudioPath = function(const AName: string): string;
  { From here a few bytes at a time are read of AStream (AFew), or whole
    blocks again. }
  TAudioFew = procedure(AStream: TStream; AFew: Boolean);

  { An audiobook's facts. }
  TAudioBook = class
  private
    { Backing field of @link(Parts). }
    FParts: TArray<TAudioPart>;
    { Backing field of @link(Chapters). }
    FChapters: TArray<TAudioChapter>;
    { Backing field of @link(Title). }
    FTitle: string;
    { Backing field of @link(Author). }
    FAuthor: string;
    { Backing field of @link(Narrator). }
    FNarrator: string;
    { Backing field of @link(About). }
    FAbout: string;
    { Backing field of @link(Genre). }
    FGenre: string;
    { Backing field of @link(Year). }
    FYear: Integer;
    { Backing field of @link(Duration). }
    FDuration: Double;
    { Backing field of @link(ChaptersFrom). }
    FChaptersFrom: string;
    { Fills it from its files' facts.
      @param(AFacts  them, in order) }
    procedure Fill(const AFacts: TArray<TAudioFacts>);
    { Makes the book whose files' facts are read already. }
    constructor CreateOf(const AFacts: TArray<TAudioFacts>);
  public
    { Reads the audiobook AFileName is, or is a part of.
      @raises(Exception when the file cannot be read or is not audio) }
    constructor Create(const AFileName: string); overload;
    { The same, the files it may be made of given: those in its folder are
      not looked for (an address has no folder to look in).
      @raises(Exception when the file cannot be read or is not audio) }
    constructor Create(const AFileName: string; const AFiles: TArray<string>); overload;
    { The chapter at APlace seconds; -1 = the book has none. }
    function ChapterAt(APlace: Double): Integer;
    { The file at APlace seconds. }
    function PartAt(APlace: Double): Integer;
    { APlace as a place in file APart, seconds. }
    function PlaceIn(APart: Integer; APlace: Double): Double;
    { APart has a length of its own now - the player's, when the file did
      not say: what follows it moves. Chapters made of the files move with
      them. }
    procedure SetPartDuration(APart: Integer; ADuration: Double);
    { The files, in order. }
    property Parts: TArray<TAudioPart> read FParts;
    { The chapters, in order (at least one). }
    property Chapters: TArray<TAudioChapter> read FChapters;
    { The book's name - never empty. }
    property Title: string read FTitle;
    { Who wrote it ('' = the files do not say). }
    property Author: string read FAuthor;
    { Who reads it ('' = the files do not say). }
    property Narrator: string read FNarrator;
    { What it is about, as the first file's tags have it ('' = they do not;
      markup and line breaks as written; zip 863). }
    property About: string read FAbout;
    { Its genre ('' = none). }
    property Genre: string read FGenre;
    { Its year (0 = none). }
    property Year: Integer read FYear;
    { Its length, seconds (0 = not known). }
    property Duration: Double read FDuration;
    { Where the chapters are from, for the log: 'chapter track', 'chpl',
      'CHAP frames', 'OverDrive markers', 'the files', 'none'. }
    property ChaptersFrom: string read FChaptersFrom;
  end;

{ AFileName is an audiobook this unit reads, by its extension (.m4b, .m4a,
  .mp3). }
function IsAudioBookName(const AFileName: string): Boolean;

{ A time as a clock shows it: '1:02:03', '2:03'. }
function AudioTimeText(ASeconds: Double): string;

{ The audiobooks the .mp3 files AFiles of one folder make, each file read
  once (zip 816). In the order of their first files.
  @param(AFiles  the files)
  @param(ABad  those that cannot be read, or are not sound)
  @returns(the books - the caller's) }
function AudioBooksOf(const AFiles: TArray<string>; out ABad: TArray<string>): TArray<TAudioBook>;

{ The folder file AName lies in, as AudioPathOf has it, with its last
  delimiter. }
function AudioFolderOf(const AName: string): string;

{ What file AName is known by (zip 816), in lower case: its folder's name
  and its own - and the folder's above a 'Disc 1' - for many books have a
  '01.mp3'. Where the folder lies does not matter. }
function AudioKeyOf(const AName: string): string;

{ Compares file names as a person would: numbers in them by their value.
  @returns(< 0, 0 or > 0) }
function CompareNatural(const A, B: string): Integer;

var
  { Opens an audiobook's file (nil: a path, opened as a file). Any
    thread's. }
  AudioOpener: TAudioOpen;
  { Called when a file AudioOpener gave has been read (nil: nothing to do). }
  AudioCloser: TAudioClose;
  { Where a file lies (nil: its name is its path). }
  AudioPathOf: TAudioPath;
  { Told where a file's reads are few bytes far apart (nil: not told) - a
    file read over the network need not ask for whole blocks there. }
  AudioFew: TAudioFew;

implementation

const
  { The most a tag, or a chapter track's table, may be, bytes: a bigger one
    is a damaged file's. }
  TAG_MAX = 64 * 1024 * 1024;
  { A tag up to this long is read whole; of a longer one, what is wanted of
    it (the rest is its picture, 100 to 500 KB in every file of a book). }
  TAG_WHOLE = 16 * 1024;
  { An MP3's first frame is looked for in this much, then in FRAME_FAR. }
  FRAME_NEAR = 8 * 1024;
  { ... in this much, when it is not there. }
  FRAME_FAR = 256 * 1024;
  { The most chapters taken. }
  CHAPTERS_MAX = 20000;
  { The most files one mp3 book takes. }
  PARTS_MAX = 5000;

type
  { A type of an MP4 box. }
  TBoxType = array[0..3] of Byte;

function IsAudioBookName(const AFileName: string): Boolean;
var
  E: string;
begin
  E := LowerCase(ExtractFileExt(AFileName));
  Result := (E = '.m4b') or (E = '.m4a') or (E = '.mp3');
end;

function AudioTimeText(ASeconds: Double): string;
var
  S: Int64;
begin
  if ASeconds < 0 then
    ASeconds := 0;
  S := Trunc(ASeconds + 0.0005);
  if S >= 3600 then
    Result := Format('%d:%.2d:%.2d', [S div 3600, (S div 60) mod 60, S mod 60])
  else
    Result := Format('%d:%.2d', [S div 60, S mod 60]);
end;

function CompareNatural(const A, B: string): Integer;
var
  I, J, M, N: Integer;
  X, Y: string;

  function Digit(const S: string; P: Integer): Boolean;
  begin
    Result := (P <= Length(S)) and (S[P] >= '0') and (S[P] <= '9');
  end;

begin
  X := LowerCase(A);
  Y := LowerCase(B);
  I := 1;
  J := 1;
  while (I <= Length(X)) and (J <= Length(Y)) do
    if Digit(X, I) and Digit(Y, J) then
    begin
      // the numbers: without their leading zeros the longer is the greater
      while Digit(X, I + 1) and (X[I] = '0') do
        Inc(I);
      while Digit(Y, J + 1) and (Y[J] = '0') do
        Inc(J);
      M := I;
      while Digit(X, M) do
        Inc(M);
      N := J;
      while Digit(Y, N) do
        Inc(N);
      Result := (M - I) - (N - J);
      if Result = 0 then
        Result := CompareStr(Copy(X, I, M - I), Copy(Y, J, N - J));
      if Result <> 0 then
        Exit;
      I := M;
      J := N;
    end
    else
    begin
      Result := Ord(X[I]) - Ord(Y[J]);
      if Result <> 0 then
        Exit;
      Inc(I);
      Inc(J);
    end;
  Result := (Length(X) - I) - (Length(Y) - J);
end;

{ --- bytes }

function Be16(const AB: TBytes; AP: Integer): Integer;
begin
  Result := (AB[AP] shl 8) or AB[AP + 1];
end;

function Be32(const AB: TBytes; AP: Integer): Cardinal;
begin
  Result := (Cardinal(AB[AP]) shl 24) or (Cardinal(AB[AP + 1]) shl 16) or (Cardinal(AB[AP + 2]) shl 8) or
    AB[AP + 3];
end;

function Be64(const AB: TBytes; AP: Integer): Int64;
begin
  Result := (Int64(Be32(AB, AP)) shl 32) or Be32(AB, AP + 4);
end;

{ ASize bytes of AStream from AAt - fewer at its end. }
function ReadAt(AStream: TStream; AAt, ASize: Int64): TBytes;
var
  N: Integer;
begin
  Result := nil;
  if (AAt < 0) or (ASize <= 0) or (AAt >= AStream.Size) then
    Exit;
  if ASize > AStream.Size - AAt then
    ASize := AStream.Size - AAt;
  if ASize > TAG_MAX then
    ASize := TAG_MAX;
  SetLength(Result, ASize);
  AStream.Position := AAt;
  N := AStream.Read(Result[0], ASize);
  SetLength(Result, N);
end;

{ Tells AudioFew. }
procedure Few(AStream: TStream; AFew: Boolean);
begin
  if Assigned(AudioFew) then
    AudioFew(AStream, AFew);
end;

{ Text in UTF-8 - or, when it is not that, in Windows' Latin. }
function TextOf(const AB: TBytes; AFrom, ACount: Integer): string;
var
  I, More: Integer;
  Good: Boolean;
begin
  Result := '';
  if ACount > Length(AB) - AFrom then
    ACount := Length(AB) - AFrom;
  if (AFrom < 0) or (ACount <= 0) then
    Exit;
  More := 0;
  Good := True;
  for I := AFrom to AFrom + ACount - 1 do
    if More > 0 then
    begin
      if (AB[I] and $C0) <> $80 then
        Good := False;
      Dec(More);
    end
    else if AB[I] >= $F0 then
      More := 3
    else if AB[I] >= $E0 then
      More := 2
    else if AB[I] >= $C0 then
      More := 1
    else if AB[I] >= $80 then
      Good := False;
  if Good and (More = 0) then
    Result := string(TEncoding.UTF8.GetString(AB, AFrom, ACount))
  else
    for I := AFrom to AFrom + ACount - 1 do
      Result := Result + string(WideChar(AB[I]));
end;

{ Text in UTF-16; a byte order mark says which way round. }
function WideTextOf(const AB: TBytes; AFrom, ACount: Integer; ABigEndian: Boolean): string;
begin
  Result := '';
  if ACount > Length(AB) - AFrom then
    ACount := Length(AB) - AFrom;
  if ACount >= 2 then
    if (AB[AFrom] = $FF) and (AB[AFrom + 1] = $FE) then
    begin
      ABigEndian := False;
      Inc(AFrom, 2);
      Dec(ACount, 2);
    end
    else if (AB[AFrom] = $FE) and (AB[AFrom + 1] = $FF) then
    begin
      ABigEndian := True;
      Inc(AFrom, 2);
      Dec(ACount, 2);
    end;
  ACount := ACount and not 1;
  if ACount <= 0 then
    Exit;
  if ABigEndian then
    Result := string(TEncoding.BigEndianUnicode.GetString(AB, AFrom, ACount))
  else
    Result := string(TEncoding.Unicode.GetString(AB, AFrom, ACount));
end;

{ A tag's text as one line: what follows a zero, and the spaces around it,
  left out. }
function Clean(const AText: string): string;
var
  P, I: Integer;
begin
  Result := AText;
  P := Pos(#0, Result);
  if P > 0 then
    SetLength(Result, P - 1);
  for I := 1 to Length(Result) do
    if Result[I] < ' ' then
      Result[I] := ' ';
  Result := Trim(Result);
end;

{ The number AText begins with ('3/12': 3); 0 = none. }
function LeadingNumber(const AText: string): Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 1 to Length(AText) do
  begin
    if (AText[I] < '0') or (AText[I] > '9') or (Result > 100000) then
      Break;
    Result := Result * 10 + Ord(AText[I]) - Ord('0');
  end;
end;

{ A year in a date's text ('2011-04-05': 2011); 0 = none. }
function YearOf(const AText: string): Integer;
begin
  Result := LeadingNumber(Trim(AText));
  if (Result < 1000) or (Result > 2999) then
    Result := 0;
end;

{ --- MP4 }

{ The first box of type AType between AFrom and ATo.
  @param(AStart  its contents' first byte)
  @param(AEnd  the byte after them)
  @returns(@false when there is none) }
function FindBox(AStream: TStream; AFrom, ATo: Int64; const AType: string; out AStart, AEnd: Int64): Boolean;
var
  H: TBytes;
  Size, Head: Int64;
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
    Head := 8;
    if Size = 1 then
    begin
      if Length(H) < 16 then
        Exit;
      Size := Be64(H, 8);
      Head := 16;
    end
    else if Size = 0 then
      Size := ATo - AFrom;
    if (Size < Head) or (Size > ATo - AFrom) then
      Exit;
    if (H[4] = Ord(AType[1])) and (H[5] = Ord(AType[2])) and (H[6] = Ord(AType[3])) and
      (H[7] = Ord(AType[4])) then
    begin
      AStart := AFrom + Head;
      AEnd := AFrom + Size;
      Exit(True);
    end;
    Inc(AFrom, Size);
  end;
end;

{ The bytes of an ilst tag's data (its type and locale left out); nil =
  there is none. }
function IlstData(AStream: TStream; AFrom, ATo: Int64; const AType: string): TBytes;
var
  S, E, S2, E2: Int64;
begin
  Result := nil;
  if FindBox(AStream, AFrom, ATo, AType, S, E) and FindBox(AStream, S, E, 'data', S2, E2) and
    (E2 - S2 > 8) and (E2 - S2 < 1024 * 1024) then
    Result := ReadAt(AStream, S2 + 8, E2 - S2 - 8);
end;

{ An ilst tag's text. }
function IlstText(AStream: TStream; AFrom, ATo: Int64; const AType: string): string;
var
  B: TBytes;
begin
  B := IlstData(AStream, AFrom, ATo, AType);
  Result := Clean(TextOf(B, 0, Length(B)));
end;

{ The table in the box AType of a track's sample table: its bytes after the
  version and flags. }
function TableOf(AStream: TStream; AFrom, ATo: Int64; const AType: string): TBytes;
var
  S, E: Int64;
begin
  Result := nil;
  if FindBox(AStream, AFrom, ATo, AType, S, E) and (E - S > 4) and (E - S <= TAG_MAX) then
    Result := ReadAt(AStream, S + 4, E - S - 4);
end;

{ The chapters of a QuickTime chapter track: text samples, each lasting as
  long as its chapter. }
function TrackChapters(AStream: TStream; AFrom, ATo: Int64): TArray<TAudioChapter>;
var
  S, E, StblS, StblE: Int64;
  Head, Stts, Stsc, Stsz, Stco, Co64, B: TBytes;
  Scale: Cardinal;
  Count, Chunks, Chunk, I, N, PerChunk, Entry, Same, TimeEntry, TimeLeft, Len: Integer;
  At, Time: Int64;
  Size, Delta: Cardinal;
begin
  Result := nil;
  if not FindBox(AStream, AFrom, ATo, 'mdia', S, E) then
    Exit;
  Head := TableOf(AStream, S, E, 'mdhd');
  // the version was in the four bytes TableOf left out: told by its length
  if Length(Head) >= 28 then
    Scale := Be32(Head, 16)
  else if Length(Head) >= 12 then
    Scale := Be32(Head, 8)
  else
    Exit;
  if (Scale = 0) or not FindBox(AStream, S, E, 'minf', S, E) or
    not FindBox(AStream, S, E, 'stbl', StblS, StblE) then
    Exit;
  Stts := TableOf(AStream, StblS, StblE, 'stts');
  Stsc := TableOf(AStream, StblS, StblE, 'stsc');
  Stsz := TableOf(AStream, StblS, StblE, 'stsz');
  Stco := TableOf(AStream, StblS, StblE, 'stco');
  Co64 := TableOf(AStream, StblS, StblE, 'co64');
  if (Length(Stts) < 12) or (Length(Stsc) < 16) or (Length(Stsz) < 8) then
    Exit;
  Same := Integer(Be32(Stsz, 0));
  Count := Integer(Be32(Stsz, 4));
  if Length(Stco) >= 4 then
    Chunks := Integer(Be32(Stco, 0))
  else if Length(Co64) >= 4 then
    Chunks := Integer(Be32(Co64, 0))
  else
    Exit;
  if (Count <= 0) or (Count > CHAPTERS_MAX) or (Chunks <= 0) or (Chunks > CHAPTERS_MAX) then
    Exit;
  // the names lie among the sound, each in a place of its own (zip 872:
  // one book's 73 were 73 blocks, 38 MB)
  Few(AStream, True);
  N := 0;
  Entry := 0;
  Time := 0;
  TimeEntry := 0;
  TimeLeft := Integer(Be32(Stts, 4));
  SetLength(Result, Count);
  for Chunk := 1 to Chunks do
  begin
    // the run of chunks this one is in
    while (4 + (Entry + 2) * 12 <= Length(Stsc)) and (Integer(Be32(Stsc, 4 + (Entry + 1) * 12)) <= Chunk) do
      Inc(Entry);
    PerChunk := Integer(Be32(Stsc, 4 + Entry * 12 + 4));
    if Length(Stco) >= 4 then
    begin
      if 4 + Chunk * 4 > Length(Stco) then
        Break;
      At := Be32(Stco, Chunk * 4);
    end
    else
    begin
      if 4 + Chunk * 8 > Length(Co64) then
        Break;
      At := Be64(Co64, 4 + (Chunk - 1) * 8);
    end;
    for I := 1 to PerChunk do
    begin
      if N >= Count then
        Break;
      if Same <> 0 then
        Size := Same
      else
      begin
        if 8 + (N + 1) * 4 > Length(Stsz) then
          Break;
        Size := Be32(Stsz, 8 + N * 4);
      end;
      // its length: the stts run it is in
      while (TimeLeft <= 0) and (4 + (TimeEntry + 2) * 8 <= Length(Stts)) do
      begin
        Inc(TimeEntry);
        TimeLeft := Integer(Be32(Stts, 4 + TimeEntry * 8));
      end;
      Delta := Be32(Stts, 4 + TimeEntry * 8 + 4);
      Dec(TimeLeft);
      Result[N].Start := Time / Scale;
      Result[N].Duration := Delta / Scale;
      Result[N].Title := '';
      // two bytes say how long the name is
      if (Size > 2) and (Size < 65536) then
      begin
        B := ReadAt(AStream, At, Size);
        if Length(B) > 2 then
        begin
          Len := Be16(B, 0);
          if Len > Length(B) - 2 then
            Len := Length(B) - 2;
          if (Len >= 2) and (((B[2] = $FE) and (B[3] = $FF)) or ((B[2] = $FF) and (B[3] = $FE))) then
            Result[N].Title := Clean(WideTextOf(B, 2, Len, True))
          else
            Result[N].Title := Clean(TextOf(B, 2, Len));
        end;
      end;
      Inc(Time, Delta);
      Inc(At, Size);
      Inc(N);
    end;
  end;
  Few(AStream, False);
  SetLength(Result, N);
end;

{ Nero's chapter list (udta/chpl): starts in 100 ns and names. }
function ChplChapters(AStream: TStream; AFrom, ATo: Int64): TArray<TAudioChapter>;
var
  B: TBytes;
  P, Count, N, Len: Integer;
begin
  Result := nil;
  B := ReadAt(AStream, AFrom, ATo - AFrom);
  if Length(B) < 6 then
    Exit;
  // version and flags; version 1 has four bytes more before the count
  P := 4;
  if B[0] <> 0 then
    Inc(P, 4);
  if P >= Length(B) then
    Exit;
  Count := B[P];
  Inc(P);
  SetLength(Result, Count);
  N := 0;
  while (N < Count) and (P + 9 <= Length(B)) do
  begin
    Result[N].Start := Be64(B, P) / 10000000;
    Result[N].Duration := 0;
    Len := B[P + 8];
    Result[N].Title := Clean(TextOf(B, P + 9, Len));
    Inc(P, 9 + Len);
    Inc(N);
  end;
  SetLength(Result, N);
end;

{ An .m4b's or .m4a's facts. }
procedure ReadMp4(AStream: TStream; var AFacts: TAudioFacts);
var
  MoovS, MoovE, S, E, S2, E2, At: Int64;
  B, Ids: TBytes;
  Scale: Cardinal;
  I: Integer;
  Id: Cardinal;
  Track, Listed, Best: TArray<TAudioChapter>;
  Wanted: TArray<Cardinal>;
  IsOne: Boolean;
begin
  if not FindBox(AStream, 0, AStream.Size, 'moov', MoovS, MoovE) then
    raise Exception.Create('not an MP4 file, or a damaged one (no "moov")');
  B := TableOf(AStream, MoovS, MoovE, 'mvhd');
  if Length(B) > 4 then
  begin
    // version 1 has 64-bit times: 12 bytes more
    if Length(B) >= 108 then
    begin
      Scale := Be32(B, 16);
      if Scale > 0 then
        AFacts.Duration := Be64(B, 20) / Scale;
    end
    else if Length(B) >= 16 then
    begin
      Scale := Be32(B, 8);
      if Scale > 0 then
        AFacts.Duration := Be32(B, 12) / Scale;
    end;
  end;
  // the chapter tracks the sound's track refers to (tref / chap)
  Wanted := nil;
  At := MoovS;
  while FindBox(AStream, At, MoovE, 'trak', S, E) do
  begin
    if FindBox(AStream, S, E, 'tref', S2, E2) and FindBox(AStream, S2, E2, 'chap', S2, E2) then
    begin
      Ids := ReadAt(AStream, S2, E2 - S2);
      for I := 0 to Length(Ids) div 4 - 1 do
      begin
        SetLength(Wanted, Length(Wanted) + 1);
        Wanted[High(Wanted)] := Be32(Ids, I * 4);
      end;
    end;
    At := E;
  end;
  Best := nil;
  At := MoovS;
  while (Length(Wanted) > 0) and FindBox(AStream, At, MoovE, 'trak', S, E) do
  begin
    B := TableOf(AStream, S, E, 'tkhd');
    Id := 0;
    if Length(B) >= 92 then
      Id := Be32(B, 16)
    else if Length(B) >= 12 then
      Id := Be32(B, 8);
    IsOne := False;
    for I := 0 to High(Wanted) do
      IsOne := IsOne or (Wanted[I] = Id);
    if IsOne then
    begin
      // (a track of chapter pictures has samples and no names)
      Track := TrackChapters(AStream, S, E);
      IsOne := False;
      for I := 0 to High(Track) do
        IsOne := IsOne or (Track[I].Title <> '');
      if IsOne and (Length(Track) > Length(Best)) then
        Best := Track;
    end;
    At := E;
  end;
  AFacts.From := 'chapter track';
  if FindBox(AStream, MoovS, MoovE, 'udta', S, E) then
  begin
    if FindBox(AStream, S, E, 'chpl', S2, E2) then
    begin
      Listed := ChplChapters(AStream, S2, E2);
      if Length(Listed) > Length(Best) then
      begin
        Best := Listed;
        AFacts.From := 'chpl';
      end;
    end;
    // meta is a full box: version and flags first
    if FindBox(AStream, S, E, 'meta', S, E) and FindBox(AStream, S + 4, E, 'ilst', S, E) then
    begin
      AFacts.Title := IlstText(AStream, S, E, #$A9'nam');
      AFacts.Album := IlstText(AStream, S, E, #$A9'alb');
      AFacts.Artist := IlstText(AStream, S, E, #$A9'ART');
      AFacts.AlbumArtist := IlstText(AStream, S, E, 'aART');
      AFacts.Composer := IlstText(AStream, S, E, #$A9'wrt');
      AFacts.Narrator := IlstText(AStream, S, E, #$A9'nrt');
      AFacts.Genre := IlstText(AStream, S, E, #$A9'gen');
      AFacts.Year := YearOf(IlstText(AStream, S, E, #$A9'day'));
      // (zip 863: its line breaks kept - not IlstText)
      B := IlstData(AStream, S, E, 'ldes');
      if Length(B) = 0 then
        B := IlstData(AStream, S, E, 'desc');
      if Length(B) = 0 then
        B := IlstData(AStream, S, E, #$A9'cmt');
      AFacts.About := Trim(TextOf(B, 0, Length(B)));
      B := IlstData(AStream, S, E, 'trkn');
      if Length(B) >= 4 then
        AFacts.Track := Be16(B, 2);
      B := IlstData(AStream, S, E, 'disk');
      if Length(B) >= 4 then
        AFacts.Disc := Be16(B, 2);
    end;
  end;
  AFacts.Chapters := Best;
end;

{ --- MP3 }

{ An ID3v2 synchsafe size. }
function SyncSafe(const AB: TBytes; AP: Integer): Integer;
begin
  Result := ((AB[AP] and $7F) shl 21) or ((AB[AP + 1] and $7F) shl 14) or ((AB[AP + 2] and $7F) shl 7) or
    (AB[AP + 3] and $7F);
end;

{ ID3v2's "unsynchronisation" taken out: the 00 after each FF. }
function Resync(const AB: TBytes): TBytes;
var
  I, N: Integer;
begin
  SetLength(Result, Length(AB));
  N := 0;
  I := 0;
  while I < Length(AB) do
  begin
    Result[N] := AB[I];
    Inc(N);
    if (AB[I] = $FF) and (I + 1 < Length(AB)) and (AB[I + 1] = 0) then
      Inc(I);
    Inc(I);
  end;
  SetLength(Result, N);
end;

{ A text frame's text: its first byte says how it is written. }
function FrameText(const AB: TBytes; AFrom, ACount: Integer): string;
begin
  Result := '';
  if (ACount < 2) or (AFrom + ACount > Length(AB)) then
    Exit;
  case AB[AFrom] of
    1: Result := WideTextOf(AB, AFrom + 1, ACount - 1, False);
    2: Result := WideTextOf(AB, AFrom + 1, ACount - 1, True);
  else
    // Latin 1 by the rules - UTF-8 as often as not
    Result := TextOf(AB, AFrom + 1, ACount - 1);
  end;
end;

{ A time of OverDrive's markers: '1:02:03.500', '2:03'. }
function MarkerTime(const AText: string): Double;
var
  I: Integer;
  Part, Frac: Double;
  InFrac: Boolean;
begin
  Result := 0;
  Part := 0;
  Frac := 0.1;
  InFrac := False;
  for I := 1 to Length(AText) do
    if AText[I] = ':' then
    begin
      Result := (Result + Part) * 60;
      Part := 0;
    end
    else if AText[I] = '.' then
      InFrac := True
    else if (AText[I] >= '0') and (AText[I] <= '9') then
      if InFrac then
      begin
        Part := Part + (Ord(AText[I]) - Ord('0')) * Frac;
        Frac := Frac / 10;
      end
      else
        Part := Part * 10 + Ord(AText[I]) - Ord('0');
  Result := Result + Part;
end;

{ What is between <ATag> and </ATag> in AText from APos, which moves past
  it; '' and APos = 0 when there is no more. }
function Between(const AText, ATag: string; var APos: Integer): string;
var
  A, B: Integer;
  Rest: string;
begin
  Result := '';
  Rest := Copy(AText, APos, MaxInt);
  A := Pos('<' + ATag + '>', Rest);
  if A > 0 then
    B := Pos('</' + ATag + '>', Rest)
  else
    B := 0;
  if B <= A then
  begin
    APos := 0;
    Exit;
  end;
  Result := Copy(Rest, A + Length(ATag) + 2, B - A - Length(ATag) - 2);
  Inc(APos, B + Length(ATag) + 2);
end;

{ XML's five entities as letters. }
function Plain(const AText: string): string;
begin
  Result := StringReplace(AText, '&lt;', '<', [rfReplaceAll]);
  Result := StringReplace(Result, '&gt;', '>', [rfReplaceAll]);
  Result := StringReplace(Result, '&quot;', '"', [rfReplaceAll]);
  Result := StringReplace(Result, '&apos;', '''', [rfReplaceAll]);
  Result := StringReplace(Result, '&amp;', '&', [rfReplaceAll]);
end;

{ The frames of an ID3v2 tag from AFrom to ATo in ATag (a whole tag's, or a
  CHAP frame's own). }
procedure ReadFrames(const ATag: TBytes; AFrom, ATo, AVersion: Integer; var AFacts: TAudioFacts);
var
  Head, Size, P, Q: Integer;
  Id, Text, Marks, Name: string;
  Sub: TAudioFacts;
  C: TAudioChapter;
  I: Integer;
  Good: Boolean;
begin
  if AVersion = 2 then
    Head := 6
  else
    Head := 10;
  P := AFrom;
  while P + Head <= ATo do
  begin
    if ATag[P] = 0 then
      Break;
    Good := True;
    Id := '';
    for I := 0 to 2 + Ord(AVersion > 2) do
    begin
      Good := Good and (ATag[P + I] in [Ord('A')..Ord('Z'), Ord('0')..Ord('9')]);
      Id := Id + Char(ATag[P + I]);
    end;
    if not Good then
      Break;
    case AVersion of
      2: Size := (ATag[P + 3] shl 16) or (ATag[P + 4] shl 8) or ATag[P + 5];
      3: Size := Integer(Be32(ATag, P + 4));
    else
      Size := SyncSafe(ATag, P + 4);
      // some programs write 2.4's sizes as 2.3's: told by what follows
      if (Be32(ATag, P + 4) > 127) and (P + Head + Size + 4 <= ATo) and (ATag[P + Head + Size] <> 0) and
        not (ATag[P + Head + Size] in [Ord('A')..Ord('Z')]) then
        Size := Integer(Be32(ATag, P + 4));
    end;
    if (Size <= 0) or (Size > ATo - P - Head) then
      Break;
    Q := P + Head;
    if Id[1] = 'T' then
    begin
      Text := FrameText(ATag, Q, Size);
      if (Id = 'TXXX') or (Id = 'TXX') then
      begin
        // its name, a zero, its value
        I := Pos(#0, Text);
        Name := LowerCase(Trim(Copy(Text, 1, I - 1)));
        Marks := Copy(Text, I + 1, MaxInt);
        if (I > 0) and (Marks <> '') and (Marks[1] = WideChar($FEFF)) then
          Delete(Marks, 1, 1);
        if I = 0 then
          Name := '';
        if (Name = 'narrator') or (Name = 'narratedby') or (Name = 'narrated by') then
          AFacts.Narrator := Clean(Marks)
        else if (Name = 'overdrive mediamarkers') and (Length(AFacts.Chapters) = 0) then
        begin
          I := 1;
          while (I > 0) and (Length(AFacts.Chapters) < CHAPTERS_MAX) do
          begin
            C := Default(TAudioChapter);
            C.Title := Clean(Plain(Between(Marks, 'Name', I)));
            if I = 0 then
              Break;
            C.Start := MarkerTime(Trim(Between(Marks, 'Time', I)));
            if I > 0 then
            begin
              AFacts.Chapters := AFacts.Chapters + [C];
              AFacts.From := 'OverDrive markers';
            end;
          end;
        end;
      end
      else
      begin
        Text := Clean(Text);
        if (Id = 'TIT2') or (Id = 'TT2') then
          AFacts.Title := Text
        else if (Id = 'TALB') or (Id = 'TAL') then
          AFacts.Album := Text
        else if (Id = 'TPE1') or (Id = 'TP1') then
          AFacts.Artist := Text
        else if (Id = 'TPE2') or (Id = 'TP2') then
          AFacts.AlbumArtist := Text
        else if (Id = 'TCOM') or (Id = 'TCM') then
          AFacts.Composer := Text
        else if (Id = 'TCON') or (Id = 'TCO') then
          AFacts.Genre := Text
        else if (Id = 'TRCK') or (Id = 'TRK') then
          AFacts.Track := LeadingNumber(Text)
        else if (Id = 'TPOS') or (Id = 'TPA') then
          AFacts.Disc := LeadingNumber(Text)
        else if ((Id = 'TYER') or (Id = 'TYE') or (Id = 'TDRC') or (Id = 'TDRL')) and (AFacts.Year = 0) then
          AFacts.Year := YearOf(Text);
      end;
    end
    else if Id = 'CHAP' then
    begin
      // its id, a zero, start and end in ms, two byte offsets, its frames
      I := Q;
      while (I < Q + Size) and (ATag[I] <> 0) do
        Inc(I);
      Inc(I);
      if I + 16 <= Q + Size then
      begin
        C := Default(TAudioChapter);
        C.Start := Be32(ATag, I) / 1000;
        Sub := Default(TAudioFacts);
        ReadFrames(ATag, I + 16, Q + Size, AVersion, Sub);
        C.Title := Sub.Title;
        if AFacts.From <> 'CHAP frames' then
          AFacts.Chapters := nil;
        AFacts.From := 'CHAP frames';
        if Length(AFacts.Chapters) < CHAPTERS_MAX then
          AFacts.Chapters := AFacts.Chapters + [C];
      end;
    end;
    Inc(P, Head + Size);
  end;
end;

{ The frames of the ID3v2 tag of ASize bytes after its ten that ReadFrames
  reads - text and chapters - one after another as in the tag, the others
  (its picture) passed over unread. }
function WantedFrames(AStream: TStream; ASize, AVersion: Integer): TBytes;
var
  Head, N, I: Integer;
  Size, P, Last: Int64;
  H, Next: TBytes;
begin
  Result := nil;
  N := 0;
  if AVersion = 2 then
    Head := 6
  else
    Head := 10;
  P := 10;
  Last := P + ASize;
  while P + Head <= Last do
  begin
    H := ReadAt(AStream, P, Head);
    if Length(H) < Head then
      Break;
    for I := 0 to 2 + Ord(AVersion > 2) do
      if not (H[I] in [Ord('A')..Ord('Z'), Ord('0')..Ord('9')]) then
        Last := 0;
    if Last = 0 then
      Break;
    case AVersion of
      2: Size := (H[3] shl 16) or (H[4] shl 8) or H[5];
      3: Size := Be32(H, 4);
    else
      Size := SyncSafe(H, 4);
      // 2.4's sizes written as 2.3's: told as ReadFrames tells it
      if (Be32(H, 4) > 127) and (P + Head + Size + 4 <= Last) then
      begin
        Next := ReadAt(AStream, P + Head + Size, 1);
        if (Length(Next) = 1) and (Next[0] <> 0) and not (Next[0] in [Ord('A')..Ord('Z')]) then
          Size := Be32(H, 4);
      end;
    end;
    if (Size <= 0) or (Size > Last - P - Head) then
      Break;
    if (H[0] = Ord('T')) or ((H[0] = Ord('C')) and (H[1] = Ord('H'))) then
    begin
      H := ReadAt(AStream, P, Head + Size);
      SetLength(Result, N + Length(H));
      Move(H[0], Result[N], Length(H));
      Inc(N, Length(H));
    end;
    Inc(P, Head + Size);
  end;
  // zeros after the last, as a tag's padding
  SetLength(Result, N + 16);
  FillChar(Result[N], 16, 0);
end;

{ The length of the MP3 whose sound begins at AFrom: its Xing / Info or
  VBRI header's frames; without one, its bytes at the first frame's rate. }
function Mp3Duration(AStream: TStream; AFrom: Int64): Double;
const
  // kbit/s: MPEG 1 layer III, MPEG 2 and 2.5 layer III
  RATES: array[Boolean, 0..15] of Integer = (
    (0, 8, 16, 24, 32, 40, 48, 56, 64, 80, 96, 112, 128, 144, 160, 0),
    (0, 32, 40, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320, 0));
  HZ: array[0..3] of Integer = (44100, 48000, 32000, 0);
var
  B: TBytes;
  P, Version, Hertz, Rate, Samples, X, Side: Integer;
  Frames: Cardinal;
  Sound: Int64;
  One, Mono: Boolean;

  { The frame at AP: sets Version, Hertz, Rate, One, Mono. }
  function FrameAt(AP: Integer): Boolean;
  begin
    Result := False;
    if (AP + 4 > Length(B)) or (B[AP] <> $FF) or ((B[AP + 1] and $E0) <> $E0) then
      Exit;
    Version := (B[AP + 1] shr 3) and 3;
    // layer III only, a version that is, a rate that is
    if (Version = 1) or (((B[AP + 1] shr 1) and 3) <> 1) then
      Exit;
    One := Version = 3;
    Hertz := HZ[(B[AP + 2] shr 2) and 3];
    if Version = 2 then
      Hertz := Hertz div 2
    else if Version = 0 then
      Hertz := Hertz div 4;
    Rate := RATES[One, B[AP + 2] shr 4];
    Mono := (B[AP + 3] shr 6) = 3;
    Result := (Hertz > 0) and (Rate > 0);
  end;

  { The length of the frame FrameAt saw at AP, bytes. }
  function FrameSize(AP: Integer): Integer;
  begin
    if One then
      Result := 144000 * Rate div Hertz
    else
      Result := 72000 * Rate div Hertz;
    Inc(Result, (B[AP + 2] shr 1) and 1);
  end;

  { The first frame with another after it (two bytes of FF Ex are no proof)
    in the first ACount bytes: B and P set. AEnd: one too near their end
    for that is taken too. }
  function FirstFrame(ACount: Integer; AEnd: Boolean): Boolean;
  begin
    B := ReadAt(AStream, AFrom, ACount);
    P := 0;
    while P + 4 <= Length(B) do
    begin
      if FrameAt(P) then
      begin
        X := P + FrameSize(P);
        if X + 4 > Length(B) then
        begin
          if AEnd then
            Break;
        end
        else if FrameAt(X) and FrameAt(P) then
          Break;
      end;
      Inc(P);
    end;
    Result := FrameAt(P);
  end;

begin
  Result := 0;
  if not FirstFrame(FRAME_NEAR, False) and not FirstFrame(FRAME_FAR, True) then
    Exit;
  if One then
    Samples := 1152
  else
    Samples := 576;
  if One then
    if Mono then
      Side := 17
    else
      Side := 32
  else if Mono then
    Side := 9
  else
    Side := 17;
  Frames := 0;
  X := P + 4 + Side;
  if (X + 12 <= Length(B)) and (((B[X] = Ord('X')) and (B[X + 1] = Ord('i')) and (B[X + 2] = Ord('n'))) or
    ((B[X] = Ord('I')) and (B[X + 1] = Ord('n')) and (B[X + 2] = Ord('f')))) then
  begin
    if (B[X + 7] and 1) <> 0 then
      Frames := Be32(B, X + 8);
  end
  else if (P + 36 + 18 <= Length(B)) and (B[P + 36] = Ord('V')) and (B[P + 37] = Ord('B')) and
    (B[P + 38] = Ord('R')) and (B[P + 39] = Ord('I')) then
    Frames := Be32(B, P + 36 + 14);
  if Frames > 0 then
    Exit(Frames / Hertz * Samples);
  Sound := AStream.Size - AFrom - P;
  Result := Sound * 8 / (Rate * 1000.0);
end;

{ An .mp3's facts. }
procedure ReadMp3(AStream: TStream; var AFacts: TAudioFacts);
var
  H, Tag: TBytes;
  Size, P, Version: Integer;
  Sound: Int64;
begin
  // its tag's first frames, its first sound: a few KB of each of a book's
  // files, not the tag's picture (zip 872)
  Few(AStream, True);
  H := ReadAt(AStream, 0, 10);
  Sound := 0;
  if (Length(H) = 10) and (H[0] = Ord('I')) and (H[1] = Ord('D')) and (H[2] = Ord('3')) then
  begin
    Version := H[3];
    Size := SyncSafe(H, 6);
    Sound := 10 + Size;
    if (Version = 4) and ((H[5] and $10) <> 0) then
      Inc(Sound, 10);
    if (Version in [2..4]) and (Size <= TAG_MAX) then
    begin
      if (Size > TAG_WHOLE) and ((H[5] and $C0) = 0) then
        Tag := WantedFrames(AStream, Size, Version)
      else
        Tag := ReadAt(AStream, 10, Size);
      if ((H[5] and $80) <> 0) and (Version < 4) then
        Tag := Resync(Tag);
      P := 0;
      // an extended header
      if (Version > 2) and ((H[5] and $40) <> 0) and (Length(Tag) > 4) then
        if Version = 4 then
          P := SyncSafe(Tag, 0)
        else
          P := Integer(Be32(Tag, 0)) + 4;
      if (P >= 0) and (P < Length(Tag)) then
        ReadFrames(Tag, P, Length(Tag), Version, AFacts);
    end;
  end;
  AFacts.Duration := Mp3Duration(AStream, Sound);
  if AFacts.Duration <= 0 then
    raise Exception.Create('not an MP3 file, or a damaged one (no sound found in it)');
  // ID3v1, the last 128 bytes: only what nothing else said
  if (AFacts.Title = '') and (AFacts.Album = '') and (AFacts.Artist = '') and (AStream.Size > 128) then
  begin
    H := ReadAt(AStream, AStream.Size - 128, 128);
    if (Length(H) = 128) and (H[0] = Ord('T')) and (H[1] = Ord('A')) and (H[2] = Ord('G')) then
    begin
      AFacts.Title := Clean(TextOf(H, 3, 30));
      AFacts.Artist := Clean(TextOf(H, 33, 30));
      AFacts.Album := Clean(TextOf(H, 63, 30));
      AFacts.Year := YearOf(Clean(TextOf(H, 93, 4)));
      if (H[125] = 0) and (AFacts.Track = 0) then
        AFacts.Track := H[126];
    end;
  end;
end;

{ --- the book }

{ Where file AName lies, as a path. }
function PathOf(const AName: string): string;
begin
  if Assigned(AudioPathOf) then
    Result := AudioPathOf(AName)
  else
    Result := AName;
end;

{ File AName's own name ('01.mp3'). }
function NameOf(const AName: string): string;
begin
  Result := ExtractFileName(PathOf(AName));
end;

function AudioFolderOf(const AName: string): string;
begin
  Result := ExtractFilePath(PathOf(AName));
end;

{ What file AFileName says of itself. }
function FactsOf(const AFileName: string): TAudioFacts;
var
  F: TStream;
begin
  Result := Default(TAudioFacts);
  Result.FileName := AFileName;
  Result.From := 'none';
  if Assigned(AudioOpener) then
    F := AudioOpener(AFileName)
  else
    F := TFileStream.Create(AFileName, fmOpenRead or fmShareDenyNone);
  try
    if SameText(ExtractFileExt(AFileName), '.mp3') then
      ReadMp3(F, Result)
    else
      ReadMp4(F, Result);
  finally
    F.Free;
    if Assigned(AudioCloser) then
      AudioCloser(AFileName);
  end;
  if Length(Result.Chapters) = 0 then
    Result.From := 'none';
end;

{ AText with its numbers as one sign and its spaces gone: equal for the
  files of one numbered row. }
function WithoutNumbers(const AText: string): string;
var
  I: Integer;
begin
  Result := '';
  for I := 1 to Length(AText) do
    if (AText[I] >= '0') and (AText[I] <= '9') then
    begin
      if (Result = '') or (Result[Length(Result)] <> '#') then
        Result := Result + '#';
    end
    else if AText[I] <> ' ' then
      Result := Result + AText[I];
  Result := LowerCase(Result);
end;

{ The folder AName is a part of a book ('Disc 1', 'CD2', 'Part 3'), not its
  name. }
function IsDiscName(const AName: string): Boolean;
var
  T: string;
begin
  T := WithoutNumbers(AName);
  Result := (T = 'disc#') or (T = 'disk#') or (T = 'cd#') or (T = 'part#') or (T = '#') or (T = 'mp3') or
    (T = 'audio');
end;

{ A title without "(Unabridged)" and its like. }
function BookTitle(const ATitle: string): string;
const
  EXTRAS: array[0..5] of string = ('(unabridged)', '[unabridged]', '(abridged)', '[abridged]', '- unabridged',
    ': unabridged');
var
  I, P: Integer;
begin
  Result := Trim(ATitle);
  for I := 0 to High(EXTRAS) do
  begin
    P := Pos(EXTRAS[I], LowerCase(Result));
    if P > 1 then
      Result := Trim(Copy(Result, 1, P - 1) + Copy(Result, P + Length(EXTRAS[I]), MaxInt));
  end;
end;

{ A file's name as a chapter's: '03 - The Duke.mp3' is 'The Duke'; a name
  of numbers alone, '' (the caller counts). }
function NameFromFile(const AFileName: string): string;
var
  P: Integer;
begin
  Result := Trim(StringReplace(ChangeFileExt(NameOf(AFileName), ''), '_', ' ', [rfReplaceAll]));
  P := 1;
  while (P <= Length(Result)) and (Pos(Result[P], '0123456789 .-)') > 0) do
    Inc(P);
  if P > 1 then
    Result := Trim(Copy(Result, P, MaxInt));
end;

{ AudioKeyOf: the folder above counts when the folder is only a part's. }
function AudioKeyOf(const AName: string): string;
var
  Folder, Above, Name: string;
begin
  Folder := ExcludeTrailingPathDelimiter(AudioFolderOf(AName));
  Name := ExtractFileName(Folder);
  if IsDiscName(Name) then
  begin
    Above := ExtractFileName(ExcludeTrailingPathDelimiter(ExtractFilePath(Folder)));
    Name := Above + '/' + Name;
  end;
  Result := LowerCase(Name + '/' + NameOf(AName));
end;

{ The .mp3 files beside AOpened, and itself. }
function FilesBeside(const AOpened: string): TArray<string>;
var
  Folder: string;
  Found: TSearchRec;
  Own: Boolean;
begin
  Result := nil;
  Own := False;
  Folder := ExtractFilePath(AOpened);
  if FindFirst(Folder + '*', faAnyFile, Found) = 0 then
    try
      repeat
        if ((Found.Attr and faDirectory) = 0) and SameText(ExtractFileExt(Found.Name), '.mp3') and
          (Found.Name[1] <> '.') and (Length(Result) < PARTS_MAX) then
        begin
          Own := Own or SameText(Folder + Found.Name, AOpened);
          Result := Result + [Folder + Found.Name];
        end;
      until FindNext(Found) <> 0;
    finally
      FindClose(Found);
    end;
  // the opened file's name as the folder has it may differ (a link): it is
  // a part all the same
  if not Own then
    Result := Result + [AOpened];
end;

{ The facts of AFiles, AOpened's (read already) among them; one that cannot
  be read is left out, and in ABad. }
function FactsOfAll(const AFiles: TArray<string>; const AOpened: TAudioFacts;
  var ABad: TArray<string>): TArray<TAudioFacts>;
var
  Name: string;
begin
  Result := nil;
  for Name in AFiles do
    if (AOpened.FileName <> '') and SameText(Name, AOpened.FileName) then
      Result := Result + [AOpened]
    else
      try
        Result := Result + [FactsOf(Name)];
      except
        ABad := ABad + [Name];
      end;
end;

{ Of AAll, the files of the book AOpened is of, in their order. }
function Mp3Parts(const AOpened: TAudioFacts; const AAll: TArray<TAudioFacts>): TArray<TAudioFacts>;
var
  Own: string;
  F, Swap: TAudioFacts;
  I, J: Integer;
  ByNumber, Same: Boolean;

  { AA before AB. }
  function Before(const AA, AB: TAudioFacts): Boolean;
  begin
    if ByNumber then
    begin
      if AA.Disc <> AB.Disc then
        Exit(AA.Disc < AB.Disc);
      Exit(AA.Track < AB.Track);
    end;
    Result := CompareNatural(NameOf(AA.FileName), NameOf(AB.FileName)) < 0;
  end;

begin
  Result := nil;
  Own := WithoutNumbers(ChangeFileExt(NameOf(AOpened.FileName), ''));
  for I := 0 to High(AAll) do
  begin
    F := AAll[I];
    if SameText(F.FileName, AOpened.FileName) then
      Same := True
    else if AOpened.Album <> '' then
      Same := SameText(F.Album, AOpened.Album)
    else if F.Album <> '' then
      Same := False
    else
    begin
      Same := WithoutNumbers(ChangeFileExt(NameOf(F.FileName), '')) = Own;
      // a row of named chapters: each name begins with its number
      if not Same and (Own <> '') and (Own[1] = '#') then
        Same := LeadingNumber(NameOf(F.FileName)) > 0;
      // (a name with no number in it is a book of its own)
      Same := Same and (Pos('#', Own) > 0);
    end;
    if Same then
      Result := Result + [F];
  end;
  if Length(Result) = 0 then
    Result := [AOpened];
  // by the numbers when every file has one of its own
  ByNumber := True;
  for I := 0 to High(Result) do
  begin
    if Result[I].Track <= 0 then
      ByNumber := False;
    for J := 0 to I - 1 do
      if (Result[I].Track = Result[J].Track) and (Result[I].Disc = Result[J].Disc) then
        ByNumber := False;
  end;
  for I := 1 to High(Result) do
  begin
    Swap := Result[I];
    J := I - 1;
    while (J >= 0) and Before(Swap, Result[J]) do
    begin
      Result[J + 1] := Result[J];
      Dec(J);
    end;
    Result[J + 1] := Swap;
  end;
end;

constructor TAudioBook.Create(const AFileName: string);
begin
  Create(AFileName, nil);
end;

constructor TAudioBook.Create(const AFileName: string; const AFiles: TArray<string>);
var
  Facts: TArray<TAudioFacts>;
  One: TAudioFacts;
  Files, Bad: TArray<string>;
begin
  inherited Create;
  // (an address is asked for by opening it)
  if (Pos('://', AFileName) = 0) and not FileExists(AFileName) then
    raise Exception.Create('the file is not there');
  One := FactsOf(AFileName);
  Facts := [One];
  if SameText(ExtractFileExt(AFileName), '.mp3') then
  begin
    Files := AFiles;
    if (Length(Files) = 0) and (Pos('://', AFileName) = 0) then
      Files := FilesBeside(AFileName);
    Bad := nil;
    // (one that cannot be read is no part of it)
    if Length(Files) > 0 then
      Facts := Mp3Parts(One, FactsOfAll(Files, One, Bad));
  end;
  Fill(Facts);
end;

function AudioBooksOf(const AFiles: TArray<string>; out ABad: TArray<string>): TArray<TAudioBook>;
var
  Names: TArray<string>;
  All, Rest, Parts: TArray<TAudioFacts>;
  F: TAudioFacts;
  T: string;
  I, J: Integer;
  Taken: Boolean;
begin
  Result := nil;
  ABad := nil;
  Names := Copy(AFiles, 0, Length(AFiles));
  for I := 1 to High(Names) do
  begin
    T := Names[I];
    J := I - 1;
    while (J >= 0) and (CompareNatural(NameOf(T), NameOf(Names[J])) < 0) do
    begin
      Names[J + 1] := Names[J];
      Dec(J);
    end;
    Names[J + 1] := T;
  end;
  All := FactsOfAll(Names, Default(TAudioFacts), ABad);
  while Length(All) > 0 do
  begin
    Parts := Mp3Parts(All[0], All);
    Result := Result + [TAudioBook.CreateOf(Parts)];
    Rest := nil;
    for F in All do
    begin
      Taken := False;
      for I := 0 to High(Parts) do
        Taken := Taken or SameText(Parts[I].FileName, F.FileName);
      if not Taken then
        Rest := Rest + [F];
    end;
    All := Rest;
  end;
end;

constructor TAudioBook.CreateOf(const AFacts: TArray<TAudioFacts>);
begin
  inherited Create;
  Fill(AFacts);
end;

procedure TAudioBook.Fill(const AFacts: TArray<TAudioFacts>);
var
  Facts: TArray<TAudioFacts>;
  One: TAudioFacts;
  I, J: Integer;
  C: TAudioChapter;
  At: Double;
  Folder, Name: string;
  Same, Alike: Boolean;
begin
  Facts := AFacts;
  One := Facts[0];
  // its name
  FTitle := BookTitle(One.Album);
  if FTitle = '' then
    // (one file named '01.mp3' and nothing more: its folder says it, as
    // many files' does)
    if (Length(Facts) = 1) and ((BookTitle(One.Title) <> '') or (NameFromFile(One.FileName) <> '')) then
    begin
      FTitle := BookTitle(One.Title);
      if FTitle = '' then
        FTitle := Trim(StringReplace(ChangeFileExt(NameOf(One.FileName), ''), '_', ' ', [rfReplaceAll]));
    end
    else
    begin
      Folder := ExcludeTrailingPathDelimiter(AudioFolderOf(One.FileName));
      Name := ExtractFileName(Folder);
      if IsDiscName(Name) and (ExtractFileName(ExcludeTrailingPathDelimiter(ExtractFilePath(Folder))) <> '') then
        Name := ExtractFileName(ExcludeTrailingPathDelimiter(ExtractFilePath(Folder)));
      FTitle := BookTitle(StringReplace(Name, '_', ' ', [rfReplaceAll]));
      if FTitle = '' then
        FTitle := ChangeFileExt(NameOf(One.FileName), '');
    end;
  // who wrote it: the album's artist, unless only the track's says so
  FAuthor := One.AlbumArtist;
  if (FAuthor = '') or SameText(FAuthor, 'Various Artists') or SameText(FAuthor, 'Various') then
    FAuthor := One.Artist;
  FNarrator := One.Narrator;
  if (FNarrator = '') and (One.Composer <> '') and not SameText(One.Composer, FAuthor) then
    FNarrator := One.Composer;
  FGenre := One.Genre;
  FAbout := One.About;
  FYear := One.Year;
  // the files, one after the other, and their chapters
  At := 0;
  SetLength(FParts, Length(Facts));
  FChaptersFrom := Facts[0].From;
  // (every file named alike - the book's name on each - says nothing)
  Same := Length(Facts) > 1;
  for I := 1 to High(Facts) do
    Same := Same and SameText(Facts[I].Title, Facts[0].Title);
  // (and names that differ in their numbers only - "track1", "track2" -
  // name no chapter)
  Alike := True;
  for I := 1 to High(Facts) do
    Alike := Alike and (WithoutNumbers(NameOf(Facts[I].FileName)) =
      WithoutNumbers(NameOf(Facts[0].FileName)));
  for I := 0 to High(Facts) do
  begin
    FParts[I].FileName := Facts[I].FileName;
    FParts[I].Start := At;
    FParts[I].Duration := Facts[I].Duration;
    if Length(Facts[I].Chapters) > 0 then
      for J := 0 to High(Facts[I].Chapters) do
      begin
        C := Facts[I].Chapters[J];
        // (a mark past its file's end is a damaged one)
        if (Facts[I].Duration > 0) and (C.Start >= Facts[I].Duration) then
          Continue;
        C.Start := C.Start + At;
        FChapters := FChapters + [C];
      end
    else
    begin
      C := Default(TAudioChapter);
      C.Start := At;
      if Length(Facts) > 1 then
      begin
        FChaptersFrom := 'the files';
        if not Same then
          C.Title := Facts[I].Title;
        if (C.Title = '') and not Alike then
          C.Title := NameFromFile(Facts[I].FileName);
        // the book's own name, with a number or without: no chapter's
        if SameText(WithoutNumbers(C.Title), WithoutNumbers(FTitle)) or
          SameText(WithoutNumbers(C.Title), WithoutNumbers(FTitle) + '#') then
          C.Title := '';
      end;
      FChapters := FChapters + [C];
    end;
    At := At + Facts[I].Duration;
  end;
  FDuration := At;
  // in order, the first from the start, each to the next one
  for I := 1 to High(FChapters) do
  begin
    C := FChapters[I];
    J := I - 1;
    while (J >= 0) and (FChapters[J].Start > C.Start) do
    begin
      FChapters[J + 1] := FChapters[J];
      Dec(J);
    end;
    FChapters[J + 1] := C;
  end;
  if Length(FChapters) = 0 then
    SetLength(FChapters, 1);
  FChapters[0].Start := 0;
  for I := 0 to High(FChapters) do
  begin
    if I < High(FChapters) then
      FChapters[I].Duration := FChapters[I + 1].Start - FChapters[I].Start
    else
      FChapters[I].Duration := FDuration - FChapters[I].Start;
    if FChapters[I].Duration < 0 then
      FChapters[I].Duration := 0;
    if FChapters[I].Title = '' then
      if Length(FChapters) = 1 then
        FChapters[I].Title := FTitle
      else
        FChapters[I].Title := Format('Chapter %d', [I + 1]);
  end;
end;

function TAudioBook.ChapterAt(APlace: Double): Integer;
begin
  Result := High(FChapters);
  // (a hair's breadth: a place sought is the chapter's own start)
  while (Result > 0) and (FChapters[Result].Start > APlace + 0.05) do
    Dec(Result);
end;

function TAudioBook.PartAt(APlace: Double): Integer;
begin
  Result := High(FParts);
  while (Result > 0) and (FParts[Result].Start > APlace + 0.001) do
    Dec(Result);
end;

function TAudioBook.PlaceIn(APart: Integer; APlace: Double): Double;
begin
  Result := APlace - FParts[APart].Start;
  if Result < 0 then
    Result := 0;
end;

procedure TAudioBook.SetPartDuration(APart: Integer; ADuration: Double);
var
  Shift, After: Double;
  I: Integer;
begin
  if (APart < 0) or (APart > High(FParts)) or (ADuration <= 0) then
    Exit;
  Shift := ADuration - FParts[APart].Duration;
  if Abs(Shift) < 0.5 then
    Exit;
  After := FParts[APart].Start + FParts[APart].Duration;
  FParts[APart].Duration := ADuration;
  for I := APart + 1 to High(FParts) do
    FParts[I].Start := FParts[I].Start + Shift;
  // what started after this file starts later (or earlier) now
  if APart < High(FParts) then
    for I := 1 to High(FChapters) do
      if FChapters[I].Start > After - 0.001 then
        FChapters[I].Start := FChapters[I].Start + Shift;
  FDuration := FDuration + Shift;
  for I := 0 to High(FChapters) do
    if I < High(FChapters) then
      FChapters[I].Duration := FChapters[I + 1].Start - FChapters[I].Start
    else
      FChapters[I].Duration := FDuration - FChapters[I].Start;
end;

end.
