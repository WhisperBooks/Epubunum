{ @abstract(The blocks of streamed books kept for EVERY opening of the same
  book: a block fetched once is not fetched again by the next stream.)

  Zip 823 (PicoPanel's notes/handoff-epubunum.md 16, 2026-12-20: a panel's
  log of a book of 1379 MB being opened on the Shield - "THE SAME BLOCKS
  THREE AND FOUR TIMES in a minute (the tail, 0, 5.0, 6.5 MB)", and 5 of
  2026-12-17 the same). A streamed book is read through a
  TStreamBookStream (uStreamBook), which kept its last 32 blocks - EACH
  STREAM ITS OWN. And one book is many streams: the reader opens it for
  the page shown first (TEpubBook.CreateHeader), again for the whole book
  (TEpubBook.Create), again in the thread that lays out a page and loads
  its pictures, again to find where its sound begins (FindBookSound), for
  its cover, for its facts in the library - every one a stream with
  nothing kept, asking the server for the book's directory (its tail) and
  its first files once more, beside the sound the player was waiting for.

  Here the blocks fetched over the network are kept once, for all of them:
  by the book (its server's id and its path there, or its address on the
  web), its size and the block's number. The newest STREAM_SHARED_BLOCKS
  stay (32 MB of 512 KB blocks), none longer than STREAM_SHARED_MS - the
  book may change on its server; a stream alone kept its blocks as long
  as it lived. A block's bytes are never changed once kept: the streams
  hold the same array (reference counted), no copy.

  Knows nothing of the link or of books: uStreamBook asks before it
  fetches and keeps what it fetched. Any thread. }
unit uStreamBlocks;

interface

uses
  System.SysUtils, System.Classes, System.SyncObjs;

const
  { Blocks kept for all the streams together (the newest; 32 MB of
    uStreamBook's STREAM_BLOCK). }
  STREAM_SHARED_BLOCKS = 64;
  { A block is given out for this long after it was fetched, ms. }
  STREAM_SHARED_MS = 10 * 60 * 1000;

{ A block kept, if it is: fetched by any stream of the same book of the
  same size within STREAM_SHARED_MS. Found, it is the newest again.
  @param(ABook  the book: its server's id and path, or its address)
  @param(ASize  the book's size)
  @param(AIndex  the block's number)
  @param(AData  its bytes (not to be changed))
  @returns(@true when it was kept) }
function SharedBlockFind(const ABook: string; ASize, AIndex: Int64; out AData: TBytes): Boolean;

{ A block just fetched, kept for the other streams of the book; the oldest
  goes when there are STREAM_SHARED_BLOCKS. An empty block is not kept.
  @param(ABook  the book)
  @param(ASize  the book's size)
  @param(AIndex  the block's number)
  @param(AData  its bytes (not changed after this)) }
procedure SharedBlockKeep(const ABook: string; ASize, AIndex: Int64; const AData: TBytes);

{ The blocks of a book forgotten ('' = every book's): it is known to have
  changed, or its server is no longer the one it was.
  @param(ABook  the book) }
procedure SharedBlocksDrop(const ABook: string);

{ How many blocks are kept now. }
function SharedBlocksKept: Integer;

{ SharedBlockFind at a time given (the checks' own clock).
  @param(ANow  the tick, ms)
  @returns(as SharedBlockFind) }
function SharedBlockFindAt(const ABook: string; ASize, AIndex: Int64; ANow: UInt64; out AData: TBytes): Boolean;

{ SharedBlockKeep at a time given.
  @param(ANow  the tick, ms) }
procedure SharedBlockKeepAt(const ABook: string; ASize, AIndex: Int64; const AData: TBytes; ANow: UInt64);

implementation

type
  { A block kept. }
  TSharedBlock = record
    { The book, lower case. }
    Book: string;
    { The book's size. }
    Size: Int64;
    { The block's number. }
    Index: Int64;
    { Its bytes. }
    Data: TBytes;
    { When it was fetched (ms). }
    Tick: UInt64;
  end;

var
  { Guards SharedBlocks and SharedCount. }
  SharedLock: TCriticalSection;
  { The blocks kept, the newest last (SharedCount of them). }
  SharedBlocks: array [0 .. STREAM_SHARED_BLOCKS - 1] of TSharedBlock;
  { How many of SharedBlocks are kept. }
  SharedCount: Integer;

{ Block AAt taken out, the later ones moved down (under the lock). }
procedure DeleteAt(AAt: Integer);
var
  I: Integer;
begin
  for I := AAt to SharedCount - 2 do
    SharedBlocks[I] := SharedBlocks[I + 1];
  Dec(SharedCount);
  SharedBlocks[SharedCount].Book := '';
  SharedBlocks[SharedCount].Data := nil;
end;

{ Where the block is kept, -1 = not (under the lock). }
function Find(const ABook: string; ASize, AIndex: Int64): Integer;
var
  I: Integer;
begin
  for I := SharedCount - 1 downto 0 do
    if (SharedBlocks[I].Index = AIndex) and (SharedBlocks[I].Size = ASize) and (SharedBlocks[I].Book = ABook) then
      Exit(I);
  Result := -1;
end;

function SharedBlockFindAt(const ABook: string; ASize, AIndex: Int64; ANow: UInt64; out AData: TBytes): Boolean;
var
  At: Integer;
  Kept: TSharedBlock;
  Book: string;
begin
  AData := nil;
  Result := False;
  if ABook = '' then
    Exit;
  Book := LowerCase(ABook);
  SharedLock.Enter;
  try
    At := Find(Book, ASize, AIndex);
    if At < 0 then
      Exit;
    Kept := SharedBlocks[At];
    DeleteAt(At);
    // too old: gone (a clock that went back counts as old)
    if (ANow < Kept.Tick) or (ANow - Kept.Tick > STREAM_SHARED_MS) then
      Exit;
    // the newest again
    SharedBlocks[SharedCount] := Kept;
    Inc(SharedCount);
    AData := Kept.Data;
    Result := True;
  finally
    SharedLock.Leave;
  end;
end;

procedure SharedBlockKeepAt(const ABook: string; ASize, AIndex: Int64; const AData: TBytes; ANow: UInt64);
var
  At: Integer;
  Book: string;
begin
  if (ABook = '') or (Length(AData) = 0) then
    Exit;
  Book := LowerCase(ABook);
  SharedLock.Enter;
  try
    // fetched by two streams at once: the later one's stays
    At := Find(Book, ASize, AIndex);
    if At >= 0 then
      DeleteAt(At);
    if SharedCount >= STREAM_SHARED_BLOCKS then
      DeleteAt(0);
    SharedBlocks[SharedCount].Book := Book;
    SharedBlocks[SharedCount].Size := ASize;
    SharedBlocks[SharedCount].Index := AIndex;
    SharedBlocks[SharedCount].Data := AData;
    SharedBlocks[SharedCount].Tick := ANow;
    Inc(SharedCount);
  finally
    SharedLock.Leave;
  end;
end;

function SharedBlockFind(const ABook: string; ASize, AIndex: Int64; out AData: TBytes): Boolean;
begin
  Result := SharedBlockFindAt(ABook, ASize, AIndex, TThread.GetTickCount64, AData);
end;

procedure SharedBlockKeep(const ABook: string; ASize, AIndex: Int64; const AData: TBytes);
begin
  SharedBlockKeepAt(ABook, ASize, AIndex, AData, TThread.GetTickCount64);
end;

procedure SharedBlocksDrop(const ABook: string);
var
  I: Integer;
  Book: string;
begin
  Book := LowerCase(ABook);
  SharedLock.Enter;
  try
    for I := SharedCount - 1 downto 0 do
      if (Book = '') or (SharedBlocks[I].Book = Book) then
        DeleteAt(I);
  finally
    SharedLock.Leave;
  end;
end;

function SharedBlocksKept: Integer;
begin
  SharedLock.Enter;
  try
    Result := SharedCount;
  finally
    SharedLock.Leave;
  end;
end;

initialization
  SharedLock := TCriticalSection.Create;

finalization
  SharedLock.Free;

end.
