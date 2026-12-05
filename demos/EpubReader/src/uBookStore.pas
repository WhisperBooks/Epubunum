(* @abstract(What the reader keeps of each book on the device - its index,
  chapters and page layouts - held to a size, and never the device's last
  space.)

  Owner, 2026-11-27 21:25: "32 books with indices took 221Mb ... We need to
  limit how much we use (this is especially true for apple)"; 21:30 "OK to
  storage sizes" (250 MB on a TV, a menu setting, 1 GB on a phone) and "It
  must NEVER be possible to run out of storage space" (zip 397).

  Two rules:
  - @bold(Never the last space): nothing the reader makes for itself is
    written when it would leave less than STORE_RESERVE free on that
    volume (@link(StoreMayWrite)) - an index is then not kept (the book
    opens the slow way), a cover not made (the title shows).
  - @bold(A size for the books' files) (the store: every file index\<md5>
    with any extension): when
    it is over, books make way (@link(StoreVictims)) - books no longer in
    the library first, then books prepared but never opened (oldest
    first), then the opened ones not opened for longest; the open book,
    the one being prepared and the few opened last never. The budget
    shrinks to what the volume has to spare (its free space less
    STORE_RESERVE) when that is less.

  Everything here is made again when needed: a book whose files went is
  read in full at its next opening. Pure functions and file work: no form,
  any thread. *)

unit uBookStore;

interface

uses
  System.SysUtils, System.Classes;

const
  { Space never taken by what the reader writes for itself (1 GiB): the
    device needs room for itself. }
  STORE_RESERVE = Int64(1024) * 1024 * 1024;
  { The sizes the store can be given (MB), in the menu's order. }
  STORE_SIZES_MB: array[0..4] of Integer = (100, 250, 500, 1000, 2000);
  { A TV's store (MB): the owner's 250 MB (the Shield's 32 books took
    221 MB). }
  STORE_TV_MB = 250;
  { A phone's (MB). }
  STORE_PHONE_MB = 1000;
  { A computer's (MB). }
  STORE_DESKTOP_MB = 2000;
  { The books opened last that never make way. }
  STORE_KEEP_OPENED = 3;
  { A storage place's limit: none of that kind kept there (zip 669 -
    notes/ui-design.md 3, "Storage - a general rule"). }
  STORE_LIMIT_OFF = -1;
  { A storage place's limit by its own rule: downloads all but
    STORE_RESERVE, the cache half of the free space beyond it. }
  STORE_LIMIT_AUTO = 0;
  { The limits a place can be given (MB), in the page's order: Off, Auto,
    then the sizes - small ones too (the owner 2026-12-05 12:45: "Some
    devices have extremely limited storage"). }
  STORE_LIMITS_MB: array[0..14] of Integer = (STORE_LIMIT_OFF, STORE_LIMIT_AUTO, 100, 250, 500, 1024, 2048,
    5120, 10240, 20480, 51200, 102400, 204800, 512000, 1048576);

type
  { A storage place (zip 669): this device's own, a drive found by itself
    or a folder chosen - where downloads and cached copies may go, in the
    user's order. Settings key "storage", one object a place. }
  TStorePlace = record
    { '' = this device's own (its Books folder and the system's cache);
      else the drive's or the folder's path. }
    Place: string;
    { The user turned it on: new books may go there. A drive found is off
      until then (nothing written to a drive unasked). This device's own
      is always on. }
    Used: Boolean;
    { Downloads up to (MB): STORE_LIMIT_OFF, STORE_LIMIT_AUTO or a size. }
    DownloadsMB: Integer;
    { The cache up to (MB), the same. }
    CacheMB: Integer;
  end;

  { A storage place as a download or an offer is put in it (zip 677 -
    notes/ui-design.md 3, Storage rules 1 - 6): what StoreChooseDownload
    needs, made on the window's thread (TfrmMain.StoreTargets) and read on
    any. }
  TStoreTarget = record
    { Its name, for the reasons said. }
    Name: string;
    { Its root - a drive's or folder's; '' = this device's own (always
      there). Not there now: passed over. }
    Root: string;
    { Where its downloads go (made at the first). }
    Books: string;
    { Where its cached copies are (may give way to a download). }
    Cache: string;
    { The user turned it on. }
    Used: Boolean;
    { Downloads up to (MB): STORE_LIMIT_OFF, STORE_LIMIT_AUTO or a size. }
    DownloadsMB: Integer;
    { The cache up to (MB), the same (zip 679). }
    CacheMB: Integer;
    { Its downloads are Files only (a desktop's own Books folder also holds
      EpubBuilder's books - only what Download book wrote counts); False:
      every .epub in Books. }
    Listed: Boolean;
    { Its downloads when Listed. }
    Files: TArray<string>;
  end;

  { One book's files in the store: index\<Key>.* }
  TStoreBook = record
    { The MD5 of its file name (BookIndexFile's). }
    Key: string;
    { Its files' bytes. }
    Size: Int64;
    { When its newest file was written. }
    Newest: TDateTime;
  end;

  { The store looked through (StoreScan). }
  TStoreScan = record
    { Each book's files. }
    Books: TArray<TStoreBook>;
    { All of them. }
    Total: Int64;
    { Of which indexes (.euix). }
    Indexes: Int64;
    { Chapter lists (.chapters.json). }
    Chapters: Int64;
    { Page layouts (.eul). }
    Layouts: Int64;
    { Temporary files left by a write cut off (deleted when old). }
    Temps: Int64;
    { The covers' folder (not in the budget: the library shows them). }
    Covers: Int64;
    { How many covers. }
    CoverCount: Integer;
  end;

  { What the library knows of a book, for choosing what makes way. }
  TStoreUse = record
    { Its store key. }
    Key: string;
    { Times opened (0: prepared, never read). }
    Opens: Integer;
    { When last opened (0: not known). }
    LastOpen: TDateTime;
    { Its place in the library's recent order (0 = read last). }
    Rank: Integer;
    { Never makes way (the open book, the one being prepared, the few
      opened last). }
    Keep: Boolean;
  end;

{ Free bytes on AFolder's volume (-1: not known). A folder not made yet is
  measured by the nearest one above it that is there (the iPad's first
  start: the store's folder did not exist and the space was "?" - zip 404).
  @param(AFolder  a folder on it)
  @returns(the bytes) }
function StoreFree(const AFolder: string): Int64;

{ ASize bytes may be written in AFolder: STORE_RESERVE stays free after
  (any thread). When the free space is not known: no on a phone, tablet or
  TV (Android, iOS: it must never be possible to fill one - owner,
  2026-11-27), yes elsewhere.
  @param(AFolder  where)
  @param(ASize  how much)
  @param(AWhy  why not, for the log)
  @returns(the answer) }
function StoreMayWrite(const AFolder: string; ASize: Int64; out AWhy: string): Boolean;

{ Looks through the store AIndexFolder (each book's files by their key)
  and the covers' folder ACoverFolder; temporary files over an hour old
  are deleted.
  @param(AIndexFolder  index\)
  @param(ACoverFolder  covers\)
  @returns(what is there) }
function StoreScan(const AIndexFolder, ACoverFolder: string): TStoreScan;

{ The books that make way so that the store is at most ABudget: books not
  in AUses first, then those never opened (oldest written first), then the
  opened ones (last opened longest ago first; the library's order when not
  known); a Keep one never.
  @param(AScan  the store)
  @param(AUses  the library's books)
  @param(ABudget  bytes)
  @param(AAfter  the store's size after)
  @returns(their keys, in the order they go) }
function StoreVictims(const AScan: TStoreScan; const AUses: TArray<TStoreUse>; ABudget: Int64;
  out AAfter: Int64): TArray<string>;

{ Deletes the book AKey's files in the store (index\<AKey> with any extension).
  @param(AIndexFolder  index\)
  @param(AKey  its key)
  @returns(the bytes freed) }
function StoreDropBook(const AIndexFolder, AKey: string): Int64;

{ Bytes as the log and the menu say them ('180 MB', '1.2 GB').
  @param(ABytes  the bytes)
  @returns(the text) }
function StoreText(ABytes: Int64): string;

{ The drives the system has mounted, other than the one the system runs
  from (zip 669): Windows' drive letters, fixed and removable, that have
  a disk in; macOS' /Volumes but the start-up disk; Linux's (the Steam
  Deck's) mounts under /run/media, /media and /mnt. None on Android and
  iOS (Android's volumes are the reader's own Books folders there).
  @returns(their root folders) }
function StoreDrivesFound: TArray<string>;

{ The places as kept, with this device's own first when it is not among
  them (on, Auto / Auto) and each drive found that is not among them
  added at the end, off. A place kept and not found now stays (away).
  @param(AKept  the settings' "storage")
  @param(AFound  StoreDrivesFound's)
  @returns(the places in the order of use) }
function StorePlacesMerged(const AKept: TArray<TStorePlace>; const AFound: TArray<string>): TArray<TStorePlace>;

{ The folder a place keeps its downloads in: AOwn for this device's
  own, else <place>/EpubUnum/Books.
  @param(APlace  TStorePlace.Place)
  @param(AOwn  this device's own Books folder)
  @returns(the folder) }
function StorePlaceBooks(const APlace, AOwn: string): string;

{ The folder a place keeps its cached copies in: AOwn for this device's
  own (the system's cache), else <place>/EpubUnum/Cache.
  @param(APlace  TStorePlace.Place)
  @param(AOwn  StreamCacheFolder)
  @returns(the folder) }
function StorePlaceCache(const APlace, AOwn: string): string;

{ A limit as the page says it: Off, Auto, '500 MB', '2 GB', '1 TB'.
  @param(AMB  the limit)
  @returns(the words) }
function StoreLimitText(AMB: Integer): string;

{ The limit before (ADelta -1) or after (+1) AMB in STORE_LIMITS_MB, round
  again at the ends.
  @param(AMB  the limit now)
  @param(ADelta  -1 or +1)
  @returns(the new limit) }
function StoreLimitStep(AMB, ADelta: Integer): Integer;

{ The bytes and the number of AFolder's own files (not its folders')
  whose names match APattern; 0 when it is not there.
  @param(AFolder  the folder)
  @param(APattern  '*.epub')
  @param(ACount  how many)
  @returns(their bytes) }
function StoreFolderBytes(const AFolder, APattern: string; out ACount: Integer): Int64;

{ Where a book of ASize bytes is downloaded or taken (zip 677 - the
  storage rule, notes/ui-design.md 3): the FIRST of ATargets, in their
  order, that is on, there now, not over its downloads limit with the
  book, and has STORE_RESERVE free after it - its cached copies giving
  way (the least used first, never AKeep) when that makes the room. Any
  thread: file work only (copies dropped are logged).
  @param(ATargets  the places in their order of use)
  @param(ASize  the book's bytes)
  @param(AKeep  a copy never dropped (the open book's); '' = none)
  @param(AFolder  its Books folder, when one has room)
  @param(AWhy  why none has, place by place)
  @returns(one has room) }
function StoreChooseDownload(const ATargets: TArray<TStoreTarget>; ASize: Int64; const AKeep: string;
  out AFolder, AWhy: string): Boolean;

{ Whether a book of ASize bytes can go to the place AT, as
  StoreChooseDownload would decide it - and NOTHING is deleted (zip 682:
  Download to lists the places it fits). Any thread.
  @param(AT  the place)
  @param(ASize  the book's bytes)
  @param(AKeep  a copy never counted as giving way)
  @param(AFree  its free bytes now (-1 not known))
  @param(AWhy  why not; or, when it fits only with cached copies giving
    way, that)
  @returns(it fits) }
function StorePlaceFits(const AT: TStoreTarget; ASize: Int64; const AKeep: string; out AFree: Int64;
  out AWhy: string): Boolean;

{ Where a cached copy of ASize bytes is kept (zip 679 - the storage rule,
  notes/ui-design.md 3): the FIRST of ATargets, in their order, that is
  on, there now, its cache not Off, with room under its Cache up to (Auto:
  half of what is free beyond STORE_RESERVE, its copies counted - as
  before) and STORE_RESERVE free after it - its own least used copies
  dropped to make that room (never AKeep), but only when that is enough.
  Any thread.
  @param(ATargets  the places in their order of use)
  @param(ASize  the copy's bytes)
  @param(AKeep  a copy never dropped; '' = none)
  @param(AFolder  its Cache folder, when one has room)
  @param(AWhy  why none has)
  @returns(one has room) }
function StoreChooseCache(const ATargets: TArray<TStoreTarget>; ASize: Int64; const AKeep: string;
  out AFolder, AWhy: string): Boolean;

{ A place's cached copies held to its Cache up to (zip 679: a limit
  lowered, or Off - the copies over it go at once, the least used first,
  never AKeep). Auto: nothing.
  @param(ATarget  the place)
  @param(AKeep  a copy never dropped; '' = none)
  @returns(the copies dropped) }
function StoreTrimCache(const ATarget: TStoreTarget; const AKeep: string): Integer;

implementation

uses
  {$IFDEF POSIX}
  // System.SysUtils.DeleteFile's inline body expands only with it (H2443)
  Posix.Unistd,
  {$ENDIF}
  {$IFDEF MSWINDOWS}
  // the drive letters (StoreDrivesFound). It has a FindClose of its own (a
  // handle): this unit's are written System.SysUtils.FindClose (zip 670 -
  // E2010 on Win64 in 669)
  Winapi.Windows,
  {$ENDIF}
  System.IOUtils, System.DateUtils, System.Math, System.StrUtils, System.Generics.Collections,
  System.Generics.Defaults, uLink,
  // a cached copy giving way to a download is logged (zip 677)
  uDebugLog;

type
  { A book that may make way, and its order (StoreVictims). }
  TStoreCandidate = record
    { Its index in the scan's Books. }
    Book: Integer;
    { 0 not in the library, 1 never opened, 2 opened. }
    Tier: Integer;
    { Within the tier: the smaller goes first. }
    Age: Double;
  end;

const
  { A temporary file older than this (days) was left by a write cut off. }
  TEMP_OLD_DAYS = 1 / 24;

function StoreFree(const AFolder: string): Int64;
var
  Folder, Up: string;
begin
  // -1 (not known) by the except branch: every way out sets it (H2077)
  try
    Folder := ExcludeTrailingPathDelimiter(AFolder);
    // up to one that is there (at most the volume's root)
    while (Folder <> '') and not TDirectory.Exists(Folder) do
    begin
      Up := ExcludeTrailingPathDelimiter(ExtractFilePath(Folder));
      if Up = Folder then
        Break;
      Folder := Up;
    end;
    if Folder = '' then
      Folder := AFolder;
    Result := LinkFreeSpace(Folder);
  except
    Result := -1;
  end;
end;

function StoreMayWrite(const AFolder: string; ASize: Int64; out AWhy: string): Boolean;
var
  Free: Int64;
begin
  AWhy := '';
  Free := StoreFree(AFolder);
  {$IF Defined(ANDROID) or Defined(IOS)}
  if Free < 0 then
  begin
    AWhy := 'the free space is not known - nothing written';
    Exit(False);
  end;
  {$ENDIF}
  Result := (Free < 0) or (Free - ASize >= STORE_RESERVE);
  if not Result then
    AWhy := Format('no room: %s to write, %s free and %s always kept free', [StoreText(ASize),
      StoreText(Free), StoreText(STORE_RESERVE)]);
end;

{ A store file's key: its name up to the first dot ('<md5>').
  @param(AName  the file's name)
  @returns(the key) }
function KeyOf(const AName: string): string;
var
  P: Integer;
begin
  P := Pos('.', AName);
  if P > 0 then
    Result := LowerCase(Copy(AName, 1, P - 1))
  else
    Result := LowerCase(AName);
end;

function StoreScan(const AIndexFolder, ACoverFolder: string): TStoreScan;
var
  SR: TSearchRec;
  Map: TDictionary<string, Integer>;
  B: TStoreBook;
  I: Integer;
  Name: string;
  Size: Int64;
begin
  Result := Default(TStoreScan);
  Map := TDictionary<string, Integer>.Create;
  try
    if DirectoryExists(AIndexFolder) and
      (FindFirst(IncludeTrailingPathDelimiter(AIndexFolder) + '*', faAnyFile, SR) = 0) then
      try
        repeat
          if (SR.Attr and faDirectory) <> 0 then
            Continue;
          Name := SR.Name;
          Size := SR.Size;
          // a write cut off long ago: its temporary file goes
          if EndsText('.tmp', Name) then
          begin
            if Now - SR.TimeStamp > TEMP_OLD_DAYS then
              System.SysUtils.DeleteFile(IncludeTrailingPathDelimiter(AIndexFolder) + Name)
            else
              Inc(Result.Temps, Size);
            Continue;
          end;
          if EndsText('.euix', Name) then
            Inc(Result.Indexes, Size)
          else if EndsText('.chapters.json', Name) then
            Inc(Result.Chapters, Size)
          else if EndsText('.eul', Name) then
            Inc(Result.Layouts, Size);
          Inc(Result.Total, Size);
          if not Map.TryGetValue(KeyOf(Name), I) then
          begin
            B := Default(TStoreBook);
            B.Key := KeyOf(Name);
            Result.Books := Result.Books + [B];
            I := High(Result.Books);
            Map.Add(B.Key, I);
          end;
          Inc(Result.Books[I].Size, Size);
          if SR.TimeStamp > Result.Books[I].Newest then
            Result.Books[I].Newest := SR.TimeStamp;
        until FindNext(SR) <> 0;
      finally
        System.SysUtils.FindClose(SR);
      end;
  finally
    Map.Free;
  end;
  if DirectoryExists(ACoverFolder) and
    (FindFirst(IncludeTrailingPathDelimiter(ACoverFolder) + '*', faAnyFile, SR) = 0) then
    try
      repeat
        if (SR.Attr and faDirectory) = 0 then
        begin
          Inc(Result.Covers, SR.Size);
          Inc(Result.CoverCount);
        end;
      until FindNext(SR) <> 0;
    finally
      System.SysUtils.FindClose(SR);
    end;
end;

function StoreVictims(const AScan: TStoreScan; const AUses: TArray<TStoreUse>; ABudget: Int64;
  out AAfter: Int64): TArray<string>;
var
  UseOf: TDictionary<string, Integer>;
  Cands: TList<TStoreCandidate>;
  C: TStoreCandidate;
  I, U: Integer;
  Use: TStoreUse;
begin
  Result := nil;
  AAfter := AScan.Total;
  if AAfter <= ABudget then
    Exit;
  UseOf := TDictionary<string, Integer>.Create;
  Cands := TList<TStoreCandidate>.Create;
  try
    for I := 0 to High(AUses) do
    begin
      // the same book twice (two copies of one name): kept if either says so
      if UseOf.TryGetValue(LowerCase(AUses[I].Key), U) then
      begin
        if AUses[I].Keep or (not AUses[U].Keep and (AUses[I].Opens > AUses[U].Opens)) then
          UseOf[LowerCase(AUses[I].Key)] := I;
      end
      else
        UseOf.Add(LowerCase(AUses[I].Key), I);
    end;
    for I := 0 to High(AScan.Books) do
    begin
      C.Book := I;
      if not UseOf.TryGetValue(AScan.Books[I].Key, U) then
      begin
        C.Tier := 0;
        C.Age := AScan.Books[I].Newest;
      end
      else
      begin
        Use := AUses[U];
        if Use.Keep then
          Continue;
        if Use.Opens <= 0 then
        begin
          C.Tier := 1;
          C.Age := AScan.Books[I].Newest;
        end
        else
        begin
          C.Tier := 2;
          // not known: the library's order (later = read longer ago)
          if Use.LastOpen > 0 then
            C.Age := Use.LastOpen
          else
            C.Age := -1E6 + (-Use.Rank);
        end;
      end;
      Cands.Add(C);
    end;
    Cands.Sort(TComparer<TStoreCandidate>.Construct(
      function(const A, B: TStoreCandidate): Integer
      begin
        Result := CompareValue(A.Tier, B.Tier);
        if Result = 0 then
          Result := CompareValue(A.Age, B.Age);
      end));
    for C in Cands do
    begin
      if AAfter <= ABudget then
        Break;
      Result := Result + [AScan.Books[C.Book].Key];
      Dec(AAfter, AScan.Books[C.Book].Size);
    end;
  finally
    Cands.Free;
    UseOf.Free;
  end;
end;

function StoreDropBook(const AIndexFolder, AKey: string): Int64;
var
  SR: TSearchRec;
  Folder: string;
begin
  Result := 0;
  if AKey = '' then
    Exit;
  Folder := IncludeTrailingPathDelimiter(AIndexFolder);
  if FindFirst(Folder + AKey + '.*', faAnyFile, SR) = 0 then
    try
      repeat
        // a write under way (its temporary file) is left to finish
        if ((SR.Attr and faDirectory) = 0) and not EndsText('.tmp', SR.Name) and
          SameText(KeyOf(SR.Name), AKey) then
          if System.SysUtils.DeleteFile(Folder + SR.Name) then
            Inc(Result, SR.Size);
      until FindNext(SR) <> 0;
    finally
      System.SysUtils.FindClose(SR);
    end;
end;

function StoreText(ABytes: Int64): string;
begin
  if ABytes < 0 then
    Result := '?'
  else if ABytes >= Int64(1000) * 1024 * 1024 then
    Result := Format('%.1f GB', [ABytes / (1024.0 * 1024 * 1024)])
  else
    Result := Format('%d MB', [Round(ABytes / (1024.0 * 1024))]);
end;

function SamePlace(const A, B: string): Boolean;
begin
  Result := SameFileName(ExcludeTrailingPathDelimiter(A), ExcludeTrailingPathDelimiter(B));
end;

{$IF Defined(LINUX) and not Defined(ANDROID)}
{ /proc/mounts' text: a file of the kernel's, its size 0 - read until
  nothing more comes, not by its size. }
function ReadProcFile(const AFile: string): string;
var
  F: TFileStream;
  Buf: TBytes;
  All: TBytesStream;
  N: Integer;
begin
  Result := '';
  All := TBytesStream.Create;
  try
    F := TFileStream.Create(AFile, fmOpenRead or fmShareDenyNone);
    try
      SetLength(Buf, 65536);
      repeat
        N := F.Read(Buf[0], Length(Buf));
        if N > 0 then
          All.WriteBuffer(Buf[0], N);
      // (a mount table is small: never more than a few MB kept)
      until (N <= 0) or (All.Size > 8 * 1024 * 1024);
    finally
      F.Free;
    end;
    Result := TEncoding.UTF8.GetString(All.Bytes, 0, Integer(All.Size));
  finally
    All.Free;
  end;
end;

{ A mount point as /proc/mounts writes it: a blank is \040, a tab \011, a
  line break \012, a backslash \134. }
function UnescapeMount(const AText: string): string;
var
  I: Integer;
begin
  Result := '';
  I := 1;
  while I <= Length(AText) do
  begin
    if (AText[I] = '\') and (I + 3 <= Length(AText)) and CharInSet(AText[I + 1], ['0' .. '7']) and
      CharInSet(AText[I + 2], ['0' .. '7']) and CharInSet(AText[I + 3], ['0' .. '7']) then
    begin
      Result := Result + Chr((Ord(AText[I + 1]) - Ord('0')) * 64 + (Ord(AText[I + 2]) - Ord('0')) * 8 +
        Ord(AText[I + 3]) - Ord('0'));
      Inc(I, 4);
    end
    else
    begin
      Result := Result + AText[I];
      Inc(I);
    end;
  end;
end;
{$ENDIF}

function StoreDrivesFound: TArray<string>;
{$IF Defined(MSWINDOWS)}
var
  Mask: DWORD;
  C: Char;
  Root, Sys: string;
  Old: UINT;
begin
  Result := nil;
  Sys := UpperCase(Copy(System.SysUtils.GetEnvironmentVariable('SystemDrive'), 1, 1));
  // a removable drive with no disk in asks nothing of the user
  Old := SetErrorMode(SEM_FAILCRITICALERRORS);
  try
    Mask := GetLogicalDrives;
    for C := 'A' to 'Z' do
      if ((Mask and (DWORD(1) shl (Ord(C) - Ord('A')))) <> 0) and (C <> Sys) then
      begin
        Root := C + ':\';
        case GetDriveType(PChar(Root)) of
          DRIVE_FIXED, DRIVE_REMOVABLE:
            if DirectoryExists(Root) then
              Result := Result + [Root];
        end;
      end;
  finally
    SetErrorMode(Old);
  end;
end;
{$ELSEIF Defined(MACOS) and not Defined(IOS)}
var
  D, Name, Target: string;
begin
  Result := nil;
  try
    for D in TDirectory.GetDirectories('/Volumes') do
    begin
      Name := ExtractFileName(D);
      if (Name = '') or Name.StartsWith('.') or Name.StartsWith('com.apple', True) then
        Continue;
      // the start-up disk is a link to / there
      if FileGetSymLinkTarget(D, Target) and ((Target = '/') or (Target = '')) then
        Continue;
      Result := Result + [D];
    end;
  except
    // no /Volumes, or not readable: none
  end;
end;
{$ELSEIF Defined(LINUX) and not Defined(ANDROID)}
var
  Lines: TArray<string>;
  Line, Point: string;
  Fields: TArray<string>;
  Seen: Boolean;
  I: Integer;
begin
  Result := nil;
  try
    Lines := ReadProcFile('/proc/mounts').Split([#10]);
  except
    Exit;
  end;
  for Line in Lines do
  begin
    Fields := Line.Split([' ']);
    if Length(Fields) < 2 then
      Continue;
    Point := UnescapeMount(Fields[1]);
    // the drives a desktop mounts for its user (an SD card on the Steam
    // Deck: /run/media/<user>/<label> or /run/media/<device>)
    if not (Point.StartsWith('/run/media/') or Point.StartsWith('/media/') or Point.StartsWith('/mnt/')) then
      Continue;
    Seen := False;
    for I := 0 to High(Result) do
      if SamePlace(Result[I], Point) then
        Seen := True;
    if not Seen and DirectoryExists(Point) then
      Result := Result + [Point];
  end;
end;
{$ELSE}
begin
  // Android, iOS: the reader's own Books folders are its places there
  Result := nil;
end;
{$ENDIF}

function StorePlacesMerged(const AKept: TArray<TStorePlace>; const AFound: TArray<string>): TArray<TStorePlace>;
var
  P: TStorePlace;
  I, J: Integer;
  Own, Seen: Boolean;
begin
  Result := nil;
  Own := False;
  for I := 0 to High(AKept) do
  begin
    // one entry a place (a file edited by hand may say one twice)
    Seen := False;
    for J := 0 to High(Result) do
      if ((Result[J].Place = '') and (AKept[I].Place = '')) or
        ((Result[J].Place <> '') and (AKept[I].Place <> '') and SamePlace(Result[J].Place, AKept[I].Place)) then
        Seen := True;
    if Seen then
      Continue;
    P := AKept[I];
    if P.Place = '' then
    begin
      Own := True;
      // this device's own is never off
      P.Used := True;
    end;
    Result := Result + [P];
  end;
  if not Own then
  begin
    P := Default(TStorePlace);
    P.Place := '';
    P.Used := True;
    P.DownloadsMB := STORE_LIMIT_AUTO;
    P.CacheMB := STORE_LIMIT_AUTO;
    Result := [P] + Result;
  end;
  for I := 0 to High(AFound) do
  begin
    Seen := False;
    for J := 0 to High(Result) do
      if (Result[J].Place <> '') and SamePlace(Result[J].Place, AFound[I]) then
        Seen := True;
    if Seen then
      Continue;
    P := Default(TStorePlace);
    P.Place := ExcludeTrailingPathDelimiter(AFound[I]);
    // Windows' root keeps its delimiter: 'E:\'
    if (Length(P.Place) = 2) and (P.Place[2] = ':') then
      P.Place := P.Place + PathDelim;
    P.Used := False;
    P.DownloadsMB := STORE_LIMIT_AUTO;
    P.CacheMB := STORE_LIMIT_AUTO;
    Result := Result + [P];
  end;
end;

function StorePlaceBooks(const APlace, AOwn: string): string;
begin
  if APlace = '' then
    Result := AOwn
  else
    Result := TPath.Combine(TPath.Combine(APlace, 'EpubUnum'), 'Books');
end;

function StorePlaceCache(const APlace, AOwn: string): string;
begin
  if APlace = '' then
    Result := AOwn
  else
    Result := TPath.Combine(TPath.Combine(APlace, 'EpubUnum'), 'Cache');
end;

function StoreLimitText(AMB: Integer): string;
begin
  if AMB = STORE_LIMIT_OFF then
    Result := 'Off'
  else if AMB <= STORE_LIMIT_AUTO then
    Result := 'Auto'
  else if AMB >= 1048576 then
    Result := Format('%d TB', [AMB div 1048576])
  else if AMB >= 1024 then
    Result := Format('%d GB', [AMB div 1024])
  else
    Result := Format('%d MB', [AMB]);
end;

function StoreLimitStep(AMB, ADelta: Integer): Integer;
var
  I, J: Integer;
begin
  // the limit now among the page's (the first not smaller)
  J := High(STORE_LIMITS_MB);
  for I := High(STORE_LIMITS_MB) downto 0 do
    if STORE_LIMITS_MB[I] >= AMB then
      J := I;
  J := (J + ADelta + Length(STORE_LIMITS_MB)) mod Length(STORE_LIMITS_MB);
  Result := STORE_LIMITS_MB[J];
end;

function StoreFolderBytes(const AFolder, APattern: string; out ACount: Integer): Int64;
var
  SR: TSearchRec;
begin
  Result := 0;
  ACount := 0;
  if (AFolder = '') or not DirectoryExists(AFolder) then
    Exit;
  if FindFirst(TPath.Combine(AFolder, APattern), faAnyFile, SR) = 0 then
    try
      repeat
        if (SR.Attr and faDirectory) = 0 then
        begin
          Inc(Result, SR.Size);
          Inc(ACount);
        end;
      until FindNext(SR) <> 0;
    finally
      System.SysUtils.FindClose(SR);
    end;
end;

{ The cached copies of ACache, the least used first (a copy read is marked
  so by its file time - uStreamBook.StreamCachedCopy), AKeep left out. }
function CopiesOldestFirst(const ACache, AKeep: string): TArray<string>;
var
  Times: TArray<TDateTime>;
  F, T: string;
  D: TDateTime;
  I, J: Integer;
begin
  Result := nil;
  Times := nil;
  if (ACache = '') or not DirectoryExists(ACache) then
    Exit;
  for F in TDirectory.GetFiles(ACache, '*.epub') do
  begin
    // whole copies only (a .part is being fetched)
    if not SameText(ExtractFileExt(F), '.epub') or ((AKeep <> '') and SameFileName(F, AKeep)) then
      Continue;
    Result := Result + [F];
    Times := Times + [TFile.GetLastWriteTime(F)];
  end;
  for I := 1 to High(Result) do
    for J := I downto 1 do
      if Times[J - 1] > Times[J] then
      begin
        T := Result[J - 1];
        Result[J - 1] := Result[J];
        Result[J] := T;
        D := Times[J - 1];
        Times[J - 1] := Times[J];
        Times[J] := D;
      end
      else
        Break;
end;

function StoreChooseDownload(const ATargets: TArray<TStoreTarget>; ASize: Int64; const AKeep: string;
  out AFolder, AWhy: string): Boolean;
var
  T: TStoreTarget;
  Used, Limit, Free_, Need, Got, Size: Int64;
  Copies: TArray<string>;
  F: string;
  N: Integer;
  Notes: TArray<string>;
begin
  Result := False;
  AFolder := '';
  Notes := nil;
  for T in ATargets do
  begin
    if not T.Used then
      Continue;
    if T.DownloadsMB = STORE_LIMIT_OFF then
    begin
      Notes := Notes + [T.Name + ': downloads off'];
      Continue;
    end;
    // a drive taken out, a share gone
    if (T.Root <> '') and not DirectoryExists(T.Root) then
    begin
      Notes := Notes + [T.Name + ': not here now'];
      Continue;
    end;
    // its downloads limit, the book counted
    if T.DownloadsMB > STORE_LIMIT_AUTO then
    begin
      Used := 0;
      if T.Listed then
      begin
        for F in T.Files do
          if FileExists(F) then
            Inc(Used, TFile.GetSize(F));
      end
      else
        Used := StoreFolderBytes(T.Books, '*.epub', N);
      Limit := Int64(T.DownloadsMB) * 1024 * 1024;
      // (never added before checked: Used and ASize are each below Limit)
      if (Used > Limit) or (ASize > Limit - Used) then
      begin
        Notes := Notes + [Format('%s: its downloads up to %s - %s there already', [T.Name,
          StoreText(Limit), StoreText(Used)])];
        Continue;
      end;
    end;
    // never the last STORE_RESERVE
    Free_ := StoreFree(T.Books);
    if Free_ < 0 then
    begin
      // not known: a desktop may write (StoreMayWrite's rule)
      {$IF Defined(ANDROID) or Defined(IOS)}
      Notes := Notes + [T.Name + ': its free space not known'];
      Continue;
      {$ELSE}
      AFolder := T.Books;
      Exit(True);
      {$ENDIF}
    end;
    if (ASize <= Free_) and (Free_ - ASize >= STORE_RESERVE) then
    begin
      AFolder := T.Books;
      Exit(True);
    end;
    // the cache gives way (the owner's answer, 2026-12-05): its copies, the
    // least used first, when they free enough
    Need := STORE_RESERVE + ASize - Free_;
    Copies := CopiesOldestFirst(T.Cache, AKeep);
    Got := 0;
    for F in Copies do
      Inc(Got, TFile.GetSize(F));
    if Got < Need then
    begin
      Notes := Notes + [Format('%s: %s free, %s always left', [T.Name, StoreText(Free_),
        StoreText(STORE_RESERVE)])];
      Continue;
    end;
    Got := 0;
    for F in Copies do
    begin
      if Got >= Need then
        Break;
      try
        Size := TFile.GetSize(F);
        TFile.Delete(F);
        Inc(Got, Size);
        DebugLog(Format('storage: %s - a cached copy gives way to a download: %s (%s)', [T.Name,
          ExtractFileName(F), StoreText(Size)]));
      except
        on E: Exception do
          DebugLog('storage: ' + F + ' not deleted: ' + E.Message);
      end;
    end;
    if Got >= Need then
    begin
      AFolder := T.Books;
      Exit(True);
    end;
    Notes := Notes + [Format('%s: its cached copies could not all be deleted', [T.Name])];
  end;
  if Length(Notes) = 0 then
    AWhy := 'no storage place is on'
  else
    AWhy := string.Join('; ', Notes);
end;

{ What a place's cache may hold with ASize more, its copies AAll bytes
  now (zip 679): its limit, never the place's last STORE_RESERVE. }
function CacheAllowed(const T: TStoreTarget; AAll: Int64): Int64;
var
  Free_: Int64;
begin
  Free_ := StoreFree(T.Cache);
  if Free_ < 0 then
    Free_ := 0;
  // what the copies may take at most: all they have plus what is free,
  // less the reserve
  Result := Free_ + AAll - STORE_RESERVE;
  if T.CacheMB = STORE_LIMIT_AUTO then
    // today's rule (zip 443): half of that
    Result := Result div 2
  else if T.CacheMB > STORE_LIMIT_AUTO then
    Result := Min(Result, Int64(T.CacheMB) * 1024 * 1024);
  if Result < 0 then
    Result := 0;
end;

function StoreChooseCache(const ATargets: TArray<TStoreTarget>; ASize: Int64; const AKeep: string;
  out AFolder, AWhy: string): Boolean;
var
  T: TStoreTarget;
  All, Kept, Allowed, Size: Int64;
  Copies: TArray<string>;
  F: string;
  N: Integer;
  Notes: TArray<string>;
begin
  Result := False;
  AFolder := '';
  Notes := nil;
  for T in ATargets do
  begin
    if not T.Used or (T.CacheMB = STORE_LIMIT_OFF) or (T.Cache = '') then
      Continue;
    if (T.Root <> '') and not DirectoryExists(T.Root) then
      Continue;
    All := StoreFolderBytes(T.Cache, '*.epub', N);
    Allowed := CacheAllowed(T, All);
    // what cannot go: AKeep, when it is here
    Kept := 0;
    if (AKeep <> '') and FileExists(AKeep) and SameFileName(ExtractFileDir(AKeep),
      ExcludeTrailingPathDelimiter(T.Cache)) then
      Kept := TFile.GetSize(AKeep);
    // not even with every other copy gone: the next place, nothing dropped
    if (ASize > Allowed) or (Kept > Allowed - ASize) then
    begin
      Notes := Notes + [Format('%s: room for %s of copies', [T.Name, StoreText(Allowed)])];
      Continue;
    end;
    // the least used go until this one fits
    Copies := CopiesOldestFirst(T.Cache, AKeep);
    for F in Copies do
    begin
      if (All <= Allowed) and (ASize <= Allowed - All) then
        Break;
      try
        Size := TFile.GetSize(F);
        TFile.Delete(F);
        Dec(All, Size);
        DebugLog(Format('storage: %s - a cached copy dropped to make room: %s (%s)', [T.Name, ExtractFileName(F),
          StoreText(Size)]));
      except
        on E: Exception do
          DebugLog('storage: ' + F + ' not deleted: ' + E.Message);
      end;
    end;
    if (All <= Allowed) and (ASize <= Allowed - All) then
    begin
      AFolder := T.Cache;
      Exit(True);
    end;
    Notes := Notes + [T.Name + ': its copies could not all be deleted'];
  end;
  if Length(Notes) = 0 then
    AWhy := 'no place keeps cached copies'
  else
    AWhy := string.Join('; ', Notes);
end;

function StoreTrimCache(const ATarget: TStoreTarget; const AKeep: string): Integer;
var
  All, Limit, Size: Int64;
  F: string;
  N: Integer;
begin
  Result := 0;
  if (ATarget.Cache = '') or (ATarget.CacheMB = STORE_LIMIT_AUTO) then
    Exit;
  if ATarget.CacheMB = STORE_LIMIT_OFF then
    Limit := 0
  else
    Limit := Int64(ATarget.CacheMB) * 1024 * 1024;
  All := StoreFolderBytes(ATarget.Cache, '*.epub', N);
  for F in CopiesOldestFirst(ATarget.Cache, AKeep) do
  begin
    if All <= Limit then
      Break;
    try
      Size := TFile.GetSize(F);
      TFile.Delete(F);
      Dec(All, Size);
      Inc(Result);
      DebugLog(Format('storage: %s - a cached copy dropped, its cache up to %s: %s (%s)', [ATarget.Name,
        StoreLimitText(ATarget.CacheMB), ExtractFileName(F), StoreText(Size)]));
    except
      on E: Exception do
        DebugLog('storage: ' + F + ' not deleted: ' + E.Message);
    end;
  end;
end;

function StorePlaceFits(const AT: TStoreTarget; ASize: Int64; const AKeep: string; out AFree: Int64;
  out AWhy: string): Boolean;
var
  Used, Limit, Got: Int64;
  F: string;
  N: Integer;
begin
  Result := False;
  AFree := -1;
  AWhy := '';
  if not AT.Used then
    Exit;
  if AT.DownloadsMB = STORE_LIMIT_OFF then
  begin
    AWhy := 'downloads off';
    Exit;
  end;
  if (AT.Root <> '') and not DirectoryExists(AT.Root) then
  begin
    AWhy := 'not here now';
    Exit;
  end;
  if AT.DownloadsMB > STORE_LIMIT_AUTO then
  begin
    Used := 0;
    if AT.Listed then
    begin
      for F in AT.Files do
        if FileExists(F) then
          Inc(Used, TFile.GetSize(F));
    end
    else
      Used := StoreFolderBytes(AT.Books, '*.epub', N);
    Limit := Int64(AT.DownloadsMB) * 1024 * 1024;
    if (Used > Limit) or (ASize > Limit - Used) then
    begin
      AWhy := Format('its downloads up to %s - %s there already', [StoreText(Limit), StoreText(Used)]);
      Exit;
    end;
  end;
  AFree := StoreFree(AT.Books);
  if AFree < 0 then
  begin
    {$IF Defined(ANDROID) or Defined(IOS)}
    AWhy := 'its free space not known';
    {$ELSE}
    Result := True;
    {$ENDIF}
    Exit;
  end;
  if (ASize <= AFree) and (AFree - ASize >= STORE_RESERVE) then
    Exit(True);
  // its cached copies would give way (StoreChooseDownload drops them)
  Got := 0;
  for F in CopiesOldestFirst(AT.Cache, AKeep) do
    Inc(Got, TFile.GetSize(F));
  if Got >= STORE_RESERVE + ASize - AFree then
  begin
    AWhy := 'its cached copies give way';
    Exit(True);
  end;
  AWhy := Format('%s free, %s always left', [StoreText(AFree), StoreText(STORE_RESERVE)]);
end;

end.
