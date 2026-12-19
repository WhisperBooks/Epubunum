(* @abstract(An audiobook's screen: its cover, what is being read, and the
  player's buttons.)

  The owner, 2026-12-19 13:35: "These will, obviously, not have any words
  to print on the screen but displaying the cover, chapter etc on screen
  along with Play/Pause/Fwd/Rew makes sense. Fwd/Rew can do 10s jumps with
  >> and << handling chapter jumps. At least we'll try it this way to
  start." (notes/ui-audio-only.md.)

  It only shows and asks: what it shows is given to it (ShowBook,
  ShowPlace), what is pressed goes to OnAction and OnSeek. A window wider
  than it is high has the cover on the left and the words and buttons on
  the right; a higher one has the cover on top. Every size goes by the
  window's, so a TV across the room and a phone are laid out by the same
  rules.

  Built in code (no .fmx); over the page, as the library is. *)
unit uAudioScreen;

interface

uses
  System.SysUtils, System.Classes, System.Types, System.UITypes, System.Math,
  FMX.Types, FMX.Controls, FMX.Objects, FMX.Graphics;

type
  { What a button asks for: the chapter before, 10 s back, play or pause,
    10 s on, the next chapter. }
  TAudioAction = (aaChapterBack, aaBack, aaPlay, aaOn, aaChapterOn);

  { A button was pressed.
    @param(AAction  which) }
  TAudioActionEvent = procedure(Sender: TObject; AAction: TAudioAction) of object;

  { A place in the chapter was pressed on its bar.
    @param(AShare  how far along it, 0 - 1) }
  TAudioSeekEvent = procedure(Sender: TObject; AShare: Single) of object;

  { What the screen shows of the place. }
  TAudioPlace = record
    { The chapter's name. }
    Chapter: string;
    { Its number, from 1. }
    Number: Integer;
    { How many there are. }
    Count: Integer;
    { The place in it, seconds. }
    InChapter: Double;
    { Its length, seconds. }
    ChapterLength: Double;
    { The place in the book, seconds. }
    InBook: Double;
    { The book's length, seconds. }
    BookLength: Double;
    { It plays. }
    Playing: Boolean;
    { What went wrong ('' = nothing). }
    Note: string;
  end;

  { The screen. }
  TAudioScreen = class(TRectangle)
  private
    { The cover. }
    FCover: TImage;
    { The book's name, its author, its reader. }
    FTitle, FAuthor, FNarrator: TText;
    { The chapter's name and "Chapter 3 of 24". }
    FChapter, FNumber: TText;
    { The chapter's bar: its track, pressed to go there, and how far. }
    FTrack, FFill: TRectangle;
    { The place in the chapter, and what is left of it. }
    FPast, FLeft: TText;
    { The place in the whole book. }
    FWhole: TText;
    { What went wrong. }
    FNote: TText;
    { The buttons. }
    FButtons: array[TAudioAction] of TRectangle;
    { Their pictures (none on the two 10 s ones). }
    FShapes: array[TAudioAction] of TPath;
    { The two 10 s buttons' words. }
    FWords: array[TAudioAction] of TText;
    { How far the chapter's bar is filled, 0 - 1. }
    FShare: Single;
    { The play button shows Pause. }
    FPlaying: Boolean;
    { Backing field of @link(OnAction). }
    FOnAction: TAudioActionEvent;
    { Backing field of @link(OnSeek). }
    FOnSeek: TAudioSeekEvent;
    { A line of text in this screen. }
    function NewText(ASizeLines: Boolean): TText;
    { AText said by ALine, at once only when it changed. }
    procedure Say(ALine: TText; const AText: string);
    { Puts everything where it goes. }
    procedure Arrange;
    { The bar filled to FShare. }
    procedure FillBar;
    { A button's click. }
    procedure ButtonClick(Sender: TObject);
    { A press on the bar. }
    procedure TrackDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Single);
  protected
    { Laid out again. }
    procedure Resize; override;
  public
    { Makes it, hidden. }
    constructor Create(AOwner: TComponent); override;
    { The theme's colours.
      @param(ABack  the page's)
      @param(AText  its words')
      @param(AAccent  what stands out: the bar, the play button) }
    procedure SetColours(ABack, AText, AAccent: TAlphaColor);
    { The book.
      @param(ATitle  its name)
      @param(AAuthor  who wrote it ('' = not known))
      @param(ANarrator  who reads it ('' = not known))
      @param(ACoverFile  its cover's picture; none there: an empty place) }
    procedure ShowBook(const ATitle, AAuthor, ANarrator, ACoverFile: string);
    { The place in it - as often as wanted: only what changed is drawn. }
    procedure ShowPlace(const APlace: TAudioPlace);
    { A button was pressed. }
    property OnAction: TAudioActionEvent read FOnAction write FOnAction;
    { A place on the chapter's bar was pressed. }
    property OnSeek: TAudioSeekEvent read FOnSeek write FOnSeek;
  end;

implementation

uses
  uAudioBook;

const
  { The buttons' pictures, each in a box of its own proportions. }
  SHAPE_PLAY = 'M 0,0 L 0,20 L 17,10 Z';
  { ... }
  SHAPE_PAUSE = 'M 0,0 L 6,0 L 6,20 L 0,20 Z M 11,0 L 17,0 L 17,20 L 11,20 Z';
  { ... }
  SHAPE_CHAPTER_ON = 'M 0,0 L 0,20 L 12,10 Z M 12,0 L 12,20 L 24,10 Z';
  { ... }
  SHAPE_CHAPTER_BACK = 'M 24,0 L 24,20 L 12,10 Z M 12,0 L 12,20 L 0,10 Z';

constructor TAudioScreen.Create(AOwner: TComponent);
var
  A: TAudioAction;
begin
  inherited Create(AOwner);
  Visible := False;
  // nothing under it is touched through it
  HitTest := True;
  Stroke.Kind := TBrushKind.None;
  FCover := TImage.Create(Self);
  FCover.Parent := Self;
  FCover.WrapMode := TImageWrapMode.Fit;
  FCover.HitTest := False;
  FTitle := NewText(True);
  FTitle.TextSettings.Font.Style := [TFontStyle.fsBold];
  FAuthor := NewText(False);
  FNarrator := NewText(False);
  FChapter := NewText(True);
  FNumber := NewText(False);
  FPast := NewText(False);
  FLeft := NewText(False);
  FLeft.TextSettings.HorzAlign := TTextAlign.Trailing;
  FWhole := NewText(False);
  FWhole.TextSettings.HorzAlign := TTextAlign.Center;
  FNote := NewText(True);
  FNote.TextSettings.HorzAlign := TTextAlign.Center;
  FTrack := TRectangle.Create(Self);
  FTrack.Parent := Self;
  FTrack.Stroke.Kind := TBrushKind.None;
  FTrack.OnMouseDown := TrackDown;
  FTrack.Cursor := crHandPoint;
  FFill := TRectangle.Create(Self);
  FFill.Parent := FTrack;
  FFill.Stroke.Kind := TBrushKind.None;
  FFill.HitTest := False;
  for A := Low(TAudioAction) to High(TAudioAction) do
  begin
    FButtons[A] := TRectangle.Create(Self);
    FButtons[A].Parent := Self;
    FButtons[A].Stroke.Kind := TBrushKind.None;
    FButtons[A].Cursor := crHandPoint;
    FButtons[A].Tag := Ord(A);
    FButtons[A].OnClick := ButtonClick;
    if A in [aaBack, aaOn] then
    begin
      FWords[A] := NewText(False);
      FWords[A].Parent := FButtons[A];
      FWords[A].Align := TAlignLayout.Client;
      FWords[A].TextSettings.HorzAlign := TTextAlign.Center;
      FWords[A].TextSettings.Font.Style := [TFontStyle.fsBold];
    end
    else
    begin
      FShapes[A] := TPath.Create(Self);
      FShapes[A].Parent := FButtons[A];
      FShapes[A].Stroke.Kind := TBrushKind.None;
      FShapes[A].HitTest := False;
      FShapes[A].WrapMode := TPathWrapMode.Fit;
    end;
  end;
  FWords[aaBack].Text := '-10 s';
  FWords[aaOn].Text := '+10 s';
  FShapes[aaChapterBack].Data.Data := SHAPE_CHAPTER_BACK;
  FShapes[aaChapterOn].Data.Data := SHAPE_CHAPTER_ON;
  FShapes[aaPlay].Data.Data := SHAPE_PLAY;
end;

function TAudioScreen.NewText(ASizeLines: Boolean): TText;
begin
  Result := TText.Create(Self);
  Result.Parent := Self;
  Result.HitTest := False;
  Result.WordWrap := ASizeLines;
  Result.TextSettings.Trimming := TTextTrimming.Word;
  Result.TextSettings.HorzAlign := TTextAlign.Leading;
  Result.TextSettings.VertAlign := TTextAlign.Center;
end;

procedure TAudioScreen.Say(ALine: TText; const AText: string);
begin
  if ALine.Text <> AText then
    ALine.Text := AText;
end;

procedure TAudioScreen.SetColours(ABack, AText, AAccent: TAlphaColor);
var
  A: TAudioAction;
  Pale, Faint: TAlphaColor;
begin
  // the words' colour, weaker: the lesser lines, the buttons' ground
  Pale := (AText and $00FFFFFF) or $B0000000;
  Faint := (AText and $00FFFFFF) or $24000000;
  Fill.Color := ABack;
  FTitle.TextSettings.FontColor := AText;
  FAuthor.TextSettings.FontColor := AText;
  FNarrator.TextSettings.FontColor := Pale;
  FChapter.TextSettings.FontColor := AText;
  FNumber.TextSettings.FontColor := Pale;
  FPast.TextSettings.FontColor := Pale;
  FLeft.TextSettings.FontColor := Pale;
  FWhole.TextSettings.FontColor := Pale;
  FNote.TextSettings.FontColor := AText;
  FTrack.Fill.Color := Faint;
  FFill.Fill.Color := AAccent;
  for A := Low(TAudioAction) to High(TAudioAction) do
  begin
    FButtons[A].Fill.Color := Faint;
    if FShapes[A] <> nil then
      FShapes[A].Fill.Color := AText;
    if FWords[A] <> nil then
      FWords[A].TextSettings.FontColor := AText;
  end;
end;

procedure TAudioScreen.ShowBook(const ATitle, AAuthor, ANarrator, ACoverFile: string);
begin
  Say(FTitle, ATitle);
  Say(FAuthor, AAuthor);
  if ANarrator <> '' then
    Say(FNarrator, 'Read by ' + ANarrator)
  else
    Say(FNarrator, '');
  FCover.Bitmap.SetSize(0, 0);
  if (ACoverFile <> '') and FileExists(ACoverFile) then
    try
      FCover.Bitmap.LoadFromFile(ACoverFile);
    except
      // a damaged picture: none
      FCover.Bitmap.SetSize(0, 0);
    end;
  Arrange;
end;

procedure TAudioScreen.ShowPlace(const APlace: TAudioPlace);
var
  Share: Single;
begin
  Say(FChapter, APlace.Chapter);
  if APlace.Count > 1 then
    Say(FNumber, Format('Chapter %d of %d', [APlace.Number, APlace.Count]))
  else
    Say(FNumber, '');
  Say(FPast, AudioTimeText(APlace.InChapter));
  if APlace.ChapterLength > 0 then
    Say(FLeft, '-' + AudioTimeText(APlace.ChapterLength - APlace.InChapter))
  else
    Say(FLeft, '');
  if APlace.BookLength > 0 then
    Say(FWhole, Format('%s of %s  (%d %%)', [AudioTimeText(APlace.InBook), AudioTimeText(APlace.BookLength),
      Min(100, Trunc(APlace.InBook * 100 / APlace.BookLength))]))
  else
    Say(FWhole, AudioTimeText(APlace.InBook));
  Say(FNote, APlace.Note);
  Share := 0;
  if APlace.ChapterLength > 0 then
    Share := EnsureRange(APlace.InChapter / APlace.ChapterLength, 0, 1);
  // a part of a pixel is not drawn
  if Abs(Share - FShare) * FTrack.Width >= 0.5 then
  begin
    FShare := Share;
    FillBar;
  end;
  if APlace.Playing <> FPlaying then
  begin
    FPlaying := APlace.Playing;
    if FPlaying then
      FShapes[aaPlay].Data.Data := SHAPE_PAUSE
    else
      FShapes[aaPlay].Data.Data := SHAPE_PLAY;
  end;
  // no other chapter to go to
  if APlace.Number < APlace.Count then
    FButtons[aaChapterOn].Opacity := 1
  else
    FButtons[aaChapterOn].Opacity := 0.35;
end;

procedure TAudioScreen.FillBar;
begin
  FFill.SetBounds(0, 0, FTrack.Width * FShare, FTrack.Height);
end;

procedure TAudioScreen.Resize;
begin
  inherited;
  Arrange;
end;

procedure TAudioScreen.Arrange;
var
  U, M, X, Y, W, CoverW, CoverH, Side, Gap, Row, Total, Right: Single;
  A: TAudioAction;

  { ALine over the column, AHeight high, its letters ASize; below it the
    next. }
  procedure Put(ALine: TText; ASize, AHeight: Single);
  begin
    ALine.TextSettings.Font.Size := ASize;
    ALine.SetBounds(X, Y, W, AHeight);
    Y := Y + AHeight;
  end;

begin
  // (called by the constructor's first sizes, before anything is there)
  if (FButtons[High(TAudioAction)] = nil) or (FShapes[aaChapterOn] = nil) or (Width < 40) or (Height < 40) then
    Exit;
  // the letters' size: the window's, within reason
  U := EnsureRange(Min(Width, Height * 1.4) / 42, 11, 40);
  M := U * 1.6;
  // title, author, reader, gap, chapter, number, bar, times, buttons,
  // whole, note
  Total := U * (3.4 + 1.7 + 1.5 + 1 + 3 + 1.6 + 0.6 + 0.7 + 1.8 + 1 + 5 + 1 + 1.6 + 4);
  if Width > Height * 1.1 then
  begin
    CoverH := Height - 2 * M;
    CoverW := Min(Width * 0.42, CoverH);
    FCover.SetBounds(M, M, CoverW, CoverH);
    X := 2 * M + CoverW;
    W := Width - X - M;
    Y := Max(M * 0.5, (Height - Total) / 2);
  end
  else
  begin
    CoverH := Max(0, Min(Height * 0.45, Height - Total - 2 * M));
    FCover.SetBounds(M, M, Width - 2 * M, CoverH);
    X := M;
    W := Width - 2 * M;
    Y := 1.5 * M + CoverH;
  end;
  Put(FTitle, U * 1.45, U * 3.4);
  Put(FAuthor, U * 1.1, U * 1.7);
  Put(FNarrator, U, U * 1.5);
  Y := Y + U;
  Put(FChapter, U * 1.2, U * 3);
  Put(FNumber, U, U * 1.6);
  Y := Y + U * 0.6;
  FTrack.SetBounds(X, Y, W, U * 0.7);
  FTrack.XRadius := U * 0.35;
  FTrack.YRadius := U * 0.35;
  FFill.XRadius := U * 0.35;
  FFill.YRadius := U * 0.35;
  FillBar;
  Y := Y + U * 0.7;
  FPast.TextSettings.Font.Size := U;
  FPast.SetBounds(X, Y, W / 2, U * 1.8);
  FLeft.TextSettings.Font.Size := U;
  FLeft.SetBounds(X + W / 2, Y, W / 2, U * 1.8);
  Y := Y + U * 2.8;
  // five in a row, the middle one the biggest
  Side := Min(U * 4, W / 6.2);
  Gap := Min(U, (W - Side * 5.25) / 4);
  Row := Side * 1.25;
  M := X + (W - Side * 5.25 - Gap * 4) / 2;
  for A := Low(TAudioAction) to High(TAudioAction) do
  begin
    CoverW := Side;
    if A = aaPlay then
      CoverW := Row;
    FButtons[A].SetBounds(M, Y + (Row - CoverW) / 2, CoverW, CoverW);
    FButtons[A].XRadius := CoverW / 2;
    FButtons[A].YRadius := CoverW / 2;
    // (a triangle's middle is left of its box's: a little to the right)
    Right := 0;
    if A = aaPlay then
      Right := CoverW * 0.02;
    if FShapes[A] <> nil then
      FShapes[A].SetBounds(CoverW * 0.28 + Right, CoverW * 0.3, CoverW * 0.44, CoverW * 0.4);
    if FWords[A] <> nil then
      FWords[A].TextSettings.Font.Size := CoverW * 0.26;
    M := M + CoverW + Gap;
  end;
  Y := Y + Row + U;
  Put(FWhole, U, U * 1.6);
  // (three lines: why a sound did not come names its server)
  Put(FNote, U, U * 4);
end;

procedure TAudioScreen.ButtonClick(Sender: TObject);
begin
  if Assigned(FOnAction) then
    FOnAction(Self, TAudioAction((Sender as TRectangle).Tag));
end;

procedure TAudioScreen.TrackDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Single);
begin
  if Assigned(FOnSeek) and (FTrack.Width > 0) then
    FOnSeek(Self, EnsureRange(X / FTrack.Width, 0, 1));
end;

end.
