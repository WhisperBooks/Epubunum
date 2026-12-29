(* @abstract(Where the reader keeps its files, and how it writes them: the
  program's and the books' folders, the settings file, a book's index; a
  file written whole (a temporary file, then renamed); a book opened from
  its index; the audio inside a book.)

  Moved out of uMain unchanged (zip 416, the first stage of its split -
  owner 2026-11-28 11:25). No form: any thread. *)

unit uReaderFiles;

interface

// TEpubBook.Create and CreateHeader both take a file name only: Delphi
// warns (W1029) that C++ could not tell them apart, here where the class
// is used - no C++ uses it (zip 341; here since zip 417, as in uMain)
{$WARN DUPLICATE_CTOR_DTOR OFF}

uses
  System.SysUtils, System.Classes,
  // TBookDetails (before the others: a name both have stays theirs)
  uReaderSettings, Epub.Zip, Epub.Book, uPlayer;

{ The folder the program is in - on the Mac the one that holds
  EpubReader.app (ParamStr(0) is inside the signed bundle, which must not
  be written to): Steam's install folder, Manage > Browse local files. }
function ProgramFolder: string;

{ The books folder at first. A Steam build: Books beside the program (on
  the Mac beside EpubReader.app) - a Steam Deck has no file dialog to
  reach anything else, and the folder is easy to find from Steam (Manage
  > Browse local files). Other builds: Documents/EpubReader/Books. Owner,
  2026-11-18; the Mac's Steam build beside the .app, owner 2026-11-19. }
function BooksFolderDefault: string;

{ The settings file (JSON: they will grow), in the EpubUnum settings
  folder shared with EpubBuilder (uEpubUnum): Windows
  %APPDATA%\EpubUnum\EpubReader.json, macOS ~/Library/Application
  Support/EpubUnum/EpubReader.json, Linux $XDG_CONFIG_HOME (else
  ~/.config)/EpubUnum/EpubReader.json. }
function SettingsFile: string;

{ The index of book ABookFile (TEpubBook.SaveIndex: its words and clips
  ready to read, so that it is not parsed again at every opening):
  index\<MD5 of BookKey>.euix beside the settings file - by the book's
  identity, as the covers; the index itself knows whether it is still
  this book's. }
function BookIndexFile(const ABookFile: string): string;

{ A book's identity (zip 531, owner 2026-11-30 20:27: dc:identifier):
  'id:' + its identifier and title (BookIdOf) once they are known for its
  file name (LearnBookId), else its file name in lower case (as before
  531 - a book with no dc:identifier, or one not opened or read since).
  Its index, chapters, page layouts and cover are kept by it. An
  audiobook's (zip 816): 'audio:' + its first file's folder and name
  (AudioKeyOf) - a file is '01.mp3' in many books. Any thread's.
  @param(AName  the book (a path, a content:// address, bookmanager://...))
  @returns(the key) }
function BookKey(const AName: string): string;

{ What the cover chosen in the library goes by: a book's file name; an
  audiobook's key, its folder with it, for many have a '01.mp3' (zip 816).
  @param(AName  an address or a path)
  @returns(the name) }
function LibraryFileName(const AName: string): string;

{ For uAudioBook's AudioOpener: an audiobook's file AName - a books
  folder's opened by Android, a path as a file (zip 816). Any thread's.
  @param(AName  an address or a path)
  @returns(the stream)
  @raises(Exception when it cannot be opened) }
function OpenAudioFile(const AName: string): TStream;

{ ... its AudioCloser: the file OpenAudioFile gave was read.
  @param(AName  its name) }
procedure CloseAudioFile(const AName: string);

{ A and B are the same book (zip 533): the same BookKey - one identity
  once both are known (copies under other file names too), else the same
  file name, as before. Any thread's.
  @param(A  a book)
  @param(B  another)
  @returns(the same book) }
function SameBookKey(const A, B: string): Boolean;

{ Text that may hold a web page's markup (a synopsis) as plain text: its
  paragraphs, a blank line between them. Never shown as a page: it comes from
  a file.
  @param(AText  as written)
  @returns(the text) }
function PlainParagraphs(const AText: string): string;

{ What an EPUB's package document says of the book.
  @param(APackage  the .opf's text)
  @returns(the details) }
function PackageDetails(const APackage: string): TBookDetails;

{ What book AName's file says of it, read now: an EPUB's package, an
  audiobook's tags (its first file's). Any thread's - an address of a books
  folder opened before (BookOpenPath).
  @param(AName  the book)
  @param(AMany  an audiobook of many files: one read by an address has only
    its first opened, and its length is left out)
  @returns(the details)
  @raises(Exception when it cannot be read) }
function ReadBookDetails(const AName: string; AMany: Boolean): TBookDetails;

{ The identity a book's package gives: its dc:identifier and title, in
  lower case ('' when it has no identifier). The title goes with it: some
  books carry a made-up identifier another book has too.
  @param(AIdentifier  its dc:identifier)
  @param(ATitle  its title)
  @returns(what TRecentBook.Id keeps) }
function BookIdOf(const AIdentifier, ATitle: string): string;

{ Book AName's identity AId is known (its package was read): BookKey
  gives it from now on. AMove: the files kept by its file name until now
  (index, chapters, page layouts, cover) are renamed to the identity's
  once - one already there by the identity is kept and the old one left
  for the store to drop. Nothing when AId is '' or known already. Any
  thread's.
  @param(AName  the book)
  @param(AId  BookIdOf's)
  @param(AMove  rename the files (False: the settings' ids at a start)) }
procedure LearnBookId(const AName, AId: string; AMove: Boolean = True);

{ The covers' folder: covers beside the settings file. }
function CoversFolder: string;

{ A temporary name beside AFile, this thread's own (two threads writing
  the same file never share one).
  @param(AFile  the file to be written)
  @returns(the temporary name) }
function TempNameFor(const AFile: string): string;

{ ATemp becomes AFile (an old AFile replaced): the rename makes the new
  file appear whole (zip 390).
  @param(ATemp  the written file)
  @param(AFile  its name)
  @raises(EInOutError when it cannot be renamed) }
procedure ReplaceWith(const ATemp, AFile: string);

{ AFile's size (0 when it is not there).
  @param(AFile  the file)
  @returns(its bytes) }
function FileBytes(const AFile: string): Int64;

{ AStream written to AFile whole: to a temporary file, then renamed.
  @param(AStream  what to write (all of it))
  @param(AFile  the file) }
procedure SaveWhole(AStream: TMemoryStream; const AFile: string);

{ The book file AName to read bytes of: through Epub.Zip's
  EpubStreamOpener when it gives one (a books folder's book on Android:
  its address is no path - zip 350, the owner's debugger: "Cannot create
  file "/content:/com.android..."), else the file. The caller frees it. }
function OpenBookFile(const AName: string): TStream;

{ Where entry AName of AZip lies in the book's file, when it is there as
  it is (stored: EpubBuilder's and most books' audio) - a player that can
  play a part of a file needs no copy of it.
  @param(AOffset  the first byte of the entry's data in the file)
  @param(ASize  its length, bytes)
  @returns(@false when the entry is compressed, encrypted or not there,
    the archive is not a file, or its header cannot be read) }
function AudioInBook(AZip: TEpubZipReader; const AName: string; out AOffset, ASize: Int64): Boolean;

{ Entry AName of AZip as the archive's directory has it - in memory, the
  book's file not read (zip 811: a streamed book's is read in a thread,
  AudioDataAt).
  @param(AHeaderAt  its local header's place in the file)
  @param(ASize  its length, bytes)
  @returns(@false when it is compressed, encrypted or not there) }
function AudioEntry(AZip: TEpubZipReader; const AName: string; out AHeaderAt, ASize: Int64): Boolean;

{ Where the data of a stored entry begins: after its local header, which is
  read - over the network for a streamed book, so in a thread.
  @param(ABook  the book)
  @param(AHeaderAt  AudioEntry's)
  @param(ASize  AudioEntry's)
  @returns(the first byte's place in the file)
  @raises(Exception when it cannot be read or is not there) }
function AudioDataAt(const ABook: string; AHeaderAt, ASize: Int64): Int64;

{ uPlayer's TSoundFind of the reader (zip 811; a thread's): with a Target
  the sound copied out of Source into it, else - and when a streamed book's
  copy on this device cannot be read - the address its server streams it
  from.
  @param(AAsk  the sound)
  @param(ACancelled  asked while it is copied)
  @returns(the file or the address)
  @raises(Exception saying why there is none) }
function FindBookSound(const AAsk: TSoundAsk; ACancelled: TSoundCancelled): string;

{ The extension of APath (a path inside a book) for the extracted copy:
  '.mp3', '.m4a', ... when it is a dot and a few ASCII letters or digits,
  else '' - nothing of the book's path that could name another folder. }
function SafeAudioExtension(const APath: string): string;

{ A and B are the same book: two addresses the same text, two paths the
  same file ('' is no book).
  @param(A  a book's name)
  @param(B  another)
  @returns(the answer) }
function SameBook(const A, B: string): Boolean;

{ Opens ABookFile in full, with its text - from its index when it has one
  that fits, else from the book, writing the index for next time. Touches
  nothing of the window: for a thread. APath: where to read it (the same
  but for a book of the chosen folder: BookOpenPath's, made in the
  window's thread).
  @param(ANote  what was done, for the debug log)
  @returns(the book; the caller frees it)
  @raises(Exception as TEpubBook.Create) }
function OpenBookIndexed(const ABookFile, APath: string; out ANote: string): TEpubBook;

{ EpubBuilder's output folder: the one in its settings ([Folders] Output),
  else its default, Documents/EpubBuilder/Output - the books it makes are
  listed with the reader's own (owner, 2026-11-20). '' when it cannot be
  told. }
function BuilderOutputFolder: string;

implementation

uses
  {$IFDEF MSWINDOWS}
  // RenameFile's inline body expands only with it (H2443, owner's Win64
  // build 2026-11-30, zip 485); first, so the units below win any name
  // both have (DeleteFile is written System.SysUtils.DeleteFile here)
  Winapi.Windows,
  {$ENDIF}
  {$IFDEF POSIX}
  // System.SysUtils.DeleteFile's inline body expands only with it (H2443)
  Posix.Unistd,
  // and RenameFile's (H2443, owner's build 2026-11-27)
  Posix.Stdio,
  {$ENDIF}
  System.IOUtils, System.Hash, System.IniFiles, System.SyncObjs, System.Generics.Collections, Epub.Xml, uBookImport,
  uBookStore, uEpubUnum, uStreamBook, uDebugLog, uAudioBook;

var
  { The identities learnt (LearnBookId): a file name in lower case ->
    BookIdOf's (under BookIdsLock; made at the first). }
  BookIds: TDictionary<string, string>;
  { Guards BookIds. }
  BookIdsLock: TCriticalSection;

const
  { Longest extension kept for an extracted audio file, the dot included. }
  MAX_AUDIO_EXTENSION = 8;

function ProgramFolder: string;
var
  D: string;
begin
  D := ExtractFileDir(ParamStr(0));
  {$IFDEF MACOS}
  // .../EpubReader.app/Contents/MacOS -> ...
  if SameText(ExtractFileName(D), 'MacOS') and SameText(ExtractFileName(ExtractFileDir(D)), 'Contents') and
    SameText(ExtractFileExt(ExtractFileDir(ExtractFileDir(D))), '.app') then
    D := ExtractFileDir(ExtractFileDir(ExtractFileDir(D)));
  {$ENDIF}
  Result := D;
end;

function BooksFolderDefault: string;
begin
  {$IF Defined(STEAMBUILD)}
  Result := System.IOUtils.TPath.Combine(ProgramFolder, 'Books');
  {$ELSE}
  // shared with EpubBuilder (owner, 2026-11-20)
  Result := EpubUnumFolder(EU_BOOKS);
  {$ENDIF}
end;

function SettingsFile: string;
begin
  // the folder shared with EpubBuilder (uEpubUnum; owner, 2026-11-20)
  Result := System.IOUtils.TPath.Combine(EpubUnumConfigFolder, 'EpubReader.json');
end;

{ The indexes' folder: index beside the settings file. }
function IndexFolder: string;
begin
  Result := System.IOUtils.TPath.Combine(ExtractFilePath(SettingsFile), 'index');
end;

function CoversFolder: string;
begin
  Result := System.IOUtils.TPath.Combine(ExtractFilePath(SettingsFile), 'covers');
end;

function BookKey(const AName: string): string;
var
  Name, Id: string;
begin
  if IsAudioBookName(AName) then
    Exit('audio:' + AudioKeyOf(AName));
  Name := LowerCase(BookFileName(AName));
  Result := Name;
  BookIdsLock.Enter;
  try
    if (BookIds <> nil) and BookIds.TryGetValue(Name, Id) then
      Result := 'id:' + Id;
  finally
    BookIdsLock.Leave;
  end;
end;

function LibraryFileName(const AName: string): string;
begin
  if IsAudioBookName(AName) then
    Result := BookKey(AName)
  else
    Result := BookFileName(AName);
end;

function OpenAudioFile(const AName: string): TStream;
begin
  if not IsBookAddress(AName) then
    Exit(TFileStream.Create(AName, fmOpenRead or fmShareDenyNone));
  BookOpenPath(AName);
  try
    Result := OpenBookStream(AName);
  except
    BookRelease(AName);
    raise;
  end;
end;

procedure CloseAudioFile(const AName: string);
begin
  if IsBookAddress(AName) then
    BookRelease(AName);
end;

function SameBookKey(const A, B: string): Boolean;
begin
  Result := (A <> '') and (B <> '') and (BookKey(A) = BookKey(B));
end;

function PlainParagraphs(const AText: string): string;
const
  { The tags that end a line. }
  BREAKS = '|p|div|br|li|ul|ol|h1|h2|h3|h4|h5|h6|blockquote|tr|';
var
  S, Tag, Line: string;
  I, E: Integer;
  Lines: TArray<string>;
begin
  // the tags out - '<' and a letter, '/' or '!': "a < b" stays
  S := '';
  I := 1;
  while I <= Length(AText) do
  begin
    if (AText[I] = '<') and (I < Length(AText)) and CharInSet(AText[I + 1], ['a'..'z', 'A'..'Z', '/', '!']) then
    begin
      E := Pos('>', AText, I);
      if E > 0 then
      begin
        Tag := '';
        Inc(I);
        if AText[I] = '/' then
          Inc(I);
        while (I < E) and CharInSet(AText[I], ['a'..'z', 'A'..'Z', '0'..'9']) do
        begin
          Tag := Tag + LowerCase(AText[I]);
          Inc(I);
        end;
        if (Tag <> '') and (Pos('|' + Tag + '|', BREAKS) > 0) then
          S := S + #10;
        I := E + 1;
        Continue;
      end;
    end;
    S := S + AText[I];
    Inc(I);
  end;
  // entities written twice over ("&amp;quot;", a no-break space)
  S := EpubXmlDecode(StringReplace(S, '&nbsp;', ' ', [rfReplaceAll]));
  S := StringReplace(StringReplace(S, #13#10, #10, [rfReplaceAll]), #13, #10, [rfReplaceAll]);
  Result := '';
  Lines := S.Split([#10]);
  for Line in Lines do
  begin
    // one space for any run of them
    Tag := '';
    for I := 1 to Length(Line) do
      if (Line[I] > ' ') and (Line[I] <> #$A0) then
        Tag := Tag + Line[I]
      else if (Tag <> '') and (Tag[Length(Tag)] <> ' ') then
        Tag := Tag + ' ';
    Tag := Trim(Tag);
    if Tag = '' then
      Continue;
    if Result <> '' then
      Result := Result + #10#10;
    Result := Result + Tag;
  end;
end;

{ The text of ANode with its markup as it was meant: an element's end is
  written as its tag (PlainParagraphs makes lines of them).
  @param(ANode  an element)
  @returns(the text) }
function MarkedText(ANode: TEpubXmlNode): string;
var
  C: TEpubXmlNode;
begin
  Result := '';
  for C in ANode.Children do
    if C.Name = '' then
      Result := Result + C.Text
    else
      Result := Result + '<' + C.LocalName + '>' + MarkedText(C) + '</' + C.LocalName + '>';
end;

{ A language's code in words.
  @param(ACode  'en', 'en-GB', 'eng')
  @returns('English'; the code when it is none of these) }
function LanguageWords(const ACode: string): string;
const
  WORDS: array[0..15, 0..2] of string = (('en', 'eng', 'English'), ('fr', 'fre', 'French'),
    ('de', 'ger', 'German'), ('es', 'spa', 'Spanish'), ('it', 'ita', 'Italian'), ('nl', 'dut', 'Dutch'),
    ('pt', 'por', 'Portuguese'), ('sv', 'swe', 'Swedish'), ('da', 'dan', 'Danish'), ('no', 'nor', 'Norwegian'),
    ('fi', 'fin', 'Finnish'), ('pl', 'pol', 'Polish'), ('ru', 'rus', 'Russian'), ('ja', 'jpn', 'Japanese'),
    ('zh', 'chi', 'Chinese'), ('la', 'lat', 'Latin'));
var
  Code: string;
  I, P: Integer;
begin
  Code := LowerCase(Trim(ACode));
  P := Pos('-', Code);
  if P > 1 then
    Code := Copy(Code, 1, P - 1);
  for I := 0 to High(WORDS) do
    if (Code = WORDS[I, 0]) or (Code = WORDS[I, 1]) then
      Exit(WORDS[I, 2]);
  Result := Trim(ACode);
end;

function PackageDetails(const APackage: string): TBookDetails;
const
  { The subjects shown (a shop's list can be long). }
  GENRES_MOST = 5;
var
  D: TEpubXmlDoc;
  Meta: TEpubXmlNode;
  N, M: TEpubXmlNode;
  Metas: TArray<TEpubXmlNode>;
  Id, Number, Text: string;
  I, Genres: Integer;

  { What an EPUB 3 meta that refines the element AId says: AProp's text. }
  function Refined(const AId, AProp: string): string;
  var
    X: TEpubXmlNode;
  begin
    Result := '';
    if AId <> '' then
      for X in Metas do
        if (X.Attr('refines') = '#' + AId) and SameText(X.Attr('property'), AProp) then
          Exit(Trim(X.InnerText));
  end;

  { ANode (a creator, a contributor) is who reads it. }
  function Reads(ANode: TEpubXmlNode): Boolean;
  begin
    Result := SameText(ANode.Attr('role'), 'nrt') or SameText(Refined(ANode.Attr('id'), 'role'), 'nrt');
  end;

  { AText after AList, a comma between them, once. }
  procedure Add(var AList: string; const AText: string);
  begin
    if (AText = '') or (Pos(', ' + LowerCase(AText) + ', ', ', ' + LowerCase(AList) + ', ') > 0) then
      Exit;
    if AList <> '' then
      AList := AList + ', ';
    AList := AList + AText;
  end;

begin
  Result := Default(TBookDetails);
  D := TEpubXmlDoc.Create(APackage);
  try
    Meta := D.Root.Find('metadata');
    if Meta = nil then
      Exit;
    Metas := nil;
    for M in Meta.FindAll('meta') do
      Metas := Metas + [M];
    N := Meta.Child('title');
    if N <> nil then
      Result.Title := Trim(N.InnerText);
    for N in Meta.FindAll('creator') do
      if Reads(N) then
        Add(Result.Narrator, Trim(N.InnerText))
      else
        Add(Result.Author, Trim(N.InnerText));
    for N in Meta.FindAll('contributor') do
      if Reads(N) then
        Add(Result.Narrator, Trim(N.InnerText));
    N := Meta.Child('publisher');
    if N <> nil then
      Result.Publisher := Trim(N.InnerText);
    // the day it was published, not when the file was made (EPUB 2 says
    // which)
    for N in Meta.FindAll('date') do
    begin
      Text := Trim(N.InnerText);
      if (Result.Year = '') or SameText(N.Attr('event'), 'publication') or
        SameText(N.Attr('event'), 'original-publication') then
        for I := 1 to Length(Text) - 3 do
          if CharInSet(Text[I], ['0'..'9']) and CharInSet(Text[I + 1], ['0'..'9']) and
            CharInSet(Text[I + 2], ['0'..'9']) and CharInSet(Text[I + 3], ['0'..'9']) then
          begin
            // (Calibre's "no date" is the year 101)
            if Copy(Text, I, 4) > '0999' then
              Result.Year := Copy(Text, I, 4);
            Break;
          end;
    end;
    Genres := 0;
    for N in Meta.FindAll('subject') do
      if (Genres < GENRES_MOST) and (Trim(N.InnerText) <> '') then
      begin
        Add(Result.Genre, Trim(N.InnerText));
        Inc(Genres);
      end;
    N := Meta.Child('language');
    if N <> nil then
      Result.Language := LanguageWords(N.InnerText);
    for N in Meta.FindAll('identifier') do
    begin
      Text := StringReplace(StringReplace(LowerCase(Trim(N.InnerText)), '-', '', [rfReplaceAll]), ' ', '',
        [rfReplaceAll]);
      if Text.StartsWith('urn:isbn:') then
        Delete(Text, 1, Length('urn:isbn:'))
      else if Text.StartsWith('isbn:') then
        Delete(Text, 1, Length('isbn:'))
      else if not SameText(N.Attr('scheme'), 'isbn') and not ((Length(Text) = 13) and (Text.StartsWith('978') or
        Text.StartsWith('979'))) then
        Continue;
      if (Result.Isbn = '') and ((Length(Text) = 10) or (Length(Text) = 13)) then
        Result.Isbn := UpperCase(Text);
    end;
    Number := '';
    for M in Metas do
      if SameText(M.Attr('property'), 'media:narrator') then
        Add(Result.Narrator, Trim(M.InnerText))
      else if SameText(M.Attr('name'), 'calibre:series') then
        Result.Series := Trim(M.Attr('content'))
      else if SameText(M.Attr('name'), 'calibre:series_index') then
        Number := Trim(M.Attr('content'))
      else if SameText(M.Attr('property'), 'belongs-to-collection') and (Result.Series = '') then
      begin
        Id := M.Attr('id');
        Result.Series := Trim(M.InnerText);
        Number := Refined(Id, 'group-position');
      end;
    // ('3.0' is 3)
    if Number.EndsWith('.0') then
      Number := Copy(Number, 1, Length(Number) - 2);
    if (Result.Series <> '') and (Number <> '') then
      Result.Series := Result.Series + ', book ' + Number;
    N := Meta.Child('description');
    if N <> nil then
      Result.Synopsis := PlainParagraphs(MarkedText(N));
  finally
    D.Free;
  end;
end;

{ A length in words.
  @param(ASeconds  it)
  @returns('10 h 45 min'; '' = not known) }
function LengthWords(ASeconds: Double): string;
var
  M: Integer;
begin
  M := Round(ASeconds / 60);
  if M <= 0 then
    Result := ''
  else if M < 60 then
    Result := Format('%d min', [M])
  else
    Result := Format('%d h %d min', [M div 60, M mod 60]);
end;

function ReadBookDetails(const AName: string; AMany: Boolean): TBookDetails;
var
  Book: TEpubBook;
  Audio: TAudioBook;
begin
  if IsAudioBookName(AName) then
  begin
    Result := Default(TBookDetails);
    // (a path's other files are found in its folder)
    if IsBookAddress(AName) then
      Audio := TAudioBook.Create(AName, [AName])
    else
      Audio := TAudioBook.Create(AName);
    try
      Result.Title := Audio.Title;
      Result.Author := Audio.Author;
      Result.Narrator := Audio.Narrator;
      Result.Genre := Audio.Genre;
      if Audio.Year > 0 then
        Result.Year := IntToStr(Audio.Year);
      if not AMany or not IsBookAddress(AName) then
        Result.Lasts := LengthWords(Audio.Duration);
      Result.Synopsis := PlainParagraphs(Audio.About);
    finally
      Audio.Free;
    end;
    Exit;
  end;
  Book := TEpubBook.CreateHeader(AName);
  try
    Result := PackageDetails(Book.Zip.ReadText(Book.PackagePath));
    Result.Lasts := LengthWords(Book.MediaDuration);
  finally
    Book.Free;
  end;
end;

function BookIdOf(const AIdentifier, ATitle: string): string;
begin
  if Trim(AIdentifier) = '' then
    Result := ''
  else
    Result := LowerCase(Trim(AIdentifier)) + '|' + LowerCase(Trim(ATitle));
end;

{ The files AFolder\AOld.* renamed AFolder\ANew.* (one there already, and
  a temporary file being written, left as they are).
  @param(AFolder  the folder)
  @param(AOld  the old key's MD5)
  @param(ANew  the new key's MD5)
  @returns(how many were renamed) }
function RenameKeyed(const AFolder, AOld, ANew: string): Integer;
var
  F, Target: string;
begin
  Result := 0;
  if not TDirectory.Exists(AFolder) then
    Exit;
  for F in TDirectory.GetFiles(AFolder, AOld + '.*') do
  begin
    if SameText(ExtractFileExt(F), '.tmp') then
      Continue;
    Target := System.IOUtils.TPath.Combine(AFolder, ANew + Copy(ExtractFileName(F), Length(AOld) + 1, MaxInt));
    if FileExists(Target) then
      Continue;
    if RenameFile(F, Target) then
      Inc(Result);
  end;
end;

procedure LearnBookId(const AName, AId: string; AMove: Boolean);
var
  Name, Was, OldHash, NewHash: string;
  Known: Boolean;
  N: Integer;
begin
  if AId = '' then
    Exit;
  Name := LowerCase(BookFileName(AName));
  if Name = '' then
    Exit;
  BookIdsLock.Enter;
  try
    if BookIds = nil then
      BookIds := TDictionary<string, string>.Create;
    Known := BookIds.TryGetValue(Name, Was);
    if Known and (Was = AId) then
      Exit;
    BookIds.AddOrSetValue(Name, AId);
  finally
    BookIdsLock.Leave;
  end;
  // only from the file name's files: a book whose identity changed (made
  // again) has an index that no longer fits anyway
  if not AMove or Known then
    Exit;
  OldHash := THashMD5.GetHashString(Name);
  NewHash := THashMD5.GetHashString('id:' + AId);
  try
    N := RenameKeyed(IndexFolder, OldHash, NewHash) + RenameKeyed(CoversFolder, OldHash, NewHash);
    if N > 0 then
      DebugLog(Format('library: %s - kept by its identifier now (%d file(s) renamed: index, chapters, page ' +
        'layouts, cover)', [BookFileName(AName), N]));
  except
    on E: Exception do
      DebugLog('library: ' + BookFileName(AName) + ' - its files not renamed to its identifier: ' + E.Message);
  end;
end;

function BookIndexFile(const ABookFile: string): string;
begin
  Result := System.IOUtils.TPath.Combine(IndexFolder, THashMD5.GetHashString(BookKey(ABookFile)) + '.euix');
end;

function TempNameFor(const AFile: string): string;
begin
  Result := AFile + '.' + UIntToStr(UInt64(TThread.Current.ThreadID)) + '.tmp';
end;

procedure ReplaceWith(const ATemp, AFile: string);
begin
  if RenameFile(ATemp, AFile) then
    Exit;
  // Windows renames over no file: the old one goes first
  System.SysUtils.DeleteFile(AFile);
  if not RenameFile(ATemp, AFile) then
  begin
    System.SysUtils.DeleteFile(ATemp);
    raise EInOutError.Create('could not write ' + AFile);
  end;
end;

function FileBytes(const AFile: string): Int64;
begin
  try
    if FileExists(AFile) then
      Result := TFile.GetSize(AFile)
    else
      Result := 0;
  except
    Result := 0;
  end;
end;

procedure SaveWhole(AStream: TMemoryStream; const AFile: string);
var
  Tmp, Why: string;
begin
  // never the last space (zip 397): not written - the book opens the slow
  // way next time
  if not StoreMayWrite(ExtractFilePath(AFile), AStream.Size, Why) then
    raise EInOutError.Create(ExtractFileName(AFile) + ' not written - ' + Why);
  Tmp := TempNameFor(AFile);
  AStream.SaveToFile(Tmp);
  ReplaceWith(Tmp, AFile);
end;

function OpenBookFile(const AName: string): TStream;
begin
  Result := nil;
  if Assigned(EpubStreamOpener) then
    Result := EpubStreamOpener(AName);
  if Result = nil then
    Result := TFileStream.Create(AName, fmOpenRead or fmShareDenyNone);
end;

function AudioEntry(AZip: TEpubZipReader; const AName: string; out AHeaderAt, ASize: Int64): Boolean;
var
  I: Integer;
  E: TEpubZipEntry;
begin
  Result := False;
  AHeaderAt := 0;
  ASize := 0;
  if (AZip = nil) or (AZip.FileName = '') then
    Exit;
  I := AZip.IndexOf(AName);
  if I < 0 then
    Exit;
  E := AZip.Entries[I];
  if (E.Method <> 0) or ((E.Flags and 1) <> 0) or (E.CompressedSize <> E.Size) or (E.Size <= 0) then
    Exit;
  AHeaderAt := E.LocalOffset;
  ASize := E.Size;
  Result := True;
end;

function AudioDataAt(const ABook: string; AHeaderAt, ASize: Int64): Int64;
const
  LOCAL_HEADER = 30;
  LOCAL_SIGNATURE = $04034B50;
var
  F: TStream;
  H: array[0..LOCAL_HEADER - 1] of Byte;
begin
  F := OpenBookFile(ABook);
  try
    F.Position := AHeaderAt;
    if F.Read(H, LOCAL_HEADER) <> LOCAL_HEADER then
      raise Exception.Create('the book ends before its sound');
    if (H[0] or (H[1] shl 8) or (H[2] shl 16) or (Cardinal(H[3]) shl 24)) <> LOCAL_SIGNATURE then
      raise Exception.Create('the sound is not where the book says');
    // after the header: the name and the extra field, then the data
    Result := AHeaderAt + LOCAL_HEADER + (H[26] or (H[27] shl 8)) + (H[28] or (H[29] shl 8));
    if (Result > F.Size) or (ASize > F.Size - Result) then
      raise Exception.Create('the book ends inside its sound');
  finally
    F.Free;
  end;
end;

function AudioInBook(AZip: TEpubZipReader; const AName: string; out AOffset, ASize: Int64): Boolean;
var
  HeaderAt: Int64;
begin
  AOffset := 0;
  Result := AudioEntry(AZip, AName, HeaderAt, ASize);
  if Result then
    try
      AOffset := AudioDataAt(AZip.FileName, HeaderAt, ASize);
    except
      // not readable: the caller extracts, and says why if that fails too
      Result := False;
    end;
end;

type
  { The file a sound is copied into: stops (raises) when nobody waits for
    it any more. }
  TSoundOut = class(TFileStream)
  private
    { Asked at every piece. }
    FCancelled: TSoundCancelled;
  public
    { Writes; raises EAbort when cancelled. }
    function Write(const Buffer; Count: Longint): Longint; override;
  end;

function TSoundOut.Write(const Buffer; Count: Longint): Longint;
begin
  if Assigned(FCancelled) and FCancelled() then
    raise EAbort.Create('no longer wanted');
  Result := inherited Write(Buffer, Count);
end;

{ The sound copied out of AAsk.Source into AAsk.Target, whole or not at all
  (a name of its own until then: one let go may still be at it). }
procedure CopySoundOut(const AAsk: TSoundAsk; ACancelled: TSoundCancelled);
var
  Zip: TEpubZipReader;
  Dst: TSoundOut;
  Part: string;
  I: Integer;
begin
  ForceDirectories(ExtractFilePath(AAsk.Target));
  Part := AAsk.Target + '.' + TGUID.NewGuid.ToString.Substring(1, 8) + '.part';
  DebugLog('sound: copying ' + AAsk.Entry + ' out of ' + AAsk.Source + ' to ' + AAsk.Target);
  try
    // opened anew: the window's is the window's thread's
    Zip := TEpubZipReader.Create(AAsk.Source);
    try
      I := Zip.IndexOf(AAsk.Entry);
      if I < 0 then
        raise Exception.Create(AAsk.Entry + ' is not in the book');
      Dst := TSoundOut.Create(Part, fmCreate);
      try
        Dst.FCancelled := ACancelled;
        Zip.ReadTo(I, Dst);
      finally
        Dst.Free;
      end;
    finally
      Zip.Free;
    end;
    // (one let go before may have finished it)
    if not FileExists(AAsk.Target) then
      ReplaceWith(Part, AAsk.Target)
    else
      System.SysUtils.DeleteFile(Part);
  except
    System.SysUtils.DeleteFile(Part);
    raise;
  end;
  DebugLog(Format('sound: copied out, %d bytes', [FileBytes(AAsk.Target)]));
end;

function FindBookSound(const AAsk: TSoundAsk; ACancelled: TSoundCancelled): string;
var
  DataAt, Size: Int64;
begin
  if AAsk.Target <> '' then
    try
      CopySoundOut(AAsk, ACancelled);
      Exit(AAsk.Target);
    except
      on E: Exception do
      begin
        // a streamed book's copy gone since it was looked at (zip 669:
        // deleted by hand on the Deck): from its server, as if there were
        // none; a compressed sound cannot be
        if (E is EAbort) or not IsStreamName(AAsk.Book) or (AAsk.Size <= 0) then
          raise;
        DebugLog('sound: this device''s copy of the book could not be read (' + E.Message + ') - streamed instead');
      end;
    end;
  try
    // an audiobook's file is the sound, whole (zip 817)
    if AAsk.Entry = '' then
    begin
      DataAt := 0;
      Size := StreamBookSize(AAsk.Book);
    end
    else
    begin
      Size := AAsk.Size;
      DataAt := AudioDataAt(AAsk.Book, AAsk.HeaderAt, Size);
    end;
    Result := StreamAudioUrl(AAsk.Book, DataAt, Size);
    if Result = '' then
      // a web library's book: the reader's own /slice (zip 472) - none when
      // its list has not come or no port was free
      if IsWebName(AAsk.Book) then
        raise Exception.Create('it has not answered, or no port was free for the sound here')
      else
        raise Exception.Create('its BookManager is not on the network now');
  except
    on E: Exception do
      raise Exception.Create('the audio could not be streamed from ' + StreamFolderName(AAsk.Book) + ' - ' +
        E.Message);
  end;
end;

function SafeAudioExtension(const APath: string): string;
var
  I, P: Integer;
begin
  Result := '';
  P := LastDelimiter('.', APath);
  if (P = 0) or (Length(APath) - P + 1 > MAX_AUDIO_EXTENSION) or (P = Length(APath)) then
    Exit;
  for I := P + 1 to Length(APath) do
    if not CharInSet(APath[I], ['a'..'z', 'A'..'Z', '0'..'9']) then
      Exit;
  Result := Copy(APath, P, MaxInt);
end;

function SameBook(const A, B: string): Boolean;
begin
  if (A = '') or (B = '') then
    Exit(False);
  if IsBookAddress(A) or IsBookAddress(B) then
    Result := SameText(A, B)
  else
    Result := SameFileName(ExpandFileName(A), ExpandFileName(B));
end;

function OpenBookIndexed(const ABookFile, APath: string; out ANote: string): TEpubBook;
var
  IndexFile: string;
  M: TMemoryStream;
begin
  Result := nil;
  ANote := '';
  IndexFile := BookIndexFile(ABookFile);
  M := TMemoryStream.Create;
  try
    try
      if FileExists(IndexFile) then
      begin
        M.LoadFromFile(IndexFile);
        M.Position := 0;
        Result := TEpubBook.CreateIndexed(APath, M);
        if Result.FromIndex then
          ANote := Format('open: from its index (%d bytes) - the book''s XML was not read', [M.Size])
        else
          ANote := 'open: its index does not fit (the book changed, or another version) - read in full';
      end
      else
        Result := TEpubBook.Create(APath);
      Result.LoadText;
      if not Result.FromIndex then
        try
          M.Clear;
          Result.SaveIndex(M);
          ForceDirectories(ExtractFilePath(IndexFile));
          // written whole or not at all: a temporary file, then its name
          // (zip 390 - the background preparation writes indexes too, and
          // an app killed half-way left half an index)
          SaveWhole(M, IndexFile);
          if ANote = '' then
            ANote := 'open: read in full';
          ANote := ANote + Format('; index written for next time (%d bytes)', [M.Size]);
        except
          on E: Exception do
          begin
            // no index: the book opens as slowly next time
            System.SysUtils.DeleteFile(IndexFile);
            System.SysUtils.DeleteFile(TempNameFor(IndexFile));
            ANote := ANote + '; index NOT written - ' + E.Message;
          end;
        end;
    except
      FreeAndNil(Result);
      raise;
    end;
  finally
    M.Free;
  end;
end;

function BuilderOutputFolder: string;
var
  Base, Ini: string;
  F: TMemIniFile;
begin
  Result := '';
  try
    // EpubBuilder's settings file (its uBuilder.SettingsFile)
    {$IF Defined(MSWINDOWS)}
    Base := System.IOUtils.TPath.GetHomePath;
    {$ELSEIF Defined(MACOS)}
    Base := System.IOUtils.TPath.Combine(System.IOUtils.TPath.GetHomePath, 'Library/Application Support');
    {$ELSE}
    Base := GetEnvironmentVariable('XDG_CONFIG_HOME');
    if Base = '' then
      Base := System.IOUtils.TPath.Combine(System.IOUtils.TPath.GetHomePath, '.config');
    {$ENDIF}
    // its settings: the shared folder (uEpubUnum); before zip 178 its own
    Ini := System.IOUtils.TPath.Combine(EpubUnumConfigFolder, 'EpubBuilder.ini');
    if not FileExists(Ini) then
      Ini := System.IOUtils.TPath.Combine(System.IOUtils.TPath.Combine(Base, 'EpubBuilder'), 'EpubBuilder.ini');
    if FileExists(Ini) then
    begin
      F := TMemIniFile.Create(Ini, TEncoding.UTF8);
      try
        Result := F.ReadString('Folders', 'Output', '');
      finally
        F.Free;
      end;
    end;
    if Result = '' then
      Result := EpubUnumFolder(EU_TRANSCRIBED);
  except
    Result := '';
  end;
end;

initialization
  BookIdsLock := TCriticalSection.Create;

finalization
  BookIds.Free;
  BookIdsLock.Free;

end.
