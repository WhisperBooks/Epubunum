{ @abstract(Taking a part in a play: which stretches of it are the user's, in
  the book's clips and words.)

  The owner, 2027-01-02: the part you read is highlighted "so they know they
  have to say it - also highlighting the name makes sense", and "Play speed
  could control how the part you're playing is timed, not the rest". So the
  others are heard as ever; in a turn of yours the sound waits, silent, and the
  reader goes through your words by a clock of its own, at your speed. The
  book says who speaks when (TEpubBook.Speeches, zip 879).

  No window here: uMain shows and plays. }
unit uReaderPart;

// TEpubBook: W1029 for its two constructors taking a string (CLAUDE.md)
{$WARN DUPLICATE_CTOR_DTOR OFF}

interface

uses
  System.SysUtils, System.UITypes,
  Epub.Book;

const
  { The colours to choose from: as many people as can play, each with one.
    One person may have several parts in the same. }
  PART_COLOURS = 12;

type
  { A stretch of the play that is the user's to say. }
  TPartTurn = record
    { Its first clip. }
    FirstClip: Integer;
    { Its last one. }
    LastClip: Integer;
    { The audio file, inside the book. }
    AudioPath: string;
    { Where the sound stops for it, s: in the pause before its first word. }
    Cut: Double;
    { Where its first word is, s. }
    Start: Double;
    { Where the sound goes on after it, s: in the pause after its last. }
    Resume: Double;
    { Its first word on the page: the speaker's name, when it begins the
      speech. }
    FirstWord: Integer;
    { Its last word. }
    LastWord: Integer;
    { The name's last word, the name being FirstWord's (-1 = no name here:
      the speech goes on after something else). }
    NameLast: Integer;
    { Its colour (PartColour), and so whose it is; -1 = said together by two
      people. }
    Colour: Integer;
  end;
  { The turns, in the play's order. }
  TPartTurns = TArray<TPartTurn>;

{ The turns of ASpeaker.
  @param(ABook  the play)
  @param(AClipFirst  each clip's first word, -1 = none)
  @param(AClipLast  each clip's last word)
  @param(ASpeaker  the name, as TEpubBook.Speakers has it)
  @returns(the turns; empty when the book has none of that name) }
function PartTurns(ABook: TEpubBook; const AClipFirst, AClipLast: TArray<Integer>;
  const ASpeaker: string): TPartTurns;

{ The turns of several speakers, in the play's order: what two of them say
  together is one turn.
  @param(ABook  the play)
  @param(AClipFirst  as PartTurns)
  @param(AClipLast  as PartTurns)
  @param(ASpeakers  the parts, each PartWith's)
  @returns(the turns) }
function PartsTurns(ABook: TEpubBook; const AClipFirst, AClipLast: TArray<Integer>;
  const ASpeakers: TArray<string>): TPartTurns;

{ The parts chosen for a book, out of the settings' lines
  (TReaderSettings.Parts).
  @param(ALines  the lines)
  @param(AKey  the book's BookKey)
  @param(ANames  the speakers; nil = nobody, everyone is heard)
  @returns(@false when none were ever chosen) }
function PartsKept(const ALines, AKey: string; out ANames: TArray<string>): Boolean;

{ The lines with a book's choice put in, first - or taken out.
  @param(ALines  the lines)
  @param(AKey  the book's BookKey)
  @param(ANames  the speakers)
  @param(AForget  take the book's line out, and put none in)
  @returns(the lines) }
function PartsKeep(const ALines, AKey: string; const ANames: TArray<string>; AForget: Boolean): string;

{ The parts in a few words: "Algernon", "Jack, Algernon", "3 parts".
  @param(ANames  the speakers)
  @param(ANone  the words for nobody)
  @returns(the words) }
function PartsText(const ANames: TArray<string>; const ANone: string): string;

{ A part taken, as it is kept and passed about: "ALGERNON=3".
  @param(AName  the speaker, as the book names it)
  @param(AColour  the colour chosen for it, 0..PART_COLOURS - 1)
  @returns(the string) }
function PartWith(const AName: string; AColour: Integer): string;

{ Its speaker.
  @param(APart  PartWith's)
  @returns(the name) }
function PartName(const APart: string): string;

{ Its colour.
  @param(AParts  the parts)
  @param(AIndex  which of them)
  @returns(its number; with none written - zips 882, 883 - its place) }
function PartColourNo(const AParts: TArray<string>; AIndex: Integer): Integer;

{ One of the colours.
  @param(ANo  0..PART_COLOURS - 1; -1 = said together by two people)
  @param(AFirst  the first: the theme's for Learning)
  @param(ADark  a dark theme)
  @param(APlain  a screen with no colours: every one is the first)
  @returns(the colour, strong: behind a word) }
function PartColour(ANo: Integer; AFirst: TAlphaColor; ADark, APlain: Boolean): TAlphaColor;

{ Names in one string, "|" between them ('' for none): to keep, to compare.
  @param(ANames  the speakers)
  @returns(the string) }
function PartsJoin(const ANames: TArray<string>): string;

{ Where a turn's text begins: after the speaker's name, which nobody says.
  @param(ATurn  the turn)
  @returns(the word, as FirstWord) }
function TurnText(const ATurn: TPartTurn): Integer;

{ Each clip's turn.
  @param(ATurns  the turns)
  @param(AClips  how many clips the book has)
  @returns(an index into ATurns for each clip, -1 = somebody else's) }
function PartOfClips(const ATurns: TPartTurns; AClips: Integer): TArray<Integer>;

{ The turn the sound is in, or in the pause before.
  @param(ATurns  the turns)
  @param(AAudioPath  the file that plays)
  @param(ATime  the place heard, s)
  @returns(its index, -1 = none) }
function PartTurnAt(const ATurns: TPartTurns; const AAudioPath: string; ATime: Double): Integer;

{ When the next turn stops the sound.
  @param(ATurns  the turns)
  @param(AAudioPath  the file that plays)
  @param(ATime  the place heard, s)
  @returns(the time, s; -1 = no more in this file) }
function PartNextCut(const ATurns: TPartTurns; const AAudioPath: string; ATime: Double): Double;

{ A speaker's name as a list shows it: "LADY BRACKNELL" is Lady Bracknell.
  @param(AName  as printed)
  @returns(the name) }
function PartTitle(const AName: string): string;

implementation

uses
  System.Classes, System.Math, System.Character;

const
  { The sound stops this long before the turn's first word at most, s. }
  CUT_MOST = 0.5;
  { ... and goes on this long after its last at most. }
  RESUME_MOST = 0.3;
  { Books whose parts are kept, the newest. }
  KEPT_MOST = 200;

function PartTurns(ABook: TEpubBook; const AClipFirst, AClipLast: TArray<Integer>;
  const ASpeaker: string): TPartTurns;
var
  I, C, N, Next, First, Last, Number: Integer;
  T: TPartTurn;
  S: TEpubSpeech;
  Before, After: Double;
begin
  Result := nil;
  N := 0;
  Next := 0;
  Number := -1;
  for I := 0 to High(ABook.Speeches) do
  begin
    S := ABook.Speeches[I];
    if S.Speaker <> ASpeaker then
      Continue;
    // its clips: both lists are in the play's order
    C := Next;
    while (C <= High(ABook.Clips)) and not (SameText(ABook.Clips[C].AudioPath, S.AudioPath) and
      (ABook.Clips[C].ClipBegin >= S.Start - 0.01) and (ABook.Clips[C].ClipBegin < S.Stop)) do
      Inc(C);
    if C > High(ABook.Clips) then
      Continue;
    T := Default(TPartTurn);
    T.FirstClip := C;
    T.LastClip := C;
    T.AudioPath := ABook.Clips[C].AudioPath;
    T.Start := ABook.Clips[C].ClipBegin;
    T.FirstWord := -1;
    T.LastWord := -1;
    T.NameLast := -1;
    while (C <= High(ABook.Clips)) and SameText(ABook.Clips[C].AudioPath, S.AudioPath) and
      (ABook.Clips[C].ClipBegin >= S.Start - 0.01) and (ABook.Clips[C].ClipBegin < S.Stop) do
    begin
      T.LastClip := C;
      if (C <= High(AClipFirst)) and (AClipFirst[C] >= 0) then
      begin
        if (T.FirstWord < 0) or (AClipFirst[C] < T.FirstWord) then
          T.FirstWord := AClipFirst[C];
        if AClipLast[C] > T.LastWord then
          T.LastWord := AClipLast[C];
      end;
      Inc(C);
    end;
    Next := C;
    // the name, where the speech begins
    if (S.Number <> Number) and ABook.SpeechName(I, First, Last) and (First <= T.FirstWord) then
    begin
      T.FirstWord := First;
      T.NameLast := Last;
    end;
    Number := S.Number;
    // in the pause before it: after what was said last
    Before := T.Start - CUT_MOST;
    if (T.FirstClip > 0) and SameText(ABook.Clips[T.FirstClip - 1].AudioPath, T.AudioPath) then
      // (an end past this one's start, or none written: not before it)
      if (ABook.Clips[T.FirstClip - 1].ClipEnd > 0) and (ABook.Clips[T.FirstClip - 1].ClipEnd <= T.Start) then
        Before := (ABook.Clips[T.FirstClip - 1].ClipEnd + T.Start) / 2
      else
        Before := T.Start;
    T.Cut := Max(0, Max(Before, T.Start - CUT_MOST));
    // and after it
    After := S.Stop + RESUME_MOST;
    if (T.LastClip < High(ABook.Clips)) and SameText(ABook.Clips[T.LastClip + 1].AudioPath, T.AudioPath) then
      if ABook.Clips[T.LastClip + 1].ClipBegin >= S.Stop then
        After := (S.Stop + ABook.Clips[T.LastClip + 1].ClipBegin) / 2
      else if ABook.Clips[T.LastClip + 1].ClipBegin > T.Start then
        After := ABook.Clips[T.LastClip + 1].ClipBegin;
    T.Resume := Min(After, S.Stop + RESUME_MOST);
    // two stretches with nothing between them: one turn
    if (N > 0) and (Result[N - 1].LastClip = T.FirstClip - 1) and SameText(Result[N - 1].AudioPath, T.AudioPath) and
      (T.Cut <= Result[N - 1].Resume + 0.05) then
    begin
      Result[N - 1].LastClip := T.LastClip;
      Result[N - 1].Resume := T.Resume;
      Result[N - 1].LastWord := Max(Result[N - 1].LastWord, T.LastWord);
      Continue;
    end;
    if N = Length(Result) then
      SetLength(Result, 64 + N * 2);
    Result[N] := T;
    Inc(N);
  end;
  SetLength(Result, N);
end;

function PartsTurns(ABook: TEpubBook; const AClipFirst, AClipLast: TArray<Integer>;
  const ASpeakers: TArray<string>): TPartTurns;
var
  All: TPartTurns;
  T: TPartTurn;
  I, J, N: Integer;
begin
  All := nil;
  for I := 0 to High(ASpeakers) do
    if PartName(ASpeakers[I]) <> '' then
    begin
      N := Length(All);
      All := All + PartTurns(ABook, AClipFirst, AClipLast, PartName(ASpeakers[I]));
      for J := N to High(All) do
        All[J].Colour := PartColourNo(ASpeakers, I);
    end;
  // in the play's order (each speaker's are already: few moves)
  for I := 1 to High(All) do
  begin
    T := All[I];
    J := I - 1;
    while (J >= 0) and (All[J].FirstClip > T.FirstClip) do
    begin
      All[J + 1] := All[J];
      Dec(J);
    end;
    All[J + 1] := T;
  end;
  N := 0;
  for I := 0 to High(All) do
    if (N > 0) and (All[I].FirstClip <= All[N - 1].LastClip) then
    begin
      // said together
      if All[I].Colour <> All[N - 1].Colour then
        All[N - 1].Colour := -1;
      if All[I].LastClip > All[N - 1].LastClip then
      begin
        All[N - 1].LastClip := All[I].LastClip;
        All[N - 1].Resume := All[I].Resume;
      end;
      All[N - 1].LastWord := Max(All[N - 1].LastWord, All[I].LastWord);
    end
    else
    begin
      All[N] := All[I];
      // one turn straight after another
      if (N > 0) and SameText(All[N].AudioPath, All[N - 1].AudioPath) and (All[N].Cut < All[N - 1].Resume) and
        (All[N - 1].Resume <= All[N].Start) then
        All[N].Cut := All[N - 1].Resume;
      Inc(N);
    end;
  SetLength(All, N);
  Result := All;
end;

function PartWith(const AName: string; AColour: Integer): string;
begin
  Result := AName + '=' + IntToStr(AColour);
end;

function PartName(const APart: string): string;
var
  P: Integer;
begin
  P := LastDelimiter('=', APart);
  if P > 0 then
    Result := Copy(APart, 1, P - 1)
  else
    Result := APart;
end;

function PartColourNo(const AParts: TArray<string>; AIndex: Integer): Integer;
var
  P: Integer;
begin
  Result := -1;
  P := LastDelimiter('=', AParts[AIndex]);
  if P > 0 then
    Result := StrToIntDef(Copy(AParts[AIndex], P + 1, MaxInt), -1);
  if (Result < 0) or (Result >= PART_COLOURS) then
    Result := AIndex mod PART_COLOURS;
end;

function PartColour(ANo: Integer; AFirst: TAlphaColor; ADark, APlain: Boolean): TAlphaColor;
const
  { By ADark, after the theme's green: pink, violet, orange, blue-green, red,
    lime, blue, magenta, brown, slate, sky - none of them the yellow of what
    is heard. Every theme's text is read on its own (the contrast 3.4 and
    more, as the green's). }
  OTHERS: array[Boolean, 1..PART_COLOURS - 1] of TAlphaColor = (
    ($FFFF9EC4, $FFC3A6FF, $FFFFAE70, $FF6FD6D6, $FFFF9C94, $FFC6E05A, $FF8FB8FF, $FFE88CF0, $FFD2A679,
    $FFA9B7C9, $FF9BDCFF),
    ($FF8A2F5C, $FF5B3FA0, $FF9A4A1C, $FF1F6E74, $FF8E2323, $FF55701A, $FF2457A6, $FF86288C, $FF6E4A32,
    $FF47566B, $FF2A6A94));
  { Said together: grey, nobody's own. }
  TOGETHER: array[Boolean] of TAlphaColor = ($FFC4C4C4, $FF5A5A5A);
begin
  if APlain or (ANo = 0) then
    Result := AFirst
  else if (ANo < 0) or (ANo >= PART_COLOURS) then
    Result := TOGETHER[ADark]
  else
    Result := OTHERS[ADark, ANo];
end;

function PartsJoin(const ANames: TArray<string>): string;
var
  I: Integer;
begin
  Result := '';
  for I := 0 to High(ANames) do
  begin
    if I > 0 then
      Result := Result + '|';
    Result := Result + ANames[I];
  end;
end;

{ AKey in one line, up to its tab: a title may have a line break in it. }
function LineKey(const AKey: string): string;
var
  I: Integer;
begin
  Result := AKey;
  for I := 1 to Length(Result) do
    if Result[I] < ' ' then
      Result[I] := ' ';
  Result := Result + #9;
end;

function PartsKept(const ALines, AKey: string; out ANames: TArray<string>): Boolean;
var
  L: TStringList;
  I: Integer;
  S, Key: string;
begin
  Result := False;
  ANames := nil;
  if AKey = '' then
    Exit;
  Key := LineKey(AKey);
  L := TStringList.Create;
  try
    L.Text := ALines;
    for I := 0 to L.Count - 1 do
      if Copy(L[I], 1, Length(Key)) = Key then
      begin
        S := Copy(L[I], Length(Key) + 1, MaxInt);
        if S <> '' then
          ANames := S.Split(['|']);
        Exit(True);
      end;
  finally
    L.Free;
  end;
end;

function PartsKeep(const ALines, AKey: string; const ANames: TArray<string>; AForget: Boolean): string;
var
  L: TStringList;
  I: Integer;
  Key: string;
begin
  Result := ALines;
  if AKey = '' then
    Exit;
  Key := LineKey(AKey);
  L := TStringList.Create;
  try
    L.Text := ALines;
    for I := L.Count - 1 downto 0 do
      if Copy(L[I], 1, Length(Key)) = Key then
        L.Delete(I);
    if not AForget then
      L.Insert(0, Key + PartsJoin(ANames));
    while L.Count > KEPT_MOST do
      L.Delete(L.Count - 1);
    Result := L.Text;
  finally
    L.Free;
  end;
end;

function PartsText(const ANames: TArray<string>; const ANone: string): string;
var
  I, N: Integer;
begin
  Result := '';
  N := 0;
  for I := 0 to High(ANames) do
    if PartName(ANames[I]) <> '' then
    begin
      Inc(N);
      if N = 1 then
        Result := PartTitle(PartName(ANames[I]))
      else if N = 2 then
        Result := Result + ', ' + PartTitle(PartName(ANames[I]));
    end;
  if N = 0 then
    Result := ANone
  else if N > 2 then
    Result := Format('%d parts', [N]);
end;

function TurnText(const ATurn: TPartTurn): Integer;
begin
  Result := ATurn.FirstWord;
  if (ATurn.NameLast >= 0) and (ATurn.NameLast < ATurn.LastWord) then
    Result := ATurn.NameLast + 1;
end;

function PartOfClips(const ATurns: TPartTurns; AClips: Integer): TArray<Integer>;
var
  I, C: Integer;
begin
  Result := nil;
  SetLength(Result, AClips);
  for C := 0 to High(Result) do
    Result[C] := -1;
  for I := 0 to High(ATurns) do
    for C := ATurns[I].FirstClip to Min(ATurns[I].LastClip, High(Result)) do
      Result[C] := I;
end;

function PartTurnAt(const ATurns: TPartTurns; const AAudioPath: string; ATime: Double): Integer;
var
  I: Integer;
begin
  for I := 0 to High(ATurns) do
    if (ATime >= ATurns[I].Cut) and (ATime < ATurns[I].Resume) and SameText(ATurns[I].AudioPath, AAudioPath) then
      Exit(I);
  Result := -1;
end;

function PartNextCut(const ATurns: TPartTurns; const AAudioPath: string; ATime: Double): Double;
var
  I: Integer;
begin
  Result := -1;
  for I := 0 to High(ATurns) do
    if (ATurns[I].Cut > ATime) and ((Result < 0) or (ATurns[I].Cut < Result)) and
      SameText(ATurns[I].AudioPath, AAudioPath) then
      Result := ATurns[I].Cut;
end;

function PartTitle(const AName: string): string;
var
  I: Integer;
  Begins: Boolean;
begin
  Result := AName.ToLower;
  Begins := True;
  for I := 1 to Length(Result) do
  begin
    if Begins and Result[I].IsLetter then
      Result[I] := Result[I].ToUpper;
    // "O'NEILL" but "MAN'S": a letter after an apostrophe stays small
    Begins := not (Result[I].IsLetterOrDigit or (Result[I] = '''') or (Result[I] = #$2019));
  end;
end;

end.
