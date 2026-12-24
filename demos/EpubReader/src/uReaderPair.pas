{ @abstract(The reader's own part of pairing with a library by the code the
  library shows, and of forgetting a pairing: the plain routines.)

  Zip 821 (PicoPanel's notes/handoff-epubunum.md 12 - 14, 2026-12-19; the
  owner 17:38: "I removed everything on link so I could only pair with
  panel" - "Should be able to pair"). Until 821 the Delphi reader could
  only be ASKED to pair (Link-protocol 6: the code shown here, typed on
  BookManager) or pair through the link site (6b); with nothing paired it
  opened the link site's box and nothing else, so a house with a PicoPanel
  alone could not pair at all. Now it ASKS, as the webOS and Vega readers
  do (Link-protocol 6a): the library shows a 6-digit code - a PicoPanel on
  its screen, BookManager in its window, a server in its admin program -
  and the code is set on the reader with nothing but a D-pad, as a TV's
  remote may have nothing else. Zip 821 had a row of the menu for each
  digit; zip 822 (the owner 2026-12-20 13:55, the Shield's box showing four
  of its eight rows: "the pair layout is bad - it would work horizontally
  and the up/down/left/right keys could enter the code") has the six
  digits ACROSS, a cell each: left / right the cell, up / down its number.

  What is here knows nothing of the window, the menu or the network: the
  digits of a code being set, where their cells are in an area (the same
  sum for drawing them and for a finger on them), the names of two
  libraries that are called
  the same, and the settings' lines of a pairing (linkTokens token=id,
  linkNames id=name, linkHosts id=host:port, siteTokens a token a line) as
  one is added or forgotten. uMain has the box and the calls. }
unit uReaderPair;

interface

uses
  System.SysUtils, System.Classes, System.Types;

const
  { The digits of a pairing code (uLink's NewPairCode; PicoPanel's the
    same). }
  PAIR_DIGITS = 6;
  { The code's cells, in units (a unit: the menu's font size, less when the
    area is narrow): a cell's width. }
  PAIR_CELL_WIDE = 2.2;
  { A cell's height. }
  PAIR_CELL_HIGH = 2.4;
  { The room between two cells. }
  PAIR_CELL_GAP = 0.45;
  { The room between the third cell and the fourth: a code is shown as
    two threes ("047 112"). }
  PAIR_CELL_MIDDLE = 1.1;
  { The band over the cells and the one under them: the marks that say up
    and down change the number. }
  PAIR_CELL_BAND = 0.9;

type
  { Where a pairing begun on the reader stands. }
  TPairStage = (
    { None is under way. }
    rpsNone,
    { In an account: the link site's ticket is tried first. }
    rpsTicket,
    { The library is asked to show its code (POST /pair). }
    rpsAsking,
    { It shows one: its digits are set here. }
    rpsCode,
    { The code is sent (POST /pair/confirm). }
    rpsSending,
    { It did not work: the box says why, and Try again. }
    rpsFailed);

  { The digits of a code being set, the first on the left. }
  TPairDigits = array [0 .. PAIR_DIGITS - 1] of Integer;

{ Every digit 0 again.
  @param(ADigits  the digits) }
procedure PairDigitsClear(out ADigits: TPairDigits);

{ A digit a step on or back, 9 and 0 next to each other.
  @param(ADigit  the digit, 0 - 9)
  @param(ADelta  the steps (below 0: back))
  @returns(the digit then) }
function PairDigitStep(ADigit, ADelta: Integer): Integer;

{ The cell left / right go to from ACursor: the first and the last are
  ends, not neighbours.
  @param(ACursor  the cell, 0 the first)
  @param(ADelta  the steps (below 0: left))
  @returns(the cell then, 0 .. PAIR_DIGITS - 1) }
function PairCursorStep(ACursor, ADelta: Integer): Integer;

{ How high the area of the code's cells is: a cell and the two bands.
  @param(AFont  the menu's font size)
  @returns(the height) }
function PairCellsHeight(AFont: Single): Single;

{ The unit the cells are drawn in: the font size - less when the six of
  them would not fit across the area.
  @param(AArea  the area)
  @param(AFont  the menu's font size)
  @returns(the unit) }
function PairCellUnit(const AArea: TRectF; AFont: Single): Single;

{ Where cell AIndex is in the area: the six centred across it, in the
  middle of its height, the fourth a little further from the third.
  @param(AIndex  the cell, 0 the first)
  @param(AArea  the area)
  @param(AFont  the menu's font size)
  @returns(its rectangle) }
function PairCellRect(AIndex: Integer; const AArea: TRectF; AFont: Single): TRectF;

{ The cell under a point of the area - a finger, a mouse: a cell is its
  rectangle, the bands over and under it and half the room on each side.
  @param(X  the point)
  @param(Y  the point)
  @param(AArea  the area)
  @param(AFont  the menu's font size)
  @param(AUpper  the point is in the cell's upper half (its number up))
  @returns(the cell, -1 = none) }
function PairCellAt(X, Y: Single; const AArea: TRectF; AFont: Single; out AUpper: Boolean): Integer;

{ The code the digits make ('047112').
  @param(ADigits  the digits)
  @returns(PAIR_DIGITS characters) }
function PairCodeOf(const ADigits: TPairDigits): string;

{ Whether a library's refusal of a code says only that the code was wrong
  (its code is still good: the digits are set again) - not that there is
  none to try any more.
  @param(AWhy  the library's words ("wrong code"; "wrong code five times:
    ask again"; "no code is offered now: ask again" ...))
  @returns(@true for a wrong code and nothing else) }
function PairWrongCode(const AWhy: string): Boolean;

{ The end of an id, to tell two libraries of one name by ('f204' - what a
  PicoPanel's own name ends in).
  @param(AId  the id)
  @returns(its last four characters, lower case) }
function PairIdEnd(const AId: string): string;

{ The names to show for libraries: one whose name another has too gets the
  end of its id after it ("Presto (f204)"), every other is left as it is.
  @param(AIds  their ids)
  @param(ANames  their names, as AIds)
  @returns(the names to show, as AIds) }
function PairRowNames(const AIds, ANames: TArray<string>): TArray<string>;

{ A pairing kept: the line token=id added to the tokens. An older pairing
  with the same library goes (the last one is the one the library keeps),
  out of the link site's tokens too.
  @param(AToken  the token)
  @param(AId  the library's id)
  @param(ATokens  linkTokens, token=id a line)
  @param(ASiteTokens  siteTokens, a token a line) }
procedure PairTokenAdd(const AToken, AId: string; var ATokens, ASiteTokens: string);

{ A pairing forgotten: every line of the library AId out of the settings'
  four texts.
  @param(AId  the library's id)
  @param(ATokens  linkTokens, token=id a line)
  @param(ANames  linkNames, id=name a line)
  @param(AHosts  linkHosts, id=host:port a line)
  @param(ASiteTokens  siteTokens, a token a line)
  @returns(how many pairings with it went) }
function PairLinesForget(const AId: string; var ATokens, ANames, AHosts, ASiteTokens: string): Integer;

{ A pairing the library ended (zip 828, PicoPanel's handoff 18): only its
  tokens out - the library's own and the link site's - its name and where
  it was reached are kept, for it is heard and pairs again from its row.
  @param(AId  the library's id)
  @param(ATokens  linkTokens, token=id a line)
  @param(ASiteTokens  siteTokens, a token a line)
  @returns(the pairings taken out) }
function PairTokensForget(const AId: string; var ATokens, ASiteTokens: string): Integer;

implementation

procedure PairDigitsClear(out ADigits: TPairDigits);
var
  I: Integer;
begin
  for I := 0 to PAIR_DIGITS - 1 do
    ADigits[I] := 0;
end;

function PairDigitStep(ADigit, ADelta: Integer): Integer;
begin
  Result := ((ADigit + ADelta) mod 10 + 10) mod 10;
end;

function PairCursorStep(ACursor, ADelta: Integer): Integer;
begin
  Result := ACursor + ADelta;
  if Result < 0 then
    Result := 0;
  if Result > PAIR_DIGITS - 1 then
    Result := PAIR_DIGITS - 1;
end;

{ The cells' whole width, in units. }
function CellsWide: Single;
begin
  Result := PAIR_DIGITS * PAIR_CELL_WIDE + (PAIR_DIGITS - 2) * PAIR_CELL_GAP + PAIR_CELL_MIDDLE;
end;

function PairCellsHeight(AFont: Single): Single;
begin
  Result := AFont * (PAIR_CELL_HIGH + 2 * PAIR_CELL_BAND);
end;

function PairCellUnit(const AArea: TRectF; AFont: Single): Single;
begin
  Result := AFont;
  if (AArea.Width > 0) and (Result * CellsWide > AArea.Width) then
    Result := AArea.Width / CellsWide;
  // (the height too: an area lower than was asked for)
  if (AArea.Height > 0) and (Result * (PAIR_CELL_HIGH + 2 * PAIR_CELL_BAND) > AArea.Height) then
    Result := AArea.Height / (PAIR_CELL_HIGH + 2 * PAIR_CELL_BAND);
end;

function PairCellRect(AIndex: Integer; const AArea: TRectF; AFont: Single): TRectF;
var
  U, X, Y: Single;
begin
  U := PairCellUnit(AArea, AFont);
  X := AArea.Left + (AArea.Width - U * CellsWide) / 2 + AIndex * U * (PAIR_CELL_WIDE + PAIR_CELL_GAP);
  // the second three: the middle's room in place of a gap
  if AIndex >= PAIR_DIGITS div 2 then
    X := X + U * (PAIR_CELL_MIDDLE - PAIR_CELL_GAP);
  Y := AArea.Top + (AArea.Height - U * PAIR_CELL_HIGH) / 2;
  Result.Left := X;
  Result.Top := Y;
  Result.Right := X + U * PAIR_CELL_WIDE;
  Result.Bottom := Y + U * PAIR_CELL_HIGH;
end;

function PairCellAt(X, Y: Single; const AArea: TRectF; AFont: Single; out AUpper: Boolean): Integer;
var
  I: Integer;
  U, Side: Single;
  R: TRectF;
begin
  Result := -1;
  AUpper := False;
  U := PairCellUnit(AArea, AFont);
  Side := U * PAIR_CELL_GAP / 2;
  for I := 0 to PAIR_DIGITS - 1 do
  begin
    R := PairCellRect(I, AArea, AFont);
    if (X >= R.Left - Side) and (X < R.Right + Side) and (Y >= R.Top - U * PAIR_CELL_BAND) and
      (Y <= R.Bottom + U * PAIR_CELL_BAND) then
    begin
      AUpper := Y < (R.Top + R.Bottom) / 2;
      Exit(I);
    end;
  end;
end;

function PairCodeOf(const ADigits: TPairDigits): string;
var
  I: Integer;
begin
  Result := '';
  for I := 0 to PAIR_DIGITS - 1 do
    Result := Result + IntToStr(((ADigits[I] mod 10) + 10) mod 10);
end;

function PairWrongCode(const AWhy: string): Boolean;
begin
  Result := SameText(Trim(AWhy), 'wrong code');
end;

function PairIdEnd(const AId: string): string;
var
  S: string;
begin
  S := LowerCase(Trim(AId));
  if Length(S) > 4 then
    Result := Copy(S, Length(S) - 3, 4)
  else
    Result := S;
end;

function PairRowNames(const AIds, ANames: TArray<string>): TArray<string>;
var
  I, J: Integer;
  Twice: Boolean;
begin
  SetLength(Result, Length(ANames));
  for I := 0 to Length(ANames) - 1 do
  begin
    Twice := False;
    for J := 0 to Length(ANames) - 1 do
      if (J <> I) and SameText(ANames[J], ANames[I]) then
        Twice := True;
    if Twice and (I < Length(AIds)) and (AIds[I] <> '') then
      Result[I] := Format('%s (%s)', [ANames[I], PairIdEnd(AIds[I])])
    else
      Result[I] := ANames[I];
  end;
end;

{ The tokens of the library AId taken out of ATokens (token=id a line).
  @param(AGone  the tokens taken out are added to it)
  @returns(how many went) }
function DropTokensOf(const AId: string; var ATokens: string; AGone: TStrings): Integer;
var
  Lines: TStringList;
  I: Integer;
  Key: string;
begin
  Result := 0;
  Key := LowerCase(Trim(AId));
  if (Key = '') or (ATokens = '') then
    Exit;
  Lines := TStringList.Create;
  try
    Lines.Text := ATokens;
    for I := Lines.Count - 1 downto 0 do
      if (Lines.Names[I] <> '') and (LowerCase(Trim(Lines.ValueFromIndex[I])) = Key) then
      begin
        AGone.Add(Lines.Names[I]);
        Lines.Delete(I);
        Inc(Result);
      end;
    if Result > 0 then
    begin
      if Lines.Count = 0 then
        ATokens := ''
      else
        ATokens := Lines.Text;
    end;
  finally
    Lines.Free;
  end;
end;

{ The tokens AGone taken out of ASiteTokens (a token a line). }
procedure DropSiteTokens(AGone: TStrings; var ASiteTokens: string);
var
  Lines: TStringList;
  I: Integer;
  Changed: Boolean;
begin
  if (AGone.Count = 0) or (ASiteTokens = '') then
    Exit;
  Changed := False;
  Lines := TStringList.Create;
  try
    Lines.Text := ASiteTokens;
    for I := Lines.Count - 1 downto 0 do
      if AGone.IndexOf(Trim(Lines[I])) >= 0 then
      begin
        Lines.Delete(I);
        Changed := True;
      end;
    if Changed then
    begin
      if Lines.Count = 0 then
        ASiteTokens := ''
      else
        ASiteTokens := Lines.Text;
    end;
  finally
    Lines.Free;
  end;
end;

{ The line AId=... taken out of AText (id=value a line). }
procedure DropLineOf(const AId: string; var AText: string);
var
  Lines: TStringList;
  I: Integer;
  Key: string;
  Changed: Boolean;
begin
  Key := LowerCase(Trim(AId));
  if (Key = '') or (AText = '') then
    Exit;
  Changed := False;
  Lines := TStringList.Create;
  try
    Lines.Text := AText;
    for I := Lines.Count - 1 downto 0 do
      if LowerCase(Trim(Lines.Names[I])) = Key then
      begin
        Lines.Delete(I);
        Changed := True;
      end;
    if Changed then
    begin
      if Lines.Count = 0 then
        AText := ''
      else
        AText := Lines.Text;
    end;
  finally
    Lines.Free;
  end;
end;

procedure PairTokenAdd(const AToken, AId: string; var ATokens, ASiteTokens: string);
var
  Lines, Gone: TStringList;
begin
  if (AToken = '') or (Trim(AId) = '') then
    Exit;
  Gone := TStringList.Create;
  Lines := TStringList.Create;
  try
    DropTokensOf(AId, ATokens, Gone);
    DropSiteTokens(Gone, ASiteTokens);
    Lines.Text := ATokens;
    Lines.Add(AToken + '=' + LowerCase(Trim(AId)));
    ATokens := Lines.Text;
  finally
    Lines.Free;
    Gone.Free;
  end;
end;

function PairLinesForget(const AId: string; var ATokens, ANames, AHosts, ASiteTokens: string): Integer;
var
  Gone: TStringList;
begin
  Gone := TStringList.Create;
  try
    Result := DropTokensOf(AId, ATokens, Gone);
    DropSiteTokens(Gone, ASiteTokens);
    DropLineOf(AId, ANames);
    DropLineOf(AId, AHosts);
  finally
    Gone.Free;
  end;
end;

function PairTokensForget(const AId: string; var ATokens, ASiteTokens: string): Integer;
var
  Gone: TStringList;
begin
  Gone := TStringList.Create;
  try
    Result := DropTokensOf(AId, ATokens, Gone);
    DropSiteTokens(Gone, ASiteTokens);
  finally
    Gone.Free;
  end;
end;

end.
