(* @abstract(The library's cached covers: where a book's is kept, and
  making it - the book's own picture scaled, or a made one with its title
  and author.)

  Moved out of uMain unchanged (zip 416, the first stage of its split -
  owner 2026-11-28 11:25). The pictures are FMX bitmaps: SaveTextCover,
  SaveImageCover and SaveCoverFrom in the window's thread; EnsureCover
  where uMain called it. *)

unit uReaderCovers;

interface

// TEpubBook.Create and CreateHeader both take a file name only: Delphi
// warns (W1029) that C++ could not tell them apart, here where the class
// is used - no C++ uses it (zip 341; here since zip 417, as in uMain)
{$WARN DUPLICATE_CTOR_DTOR OFF}

uses
  System.SysUtils, Epub.Book;

const
  { Library: a tile's height / width (a book's shape; a made cover's too). }
  COVER_ASPECT = 1.5;

{ The cached cover of book ABookFile: covers\<MD5 of the file name>.png
  beside the settings file. By the file NAME, as the recent list matches
  books (a moved book keeps its cover); the user may replace the picture. }
function CoverFile(const ABookFile: string): string;

{ Writes a made cover to AFile: ATitle and AAuthor on a colour of the
  title's own (the same title always gets the same colour). }
procedure SaveTextCover(const AFile, ATitle, AAuthor: string);

{ Writes the picture ABytes (the book's cover image) to AFile as PNG, at
  most COVER_HEIGHT high. @raises(an exception when it is not a picture
  FMX reads - an SVG cover, say.) }
procedure SaveImageCover(const ABytes: TBytes; const AFile: string);

{ Makes the cached cover of ABookFile when there is none: the book's own
  picture, else a made one with its title and author. ABook: the book when
  it is open (nil: opened here, without its text, when the file is there).
  ATitle: the title to use when the book cannot be read. Errors leave no
  cover (the library shows the title instead). }
procedure EnsureCover(const ABookFile: string; ABook: TEpubBook; const ATitle: string);

{ An audiobook's picture (zip 813; here since 816): inside one of its
  first files, else a cover.jpg or folder.jpg beside them. Any thread; no
  error leaves it.
  @param(AFiles  its files, in order - the first few are enough)
  @returns(the picture, nil = none) }
function AudioPicture(const AFiles: TArray<string>): TBytes;

{ Makes the cached cover of ABookFile from what a thread read (zip 394):
  the book's picture ABytes, else - none, or not a picture FMX reads - a
  made one with ATitle (the file's name when '') and AAuthor. Nothing when
  the cover is there already. The window's thread (FMX's bitmaps). }
procedure SaveCoverFrom(const ABookFile: string; const ABytes: TBytes; const ATitle, AAuthor: string);

implementation

uses
  System.Types, System.UITypes, System.UIConsts, System.Classes, System.Math, System.Hash, System.IOUtils,
  FMX.Types, FMX.Graphics, Epub.Zip, uDebugLog, uBookImport, uBookStore, uReaderFiles, uAudioBook, uCovers;

const
  { Library: height of a cached cover, px (smaller pictures are kept as
    they are). }
  COVER_HEIGHT = 600;
  { Library: width of a made (text) cover, px. }
  TEXT_COVER_WIDTH = 400;
  { Room a cover may take, for the never-the-last-space test (zip 397). }
  COVER_ROOM = 2 * 1024 * 1024;

function CoverFile(const ABookFile: string): string;
begin
  // by the book's identity (zip 531: BookKey - its file name until its
  // dc:identifier is known)
  Result := System.IOUtils.TPath.Combine(CoversFolder, THashMD5.GetHashString(BookKey(ABookFile)) + '.png');
end;

procedure SaveTextCover(const AFile, ATitle, AAuthor: string);
var
  Bmp: FMX.Graphics.TBitmap;
  Hue: Cardinal;
  I, H: Integer;
  Why: string;
begin
  H := Round(TEXT_COVER_WIDTH * COVER_ASPECT);
  Hue := 0;
  for I := 1 to Length(ATitle) do
    Hue := (Hue * 31 + Ord(ATitle[I])) mod 360;
  DebugLog(Format('cover: made one, %d x %d', [TEXT_COVER_WIDTH, H]));
  Bmp := FMX.Graphics.TBitmap.Create(TEXT_COVER_WIDTH, H);
  try
    DebugLog('cover: drawing');
    if Bmp.Canvas.BeginScene then
    try
      Bmp.Canvas.Clear(HSLtoRGB(Hue / 360, 0.45, 0.30));
      // a frame
      Bmp.Canvas.Stroke.Kind := TBrushKind.Solid;
      Bmp.Canvas.Stroke.Color := TAlphaColors.White;
      Bmp.Canvas.Stroke.Thickness := 4;
      Bmp.Canvas.DrawRect(RectF(18, 18, TEXT_COVER_WIDTH - 18, H - 18), 0, 0, AllCorners, 0.5);
      // the title, smaller when long; the author under it
      Bmp.Canvas.Fill.Kind := TBrushKind.Solid;
      Bmp.Canvas.Fill.Color := TAlphaColors.White;
      Bmp.Canvas.Font.Style := [TFontStyle.fsBold];
      if Length(ATitle) <= 24 then
        Bmp.Canvas.Font.Size := 40
      else if Length(ATitle) <= 60 then
        Bmp.Canvas.Font.Size := 32
      else
        Bmp.Canvas.Font.Size := 24;
      Bmp.Canvas.FillText(RectF(44, 60, TEXT_COVER_WIDTH - 44, H * 0.64), ATitle, True, 1, [], TTextAlign.Center,
        TTextAlign.Center);
      Bmp.Canvas.Font.Style := [];
      Bmp.Canvas.Font.Size := 24;
      Bmp.Canvas.FillText(RectF(44, H * 0.68, TEXT_COVER_WIDTH - 44, H - 50), AAuthor, True, 1, [],
        TTextAlign.Center, TTextAlign.Leading);
    finally
      Bmp.Canvas.EndScene;
    end;
    DebugLog('cover: drawn, saving ' + AFile);
    // never the last space (zip 397): no cover - the title shows
    if not StoreMayWrite(ExtractFilePath(AFile), COVER_ROOM, Why) then
      raise EInOutError.Create('cover not saved - ' + Why);
    Bmp.SaveToFile(AFile);
    DebugLog('cover: saved');
  finally
    Bmp.Free;
  end;
end;

procedure SaveImageCover(const ABytes: TBytes; const AFile: string);
var
  S: TBytesStream;
  Src, Dst: FMX.Graphics.TBitmap;
  Scale: Single;
  W, H: Integer;
  Why: string;
begin
  DebugLog(Format('cover: the book''s picture, %d bytes - decoding', [Length(ABytes)]));
  S := TBytesStream.Create(ABytes);
  Src := FMX.Graphics.TBitmap.Create;
  try
    Src.LoadFromStream(S);
    DebugLog(Format('cover: decoded, %d x %d', [Src.Width, Src.Height]));
    if (Src.Width = 0) or (Src.Height = 0) then
      raise EEpubError.Create('The cover image is empty');
    Scale := Min(1, COVER_HEIGHT / Src.Height);
    W := Max(1, Round(Src.Width * Scale));
    H := Max(1, Round(Src.Height * Scale));
    Dst := FMX.Graphics.TBitmap.Create(W, H);
    try
      DebugLog(Format('cover: scaling to %d x %d', [W, H]));
      if Dst.Canvas.BeginScene then
      try
        Dst.Canvas.DrawBitmap(Src, RectF(0, 0, Src.Width, Src.Height), RectF(0, 0, W, H), 1, False);
      finally
        Dst.Canvas.EndScene;
      end;
      DebugLog('cover: scaled, saving ' + AFile);
      // never the last space (zip 397): no cover - the title shows
      if not StoreMayWrite(ExtractFilePath(AFile), COVER_ROOM, Why) then
        raise EInOutError.Create('cover not saved - ' + Why);
      Dst.SaveToFile(AFile);
      DebugLog('cover: saved');
    finally
      Dst.Free;
    end;
  finally
    Src.Free;
    S.Free;
  end;
end;

function AudioPicture(const AFiles: TArray<string>): TBytes;
const
  { Files asked for a picture: one without it is rarely alone. }
  LOOK_IN = 3;
  { A picture beside the files. }
  NAMES: array[0..8] of string = ('cover.jpg', 'Cover.jpg', 'folder.jpg', 'Folder.jpg', 'cover.jpeg', 'cover.png',
    'Cover.png', 'folder.png', 'Folder.png');
var
  I: Integer;
  F: string;
  S: TStream;
  Found: Boolean;
begin
  Result := nil;
  for I := 0 to Min(High(AFiles), LOOK_IN - 1) do
    try
      S := OpenAudioFile(AFiles[I]);
      try
        Found := AudioCoverStream(S, LowerCase(ExtractFileExt(AFiles[I])), Result) and (Length(Result) > 0);
      finally
        S.Free;
        CloseAudioFile(AFiles[I]);
      end;
      if Found then
        Exit;
    except
      on E: Exception do
        DebugLog('cover: the audiobook''s picture not read - ' + E.Message);
    end;
  Result := nil;
  if Length(AFiles) = 0 then
    Exit;
  for I := Low(NAMES) to High(NAMES) do
  begin
    F := BookBeside(AFiles[0], NAMES[I]);
    try
      if not BookExists(F) then
        Continue;
      S := OpenAudioFile(F);
      try
        SetLength(Result, S.Size);
        if Length(Result) > 0 then
          S.ReadBuffer(Result[0], Length(Result));
      finally
        S.Free;
        CloseAudioFile(F);
      end;
      if Length(Result) > 0 then
        Exit;
    except
      // not readable: the next
      on E: Exception do
        DebugLog('cover: ' + BookFileName(F) + ' not read - ' + E.Message);
    end;
  end;
  Result := nil;
end;

procedure EnsureCover(const ABookFile: string; ABook: TEpubBook; const ATitle: string);
var
  F, Title, Author: string;
  Own: TEpubBook;
  I: Integer;
  Held: Boolean;
begin
  Held := False;
  // EPUBREADER_NO_COVERS=1: no covers made (the library shows titles) -
  // for finding why making one hangs (owner, Linux, 2026-11-16)
  if GetEnvironmentVariable('EPUBREADER_NO_COVERS') = '1' then
  begin
    DebugLog('cover: not made (EPUBREADER_NO_COVERS=1)');
    Exit;
  end;
  F := CoverFile(ABookFile);
  if FileExists(F) then
    Exit;
  // an audiobook (zips 816 - 817): never here, in the window's thread. At a
  // start its BookManager is not heard yet, and a made cover then was kept
  // for good; NewAudio has one with no cover read again in a thread
  if IsAudioBookName(ABookFile) then
    Exit;
  // logged when one is made (each showing of the library logged every
  // book's line before, zip 396)
  DebugLog('cover: ' + ABookFile);
  Own := nil;
  try
    try
      ForceDirectories(ExtractFilePath(F));
      // (a books folder's book: tried - a failure is a made cover, below;
      // BookThere is the form's, this runs without it)
      if (ABook = nil) and (IsBookAddress(ABookFile) or FileExists(ABookFile)) then
        try
          // the package only: a cover needs no timings (zip 324); a book
          // of the chosen folder through the file Android opens (released
          // below only when it was opened here)
          BookOpenPath(ABookFile);
          Held := True;
          Own := TEpubBook.CreateHeader(ABookFile);
          ABook := Own;
        except
          // not readable now: a made cover from what the list knows
          ABook := nil;
        end;
      Title := ATitle;
      Author := '';
      if ABook <> nil then
      begin
        if ABook.Title <> '' then
          Title := ABook.Title;
        for I := 0 to ABook.Creators.Count - 1 do
          if I = 0 then
            Author := ABook.Creators[I]
          else
            Author := Author + ', ' + ABook.Creators[I];
        if ABook.CoverPath <> '' then
          try
            SaveImageCover(ABook.ReadResource(ABook.CoverPath), F);
            Exit;
          except
            // a picture FMX cannot read: a made cover
            on E: Exception do
              DebugLog('cover: the book''s picture failed - ' + E.Message);
          end;
      end;
      if Title = '' then
        Title := ChangeFileExt(BookFileName(ABookFile), '');
      SaveTextCover(F, Title, Author);
    except
      // no cover: the library shows the title
    end;
  finally
    Own.Free;
    if Held then
      BookRelease(ABookFile);
  end;
end;

procedure SaveCoverFrom(const ABookFile: string; const ABytes: TBytes; const ATitle, AAuthor: string);
var
  F, Title: string;
begin
  if GetEnvironmentVariable('EPUBREADER_NO_COVERS') = '1' then
    Exit;
  F := CoverFile(ABookFile);
  if FileExists(F) then
    Exit;
  try
    ForceDirectories(ExtractFilePath(F));
    if Length(ABytes) > 0 then
      try
        SaveImageCover(ABytes, F);
        Exit;
      except
        // a picture FMX cannot read: a made cover
        on E: Exception do
          DebugLog('cover: the book''s picture failed - ' + E.Message);
      end;
    Title := ATitle;
    if Title = '' then
      Title := ChangeFileExt(BookFileName(ABookFile), '');
    SaveTextCover(F, Title, AAuthor);
  except
    // no cover: the library shows the title
  end;
end;

end.
