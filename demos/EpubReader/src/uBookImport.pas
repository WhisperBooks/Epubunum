{ The books folder on Android: a folder the user chooses once in the
  system's folder picker (Documents/EpubUnum, a memory card's folder),
  read where it is - every EPUB in it and in its folders is in the
  library, nothing is copied (zip 346; owner 2026-11-26: "Is it necessary
  to copy books from e.g. Documents to own storage?" - "don't load single
  files - they should be in folder / subfolders"). Zip 341's copying of
  single files is gone.

  Android gives such a folder's books as content:// addresses, not
  paths. The library keeps a book's address as its name, and the book
  is opened by it: @link(BookOpenPath) has Android open the file (in the
  window's thread - Java), and the book reader reads that open file
  through Epub.Zip's EpubStreamOpener (a stream reading the descriptor by
  position, so two readers of one book in two threads do not disturb
  each other). Zip 346 gave the path /proc/self/fd/<n> instead: Android
  refuses to open that again ("Permission denied" - it checks the real
  path, which an app may not open; the owner's debugger, 15:05). The
  sound player opens an address through Android itself
  (uPlayerAndroid). @link(BookFileName) is a book's file name, for an
  address as for a path: the covers, the indexes and the library match
  books by it.

  The read permission of the chosen folder is kept by Android across
  starts (takePersistableUriPermission). Elsewhere (a desktop, iOS for
  now) BookFolderSupported is False and the addresses never occur. }
unit uBookImport;

interface

uses
  System.SysUtils, System.Classes;

type
  { The folder picker's answer: the folder's address ('' = left without
    a choice). Called in the window's thread. }
  TBookFolderChosen = reference to procedure(const ATree: string);

{ The system's folder picker can be used here (Android).
  @returns(the answer) }
function BookFolderSupported: Boolean;

{ The phone's name as BookManager lists it: its maker and model ('Google
  Pixel 9'); on iOS 'iPad' or 'iPhone'; '' elsewhere.
  @returns(the name) }
function PhoneName: string;

{ This is a TV (Android TV, Google TV: the system has the leanback
  feature - a remote, no touch screen, a screen across the room; zip
  381). False elsewhere.
  @returns(the answer) }
function IsTelevision: Boolean;

{ The app's own folders on every storage volume Android has mounted
  (Context.getExternalFilesDirs: the built-in storage first, then a
  memory card or a USB drive set up as portable storage - the app may
  write there without a permission); a volume that is not mounted is
  left out. iOS: the app's Documents folder (zip 404). Empty elsewhere
  (zip 381: the TV's storage, logged).
  @returns(the folders) }
function StorageFolders: TArray<string>;

{ The name the system gives the storage folder AFolder is on - what its
  own Settings show: "SanDisk USB drive", "SD card" ... (Android 7 and
  later: StorageManager.getStorageVolume, StorageVolume.getDescription;
  zip 511, owner 2026-11-30 13:57: "Drive A090-7C7A" is "Not the most
  human friendly way to describe a storage location").
  @param(AFolder  a folder on the volume (need not be there yet))
  @returns(the name; '' = none known) }
function StorageName(const AFolder: string): string;

{ Keeps the screen on while AOn (Android: the window's
  FLAG_KEEP_SCREEN_ON - while BookManager sends books, a batch is not cut
  short by the screen going off; zip 357; iOS: UIApplication's
  idleTimerDisabled, zip 410). Nothing elsewhere.
  @param(AOn  on or off) }
procedure KeepScreenOn(AOn: Boolean);

{ Holds Android's low-latency Wi-Fi lock while AOn (WIFI_MODE_FULL_LOW_LATENCY:
  the phone's Wi-Fi saves no power while the app is in front with the
  screen on, so BookManager's first connection, and the broadcasts it
  sends, are not dropped - zip 357; the owner's Pixel took 45 - 60 s to
  take a first connection without it). Needs WAKE_LOCK. Nothing
  elsewhere.
  @param(AOn  on or off)
  @returns(what was done, for the log) }
function WifiAwake(AOn: Boolean): string;

{ Shows the system's folder picker; the folder chosen is kept readable
  (across starts too) and given to AOnDone.
  @param(AOnDone  the answer) }
procedure BookFolderChoose(AOnDone: TBookFolderChosen);

{ The EPUB books and the audiobooks' files (zip 816: .m4b, .m4a, .mp3) in
  folder ATree (a picker's address) and in its folders, as addresses -
  those in the reader's own Android/data folder as their
  paths, other apps' Android/data and Android/obb left out (zip 519).
  @param(ATree  the folder)
  @param(ANote  what went wrong, '' = nothing - the folder gone, its
    permission withdrawn)
  @returns(the books' addresses) }
function BookFolderBooks(const ATree: string; out ANote: string): TArray<string>;

{ The folder ATree as the user knows it ('Documents/EpubUnum'; a memory
  card's: its name, then the path).
  @param(ATree  the folder)
  @returns(its name) }
function BookFolderName(const ATree: string): string;

{ Book AName is in folder ATree (or in one of its folders).
  @param(AName  a book's address)
  @param(ATree  a chosen folder)
  @returns(the answer) }
function BookInFolder(const AName, ATree: string): Boolean;

{ Android forgets the read permission of folder ATree (taken off the
  books folders).
  @param(ATree  the folder) }
procedure BookFolderForget(const ATree: string);

{ AName is a book's address in a chosen folder (content://), or a book
  streamed from BookManager (bookmanager://, zip 392), not a path.
  @param(AName  a book's name)
  @returns(the answer) }
function IsBookAddress(const AName: string): Boolean;

{ A book's file name ('Night Watch.epub'): of an address, its document's
  last part; of a path, ExtractFileName.
  @param(AName  an address or a path)
  @returns(the file name) }
function BookFileName(const AName: string): string;

{ Where book AName lies, as a path: an address's document as one
  ('/primary/Audiobooks/Dune/01.mp3'), any other name as it is (zip 816:
  an audiobook's name may be its folder's).
  @param(AName  an address or a path)
  @returns(the path - to read names from, not to open) }
function BookPathOf(const AName: string): string;

{ File AFile in the folder book AName lies in (it need not be there).
  @param(AName  an address or a path)
  @param(AFile  a file name)
  @returns(its address or path) }
function BookBeside(const AName, AFile: string): string;

{ Makes book AName ready to be read by its name: an address is opened by
  Android (in the window's thread - Java; counted: each call wants a
  BookRelease, or holds it for the run), a path is left as it is.
  @param(AName  an address or a path)
  @returns(AName - the name to give TEpubBook)
  @raises(Exception when the book cannot be opened) }
function BookOpenPath(const AName: string): string;

{ The book reader is done with AName (a cover, the library's details):
  the last of its BookOpenPath calls closes the file; a path: nothing.
  @param(AName  the address (or path) given to BookOpenPath) }
procedure BookRelease(const AName: string);

{ The book's name for the name a book was opened with (since zip 347 the
  same: kept for the reader's calls).
  @param(APath  the name)
  @returns(the name) }
function BookStableName(const APath: string): string;

{ Book AName is there: a path - FileExists; an address - Android still
  has the document.
  @param(AName  an address or a path)
  @returns(the answer) }
function BookExists(const AName: string): Boolean;

{ For Epub.Zip's EpubStreamOpener (uMain sets it on Android): a book of a
  books folder read from the file BookOpenPath had Android open; nil for a
  path (opened as a file) - and elsewhere always nil; a book streamed from
  BookManager, read by blocks over the link (uStreamBook), anywhere.
  @param(AFileName  the book's name)
  @returns(the stream, nil = open the file by its name)
  @raises(EStreamError when an address was not opened first) }
function OpenBookStream(const AFileName: string): TStream;

const
  { The battery log's columns that BatteryCsvFields fills (zip 764), in
    its order: the level in per cent, the charge counter (micro-amp hours),
    the current now and its average (micro-amps; the sign is the device's -
    Android does not fix it), the voltage (mV), the temperature (degrees
    C), what powers it (0 = the battery, 1 = mains, 2 = USB, 4 = wireless)
    and BatteryManager's status (2 = charging, 3 = discharging, 4 = not
    charging, 5 = full). }
  BATTERY_CSV_HEADER = 'level_pct,charge_uAh,current_uA,current_avg_uA,voltage_mV,temp_C,plugged,status';

{ The battery can be read here for the battery log (Android; zip 764). }
function BatteryLogSupported: Boolean;

{ The battery now, as BATTERY_CSV_HEADER's columns (Android's sticky
  ACTION_BATTERY_CHANGED and BatteryManager.getIntProperty): a value the
  device does not give is left empty; all empty elsewhere.
  @returns(the values, comma separated, no line break) }
function BatteryCsvFields: string;

{ The CPU time this process has used so far, user and system together
  (/proc/self/stat; Android and Linux).
  @returns(the seconds; -1 = not known here) }
function ProcessCpuSeconds: Double;

{ Appends AText to file AFileName (made when missing), closes it and asks
  for it to be on the storage (fsync, Android) before returning - a line
  written is kept even when the device powers itself off a minute later
  (the battery log, zip 764).
  @param(AFileName  the file, its folder there)
  @param(AText  the text, line breaks included)
  @raises(EFOpenError or EWriteError when it cannot be written) }
procedure AppendSynced(const AFileName, AText: string);

implementation

uses
  // (not Epub.Zip: uMain connects OpenBookStream to its EpubStreamOpener -
  // here the unit was "not found" on the owner's build, zip 349)
  System.Generics.Collections, System.SyncObjs, System.IOUtils,
  // a book streamed from BookManager is an address too (zip 392)
  uStreamBook,
  // IsAudioBookName (zip 816)
  uAudioBook
  {$IFDEF ANDROID},
  System.Messaging, Androidapi.JNI.GraphicsContentViewText, Androidapi.JNI.App, Androidapi.JNI.Net,
  Androidapi.JNI.Os, Androidapi.JNI.JavaTypes, Androidapi.JNIBridge, Androidapi.Helpers,
  // CallInUIThread (KeepScreenOn: the window is the Java UI thread's)
  FMX.Helpers.Android,
  // FileClose's inline body expands only with it (H2443)
  Posix.Unistd,
  // TJavaBasicArray.Length's inline body (GetArrayLength) expands only
  // with it (H2443, owner's build 2026-11-27)
  Androidapi.Jni
  {$ENDIF}
  {$IFDEF IOS},
  // PhoneName: an iPad or an iPhone (FMX's device service - no
  // Objective-C bridge, zip 406's lesson)
  FMX.Platform, System.Devices,
  // KeepScreenOn: UIApplication's idleTimerDisabled by objc_msgSend
  Posix.Dlfcn
  {$ENDIF};

const
  { An address's start. }
  CONTENT_SCHEME = 'content://';
  { Its document part. }
  DOCUMENT_PART = '/document/';

type
  { A file Android opened for a book: its descriptor and how many
    BookOpenPath calls hold it. }
  TOpenedBook = record
    { The descriptor. }
    Fd: Integer;
    { The calls holding it. }
    Count: Integer;
  end;

var
  { The files opened: address -> descriptor (guarded by OpenedLock: the
    book reader asks from the thread that opens a book). }
  Opened: TDictionary<string, TOpenedBook>;
  { Guards Opened. }
  OpenedLock: TCriticalSection;

{ AText with its %XX decoded (as UTF-8). }
function PercentDecode(const AText: string): string;
var
  Bytes: TBytes;
  I, N: Integer;
  H: string;
begin
  SetLength(Bytes, Length(AText));
  N := 0;
  I := 1;
  while I <= Length(AText) do
  begin
    if (AText[I] = '%') and (I + 2 <= Length(AText)) then
    begin
      H := Copy(AText, I + 1, 2);
      Bytes[N] := Byte(StrToIntDef('$' + H, Ord('?')));
      Inc(I, 3);
    end
    else
    begin
      // an address is ASCII; anything else kept as a question mark
      if Ord(AText[I]) < 128 then
        Bytes[N] := Byte(Ord(AText[I]))
      else
        Bytes[N] := Ord('?');
      Inc(I);
    end;
    Inc(N);
  end;
  SetLength(Bytes, N);
  Result := TEncoding.UTF8.GetString(Bytes);
end;

{ The document id of address AName ('primary:Documents/EpubUnum/x.epub'),
  '' when it has none. }
function DocumentId(const AName: string): string;
var
  P: Integer;
begin
  Result := '';
  P := Pos(DOCUMENT_PART, AName);
  if P > 0 then
    Result := PercentDecode(Copy(AName, P + Length(DOCUMENT_PART), MaxInt));
end;

{ The tree id of folder address ATree ('primary:Documents/EpubUnum'). }
function TreeId(const ATree: string): string;
var
  P, Q: Integer;
  Rest: string;
begin
  Result := '';
  P := Pos('/tree/', ATree);
  if P = 0 then
    Exit;
  Rest := Copy(ATree, P + Length('/tree/'), MaxInt);
  Q := Pos('/', Rest);
  if Q > 0 then
    Rest := Copy(Rest, 1, Q - 1);
  Result := PercentDecode(Rest);
end;

function IsBookAddress(const AName: string): Boolean;
begin
  Result := AName.StartsWith(CONTENT_SCHEME, True) or IsStreamName(AName);
end;

function BookFileName(const AName: string): string;
var
  Id: string;
  P: Integer;
begin
  if not IsBookAddress(AName) then
    Exit(ExtractFileName(AName));
  if IsStreamName(AName) then
    Exit(StreamBookFileName(AName));
  Id := DocumentId(AName);
  P := Id.LastDelimiter('/:');
  if P >= 0 then
    Result := Id.Substring(P + 1)
  else
    Result := Id;
end;

function BookPathOf(const AName: string): string;
begin
  Result := AName;
  if IsStreamName(AName) then
    Result := StreamBookPath(AName)
  else if AName.StartsWith(CONTENT_SCHEME, True) then
    Result := '/' + StringReplace(DocumentId(AName), ':', '/', [rfReplaceAll]);
end;

function BookFolderName(const ATree: string): string;
var
  Id, Volume: string;
  P: Integer;
begin
  if IsStreamName(ATree) then
    Exit(StreamFolderName(ATree));
  Id := TreeId(ATree);
  P := Pos(':', Id);
  if P = 0 then
    Exit(Id);
  Volume := Copy(Id, 1, P - 1);
  Result := Copy(Id, P + 1, MaxInt);
  // the phone's own storage is "primary"; a card goes by its id
  if not SameText(Volume, 'primary') then
    Result := Volume + ': ' + Result;
  if Result = '' then
    Result := Volume;
end;

function BookStableName(const APath: string): string;
begin
  Result := APath;
end;

{$IFDEF ANDROID}

const
  { The folder picker's request code (any number of this program's own). }
  PICK_FOLDER = 7346;
  { A folder among a tree's documents. }
  MIME_DIR = 'vnd.android.document/directory';
  { Folders deep at most (a loop of links is not followed for ever). }
  MAX_DEPTH = 12;

var
  { The picker's callback. }
  FolderChosen: TBookFolderChosen;
  { The subscription to the activity's results (0 = none yet). }
  ResultSubscription: Integer;

{ Java's Uri.encode of AText (what DocumentsContract does to an id). }
function UriEncode(const AText: string): string;
begin
  Result := JStringToString(TJnet_Uri.JavaClass.encode(StringToJString(AText)));
end;

{ The authority of address AName ('com.android.externalstorage.documents'). }
function Authority(const AName: string): string;
var
  Rest: string;
  P: Integer;
begin
  Rest := Copy(AName, Length(CONTENT_SCHEME) + 1, MaxInt);
  P := Pos('/', Rest);
  if P > 0 then
    Result := Copy(Rest, 1, P - 1)
  else
    Result := Rest;
end;

{ Document ADocId of folder ATree, as an address (what
  DocumentsContract.buildDocumentUriUsingTree makes). }
function DocumentAddress(const ATree, ADocId: string): string;
begin
  Result := CONTENT_SCHEME + Authority(ATree) + '/tree/' + UriEncode(TreeId(ATree)) + DOCUMENT_PART +
    UriEncode(ADocId);
end;

function BookBeside(const AName, AFile: string): string;
var
  Id: string;
begin
  if IsStreamName(AName) then
    Exit(StreamBookBeside(AName, AFile));
  if not AName.StartsWith(CONTENT_SCHEME, True) then
    Exit(ExtractFilePath(AName) + AFile);
  Id := DocumentId(AName);
  Result := DocumentAddress(AName, Copy(Id, 1, Id.LastDelimiter('/:') + 1) + AFile);
end;

function BookFolderSupported: Boolean;
begin
  Result := True;
end;

type
  { android.net.wifi.WifiManager.WifiLock (the RTL has no import). }
  JWifiManager_WifiLockClass = interface(JObjectClass)
    ['{0863E88A-ACB0-4413-AC3E-3A40C14602FB}']
  end;

  { ... its object. }
  [JavaSignature('android/net/wifi/WifiManager$WifiLock')]
  JWifiManager_WifiLock = interface(JObject)
    ['{EFF608B2-122C-43F3-818A-898CB9695C8E}']
    { Takes the lock. }
    procedure acquire; cdecl;
    { Lets it go. }
    procedure release; cdecl;
    { Held now. }
    function isHeld: Boolean; cdecl;
    { Counted or not (not: one release ends it). }
    procedure setReferenceCounted(refCounted: Boolean); cdecl;
  end;

  { ... the import. }
  TJWifiManager_WifiLock = class(TJavaGenericImport<JWifiManager_WifiLockClass, JWifiManager_WifiLock>)
  end;

  { android.net.wifi.WifiManager (only what the lock needs). }
  JWifiManagerClass = interface(JObjectClass)
    ['{D750DC88-C4BA-486E-A10F-620A94AD930B}']
  end;

  { ... its object. }
  [JavaSignature('android/net/wifi/WifiManager')]
  JWifiManager = interface(JObject)
    ['{A19E01E5-CEB3-4028-B545-06E426505F25}']
    { A lock of the kind lockType. }
    function createWifiLock(lockType: Integer; tag: JString): JWifiManager_WifiLock; cdecl; overload;
  end;

  { ... the import. }
  TJWifiManager = class(TJavaGenericImport<JWifiManagerClass, JWifiManager>)
  end;

const
  { WifiManager.WIFI_MODE_FULL_LOW_LATENCY (API 29). }
  WIFI_MODE_FULL_LOW_LATENCY = 4;

var
  { The lock while held (nil = none). }
  GWifiLock: JWifiManager_WifiLock;

function WifiAwake(AOn: Boolean): string;
var
  Service: JObject;
  Manager: JWifiManager;
begin
  try
    if AOn then
    begin
      if GWifiLock = nil then
      begin
        Service := TAndroidHelper.Context.getSystemService(TJContext.JavaClass.WIFI_SERVICE);
        if Service = nil then
          Exit('no Wi-Fi service');
        Manager := TJWifiManager.Wrap((Service as ILocalObject).GetObjectID);
        GWifiLock := Manager.createWifiLock(WIFI_MODE_FULL_LOW_LATENCY, StringToJString('EpubReader link'));
        GWifiLock.setReferenceCounted(False);
      end;
      if not GWifiLock.isHeld then
        GWifiLock.acquire;
      Result := 'low-latency Wi-Fi on';
    end
    else
    begin
      if (GWifiLock <> nil) and GWifiLock.isHeld then
        GWifiLock.release;
      Result := 'low-latency Wi-Fi off';
    end;
  except
    on E: Exception do
      Result := 'low-latency Wi-Fi not set: ' + E.Message;
  end;
end;

procedure KeepScreenOn(AOn: Boolean);
begin
  // the window is the Java UI thread's
  CallInUIThread(
    procedure
    begin
      if AOn then
        TAndroidHelper.Activity.getWindow.addFlags(TJWindowManager_LayoutParams.JavaClass.FLAG_KEEP_SCREEN_ON)
      else
        TAndroidHelper.Activity.getWindow.clearFlags(TJWindowManager_LayoutParams.JavaClass.FLAG_KEEP_SCREEN_ON);
    end);
end;

function PhoneName: string;
var
  Maker, Model: string;
begin
  Maker := JStringToString(TJBuild.JavaClass.MANUFACTURER);
  Model := JStringToString(TJBuild.JavaClass.MODEL);
  // 'Google' + 'Pixel 9'; a model that names its maker already, alone
  if (Maker <> '') and not Model.ToLower.StartsWith(Maker.ToLower) then
    Result := Trim(UpperCase(Copy(Maker, 1, 1)) + Copy(Maker, 2, MaxInt) + ' ' + Model)
  else
    Result := Trim(Model);
end;

function IsTelevision: Boolean;
begin
  try
    // PackageManager.FEATURE_LEANBACK: what Google Play itself goes by
    Result := TAndroidHelper.Context.getPackageManager.hasSystemFeature(
      StringToJString('android.software.leanback'));
  except
    Result := False;
  end;
end;

function StorageFolders: TArray<string>;
var
  Dirs: TJavaObjectArray<JFile>;
  I: Integer;
begin
  Result := nil;
  try
    Dirs := TAndroidHelper.Context.getExternalFilesDirs(nil);
    if Dirs = nil then
      Exit;
    try
      // an entry is null for a volume that is not mounted
      for I := 0 to Dirs.Length - 1 do
        if Dirs.Items[I] <> nil then
          Result := Result + [JStringToString(Dirs.Items[I].getAbsolutePath)];
    finally
      Dirs.Free;
    end;
  except
    // none known: the log says so
  end;
end;

type
  { android.os.storage.StorageVolume (the RTL has no import). }
  JStorageVolumeClass = interface(JObjectClass)
    ['{6E2B1F4C-3A7D-4C55-9B0E-8F1D2C3B4A51}']
  end;

  { ... its object. }
  [JavaSignature('android/os/storage/StorageVolume')]
  JStorageVolume = interface(JObject)
    ['{1C9A7E35-5D2B-4F86-A0C4-2B7E9D3F6A82}']
    { The name Settings shows ("SanDisk USB drive"). }
    function getDescription(context: JContext): JString; cdecl;
    { A card or a drive that can be taken out. }
    function isRemovable: Boolean; cdecl;
  end;

  { ... the import. }
  TJStorageVolume = class(TJavaGenericImport<JStorageVolumeClass, JStorageVolume>)
  end;

  { android.os.storage.StorageManager (only what StorageName needs). }
  JStorageManagerClass = interface(JObjectClass)
    ['{8B4D2A60-7E1F-4B39-95C3-4A6F0E2D1B93}']
  end;

  { ... its object. }
  [JavaSignature('android/os/storage/StorageManager')]
  JStorageManager = interface(JObject)
    ['{3F7C9B12-8A4E-4D21-B6F5-9C0D3E2A7B64}']
    { The volume file_ is on (API 24; nil = none). }
    function getStorageVolume(file_: JFile): JStorageVolume; cdecl;
  end;

  { ... the import. }
  TJStorageManager = class(TJavaGenericImport<JStorageManagerClass, JStorageManager>)
  end;

function StorageName(const AFolder: string): string;
var
  Service: JObject;
  Manager: JStorageManager;
  Volume: JStorageVolume;
  Folder: string;
begin
  Result := '';
  try
    // the folder may not be made yet (Download to's Books on a drive):
    // the nearest one that is
    Folder := ExcludeTrailingPathDelimiter(AFolder);
    while (Folder <> '') and (Folder <> '/') and not DirectoryExists(Folder) do
      Folder := ExtractFileDir(Folder);
    if (Folder = '') or (Folder = '/') then
      Exit;
    Service := TAndroidHelper.Context.getSystemService(StringToJString('storage'));
    if Service = nil then
      Exit;
    Manager := TJStorageManager.Wrap((Service as ILocalObject).GetObjectID);
    Volume := Manager.getStorageVolume(TJFile.JavaClass.init(StringToJString(Folder)));
    if Volume <> nil then
      Result := Trim(JStringToString(Volume.getDescription(TAndroidHelper.Context)));
  except
    // below Android 7, or the system's own trouble: no name
    Result := '';
  end;
end;

procedure BookFolderChoose(AOnDone: TBookFolderChosen);
var
  Intent: JIntent;
begin
  FolderChosen := AOnDone;
  if ResultSubscription = 0 then
    ResultSubscription := TMessageManager.DefaultManager.SubscribeToMessage(TMessageResultNotification,
      procedure(const Sender: TObject; const M: TMessage)
      var
        R: TMessageResultNotification;
        Tree: string;
        Uri: Jnet_Uri;
      begin
        R := TMessageResultNotification(M);
        if R.RequestCode <> PICK_FOLDER then
          Exit;
        Tree := '';
        if (R.ResultCode = TJActivity.JavaClass.RESULT_OK) and (R.Value <> nil) and (R.Value.getData <> nil) then
        begin
          Uri := R.Value.getData;
          // readable - and since zip 493 writable, for Download book into
          // it - after this start too; a folder the picker gave reading
          // only: kept for reading
          try
            TAndroidHelper.Context.getContentResolver.takePersistableUriPermission(Uri,
              TJIntent.JavaClass.FLAG_GRANT_READ_URI_PERMISSION or TJIntent.JavaClass.FLAG_GRANT_WRITE_URI_PERMISSION);
          except
            try
              TAndroidHelper.Context.getContentResolver.takePersistableUriPermission(Uri,
                TJIntent.JavaClass.FLAG_GRANT_READ_URI_PERMISSION);
            except
              // kept for this start only: chosen again next time
            end;
          end;
          Tree := JStringToString(Uri.toString);
        end;
        if Assigned(FolderChosen) then
          FolderChosen(Tree);
      end);
  Intent := TJIntent.JavaClass.init(TJIntent.JavaClass.ACTION_OPEN_DOCUMENT_TREE);
  Intent.addFlags(TJIntent.JavaClass.FLAG_GRANT_READ_URI_PERMISSION or
    TJIntent.JavaClass.FLAG_GRANT_WRITE_URI_PERMISSION or TJIntent.JavaClass.FLAG_GRANT_PERSISTABLE_URI_PERMISSION);
  TAndroidHelper.Activity.startActivityForResult(Intent, PICK_FOLDER);
end;

function BookFolderBooks(const ATree: string; out ANote: string): TArray<string>;
var
  Found: TArray<string>;
  Missing: Boolean;
  Own: string;

  { A document in a volume's Android folder (zip 519, the Shield's
    Android 11): Android lists the reader's own Android/data folder through
    a chosen folder's address but will not open a file there ("open
    failed: ENOENT" - Foundation and Earth, 16:49; the owner 17:17: books
    at the stick's root open fine). The reader's own files there: their
    path (read as the Books folder's books are), '' when not there; any
    other app's (Android/data, Android/obb): skipped.
    @param(AId  the document's id, "<volume>:<path in it>")
    @param(ASkip  not to be listed at all)
    @returns(the path to list it by; '' = its address) }
  function OwnPath(const AId: string; out ASkip: Boolean): string;
  var
    C: Integer;
    Volume, Rel: string;
  begin
    Result := '';
    ASkip := False;
    C := Pos(':', AId);
    if C = 0 then
      Exit;
    Volume := Copy(AId, 1, C - 1);
    Rel := Copy(AId, C + 1, MaxInt);
    if not (Rel.StartsWith('Android/data/', True) or Rel.StartsWith('Android/obb/', True)) then
      Exit;
    ASkip := True;
    if (Own = '') or not Rel.StartsWith('Android/data/' + Own + '/', True) then
      Exit;
    if SameText(Volume, 'primary') then
      Result := '/storage/emulated/0/' + Rel
    else
      Result := '/storage/' + Volume + '/' + Rel;
    if not FileExists(Result) then
      Result := '';
  end;

  { The books of folder ADocId and its folders. }
  procedure Walk(const ADocId: string; ADepth: Integer);
  var
    Children: Jnet_Uri;
    Cursor: JCursor;
    Cols: TJavaObjectArray<JString>;
    Id, Name, Mime, Path: string;
    Skip: Boolean;
    Dirs: TArray<string>;
    D: string;
  begin
    if ADepth > MAX_DEPTH then
      Exit;
    Children := TJnet_Uri.JavaClass.parse(StringToJString(DocumentAddress(ATree, ADocId) + '/children'));
    Cols := TJavaObjectArray<JString>.Create(3);
    try
      Cols.Items[0] := StringToJString('document_id');
      Cols.Items[1] := StringToJString('_display_name');
      Cols.Items[2] := StringToJString('mime_type');
      Cursor := TAndroidHelper.Context.getContentResolver.query(Children, Cols, nil, nil, nil);
    finally
      Cols.Free;
    end;
    // the folder itself not answering: its memory card or USB drive is
    // not there (zip 492 - a card taken out of the Shield listed no books
    // and no error, and its 30 books were taken off the library with
    // their places); a folder inside it: skipped. Said by a flag, not an
    // exception (zip 499: the debugger stopped at every library shown)
    if Cursor = nil then
    begin
      if ADepth = 0 then
        Missing := True;
      Exit;
    end;
    Dirs := nil;
    try
      while Cursor.moveToNext do
      begin
        Id := JStringToString(Cursor.getString(0));
        Name := JStringToString(Cursor.getString(1));
        Mime := JStringToString(Cursor.getString(2));
        if Mime = MIME_DIR then
          Dirs := Dirs + [Id]
        else if SameText(ExtractFileExt(Name), '.epub') or IsAudioBookName(Name) then
        begin
          // the reader's own Android/data folder: by its path (zip 519)
          Path := OwnPath(Id, Skip);
          if Path <> '' then
            Found := Found + [Path]
          else if not Skip then
            Found := Found + [DocumentAddress(ATree, Id)];
        end;
      end;
    finally
      Cursor.close;
    end;
    for D in Dirs do
      Walk(D, ADepth + 1);
  end;

begin
  // BookManager's books (zip 392): as it listed them last
  if IsStreamName(ATree) then
    Exit(StreamBooks(ATree, ANote));
  ANote := '';
  Found := nil;
  Missing := False;
  try
    Own := JStringToString(TAndroidHelper.Context.getPackageName);
  except
    Own := '';
  end;
  if TreeId(ATree) = '' then
  begin
    ANote := 'not a folder''s address';
    Exit(nil);
  end;
  try
    Walk(TreeId(ATree), 0);
  except
    on E: Exception do
      ANote := E.Message;
  end;
  if Missing then
    ANote := 'its storage is not there now (a memory card or drive taken out?)';
  Result := Found;
end;

function BookInFolder(const AName, ATree: string): Boolean;
begin
  if IsStreamName(ATree) then
    Exit(StreamBookIn(AName, ATree));
  Result := IsBookAddress(AName) and (TreeId(ATree) <> '') and
    AName.StartsWith(CONTENT_SCHEME + Authority(ATree) + '/tree/' + UriEncode(TreeId(ATree)) + DOCUMENT_PART);
end;

procedure BookFolderForget(const ATree: string);
begin
  // BookManager gave no permission to keep
  if IsStreamName(ATree) then
    Exit;
  // reading and writing (a folder chosen since zip 493), else reading
  try
    TAndroidHelper.Context.getContentResolver.releasePersistableUriPermission(TJnet_Uri.JavaClass.parse(
      StringToJString(ATree)), TJIntent.JavaClass.FLAG_GRANT_READ_URI_PERMISSION or
      TJIntent.JavaClass.FLAG_GRANT_WRITE_URI_PERMISSION);
  except
    try
      TAndroidHelper.Context.getContentResolver.releasePersistableUriPermission(TJnet_Uri.JavaClass.parse(
        StringToJString(ATree)), TJIntent.JavaClass.FLAG_GRANT_READ_URI_PERMISSION);
    except
      // not kept anyway
    end;
  end;
end;

{ bionic's pread64: ACount bytes at AOffset of file AFd, its own offset
  untouched (so readers in two threads share a descriptor). }
function pread64(AFd: Integer; ABuf: Pointer; ACount: NativeUInt; AOffset: Int64): NativeInt; cdecl;
  external 'libc.so' name 'pread64';

type
  { A book's open file read by position (TEpubZipReader's stream for an
    address; the descriptor stays BookOpenPath's). }
  TBookFdStream = class(TStream)
  private
    { The descriptor. }
    FFd: Integer;
    { Where the next read starts. }
    FPos: Int64;
    { The file's size. }
    FSize: Int64;
  protected
    { The file's size. }
    function GetSize: Int64; override;
  public
    { Reads descriptor AFd (not closed here). }
    constructor Create(AFd: Integer);
    { Reads ACount bytes at the position. }
    function Read(var Buffer; Count: Longint): Longint; override;
    { Refused: read only. }
    function Write(const Buffer; Count: Longint): Longint; override;
    { Moves the position. }
    function Seek(const Offset: Int64; Origin: TSeekOrigin): Int64; override;
  end;

constructor TBookFdStream.Create(AFd: Integer);
begin
  inherited Create;
  FFd := AFd;
  // the end (lseek moves the descriptor's own offset, which reads by
  // position do not use)
  FSize := FileSeek(THandle(AFd), Int64(0), 2);
  if FSize < 0 then
    FSize := 0;
end;

function TBookFdStream.GetSize: Int64;
begin
  Result := FSize;
end;

function TBookFdStream.Read(var Buffer; Count: Longint): Longint;
var
  N: NativeInt;
begin
  Result := 0;
  if (Count <= 0) or (FPos >= FSize) then
    Exit;
  N := pread64(FFd, @Buffer, NativeUInt(Count), FPos);
  if N > 0 then
  begin
    Inc(FPos, N);
    Result := Longint(N);
  end;
end;

function TBookFdStream.Write(const Buffer; Count: Longint): Longint;
begin
  raise EStreamError.Create('a book of a books folder is read only');
end;

function TBookFdStream.Seek(const Offset: Int64; Origin: TSeekOrigin): Int64;
begin
  case Origin of
    soBeginning:
      FPos := Offset;
    soCurrent:
      FPos := FPos + Offset;
    soEnd:
      FPos := FSize + Offset;
  end;
  if FPos < 0 then
    FPos := 0;
  Result := FPos;
end;

function OpenBookStream(const AFileName: string): TStream;
var
  B: TOpenedBook;
  Found: Boolean;
begin
  Result := nil;
  if not IsBookAddress(AFileName) then
    Exit;
  // read by blocks from BookManager (zip 392)
  if IsStreamName(AFileName) then
    Exit(OpenStreamBook(AFileName));
  OpenedLock.Enter;
  try
    Found := (Opened <> nil) and Opened.TryGetValue(AFileName, B);
  finally
    OpenedLock.Leave;
  end;
  if not Found then
    raise EStreamError.Create(BookFileName(AFileName) + ' was not opened first (BookOpenPath)');
  Result := TBookFdStream.Create(B.Fd);
end;

function BookOpenPath(const AName: string): string;
var
  B: TOpenedBook;
  Pfd: JParcelFileDescriptor;
begin
  Result := AName;
  // a streamed book: nothing to open first (each read is a call)
  if not IsBookAddress(AName) or IsStreamName(AName) then
    Exit;
  OpenedLock.Enter;
  try
    if Opened = nil then
      Opened := TDictionary<string, TOpenedBook>.Create;
    if Opened.TryGetValue(AName, B) then
    begin
      Inc(B.Count);
      Opened[AName] := B;
      Exit;
    end;
  finally
    OpenedLock.Leave;
  end;
  Pfd := TAndroidHelper.Context.getContentResolver.openFileDescriptor(TJnet_Uri.JavaClass.parse(
    StringToJString(AName)), StringToJString('r'));
  if Pfd = nil then
    raise Exception.Create('Android did not open ' + BookFileName(AName));
  // ours from now on (the last BookRelease closes it)
  B.Fd := Pfd.detachFd;
  B.Count := 1;
  OpenedLock.Enter;
  try
    Opened.AddOrSetValue(AName, B);
  finally
    OpenedLock.Leave;
  end;
end;

procedure BookRelease(const AName: string);
var
  B: TOpenedBook;
  CloseIt: Boolean;
begin
  CloseIt := False;
  OpenedLock.Enter;
  try
    if (Opened <> nil) and Opened.TryGetValue(AName, B) then
    begin
      Dec(B.Count);
      if B.Count <= 0 then
      begin
        Opened.Remove(AName);
        CloseIt := True;
      end
      else
        Opened[AName] := B;
    end;
  finally
    OpenedLock.Leave;
  end;
  if CloseIt then
    FileClose(THandle(B.Fd));
end;

function BookExists(const AName: string): Boolean;
var
  Cursor: JCursor;
  Cols: TJavaObjectArray<JString>;
begin
  if not IsBookAddress(AName) then
    Exit(FileExists(AName));
  // a streamed book: there while its BookManager lists it - and not taken
  // for gone while it is not running (zip 392)
  if IsStreamName(AName) then
    Exit(True);
  Result := False;
  try
    Cols := TJavaObjectArray<JString>.Create(1);
    try
      Cols.Items[0] := StringToJString('document_id');
      Cursor := TAndroidHelper.Context.getContentResolver.query(TJnet_Uri.JavaClass.parse(StringToJString(AName)),
        Cols, nil, nil, nil);
    finally
      Cols.Free;
    end;
    if Cursor <> nil then
      try
        Result := Cursor.moveToFirst;
      finally
        Cursor.close;
      end;
  except
    // gone (Android says so with an exception), or the folder's
    // permission withdrawn
    Result := False;
  end;
end;

type
  { android.os.BatteryManager (the RTL's import may not have
    getIntProperty - only what the battery log needs; zip 764). }
  JReaderBatteryManagerClass = interface(JObjectClass)
    ['{CB117EE1-DC1F-4E3F-93F4-009E869B2B7C}']
  end;

  { ... its object. }
  [JavaSignature('android/os/BatteryManager')]
  JReaderBatteryManager = interface(JObject)
    ['{42B93534-9E85-4D38-9670-948F59731A6A}']
    { A property by its BATTERY_PROPERTY_ number (Integer.MIN_VALUE, or 0
      on an old system, when the device does not give it). }
    function getIntProperty(id: Integer): Integer; cdecl;
  end;

  { ... the import. }
  TJReaderBatteryManager = class(TJavaGenericImport<JReaderBatteryManagerClass, JReaderBatteryManager>)
  end;

const
  { BatteryManager.BATTERY_PROPERTY_CHARGE_COUNTER (micro-amp hours). }
  BATTERY_PROPERTY_CHARGE_COUNTER = 1;
  { BatteryManager.BATTERY_PROPERTY_CURRENT_NOW (micro-amps). }
  BATTERY_PROPERTY_CURRENT_NOW = 2;
  { BatteryManager.BATTERY_PROPERTY_CURRENT_AVERAGE (micro-amps). }
  BATTERY_PROPERTY_CURRENT_AVERAGE = 3;
  { What getIntProperty gives for a property the device does not have
    (Integer.MIN_VALUE). }
  BATTERY_NOT_GIVEN = -2147483647 - 1;

function BatteryLogSupported: Boolean;
begin
  Result := True;
end;

function BatteryCsvFields: string;
var
  Intent: JIntent;
  Service: JObject;
  Manager: JReaderBatteryManager;
  Level, Scale, Volts, Temp, Plugged, Status: Integer;

  { The intent's whole number AName, BATTERY_NOT_GIVEN when it is not
    there. }
  function Extra(const AName: string): Integer;
  begin
    Result := BATTERY_NOT_GIVEN;
    if Intent <> nil then
      Result := Intent.getIntExtra(StringToJString(AName), BATTERY_NOT_GIVEN);
  end;

  { A number for the line, '' when not given. }
  function Num(AValue: Integer): string;
  begin
    if AValue = BATTERY_NOT_GIVEN then
      Result := ''
    else
      Result := IntToStr(AValue);
  end;

  { A BatteryManager property for the line, '' when not given. }
  function Prop(AId: Integer): string;
  var
    V: Integer;
  begin
    Result := '';
    if Manager = nil then
      Exit;
    try
      V := Manager.getIntProperty(AId);
    except
      Exit;
    end;
    Result := Num(V);
  end;

begin
  Intent := nil;
  Manager := nil;
  try
    // the sticky broadcast: no receiver, the last one back (no permission)
    Intent := TAndroidHelper.Context.registerReceiver(nil,
      TJIntentFilter.JavaClass.init(StringToJString('android.intent.action.BATTERY_CHANGED')));
  except
    Intent := nil;
  end;
  try
    Service := TAndroidHelper.Context.getSystemService(StringToJString('batterymanager'));
    if Service <> nil then
      Manager := TJReaderBatteryManager.Wrap((Service as ILocalObject).GetObjectID);
  except
    Manager := nil;
  end;
  Level := Extra('level');
  Scale := Extra('scale');
  Volts := Extra('voltage');
  Temp := Extra('temperature');
  Plugged := Extra('plugged');
  Status := Extra('status');
  // the level in per cent (level of scale)
  if (Level = BATTERY_NOT_GIVEN) or (Scale = BATTERY_NOT_GIVEN) or (Scale <= 0) then
    Result := ''
  else
    Result := IntToStr(Round(Level * 100 / Scale));
  Result := Result + ',' + Prop(BATTERY_PROPERTY_CHARGE_COUNTER) + ',' + Prop(BATTERY_PROPERTY_CURRENT_NOW) + ',' +
    Prop(BATTERY_PROPERTY_CURRENT_AVERAGE) + ',' + Num(Volts) + ',';
  // tenths of a degree; a point, whatever the device's language (a comma
  // would split the column)
  if Temp <> BATTERY_NOT_GIVEN then
    Result := Result + FormatFloat('0.0', Temp / 10, TFormatSettings.Invariant);
  Result := Result + ',' + Num(Plugged) + ',' + Num(Status);
end;

{$ELSE}

function BookFolderSupported: Boolean;
begin
  Result := False;
end;

function PhoneName: string;
{$IFDEF IOS}
var
  Svc: IFMXDeviceService;
{$ENDIF}
begin
  {$IFDEF IOS}
  // the name BookManager lists and pairs under (zip 409); iOS 16 on gives
  // apps the device's own name only with an entitlement - its kind will do
  Result := 'iPhone';
  if TPlatformServices.Current.SupportsPlatformService(IFMXDeviceService, Svc) and
    (Svc.GetDeviceClass = TDeviceInfo.TDeviceClass.Tablet) then
    Result := 'iPad';
  {$ELSE}
  Result := '';
  {$ENDIF}
end;

function IsTelevision: Boolean;
begin
  Result := False;
end;

function StorageFolders: TArray<string>;
begin
  {$IFDEF IOS}
  // the app's Documents: its one volume (zip 404 - "no volumes known" was
  // logged on the iPad)
  Result := [System.IOUtils.TPath.GetDocumentsPath];
  {$ELSE}
  Result := nil;
  {$ENDIF}
end;

function StorageName(const AFolder: string): string;
begin
  Result := '';
end;

{$IFDEF IOS}
type
  { objc_getClass / sel_registerName. }
  TObjcLookup = function(AName: MarshaledAString): Pointer; cdecl;
  { objc_msgSend for a method with no argument and an object back. }
  TObjcMsgObject = function(ASelf, ASel: Pointer): Pointer; cdecl;
  { objc_msgSend for a method with one BOOL and nothing back. }
  TObjcMsgBool = procedure(ASelf, ASel: Pointer; AValue: Byte); cdecl;

procedure KeepScreenOn(AOn: Boolean);
var
  { libobjc's handle (dlopen gives a NativeUInt, not a Pointer - as in
    uPlayerIOS). }
  Lib: NativeUInt;
  Send, App: Pointer;
  GetClass, GetSel: TObjcLookup;
begin
  // [[UIApplication sharedApplication] setIdleTimerDisabled:] - by raw
  // ids, not the Objective-C bridge (zip 406's lesson); the screen goes
  // off by itself otherwise and iOS then puts the app in the background,
  // which ends the link mid-batch (zip 410). The window's thread only.
  try
    Lib := dlopen(MarshaledAString(UTF8String('/usr/lib/libobjc.A.dylib')), RTLD_LAZY);
    if Lib = 0 then
      Exit;
    @GetClass := dlsym(Lib, MarshaledAString(UTF8String('objc_getClass')));
    @GetSel := dlsym(Lib, MarshaledAString(UTF8String('sel_registerName')));
    Send := dlsym(Lib, MarshaledAString(UTF8String('objc_msgSend')));
    if not Assigned(GetClass) or not Assigned(GetSel) or (Send = nil) then
      Exit;
    App := TObjcMsgObject(Send)(GetClass(MarshaledAString(UTF8String('UIApplication'))),
      GetSel(MarshaledAString(UTF8String('sharedApplication'))));
    if App <> nil then
      TObjcMsgBool(Send)(App, GetSel(MarshaledAString(UTF8String('setIdleTimerDisabled:'))), Ord(AOn));
  except
    // the screen may then go off by itself, as before
  end;
end;
{$ELSE}
procedure KeepScreenOn(AOn: Boolean);
begin
  // the desktop keeps itself awake (uInhibit)
end;
{$ENDIF}

function WifiAwake(AOn: Boolean): string;
begin
  Result := '';
end;

procedure BookFolderChoose(AOnDone: TBookFolderChosen);
begin
  if Assigned(AOnDone) then
    AOnDone('');
end;

function BookFolderBooks(const ATree: string; out ANote: string): TArray<string>;
begin
  if IsStreamName(ATree) then
    Exit(StreamBooks(ATree, ANote));
  ANote := 'no folder picker here';
  Result := nil;
end;

function BookBeside(const AName, AFile: string): string;
begin
  if IsStreamName(AName) then
    Result := StreamBookBeside(AName, AFile)
  else
    Result := ExtractFilePath(AName) + AFile;
end;

function BookInFolder(const AName, ATree: string): Boolean;
begin
  Result := IsStreamName(ATree) and StreamBookIn(AName, ATree);
end;

procedure BookFolderForget(const ATree: string);
begin
end;

function BookOpenPath(const AName: string): string;
begin
  Result := AName;
end;

procedure BookRelease(const AName: string);
begin
end;

function BookExists(const AName: string): Boolean;
begin
  Result := IsStreamName(AName) or FileExists(AName);
end;

function OpenBookStream(const AFileName: string): TStream;
begin
  if IsStreamName(AFileName) then
    Exit(OpenStreamBook(AFileName));
  Result := nil;
end;

function BatteryLogSupported: Boolean;
begin
  Result := False;
end;

function BatteryCsvFields: string;
begin
  // BATTERY_CSV_HEADER's eight columns, empty
  Result := ',,,,,,,';
end;

{$ENDIF}

function ProcessCpuSeconds: Double;
{$IF Defined(ANDROID) or Defined(LINUX)}
const
  { The kernel's clock ticks a second (USER_HZ: 100 on Android and on
    Linux's usual builds). }
  TICKS_PER_SECOND = 100;
var
  S: TFileStream;
  B: TBytes;
  N, Got: Integer;
  Text: string;
  Fields: TArray<string>;
  P: Integer;
begin
  Result := -1;
  try
    // a /proc file says its size is 0: read until there is no more
    S := TFileStream.Create('/proc/self/stat', fmOpenRead or fmShareDenyNone);
    try
      SetLength(B, 1024);
      N := 0;
      repeat
        if N = Length(B) then
          SetLength(B, 2 * Length(B));
        Got := S.Read(B[N], Length(B) - N);
        Inc(N, Got);
      until Got <= 0;
    finally
      S.Free;
    end;
    Text := TEncoding.ASCII.GetString(B, 0, N);
    // "pid (name) state ppid ...": the name may hold spaces - the fields
    // are counted from the last ')'; utime and stime are the 14th and 15th
    // fields, the 12th and 13th after it
    P := LastDelimiter(')', Text);
    if P = 0 then
      Exit;
    Fields := Trim(Copy(Text, P + 1, Length(Text) - P)).Split([' ']);
    if Length(Fields) < 13 then
      Exit;
    Result := (StrToInt64Def(Fields[11], 0) + StrToInt64Def(Fields[12], 0)) / TICKS_PER_SECOND;
  except
    Result := -1;
  end;
end;
{$ELSE}
begin
  Result := -1;
end;
{$ENDIF}

procedure AppendSynced(const AFileName, AText: string);
var
  S: TFileStream;
  B: TBytes;
begin
  B := TEncoding.UTF8.GetBytes(AText);
  if FileExists(AFileName) then
    S := TFileStream.Create(AFileName, fmOpenReadWrite or fmShareDenyNone)
  else
    S := TFileStream.Create(AFileName, fmCreate);
  try
    S.Seek(0, soEnd);
    if Length(B) > 0 then
      S.WriteBuffer(B[0], Length(B));
    {$IFDEF ANDROID}
    // on the storage before the next line, not in the system's cache: the
    // device may power itself off when its battery is out (zip 764)
    fsync(Integer(S.Handle));
    {$ENDIF}
  finally
    S.Free;
  end;
end;

initialization
  OpenedLock := TCriticalSection.Create;

finalization
  Opened.Free;
  OpenedLock.Free;

end.
