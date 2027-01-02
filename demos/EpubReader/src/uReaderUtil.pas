(* @abstract(The reader's small routines with no form in them: what kind
  of build this is, the library's title and sort keys, a word's end of
  phrase, the find box's key, a few log lines.)

  Moved out of uMain unchanged (zip 416, the first stage of its split -
  owner 2026-11-28 11:25). Any thread unless a routine says otherwise. *)

unit uReaderUtil;

interface

uses
  System.SysUtils;

{ @true in a build for a phone, a tablet or a TV box (Android, iOS): no
  menu bar, no mouse, a screen that may be narrow and tall. }
function TouchBuild: Boolean;

{ @true where the reader has a computer's whole screen, laid out to be read
  from across a room and worked with a pad, keys or the mouse's menu: Steam's
  Big Picture, and ALWAYS on Windows (zip 890; the owner, 2027-01-02 16:32:
  "make Windows reader always full screen - the same thing Steam in Big Picture
  does"). EPUBREADER_WINDOW=1 in the environment: the window of before.
  @returns(the answer, the same all through a run but for Steam's) }
function BigScreen: Boolean;

{ @true where the window is the page alone and the pad's menu has the
  rest (Library, Contents, Text size ...): BigScreen, and a
  phone or tablet - no tool bar across the top, no contents panel beside
  the page. Zip 321: on a phone held upright the contents panel left the
  page one word wide. }
function MenuLayout: Boolean;

{ The library's title (zip 396), its name and its count: "Library :
  Private - 40 Books (18 unavailable)" - the unavailable part only when
  there are any (zip 644, the owner: "Public - 2 Books or Private - 40
  Books"; "Library : " before it since zip 653).
  @param(AName  "Library", or the library's name)
  @param(AHere  books that can be read now)
  @param(AAway  books faint: gone, or their BookManager away)
  @returns(the title) }
function LibraryTitle(const AName: string; AHere, AAway: Integer): string;

{ True when word AWord ends a phrase: its last character, after closing
  quotes and brackets, is , ; : . ! ? or a dash (U+2012 - U+2015, which
  EpubUnum leaves on the word before it), or the word closes a bracket. }
function EndsPhrase(const AWord: string): Boolean;

{ AText lower case, without the punctuation around it (EpubWordCore). }
function FindKey(const AText: string): string;

{ Logs what WifiAwake said - nothing where it does nothing (iOS: the
  empty "link: " lines of 2026-11-28).
  @param(AText  its answer) }
procedure LogWifi(const AText: string);


{$IFDEF LINUX}
{ The faces Skia finds for a few family names, and where fontconfig would
  look, into the debug log: inside Steam's Linux runtime the reader crashed
  (access violation reading address 0, in a library) on the first page
  laid out with Skia (owner, Steam Deck, 2026-11-17) - is there a face at
  all? }
procedure LogFontProbe;
{$ENDIF}

{ AName as sorted: 'Isaac Asimov' -> 'Asimov, Isaac' (a name with a
  comma is taken as it is; Jr., Sr., II, III stay with the surname, and
  since zip 642 a particle before it too: 'Ursula K. Le Guin' -> 'Le
  Guin, Ursula K.'; a ';' or '.' left at the end is dropped). }
function AuthorSortOf(const AName: string): string;

{ The key the library sorts a book's author by (zip 642 - the owner: the
  library "sorted by Author ... plainly this is not true"): the FIRST
  creator's name as the book shows it, surname first - one key for every
  book of that author, whatever file-as each book's publisher wrote
  ('Isaac Asimov', 'Scott Card, Orson', 'Cixin Liu' as file-as split the
  owner's library). AAuthor is TRecentBook.Author (the creators, ', '
  between them); a first part of one word followed by another part is an
  inverted name ('Asimov, Isaac') and is kept as it is. AAuthor empty:
  AStored (the file-as kept before), surname first.
  @param(AAuthor  the creators as shown)
  @param(AStored  TRecentBook.AuthorSort)
  @returns(the key, '' = no author) }
function AuthorKeyOf(const AAuthor, AStored: string): string;

{ A BookManager's name without "BookManager on " before it (zip 649):
  "BookManager on pi5" -> "pi5"; a name its owner gave stays as it is.
  @param(AName  the name)
  @returns(the name to show) }
function ServerShortName(const AName: string): string;

{ The year in a dc:date ('1951', '2012-03-01', 'March 1951'): its first
  four digits in a row, 0 when none. }
function YearOf(const ADate: string): Integer;

{ Two sort keys, an empty one after anything (a book without that detail
  goes last), else without case. }
function CompareSortKeys(const X, Y: string): Integer;

{ A title as sorted: without case, and without a leading The / A / An. }
function TitleSortOf(const ATitle: string): string;

{ The font families the page's text can be set in on this device
  (Settings' Font; zip 598): those of READER_FONTS that Skia finds here
  under that very name - looked for once, then remembered. The device's
  own default is not in the list (the menu's "Default", the name '').
  @returns(the names, in READER_FONTS' order; may be empty) }
function ReaderFonts: TArray<string>;

implementation

uses
  // LogFontProbe, ReaderFonts: the faces Skia finds
  System.Skia,
  Epub.Layout, uDebugLog, uSteam;

const
  { The families looked for (ReaderFonts): faces made for reading that
    the systems carry or their users often add - serif first, then sans,
    then two some readers with dyslexia ask for. Only those found are
    offered; none is shipped with the reader. }
  READER_FONTS: array[0..31] of string = ('Georgia', 'Palatino', 'Palatino Linotype', 'Book Antiqua',
    'Charter', 'Iowan Old Style', 'Baskerville', 'Cambria', 'Constantia', 'Times New Roman', 'Literata',
    'Bookerly', 'Noto Serif', 'DejaVu Serif', 'Liberation Serif', 'Verdana', 'Segoe UI', 'Tahoma', 'Calibri',
    'Helvetica Neue', 'Avenir Next', 'Arial', 'Roboto', 'Open Sans', 'Noto Sans', 'DejaVu Sans',
    'Liberation Sans', 'Ubuntu', 'Atkinson Hyperlegible', 'Lexend', 'OpenDyslexic', 'Comic Sans MS');

var
  { ReaderFonts' answer, once looked for. }
  GReaderFonts: TArray<string>;
  { GReaderFonts has been made. }
  GReaderFontsKnown: Boolean;

function TouchBuild: Boolean;
begin
  {$IF Defined(ANDROID) or Defined(IOS)}
  Result := True;
  {$ELSE}
  Result := False;
  {$ENDIF}
end;

function BigScreen: Boolean;
begin
  Result := SteamBigPicture;
  {$IFDEF MSWINDOWS}
  if not Result then
    Result := GetEnvironmentVariable('EPUBREADER_WINDOW') = '';
  {$ENDIF}
end;

function MenuLayout: Boolean;
begin
  Result := BigScreen or TouchBuild;
end;

function LibraryTitle(const AName: string; AHere, AAway: Integer): string;
const
  BOOKS: array[Boolean] of string = ('Books', 'Book');
begin
  // "Library : " before the name (zip 653, the owner's words)
  Result := Format('Library : %s - %d %s', [AName, AHere, BOOKS[AHere = 1]]);
  if AAway > 0 then
    Result := Result + Format(' (%d unavailable)', [AAway]);
end;

function EndsPhrase(const AWord: string): Boolean;
var
  N: Integer;
begin
  Result := False;
  N := Length(AWord);
  if (N > 0) and CharInSet(AWord[N], [')', ']']) then
    Exit(True);
  while (N > 0) and ((AWord[N] = '"') or (AWord[N] = '''') or (Ord(AWord[N]) = $2019) or
    (Ord(AWord[N]) = $201D) or (Ord(AWord[N]) = $BB)) do
    Dec(N);
  if N = 0 then
    Exit;
  Result := CharInSet(AWord[N], [',', ';', ':', '.', '!', '?']) or
    ((Ord(AWord[N]) >= $2012) and (Ord(AWord[N]) <= $2015));
end;

function FindKey(const AText: string): string;
var
  F, L: Integer;
begin
  F := 1;
  L := Length(AText);
  EpubWordCore(AText, F, L);
  Result := LowerCase(Copy(AText, F, L - F + 1));
end;

procedure LogWifi(const AText: string);
begin
  if AText <> '' then
    DebugLog('link: ' + AText);
end;


{$IFDEF LINUX}
procedure LogFontProbe;
const
  NAMES: array[0..5] of string = ('sans-serif', 'serif', 'monospace', 'DejaVu Sans', 'Noto Sans',
    'Liberation Sans');
  {$IFDEF POSIX}
  FOLDERS: array[0..4] of string = ('/etc/fonts', '/usr/share/fonts', '/run/host/fonts',
    '/run/host/user-fonts', '/run/host/local-fonts');
  {$ENDIF}
var
  I: Integer;
  T: ISkTypeface;
  Name, Line: string;
begin
  Line := '';
  for I := -1 to High(NAMES) do
  begin
    if I < 0 then
      Name := GetEnvironmentVariable('EPUBREADER_FONT')
    else
      Name := NAMES[I];
    if Name = '' then
      Continue;
    try
      T := TSkTypeface.MakeFromName(Name, TSkFontStyle.Create(TSkFontWeight.Normal, TSkFontWidth.Normal,
        TSkFontSlant.Upright));
      if T = nil then
        Line := Line + Format('%s -> NONE; ', [Name])
      else
        Line := Line + Format('%s -> %s; ', [Name, T.FamilyName]);
    except
      on E: Exception do
        Line := Line + Format('%s -> %s: %s; ', [Name, E.ClassName, E.Message]);
    end;
  end;
  DebugLog('fonts: ' + Line);
  {$IFDEF POSIX}
  Line := '';
  for I := 0 to High(FOLDERS) do
    if DirectoryExists(FOLDERS[I]) then
      Line := Line + FOLDERS[I] + ' yes; '
    else
      Line := Line + FOLDERS[I] + ' NO; ';
  DebugLog('fonts: folders ' + Line + 'FONTCONFIG_FILE=' + GetEnvironmentVariable('FONTCONFIG_FILE') +
    ' FONTCONFIG_PATH=' + GetEnvironmentVariable('FONTCONFIG_PATH'));
  {$ENDIF}
end;
{$ENDIF}

{ AWord is a particle that belongs with the surname after it ('Le' of Le
  Guin, 'van' of van Vogt).
  @param(AWord  a word of a name)
  @returns(the answer) }
function IsNameParticle(const AWord: string): Boolean;
const
  PARTICLES: array[0..15] of string = ('le', 'la', 'de', 'du', 'da', 'di', 'del', 'della', 'des', 'van',
    'von', 'der', 'den', 'ten', 'ter', 'st.');
var
  P: string;
begin
  for P in PARTICLES do
    if SameText(AWord, P) then
      Exit(True);
  Result := False;
end;

function AuthorSortOf(const AName: string): string;
var
  Words: TArray<string>;
  Last, Rest, Tail: string;
  N, I: Integer;
begin
  Result := Trim(AName).TrimRight([';', ' ']);
  if (Result = '') or (Pos(',', Result) > 0) then
    Exit;
  Words := Result.Split([' '], TStringSplitOptions.ExcludeEmpty);
  N := Length(Words);
  if N < 2 then
    Exit;
  Last := Words[N - 1];
  Tail := UpperCase(Last.TrimRight(['.', ',']));
  if (N > 2) and ((Tail = 'JR') or (Tail = 'SR') or (Tail = 'II') or (Tail = 'III') or (Tail = 'IV')) then
  begin
    Dec(N);
    Last := Words[N - 1] + ' ' + Last;
  end;
  // a particle before the surname goes with it (zip 642): Le Guin, van
  // Vogt, de Camp, du Maurier
  if (N > 2) and IsNameParticle(Words[N - 2]) then
  begin
    Dec(N);
    Last := Words[N - 1] + ' ' + Last;
  end;
  Rest := '';
  for I := 0 to N - 2 do
    if Rest = '' then
      Rest := Words[I]
    else
      Rest := Rest + ' ' + Words[I];
  Result := Last + ', ' + Rest;
end;

function AuthorKeyOf(const AAuthor, AStored: string): string;
var
  Parts: TArray<string>;
  First: string;
begin
  Parts := Trim(AAuthor).Split([', '], TStringSplitOptions.ExcludeEmpty);
  if Length(Parts) = 0 then
  begin
    // no creators kept: the file-as of before, surname first
    Result := AuthorSortOf(AStored);
    Exit;
  end;
  First := Trim(Parts[0]).TrimRight([';', ' ']);
  // 'Asimov, Isaac' (one creator written surname first): kept so
  if (Length(Parts) > 1) and (Pos(' ', First) = 0) then
    Result := First + ', ' + Trim(Parts[1]).TrimRight([';', ' '])
  else
    Result := AuthorSortOf(First);
end;

function ServerShortName(const AName: string): string;
const
  { What BookManager's own name begins with. }
  PREFIX = 'BookManager on ';
begin
  Result := Trim(AName);
  if (Length(Result) > Length(PREFIX)) and SameText(Copy(Result, 1, Length(PREFIX)), PREFIX) then
    Result := Trim(Copy(Result, Length(PREFIX) + 1, MaxInt));
end;

function YearOf(const ADate: string): Integer;
var
  I: Integer;
begin
  for I := 1 to Length(ADate) - 3 do
    if CharInSet(ADate[I], ['0'..'9']) and CharInSet(ADate[I + 1], ['0'..'9']) and
      CharInSet(ADate[I + 2], ['0'..'9']) and CharInSet(ADate[I + 3], ['0'..'9']) then
      Exit(StrToIntDef(Copy(ADate, I, 4), 0));
  Result := 0;
end;

function CompareSortKeys(const X, Y: string): Integer;
begin
  if (X = '') <> (Y = '') then
    Exit(Ord(X = '') - Ord(Y = ''));
  Result := CompareText(X, Y);
end;

function TitleSortOf(const ATitle: string): string;
begin
  Result := LowerCase(Trim(ATitle));
  if Result.StartsWith('the ') then
    Result := Copy(Result, 5, MaxInt)
  else if Result.StartsWith('an ') then
    Result := Copy(Result, 4, MaxInt)
  else if Result.StartsWith('a ') then
    Result := Copy(Result, 3, MaxInt);
end;

function ReaderFonts: TArray<string>;
var
  I: Integer;
  T: ISkTypeface;
  Line: string;
begin
  if GReaderFontsKnown then
    Exit(GReaderFonts);
  GReaderFontsKnown := True;
  GReaderFonts := nil;
  Line := '';
  for I := Low(READER_FONTS) to High(READER_FONTS) do
    try
      T := TSkTypeface.MakeFromName(READER_FONTS[I], TSkFontStyle.Create(TSkFontWeight.Normal,
        TSkFontWidth.Normal, TSkFontSlant.Upright));
      // (a name not known gives none, or the system's stand-in under
      // another name: neither is that font)
      if (T <> nil) and SameText(T.FamilyName, READER_FONTS[I]) then
      begin
        GReaderFonts := GReaderFonts + [READER_FONTS[I]];
        Line := Line + READER_FONTS[I] + '; ';
      end;
    except
      on E: Exception do
        DebugLog(Format('fonts: %s - %s: %s', [READER_FONTS[I], E.ClassName, E.Message]));
    end;
  DebugLog(Format('fonts: %d of %d reading fonts found here - %s', [Length(GReaderFonts),
    Length(READER_FONTS), Line]));
  Result := GReaderFonts;
end;

end.
