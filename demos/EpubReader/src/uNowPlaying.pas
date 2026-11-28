(* @abstract(The lock screen and Control Centre (iOS): the book being read
  aloud shown there - its title, its author, the place in its audio - and
  their buttons sent back to the reader: play, pause, the next and the
  sentence before, a place chosen on the bar - and its cover (zip 440).)

  Apple's MPNowPlayingInfoCenter and MPRemoteCommandCenter, called by raw
  ids through objc_msgSend as every Apple API here (CLAUDE.md: Delphi's
  Objective-C bridge raised access violations try / except did not
  catch). The buttons need an Objective-C object with a method for each:
  a class of our own is made at run time (objc_allocateClassPair,
  class_addMethod) whose methods are plain cdecl routines here. iOS calls
  them on the main thread; each only queues the command for the window
  (TThread.ForceQueue), so nothing of the reader runs inside Apple's
  call.

  Elsewhere every routine does nothing (the desktop's media keys, Android's
  MediaSession: not yet). The window's thread only. *)
unit uNowPlaying;

interface

type
  { A button of the lock screen / Control Centre / headphones. }
  TNowPlayingCommand = (
    { Play. }
    npcPlay,
    { Pause. }
    npcPause,
    { Play / pause (headphones, a keyboard's key). }
    npcToggle,
    { The next sentence (the "next track" button). }
    npcNext,
    { The sentence before (the "previous track" button). }
    npcPrevious,
    { A place chosen on the bar (ASeconds). }
    npcSeek);

  { A button pressed (on the window's thread).
    @param(ACommand  which)
    @param(ASeconds  npcSeek: the place in the audio, seconds; else 0) }
  TNowPlayingEvent = procedure(ACommand: TNowPlayingCommand; ASeconds: Double) of object;

{ The buttons go to AOnCommand from now on (iOS; elsewhere nothing). Call
  once, on the window's thread.
  @returns(what happened, for the log) }
function NowPlayingStart(AOnCommand: TNowPlayingEvent): string;

{ What the lock screen shows: ATitle by AAuthor, the audio file ADuration
  seconds long (0 = not known), heard at AElapsed, at ARate (0 = paused) -
  iOS moves the place on by itself from there - and the picture in
  ACoverFile (a PNG the library made; '' or no file = none). }
procedure NowPlayingShow(const ATitle, AAuthor: string; ADuration, AElapsed, ARate: Double;
  const ACoverFile: string);

{ Nothing shown any more (no book, or no sound). }
procedure NowPlayingClear;

implementation

{$IFDEF IOS}
uses
  System.SysUtils, System.Classes, Posix.Dlfcn;

type
  { objc_msgSend: no argument, an id back. }
  TMsg0 = function(ASelf, ASel: Pointer): Pointer; cdecl;
  { ... one pointer argument, an id back. }
  TMsg1 = function(ASelf, ASel, A1: Pointer): Pointer; cdecl;
  { ... two pointer arguments, an id back. }
  TMsg2 = function(ASelf, ASel, A1, A2: Pointer): Pointer; cdecl;
  { ... a BOOL argument (setEnabled:). }
  TMsgBool = procedure(ASelf, ASel: Pointer; AValue: Byte); cdecl;
  { ... a double argument, an id back (numberWithDouble:). }
  TMsgDoubleArg = function(ASelf, ASel: Pointer; AValue: Double): Pointer; cdecl;
  { ... a double back (positionTime; arm64 returns it in d0, no _fpret). }
  TMsgDouble = function(ASelf, ASel: Pointer): Double; cdecl;
  { sel_registerName / objc_getClass. }
  TNameLookup = function(AName: MarshaledAString): Pointer; cdecl;
  { objc_allocateClassPair. }
  TAllocateClass = function(ASuper: Pointer; AName: MarshaledAString; AExtra: NativeUInt): Pointer; cdecl;
  { class_addMethod. }
  TAddMethod = function(AClass, ASel, AImp: Pointer; ATypes: MarshaledAString): Byte; cdecl;
  { objc_registerClassPair. }
  TRegisterClass = procedure(AClass: Pointer); cdecl;
  { ... initWithBoundsSize:requestHandler: - the CGSize (two doubles, an
    HFA) goes in d0 / d1, the block in x2 (AAPCS64). }
  TMsgArtInit = function(ASelf, ASel: Pointer; AWidth, AHeight: Double; AHandler: Pointer): Pointer; cdecl;
  { ... respondsToSelector: (a BOOL back). }
  TMsgResponds = function(ASelf, ASel, ASelector: Pointer): Byte; cdecl;
  { The artwork's request handler: a block's invoke - the block, then the
    CGSize asked for (d0 / d1); a UIImage back. }
  TArtInvoke = function(ABlock: Pointer; AWidth, AHeight: Double): Pointer; cdecl;

  { A block's descriptor (Blocks ABI). }
  TBlockDescriptor = record
    { 0. }
    Reserved: NativeUInt;
    { The block literal's size. }
    Size: NativeUInt;
  end;

  { A global block literal (Blocks ABI): nothing captured, never copied
    (Block_copy gives it back as it is). }
  TBlockLiteral = record
    { _NSConcreteGlobalBlock. }
    Isa: Pointer;
    { BLOCK_IS_GLOBAL. }
    Flags: Int32;
    { 0. }
    Reserved: Int32;
    { The routine called. }
    Invoke: TArtInvoke;
    { Its descriptor. }
    Descriptor: Pointer;
  end;

const
  { MPRemoteCommandHandlerStatusSuccess. }
  HANDLER_SUCCESS = 0;
  { MPRemoteCommandHandlerStatusCommandFailed. }
  HANDLER_FAILED = 200;
  { The target class's name. }
  TARGET_CLASS = 'EpubUnumRemoteTarget';
  { Its methods' type: NSInteger (id self, SEL _cmd, id event). }
  TARGET_TYPES = 'q@:@';
  { BLOCK_IS_GLOBAL (Blocks ABI). }
  BLOCK_IS_GLOBAL = 1 shl 28;
  { The artwork's size told to iOS (the library's covers are 600 high). }
  ART_SIZE = 600;

var
  { objc_msgSend (nil = not found). }
  GMsgSend: Pointer;
  { sel_registerName. }
  GSelRegister: TNameLookup;
  { objc_getClass. }
  GGetClass: TNameLookup;
  { objc_allocateClassPair. }
  GAllocateClass: TAllocateClass;
  { class_addMethod. }
  GAddMethod: TAddMethod;
  { objc_registerClassPair. }
  GRegisterClass: TRegisterClass;
  { MediaPlayer.framework's handle (0 = not loaded). }
  GMediaPlayer: NativeUInt;
  { The reader's handler of the buttons. }
  GOnCommand: TNowPlayingEvent;
  { The target object (kept for the program's life). }
  GTarget: Pointer;
  { Something is shown on the lock screen. }
  GShown: Boolean;
  { The cover file the artwork is of ('' = none made). }
  GArtFile: string;
  { The artwork (MPMediaItemArtwork, owned; nil = none). }
  GArtwork: Pointer;
  { Its picture (UIImage, retained; nil = none) - what the handler gives. }
  GArtImage: Pointer;
  { The handler's block (global: it lives as long as the program). }
  GArtBlock: TBlockLiteral;
  { Its descriptor. }
  GArtDescriptor: TBlockDescriptor;

{ The runtime's functions and MediaPlayer, found once.
  @returns(@true when all are there) }
function FindRuntime: Boolean;
var
  Lib: NativeUInt;
begin
  if GMsgSend = nil then
  begin
    Lib := dlopen(MarshaledAString(UTF8String('/usr/lib/libobjc.A.dylib')), RTLD_LAZY);
    if Lib <> 0 then
    begin
      @GSelRegister := dlsym(Lib, MarshaledAString(UTF8String('sel_registerName')));
      @GGetClass := dlsym(Lib, MarshaledAString(UTF8String('objc_getClass')));
      @GAllocateClass := dlsym(Lib, MarshaledAString(UTF8String('objc_allocateClassPair')));
      @GAddMethod := dlsym(Lib, MarshaledAString(UTF8String('class_addMethod')));
      @GRegisterClass := dlsym(Lib, MarshaledAString(UTF8String('objc_registerClassPair')));
      GMsgSend := dlsym(Lib, MarshaledAString(UTF8String('objc_msgSend')));
    end;
  end;
  if GMediaPlayer = 0 then
    GMediaPlayer := dlopen(MarshaledAString(UTF8String('/System/Library/Frameworks/MediaPlayer.framework/' +
      'MediaPlayer')), RTLD_LAZY);
  Result := (GMsgSend <> nil) and Assigned(GSelRegister) and Assigned(GGetClass) and Assigned(GAllocateClass)
    and Assigned(GAddMethod) and Assigned(GRegisterClass) and (GMediaPlayer <> 0);
end;

{ The selector AName. }
function Sel(const AName: string): Pointer;
begin
  Result := GSelRegister(MarshaledAString(UTF8String(AName)));
end;

{ The class AName (nil when there is none). }
function ClassOf(const AName: string): Pointer;
begin
  Result := GGetClass(MarshaledAString(UTF8String(AName)));
end;

{ [AObject AName] (nil for a nil object). }
function Send0(AObject: Pointer; const AName: string): Pointer;
begin
  Result := nil;
  if AObject <> nil then
    Result := TMsg0(GMsgSend)(AObject, Sel(AName));
end;

{ An NSString of AText (autoreleased). }
function NSText(const AText: string): Pointer;
begin
  Result := TMsg1(GMsgSend)(ClassOf('NSString'), Sel('stringWithUTF8String:'),
    MarshaledAString(UTF8String(AText)));
end;

{ An NSNumber of AValue (autoreleased). }
function NSDouble(AValue: Double): Pointer;
begin
  Result := TMsgDoubleArg(GMsgSend)(ClassOf('NSNumber'), Sel('numberWithDouble:'), AValue);
end;

{ The NSString one of MediaPlayer's key constants holds (nil when not
  found): dlsym gives the variable's address. }
function MediaKey(const AName: string): Pointer;
var
  P: PPointer;
begin
  Result := nil;
  P := dlsym(GMediaPlayer, MarshaledAString(UTF8String(AName)));
  if P <> nil then
    Result := P^;
end;

{ The artwork's request handler: the cover, whatever size is asked (iOS
  scales it). Any thread. }
function ArtImage(ABlock: Pointer; AWidth, AHeight: Double): Pointer; cdecl;
begin
  Result := GArtImage;
end;

{ The artwork of ACoverFile (nil when there is none, or it cannot be made):
  made once for each file - the one before released. }
function Artwork(const ACoverFile: string): Pointer;
var
  Img, Cls, Art, Lib: Pointer;
  Concrete: Pointer;
  LibHandle: NativeUInt;
begin
  if SameText(ACoverFile, GArtFile) then
    Exit(GArtwork);
  // the one before let go
  if GArtwork <> nil then
    Send0(GArtwork, 'release');
  if GArtImage <> nil then
    Send0(GArtImage, 'release');
  GArtwork := nil;
  GArtImage := nil;
  GArtFile := ACoverFile;
  Result := nil;
  if (ACoverFile = '') or not FileExists(ACoverFile) then
    Exit;
  Cls := ClassOf('MPMediaItemArtwork');
  if (Cls = nil) or (TMsgResponds(GMsgSend)(Cls, Sel('instancesRespondToSelector:'),
    Sel('initWithBoundsSize:requestHandler:')) = 0) then
    Exit;
  // the block, once: a global one (nothing captured)
  if GArtBlock.Isa = nil then
  begin
    LibHandle := dlopen(MarshaledAString(UTF8String('/usr/lib/libSystem.B.dylib')), RTLD_LAZY);
    if LibHandle = 0 then
      Exit;
    Concrete := dlsym(LibHandle, MarshaledAString(UTF8String('_NSConcreteGlobalBlock')));
    if Concrete = nil then
      Exit;
    GArtDescriptor.Reserved := 0;
    GArtDescriptor.Size := SizeOf(TBlockLiteral);
    GArtBlock.Flags := BLOCK_IS_GLOBAL;
    GArtBlock.Reserved := 0;
    GArtBlock.Invoke := ArtImage;
    GArtBlock.Descriptor := @GArtDescriptor;
    GArtBlock.Isa := Concrete;
  end;
  Img := TMsg1(GMsgSend)(ClassOf('UIImage'), Sel('imageWithContentsOfFile:'), NSText(ACoverFile));
  if Img = nil then
    Exit;
  GArtImage := Send0(Img, 'retain');
  Lib := Send0(Cls, 'alloc');
  Art := TMsgArtInit(GMsgSend)(Lib, Sel('initWithBoundsSize:requestHandler:'), ART_SIZE, ART_SIZE, @GArtBlock);
  GArtwork := Art;
  Result := Art;
end;

{ A button pressed: queued for the window (its own copies - CLAUDE.md,
  queued closures), never run inside Apple's call. }
procedure Fire(ACommand: TNowPlayingCommand; ASeconds: Double);
var
  Handler: TNowPlayingEvent;
  Command: TNowPlayingCommand;
  Seconds: Double;
begin
  Handler := GOnCommand;
  Command := ACommand;
  Seconds := ASeconds;
  if not Assigned(Handler) then
    Exit;
  TThread.ForceQueue(nil,
    procedure
    begin
      Handler(Command, Seconds);
    end);
end;

{ The play button. }
function RemotePlay(ASelf, ACmd, AEvent: Pointer): NativeInt; cdecl;
begin
  try
    Fire(npcPlay, 0);
    Result := HANDLER_SUCCESS;
  except
    Result := HANDLER_FAILED;
  end;
end;

{ The pause button. }
function RemotePause(ASelf, ACmd, AEvent: Pointer): NativeInt; cdecl;
begin
  try
    Fire(npcPause, 0);
    Result := HANDLER_SUCCESS;
  except
    Result := HANDLER_FAILED;
  end;
end;

{ Play / pause (headphones). }
function RemoteToggle(ASelf, ACmd, AEvent: Pointer): NativeInt; cdecl;
begin
  try
    Fire(npcToggle, 0);
    Result := HANDLER_SUCCESS;
  except
    Result := HANDLER_FAILED;
  end;
end;

{ The next track button: the next sentence. }
function RemoteNext(ASelf, ACmd, AEvent: Pointer): NativeInt; cdecl;
begin
  try
    Fire(npcNext, 0);
    Result := HANDLER_SUCCESS;
  except
    Result := HANDLER_FAILED;
  end;
end;

{ The previous track button: the sentence before. }
function RemotePrevious(ASelf, ACmd, AEvent: Pointer): NativeInt; cdecl;
begin
  try
    Fire(npcPrevious, 0);
    Result := HANDLER_SUCCESS;
  except
    Result := HANDLER_FAILED;
  end;
end;

{ A place chosen on the bar: the event's positionTime. }
function RemoteSeek(ASelf, ACmd, AEvent: Pointer): NativeInt; cdecl;
begin
  try
    if AEvent = nil then
      Exit(HANDLER_FAILED);
    Fire(npcSeek, TMsgDouble(GMsgSend)(AEvent, Sel('positionTime')));
    Result := HANDLER_SUCCESS;
  except
    Result := HANDLER_FAILED;
  end;
end;

{ The target class, made once: NSObject with a method for each button.
  @returns(the class; nil when it could not be made) }
function TargetClass: Pointer;
begin
  Result := ClassOf(TARGET_CLASS);
  if Result <> nil then
    Exit;
  Result := GAllocateClass(ClassOf('NSObject'), MarshaledAString(UTF8String(TARGET_CLASS)), 0);
  if Result = nil then
    Exit;
  GAddMethod(Result, Sel('remotePlay:'), @RemotePlay, MarshaledAString(UTF8String(TARGET_TYPES)));
  GAddMethod(Result, Sel('remotePause:'), @RemotePause, MarshaledAString(UTF8String(TARGET_TYPES)));
  GAddMethod(Result, Sel('remoteToggle:'), @RemoteToggle, MarshaledAString(UTF8String(TARGET_TYPES)));
  GAddMethod(Result, Sel('remoteNext:'), @RemoteNext, MarshaledAString(UTF8String(TARGET_TYPES)));
  GAddMethod(Result, Sel('remotePrevious:'), @RemotePrevious, MarshaledAString(UTF8String(TARGET_TYPES)));
  GAddMethod(Result, Sel('remoteSeek:'), @RemoteSeek, MarshaledAString(UTF8String(TARGET_TYPES)));
  GRegisterClass(Result);
end;

{ The command ACommandName of the centre ACenter on, its button sending
  AAction to the target. }
procedure Connect(ACenter: Pointer; const ACommandName, AAction: string);
var
  Cmd: Pointer;
begin
  Cmd := Send0(ACenter, ACommandName);
  if Cmd = nil then
    Exit;
  TMsgBool(GMsgSend)(Cmd, Sel('setEnabled:'), 1);
  TMsg2(GMsgSend)(Cmd, Sel('addTarget:action:'), GTarget, Sel(AAction));
end;

{ The command ACommandName of the centre ACenter off (its button not
  shown). }
procedure Disable(ACenter: Pointer; const ACommandName: string);
var
  Cmd: Pointer;
begin
  Cmd := Send0(ACenter, ACommandName);
  if Cmd <> nil then
    TMsgBool(GMsgSend)(Cmd, Sel('setEnabled:'), 0);
end;

function NowPlayingStart(AOnCommand: TNowPlayingEvent): string;
var
  Cls, Center: Pointer;
begin
  GOnCommand := AOnCommand;
  if GTarget <> nil then
    Exit('already listening');
  try
    if not FindRuntime then
      Exit('not shown: the Objective-C runtime or MediaPlayer not found');
    Cls := TargetClass;
    if Cls = nil then
      Exit('not shown: the target class could not be made');
    GTarget := Send0(Send0(Cls, 'alloc'), 'init');
    Center := Send0(ClassOf('MPRemoteCommandCenter'), 'sharedCommandCenter');
    if (GTarget = nil) or (Center = nil) then
      Exit('not shown: no MPRemoteCommandCenter');
    Connect(Center, 'playCommand', 'remotePlay:');
    Connect(Center, 'pauseCommand', 'remotePause:');
    Connect(Center, 'togglePlayPauseCommand', 'remoteToggle:');
    Connect(Center, 'nextTrackCommand', 'remoteNext:');
    Connect(Center, 'previousTrackCommand', 'remotePrevious:');
    Connect(Center, 'changePlaybackPositionCommand', 'remoteSeek:');
    // the 15 s skips would take the track buttons' places: off
    Disable(Center, 'skipForwardCommand');
    Disable(Center, 'skipBackwardCommand');
    Result := 'play, pause, next / previous sentence and the bar sent to the reader';
  except
    on E: Exception do
      Result := 'not shown: ' + E.Message;
  end;
end;

procedure NowPlayingShow(const ATitle, AAuthor: string; ADuration, AElapsed, ARate: Double;
  const ACoverFile: string);
var
  Dict, Center, Key, Art: Pointer;
begin
  if GTarget = nil then
    Exit;
  try
    Dict := Send0(ClassOf('NSMutableDictionary'), 'dictionary');
    if Dict = nil then
      Exit;
    Key := MediaKey('MPMediaItemPropertyTitle');
    if (Key <> nil) and (ATitle <> '') then
      TMsg2(GMsgSend)(Dict, Sel('setObject:forKey:'), NSText(ATitle), Key);
    Key := MediaKey('MPMediaItemPropertyArtist');
    if (Key <> nil) and (AAuthor <> '') then
      TMsg2(GMsgSend)(Dict, Sel('setObject:forKey:'), NSText(AAuthor), Key);
    Key := MediaKey('MPMediaItemPropertyPlaybackDuration');
    if (Key <> nil) and (ADuration > 0) then
      TMsg2(GMsgSend)(Dict, Sel('setObject:forKey:'), NSDouble(ADuration), Key);
    Key := MediaKey('MPNowPlayingInfoPropertyElapsedPlaybackTime');
    if Key <> nil then
      TMsg2(GMsgSend)(Dict, Sel('setObject:forKey:'), NSDouble(AElapsed), Key);
    Key := MediaKey('MPNowPlayingInfoPropertyPlaybackRate');
    if Key <> nil then
      TMsg2(GMsgSend)(Dict, Sel('setObject:forKey:'), NSDouble(ARate), Key);
    // the cover (zip 440)
    Key := MediaKey('MPMediaItemPropertyArtwork');
    Art := Artwork(ACoverFile);
    if (Key <> nil) and (Art <> nil) then
      TMsg2(GMsgSend)(Dict, Sel('setObject:forKey:'), Art, Key);
    Center := Send0(ClassOf('MPNowPlayingInfoCenter'), 'defaultCenter');
    if Center <> nil then
    begin
      TMsg1(GMsgSend)(Center, Sel('setNowPlayingInfo:'), Dict);
      GShown := True;
    end;
  except
    // the lock screen is a nicety: the reader goes on without it
  end;
end;

procedure NowPlayingClear;
var
  Center: Pointer;
begin
  if (GTarget = nil) or not GShown then
    Exit;
  try
    Center := Send0(ClassOf('MPNowPlayingInfoCenter'), 'defaultCenter');
    if Center <> nil then
      TMsg1(GMsgSend)(Center, Sel('setNowPlayingInfo:'), nil);
    GShown := False;
  except
    // as above
  end;
end;

{$ELSE}

function NowPlayingStart(AOnCommand: TNowPlayingEvent): string;
begin
  Result := 'not on this system';
end;

procedure NowPlayingShow(const ATitle, AAuthor: string; ADuration, AElapsed, ARate: Double;
  const ACoverFile: string);
begin
end;

procedure NowPlayingClear;
begin
end;

{$ENDIF}

end.
