(* @abstract(The reader's library list and its settings file: a book of
  the library (TRecentBook) with its reading place and details, the
  library's orders, and EpubReader.json read and written
  (TReaderSettings).)

  Moved out of uMain (zip 420, the second stage of its split - owner
  2026-11-28 11:25 / 11:54), the same JSON read and written the same way:
  LoadSettings / SaveSettings are now the form's fields copied into a
  TReaderSettings and back (uMain's CurrentSettings). No form: any thread,
  though the reader calls them from the window's. *)

unit uReaderSettings;

interface

// TEpubBook.Create and CreateHeader both take a file name only: Delphi
// warns (W1029) that C++ could not tell them apart, here where the class
// is used - no C++ uses it (zip 341; zip 417's rule)
{$WARN DUPLICATE_CTOR_DTOR OFF}

uses
  System.SysUtils, Epub.Book,
  // TStorePlace (zip 669)
  uBookStore;

type
  { The library's order (zip 340): as last opened, or by a book's details.
    The book read last stays first (the large cover) in every order. }
  TLibrarySort = (lsRecent, lsTitle, lsAuthor, lsYear, lsGenre);

  { What is highlighted while the book is read aloud (zip 352; owner
    15:53 - 15:55, "all options are valid"): the word alone, or the phrase
    or the sentence it is in - all of it or only up to the word
    (trailing), with or without the word over it in its own colour (zip
    353: three menu rows, owner 16:22); or nothing at all (huOff, zip 765 -
    the owner 2026-12-09 17:55: "we'll want to add "Off" and get it to do
    just that": the page still follows the reading). }
  THighlightUnit = (huWord, huPhrase, huSentence, huOff);

  { What Book details shows of a book (zip 863; here since zip 864, where
    uMain's form can see it): what its file says of it,
    '' for what it does not say. }
  TBookDetails = record
    { Its title. }
    Title: string;
    { Who wrote it. }
    Author: string;
    { Who reads it. }
    Narrator: string;
    { The year it was published. }
    Year: string;
    { Who published it. }
    Publisher: string;
    { Its subjects. }
    Genre: string;
    { The series it is in, and its number there. }
    Series: string;
    { Its language, in English words where known. }
    Language: string;
    { Its ISBN. }
    Isbn: string;
    { Its sound's length. }
    Lasts: string;
    { What it is about: paragraphs, a blank line between them, no markup. }
    Synopsis: string;
  end;

  { A book in the Recently Opened list, with where its reader left off. }
  TRecentBook = record
    { The EPUB file. }
    FileName: string;
    { Its title (the menu shows it). }
    Title: string;
    { Its authors, as the book names them ('Isaac Asimov'). }
    Author: string;
    { The first author as sorted ('Asimov, Isaac'): the book's file-as,
      else made from the name. }
    AuthorSort: string;
    { The year of its date (dc:date - often the edition's, not the first
      printing's), 0 = none. }
    Year: Integer;
    { Its first subject (dc:subject - often a genre), '' = none. }
    Genre: string;
    { Author, AuthorSort, Year and Genre have been read (books of the
      library from before zip 340 have not: read when an order needs
      them). }
    Meta: Boolean;
    { The word the reader was at (index into the book's Words), -1 = the
      start. }
    Word: Integer;
    { The same place without the book's word numbers: the document
      (index into Documents) and the word in it, -1 = not known. A page
      can be shown from these before the whole book is read (zip 332). }
    Doc, DocWord: Integer;
    { An audiobook's place, seconds from its start (zip 813; Word, Doc and
      DocWord mean nothing for one). Settings key "place". }
    Place: Double;
    { An audiobook of many files: their names, in order - all in the folder
      of the first, FileName (zip 816). nil for one file. Settings key
      "files". }
    Files: TArray<string>;
    { Times opened (0: prepared or listed, never read) - what makes way in
      the store first (zip 397). Kept per book for now: per user later
      (owner 21:25, family access "for later on"). }
    Opens: Integer;
    { When last opened (0: not known - opened before zip 397). }
    LastOpen: TDateTime;
    { The streamed book (bookmanager://ID/path) this entry was read as
      before it was read from the device's own copy ('' = none known; zip
      453): removing that copy goes back to it even while BookManager is
      away, whose list is not known then. Settings key "stream". }
    Stream: string;
    { Its identity (zip 531: BookIdOf - dc:identifier and title; '' = not
      read yet, or it has no identifier): learnt where its package is read
      (SetBookMeta), kept so that BookKey knows it from the start. Settings
      key "id". }
    Id: string;
  end;

  { What EpubReader.json keeps (LoadSettings / SaveSettings): the form's
    fields of the same names. }
  TReaderSettings = record
    { Dark mode (before zip 714 the only choice; now whether the theme in
      use is dark - written for a build before themes). }
    Dark: Boolean;
    { The theme by its name - uReaderThemes' row or "System" (zip 714,
      "theme"); '' = a file from before themes (Dark or Light by Dark). }
    Theme: string;
    { The user's theme colours (zip 720, "themeColours"): a line each,
      "<theme>.<role>=RRGGBB" or "<theme>.wordMark=box" /
      "<theme>.sentenceMark=underline" - a built-in theme's changes, and
      User-Defined's every colour. }
    ThemeColours: string;
    { The library leaves out the books that cannot be read now (the
      menu's Show unavailable books: Off; zip 583). }
    HideUnavailable: Boolean;
    { The library's columns as the user set them; 0 = Auto (zip 595). }
    LibColumns: Integer;
    { The current book's cover is one tile like the others (zip 595). }
    LibPlain: Boolean;
    { The page's font family; '' = the device's default (zip 598). }
    ReadFont: string;
    { The debug notes menu (written every time, to be set by hand). }
    Debug: Boolean;
    { Text size. }
    TextSize: Double;
    { Read: TextSize came from the file (10 - 60). }
    TextSizeRead: Boolean;
    { Speed (written: the one asked for; read: as kept, the form keeps it
      to the slider's range). }
    Speed: Double;
    { Read: Speed came from the file. }
    SpeedRead: Boolean;
    { The library's order. }
    LibrarySort: TLibrarySort;
    { What is highlighted while reading aloud. }
    HighUnit: THighlightUnit;
    { Only up to the word. }
    HighTrailing: Boolean;
    { The word over the phrase / sentence in its own colour. }
    HighWord: Boolean;
    { The book plays on when the app is left or the device locked (a
      phone, tablet, TV; Off by default - zip 463). }
    PlayBackground: Boolean;
    { Reading along turns whole pages instead of gliding each line to the
      middle ("followPage"; Off by default - zip 766). }
    FollowPage: Boolean;
    { The reader's network stays on while a book is read along
      ("networkWhileReading": true; zip 772 - the owner 2026-12-11 19:12:
      "No Wifi while Reading from Reader itself"). Off by default: paused
      while a book read from the device shows. }
    NetWhileReading: Boolean;
    { A TV: no remote picture at a press ("remotePresses": false; zip
      509 - the picture shows unless turned off on the Remote page). }
    RemotePressesOff: Boolean;
    { The link: who this reader is. }
    LinkId: string;
    { The link: the BookManagers paired, token=id a line (zip 697; before
      it token=name). Settings key "linkTokens". }
    LinkTokens: string;
    { The link: each paired BookManager's id with its token, id=token a
      line (zip 649 - 696). Settings key "linkIds": READ ONLY since zip
      697, for the change-over to token=id lines; never written. }
    LinkIds: string;
    { The link: the name each paired BookManager was last heard by, id=name
      a line (zip 697) - shown for one paired and not on the network.
      Settings key "linkNames". }
    LinkNames: string;
    { The link: where each paired BookManager was last reached, id=host:port
      a line (zip 671) - asked there for /info, whether its announcements
      reach this device or not. Settings key "linkHosts". }
    LinkHosts: string;
    { The link site (link.epubunum.com; zip 638): this reader's key there,
      which Register gave ('' = not made known yet). A SECRET: never
      logged. Settings key "siteKey". }
    SiteKey: string;
    { The link site: an account has this reader (the code was typed on
      the site). Settings key "siteClaimed". }
    SiteClaimed: Boolean;
    { The link site: the tokens of LinkTokens that came by a ticket of
      the site (a line each) - what Sign out of the link site forgets.
      Settings key "siteTokens". }
    SiteTokens: string;
    { Bedtime's book (zip 705, notes/ui-design.md 6b): the file the
      bookmarks below are of ('' = none). Settings key "bedBook". }
    BedBook: string;
    { Bedtime's bookmarks, the last 12: "yyyy-mm-dd hh:nn:ss=clip" a line,
      the oldest first. Settings key "bedMarks". }
    BedMarks: string;
    { The parts chosen in the plays (zip 882), a line each, the newest
      first: BookKey, a tab, the speakers as the book names them with "|"
      between ("" = nobody: everyone is heard). Settings key "parts". }
    Parts: string;
    { An iPhone / iPad: BookManager's address as typed (zip 409). }
    ManagerHost: string;
    { The library chosen in Select Library (zip 471: "bookmanager",
      "public"; '' = none chosen yet - BookManager when paired, else
      Public). }
    ChosenLibrary: string;
    { The Books folder Download book last wrote to (zip 501 - Android's
      answer chosen first the next time; '' = the built-in one; every reader
      since zip 683: Download to's first row when it has room). Settings
      key "downloadTo". }
    DownloadTo: string;
    { The store's size, MB (0: the device's default). }
    StoreMB: Integer;
    { Android: the books folders chosen. }
    BooksTrees: TArray<string>;
    { A TV: the BookManagers whose books were put in the library. }
    StreamSeen: TArray<string>;
    { The files Download book wrote (zip 648, whole paths): what a
      desktop's This book > Remove the copy may delete - the desktop's
      other books are the user's own files. Settings key "downloads". }
    Downloads: TArray<string>;
    { The storage places in their order of use (zip 669 - notes/
      ui-design.md 3, "Storage - a general rule"); none kept: this
      device's own only. Settings key "storage". }
    Storage: TArray<TStorePlace>;
    { Another books folder, put in the file by hand (read, never written). }
    BooksFolder: string;
    { EpubBuilder's books the library had seen (lower case) - not used
      since zip 558, kept as read. }
    Seen: TArray<string>;
    { The library, the latest read first. }
    Recent: TArray<TRecentBook>;
  end;

const
  { The library's orders as the settings file keeps them (the menus'
    names are uMain's LIBRARY_SORT_NAMES). }
  LIBRARY_SORT_KEYS: array[TLibrarySort] of string = ('recent', 'title', 'author', 'year', 'genre');
  { What is highlighted, as the settings file keeps it (the menus'
    names are uMain's HIGHLIGHT_NAMES). }
  HIGHLIGHT_KEYS: array[THighlightUnit] of string = ('word', 'phrase', 'sentence', 'off');

{ Fills R's Author, AuthorSort, Year, Genre and Id from ABook (open, or
  its package only); the identity learnt for R.FileName (LearnBookId -
  set R.FileName first).
  @param(R  the library's entry)
  @param(ABook  the book) }
procedure SetBookMeta(var R: TRecentBook; ABook: TEpubBook);

{ The library's books in the order shown (indexes into ARecent): the one
  read last first, the others by ASort - then by author, then by title,
  then as last opened.
  @param(ARecent  the library)
  @param(ASort  the order)
  @returns(the indexes) }
function LibraryOrderOf(const ARecent: TArray<TRecentBook>; ASort: TLibrarySort): TArray<Integer>;

{ Index in ARecent of the book AFileName - the same book by its identity
  (zip 533: SameBookKey - its dc:identifier once known, else the file
  name without folder, as before), -1 when none.
  @param(ARecent  the library)
  @param(AFileName  the book)
  @returns(the index) }
function RecentIndexOf(const ARecent: TArray<TRecentBook>; const AFileName: string): Integer;

{ Reads AFile (EpubReader.json) over S: what it has replaces S's values,
  what it lacks leaves them (the library and the lists start empty once
  the file is read). TextSizeRead / SpeedRead say whether those came.
  @param(AFile  the settings file)
  @param(S  the settings as they are; on return as read)
  @returns(@false when there is no file or it is not a JSON object -
    nothing was read; @true otherwise, also when reading it failed half
    way: what was read before stays) }
function ReadReaderSettings(const AFile: string; var S: TReaderSettings): Boolean;

{ Writes S to AFile (EpubReader.json) whole: a temporary file, then
  renamed; not written when it would take the device's last space (logged).
  Errors leave the file there as it was.
  @param(AFile  the settings file)
  @param(S  the settings) }
procedure WriteReaderSettings(const AFile: string; const S: TReaderSettings);

implementation

uses
  System.Classes, System.IOUtils, System.JSON, System.Generics.Collections, System.Generics.Defaults,
  uDebugLog, uBookImport, uReaderFiles, uReaderUtil,
  // LinkPrivateFile (zip 660)
  uLink;

{ The addresses kept checked (zip 691 - the owner 2026-12-06 15:04: "I
  shouldn't be able to type an invalid IP address and have it continue"):
  a typed address (ManagerHost) or a line of LinkHosts that is not an
  address (uLink.LinkAddressOk) is logged and forgotten - written without
  it at the next save. }
procedure DropBadHosts(var S: TReaderSettings);
var
  Lines: TStringList;
  I: Integer;
  Why: string;
begin
  if (S.ManagerHost <> '') and not LinkAddressOk(S.ManagerHost, Why) then
  begin
    DebugLog(Format('settings: BookManager''s typed address "%s" forgotten - %s', [LinkTidy(S.ManagerHost),
      Why]));
    S.ManagerHost := '';
  end;
  if S.LinkHosts = '' then
    Exit;
  Lines := TStringList.Create;
  try
    Lines.Text := S.LinkHosts;
    for I := Lines.Count - 1 downto 0 do
      if Trim(Lines[I]) = '' then
        Lines.Delete(I)
      else if (Lines.Names[I] = '') or not LinkAddressOk(Lines.ValueFromIndex[I], Why) then
      begin
        DebugLog(Format('settings: where a BookManager was reached, "%s", forgotten - %s', [LinkTidy(Lines[I]),
          Why]));
        Lines.Delete(I);
      end;
    S.LinkHosts := Lines.Text;
  finally
    Lines.Free;
  end;
end;

procedure SetBookMeta(var R: TRecentBook; ABook: TEpubBook);
var
  I: Integer;
begin
  R.Author := '';
  for I := 0 to ABook.Creators.Count - 1 do
    if R.Author = '' then
      R.Author := ABook.Creators[I]
    else
      R.Author := R.Author + ', ' + ABook.Creators[I];
  if ABook.CreatorFileAs <> '' then
    R.AuthorSort := ABook.CreatorFileAs
  else if ABook.Creators.Count > 0 then
    R.AuthorSort := AuthorSortOf(ABook.Creators[0])
  else
    R.AuthorSort := '';
  R.Year := YearOf(ABook.Date);
  if ABook.Subjects.Count > 0 then
    R.Genre := ABook.Subjects[0]
  else
    R.Genre := '';
  R.Meta := True;
  // its identity (zip 531): its files kept by it from now on
  R.Id := BookIdOf(ABook.Identifier, ABook.Title);
  LearnBookId(R.FileName, R.Id);
end;

function LibraryOrderOf(const ARecent: TArray<TRecentBook>; ASort: TLibrarySort): TArray<Integer>;
var
  I: Integer;
  Rest: TArray<Integer>;
  Books: TArray<TRecentBook>;
  Sort: TLibrarySort;
begin
  // the comparer's own copies (a closure captures no parameter)
  Books := ARecent;
  Sort := ASort;
  SetLength(Result, Length(Books));
  for I := 0 to High(Result) do
    Result[I] := I;
  if (Sort = lsRecent) or (Length(Result) < 3) then
    Exit;
  // the book read last stays first (its large cover): the rest in order
  Rest := Copy(Result, 1, MaxInt);
  TArray.Sort<Integer>(Rest, TComparer<Integer>.Construct(
    function(const A, B: Integer): Integer
    var
      RA, RB: TRecentBook;
      TA, TB: string;
    begin
      RA := Books[A];
      RB := Books[B];
      TA := RA.Title;
      if TA = '' then
        TA := BookFileName(RA.FileName);
      TB := RB.Title;
      if TB = '' then
        TB := BookFileName(RB.FileName);
      Result := 0;
      case Sort of
        // the first creator's name, surname first - not each publisher's
        // file-as (zip 642)
        lsAuthor:
          Result := CompareSortKeys(AuthorKeyOf(RA.Author, RA.AuthorSort), AuthorKeyOf(RB.Author, RB.AuthorSort));
        lsYear:
          if (RA.Year = 0) <> (RB.Year = 0) then
            Result := Ord(RA.Year = 0) - Ord(RB.Year = 0)
          else
            Result := RA.Year - RB.Year;
        lsGenre:
          Result := CompareSortKeys(RA.Genre, RB.Genre);
      end;
      // then by author (a year's or a genre's books), then by title
      if (Result = 0) and (Sort in [lsYear, lsGenre]) then
        Result := CompareSortKeys(AuthorKeyOf(RA.Author, RA.AuthorSort), AuthorKeyOf(RB.Author, RB.AuthorSort));
      if Result = 0 then
        Result := CompareText(TitleSortOf(TA), TitleSortOf(TB));
      // the same: as last opened
      if Result = 0 then
        Result := A - B;
    end));
  for I := 0 to High(Rest) do
    Result[I + 1] := Rest[I];
end;

function RecentIndexOf(const ARecent: TArray<TRecentBook>; const AFileName: string): Integer;
var
  I: Integer;
begin
  for I := 0 to High(ARecent) do
    // by the book's identity (zip 533: BookKey - its file name until its
    // dc:identifier is known)
    if SameBookKey(ARecent[I].FileName, AFileName) then
      Exit(I);
  Result := -1;
end;

function ReadReaderSettings(const AFile: string; var S: TReaderSettings): Boolean;
var
  V: TJSONValue;
  O, E: TJSONObject;
  A: TJSONArray;
  Names: TJSONArray;
  I, K: Integer;
  Size, Speed, When: Double;
  R: TRecentBook;
  Folder: string;
  Sort: TLibrarySort;
  High_: THighlightUnit;
  Place: TStorePlace;
  On_: Boolean;
begin
  Result := False;
  S.TextSizeRead := False;
  S.SpeedRead := False;
  if not FileExists(AFile) then
    Exit;
  try
    V := TJSONObject.ParseJSONValue(TFile.ReadAllText(AFile, TEncoding.UTF8));
    try
      if not (V is TJSONObject) then
        Exit;
      Result := True;
      O := TJSONObject(V);
      O.TryGetValue<Boolean>('dark', S.Dark);
      O.TryGetValue<string>('theme', S.Theme);
      O.TryGetValue<string>('themeColours', S.ThemeColours);
      O.TryGetValue<Boolean>('hideUnavailable', S.HideUnavailable);
      O.TryGetValue<Integer>('libraryColumns', S.LibColumns);
      O.TryGetValue<Boolean>('libraryPlain', S.LibPlain);
      O.TryGetValue<string>('font', S.ReadFont);
      O.TryGetValue<Boolean>('debug', S.Debug);
      S.BooksTrees := nil;
      O.TryGetValue<string>('linkId', S.LinkId);
      O.TryGetValue<string>('linkTokens', S.LinkTokens);
      O.TryGetValue<string>('linkIds', S.LinkIds);
      O.TryGetValue<string>('linkNames', S.LinkNames);
      O.TryGetValue<string>('linkHosts', S.LinkHosts);
      O.TryGetValue<string>('siteKey', S.SiteKey);
      O.TryGetValue<Boolean>('siteClaimed', S.SiteClaimed);
      O.TryGetValue<string>('siteTokens', S.SiteTokens);
      O.TryGetValue<string>('bedBook', S.BedBook);
      O.TryGetValue<string>('bedMarks', S.BedMarks);
      O.TryGetValue<string>('parts', S.Parts);
      O.TryGetValue<string>('managerHost', S.ManagerHost);
      DropBadHosts(S);
      O.TryGetValue<string>('library', S.ChosenLibrary);
      O.TryGetValue<string>('downloadTo', S.DownloadTo);
      S.StoreMB := 0;
      O.TryGetValue<Integer>('storeMB', S.StoreMB);
      S.Downloads := nil;
      if O.TryGetValue<TJSONArray>('downloads', A) then
        for I := 0 to A.Count - 1 do
          if (A.Items[I] is TJSONString) and (TJSONString(A.Items[I]).Value <> '') then
            S.Downloads := S.Downloads + [TJSONString(A.Items[I]).Value];
      // the storage places (zip 669): what is not a place is passed over
      S.Storage := nil;
      if O.TryGetValue<TJSONArray>('storage', A) then
        for I := 0 to A.Count - 1 do
          if A.Items[I] is TJSONObject then
          begin
            Place := Default(TStorePlace);
            Place.DownloadsMB := STORE_LIMIT_AUTO;
            Place.CacheMB := STORE_LIMIT_AUTO;
            if not TJSONObject(A.Items[I]).TryGetValue<string>('place', Place.Place) then
              Continue;
            TJSONObject(A.Items[I]).TryGetValue<Boolean>('on', Place.Used);
            TJSONObject(A.Items[I]).TryGetValue<Integer>('downloadsMB', Place.DownloadsMB);
            TJSONObject(A.Items[I]).TryGetValue<Integer>('cacheMB', Place.CacheMB);
            S.Storage := S.Storage + [Place];
          end;
      S.StreamSeen := nil;
      if O.TryGetValue<TJSONArray>('streamSeen', A) then
        for I := 0 to A.Count - 1 do
          if (A.Items[I] is TJSONString) and (TJSONString(A.Items[I]).Value <> '') then
            S.StreamSeen := S.StreamSeen + [TJSONString(A.Items[I]).Value];
      if O.TryGetValue<TJSONArray>('booksFolders', A) then
        for I := 0 to A.Count - 1 do
          if (A.Items[I] is TJSONString) and (TJSONString(A.Items[I]).Value <> '') then
            S.BooksTrees := S.BooksTrees + [TJSONString(A.Items[I]).Value];
      if O.TryGetValue<string>('librarySort', Folder) then
        for Sort := Low(TLibrarySort) to High(TLibrarySort) do
          if SameText(Folder, LIBRARY_SORT_KEYS[Sort]) then
            S.LibrarySort := Sort;
      // zip 352 kept one word for all three ("sentenceSoFar+word"):
      // read the same way
      if O.TryGetValue<string>('highlight', Folder) then
      begin
        for High_ := Low(THighlightUnit) to High(THighlightUnit) do
          if SameText(Copy(Folder, 1, Length(HIGHLIGHT_KEYS[High_])), HIGHLIGHT_KEYS[High_]) then
            S.HighUnit := High_;
        if Pos('SoFar', Folder) > 0 then
          S.HighTrailing := True;
        if (Folder <> 'word') and (Pos('+word', Folder) = 0) then
          S.HighWord := False;
      end;
      O.TryGetValue<Boolean>('highlightTrailing', S.HighTrailing);
      O.TryGetValue<Boolean>('highlightWord', S.HighWord);
      O.TryGetValue<Boolean>('playInBackground', S.PlayBackground);
      O.TryGetValue<Boolean>('followPage', S.FollowPage);
      O.TryGetValue<Boolean>('networkWhileReading', S.NetWhileReading);
      if O.TryGetValue<Boolean>('remotePresses', On_) then
        S.RemotePressesOff := not On_;
      // another books folder, put in the settings by hand (not written)
      if O.TryGetValue<string>('booksFolder', Folder) and (Folder <> '') then
        S.BooksFolder := Folder;
      if O.TryGetValue<Double>('textSize', Size) and (Size >= 10) and (Size <= 60) then
      begin
        S.TextSize := Size;
        S.TextSizeRead := True;
      end;
      // (kept to the slider's range by the form)
      if O.TryGetValue<Double>('speed', Speed) then
      begin
        S.Speed := Speed;
        S.SpeedRead := True;
      end;
      S.Seen := nil;
      if O.TryGetValue<TJSONArray>('seen', A) then
        for I := 0 to A.Count - 1 do
          if A.Items[I] is TJSONString then
            S.Seen := S.Seen + [LowerCase(TJSONString(A.Items[I]).Value)];
      S.Recent := nil;
      if O.TryGetValue<TJSONArray>('recent', A) then
        for I := 0 to A.Count - 1 do
          if A.Items[I] is TJSONObject then
          begin
            E := TJSONObject(A.Items[I]);
            R := Default(TRecentBook);
            R.FileName := '';
            R.Title := '';
            R.Word := -1;
            R.Doc := -1;
            R.DocWord := -1;
            E.TryGetValue<string>('file', R.FileName);
            E.TryGetValue<string>('title', R.Title);
            E.TryGetValue<Integer>('word', R.Word);
            E.TryGetValue<Integer>('doc', R.Doc);
            E.TryGetValue<Integer>('docWord', R.DocWord);
            E.TryGetValue<Double>('place', R.Place);
            R.Files := nil;
            if E.TryGetValue<TJSONArray>('files', Names) then
              for K := 0 to Names.Count - 1 do
                if Names.Items[K] is TJSONString then
                  R.Files := R.Files + [TJSONString(Names.Items[K]).Value];
            E.TryGetValue<Boolean>('meta', R.Meta);
            E.TryGetValue<string>('author', R.Author);
            E.TryGetValue<string>('authorSort', R.AuthorSort);
            E.TryGetValue<Integer>('year', R.Year);
            E.TryGetValue<string>('genre', R.Genre);
            // what makes way in the store (zip 397): a book with a place
            // from before was opened
            if not E.TryGetValue<Integer>('opens', R.Opens) and ((R.Word > 0) or (R.DocWord > 0)) then
              R.Opens := 1;
            if E.TryGetValue<Double>('lastOpen', When) then
              R.LastOpen := When;
            E.TryGetValue<string>('stream', R.Stream);
            E.TryGetValue<string>('id', R.Id);
            if R.FileName <> '' then
              S.Recent := S.Recent + [R];
          end;
    finally
      V.Free;
    end;
  except
    // unreadable settings: the defaults - what was read before the fault
    // stays (as the form's fields kept it before zip 420)
    Result := True;
  end;
end;

procedure WriteReaderSettings(const AFile: string; const S: TReaderSettings);
var
  O, E: TJSONObject;
  A, A2: TJSONArray;
  I, K: Integer;
  Text, Tmp, Why: string;
begin
  O := TJSONObject.Create;
  try
    O.AddPair('dark', TJSONBool.Create(S.Dark));
    O.AddPair('theme', S.Theme);
    O.AddPair('themeColours', S.ThemeColours);
    O.AddPair('hideUnavailable', TJSONBool.Create(S.HideUnavailable));
    O.AddPair('libraryColumns', TJSONNumber.Create(S.LibColumns));
    O.AddPair('libraryPlain', TJSONBool.Create(S.LibPlain));
    O.AddPair('font', S.ReadFont);
    // written every time, so it can be found and set by hand
    O.AddPair('debug', TJSONBool.Create(S.Debug));
    O.AddPair('textSize', TJSONNumber.Create(S.TextSize));
    O.AddPair('librarySort', LIBRARY_SORT_KEYS[S.LibrarySort]);
    O.AddPair('highlight', HIGHLIGHT_KEYS[S.HighUnit]);
    O.AddPair('highlightTrailing', TJSONBool.Create(S.HighTrailing));
    O.AddPair('highlightWord', TJSONBool.Create(S.HighWord));
    O.AddPair('playInBackground', TJSONBool.Create(S.PlayBackground));
    O.AddPair('followPage', TJSONBool.Create(S.FollowPage));
    O.AddPair('networkWhileReading', TJSONBool.Create(S.NetWhileReading));
    // written when turned off only
    if S.RemotePressesOff then
      O.AddPair('remotePresses', TJSONBool.Create(False));
    // the link (a phone): who this reader is, the BookManagers paired
    if S.LinkId <> '' then
      O.AddPair('linkId', S.LinkId);
    if S.LinkTokens <> '' then
      O.AddPair('linkTokens', S.LinkTokens);
    if S.LinkNames <> '' then
      O.AddPair('linkNames', S.LinkNames);
    if S.LinkHosts <> '' then
      O.AddPair('linkHosts', S.LinkHosts);
    // the link site (zip 638): the key, whether an account has this
    // reader, the tokens that came by its tickets
    if S.SiteKey <> '' then
      O.AddPair('siteKey', S.SiteKey);
    if S.SiteClaimed then
      O.AddPair('siteClaimed', TJSONBool.Create(True));
    if S.SiteTokens <> '' then
      O.AddPair('siteTokens', S.SiteTokens);
    if S.BedBook <> '' then
      O.AddPair('bedBook', S.BedBook);
    if S.BedMarks <> '' then
      O.AddPair('bedMarks', S.BedMarks);
    if S.Parts <> '' then
      O.AddPair('parts', S.Parts);
    // an iPhone / iPad: BookManager's address as typed (zip 409)
    if S.ManagerHost <> '' then
      O.AddPair('managerHost', S.ManagerHost);
    // the library chosen (zip 471; none: not written)
    if S.ChosenLibrary <> '' then
      O.AddPair('library', S.ChosenLibrary);
    // where Download book last wrote (zip 501; none: not written)
    if S.DownloadTo <> '' then
      O.AddPair('downloadTo', S.DownloadTo);
    A := TJSONArray.Create;
    O.AddPair('booksFolders', A);
    for I := 0 to High(S.BooksTrees) do
      A.Add(S.BooksTrees[I]);
    // a TV: the BookManagers whose books were put in the library (zip 392)
    if Length(S.StreamSeen) > 0 then
    begin
      A := TJSONArray.Create;
      O.AddPair('streamSeen', A);
      for I := 0 to High(S.StreamSeen) do
        A.Add(S.StreamSeen[I]);
    end;
    // the files Download book wrote (zip 648)
    if Length(S.Downloads) > 0 then
    begin
      A := TJSONArray.Create;
      O.AddPair('downloads', A);
      for I := 0 to High(S.Downloads) do
        A.Add(S.Downloads[I]);
    end;
    // the storage places, in their order of use (zip 669)
    if Length(S.Storage) > 0 then
    begin
      A := TJSONArray.Create;
      O.AddPair('storage', A);
      for I := 0 to High(S.Storage) do
      begin
        E := TJSONObject.Create;
        A.AddElement(E);
        E.AddPair('place', S.Storage[I].Place);
        E.AddPair('on', TJSONBool.Create(S.Storage[I].Used));
        E.AddPair('downloadsMB', TJSONNumber.Create(S.Storage[I].DownloadsMB));
        E.AddPair('cacheMB', TJSONNumber.Create(S.Storage[I].CacheMB));
      end;
    end;
    O.AddPair('speed', TJSONNumber.Create(S.Speed));
    if S.StoreMB > 0 then
      O.AddPair('storeMB', TJSONNumber.Create(S.StoreMB));
    A := TJSONArray.Create;
    O.AddPair('recent', A);
    for I := 0 to High(S.Recent) do
    begin
      E := TJSONObject.Create;
      E.AddPair('file', S.Recent[I].FileName);
      E.AddPair('title', S.Recent[I].Title);
      E.AddPair('word', TJSONNumber.Create(S.Recent[I].Word));
      E.AddPair('doc', TJSONNumber.Create(S.Recent[I].Doc));
      E.AddPair('docWord', TJSONNumber.Create(S.Recent[I].DocWord));
      if S.Recent[I].Place > 0 then
        E.AddPair('place', TJSONNumber.Create(S.Recent[I].Place));
      if Length(S.Recent[I].Files) > 0 then
      begin
        A2 := TJSONArray.Create;
        E.AddPair('files', A2);
        for K := 0 to High(S.Recent[I].Files) do
          A2.Add(S.Recent[I].Files[K]);
      end;
      E.AddPair('meta', TJSONBool.Create(S.Recent[I].Meta));
      E.AddPair('author', S.Recent[I].Author);
      E.AddPair('authorSort', S.Recent[I].AuthorSort);
      E.AddPair('year', TJSONNumber.Create(S.Recent[I].Year));
      E.AddPair('genre', S.Recent[I].Genre);
      if S.Recent[I].Opens > 0 then
        E.AddPair('opens', TJSONNumber.Create(S.Recent[I].Opens));
      if S.Recent[I].LastOpen > 0 then
        E.AddPair('lastOpen', TJSONNumber.Create(Double(S.Recent[I].LastOpen)));
      if S.Recent[I].Stream <> '' then
        E.AddPair('stream', S.Recent[I].Stream);
      if S.Recent[I].Id <> '' then
        E.AddPair('id', S.Recent[I].Id);
      A.AddElement(E);
    end;
    A := TJSONArray.Create;
    O.AddPair('seen', A);
    for I := 0 to High(S.Seen) do
      A.Add(S.Seen[I]);
    try
      ForceDirectories(ExtractFilePath(AFile));
      Text := O.Format(2);
      // never the last space (zip 397): not written then - the file there
      // stays whole (written to a temporary file and renamed: a full
      // volume or a kill half-way left half a library before)
      if not StoreMayWrite(ExtractFilePath(AFile), Length(Text) * 2, Why) then
        DebugLog('settings: NOT saved - ' + Why)
      else
      begin
        Tmp := TempNameFor(AFile);
        TFile.WriteAllText(Tmp, Text, TEncoding.UTF8);
        // its owner's only where files have such rights (zip 660): the
        // tokens and the link site's key are in it
        LinkPrivateFile(Tmp);
        ReplaceWith(Tmp, AFile);
      end;
    except
      // not saved: the next start has the defaults
    end;
  finally
    O.Free;
  end;
end;

end.
