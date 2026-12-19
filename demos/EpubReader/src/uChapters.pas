(* @abstract(A book's chapter list - made from the book, kept beside its
  index, read back - and the background preparation's job that makes a
  book's index and chapters ahead of its opening.)

  Moved out of uMain unchanged (zip 416, the first stage of its split -
  owner 2026-11-28 11:25), but for LoadChaptersFile: uMain's LoadChapters
  without the form's fields. No form: any thread. *)

unit uChapters;

interface

// TEpubBook.Create and CreateHeader both take a file name only: Delphi
// warns (W1029) that C++ could not tell them apart, here where the class
// is used - no C++ uses it (zip 341; here since zip 417, as in uMain)
{$WARN DUPLICATE_CTOR_DTOR OFF}

uses
  System.SysUtils, Epub.Book;

type
  { A book's chapter list (MakeChapters; zip 389): what BuildChapters
    used to leave in the form's fields. }
  TChapterList = record
    { Each chapter's first word, in reading order. }
    Words: TArray<Integer>;
    { Its contents entry (-1 = none: an audiobook mark, a document). }
    Tocs: TArray<Integer>;
    { Its document. }
    Docs: TArray<Integer>;
    { Its title. }
    Titles: TArray<string>;
    { The list is the chapters, not the book's contents (audiobook marks). }
    TocIsChapters: Boolean;
    { Where the chapters came from (for the log). }
    Source: string;
    { The chapter breaks the view draws (the marks). }
    Breaks: TArray<Integer>;
    { Made (False: an empty record - none made). }
    Made: Boolean;
  end;

  { MakeChapters' progress: ADone of ATotal audiobook marks placed. }
  TChapterProgress = reference to procedure(ADone, ATotal: Integer);

{ A book's chapter list, from the book alone (zip 389: BuildChapters'
  work, no form in it - the open's thread makes it). The contents' entries
  that are read; or, when the audiobook's marks give more, the marks (each
  moved to the start of its paragraph - its document laid out, the slow
  part: 6.2 s of Night Watch's first open on the Shield), with the
  entries not read and the documents nothing starts in.
  @param(B  the book, with its words)
  @param(AClipFirst  each clip's first word (-1: none))
  @param(AProgress  told after each mark (nil: nothing told))
  @returns(the list, Made) }
function MakeChapters(B: TEpubBook; const AClipFirst: TArray<Integer>; const AProgress: TChapterProgress):
  TChapterList;

{ The file the chapters of ABookFile are kept in: beside its index. }
function BookChaptersFile(const ABookFile: string): string;

{ Keeps chapter list AList of book B in AFile (what LoadChaptersFile reads:
  version 1, with the book's word, clip and contents counts), written
  whole (a temporary file, then renamed). For any thread.
  @param(AFile  BookChaptersFile's)
  @param(B  the book)
  @param(AList  its chapters)
  @raises(Exception when it cannot be written) }
procedure SaveChaptersFile(const AFile: string; B: TEpubBook; const AList: TChapterList);

{ Reads the chapter list kept for book B (SaveChaptersFile's), when it
  is there, not older than the book's index and of this book as it is now
  (its word, clip and contents counts); every entry is checked against
  the book. For any thread (zip 416: the reading that was uMain's
  LoadChapters, without the form's fields).
  @param(ABookName  the book (its library name: BookChaptersFile's))
  @param(B  the book, open)
  @param(AList  the list read, Made; an empty record when none)
  @returns(@true when a list was read) }
function LoadChaptersFile(const ABookName: string; B: TEpubBook; out AList: TChapterList): Boolean;

{ Book AName has been prepared: its index and its chapters are kept, the
  chapters not older than the index (what LoadChaptersFile asks; whether they
  still fit the book is checked when it is opened).
  @param(AName  the book (its library name))
  @returns(the answer) }
function BookPrepared(const AName: string): Boolean;

{ The background preparation's job (TBookPrep, zip 390; any thread): book
  AName read - from its index when it has one, else in full, the index
  written - its clips' words found, its chapters made and kept: then its
  open is the fast one. Stops between those stages when AStop says so (a
  book is being opened); the index already written stays.
  @param(AName  the book (its library name))
  @param(AStop  True: stop now)
  @param(AProgress  how far, 0 - 100)
  @returns(True: prepared; False: stopped)
  @raises(Exception when the book cannot be read or its files written) }
function PrepareBook(const AName: string; const AStop: TFunc<Boolean>; const AProgress: TProc<Integer>): Boolean;

implementation

uses
  System.Classes, System.Math, System.IOUtils, System.JSON,
  // TJSONArray's inline getters expand only with it (H2443)
  System.Generics.Collections,
  Epub.Layout, uDebugLog, uBookImport, uBookStore, uReaderFiles, uStreamBook;

function MakeChapters(B: TEpubBook; const AClipFirst: TArray<Integer>; const AProgress: TChapterProgress):
  TChapterList;
const
  { Words of a document's start used as its title. }
  DOC_TITLE_WORDS = 6;
var
  I, K, W, N, C, Limit, ReadCount: Integer;
  Doc: TEpubDocument;
  Marks: TEpubWordIndexArray;
  Title: string;
  TocWord, TocIdx: TArray<Integer>;
  Starts: TArray<Boolean>;
  Breaks: TArray<Integer>;
  Layout: TEpubDocLayout;
  LayoutDoc, Done, Total: Integer;
  ChWord, ChToc, ChDoc: TArray<Integer>;
  ChTitle: TArray<string>;
  TocIsCh: Boolean;
  Source: string;

  { The first clip at or after word AWord (-1: none). }
  function ClipFromWord(AWord: Integer): Integer;
  var
    I: Integer;
  begin
    for I := 0 to High(AClipFirst) do
      if AClipFirst[I] >= AWord then
        Exit(I);
    Result := -1;
  end;

  { Word AWord's block in its document's layout (made once a document). }
  function WordBlock(AWord: Integer): Integer;
  var
    D: Integer;
  begin
    D := B.Words[AWord].Document;
    if (Layout = nil) or (LayoutDoc <> D) then
    begin
      FreeAndNil(Layout);
      Layout := B.DocumentLayout(D);
      LayoutDoc := D;
    end;
    Result := B.BlockOfWord(Layout, D, AWord);
  end;

  { Adds a chapter (sorted in by AWord later). }
  procedure Add(AWord, AToc, ADoc: Integer; const ATitle: string);
  begin
    ChWord[N] := AWord;
    ChToc[N] := AToc;
    ChDoc[N] := ADoc;
    ChTitle[N] := ATitle;
    Inc(N);
  end;

  { True when the chapter from word AWord to ALimit (excluded) has audio. }
  function HasAudio(AWord, ALimit: Integer): Boolean;
  var
    Clip: Integer;
  begin
    Clip := ClipFromWord(AWord);
    Result := (Clip >= 0) and (AClipFirst[Clip] < ALimit);
  end;

  { True when the reading starts AT the chapter from word AWord: its first
    clip within READ_START_WORDS of it (a read heading). A contents entry
    for front matter (copyright page, dedication) can reach all the way
    to the next entry across the whole narrated book: it has audio, but
    is not a chapter that is read (Night Watch: its contents list is front
    and back matter only - the audiobook's 75 marks were not used). }
  function ReadAtStart(AWord, ALimit: Integer): Boolean;
  const
    READ_START_WORDS = 50;
  var
    Clip: Integer;
  begin
    Clip := ClipFromWord(AWord);
    // on the entry's own page, too: a map page of a few words is followed
    // by the narration on the next page (Night Watch's "Map")
    Result := (Clip >= 0) and (AClipFirst[Clip] < ALimit) and (AClipFirst[Clip] - AWord <= READ_START_WORDS) and
      (B.Words[AClipFirst[Clip]].Document = B.Words[AWord].Document);
  end;

begin
  Result := Default(TChapterList);
  ChWord := nil;
  ChToc := nil;
  ChDoc := nil;
  ChTitle := nil;
  TocIsCh := False;
  Source := '';
  Breaks := nil;
  Layout := nil;
  LayoutDoc := -1;
  if B = nil then
    Exit;
  try
    Marks := B.AudioChapterWords;
    SetLength(ChWord, Length(B.Toc) + Length(B.Documents) + Length(Marks));
    SetLength(ChToc, Length(ChWord));
    SetLength(ChDoc, Length(ChWord));
    SetLength(ChTitle, Length(ChWord));
    // the contents' entries in reading order; an entry at the place of the
    // one before (a part and its first chapter) is that chapter
    TocWord := nil;
    TocIdx := nil;
    for I := 0 to High(B.Toc) do
    begin
      if B.Toc[I].Document < 0 then
        Continue;
      Doc := B.Documents[B.Toc[I].Document];
      W := Doc.FirstWord;
      if B.Toc[I].Fragment <> '' then
        for K := 0 to High(Doc.Ids) do
          if (Doc.Ids[K].Id = B.Toc[I].Fragment) and (Doc.Ids[K].FirstWord >= 0) then
          begin
            W := Doc.Ids[K].FirstWord;
            Break;
          end;
      if (Length(TocWord) > 0) and (W <= TocWord[High(TocWord)]) then
        Continue;
      TocWord := TocWord + [W];
      TocIdx := TocIdx + [I];
    end;
    // how many of them are read aloud
    ReadCount := 0;
    for I := 0 to High(TocWord) do
    begin
      if I < High(TocWord) then
        Limit := TocWord[I + 1]
      else
        Limit := MaxInt;
      if ReadAtStart(TocWord[I], Limit) then
        Inc(ReadCount);
    end;
    K := 0;
    for I := 0 to High(Marks) do
      if Marks[I] >= 0 then
        Inc(K);
    N := 0;
    Source := Format('contents (%d read), %d audiobook mark(s)', [ReadCount, K]);
    // the audiobook's marks when they give more chapters than the contents
    // list has chapters that are read (Night Watch: 75 marks, its contents
    // only front / back matter and "Begin Reading"); a book whose contents
    // list is its read chapters keeps it (Moby-Dick)
    if (K >= 2) and (K > ReadCount) then
    begin
      // the contents list has no chapters that are read (Night Watch: none
      // in the book, 75 in the audiobook): the audiobook's chapter marks,
      // with the contents' entries that are not read (title page, about
      // the author) and the documents no chapter starts in, so the front
      // and back matter can still be reached
      TocIsCh := True;
      Source := Format('audiobook marks (%d), contents read %d', [K, ReadCount]);
      for I := 0 to High(TocWord) do
      begin
        if I < High(TocWord) then
          Limit := TocWord[I + 1]
        else
          Limit := MaxInt;
        // the entries not read at their start: title page, copyright, about
        // the author - kept, so front and back matter can be reached
        if not ReadAtStart(TocWord[I], Limit) then
          Add(TocWord[I], TocIdx[I], B.Toc[TocIdx[I]].Document, Trim(B.Toc[TocIdx[I]].Title));
      end;
      Done := 0;
      Total := K;
      for I := 0 to High(Marks) do
        if Marks[I] >= 0 then
        begin
          // each mark lays out its document (the first time): the slow part
          Inc(Done);
          if Assigned(AProgress) then
            AProgress(Done, Total);
          Title := Trim(B.AudioChapters[I].Title);
          if Title = '' then
            Title := 'Part ' + IntToStr(I + 1);
          // the recording's split is often inside a paragraph (a pause the
          // publisher cut at): the chapter starts with that paragraph - its
          // audio a few seconds earlier, the same recording
          W := Marks[I];
          C := WordBlock(W);
          if (C >= 0) and (Length(Layout.Blocks[C].Words) > 0) then
            W := Layout.Blocks[C].Words[0].Word + B.Documents[B.Words[Marks[I]].Document].FirstWord;
          // -2: a mark (made -1 below); of two marks on one word the later
          // one is kept (Opening Credits has no text of its own: its mark
          // falls on Chapter 1's first word)
          Add(W, -2, B.Words[W].Document, Title);
        end;
      // documents in which no chapter starts and nothing is read
      SetLength(Starts, Length(B.Documents));
      for I := 0 to N - 1 do
        Starts[ChDoc[I]] := True;
      for I := 0 to High(B.Documents) do
        if B.Documents[I].Linear and (B.Documents[I].WordCount > 0) and not Starts[I] and
          not HasAudio(B.Documents[I].FirstWord, B.Documents[I].FirstWord + B.Documents[I].WordCount) then
        begin
          Title := '';
          for K := B.Documents[I].FirstWord to Min(B.Documents[I].FirstWord + DOC_TITLE_WORDS,
            B.Documents[I].FirstWord + B.Documents[I].WordCount) - 1 do
            Title := Title + ' ' + B.Words[K].Text;
          if B.Documents[I].WordCount > DOC_TITLE_WORDS then
            Title := Title + ' ...';
          Add(B.Documents[I].FirstWord, -1, I, Trim(Title));
        end;
      // in reading order (stable: of two at one word the first added stays)
      for I := 1 to N - 1 do
      begin
        K := I;
        while (K > 0) and (ChWord[K - 1] > ChWord[K]) do
        begin
          W := ChWord[K]; ChWord[K] := ChWord[K - 1]; ChWord[K - 1] := W;
          C := ChToc[K]; ChToc[K] := ChToc[K - 1]; ChToc[K - 1] := C;
          C := ChDoc[K]; ChDoc[K] := ChDoc[K - 1]; ChDoc[K - 1] := C;
          Title := ChTitle[K]; ChTitle[K] := ChTitle[K - 1]; ChTitle[K - 1] := Title;
          Dec(K);
        end;
      end;
      K := 0;
      for I := 0 to N - 1 do
      begin
        if (K > 0) and (ChWord[I] = ChWord[K - 1]) then
        begin
          // one word, two entries: the first kept, except a mark after a
          // mark (the later one is the chapter the words belong to)
          if (ChToc[I] = -2) and (ChToc[K - 1] = -2) then
            ChTitle[K - 1] := ChTitle[I];
          Continue;
        end;
        ChWord[K] := ChWord[I];
        ChToc[K] := ChToc[I];
        ChDoc[K] := ChDoc[I];
        ChTitle[K] := ChTitle[I];
        Inc(K);
      end;
      N := K;
      // the chapter breaks the view draws: the marks, not the book's own
      // entries or documents
      for I := 0 to N - 1 do
        if ChToc[I] = -2 then
        begin
          Breaks := Breaks + [ChWord[I]];
          ChToc[I] := -1;
        end;
    end
    else
    begin
      for I := 0 to High(TocWord) do
        Add(TocWord[I], TocIdx[I], B.Toc[TocIdx[I]].Document, Trim(B.Toc[TocIdx[I]].Title));
      if N = 0 then
        // no contents: the linear documents with words
        for I := 0 to High(B.Documents) do
          if B.Documents[I].Linear and (B.Documents[I].WordCount > 0) then
            Add(B.Documents[I].FirstWord, -1, I, '');
    end;
    SetLength(ChWord, N);
    SetLength(ChToc, N);
    SetLength(ChDoc, N);
    SetLength(ChTitle, N);
  finally
    Layout.Free;
  end;
  Result.Words := ChWord;
  Result.Tocs := ChToc;
  Result.Docs := ChDoc;
  Result.Titles := ChTitle;
  Result.TocIsChapters := TocIsCh;
  Result.Source := Source;
  Result.Breaks := Breaks;
  Result.Made := True;
end;

function BookChaptersFile(const ABookFile: string): string;
begin
  Result := ChangeFileExt(BookIndexFile(ABookFile), '.chapters.json');
end;

procedure SaveChaptersFile(const AFile: string; B: TEpubBook; const AList: TChapterList);
var
  O, E: TJSONObject;
  A: TJSONArray;
  I: Integer;
  Tmp, Text, Why: string;
begin
  O := TJSONObject.Create;
  try
    O.AddPair('version', TJSONNumber.Create(1));
    O.AddPair('words', TJSONNumber.Create(B.WordCount));
    O.AddPair('clips', TJSONNumber.Create(Length(B.Clips)));
    O.AddPair('contents', TJSONNumber.Create(Length(B.Toc)));
    O.AddPair('tocIsChapters', TJSONBool.Create(AList.TocIsChapters));
    O.AddPair('source', AList.Source);
    A := TJSONArray.Create;
    O.AddPair('chapters', A);
    for I := 0 to High(AList.Words) do
    begin
      E := TJSONObject.Create;
      E.AddPair('word', TJSONNumber.Create(AList.Words[I]));
      E.AddPair('toc', TJSONNumber.Create(AList.Tocs[I]));
      E.AddPair('doc', TJSONNumber.Create(AList.Docs[I]));
      E.AddPair('title', AList.Titles[I]);
      A.AddElement(E);
    end;
    A := TJSONArray.Create;
    O.AddPair('breaks', A);
    for I := 0 to High(AList.Breaks) do
      A.Add(AList.Breaks[I]);
    Text := O.ToJSON;
    // never the last space (zip 397)
    if not StoreMayWrite(ExtractFilePath(AFile), Length(Text) * 2, Why) then
      raise EInOutError.Create(ExtractFileName(AFile) + ' not written - ' + Why);
    Tmp := TempNameFor(AFile);
    TFile.WriteAllText(Tmp, Text, TEncoding.UTF8);
    ReplaceWith(Tmp, AFile);
  finally
    O.Free;
  end;
end;

function LoadChaptersFile(const ABookName: string; B: TEpubBook; out AList: TChapterList): Boolean;
var
  F, Ix: string;
  V: TJSONValue;
  O, E: TJSONObject;
  A: TJSONArray;
  I, N, W, T, D: Integer;
  Title: string;
  Words, Tocs, Docs, Breaks: TArray<Integer>;
  Titles: TArray<string>;
begin
  Result := False;
  AList := Default(TChapterList);
  if B = nil then
    Exit;
  F := BookChaptersFile(ABookName);
  Ix := BookIndexFile(ABookName);
  V := nil;
  try
    try
      if not FileExists(F) or not FileExists(Ix) or (TFile.GetLastWriteTime(F) < TFile.GetLastWriteTime(Ix)) then
        Exit;
      V := TJSONObject.ParseJSONValue(TFile.ReadAllText(F, TEncoding.UTF8));
      if not (V is TJSONObject) then
        Exit;
      O := TJSONObject(V);
      // of this book as it is now
      if (O.GetValue<Integer>('version', 0) <> 1) or (O.GetValue<Integer>('words', -1) <> B.WordCount) or
        (O.GetValue<Integer>('clips', -1) <> Length(B.Clips)) or
        (O.GetValue<Integer>('contents', -1) <> Length(B.Toc)) then
        Exit;
      if not O.TryGetValue<TJSONArray>('chapters', A) then
        Exit;
      N := A.Count;
      SetLength(Words, N);
      SetLength(Tocs, N);
      SetLength(Docs, N);
      SetLength(Titles, N);
      for I := 0 to N - 1 do
      begin
        if not (A.Items[I] is TJSONObject) then
          Exit;
        E := TJSONObject(A.Items[I]);
        W := E.GetValue<Integer>('word', -1);
        T := E.GetValue<Integer>('toc', -1);
        D := E.GetValue<Integer>('doc', -1);
        Title := E.GetValue<string>('title', '');
        if (W < 0) or (W >= B.WordCount) or (T < -1) or (T > High(B.Toc)) or (D < 0) or
          (D > High(B.Documents)) then
          Exit;
        Words[I] := W;
        Tocs[I] := T;
        Docs[I] := D;
        Titles[I] := Title;
      end;
      Breaks := nil;
      if O.TryGetValue<TJSONArray>('breaks', A) then
        for I := 0 to A.Count - 1 do
          Breaks := Breaks + [A.Items[I].GetValue<Integer>];
      AList.Words := Words;
      AList.Tocs := Tocs;
      AList.Docs := Docs;
      AList.Titles := Titles;
      AList.TocIsChapters := O.GetValue<Boolean>('tocIsChapters', False);
      AList.Source := O.GetValue<string>('source', '');
      AList.Breaks := Breaks;
      AList.Made := True;
      Result := True;
    except
      on Ex: Exception do
      begin
        // not readable: built again
        DebugLog('chapters: the kept ones not read - ' + Ex.Message);
        AList := Default(TChapterList);
        Result := False;
      end;
    end;
  finally
    V.Free;
  end;
end;

function BookPrepared(const AName: string): Boolean;
var
  Ix, Ch: string;
begin
  Ix := BookIndexFile(AName);
  Ch := BookChaptersFile(AName);
  try
    Result := FileExists(Ix) and FileExists(Ch) and (TFile.GetLastWriteTime(Ch) >= TFile.GetLastWriteTime(Ix));
  except
    Result := False;
  end;
end;

function PrepareBook(const AName: string; const AStop: TFunc<Boolean>; const AProgress: TProc<Integer>): Boolean;
var
  Path, Note: string;
  Book: TEpubBook;
  CF: TArray<Integer>;
  C, F, L: Integer;
  List: TChapterList;
  Tick: UInt64;
  Report: TProc<Integer>;
begin
  Result := True;
  // a local copy for the chapters' callback to hold
  Report := AProgress;
  if BookPrepared(AName) then
    Exit;
  // (the preparation's own thread: StreamBackgroundStop is for it)
  StreamBackground := True;
  Tick := TThread.GetTickCount64;
  DebugLog('prep: preparing ' + BookFileName(AName));
  // a book of a books folder: Android opens it (from this thread - JNI;
  // the window's thread is never waited for)
  Path := BookOpenPath(AName);
  try
    AProgress(2);
    try
      Book := OpenBookIndexed(AName, Path, Note);
    except
      // a server's, and no more to be asked of it (zip 819:
      // StreamBackgroundStop): stopped, not failed
      if AStop() then
        Exit(False);
      raise;
    end;
    try
      DebugLog(Format('prep: %s read in %d ms - %s', [BookFileName(AName), TThread.GetTickCount64 - Tick,
        Note]));
      AProgress(55);
      if AStop() then
        Exit(False);
      SetLength(CF, Length(Book.Clips));
      for C := 0 to High(CF) do
        if Book.ClipWords(C, F, L) then
          CF[C] := F
        else
          CF[C] := -1;
      AProgress(58);
      if AStop() then
        Exit(False);
      List := MakeChapters(Book, CF,
        procedure(ADone, ATotal: Integer)
        begin
          Report(58 + (37 * ADone) div Max(1, ATotal));
        end);
      // the last stage: kept even if a stop came meanwhile (done is done)
      SaveChaptersFile(BookChaptersFile(AName), Book, List);
      AProgress(100);
    finally
      Book.Free;
    end;
  finally
    BookRelease(AName);
  end;
end;

end.
