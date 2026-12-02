{ @abstract(The desktop reader's Differences window: where the text and the
  narration of a book disagree, as EpubBuilder found them.)

  Owner, 2026-12-01: "main desktop readers can have a pop-up extra form
  with a grid showing chapter, location + length (words/h:m:s) of extra
  content. Double clicking on one of these jumps reader to position of
  content. This is just to get an idea of functionality and will become a
  proper UI item later." The window knows nothing of books: the reader
  gives it the rows (TDiffRow) and what to do when one is double-clicked
  (OnJump, with the row's Target). Two lists, as the book keeps them: the
  narration not in the text (the rarer and more interesting one, shown
  first when there is any) and the text not read. }
unit uDifferences;

interface

uses
  System.SysUtils, System.Types, System.Classes, System.UITypes,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Grid, FMX.Grid.Style, FMX.StdCtrls, FMX.ListBox,
  FMX.Layouts, FMX.Controls.Presentation, FMX.ScrollBox;

type
  { Which list a row is on. }
  TDiffRowKind = (
    { Narration the text has no words for. }
    drkAudio,
    { Text the narration leaves out. }
    drkText);

  { One row of the window. }
  TDiffRow = record
    { Its list. }
    Kind: TDiffRowKind;
    { The chapter it is in ('' when not known). }
    Chapter: string;
    { Where: the share of the book and the time in its audio file. }
    Location: string;
    { How much: words, and for narration its length. }
    Size: string;
    { What was heard (narration), or the text's first words. }
    Words: string;
    { Given back to OnJump (the reader's index of the place). }
    Target: Integer;
  end;

  { The rows, in the book's order. }
  TDiffRows = TArray<TDiffRow>;

  { The window: a choice of list, a grid, a note. Made in code (no .fmx). }
  TDifferencesForm = class(TForm)
  private
    { Every row given. }
    FRows: TDiffRows;
    { The rows shown, by their index in FRows. }
    FShown: TArray<Integer>;
    { Narration not in the text / text not read. }
    FList: TComboBox;
    { The rows. }
    FGrid: TStringGrid;
    { Says what to do. }
    FNote: TLabel;
    { Called with a row's Target when it is double-clicked. }
    FOnJump: TProc<Integer>;
    { The grid from FRows and the list chosen. }
    procedure Fill;
    { Another list chosen. }
    procedure ListChange(Sender: TObject);
    { A row double-clicked: OnJump. }
    procedure GridCellDblClick(const Column: TColumn; const Row: Integer);
    { A column of the grid, AWidth px wide. }
    function AddColumn(const AHeader: string; AWidth: Single): TStringColumn;
  public
    { The window for ABookTitle with ARows; AOnJump takes a row's Target.
      Not shown: call Show. }
    constructor CreateFor(AOwner: TComponent; const ABookTitle: string; const ARows: TDiffRows;
      const AOnJump: TProc<Integer>);
  end;

implementation

const
  { The lists' names in the choice (with their counts). }
  LIST_NAMES: array[TDiffRowKind] of string = ('Narration not in the text', 'Text not read');

constructor TDifferencesForm.CreateFor(AOwner: TComponent; const ABookTitle: string; const ARows: TDiffRows;
  const AOnJump: TProc<Integer>);
var
  Bar: TLayout;
  K: TDiffRowKind;
  Counts: array[TDiffRowKind] of Integer;
  R: TDiffRow;
begin
  inherited CreateNew(AOwner);
  FRows := ARows;
  FOnJump := AOnJump;
  Caption := 'Differences - ' + ABookTitle;
  Width := 1000;
  Height := 520;
  Position := TFormPosition.OwnerFormCenter;

  Bar := TLayout.Create(Self);
  Bar.Parent := Self;
  Bar.Align := TAlignLayout.Top;
  Bar.Height := 40;
  Bar.Margins.Rect := RectF(8, 8, 8, 0);
  FList := TComboBox.Create(Self);
  FList.Parent := Bar;
  FList.Align := TAlignLayout.Left;
  FList.Width := 320;
  for K := Low(TDiffRowKind) to High(TDiffRowKind) do
    Counts[K] := 0;
  for R in FRows do
    Inc(Counts[R.Kind]);
  for K := Low(TDiffRowKind) to High(TDiffRowKind) do
    FList.Items.Add(Format('%s (%d)', [LIST_NAMES[K], Counts[K]]));
  FList.Items.Add(Format('Both (%d)', [Length(FRows)]));

  FNote := TLabel.Create(Self);
  FNote.Parent := Self;
  FNote.Align := TAlignLayout.Bottom;
  FNote.Height := 40;
  FNote.Margins.Rect := RectF(8, 4, 8, 8);
  FNote.WordWrap := True;
  FNote.Text := 'Double-click a row to go there: narration not in the text - the end of the text read before ' +
    'it; text not read - its first word. "Heard" is the recogniser''s words, not printed text.';

  FGrid := TStringGrid.Create(Self);
  FGrid.Parent := Self;
  FGrid.Align := TAlignLayout.Client;
  FGrid.Margins.Rect := RectF(8, 8, 8, 0);
  FGrid.ReadOnly := True;
  FGrid.Options := FGrid.Options + [TGridOption.RowSelect] - [TGridOption.Editing];
  FGrid.OnCellDblClick := GridCellDblClick;
  // set widths: the words take what is left
  AddColumn('List', 150);
  AddColumn('Chapter', 200);
  AddColumn('Location', 210);
  AddColumn('Length', 130);
  AddColumn('Words', 280);

  // the narration not in the text first when there is any (the rarer and
  // more interesting list - owner)
  if Counts[drkAudio] > 0 then
    FList.ItemIndex := Ord(drkAudio)
  else if Counts[drkText] > 0 then
    FList.ItemIndex := Ord(drkText)
  else
    FList.ItemIndex := 2;
  FList.OnChange := ListChange;
  Fill;
end;

function TDifferencesForm.AddColumn(const AHeader: string; AWidth: Single): TStringColumn;
begin
  Result := TStringColumn.Create(FGrid);
  Result.Header := AHeader;
  Result.Width := AWidth;
  FGrid.AddObject(Result);
end;

procedure TDifferencesForm.Fill;
var
  I, N: Integer;
  Both: Boolean;
  R: TDiffRow;
begin
  FShown := nil;
  Both := FList.ItemIndex = 2;
  for I := 0 to High(FRows) do
    if Both or (Ord(FRows[I].Kind) = FList.ItemIndex) then
      FShown := FShown + [I];
  FGrid.BeginUpdate;
  try
    FGrid.RowCount := Length(FShown);
    for N := 0 to High(FShown) do
    begin
      R := FRows[FShown[N]];
      FGrid.Cells[0, N] := LIST_NAMES[R.Kind];
      FGrid.Cells[1, N] := R.Chapter;
      FGrid.Cells[2, N] := R.Location;
      FGrid.Cells[3, N] := R.Size;
      FGrid.Cells[4, N] := R.Words;
    end;
  finally
    FGrid.EndUpdate;
  end;
end;

procedure TDifferencesForm.ListChange(Sender: TObject);
begin
  Fill;
end;

procedure TDifferencesForm.GridCellDblClick(const Column: TColumn; const Row: Integer);
var
  P: TProc<Integer>;
  Target: Integer;
begin
  if (Row < 0) or (Row > High(FShown)) then
    Exit;
  Target := FRows[FShown[Row]].Target;
  P := FOnJump;
  if Assigned(P) then
    P(Target);
end;

end.
