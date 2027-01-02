{ @abstract(The styles a book can be built in - Book, Play - and what each
  does with words that were not heard.)

  The owner, 2027-01-02: "styles for books. The normal one is what we have
  now ... Each would have its own set of rules", and of rules for plays alone:
  "This sounds like rule sets need defining or other books may be affected".
  So a style is CHOSEN (the window, the queue's "style", BuilderConsole
  --style) and never guessed, and each is a row of switches in BOOK_STYLES:
  nothing else asks which style a book has. Book has every switch off: it is
  the build as it was before there were styles.

  WHY PLAYS NEED IT: the aligner (TWhisper) gives words that were not heard
  the time between the heard words on both sides of them. In a novel such a
  word was dropped by the recogniser. In a play it is the speaker's name or
  "[Languidly.]", which a cast does not say: 866 of the 877 names of The
  Importance of Being Earnest were lit, a second each. }
unit uBookStyle;

// TEpubBook: W1029 for its two constructors taking a string (CLAUDE.md)
{$WARN DUPLICATE_CTOR_DTOR OFF}

interface

uses
  System.SysUtils,
  Epub.Book, Epub.Layout,
  Whisper.Types, Whisper.Align, Whisper.AudioSet;

type
  { The styles. }
  TBookStyle = (
    { Prose: words not heard are taken for dropped ones, and timed. }
    bsBook,
    { A play read by a cast: speakers' names and stage directions are timed
      only when they were read. }
    bsPlay);

  { What a style does: its switches. }
  TBookStyleRules = record
    { Its name in a queue file, on the command line and in the book. }
    Name: string;
    { Its name in the window. }
    Title: string;
    { Speakers' names nobody read are not timed, and a name said at the end
      of the speech before is given back to that speech. }
    SpeakerNames: Boolean;
    { Stage directions nobody read are not timed. }
    Directions: Boolean;
  end;

const
  { The styles' switches. }
  BOOK_STYLES: array[TBookStyle] of TBookStyleRules = (
    (Name: 'book'; Title: 'Book'; SpeakerNames: False; Directions: False),
    (Name: 'play'; Title: 'Play'; SpeakerNames: True; Directions: True));

type
  { What a word of a play is. }
  TScriptPart = (
    { Said: a speech - or a title, a list of characters. }
    spSaid,
    { A speaker's name before a speech. }
    spName,
    { A stage direction. }
    spDirection);

  { What one word is, and which one of them it belongs to. }
  TScriptMark = record
    { What it is. }
    Part: TScriptPart;
    { The name or direction it belongs to: words of one have the same number
      (0 = spSaid). }
    Group: Integer;
    { Whose speech it stands in (TScriptFacts.Who; -1 = nobody's: a title, a
      heading, what comes before the first name). }
    Speaker: Integer;
    { The number of that speech, from 1 in the book's order (0 = none). }
    Speech: Integer;
  end;
  { The marks of a book's words. }
  TScriptMarks = array of TScriptMark;

  { What MarkScript found. }
  TScriptFacts = record
    { Speakers' names before speeches. }
    Names: Integer;
    { Different ones. }
    Speakers: Integer;
    { Words of the book from the first name to the last. }
    Span: Integer;
    { The names, each once, as first printed and without the stop after
      them. }
    Who: TWhisperStringArray;
  end;

  { A stretch of the narration one speaker says. }
  TScriptStretch = record
    { Who (TScriptFacts.Who). }
    Speaker: Integer;
    { The number of the speech (TScriptMark.Speech). }
    Speech: Integer;
    { The audio file. }
    FileIndex: Integer;
    { Its start in that file, s. }
    Start: Double;
    { Its end, s. }
    Stop: Double;
    { The name before the speech: its first word in the book. }
    NameWord: Integer;
    { Its words. }
    NameWords: Integer;
  end;
  { Stretches in the play's order. }
  TScriptStretchArray = array of TScriptStretch;

  { What ApplyBookStyle did. }
  TBookStyleReport = record
    { Speakers' names in what was read (a play may be one of several in its
      book). }
    Names: Integer;
    { Of them, those left unlit. }
    NamesUnlit: Integer;
    { Of them, those whose time went back to the speech beside them. }
    NamesGivenBack: Integer;
    { At least half the names were read out: they are all left as they are. }
    NamesRead: Boolean;
    { Stage directions in what was read. }
    Directions: Integer;
    { Of them, those left unlit. }
    DirectionsUnlit: Integer;
  end;

{ The style called AName in a queue file or on the command line, any case.
  @param(AStyle  the style; bsBook when there is none of that name)
  @returns(False when AName is neither '' nor a style's name) }
function FindBookStyle(const AName: string; out AStyle: TBookStyle): Boolean;

{ The styles' names, for a message: 'book, play'.
  @returns(the names) }
function BookStyleNames: string;

{ Tells the words of a play apart by the book's own layout: a name is at the
  start of a paragraph or of a line in it, in capitals ("JACK.", "SIR TOBY:",
  "CLARA [impulsively]", a line of its own), or - in a book without such
  names - one that begins many paragraphs ("Mar."). A direction is what is
  in brackets, a paragraph all in italics, or one that begins "Enter" or
  "Exit".
  @param(ABook  the book)
  @param(AFacts  how many names there are)
  @returns(a mark for every word of ABook.Words) }
function MarkScript(ABook: TEpubBook; out AFacts: TScriptFacts): TScriptMarks;

{ Whether a book with such names reads like a play (for a word in the log:
  nothing is switched by it).
  @param(AFacts  MarkScript's)
  @returns(it does) }
function LooksLikePlay(const AFacts: TScriptFacts): Boolean;

{ Applies a style's switches to the aligner's result. With bsBook nothing is
  touched.
  @param(AStyle  the style)
  @param(ASplit  the aligner's book words)
  @param(AMarks  what each of them is, one each)
  @param(AAligned  the aligner's result, changed here)
  @param(AStats  its figures, kept in step)
  @returns(what was done) }
function ApplyBookStyle(AStyle: TBookStyle; const ASplit: TWhisperStringArray; const AMarks: TScriptMarks;
  var AAligned: TWhisperAlignedWordArray; var AStats: TWhisperAlignStats): TBookStyleReport;

{ Who speaks when: the timed words that are said, put together while the same
  speaker goes on. A direction read out in a speech is between two stretches
  of it, for it is not his to say.
  @param(AMarks  MarkScript's, one for every word of the book)
  @param(AWordOf  the book's word of each word the times count)
  @param(ATimes  the words' times)
  @param(AJoined  how each word got its time: one read in another place than
    the book has it is nobody's speech there)
  @returns(the stretches) }
function SpeechStretches(const AMarks: TScriptMarks; const AWordOf: TWhisperIndexArray;
  const ATimes: TWhisperFileTimeArray; const AJoined: TWhisperAlignedWordArray): TScriptStretchArray;

{ Where the play itself begins: a cast recording opens with who reads whom,
  which is not in the book ("Algernon, read by ..."). Told by the last such
  words heard before the first speech; the first word after them that the book
  has is the beginning.
  @param(AMarks  MarkScript's, one for each of the aligner's book words)
  @param(AAligned  the aligner's result)
  @param(AWords  the transcript)
  @returns(its time, as the aligner's; -1 = no such opening was heard) }
function PlayBegins(const AMarks: TScriptMarks; const AAligned: TWhisperAlignedWordArray;
  const AWords: TWhisperWordArray): Int64;

{ The names a speaker's name stands for: "GWENDOLEN and CECILY" are two when
  both speak by themselves as well.
  @param(AFacts  MarkScript's)
  @param(ASpeaker  the speaker)
  @returns(the names, one at least) }
function SpeakerNames(const AFacts: TScriptFacts; ASpeaker: Integer): TWhisperStringArray;

implementation

uses
  System.Classes, System.Character;

const
  { Words in a speaker's name, at most. }
  NAME_WORDS = 6;
  { A name not followed by a stop or a bracket (on a line of its own) is one
    when it is there so often, at least: a title in capitals is not. }
  BARE_LEAST = 3;
  { A name not in capitals is one when it begins so many paragraphs. }
  MIXED_LEAST = 5;
  { Words in a name not in capitals, at most. }
  MIXED_WORDS = 3;
  { Share of a direction's words heard under which nobody read it: one word
    heard in a long one is chance. }
  DIRECTION_HEARD = 0.25;
  { Names, and different ones, that make a play. }
  PLAY_NAMES = 20;
  PLAY_SPEAKERS = 2;
  { Words of a book to each of its names in a play, at most (Earnest: 24). }
  PLAY_WORDS = 120;

function FindBookStyle(const AName: string; out AStyle: TBookStyle): Boolean;
var
  S: TBookStyle;
begin
  AStyle := bsBook;
  Result := Trim(AName) = '';
  for S := Low(TBookStyle) to High(TBookStyle) do
    if SameText(Trim(AName), BOOK_STYLES[S].Name) then
    begin
      AStyle := S;
      Result := True;
    end;
end;

function BookStyleNames: string;
var
  S: TBookStyle;
begin
  Result := '';
  for S := Low(TBookStyle) to High(TBookStyle) do
  begin
    if Result <> '' then
      Result := Result + ', ';
    Result := Result + BOOK_STYLES[S].Name;
  end;
end;

{ AText opens a stage direction: its first character is a bracket. }
function OpensBracket(const AText: string): Boolean;
begin
  Result := (AText <> '') and ((AText[1] = '[') or (AText[1] = '('));
end;

{ AText without its last character when that is a full stop or a colon.
  @returns(True when it was) }
function TakeStop(var AText: string): Boolean;
begin
  Result := (AText <> '') and ((AText[Length(AText)] = '.') or (AText[Length(AText)] = ':'));
  if Result then
    SetLength(AText, Length(AText) - 1);
end;

{ The letters of AText when it can be a word of a name: letters, figures and
  ' - & . only.
  @param(ACapitals  none of its letters is a small one)
  @returns(how many letters; -1 when it cannot) }
function NameLetters(const AText: string; out ACapitals: Boolean): Integer;
var
  C: Char;
begin
  Result := 0;
  ACapitals := True;
  for C in AText do
    if C.IsLetter then
    begin
      Inc(Result);
      if C.IsLower then
        ACapitals := False;
    end
    else if not (C.IsDigit or (C = '''') or (C = #$2019) or (C = '-') or (C = '&') or (C = '.')) then
      Exit(-1);
end;

{ AText, a name's word with its stop, is a title before a name: its stop does
  not end the name ("MRS. ALVING."); so is an initial. }
function IsTitle(const AText: string): Boolean;
begin
  Result := SameText(AText, 'MR') or SameText(AText, 'MRS') or SameText(AText, 'MS') or SameText(AText, 'DR') or
    SameText(AText, 'ST') or SameText(AText, 'REV') or SameText(AText, 'CAPT') or SameText(AText, 'COL') or
    SameText(AText, 'MME') or (Length(AText) = 1);
end;

{ AText begins a heading or a direction, not a speaker's line. }
function IsHeading(const AText: string): Boolean;
begin
  Result := SameText(AText, 'ENTER') or SameText(AText, 'RE-ENTER') or SameText(AText, 'EXIT') or
    SameText(AText, 'EXEUNT') or SameText(AText, 'FINIS') or SameText(AText, 'CURTAIN') or
    SameText(AText, 'ACT') or SameText(AText, 'SCENE') or SameText(AText, 'ACTUS') or
    SameText(AText, 'SCENA') or SameText(AText, 'SCOENA') or SameText(AText, 'CHAPTER') or
    SameText(AText, 'PART') or SameText(AText, 'BOOK') or SameText(AText, 'CHARACTERS') or
    SameText(AText, 'PERSONS') or SameText(AText, 'DRAMATIS') or SameText(AText, 'TABLEAU') or
    // German (zip 884)
    SameText(AText, 'AKT') or SameText(AText, 'AUFZUG') or SameText(AText, 'AUFTRITT') or
    SameText(AText, 'SZENE') or SameText(AText, 'PERSONEN') or SameText(AText, 'VORHANG');
end;

{ A paragraph that begins with AWord, and has ACount words, ends the speeches
  before it: "ACT II", "Curtain.", "THE END". In a speech the words are not
  in capitals ("Act as you please"). }
function EndsSpeeches(const AWord: string; ACount: Integer): Boolean;
var
  T: string;
  Capitals: Boolean;
begin
  T := AWord;
  TakeStop(T);
  Result := (NameLetters(T, Capitals) > 0) and ((Capitals and (IsHeading(T) or SameText(T, 'END') or
    (SameText(T, 'THE') and (ACount <= 3)))) or ((ACount <= 3) and (SameText(T, 'CURTAIN') or
    SameText(T, 'FINIS') or SameText(T, 'END'))));
end;

{ The word AI of a block begins a line: the block's first, or after a line
  break. }
function BeginsLine(const ABlock: TEpubBlock; AI: Integer): Boolean;
var
  K: Integer;
begin
  if AI = 0 then
    Exit(True);
  for K := ABlock.Words[AI - 1].Start + ABlock.Words[AI - 1].Length to ABlock.Words[AI].Start - 1 do
    if ABlock.Text[K + 1] = #10 then
      Exit(True);
  Result := False;
end;

{ Every word of a block is in italics. }
function AllItalic(const ABlock: TEpubBlock): Boolean;
var
  I, K, At: Integer;
  Found: Boolean;
begin
  Result := Length(ABlock.Words) > 0;
  for I := 0 to High(ABlock.Words) do
  begin
    // the word's middle: a bracket beside it may be upright
    At := ABlock.Words[I].Start + ABlock.Words[I].Length div 2;
    Found := False;
    for K := 0 to High(ABlock.Runs) do
      if (At >= ABlock.Runs[K].Start) and (At < ABlock.Runs[K].Start + ABlock.Runs[K].Length) then
        Found := ersItalic in ABlock.Runs[K].Styles;
    if not Found then
      Exit(False);
  end;
end;

type
  { How sure a name is. }
  TNameKind = (
    { In capitals, with a stop or before a bracket. }
    nkCapitals,
    { In capitals, on a line of its own without a stop. }
    nkBare,
    { Not in capitals, with a stop, at the start of a paragraph. }
    nkMixed);

  { A name found. }
  TNameFound = record
    { Its first word (ABook.Words). }
    First: Integer;
    { Its words. }
    Count: Integer;
    { How sure it is. }
    Kind: TNameKind;
    { The name without its stop, in capitals. }
    Name: string;
  end;

  { MarkScript's work. }
  TScriptReader = class
  public
    { The marks. }
    Marks: TScriptMarks;
    { The names found so far, sure or not. }
    Found: array of TNameFound;
    { Those in use in Found. }
    Count: Integer;
    { Every name with how often it was found ("NAME=5"), by its kind. }
    Often: array[TNameKind] of TStringList;
    { The last group given. }
    Group: Integer;
    { Makes the lists. }
    constructor Create;
    { Frees them. }
    destructor Destroy; override;
    { The name at word AI of ABlock.
      @returns(its words; 0 when there is none) }
    function NameAt(ABook: TEpubBook; const ABlock: TEpubBlock; AFirst, AI: Integer; out AName: string;
      out AKind: TNameKind): Integer;
    { Notes the names of a block (AFirst: the document's first word). }
    procedure ReadNames(ABook: TEpubBook; const ABlock: TEpubBlock; AFirst: Integer);
    { Marks a block's directions. AStarted: the speeches have begun. }
    procedure ReadDirections(ABook: TEpubBook; const ABlock: TEpubBlock; AFirst: Integer; AStarted: Boolean);
    { How often AName was found as AKind. }
    function Times(const AName: string; AKind: TNameKind): Integer;
  end;

constructor TScriptReader.Create;
var
  K: TNameKind;
begin
  inherited Create;
  for K := Low(TNameKind) to High(TNameKind) do
  begin
    Often[K] := TStringList.Create;
    Often[K].Sorted := True;
  end;
end;

destructor TScriptReader.Destroy;
var
  K: TNameKind;
begin
  for K := Low(TNameKind) to High(TNameKind) do
    Often[K].Free;
  inherited;
end;

function TScriptReader.Times(const AName: string; AKind: TNameKind): Integer;
var
  I: Integer;
begin
  I := Often[AKind].IndexOf(AName);
  if I < 0 then
    Result := 0
  else
    Result := Integer(NativeInt(Often[AKind].Objects[I]));
end;

function TScriptReader.NameAt(ABook: TEpubBook; const ABlock: TEpubBlock; AFirst, AI: Integer; out AName: string;
  out AKind: TNameKind): Integer;
var
  K, Letters, N: Integer;
  T: string;
  Stop, Capitals, All, Joining: Boolean;
begin
  Result := 0;
  AName := '';
  AKind := nkCapitals;
  Letters := 0;
  All := True;
  Joining := False;
  for K := AI to AI + NAME_WORDS do
  begin
    // the line, or what is before a bracket, ends the name
    if (K > High(ABlock.Words)) or ((K > AI) and BeginsLine(ABlock, K)) then
    begin
      if All and not Joining and (Letters >= 2) then
      begin
        AKind := nkBare;
        Result := K - AI;
      end;
      Exit;
    end;
    T := ABook.Words[AFirst + ABlock.Words[K].Word].Text;
    if (K > AI) and OpensBracket(T) then
    begin
      if All and not Joining and (Letters >= 2) then
        Result := K - AI;
      Exit;
    end;
    if K = AI + NAME_WORDS then
      Exit;
    Stop := TakeStop(T);
    if (K = AI) and IsHeading(T) then
      Exit;
    N := NameLetters(T, Capitals);
    if (N < 0) or ((N = 0) and (K = AI) and Stop) then
      Exit;
    // GWENDOLEN and CECILY
    Joining := not Capitals and (K > AI) and not Stop and ((T = 'and') or (T = 'of') or (T = 'the'));
    if not Joining then
    begin
      if not Capitals then
      begin
        // "Mar.", "S.Dromio.", "4th Moorish Woman.": each word a capital or a figure first
        if (K >= AI + MIXED_WORDS) or not (T[1].IsUpper or T[1].IsDigit) then
          Exit;
        All := False;
      end;
      Inc(Letters, N);
    end;
    if AName <> '' then
      AName := AName + ' ';
    AName := AName + T.ToUpper;
    if Stop and not IsTitle(T) then
    begin
      if Letters < 2 then
        Exit;
      if All then
        Result := K - AI + 1
      else if (AI = 0) and (K - AI < MIXED_WORDS) then
      begin
        AKind := nkMixed;
        Result := K - AI + 1;
      end;
      Exit;
    end;
  end;
end;

procedure TScriptReader.ReadNames(ABook: TEpubBook; const ABlock: TEpubBlock; AFirst: Integer);
var
  I, N, At: Integer;
  Name: string;
  Kind: TNameKind;
begin
  if (ABlock.Kind in [ebkHeading, ebkImage, ebkRule]) or (ABlock.Role in [ewrHeading, ewrNav]) then
    Exit;
  for I := 0 to High(ABlock.Words) do
  begin
    if not BeginsLine(ABlock, I) then
      Continue;
    N := NameAt(ABook, ABlock, AFirst, I, Name, Kind);
    if N = 0 then
      Continue;
    if Count = Length(Found) then
      SetLength(Found, 256 + Count * 2);
    Found[Count].First := AFirst + ABlock.Words[I].Word;
    Found[Count].Count := N;
    Found[Count].Kind := Kind;
    Found[Count].Name := Name;
    Inc(Count);
    At := Often[Kind].IndexOf(Name);
    if At < 0 then
      At := Often[Kind].Add(Name);
    Often[Kind].Objects[At] := TObject(NativeInt(Often[Kind].Objects[At]) + 1);
  end;
end;

procedure TScriptReader.ReadDirections(ABook: TEpubBook; const ABlock: TEpubBlock; AFirst: Integer;
  AStarted: Boolean);
var
  I, K, Depth, Last, W: Integer;
  T: string;
  C, Open, Close: Char;
begin
  if (Length(ABlock.Words) = 0) or (ABlock.Kind in [ebkHeading, ebkImage, ebkRule]) or
    (ABlock.Role in [ewrHeading, ewrNav]) then
    Exit;
  // a paragraph that is a direction as a whole
  if AStarted and (Marks[AFirst + ABlock.Words[0].Word].Part <> spName) then
  begin
    T := ABook.Words[AFirst + ABlock.Words[0].Word].Text;
    if (T = 'Enter') or (T = 'Re-enter') or (T = 'Exit') or (T = 'Exit.') or (T = 'Exeunt') or (T = 'Exeunt.') or
      AllItalic(ABlock) then
    begin
      Inc(Group);
      for I := 0 to High(ABlock.Words) do
      begin
        W := AFirst + ABlock.Words[I].Word;
        // a speaker's line in it is his
        if Marks[W].Part = spName then
          Break;
        Marks[W].Part := spDirection;
        Marks[W].Group := Group;
      end;
      Exit;
    end;
  end;
  // what is in brackets
  I := 0;
  while I <= High(ABlock.Words) do
  begin
    T := ABook.Words[AFirst + ABlock.Words[I].Word].Text;
    if not OpensBracket(T) or (Marks[AFirst + ABlock.Words[I].Word].Part = spName) then
    begin
      Inc(I);
      Continue;
    end;
    Open := T[1];
    if Open = '[' then
      Close := ']'
    else
      Close := ')';
    Depth := 0;
    Last := -1;
    for K := I to High(ABlock.Words) do
    begin
      for C in ABook.Words[AFirst + ABlock.Words[K].Word].Text do
        if C = Open then
          Inc(Depth)
        else if C = Close then
          Dec(Depth);
      if Depth <= 0 then
      begin
        Last := K;
        Break;
      end;
    end;
    if Last < 0 then
    begin
      // never closed: that one word is no direction
      Inc(I);
      Continue;
    end;
    Inc(Group);
    for K := I to Last do
    begin
      Marks[AFirst + ABlock.Words[K].Word].Part := spDirection;
      Marks[AFirst + ABlock.Words[K].Word].Group := Group;
    end;
    I := Last + 1;
  end;
end;

function MarkScript(ABook: TEpubBook; out AFacts: TScriptFacts): TScriptMarks;
var
  R: TScriptReader;
  Layout: TEpubDocLayout;
  Blocks: array of TEpubBlockArray;
  Speakers: TStringList;
  D, I, K, W, Capitals, Mixed, FirstName, Speaker, Speech: Integer;
  Taken: Boolean;
  Printed: string;
  // per name, in the order of their groups (from 1): who
  WhoOf: array of Integer;
begin
  AFacts := Default(TScriptFacts);
  R := TScriptReader.Create;
  Speakers := TStringList.Create;
  try
    Speakers.Sorted := True;
    Speakers.Duplicates := dupIgnore;
    WhoOf := nil;
    SetLength(R.Marks, ABook.WordCount);
    for I := 0 to High(R.Marks) do
    begin
      R.Marks[I].Part := spSaid;
      R.Marks[I].Group := 0;
      R.Marks[I].Speaker := -1;
      R.Marks[I].Speech := 0;
    end;
    SetLength(Blocks, Length(ABook.Documents));
    for D := 0 to High(ABook.Documents) do
    begin
      Layout := ABook.DocumentLayout(D);
      try
        Blocks[D] := Layout.Blocks;
      finally
        Layout.Free;
      end;
      for I := 0 to High(Blocks[D]) do
        R.ReadNames(ABook, Blocks[D][I], ABook.Documents[D].FirstWord);
    end;
    // a book writes its names one way: the one there is more of
    Capitals := 0;
    Mixed := 0;
    for I := 0 to R.Count - 1 do
      if R.Found[I].Kind <> nkMixed then
        Inc(Capitals)
      else if R.Times(R.Found[I].Name, nkMixed) >= MIXED_LEAST then
        Inc(Mixed);
    FirstName := MaxInt;
    for I := 0 to R.Count - 1 do
    begin
      case R.Found[I].Kind of
        nkCapitals: Taken := (Capitals >= Mixed) or (R.Times(R.Found[I].Name, nkCapitals) >= MIXED_LEAST);
        nkBare: Taken := (Capitals >= Mixed) and ((R.Times(R.Found[I].Name, nkBare) >= BARE_LEAST) or
          (R.Times(R.Found[I].Name, nkCapitals) >= BARE_LEAST));
      else
        Taken := (Mixed > Capitals) and (R.Times(R.Found[I].Name, nkMixed) >= MIXED_LEAST);
      end;
      if not Taken then
        Continue;
      if R.Found[I].First < FirstName then
        FirstName := R.Found[I].First;
      Inc(AFacts.Names);
      AFacts.Span := R.Found[I].First - FirstName + 1;
      Inc(R.Group);
      for K := R.Found[I].First to R.Found[I].First + R.Found[I].Count - 1 do
      begin
        R.Marks[K].Part := spName;
        R.Marks[K].Group := R.Group;
      end;
      K := Speakers.IndexOf(R.Found[I].Name);
      if K < 0 then
      begin
        // as it is printed: "MRS. ALVING"
        Printed := '';
        for W := R.Found[I].First to R.Found[I].First + R.Found[I].Count - 1 do
        begin
          if Printed <> '' then
            Printed := Printed + ' ';
          Printed := Printed + ABook.Words[W].Text;
        end;
        TakeStop(Printed);
        SetLength(AFacts.Who, Length(AFacts.Who) + 1);
        AFacts.Who[High(AFacts.Who)] := Printed;
        K := Speakers.Add(R.Found[I].Name);
        Speakers.Objects[K] := TObject(NativeInt(High(AFacts.Who)));
      end;
      SetLength(WhoOf, R.Group + 1);
      WhoOf[R.Group] := Integer(NativeInt(Speakers.Objects[K]));
    end;
    AFacts.Speakers := Speakers.Count;
    for D := 0 to High(Blocks) do
      for I := 0 to High(Blocks[D]) do
        if Length(Blocks[D][I].Words) > 0 then
          R.ReadDirections(ABook, Blocks[D][I], ABook.Documents[D].FirstWord,
            ABook.Documents[D].FirstWord + Blocks[D][I].Words[0].Word > FirstName);
    // whose speech each word stands in
    Speaker := -1;
    Speech := 0;
    for D := 0 to High(Blocks) do
      for I := 0 to High(Blocks[D]) do
      begin
        if Length(Blocks[D][I].Words) = 0 then
          Continue;
        W := ABook.Documents[D].FirstWord + Blocks[D][I].Words[0].Word;
        if (Blocks[D][I].Kind = ebkHeading) or (Blocks[D][I].Role = ewrHeading) or ((R.Marks[W].Part = spSaid) and
          EndsSpeeches(ABook.Words[W].Text, Length(Blocks[D][I].Words))) then
          Speaker := -1;
        for K := 0 to High(Blocks[D][I].Words) do
        begin
          W := ABook.Documents[D].FirstWord + Blocks[D][I].Words[K].Word;
          if (R.Marks[W].Part = spName) and ((W = 0) or (R.Marks[W - 1].Group <> R.Marks[W].Group)) then
          begin
            Speaker := WhoOf[R.Marks[W].Group];
            Inc(Speech);
          end;
          if Speaker >= 0 then
          begin
            R.Marks[W].Speaker := Speaker;
            R.Marks[W].Speech := Speech;
          end;
        end;
      end;
    Result := R.Marks;
  finally
    Speakers.Free;
    R.Free;
  end;
end;

function SpeechStretches(const AMarks: TScriptMarks; const AWordOf: TWhisperIndexArray;
  const ATimes: TWhisperFileTimeArray; const AJoined: TWhisperAlignedWordArray): TScriptStretchArray;
var
  I, N, W: Integer;
  Going: Boolean;
  // per speech: where its name stands
  NameFirst, NameCount: array of Integer;
begin
  Result := nil;
  NameFirst := nil;
  NameCount := nil;
  for W := 0 to High(AMarks) do
    if (AMarks[W].Part = spName) and (AMarks[W].Speech > 0) then
    begin
      if AMarks[W].Speech >= Length(NameFirst) then
      begin
        SetLength(NameFirst, AMarks[W].Speech * 2 + 1);
        SetLength(NameCount, AMarks[W].Speech * 2 + 1);
      end;
      if NameCount[AMarks[W].Speech] = 0 then
        NameFirst[AMarks[W].Speech] := W;
      Inc(NameCount[AMarks[W].Speech]);
    end;
  SetLength(Result, Length(ATimes));
  N := 0;
  Going := False;
  for I := 0 to High(ATimes) do
  begin
    W := AWordOf[ATimes[I].Word];
    if (AMarks[W].Part <> spSaid) or (AMarks[W].Speaker < 0) or (AJoined[ATimes[I].Word].Match = wamMoved) then
    begin
      Going := False;
      Continue;
    end;
    if Going and (Result[N - 1].Speech = AMarks[W].Speech) and (Result[N - 1].FileIndex = ATimes[I].FileIndex) then
    begin
      if ATimes[I].EndTime > Result[N - 1].Stop then
        Result[N - 1].Stop := ATimes[I].EndTime;
      Continue;
    end;
    Result[N].Speaker := AMarks[W].Speaker;
    Result[N].Speech := AMarks[W].Speech;
    Result[N].FileIndex := ATimes[I].FileIndex;
    Result[N].Start := ATimes[I].StartTime;
    Result[N].Stop := ATimes[I].EndTime;
    Result[N].NameWord := NameFirst[AMarks[W].Speech];
    Result[N].NameWords := NameCount[AMarks[W].Speech];
    Inc(N);
    Going := True;
  end;
  SetLength(Result, N);
end;

function PlayBegins(const AMarks: TScriptMarks; const AAligned: TWhisperAlignedWordArray;
  const AWords: TWhisperWordArray): Int64;
const
  { Words of a recording's opening, as the aligner compares words. }
  CREDITS: array[0..16] of string = ('read', 'reading', 'reads', 'librivox', 'narrated', 'narration', 'narrator',
    'played', 'performed', 'recording', 'recordings',
    // German (zip 884)
    'gelesen', 'gesprochen', 'liest', 'aufnahme', 'aufnahmen', 'sprecher');
var
  I, K, W, First, Credit: Integer;
  Paired: array of Boolean;
  T: string;
begin
  Result := -1;
  if Length(AMarks) <> Length(AAligned) then
    Exit;
  // the first word of the first speech
  First := 0;
  while (First <= High(AAligned)) and not ((AMarks[First].Part = spSaid) and (AMarks[First].Speaker >= 0) and
    (AAligned[First].Match in [wamExact, wamSimilar])) do
    Inc(First);
  if First > High(AAligned) then
    Exit;
  W := AAligned[First].WordIndex;
  Paired := nil;
  SetLength(Paired, W + 1);
  for I := 0 to First do
    if (AAligned[I].Match in [wamExact, wamSimilar]) and (AAligned[I].WordIndex <= W) then
      Paired[AAligned[I].WordIndex] := True;
  // the last of the opening's words the book has not
  Credit := -1;
  for I := 0 to W do
    if not Paired[I] then
    begin
      T := WhisperNormalizeWord(AWords[I].Text);
      for K := 0 to High(CREDITS) do
        if T = CREDITS[K] then
          Credit := I;
    end;
  if Credit < 0 then
    Exit;
  for I := Credit + 1 to W do
    if Paired[I] then
      Exit(AWords[I].T0);
end;

function SpeakerNames(const AFacts: TScriptFacts; ASpeaker: Integer): TWhisperStringArray;
var
  Name, One: string;
  P, K: Integer;
  Known: Boolean;
begin
  Name := StringReplace(AFacts.Who[ASpeaker], ' & ', ' and ', []);
  Name := StringReplace(Name, ' AND ', ' and ', []);
  Result := nil;
  repeat
    P := Pos(' and ', Name);
    if P > 0 then
    begin
      One := Trim(Copy(Name, 1, P - 1));
      Delete(Name, 1, P + 4);
    end
    else
      One := Trim(Name);
    Known := False;
    for K := 0 to High(AFacts.Who) do
      if (K <> ASpeaker) and SameText(AFacts.Who[K], One) then
      begin
        Known := True;
        One := AFacts.Who[K];
      end;
    if not Known then
      Break;
    SetLength(Result, Length(Result) + 1);
    Result[High(Result)] := One;
  until P = 0;
  if Known then
    Exit;
  SetLength(Result, 1);
  Result[0] := AFacts.Who[ASpeaker];
end;

function LooksLikePlay(const AFacts: TScriptFacts): Boolean;
begin
  Result := (AFacts.Names >= PLAY_NAMES) and (AFacts.Speakers >= PLAY_SPEAKERS) and
    (AFacts.Span div AFacts.Names <= PLAY_WORDS);
end;

{ A word with a time of its own: it was heard. }
function IsHeard(const AWord: TWhisperAlignedWord): Boolean;
begin
  Result := AWord.Match in [wamExact, wamSimilar];
end;

{ A word that was not heard where the book has it. }
function IsUnheard(const AWord: TWhisperAlignedWord): Boolean;
begin
  Result := AWord.Match in [wamInterpolated, wamNotHeard, wamNotSpoken];
end;

{ Counts a word out of (-1) or into (1) the aligner's figures. }
procedure CountMatch(AMatch: TWhisperAlignMatch; AStep: Integer; var AStats: TWhisperAlignStats);
begin
  case AMatch of
    wamExact: Inc(AStats.Exact, AStep);
    wamSimilar: Inc(AStats.Similar, AStep);
    wamInterpolated: Inc(AStats.Interpolated, AStep);
    wamNotSpoken: Inc(AStats.NotSpoken, AStep);
    wamNotHeard: Inc(AStats.NotHeard, AStep);
    wamMoved: Inc(AStats.Moved, AStep);
  end;
end;

function ApplyBookStyle(AStyle: TBookStyle; const ASplit: TWhisperStringArray; const AMarks: TScriptMarks;
  var AAligned: TWhisperAlignedWordArray; var AStats: TWhisperAlignStats): TBookStyleReport;

  { Words AFirst to ALast were not read: no time. }
  procedure Unlight(AFirst, ALast: Integer);
  var
    K: Integer;
  begin
    for K := AFirst to ALast do
    begin
      if AAligned[K].Match = wamNone then
        Continue;
      CountMatch(AAligned[K].Match, -1, AStats);
      AAligned[K].Match := wamNotSpoken;
      AAligned[K].T0 := -1;
      AAligned[K].T1 := -1;
      AAligned[K].WordIndex := -1;
      CountMatch(wamNotSpoken, 1, AStats);
    end;
  end;

  { The same words stand at ATo as in the name at AFirst (ACount of them):
    those heard as the name that were not heard there are given to them.
    @returns(True when one was) }
  function GiveTo(ATo, AFirst, ACount: Integer): Boolean;
  var
    K: Integer;
  begin
    Result := False;
    if (ATo < 0) or (ATo + ACount - 1 > High(AAligned)) then
      Exit;
    for K := 0 to ACount - 1 do
      if (WhisperNormalizeWord(ASplit[ATo + K]) <> WhisperNormalizeWord(ASplit[AFirst + K])) or
        (AMarks[ATo + K].Part = spName) then
        Exit;
    for K := 0 to ACount - 1 do
      if IsHeard(AAligned[AFirst + K]) and IsUnheard(AAligned[ATo + K]) then
      begin
        CountMatch(AAligned[ATo + K].Match, -1, AStats);
        AAligned[ATo + K] := AAligned[AFirst + K];
        // the name's word is counted as not spoken from here
        AAligned[AFirst + K].Match := wamNotSpoken;
        AAligned[AFirst + K].T0 := -1;
        AAligned[AFirst + K].T1 := -1;
        AAligned[AFirst + K].WordIndex := -1;
        CountMatch(wamNotSpoken, 1, AStats);
        Result := True;
      end;
  end;

  { How many words of AFirst .. ALast were heard, and how many there are. }
  procedure Count(AFirst, ALast: Integer; out AHeard, AWords: Integer);
  var
    K: Integer;
  begin
    AHeard := 0;
    AWords := 0;
    for K := AFirst to ALast do
      if AAligned[K].Match <> wamNone then
      begin
        Inc(AWords);
        if IsHeard(AAligned[K]) or (AAligned[K].Match = wamMoved) then
          Inc(AHeard);
      end;
  end;

  { The last word of the name or direction that begins at AI. }
  function EndOf(AI: Integer): Integer;
  begin
    Result := AI;
    while (Result < High(AMarks)) and (AMarks[Result + 1].Group = AMarks[AI].Group) do
      Inc(Result);
  end;

var
  I, K, First, Final, Last, Heard, Words, Read: Integer;
begin
  Result := Default(TBookStyleReport);
  if Length(AMarks) <> Length(AAligned) then
    Exit;
  // from the first word heard to the last: the rest has no time anyway
  First := 0;
  while (First <= High(AAligned)) and not IsHeard(AAligned[First]) do
    Inc(First);
  Final := High(AAligned);
  while (Final > First) and not IsHeard(AAligned[Final]) do
    Dec(Final);
  // (a name or direction is taken whole)
  while (First > 0) and (First <= High(AMarks)) and (AMarks[First].Group > 0) and
    (AMarks[First - 1].Group = AMarks[First].Group) do
    Dec(First);
  if BOOK_STYLES[AStyle].SpeakerNames then
  begin
    // a name said at the end of the speech before, or at the start of his
    // own, was heard THERE: "honoured Natalya Stepanovna? NATALYA STEPANOVNA."
    Read := 0;
    I := First;
    while I <= Final do
    begin
      if AMarks[I].Part = spName then
      begin
        Last := EndOf(I);
        Inc(Result.Names);
        if GiveTo(I - (Last - I + 1), I, Last - I + 1) or GiveTo(Last + 1, I, Last - I + 1) then
          Inc(Result.NamesGivenBack);
        Count(I, Last, Heard, Words);
        if (Words > 0) and (Heard = Words) then
          Inc(Read);
        I := Last;
      end;
      Inc(I);
    end;
    // a reader who says the names says them all: those not heard were dropped
    Result.NamesRead := (Result.Names > 0) and (Read * 2 >= Result.Names);
    if not Result.NamesRead then
    begin
      I := First;
      while I <= Final do
      begin
        if AMarks[I].Part = spName then
        begin
          Last := EndOf(I);
          Count(I, Last, Heard, Words);
          if Heard < Words then
          begin
            // "LADY BRACKNELL. Lady Bloxham?": a part of the name alike
            for K := I to Last do
              if not GiveTo(I - 1, K, 1) then
                GiveTo(Last + 1, K, 1);
            Unlight(I, Last);
            Inc(Result.NamesUnlit);
          end;
          I := Last;
        end;
        Inc(I);
      end;
    end;
  end;
  if BOOK_STYLES[AStyle].Directions then
  begin
    I := First;
    while I <= Final do
    begin
      if AMarks[I].Part = spDirection then
      begin
        Last := EndOf(I);
        Inc(Result.Directions);
        Count(I, Last, Heard, Words);
        if (Words > 0) and (Heard < Words * DIRECTION_HEARD) then
        begin
          Unlight(I, Last);
          Inc(Result.DirectionsUnlit);
        end;
        I := Last;
      end;
      Inc(I);
    end;
  end;
end;

end.
