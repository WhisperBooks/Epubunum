(* @abstract(A progress frame over a window - a title, a bar and its count
  from 0 to 100 %.)

  A progress frame over a window, for whatever takes long enough to look
  like the program has died (owner, 2026-11-27 13:14: "When something may
  take some time there should be some kind of progress bar on-screen
  indicating what was going on ... a child frame with a count from 0 -
  100 at which point the media is ready and it vanishes. Title the frame
  with whatever is going on - e.g. Opening Book"). Zip 388.

  The window is dimmed under it and takes no taps while it shows. It has
  a title (what is going on), a line for what it is about (a book's
  title), a line for the step under way, a bar and its count, 0 - 100 %.

  The count comes from the caller's steps (Step: never backwards). Where
  a step is long and says nothing until it ends (a thread reading a
  book), Creep moves the count on by itself towards the step's end, ever
  more slowly, so the bar is seen to move - it gets there only when the
  step does (Step). The count shows 100 only at Finish, which takes the
  frame away.

  Built in code (no .fmx): a TRectangle over the whole window (Align
  Contents), the frame centred in it.
*)

unit uProgressFrame;

interface

uses
  System.SysUtils, System.Classes, System.Types, System.UITypes, System.Math,
  FMX.Types, FMX.Controls, FMX.Objects, FMX.StdCtrls, FMX.Graphics;

type
  { The progress frame: Start, Step / Creep, Finish. Its parent is the
    window (or the control it is over). }
  TProgressFrame = class(TRectangle)
  private
    { The frame itself (centred). }
    FPanel: TRectangle;
    { What is going on ("Opening book"). }
    FTitle: TLabel;
    { What it is about (the book's title). }
    FDetail: TLabel;
    { The step under way. }
    FStage: TLabel;
    { The count, "37 %". }
    FCount: TLabel;
    { The bar's track. }
    FTrack: TRectangle;
    { The bar. }
    FBar: TRectangle;
    { The count, 0 - 100. }
    FPercent: Single;
    { Where Creep is going (no further than this). }
    FGoal: Single;
    { Creep's pace: seconds to go about two thirds of the way left. }
    FPace: Single;
    { When the timer last moved the count (ms). }
    FLastTick: UInt64;
    { Creep's timer. }
    FTimer: TTimer;
    { Shown (Start to Finish). }
    FActive: Boolean;
    { The Cancel button (ShowCancel; hidden at Start - zip 514). }
    FCancelBox: TRectangle;
    { Its words. }
    FCancelText: TLabel;
    { A line beside it (what the other keys do). }
    FHint: TLabel;
    { Told when Cancel is pressed. }
    FOnCancel: TNotifyEvent;
    { Creep's step. }
    procedure TimerTick(Sender: TObject);
    { The bar and the count from FPercent. }
    procedure ShowPercent;
    { The frame and its parts placed for the window's size. }
    procedure Place;
    { A label of the frame.
      @param(ASize  its text size)
      @param(ABold  bold)
      @returns(the label) }
    function MakeLabel(ASize: Single; ABold: Boolean): TLabel;
    { The Cancel button tapped or clicked. }
    procedure CancelClick(Sender: TObject);
  protected
    { The window's size changed: the frame placed again. }
    procedure Resize; override;
  public
    { Made hidden; its parent is set by the caller.
      @param(AOwner  the owner) }
    constructor Create(AOwner: TComponent); override;
    { Shown at 0 %, over everything.
      @param(ATitle  what is going on ("Opening book"))
      @param(ADetail  what it is about (a book's title; '' = none)) }
    procedure Start(const ATitle, ADetail: string);
    { A step reached: the count at least APercent (never back), the step
      under way said; Creep stops there.
      @param(APercent  0 - 99)
      @param(AStage  the step now under way ('' = as it was)) }
    procedure Step(APercent: Single; const AStage: string);
    { The count moves on by itself towards AGoal (never reaching it) -
      for a long step that says nothing until it ends.
      @param(AGoal  where the step ends, 0 - 99)
      @param(APace  seconds to go about two thirds of the way) }
    procedure Creep(AGoal, APace: Single);
    { 100 %, and gone. }
    procedure Finish;
    { Its colours (the reader's theme).
      @param(ABack  the frame's)
      @param(AText  the text's)
      @param(ATrack  the bar's track)
      @param(ABar  the bar) }
    procedure SetColours(ABack, AText, ATrack, ABar: TAlphaColor);
    { A Cancel button under the bar, AHint beside it, until Finish (zip
      514, owner 2026-11-30 14:15: a download's dialog "could also have a
      Cancel button (and tidy up if pressed)"); a remote's OK is the
      caller's to pass on (Cancel).
      @param(AText  the button's words)
      @param(AHint  the line beside it ('' = none))
      @param(AOnCancel  told when it is pressed) }
    procedure ShowCancel(const AText, AHint: string; const AOnCancel: TNotifyEvent);
    { The Cancel button pressed (a key's; the frame stays until Finish). }
    procedure Cancel;
    { Shown: Start to Finish. }
    property Active: Boolean read FActive;
    { The count, 0 - 100. }
    property Percent: Single read FPercent;
  end;

implementation

const
  { The frame's widest (px). }
  FRAME_WIDTH = 480;
  { The frame's height (px). }
  FRAME_HEIGHT = 156;
  { Its inner margin (px). }
  FRAME_PAD = 20;
  { The box is at least this share of the window's width: the whole of
    it - its words and its bar - is made larger, its shape kept (zip
    604; the owner, of "Opening book" on a desktop: "way too small. Make
    it 60% screen width at least but keep its aspect ratio"). }
  FRAME_SHARE = 0.6;
  { ... and the box is this share of the window's width, made WIDER only
    - its words keep the size FRAME_SHARE gives them (zip 649; the owner
    on a Steam Deck: "The dialog is fine - size wise but the dialog should
    be wider - lets's make it 80%"). }
  FRAME_WIDE = 0.8;
  { Left free round the box. }
  FRAME_EDGE = 16;
  { The count's width (px). }
  COUNT_WIDTH = 64;
  { Creep's timer (ms). }
  CREEP_MS = 50;
  { The room the Cancel button adds under the bar (px; zip 514). }
  CANCEL_ROOM = 44;
  { The Cancel button's width (px). }
  CANCEL_WIDTH = 120;
  { ... and height. }
  CANCEL_HEIGHT = 36;

constructor TProgressFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Visible := False;
  // over the whole window, the window dimmed; taps stop here
  Align := TAlignLayout.Contents;
  Fill.Color := $70000000;
  Stroke.Kind := TBrushKind.None;
  HitTest := True;
  FPanel := TRectangle.Create(Self);
  FPanel.Parent := Self;
  FPanel.HitTest := False;
  FPanel.XRadius := 10;
  FPanel.YRadius := 10;
  FPanel.Stroke.Kind := TBrushKind.None;
  FTitle := MakeLabel(20, True);
  FDetail := MakeLabel(15, False);
  FStage := MakeLabel(13, False);
  FCount := MakeLabel(15, True);
  FCount.TextSettings.HorzAlign := TTextAlign.Trailing;
  FTrack := TRectangle.Create(Self);
  FTrack.Parent := FPanel;
  FTrack.HitTest := False;
  FTrack.Stroke.Kind := TBrushKind.None;
  FTrack.XRadius := 5;
  FTrack.YRadius := 5;
  FBar := TRectangle.Create(Self);
  FBar.Parent := FTrack;
  FBar.HitTest := False;
  FBar.Stroke.Kind := TBrushKind.None;
  FBar.XRadius := 5;
  FBar.YRadius := 5;
  FTimer := TTimer.Create(Self);
  FTimer.Enabled := False;
  FTimer.Interval := CREEP_MS;
  FTimer.OnTimer := TimerTick;
  FHint := MakeLabel(13, False);
  FHint.Visible := False;
  FCancelBox := TRectangle.Create(Self);
  FCancelBox.Parent := FPanel;
  FCancelBox.HitTest := True;
  FCancelBox.Cursor := crHandPoint;
  FCancelBox.Stroke.Kind := TBrushKind.None;
  FCancelBox.XRadius := 8;
  FCancelBox.YRadius := 8;
  FCancelBox.OnClick := CancelClick;
  FCancelBox.Visible := False;
  FCancelText := TLabel.Create(Self);
  FCancelText.Parent := FCancelBox;
  FCancelText.Align := TAlignLayout.Client;
  FCancelText.HitTest := False;
  FCancelText.StyledSettings := FCancelText.StyledSettings - [TStyledSetting.FontColor, TStyledSetting.Size,
    TStyledSetting.Style];
  FCancelText.TextSettings.Font.Size := 15;
  FCancelText.TextSettings.Font.Style := [TFontStyle.fsBold];
  FCancelText.TextSettings.HorzAlign := TTextAlign.Center;
  SetColours($FF23262E, $FFE8E8E8, $FF34405A, $FF62A0EA);
end;

function TProgressFrame.MakeLabel(ASize: Single; ABold: Boolean): TLabel;
begin
  Result := TLabel.Create(Self);
  Result.Parent := FPanel;
  Result.HitTest := False;
  Result.WordWrap := False;
  Result.StyledSettings := Result.StyledSettings - [TStyledSetting.FontColor, TStyledSetting.Size,
    TStyledSetting.Style];
  Result.TextSettings.Font.Size := ASize;
  if ABold then
    Result.TextSettings.Font.Style := [TFontStyle.fsBold];
  Result.TextSettings.Trimming := TTextTrimming.Character;
end;

procedure TProgressFrame.SetColours(ABack, AText, ATrack, ABar: TAlphaColor);
begin
  FPanel.Fill.Color := ABack;
  FTitle.TextSettings.FontColor := AText;
  FDetail.TextSettings.FontColor := AText;
  FStage.TextSettings.FontColor := AText;
  FCount.TextSettings.FontColor := AText;
  FTrack.Fill.Color := ATrack;
  FBar.Fill.Color := ABar;
  // the button as the selected row of a menu: OK presses it
  FHint.TextSettings.FontColor := AText;
  FCancelBox.Fill.Color := ABar;
  FCancelText.TextSettings.FontColor := ABack;
end;

procedure TProgressFrame.Place;
var
  W, H, Inner, S: Single;
begin
  W := Min(FRAME_WIDTH, Max(160, Width - 2 * FRAME_EDGE));
  H := FRAME_HEIGHT;
  if FCancelBox.Visible then
    H := FRAME_HEIGHT + CANCEL_ROOM;
  // laid out at its own size, then the whole of it scaled: FRAME_SHARE of
  // the window's width at least, never past the window's edges (a
  // phone's is that wide already: 1)
  S := Max(1, FRAME_SHARE * Width / W);
  S := Min(S, (Width - 2 * FRAME_EDGE) / W);
  if Height > 2 * FRAME_EDGE then
    S := Min(S, (Height - 2 * FRAME_EDGE) / H);
  S := Max(S, 0.5);
  // wider at that scale: FRAME_WIDE of the window, never past its edges
  W := Max(W, Min(FRAME_WIDE * Width, Width - 2 * FRAME_EDGE) / S);
  FPanel.Scale.X := S;
  FPanel.Scale.Y := S;
  FPanel.SetBounds(Round((Width - W * S) / 2), Round((Height - H * S) / 2), W, H);
  Inner := W - 2 * FRAME_PAD;
  // the button at the right under the bar, the hint at its left
  FCancelBox.SetBounds(FRAME_PAD + Inner - CANCEL_WIDTH, FRAME_HEIGHT - 8, CANCEL_WIDTH, CANCEL_HEIGHT);
  FHint.SetBounds(FRAME_PAD, FRAME_HEIGHT - 8, Max(10, Inner - CANCEL_WIDTH - 10), CANCEL_HEIGHT);
  FTitle.SetBounds(FRAME_PAD, 14, Inner, 30);
  FDetail.SetBounds(FRAME_PAD, 46, Inner, 24);
  FStage.SetBounds(FRAME_PAD, 72, Inner, 22);
  FTrack.SetBounds(FRAME_PAD, 112, Max(10, Inner - COUNT_WIDTH - 10), 12);
  FCount.SetBounds(FRAME_PAD + Inner - COUNT_WIDTH, 102, COUNT_WIDTH, 30);
  ShowPercent;
end;

procedure TProgressFrame.Resize;
begin
  inherited;
  // (the button is made last in Create)
  if (FPanel <> nil) and (FCancelBox <> nil) then
    Place;
end;

procedure TProgressFrame.ShowPercent;
var
  W: Single;
begin
  W := FTrack.Width * EnsureRange(FPercent, 0, 100) / 100;
  FBar.SetBounds(0, 0, W, FTrack.Height);
  FBar.Visible := W >= 1;
  // whole numbers, 100 only when done
  FCount.Text := Format('%d %%', [Trunc(EnsureRange(FPercent, 0, 100))]);
end;

procedure TProgressFrame.Start(const ATitle, ADetail: string);
begin
  FTitle.Text := ATitle;
  FDetail.Text := ADetail;
  FDetail.Visible := ADetail <> '';
  FStage.Text := '';
  FPercent := 0;
  FGoal := 0;
  FTimer.Enabled := False;
  // no Cancel unless ShowCancel asks for it
  FOnCancel := nil;
  FCancelBox.Visible := False;
  FHint.Visible := False;
  FActive := True;
  Visible := True;
  Place;
  BringToFront;
end;

procedure TProgressFrame.Step(APercent: Single; const AStage: string);
begin
  if not FActive then
    Exit;
  FPercent := Max(FPercent, Min(APercent, 99));
  FGoal := FPercent;
  FTimer.Enabled := False;
  if AStage <> '' then
    FStage.Text := AStage;
  ShowPercent;
  // over what came up meanwhile (a page, the library)
  BringToFront;
end;

procedure TProgressFrame.Creep(AGoal, APace: Single);
begin
  if not FActive then
    Exit;
  FGoal := Min(AGoal, 99);
  FPace := Max(0.1, APace);
  FLastTick := TThread.GetTickCount64;
  FTimer.Enabled := FGoal > FPercent;
end;

procedure TProgressFrame.TimerTick(Sender: TObject);
var
  Now64: UInt64;
  Secs: Single;
begin
  Now64 := TThread.GetTickCount64;
  Secs := (Now64 - FLastTick) / 1000;
  FLastTick := Now64;
  if not FActive or (FGoal <= FPercent) then
  begin
    FTimer.Enabled := False;
    Exit;
  end;
  // a share of the way left, by the time gone: ever slower, never there
  FPercent := FPercent + (FGoal - FPercent) * (1 - Exp(-Secs / FPace));
  ShowPercent;
end;

procedure TProgressFrame.Finish;
begin
  FTimer.Enabled := False;
  if not FActive then
    Exit;
  FPercent := 100;
  ShowPercent;
  FActive := False;
  Visible := False;
  FOnCancel := nil;
end;

procedure TProgressFrame.ShowCancel(const AText, AHint: string; const AOnCancel: TNotifyEvent);
begin
  FOnCancel := AOnCancel;
  FCancelText.Text := AText;
  FHint.Text := AHint;
  FHint.Visible := AHint <> '';
  FCancelBox.Visible := True;
  Place;
end;

procedure TProgressFrame.Cancel;
var
  Told: TNotifyEvent;
begin
  Told := FOnCancel;
  if FActive and Assigned(Told) then
    Told(Self);
end;

procedure TProgressFrame.CancelClick(Sender: TObject);
begin
  Cancel;
end;

end.
