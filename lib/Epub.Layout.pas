(* @abstract(The layout model of a content document: its words (with their
  element ids and roles) and, for a renderer, its blocks of styled text.)

  @link(TEpubDocLayout) walks a document's body once. Without blocks it
  only splits the text into words - what TEpubBook.Words, the aligner and
  media overlays use. With blocks it also produces what a reflowing
  renderer draws: paragraphs, headings, list items, table cells,
  preformatted text, pictures and rules, each with its text, its styled
  runs (italic, bold, small caps, size, links, ...) and the character
  span of every word. The words are the same in both modes - one walker,
  one numbering - so a word index from an overlay or an alignment always
  finds its place on screen.

  Styles come from the element names (an HTML reader's defaults: em / i
  italic, h1 large and bold, ...) and from the book's CSS through
  Epub.Css (classes, style attributes). Character offsets are 0-based and
  in the compiler's string units: UTF-16 code units with Delphi (what
  Skia's paragraph ranges use), bytes of UTF-8 with FPC.

  Framework-free; compiles with Delphi and FPC. *)
unit Epub.Layout;

{$I Epub.inc}

interface

uses
  SysUtils, Classes,
  Epub.Zip, Epub.Xml, Epub.Css;

type
  { What a word is part of (decided by the markup around it, never by the
    words themselves). }
  TEpubWordRole = (
    { Running text. }
    ewrBody,
    { A heading (h1 - h6). }
    ewrHeading,
    { A figure or table caption. }
    ewrCaption,
    { A footnote, endnote or aside. }
    ewrNote,
    { A table cell. }
    ewrTable,
    { Preformatted text (pre). }
    ewrPreformatted,
    { Navigation (a nav element inside a content document). }
    ewrNav);

  { What a block is. }
  TEpubBlockKind = (
    { A paragraph (p, div, ... and loose text). }
    ebkParagraph,
    { A heading; Level 1 - 6. }
    ebkHeading,
    { A list item; Level = nesting depth from 1. }
    ebkListItem,
    { A table cell. }
    ebkTableCell,
    { Preformatted text: white space and line breaks kept. }
    ebkPreformatted,
    { A picture: ImagePath, ImageAlt. }
    ebkImage,
    { A horizontal rule. }
    ebkRule);

  { A style of a run. }
  TEpubRunStyle = (
    { Italic. }
    ersItalic,
    { Bold. }
    ersBold,
    { Small capitals. }
    ersSmallCaps,
    { Underlined. }
    ersUnderline,
    { Struck through. }
    ersStrike,
    { Monospace. }
    ersMono,
    { Superscript. }
    ersSuper,
    { Subscript. }
    ersSub,
    { A link (Href). }
    ersLink);
  { The styles of a run. }
  TEpubRunStyles = set of TEpubRunStyle;

  { A stretch of a block's text in one style. }
  TEpubRun = record
    { First character (0-based) in the block's Text. }
    Start: Integer;
    { Number of characters. }
    Length: Integer;
    { Styles. }
    Styles: TEpubRunStyles;
    { Font size as a factor of the reader's base size. }
    Size: Double;
    { Link target as written (for ersLink). }
    Href: string;
  end;
  { Runs of a block, in order, covering its whole Text. }
  TEpubRunArray = array of TEpubRun;

  { Where a word is in a block's text. }
  TEpubWordSpan = record
    { The word (index into the layout's Words). }
    Word: Integer;
    { First character (0-based) in the block's Text. }
    Start: Integer;
    { Number of characters. }
    Length: Integer;
  end;
  { Word spans of a block, in order. }
  TEpubWordSpanArray = array of TEpubWordSpan;

  { One block of a document. }
  TEpubBlock = record
    { What it is. }
    Kind: TEpubBlockKind;
    { Heading level (1 - 6) or list depth (from 1); 0 otherwise. }
    Level: Integer;
    { The role of its words. }
    Role: TEpubWordRole;
    { Alignment (never etaInherit). }
    Align: TEpubTextAlign;
    { First-line indent, em. }
    TextIndent: Double;
    { Left margin, em (blockquotes, lists). }
    MarginLeft: Double;
    { The text (white space collapsed unless preformatted; #10 = a line
      break). }
    Text: string;
    { Its styled runs. }
    Runs: TEpubRunArray;
    { Its words. }
    Words: TEpubWordSpanArray;
    { Full archive path of the picture (ebkImage). }
    ImagePath: string;
    { The picture's alt text (ebkImage). }
    ImageAlt: string;
    { Id of the block's element, '' when it has none. }
    Id: string;
  end;
  { Blocks in document order. }
  TEpubBlockArray = array of TEpubBlock;

  { One word of a document. }
  TEpubLayoutWord = record
    { The word as written, punctuation included. }
    Text: string;
    { Index of the innermost element with an id around it (into Ids), -1
      when none. }
    IdIndex: Integer;
    { What it is part of. }
    Role: TEpubWordRole;
    { Its block (-1 without blocks). }
    Block: Integer;
  end;
  { Words of a document. }
  TEpubLayoutWordArray = array of TEpubLayoutWord;

  { One element id of a document and the words it holds. }
  TEpubLayoutId = record
    { The id. }
    Id: string;
    { First word inside it, -1 when none. }
    FirstWord: Integer;
    { Last word inside it, -1 when none. }
    LastWord: Integer;
    { The block it starts in (-1 without blocks). }
    Block: Integer;
  end;
  { Ids in document order. }
  TEpubLayoutIdArray = array of TEpubLayoutId;

  { Where a word is in the parsed document (layouts made with sources):
    for a writer that wraps words in elements. Positions are 1-based
    character indexes into the text nodes' @link(TEpubXmlNode.Text); map
    them to the source with EpubXmlRawIndex. The nodes belong to the
    document the layout was made from: valid while it lives. }
  TEpubWordSource = record
    { The text node the word starts in. }
    FirstNode: TEpubXmlNode;
    { Its first character there. }
    FirstStart: Integer;
    { Its last character in FirstNode (the whole word when FirstNode =
      LastNode). }
    FirstEnd: Integer;
    { The text node the word ends in (another one when markup splits the
      word: '<i>Moby</i>-Dick'). }
    LastNode: TEpubXmlNode;
    { Its last character there. }
    LastEnd: Integer;
    { The innermost block element around the word (p, li, h1, ... or the
      body), as the walker saw it (CSS display included). }
    Block: TEpubXmlNode;
  end;
  { Word sources, one per word. }
  TEpubWordSourceArray = array of TEpubWordSource;

  { The layout of one content document. }
  TEpubDocLayout = class
  private
    { Backing field of @link(Words). }
    FWords: TEpubLayoutWordArray;
    { Words in use. }
    FWordCount: Integer;
    { Backing field of @link(Ids). }
    FIds: TEpubLayoutIdArray;
    { Ids in use in FIds (it grows by doubling while walking). }
    FIdCount: Integer;
    { Backing field of @link(Sources). }
    FSources: TEpubWordSourceArray;
    { Record the sources. }
    FWithSources: Boolean;
    { Backing field of @link(Blocks). }
    FBlocks: TEpubBlockArray;
    { Blocks in use. }
    FBlockCount: Integer;
    { The words, trimmed. }
    function GetWords: TEpubLayoutWordArray;
    { The blocks, trimmed. }
    function GetBlocks: TEpubBlockArray;
  public
    { Lays out the body of document ADocPath.
      @param(ABody  The document's body element (or root).)
      @param(ADocPath  Its archive path (for pictures' paths).)
      @param(AStyles  Its style sheets; nil = element defaults only.)
      @param(AWithBlocks  Also build the blocks (else only the words).)
      @param(AWithSources  Also record where each word is in the parsed
        document (@link(Sources)).) }
    constructor Create(ABody: TEpubXmlNode; const ADocPath: string; AStyles: TEpubStyleSheet;
      AWithBlocks: Boolean; AWithSources: Boolean = False);
    { A layout read back from what @link(SaveToStream) wrote (a cache of
      laid-out documents: zip 351).
      @param(AStream  read from its position on)
      @raises(EEpubError when the bytes are not such a layout) }
    constructor CreateFromStream(AStream: TStream);
    { Writes the layout - its words, ids and blocks, not its
      @link(Sources) - for @link(CreateFromStream): numbers as they lie in
      memory, texts as UTF-8; for this program on this kind of machine
      (a cache), not a file to pass on.
      @param(AStream  written at its position) }
    procedure SaveToStream(AStream: TStream);
    { Index of id AId in Ids, -1 when absent. }
    function IndexOfId(const AId: string): Integer;
    { The words. }
    property Words: TEpubLayoutWordArray read GetWords;
    { Number of words. }
    property WordCount: Integer read FWordCount;
    { The element ids. }
    property Ids: TEpubLayoutIdArray read FIds;
    { The blocks (empty without blocks). }
    property Blocks: TEpubBlockArray read GetBlocks;
    { Number of blocks. }
    property BlockCount: Integer read FBlockCount;
    { Where each word is (made with AWithSources; else empty). }
    property Sources: TEpubWordSourceArray read FSources;
  end;

{ Name of a word role ('body', 'heading', ...). }
function EpubWordRoleName(ARole: TEpubWordRole): string;
{ Name of a block kind ('paragraph', 'heading', ...). }
function EpubBlockKindName(AKind: TEpubBlockKind): string;
{ AText with the Unicode spaces (no-break, en / em / thin, U+2000 -
  U+200A, U+202F, U+3000) turned into plain spaces. }
function EpubPlainSpaces(const AText: string): string;
{ Full archive path of AHref as written in document ABase (relative paths
  resolved, '%20' decoded, any fragment dropped). }
function EpubResolvePath(const ABase, AHref: string): string;
{ True when word AWord (as the walker gives it, punctuation included) ends
  a sentence: its last character before closing quotes and brackets is
  '.', '!' or '?' - unless it is a common abbreviation ('Mr.', 'Dr.',
  'St.', ...) or an initial ('J.'), or (zip 803) a full stop with a
  lower-case word after it: "to I.F. to American" goes on, "for I.F. The
  next day" ends ('!' and '?' end before any word: "'Help!' he cried").
  A heuristic for stepping through a book; a paragraph's end ends a
  sentence too, which the caller knows. The rule of every reader:
  notes/sentence-ends.md.
  @param(AWord  The word.)
  @param(ANext  The word after it, '' when unknown: its opening quotes
    and brackets are passed over; lower case = a letter that is not its
    own upper case (a digit is not).) }
function EpubEndsSentence(const AWord: string; const ANext: string = ''): Boolean;
{ Narrows AFirst .. ALast (character indexes into AText, from 1, ALast
  included) to the word without the punctuation around it: quotes,
  brackets, commas, stops, dashes ('whales,' -> 'whales', 'calm' + dash ->
  'calm', a curly quote + 'Call' -> 'Call'). What a highlight covers, so
  a comma is not lit as if read. Left as given when the range is all
  punctuation. Punctuation inside the word stays ('it's', 'sperm-whale'). }
procedure EpubWordCore(const AText: string; var AFirst, ALast: Integer);

implementation

uses
  Math;

const
  { Names of TEpubWordRole. }
  ROLE_NAMES: array[TEpubWordRole] of string = ('body', 'heading', 'caption', 'note', 'table',
    'preformatted', 'nav');
  { Names of TEpubBlockKind. }
  KIND_NAMES: array[TEpubBlockKind] of string = ('paragraph', 'heading', 'list item', 'table cell',
    'preformatted', 'image', 'rule');
  { Elements that are blocks (start and end separate words and blocks). }
  BLOCK_ELEMENTS: array[0..30] of string = ('p', 'div', 'h1', 'h2', 'h3', 'h4', 'h5', 'h6', 'li',
    'ul', 'ol', 'dl', 'dt', 'dd', 'td', 'th', 'tr', 'table', 'pre', 'blockquote', 'section',
    'article', 'aside', 'figure', 'figcaption', 'caption', 'header', 'footer', 'main', 'nav',
    'center');
  { Elements whose content is never shown or read. }
  SKIP_ELEMENTS: array[0..8] of string = ('head', 'script', 'style', 'rt', 'rp', 'svg', 'math',
    'title', 'template');
  { Heading sizes (h1 .. h6), as a browser's defaults. }
  HEADING_SIZE: array[1..6] of Double = (2.0, 1.5, 1.17, 1.0, 0.83, 0.67);

function EpubWordRoleName(ARole: TEpubWordRole): string;
begin
  Result := ROLE_NAMES[ARole];
end;

function EpubBlockKindName(AKind: TEpubBlockKind): string;
begin
  Result := KIND_NAMES[AKind];
end;

{ True when AValue is one of AList. }
function InList(const AValue: string; const AList: array of string): Boolean;
var
  I: Integer;
begin
  for I := 0 to High(AList) do
    if AList[I] = AValue then
      Exit(True);
  Result := False;
end;

function EpubPlainSpaces(const AText: string): string;
{$ifdef FPC}
var
  I: Integer;
begin
  // FPC strings are UTF-8: the spaces are byte sequences
  Result := AText;
  I := 1;
  while I < Length(Result) do
  begin
    if (Result[I] = #$C2) and (Result[I + 1] = #$A0) then
    begin
      Result[I] := ' ';
      Delete(Result, I + 1, 1);
    end
    else if (I + 2 <= Length(Result)) and (Result[I] = #$E2) and (Result[I + 1] = #$80) and
      ((Ord(Result[I + 2]) in [$80..$8A]) or (Result[I + 2] = #$AF)) then
    begin
      Result[I] := ' ';
      Delete(Result, I + 1, 2);
    end
    else if (I + 2 <= Length(Result)) and (Result[I] = #$E3) and (Result[I + 1] = #$80) and
      (Result[I + 2] = #$80) then
    begin
      Result[I] := ' ';
      Delete(Result, I + 1, 2);
    end;
    Inc(I);
  end;
end;
{$else}
var
  I: Integer;
begin
  Result := AText;
  for I := 1 to Length(Result) do
    case Ord(Result[I]) of
      $A0, $2000..$200A, $202F, $3000:
        Result[I] := ' ';
    end;
end;
{$endif}

{ Length of the punctuation character at AText[AI] (ASCII punctuation,
  the U+2010 - U+205E punctuation block - dashes, curly quotes, ellipsis -
  and inverted marks / guillemets), 0 for anything else. ABack: AI is the
  LAST unit of the character (FPC's UTF-8: its last byte). }
function PunctuationAt(const AText: string; AI: Integer; ABack: Boolean): Integer;
var
  C: Integer;
begin
  Result := 0;
  C := Ord(AText[AI]);
  if C < $80 then
  begin
    if not CharInSet(AText[AI], ['A'..'Z', 'a'..'z', '0'..'9']) and (C > 32) then
      Result := 1;
    Exit;
  end;
  {$ifdef FPC}
  if ABack then
  begin
    if (AI >= 3) and (AText[AI - 2] = #$E2) and
      (((AText[AI - 1] = #$80) and (C >= $90)) or ((AText[AI - 1] = #$81) and (C <= $9E))) then
      Result := 3
    else if (AI >= 2) and (AText[AI - 1] = #$C2) and (C in [$A1, $AB, $B7, $BB, $BF]) then
      Result := 2;
  end
  else if (C = $E2) and (AI + 2 <= Length(AText)) and
    (((AText[AI + 1] = #$80) and (Ord(AText[AI + 2]) >= $90)) or
     ((AText[AI + 1] = #$81) and (Ord(AText[AI + 2]) <= $9E))) then
    Result := 3
  else if (C = $C2) and (AI + 1 <= Length(AText)) and (Ord(AText[AI + 1]) in [$A1, $AB, $B7, $BB, $BF]) then
    Result := 2;
  {$else}
  if ((C >= $2010) and (C <= $205E)) or (C = $A1) or (C = $AB) or (C = $B7) or (C = $BB) or (C = $BF) then
    Result := 1;
  {$endif}
end;

procedure EpubWordCore(const AText: string; var AFirst, ALast: Integer);
var
  F, L, N: Integer;
begin
  F := AFirst;
  L := ALast;
  if (F < 1) or (L > Length(AText)) then
    Exit;
  while F <= L do
  begin
    N := PunctuationAt(AText, F, False);
    if N = 0 then
      Break;
    Inc(F, N);
  end;
  if F > L then
    Exit;   // all punctuation
  while L > F do
  begin
    N := PunctuationAt(AText, L, True);
    if N = 0 then
      Break;
    Dec(L, N);
  end;
  AFirst := F;
  ALast := L;
end;

{ True when AWord, its opening quotes and brackets passed over, starts
  with a lower-case letter (one that is not its own upper case). }
function StartsLowerCase(const AWord: string): Boolean;
var
  I: Integer;
  {$ifdef FPC}
  N: Integer;
  U: UnicodeString;
  {$else}
  C: string;
  {$endif}
begin
  Result := False;
  I := 1;
  {$ifdef FPC}
  // UTF-8: U+2018 / U+201C (E2 80 98 / 9C), U+00AB (C2 AB)
  while I <= Length(AWord) do
    if CharInSet(AWord[I], ['"', '''', '(', '[', '*']) then
      Inc(I)
    else if (I + 2 <= Length(AWord)) and (AWord[I] = #$E2) and (AWord[I + 1] = #$80) and
      CharInSet(AWord[I + 2], [#$98, #$9C]) then
      Inc(I, 3)
    else if (I + 1 <= Length(AWord)) and (AWord[I] = #$C2) and (AWord[I + 1] = #$AB) then
      Inc(I, 2)
    else
      Break;
  if I > Length(AWord) then
    Exit;
  // the whole UTF-8 character
  N := 1;
  if Ord(AWord[I]) >= $F0 then
    N := 4
  else if Ord(AWord[I]) >= $E0 then
    N := 3
  else if Ord(AWord[I]) >= $C0 then
    N := 2;
  // beyond ASCII this needs a widestring manager and a UTF-8 locale
  // (cwstring on Linux); the reader itself is built with Delphi
  U := UTF8Decode(Copy(AWord, I, N));
  Result := (U <> '') and (WideLowerCase(U) = U) and (WideUpperCase(U) <> U);
  {$else}
  while (I <= Length(AWord)) and (CharInSet(AWord[I], ['"', '''', '(', '[', '*']) or
    (Ord(AWord[I]) = $2018) or (Ord(AWord[I]) = $201C) or (Ord(AWord[I]) = $AB)) do
    Inc(I);
  if I > Length(AWord) then
    Exit;
  C := Copy(AWord, I, 1);
  Result := (AnsiLowerCase(C) = C) and (AnsiUpperCase(C) <> C);
  {$endif}
end;

function EpubEndsSentence(const AWord: string; const ANext: string): Boolean;
const
  { Abbreviations that end with a full stop inside a sentence. }
  ABBREVIATIONS: array[0..13] of string = ('mr.', 'mrs.', 'ms.', 'dr.', 'st.', 'jr.', 'sr.', 'mt.',
    'vs.', 'prof.', 'rev.', 'capt.', 'col.', 'gen.');
var
  N, I: Integer;
  W: string;
  Stripped: Boolean;
begin
  Result := False;
  N := Length(AWord);
  // closing quotes and brackets after the stop: '."', '?)', a curly quote
  repeat
    Stripped := False;
    if (N > 0) and CharInSet(AWord[N], ['"', '''', ')', ']', '}', '*']) then
    begin
      Dec(N);
      Stripped := True;
    end;
    {$ifdef FPC}
    // UTF-8: U+2019 / U+201D (E2 80 99 / 9D), U+00BB (C2 BB)
    if (N >= 3) and (AWord[N - 2] = #$E2) and (AWord[N - 1] = #$80) and
      CharInSet(AWord[N], [#$99, #$9D]) then
    begin
      Dec(N, 3);
      Stripped := True;
    end
    else if (N >= 2) and (AWord[N - 1] = #$C2) and (AWord[N] = #$BB) then
    begin
      Dec(N, 2);
      Stripped := True;
    end;
    {$else}
    if (N > 0) and ((Ord(AWord[N]) = $2019) or (Ord(AWord[N]) = $201D) or (Ord(AWord[N]) = $BB)) then
    begin
      Dec(N);
      Stripped := True;
    end;
    {$endif}
  until not Stripped;
  if (N = 0) or not CharInSet(AWord[N], ['.', '!', '?']) then
    Exit;
  if AWord[N] = '.' then
  begin
    W := LowerCase(Copy(AWord, 1, N));
    // an opening quote before an abbreviation: '"Mr.', a curly one too
    // (zip 803: a curly quote before "Mr." ended a sentence)
    repeat
      Stripped := False;
      if (W <> '') and CharInSet(W[1], ['"', '''', '(', '[']) then
      begin
        Delete(W, 1, 1);
        Stripped := True;
      end;
      {$ifdef FPC}
      // UTF-8: U+2018 / U+201C (E2 80 98 / 9C), U+00AB (C2 AB)
      if (Length(W) >= 3) and (W[1] = #$E2) and (W[2] = #$80) and CharInSet(W[3], [#$98, #$9C]) then
      begin
        Delete(W, 1, 3);
        Stripped := True;
      end
      else if (Length(W) >= 2) and (W[1] = #$C2) and (W[2] = #$AB) then
      begin
        Delete(W, 1, 2);
        Stripped := True;
      end;
      {$else}
      if (W <> '') and ((Ord(W[1]) = $2018) or (Ord(W[1]) = $201C) or (Ord(W[1]) = $AB)) then
      begin
        Delete(W, 1, 1);
        Stripped := True;
      end;
      {$endif}
    until not Stripped;
    for I := 0 to High(ABBREVIATIONS) do
      if W = ABBREVIATIONS[I] then
        Exit;
    if (Length(W) = 2) and CharInSet(W[1], ['a'..'z']) then
      Exit;   // an initial: 'J.'
    // a lower-case word after it: 'I.F. to', 'etc. and', 'e.g. the'
    if StartsLowerCase(ANext) then
      Exit;
  end;
  Result := True;
end;

{ AText with %XX escapes decoded (as UTF-8 bytes). }
function PercentDecode(const AText: string): string;
var
  I, V, N: Integer;
  B: TBytes;
  U: TBytes;
begin
  if Pos('%', AText) = 0 then
    Exit(AText);
  U := EpubUtf8Bytes(AText);
  SetLength(B, Length(U));
  N := 0;
  I := 0;
  while I < Length(U) do
  begin
    if (U[I] = Ord('%')) and (I + 2 < Length(U)) and
      TryStrToInt('$' + Char(U[I + 1]) + Char(U[I + 2]), V) then
    begin
      B[N] := V;
      Inc(I, 3);
    end
    else
    begin
      B[N] := U[I];
      Inc(I);
    end;
    Inc(N);
  end;
  SetLength(B, N);
  Result := EpubBytesText(B);
end;

function EpubResolvePath(const ABase, AHref: string): string;
var
  H, Dir: string;
  P, I: Integer;
  Parts: TStringList;
begin
  H := AHref;
  P := Pos('#', H);
  if P > 0 then
    SetLength(H, P - 1);
  H := PercentDecode(H);
  if H = '' then
    Exit(ABase);
  if H[1] = '/' then
    Dir := ''
  else
  begin
    P := LastDelimiter('/', ABase);
    Dir := Copy(ABase, 1, P);
  end;
  Parts := TStringList.Create;
  try
    Parts.Delimiter := '/';
    Parts.StrictDelimiter := True;
    Parts.DelimitedText := Dir + H;
    I := 0;
    while I < Parts.Count do
    begin
      if (Parts[I] = '.') or ((Parts[I] = '') and (I < Parts.Count - 1)) then
        Parts.Delete(I)
      else if Parts[I] = '..' then
      begin
        Parts.Delete(I);
        if I > 0 then
        begin
          Parts.Delete(I - 1);
          Dec(I);
        end;
      end
      else
        Inc(I);
    end;
    Result := '';
    for I := 0 to Parts.Count - 1 do
    begin
      if I > 0 then
        Result := Result + '/';
      Result := Result + Parts[I];
    end;
  finally
    Parts.Free;
  end;
end;

type
  { The computed state while walking: what an element passes on. }
  TWalkState = record
    { Index of the innermost element with an id (into FIds), -1 = none. }
    IdIndex: Integer;
    { Role of the words. }
    Role: TEpubWordRole;
    { Inline styles. }
    Styles: TEpubRunStyles;
    { Font size factor. }
    Size: Double;
    { Link target. }
    Href: string;
    { Keep white space. }
    Pre: Boolean;
    { Alignment of blocks inside. }
    Align: TEpubTextAlign;
    { First-line indent of blocks inside, em. }
    TextIndent: Double;
    { Left margin, em (accumulated). }
    MarginLeft: Double;
    { List nesting depth. }
    ListDepth: Integer;
  end;

  { The walker (one per TEpubDocLayout.Create). }
  TWalker = class
    { The layout being built. }
    L: TEpubDocLayout;
    { The document's path. }
    DocPath: string;
    { Its style sheets (may be nil). }
    Sheet: TEpubStyleSheet;
    { Build blocks. }
    WithBlocks: Boolean;
    { The word being collected. }
    Buf: string;
    { Its id index, role and start offset in the block text. }
    BufId: Integer;
    { Its role. }
    BufRole: TEpubWordRole;
    { Its start in the open block's text. }
    BufStart: Integer;
    { A block is open (blocks mode). }
    Open: Boolean;
    { The open block's index. }
    Cur: Integer;
    { Properties for the next block opened. }
    NextKind: TEpubBlockKind;
    { Its level. }
    NextLevel: Integer;
    { Its id. }
    NextId: string;
    { The state of the block that will open next. }
    NextState: TWalkState;
    { Where the word being collected is (with sources). }
    BufSrc: TEpubWordSource;
    { The innermost block element being walked. }
    CurBlockEl: TEpubXmlNode;
    { Adds a word. }
    procedure FlushWord;
    { Opens a block for text in state AState when none is open. }
    procedure EnsureBlock(const AState: TWalkState);
    { Closes the open block (and the word in progress). }
    procedure CloseBlock;
    { Appends the text of text node ANode to the open block in state
      AState. }
    procedure AppendText(ANode: TEpubXmlNode; const AState: TWalkState);
    { Records that ALength characters ending the open block's text were
      added in state AState (a new run, or the last one grown). }
    procedure AddRun(ALength: Integer; const AState: TWalkState);
    { Drops trailing spaces of the open block's text and of its runs. }
    procedure TrimEnd;
    { Ends the line inside the open block (br). }
    procedure LineBreak(const AState: TWalkState);
    { Adds a picture / rule block. }
    procedure AddSpecial(AKind: TEpubBlockKind; const APath, AAlt, AId: string; const AState: TWalkState);
    { Walks AEl's children. }
    procedure Walk(AEl: TEpubXmlNode; const AState: TWalkState);
  end;

{ The role AEl gives its content, from markup only. }
function RoleOf(AEl: TEpubXmlNode; AInherited: TEpubWordRole): TEpubWordRole;
var
  L, T: string;
begin
  Result := AInherited;
  L := AEl.LocalName;
  // semantic markup (epub:type, ARIA role) and class names as a common
  // convention ('image_caption', 'footnote'): markup, never the words
  T := ' ' + LowerCase(AEl.Attr('epub:type') + ' ' + AEl.Attr('role') + ' ' + AEl.Attr('class')) + ' ';
  if (L = 'aside') or (Pos('footnote', T) > 0) or (Pos('endnote', T) > 0) or (Pos(' note ', T) > 0) or
    (Pos('rearnote', T) > 0) then
    Result := ewrNote
  else if Result = ewrNote then
    Exit
  else if (L = 'figcaption') or (L = 'caption') or (Pos('caption', T) > 0) then
    Result := ewrCaption
  else if Result = ewrCaption then
    Exit
  else if L = 'nav' then
    Result := ewrNav
  else if Result = ewrNav then
    Exit
  else if (L = 'td') or (L = 'th') then
    Result := ewrTable
  else if L = 'pre' then
    Result := ewrPreformatted
  else if (Length(L) = 2) and (L[1] = 'h') and CharInSet(L[2], ['1'..'6']) then
    Result := ewrHeading;
end;

procedure TWalker.FlushWord;
var
  N, W: Integer;
begin
  if Buf = '' then
    Exit;
  if L.FWordCount = Length(L.FWords) then
    SetLength(L.FWords, L.FWordCount * 2 + 256);
  W := L.FWordCount;
  L.FWords[W].Text := Buf;
  L.FWords[W].IdIndex := BufId;
  L.FWords[W].Role := BufRole;
  L.FWords[W].Block := -1;
  if L.FWithSources then
  begin
    if Length(L.FSources) < Length(L.FWords) then
      SetLength(L.FSources, Length(L.FWords));
    L.FSources[W] := BufSrc;
  end;
  Inc(L.FWordCount);
  if WithBlocks and Open then
  begin
    L.FWords[W].Block := Cur;
    N := Length(L.FBlocks[Cur].Words);
    SetLength(L.FBlocks[Cur].Words, N + 1);
    L.FBlocks[Cur].Words[N].Word := W;
    L.FBlocks[Cur].Words[N].Start := BufStart;
    L.FBlocks[Cur].Words[N].Length := Length(L.FBlocks[Cur].Text) - BufStart;
  end;
  Buf := '';
end;

procedure TWalker.EnsureBlock(const AState: TWalkState);
var
  B: TEpubBlock;
begin
  if not WithBlocks or Open then
    Exit;
  B := Default(TEpubBlock);
  B.Kind := NextKind;
  B.Level := NextLevel;
  B.Role := NextState.Role;
  B.Align := NextState.Align;
  if B.Align = etaInherit then
    B.Align := etaStart;
  B.TextIndent := NextState.TextIndent;
  B.MarginLeft := NextState.MarginLeft;
  B.Id := NextId;
  NextId := '';
  if L.FBlockCount = Length(L.FBlocks) then
    SetLength(L.FBlocks, L.FBlockCount * 2 + 64);
  L.FBlocks[L.FBlockCount] := B;
  Cur := L.FBlockCount;
  Inc(L.FBlockCount);
  Open := True;
end;

procedure TWalker.CloseBlock;
begin
  FlushWord;
  if not Open then
    Exit;
  Open := False;
  // trailing white space (not of preformatted text)
  if L.FBlocks[Cur].Kind <> ebkPreformatted then
    TrimEnd;
  // a block with no text and no words is dropped (empty divs)
  if (L.FBlocks[Cur].Text = '') and (Length(L.FBlocks[Cur].Words) = 0) then
    Dec(L.FBlockCount);
end;

{ Length of the white space at AText[AI]: 1 for a space, tab, CR or LF,
  the length of a Unicode space (no-break, en / em / thin, U+2000 - U+200A,
  U+202F, U+3000; bytes with FPC, whose strings are UTF-8), 0 for anything
  else. The same spaces as EpubPlainSpaces. }
function SpaceAt(const AText: string; AI: Integer): Integer;
begin
  Result := 0;
  if CharInSet(AText[AI], [' ', #9, #10, #13]) then
    Exit(1);
  {$ifdef FPC}
  if (AI < Length(AText)) and (AText[AI] = #$C2) and (AText[AI + 1] = #$A0) then
    Result := 2
  else if (AI + 2 <= Length(AText)) and (AText[AI] = #$E2) and (AText[AI + 1] = #$80) and
    ((Ord(AText[AI + 2]) in [$80..$8A]) or (AText[AI + 2] = #$AF)) then
    Result := 3
  else if (AI + 2 <= Length(AText)) and (AText[AI] = #$E3) and (AText[AI + 1] = #$80) and
    (AText[AI + 2] = #$80) then
    Result := 3;
  {$else}
  case Ord(AText[AI]) of
    $A0, $2000..$200A, $202F, $3000:
      Result := 1;
  end;
  {$endif}
end;

{ Length of the dash at AText[AI] that books set between words without
  spaces: U+2012 - U+2015 (figure, en, em dash, horizontal bar; 3 bytes
  with FPC, whose strings are UTF-8), 0 for anything else. The same
  dashes as TWhisper's WhisperSplitText. }
function DashAt(const AText: string; AI: Integer): Integer;
begin
  Result := 0;
  {$ifdef FPC}
  if (AI + 2 <= Length(AText)) and (AText[AI] = #$E2) and (AText[AI + 1] = #$80) and
    (Ord(AText[AI + 2]) in [$92..$95]) then
    Result := 3;
  {$else}
  if (Ord(AText[AI]) >= $2012) and (Ord(AText[AI]) <= $2015) then
    Result := 1;
  {$endif}
end;

procedure TWalker.AppendText(ANode: TEpubXmlNode; const AState: TWalkState);
var
  K, Sp, Dash, DashEnd: Integer;
  Ch: Char;
  S: string;
  Added: string;
  DashEndsWord: Boolean;
begin
  S := ANode.Text;
  Added := '';
  DashEnd := 0;
  DashEndsWord := False;
  K := 1;
  while K <= Length(S) do
  begin
    Ch := S[K];
    // a dash between words ('calm' + em dash + 'frozen') ends the word it
    // follows: 'calm' + dash and 'frozen' are two words, each with its
    // own time in a media overlay. A dash that starts a word stays on it.
    if K > DashEnd then
    begin
      Dash := DashAt(S, K);
      if Dash > 0 then
      begin
        // (or a dash right after one that ended a word: a doubled dash
        // is a word of its own)
        DashEndsWord := (Buf <> '') or ((DashEnd = K - 1) and DashEndsWord);
        DashEnd := K + Dash - 1;
      end;
    end;
    Sp := SpaceAt(S, K);
    if Sp > 0 then
    begin
      Inc(K, Sp);
      if Sp > 1 then
        Ch := ' ';
      {$ifndef FPC}
      if not CharInSet(Ch, [#9, #10, #13]) then
        Ch := ' ';
      {$endif}
      FlushWord;
      if not WithBlocks then
        Continue;
      if AState.Pre then
      begin
        if Ch <> #13 then
        begin
          EnsureBlock(AState);
          Added := Added + Ch;
          L.FBlocks[Cur].Text := L.FBlocks[Cur].Text + Ch;
        end;
      end
      else if Open and (L.FBlocks[Cur].Text <> '') and
        not CharInSet(L.FBlocks[Cur].Text[Length(L.FBlocks[Cur].Text)], [' ', #10]) then
      begin
        Added := Added + ' ';
        L.FBlocks[Cur].Text := L.FBlocks[Cur].Text + ' ';
      end;
      Continue;
    end;
    if WithBlocks then
      EnsureBlock(AState);
    if Buf = '' then
    begin
      BufId := AState.IdIndex;
      BufRole := AState.Role;
      if WithBlocks then
        BufStart := Length(L.FBlocks[Cur].Text);
      if L.FWithSources then
      begin
        BufSrc.FirstNode := ANode;
        BufSrc.FirstStart := K;
        BufSrc.Block := CurBlockEl;
      end;
    end;
    if L.FWithSources then
    begin
      if BufSrc.FirstNode = ANode then
        BufSrc.FirstEnd := K;
      BufSrc.LastNode := ANode;
      BufSrc.LastEnd := K;
    end;
    Buf := Buf + Ch;
    if WithBlocks then
    begin
      Added := Added + Ch;
      L.FBlocks[Cur].Text := L.FBlocks[Cur].Text + Ch;
    end;
    if (K = DashEnd) and DashEndsWord then
      FlushWord;
    Inc(K);
  end;
  if WithBlocks and Open and (Added <> '') then
    AddRun(Length(Added), AState);
end;

procedure TWalker.AddRun(ALength: Integer; const AState: TWalkState);
var
  N, Last: Integer;
  R: TEpubRun;
begin
  N := Length(L.FBlocks[Cur].Text) - ALength;
  Last := High(L.FBlocks[Cur].Runs);
  if (Last >= 0) and (L.FBlocks[Cur].Runs[Last].Styles = AState.Styles) and
    SameValue(L.FBlocks[Cur].Runs[Last].Size, AState.Size) and (L.FBlocks[Cur].Runs[Last].Href = AState.Href) and
    (L.FBlocks[Cur].Runs[Last].Start + L.FBlocks[Cur].Runs[Last].Length = N) then
    Inc(L.FBlocks[Cur].Runs[Last].Length, ALength)
  else
  begin
    R := Default(TEpubRun);
    R.Start := N;
    R.Length := ALength;
    R.Styles := AState.Styles;
    R.Size := AState.Size;
    R.Href := AState.Href;
    SetLength(L.FBlocks[Cur].Runs, Last + 2);
    L.FBlocks[Cur].Runs[Last + 1] := R;
  end;
end;

procedure TWalker.TrimEnd;
var
  T: string;
  N, R: Integer;
begin
  T := L.FBlocks[Cur].Text;
  N := Length(T);
  while (N > 0) and (T[N] = ' ') do
    Dec(N);
  if N = Length(T) then
    Exit;
  L.FBlocks[Cur].Text := Copy(T, 1, N);
  while Length(L.FBlocks[Cur].Runs) > 0 do
  begin
    R := High(L.FBlocks[Cur].Runs);
    if L.FBlocks[Cur].Runs[R].Start >= N then
    begin
      SetLength(L.FBlocks[Cur].Runs, R);
      Continue;
    end;
    if L.FBlocks[Cur].Runs[R].Start + L.FBlocks[Cur].Runs[R].Length > N then
      L.FBlocks[Cur].Runs[R].Length := N - L.FBlocks[Cur].Runs[R].Start;
    Break;
  end;
end;

procedure TWalker.LineBreak(const AState: TWalkState);
begin
  FlushWord;
  if not WithBlocks or not Open then
    Exit;
  TrimEnd;
  L.FBlocks[Cur].Text := L.FBlocks[Cur].Text + #10;
  AddRun(1, AState);
end;

procedure TWalker.AddSpecial(AKind: TEpubBlockKind; const APath, AAlt, AId: string; const AState: TWalkState);
var
  SaveKind: TEpubBlockKind;
  SaveLevel: Integer;
  SaveId: string;
  SaveState: TWalkState;
begin
  if not WithBlocks then
    Exit;
  CloseBlock;
  SaveKind := NextKind;
  SaveLevel := NextLevel;
  SaveId := NextId;
  SaveState := NextState;
  NextKind := AKind;
  NextLevel := 0;
  NextId := AId;
  NextState := AState;
  if NextState.Align = etaInherit then
    NextState.Align := etaCenter;   // pictures and rules are centred
  EnsureBlock(NextState);
  L.FBlocks[Cur].ImagePath := APath;
  L.FBlocks[Cur].ImageAlt := AAlt;
  Open := False;   // kept although it has no text
  NextKind := SaveKind;
  NextLevel := SaveLevel;
  NextId := SaveId;
  NextState := SaveState;
end;

procedure TWalker.Walk(AEl: TEpubXmlNode; const AState: TWalkState);
var
  I, Id, WStart, WLast, Lvl: Integer;
  C: TEpubXmlNode;
  Loc, IdText: string;
  IsBlock: Boolean;
  St: TWalkState;
  Css: TEpubStyle;
  SaveKind: TEpubBlockKind;
  SaveLevel: Integer;
  SaveState: TWalkState;
  SaveBlockEl: TEpubXmlNode;
begin
  for I := 0 to AEl.ChildCount - 1 do
  begin
    C := AEl.Children[I];
    if C.Kind = xnText then
    begin
      AppendText(C, AState);
      Continue;
    end;
    Loc := C.LocalName;
    if InList(Loc, SKIP_ELEMENTS) or C.HasAttr('hidden') then
      Continue;
    // computed style: element defaults, then the style sheets
    St := AState;
    if Sheet <> nil then
      Css := Sheet.StyleOf(Loc, C.Attr('class'), C.Attr('id'), C.Attr('style'))
    else
      Css := EpubStyleOfAttr(C.Attr('style'));
    if Css.Display = edNone then
      Continue;
    IsBlock := InList(Loc, BLOCK_ELEMENTS) or (Loc = 'br') or (Loc = 'hr') or (Loc = 'img') or (Loc = 'image');
    if Css.Display = edBlock then
      IsBlock := True
    else if (Css.Display = edInline) and (Loc <> 'br') and (Loc <> 'img') and (Loc <> 'image') then
      IsBlock := False;
    if (Loc = 'em') or (Loc = 'i') or (Loc = 'cite') or (Loc = 'var') or (Loc = 'dfn') then
      Include(St.Styles, ersItalic)
    else if (Loc = 'strong') or (Loc = 'b') or (Loc = 'th') then
      Include(St.Styles, ersBold)
    else if (Loc = 'u') or (Loc = 'ins') then
      Include(St.Styles, ersUnderline)
    else if (Loc = 's') or (Loc = 'del') or (Loc = 'strike') then
      Include(St.Styles, ersStrike)
    else if (Loc = 'code') or (Loc = 'tt') or (Loc = 'kbd') or (Loc = 'samp') then
      Include(St.Styles, ersMono)
    else if Loc = 'sup' then
    begin
      Include(St.Styles, ersSuper);
      St.Size := St.Size * 0.83;
    end
    else if Loc = 'sub' then
    begin
      Include(St.Styles, ersSub);
      St.Size := St.Size * 0.83;
    end
    else if Loc = 'small' then
      St.Size := St.Size * 0.85
    else if Loc = 'big' then
      St.Size := St.Size * 1.2
    else if Loc = 'pre' then
    begin
      St.Pre := True;
      Include(St.Styles, ersMono);
    end
    else if Loc = 'center' then
      St.Align := etaCenter
    else if Loc = 'blockquote' then
      St.MarginLeft := St.MarginLeft + 2
    else if (Loc = 'ul') or (Loc = 'ol') then
    begin
      Inc(St.ListDepth);
      St.MarginLeft := St.MarginLeft + 1.5;
    end
    else if (Loc = 'a') and (C.Attr('href') <> '') then
    begin
      Include(St.Styles, ersLink);
      St.Href := C.Attr('href');
    end;
    if (Length(Loc) = 2) and (Loc[1] = 'h') and CharInSet(Loc[2], ['1'..'6']) then
    begin
      Include(St.Styles, ersBold);
      St.Size := St.Size * HEADING_SIZE[Ord(Loc[2]) - Ord('0')];
    end;
    // the book's CSS on top
    case Css.Italic of
      efOn: Include(St.Styles, ersItalic);
      efOff: Exclude(St.Styles, ersItalic);
    end;
    case Css.Bold of
      efOn: Include(St.Styles, ersBold);
      efOff: Exclude(St.Styles, ersBold);
    end;
    case Css.SmallCaps of
      efOn: Include(St.Styles, ersSmallCaps);
      efOff: Exclude(St.Styles, ersSmallCaps);
    end;
    case Css.Underline of
      efOn: Include(St.Styles, ersUnderline);
      efOff: Exclude(St.Styles, ersUnderline);
    end;
    case Css.Strike of
      efOn: Include(St.Styles, ersStrike);
      efOff: Exclude(St.Styles, ersStrike);
    end;
    if Css.Mono = efOn then
      Include(St.Styles, ersMono);
    case Css.Pre of
      efOn: St.Pre := True;
      efOff: St.Pre := False;
    end;
    if Css.Shift > 0 then
      Include(St.Styles, ersSuper)
    else if Css.Shift < 0 then
      Include(St.Styles, ersSub);
    if Css.Align <> etaInherit then
      St.Align := Css.Align;
    if not IsNan(Css.TextIndent) then
      St.TextIndent := Css.TextIndent;
    if not IsNan(Css.MarginLeft) then
      St.MarginLeft := AState.MarginLeft + Css.MarginLeft;
    if not IsNan(Css.SizeFactor) then
      St.Size := AState.Size * Css.SizeFactor;
    St.Role := RoleOf(C, AState.Role);
    // id
    Id := AState.IdIndex;
    IdText := C.Attr('id');
    WStart := L.FWordCount;   // a word pending in Buf gets this index too
    if IdText <> '' then
    begin
      if L.FIdCount = Length(L.FIds) then
        SetLength(L.FIds, L.FIdCount * 2 + 64);
      Id := L.FIdCount;
      Inc(L.FIdCount);
      L.FIds[Id].Id := IdText;
      L.FIds[Id].FirstWord := -1;
      L.FIds[Id].LastWord := -1;
      L.FIds[Id].Block := -1;
    end;
    St.IdIndex := Id;
    // pictures, rules, line breaks
    if (Loc = 'img') or (Loc = 'image') then
    begin
      FlushWord;
      if Loc = 'img' then
        AddSpecial(ebkImage, EpubResolvePath(DocPath, C.Attr('src')), C.Attr('alt'), IdText, St)
      else
        AddSpecial(ebkImage, EpubResolvePath(DocPath, C.Attr('href')), '', IdText, St);
      if (IdText <> '') and WithBlocks then
        L.FIds[Id].Block := L.FBlockCount - 1;
      Continue;
    end;
    if Loc = 'hr' then
    begin
      AddSpecial(ebkRule, '', '', IdText, St);
      Continue;
    end;
    if Loc = 'br' then
    begin
      LineBreak(St);
      Continue;
    end;
    // a block element: close what is open, describe the next block
    SaveKind := NextKind;
    SaveLevel := NextLevel;
    SaveState := NextState;
    if IsBlock then
    begin
      CloseBlock;
      NextKind := ebkParagraph;
      NextLevel := 0;
      if (Length(Loc) = 2) and (Loc[1] = 'h') and CharInSet(Loc[2], ['1'..'6']) then
      begin
        NextKind := ebkHeading;
        NextLevel := Ord(Loc[2]) - Ord('0');
      end
      else if Loc = 'li' then
      begin
        NextKind := ebkListItem;
        Lvl := St.ListDepth;
        if Lvl < 1 then
          Lvl := 1;
        NextLevel := Lvl;
      end
      else if (Loc = 'td') or (Loc = 'th') then
        NextKind := ebkTableCell
      else if St.Pre then
        NextKind := ebkPreformatted;
      NextState := St;
      if IdText <> '' then
        NextId := IdText;
    end;
    if (IdText <> '') and WithBlocks then
      L.FIds[Id].Block := L.FBlockCount;   // the next block (or the open one)
    if (IdText <> '') and WithBlocks and Open then
      L.FIds[Id].Block := Cur;
    SaveBlockEl := CurBlockEl;
    if IsBlock then
      CurBlockEl := C;
    Walk(C, St);
    CurBlockEl := SaveBlockEl;
    if IdText <> '' then
    begin
      // every word that touches the element, nested ids included
      if Buf <> '' then
        WLast := L.FWordCount
      else
        WLast := L.FWordCount - 1;
      if WLast >= WStart then
      begin
        L.FIds[Id].FirstWord := WStart;
        L.FIds[Id].LastWord := WLast;
      end;
    end;
    if IsBlock then
    begin
      CloseBlock;
      NextKind := SaveKind;
      NextLevel := SaveLevel;
      NextState := SaveState;
    end;
  end;
end;

{ TEpubDocLayout }

constructor TEpubDocLayout.Create(ABody: TEpubXmlNode; const ADocPath: string; AStyles: TEpubStyleSheet;
  AWithBlocks: Boolean; AWithSources: Boolean);
var
  W: TWalker;
  S: TWalkState;
  Css: TEpubStyle;
begin
  inherited Create;
  FWithSources := AWithSources;
  W := TWalker.Create;
  try
    W.L := Self;
    W.DocPath := ADocPath;
    W.Sheet := AStyles;
    W.WithBlocks := AWithBlocks;
    W.BufId := -1;
    W.CurBlockEl := ABody;
    S := Default(TWalkState);
    S.IdIndex := -1;
    S.Role := ewrBody;
    S.Size := 1;
    S.Align := etaInherit;
    // the body's own style (a book may centre or indent everything)
    if AStyles <> nil then
    begin
      Css := AStyles.StyleOf(ABody.LocalName, ABody.Attr('class'), ABody.Attr('id'), ABody.Attr('style'));
      if Css.Align <> etaInherit then
        S.Align := Css.Align;
      if not IsNan(Css.TextIndent) then
        S.TextIndent := Css.TextIndent;
      if Css.Italic = efOn then
        Include(S.Styles, ersItalic);
    end;
    W.NextKind := ebkParagraph;
    W.NextState := S;
    W.Walk(ABody, S);
    W.CloseBlock;
  finally
    W.Free;
  end;
  SetLength(FWords, FWordCount);
  SetLength(FBlocks, FBlockCount);
  SetLength(FIds, FIdCount);
  if FWithSources then
    SetLength(FSources, FWordCount);
end;

function TEpubDocLayout.GetWords: TEpubLayoutWordArray;
begin
  Result := FWords;
end;

function TEpubDocLayout.GetBlocks: TEpubBlockArray;
begin
  Result := FBlocks;
end;

{ Layout cache I/O: one number, text, ... }
procedure LWriteInt(AStream: TStream; AValue: Integer);
begin
  AStream.WriteBuffer(AValue, SizeOf(AValue));
end;

procedure LWriteDouble(AStream: TStream; AValue: Double);
begin
  AStream.WriteBuffer(AValue, SizeOf(AValue));
end;

procedure LWriteText(AStream: TStream; const AText: string);
var
  B: TBytes;
begin
  B := EpubUtf8Bytes(AText);
  LWriteInt(AStream, Length(B));
  if Length(B) > 0 then
    AStream.WriteBuffer(B[0], Length(B));
end;

function LReadInt(AStream: TStream): Integer;
begin
  AStream.ReadBuffer(Result, SizeOf(Result));
end;

function LReadDouble(AStream: TStream): Double;
begin
  AStream.ReadBuffer(Result, SizeOf(Result));
end;

{ A count (not negative, not absurd: a damaged cache is refused). }
function LReadCount(AStream: TStream): Integer;
begin
  Result := LReadInt(AStream);
  if (Result < 0) or (Result > 50000000) then
    raise EEpubError.Create('not a saved layout (a count of ' + IntToStr(Result) + ')');
end;

function LReadText(AStream: TStream): string;
var
  B: TBytes;
  N: Integer;
begin
  N := LReadCount(AStream);
  if N = 0 then
    Exit('');
  SetLength(B, N);
  AStream.ReadBuffer(B[0], N);
  Result := EpubBytesText(B);
end;

{ An enumeration's ordinal, AMax at most. }
function LReadOrd(AStream: TStream; AMax: Integer): Integer;
begin
  Result := LReadInt(AStream);
  if (Result < 0) or (Result > AMax) then
    raise EEpubError.Create('not a saved layout (a kind of ' + IntToStr(Result) + ')');
end;

procedure TEpubDocLayout.SaveToStream(AStream: TStream);
var
  I, K, Mask: Integer;
  St: TEpubRunStyle;
begin
  LWriteInt(AStream, FWordCount);
  for I := 0 to FWordCount - 1 do
  begin
    LWriteText(AStream, FWords[I].Text);
    LWriteInt(AStream, FWords[I].IdIndex);
    LWriteInt(AStream, Ord(FWords[I].Role));
    LWriteInt(AStream, FWords[I].Block);
  end;
  LWriteInt(AStream, FIdCount);
  for I := 0 to FIdCount - 1 do
  begin
    LWriteText(AStream, FIds[I].Id);
    LWriteInt(AStream, FIds[I].FirstWord);
    LWriteInt(AStream, FIds[I].LastWord);
    LWriteInt(AStream, FIds[I].Block);
  end;
  LWriteInt(AStream, FBlockCount);
  for I := 0 to FBlockCount - 1 do
  begin
    LWriteInt(AStream, Ord(FBlocks[I].Kind));
    LWriteInt(AStream, FBlocks[I].Level);
    LWriteInt(AStream, Ord(FBlocks[I].Role));
    LWriteInt(AStream, Ord(FBlocks[I].Align));
    LWriteDouble(AStream, FBlocks[I].TextIndent);
    LWriteDouble(AStream, FBlocks[I].MarginLeft);
    LWriteText(AStream, FBlocks[I].Text);
    LWriteInt(AStream, Length(FBlocks[I].Runs));
    for K := 0 to High(FBlocks[I].Runs) do
    begin
      LWriteInt(AStream, FBlocks[I].Runs[K].Start);
      LWriteInt(AStream, FBlocks[I].Runs[K].Length);
      // the styles as a mask (a set's size is the compiler's)
      Mask := 0;
      for St := Low(TEpubRunStyle) to High(TEpubRunStyle) do
        if St in FBlocks[I].Runs[K].Styles then
          Mask := Mask or (1 shl Ord(St));
      LWriteInt(AStream, Mask);
      LWriteDouble(AStream, FBlocks[I].Runs[K].Size);
      LWriteText(AStream, FBlocks[I].Runs[K].Href);
    end;
    LWriteInt(AStream, Length(FBlocks[I].Words));
    for K := 0 to High(FBlocks[I].Words) do
    begin
      LWriteInt(AStream, FBlocks[I].Words[K].Word);
      LWriteInt(AStream, FBlocks[I].Words[K].Start);
      LWriteInt(AStream, FBlocks[I].Words[K].Length);
    end;
    LWriteText(AStream, FBlocks[I].ImagePath);
    LWriteText(AStream, FBlocks[I].ImageAlt);
    LWriteText(AStream, FBlocks[I].Id);
  end;
end;

constructor TEpubDocLayout.CreateFromStream(AStream: TStream);
var
  I, K, N, Mask: Integer;
  St: TEpubRunStyle;
  Styles: TEpubRunStyles;
begin
  inherited Create;
  FWordCount := LReadCount(AStream);
  SetLength(FWords, FWordCount);
  for I := 0 to FWordCount - 1 do
  begin
    FWords[I].Text := LReadText(AStream);
    FWords[I].IdIndex := LReadInt(AStream);
    FWords[I].Role := TEpubWordRole(LReadOrd(AStream, Ord(High(TEpubWordRole))));
    FWords[I].Block := LReadInt(AStream);
  end;
  FIdCount := LReadCount(AStream);
  SetLength(FIds, FIdCount);
  for I := 0 to FIdCount - 1 do
  begin
    FIds[I].Id := LReadText(AStream);
    FIds[I].FirstWord := LReadInt(AStream);
    FIds[I].LastWord := LReadInt(AStream);
    FIds[I].Block := LReadInt(AStream);
  end;
  FBlockCount := LReadCount(AStream);
  SetLength(FBlocks, FBlockCount);
  for I := 0 to FBlockCount - 1 do
  begin
    FBlocks[I].Kind := TEpubBlockKind(LReadOrd(AStream, Ord(High(TEpubBlockKind))));
    FBlocks[I].Level := LReadInt(AStream);
    FBlocks[I].Role := TEpubWordRole(LReadOrd(AStream, Ord(High(TEpubWordRole))));
    FBlocks[I].Align := TEpubTextAlign(LReadOrd(AStream, Ord(High(TEpubTextAlign))));
    FBlocks[I].TextIndent := LReadDouble(AStream);
    FBlocks[I].MarginLeft := LReadDouble(AStream);
    FBlocks[I].Text := LReadText(AStream);
    N := LReadCount(AStream);
    SetLength(FBlocks[I].Runs, N);
    for K := 0 to N - 1 do
    begin
      FBlocks[I].Runs[K].Start := LReadInt(AStream);
      FBlocks[I].Runs[K].Length := LReadInt(AStream);
      Mask := LReadInt(AStream);
      Styles := [];
      for St := Low(TEpubRunStyle) to High(TEpubRunStyle) do
        if Mask and (1 shl Ord(St)) <> 0 then
          Include(Styles, St);
      FBlocks[I].Runs[K].Styles := Styles;
      FBlocks[I].Runs[K].Size := LReadDouble(AStream);
      FBlocks[I].Runs[K].Href := LReadText(AStream);
    end;
    N := LReadCount(AStream);
    SetLength(FBlocks[I].Words, N);
    for K := 0 to N - 1 do
    begin
      FBlocks[I].Words[K].Word := LReadInt(AStream);
      FBlocks[I].Words[K].Start := LReadInt(AStream);
      FBlocks[I].Words[K].Length := LReadInt(AStream);
    end;
    FBlocks[I].ImagePath := LReadText(AStream);
    FBlocks[I].ImageAlt := LReadText(AStream);
    FBlocks[I].Id := LReadText(AStream);
  end;
end;

function TEpubDocLayout.IndexOfId(const AId: string): Integer;
var
  I: Integer;
begin
  for I := 0 to High(FIds) do
    if FIds[I].Id = AId then
      Exit(I);
  Result := -1;
end;

end.
