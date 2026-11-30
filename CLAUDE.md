# CLAUDE.md - working rules for this repository

Read README.md first, then this file. Keep both up to date with every
change. The rules follow TWhisper's and TFFMpegAPI's CLAUDE.md (same
owner, same conventions); where this file is silent, theirs apply.

THE HISTORY IS IN `archive/CLAUDE.001`: every zip's section from 01 to
411 (the owner's words, what was measured, what went wrong), the
handovers of sessions 7 - 18 and the plans parked on the way; zips 412 -
527 are in `archive/CLAUDE.002`. It is
about 850 KB: never read it whole. Search it (`grep -n "## Zip 392"
archive/CLAUDE.001`, or a word) and read only the part needed. This file
holds what every session needs: the rules, the map, where things stand,
what is next. Zip sections from 412 on go at the end of THIS file; when
it grows past ~80 KB, move the older ones to `archive/CLAUDE.002` (owner
2026-11-28 11:11: "put important information in CLAUDE.md and rename the
current one to archive/CLAUDE.001").

## Standing rules - the owner's, every one of them has bitten

### Working with the owner
- NEVER commit or push, and never offer to. The owner applies the zips,
  builds, runs and pushes.
- NOTHING IS COMPILED HERE (no Delphi; FPC only for lib/ when set up).
  The owner builds and runs every zip, often within minutes, at any
  hour: small zips, one thing each; say in the delivery what is not
  known until it runs.
- THE LOG FIRST: never guess a cause before the debug log is read; read
  both logs' times before naming a delay. A stale build looks like a
  bug: the log's second line ("Version: 0.0.N") and "Build:" say which
  build ran - ask which build ran and whether the zip is in the folder
  before looking for a fault.
- Answer simple questions directly and briefly first. A message that
  arrives mid-task is answered in the same turn.
- A COMMAND GIVEN TO THE OWNER IS GIVEN IN FULL: every argument, with his
  real folders where known (C:\src\epubunum, C:\src\whisper-dev,
  C:\src\Whisper = TWhisper; Linux ~/src/whisper-dev; the Mac's
  whisper-dev on its SN770 volume). A folder not known is asked for.
- Ask one precise question where a wrong guess would cost a zip.
- ONE REPOSITORY'S ZIPS AT A TIME (owner 2026-11-29 11:39: "Don't send
  both every time - we're working on TVOS right now so I only need
  those. If anything changes in Manager then, OK but otherwise wait until
  end for epubunum claude/version updates"): while the work is in
  ReaderTVOS, only ReaderTVOS zips - unless BookManager / the link
  changes; Epubunum's notes owed are listed in ReaderTVOS's CLAUDE.md and
  go in one EpubUnum zip at the end (zip 469 for session 21).
- NO UNZIP COMMANDS with a delivery (owner 2026-11-29 11:31: "I know
  how to unzip") - name the zip, what it goes on top of, nothing more.

### Deliveries
- Zips: EpubUnum-NN-topic.zip (other repos: TWhisper-NN-, FFmpegAPI-NN-,
  ffmpeg-dev-NN-, whisper-dev-NN-), only the files changed since the
  previous zip, paths from the repository root, each saying what it goes
  on top of. A number is never reused (a corrected zip gets the next).
- THE SUMMARY'S FIRST LINE says "NO PACKAGE REBUILD" or the banner, and
  names any .dproj in the zip. The banner, exactly - a blank line, then

      =====> PACKAGE REBUILD NEEDED <=====

  then a blank line and which packages in build order (EpubUnum ->
  EpubUnumFMX -> dclEpubUnumFMX; TWhisper: WhisperAPI -> WhisperAPIFMX ->
  dclWhisperAPIFMX), the unit changed, what to rebuild after. Only when a
  PACKAGE unit (lib/, fmx/) changed; a program-only change is "NO
  PACKAGE REBUILD". Android / iOS need the packages built for that
  target too ("Unit not found: Epub.Zip" = not built for it).
- A STEAM REBUILD is flagged the same way (`=====> STEAM REBUILD NEEDED
  <=====` + the programs) when a delivery changes more than the one
  program under test - a unit another Steam program compiles
  (demos/common, uPadMenu, uReaderInput, uCovers ...), the Steam Input
  definitions, staged or redistributed files. ONLY WHILE THE WORK IS ON
  WINDOWS, MAC OR LINUX (owner 2026-11-28 13:14: "the steam rebuild
  notice is only when we're working on Win, Mac or Linux") - not while
  it is iOS or Android. Otherwise say nothing about Steam builds.
- VERSIONS major.minor.build: EVERY ZIP sets VERSION_BUILD in
  demos/common/uVersion.pas to its own number and "Last number used" at
  the end of this file (tools/project_check.py fails when they differ).
  Major / minor change only when the owner says. Compare versions part
  by part as integers (VersionCompare). NOT YET in the .dproj version
  info (Android versionCode 1 / versionName 1.0.0, Windows 1.0.0.0).
- Before delivering: `python3 tools/pasdoc_check.py` and
  `python3 tools/project_check.py` (both 0 problems); an FPC build of
  lib/ and EpubConsole when lib/ changed and FPC is set up.

### Project files
- PULL BEFORE CHANGING A .dproj (fetch again right before - zip 507's
  was made on a file an hour old, zip 508), make the change on the
  repository's file; its `<Platform Condition="'$(Platform)'==''">` and
  `<Config Condition=...>` lines are the owner's and go back as they
  came (zip 275: two zips reset his build to Linux64 and he tested the
  wrong program three times). Say in the delivery that a .dproj is in
  the zip.
- Never run gen_projects.py --force on existing projects; group projects
  are edited by hand; deploy_redist.py edits only its own DeployFile
  entries. A new unit: add it to the .dpr AND the .dproj (DCCReference),
  or say the IDE will.
- The IDE writes "GlobalUseSkia := True;" into a .dpr: never keep it.
- Shell scripts need the executable bit in git (`git update-index
  --chmod=+x`); *.bat are CRLF (.gitattributes), .sh LF.
- The build output folders are ignored (iOSDevice64/, *.dSYM, *.ipa
  since zip 408 - a push once carried 157 MB of iOS output).

### Code
- ASCII-only sources; PasDoc on every declaration.
- NEVER '}' inside a { } comment, NEVER '*)' inside a (* *) comment (no
  "x.*)", no "(see {...})"); a multi-line comment ends at the end of its
  line. pasdoc_check.py catches it (zip 400: "Embedded comments - you
  keep doing this...").
- In a class section every FIELD comes before the first method or
  property: new fields after the last field, new methods (accessors
  too) after the last method (E2169, zips 199, 287). The E2250 "no
  overloaded version of Queue / ForceQueue" errors that follow an
  earlier error are its cascade.
- A unit-level const is visible only BELOW its declaration (put a
  method that uses it after the const block). An array constructor
  cannot be indexed (['A', 'B'][I]): use a typed const. A nested
  function must not share a name with a const or field (Pascal ignores
  case: Rows / ROWS).
- A TThread.Queue / ForceQueue closure copies everything it uses into
  ITS OWN locals first: never a field of an object that may be freed
  before it runs, never a captured variable another closure of the same
  method uses (captured variables are shared). A queued event reads
  its handler into a local before calling it.
- A record built field by field starts as Default(T) (zip 269: a new
  field left unset made menu rows invisible in both programs).
- Never Low, High, TypeOf, AS ... as identifiers.
- dlopen / dlsym in Delphi: the handle is a NativeUInt, the symbol a
  Pointer (zip 415). A unit that uses TEpubBook carries
  {$WARN DUPLICATE_CTOR_DTOR OFF} (W1029, zip 417).
- In uMain, names Winapi.Windows also has (TBitmap, DeleteFile) are
  written qualified (FMX.Graphics.TBitmap, System.SysUtils.DeleteFile).
  A unit using FMX.Objects writes System.IOUtils.TPath (FMX.Objects has
  a TPath shape). Hints on the owner's compile are cleared in the next
  zip.
- Never build a file name on disk from a path inside a book.
- Never free a TLinkServer inside one of its own events: it queues
  OnPaired BEFORE it writes the pairing's answer (zip 432).
- A change to the link (uLink, uBonjour, uStreamBook, uReaderStreams,
  uReaderLink) changes notes/Link-protocol.md in the same zip - the Apple
  TV reader is written from it (zip 458).
- No absolute paths, user names, machine names or e-mail addresses in
  tracked files (the archive has some from the past - do not add more).

### Product and content
- THE READER needs no TWhisper, whisper.cpp, models or GPU (EpubUnum and,
  on desktops, FFmpegAPI). Output is standard EPUB 3 media overlays.
- Copy-protected books are refused with a clear message; never offer
  DRM removal, never hint how.
- Copyrighted test books (Night Watch, Death's End, The Sword of
  Shannara ...) stay local: never committed, uploaded or quoted; the
  owner sends logs only.
- ONLY CHAPTER MATERIAL IS TIMED OR SCORED: 30 s clear of both ends of
  every LibriVox section (and any recording's start / end).
- Anything that keeps or compares a TIME or a SPEED keeps whisper.cpp's
  version with it and compares within one version (zips 293 - 297).
- THE NAME is written "epubunum" wherever the public reads it (sites,
  READMEs' prose, messages); folders, identifiers and program names are
  not renamed.
- Cloud storage (iCloud, Google) is only ever OPTIONAL - privacy and
  subscriptions (owner 2026-11-27). It must NEVER be possible to run a
  device out of storage (uBookStore: 1 GiB always left).

### Steam builds
- EVERY BUTTON AND KEY MAPPING IS DEFINED VIA STEAM INPUT:
  tools/gen_reader_input.py's tables (never the .vdf files or
  uReaderInput.pas by hand); keys and the pointer are tabled beside the
  actions (MENU_KEYS, MENU_POINTER) and a program asks which ACTION a key
  means - no key named in a program's own code. A table change raises
  LAYOUT_REVISION; an interaction added raises LAYOUT_MAJOR. The reader's
  own FormKeyDown still breaks the rule (open, zip 217).
- EVERY BUTTON IS SHOWN AS STEAM'S GLYPH with a pad and as its KEY with
  the keyboard, in ALL menus (uPadMenu TPadHint / SetHints); never a
  button's letter or name in a text (a PlayStation pad has no A or B).
- A Steam product must NEVER need an outside service or account; the
  sites (link.epubunum.com, the leaderboard) are optional extras.
- A non-Steam build must neither show nor call anything of Steam's (go
  through every SteamRunning / SteamBuild use when the non-Steam version
  is done; SDL3 pad fallback parked until then).

### UI
- A NEW PAGE OR BOX in the builder is WIDE (a share of the window), with
  set column widths, the benchmarks' YELLOW FRAME and a CENTRED title -
  the first time ("Bad layout (again)").
- The pad / touch menu: Left / Right never move the row (TPadMenu.Select
  after a re-show, zip 398); dead rows faded (Dim); TouchStyle buttons on
  phones; text fills the width (no value column when empty).
- A TV: Back never leaves the app (the menu's Exit does), held keys are
  one press, OK held = the menu in the library.

### The websites (web/)
- https://www.epubunum.com, https://leaderboard.epubunum.com,
  https://link.epubunum.com - Plesk, PHP + MySQL; the owner uploads and
  runs SQL in phpMyAdmin. Settings files outside the repository.
- PHP written so tools/test_leaderboard.py / tools/test_link.py run it
  against SQLite (no ON DUPLICATE KEY, no window functions); run them
  before a delivery that touches web/.
- A database change is an ALTER the owner runs BEFORE the PHP that needs
  it is uploaded; it goes in that site's README. The leaderboard's
  `benchmarks` table IS the list of boards - never emptied.
- The boards can be read from a session: WebFetch
  https://leaderboard.epubunum.com/api/board.php?benchmark=benchmark_long_fast&whisper=1.9.6&rows=N
  (cached 15 min per address: change rows= to read again).

## The project

EpubUnum (github.com/WhisperBooks/Epubunum; clones without a key): EPUB
reading and writing for Delphi FMX, and the programs built on it.
Started 2026-11-15. Product line (owner): the END-USER READER is the
main application; EpubBuilder (paid DLC on Steam, planned) makes
read-along books from an EPUB + its audiobook with Whisper; BookManager
moves books between machines and streams them. THE BUILDER'S PUBLIC NAME
IS "Creator" (owner 2026-11-30 07:31: "new title for Builder -
interchangable except when displayed in apps"): what users read says
Creator; the program, folders and identifiers stay EpubBuilder; the
texts that name it are changed when the owner says ("No rush over the
title, just a note").

Related repositories (each with its own CLAUDE.md): WhisperBooks/ReaderTVOS
(the Apple TV reader, Swift - session 20), WhisperBooks/TWhisper
(whisper.cpp for Delphi), WhisperBooks/whisper-dev (whisper.cpp builds,
1.9.6; branches 1.9.5 / 1.9.6), G3DGames/TFFMpegAPI and ffmpeg-dev
(FFmpeg), G3DGames/TSteamAPI (Steamworks; the owner's copy is
..\Steamworks).

Rendering: NATIVE WITH SKIA (TEpubView draws lib/Epub.Layout's model).
lib/ compiles with Delphi AND FPC (keep compiler differences in small
{$ifdef FPC} branches); Skia only in fmx/.

### Layout
- `lib/` - framework-free (no FMX / VCL / LCL ever): Epub.Zip
  (EpubStreamOpener hook for Android content:// books), Epub.Xml
  (source positions), Epub.Css, Epub.Layout (THE ONE WALKER: words and
  blocks; never split words anywhere else), Epub.Book (TEpubBook:
  package, overlays, words, CreateHeader, the index SaveIndex /
  CreateIndexed version 3, LayoutCache), Epub.Writer (TEpubWriter:
  media overlays, spans inserted into the source, EPUB 2 -> 3, chapter
  marks, SetCover, written to .tmp then renamed), Epub.Mobi (MOBI ->
  EPUB 3), Epub.Components (TCustomEpub, Adopt).
- `fmx/` - Epub.FMX (TEpubUnum), Epub.FMX.View (TEpubView: lazy layout,
  ShowPreview, DragScroll, fling, two highlights, ChapterBreaks,
  progress footer, one font provider per view - the Linux hang fix),
  Epub.FMX.Reg.
- `packages/` - EpubUnum, EpubUnumFMX (requires Skia.Package.RTL / FMX),
  dclEpubUnumFMX. Group order: runtime, FMX runtime, design, programs.
- `demos/EpubReader` - the reader (desktop, Steam Deck / Big Picture,
  Android phone / tablet / TV, iOS): uMain (everything), uPlayer
  (TReaderPlayer) + uPlayerFFmpeg / uPlayerAndroid (MediaPlayer, JNI) /
  uPlayerIOS (AVPlayer by raw ids), uPadMenu (shared with EpubBuilder),
  uReaderInput (GENERATED), uBookImport (Android SAF folders, PhoneName,
  KeepScreenOn, WifiAwake, IsTelevision), uBookPrep (background
  preparation thread), uBookStore (storage budget), uStreamBook
  (bookmanager://ID/path books read by blocks; since zip 471 the web
  libraries' library://public/path by HTTPS ranges), uLicences; uMain's plain
  routines since zip 416: uReaderFiles (folders, SettingsFile,
  BookIndexFile, TempNameFor / ReplaceWith / SaveWhole, OpenBookIndexed,
  AudioInBook, SameBook, BuilderOutputFolder), uChapters (TChapterList,
  MakeChapters, Save / LoadChaptersFile, BookPrepared, PrepareBook),
  uReaderCovers (CoverFile, EnsureCover, SaveCoverFrom, COVER_ASPECT),
  uOpenWith (RegisterOpenWith), uReaderUtil (TouchBuild, MenuLayout,
  LibraryTitle, sort keys, EndsPhrase, FindKey, LogWifi,
  CleanManagerHost, LogFontProbe); since zip 420 uReaderSettings
  (TRecentBook, TLibrarySort, THighlightUnit, LIBRARY_MAX, the KEYS,
  TReaderSettings + Read / WriteReaderSettings = EpubReader.json,
  SetBookMeta, LibraryOrderOf, RecentIndexOf); since zip 427
  uReaderStreams (TReaderStreams: the streaming finder, the watcher,
  Look = StreamLook, STREAM_LOOK_MS; the form's FStreams); since zip
  430 uReaderLink (TReaderLink: the link server and its finder, the
  panel's state, IOS_BROADCAST; the form's FReaderLink, kept for the
  form's life).
- `demos/EpubBuilder` - uBuilder (window, queue, Big Picture pad flow,
  benchmarks, link server), uCalibration (calibration on the clearest
  120 s of a reference text, diagnostics), uHistory (build history and
  estimates), uModels (catalogue, downloads, Core ML encoders),
  uCovers / uCoverPick, uBenchProgress, uMacWindow, EpubBuilder.sh.
- `demos/BookManager` - uManager (window, tabs, Send to phone, serves
  its books to readers), uTransfers (worker, poller), uRoute.
- `demos/EpubConsole` - the command-line tool (--words, --overlay ...).
- `demos/common` - uLink (UDP discovery 47820, HTTP 47821-47830,
  pairing, /books /book /slice /upload /bye, TLinkFinder.Watch for typed
  addresses), uLinkSite (link.epubunum.com client), uDebugLog, uVersion,
  uMachine, uEpubUnum (shared folders), uProgressFrame ("Opening book" /
  "Adding books" frames), uSteam / uSteamPad / uSteamBoard, uWebBoard,
  uGpuPower, uInhibit (keep awake, Game Mode sleep), uQuitSignal,
  uRedraw, uCards (memory cards).
- `tools/` - pasdoc_check, project_check, gen_projects, gen_reader_input
  (needs TSteamAPI's gen_input_mapping.py), deploy_redist (--platform,
  --skip-rocm, --skip-cuda, --media-only), redist.sh / redist.bat,
  postbuild.bat, buildstamp.bat, steam_stage.py, make_icons.py,
  make_ios_icons.py (zip 478: the iPhone / iPad icons in the Apple TV's
  design, demos/EpubReader/ios/<class>.png), render_remote.py (zip 502:
  run BY BLENDER - a TV remote's model, one PNG per button pressed),
  test_leaderboard.py, test_link.py. (make_bookmanager_icon.py is
  replaced by make_icons.py: to delete.)
- `notes/Building-distributions.md` (how every library and file of a
  distribution is made - keep in step), `notes/Windows-on-Arm.md`,
  `notes/Link-protocol.md` (zip 458: BookManager's link as the readers
  speak it - the tvOS reader's reference; KEEP IN STEP with uLink,
  uBonjour, uStreamBook, uReaderStreams, uReaderLink),
  `notes/Vega.md` (zip 532: Vega OS - the devices, the decision, the SDK
  on the Mac, Developer Mode, the stick by TCP/IP, what a Vega reader
  needs read in Amazon's docs first). OWED (owner 21:34 "I really should
  have a TVOS one too"): notes/tvOS.md - the Apple TV reader's notes.
- `art/remotes/` - the TV remotes' 3D models (the owner's, CC0; its
  README has each model's buttons and coordinates).
- `media/` - the reference texts (A Scandal in Bohemia = calibration and
  the Short benchmark, A Christmas Carol = Long; the .m4b git-ignored).
- `web/` - www, leaderboard, link (see above).

### Folders the programs use
- Shared: Documents/EpubUnum (Books, Audio, Transcribed, Covers, Queues)
  and one settings folder EpubUnum (%APPDATA% / ~/Library/Application
  Support / ~/.config), uEpubUnum. Steam builds: Books beside the program
  (on the Mac beside the .app).
- Android: everything in Android/data/com.epubunum.reader/files/EpubUnum
  (Books, index, covers, EpubReader.json, EpubReader-debug.log + .old).
  Books folders chosen by the user are read in place (SAF tree).
- iOS: books anywhere in the app's Documents (Files / Finder); the log
  in Library/Application Support/EpubUnum.
- Debug logs: <program>-debug.log beside the settings, the run before as
  .old; capped at 8 MB.

### Platform notes
- LINUX / STEAM RUNTIME 3: the .sh launchers (ICU, FreeType 2.11 beside
  the program first - SLR 3's FreeType crashes Skia, DISABLE_GAMESCOPE_WSI
  for the builder, ROCm hidden when there are no kernels for the GPU);
  FmxLinuxGtkGlobal in the .dpr; FMX's TMainMenu shows first letters
  only on GTK, so the reader draws a TMenuBar; gamescope needs the
  window redrawn after display sleep (uRedraw). In Game Mode Steam's
  sleep is let through (logind delay) and the builder pauses for it.
- macOS: App Nap slowed builds with the display off (NSProcessInfo
  activity under Power = Fastest); Big Picture full screen through Cocoa
  (uMacWindow); the owner codesigns.
- ANDROID: package com.epubunum.reader (owner's manifest template in
  demos/EpubReader, LEANBACK_LAUNCHER + banner for TV,
  usesCleartextTraffic for BookManager's http). Release builds are signed
  with another key than the IDE's debug ones: switching means an
  uninstall (wipes the app's books, pairing, settings). Delphi's Android
  target SDK is below 37 today; at 37 ACCESS_LOCAL_NETWORK must be asked
  for or the link stops. The .dproj asks for permissions the reader does
  not use (location, camera, phone): trim before a store release.
- FIRE TV (owner 2026-11-30 10:50): a Fire TV Stick 4K (Fire OS)
  ordered, and an Amazon Ember 32" 2-Series TV with Fire TV (newest -
  Fire OS) at hand. Fire OS 8 = Android 11 (as the Shield), Fire OS 7 =
  Android 9. Set up: Settings > My Fire TV > About - click the name 7
  times; Developer options > ADB debugging; adb connect <IP>:5555. Its
  remote has a real Menu button (the Shield's is Settings) - the first
  log's "tv: remote key" lines; Your Apps shows the app (LEANBACK
  entry); the TV's small storage tests the 1 GiB kept free. FIRE OS IS
  32-BIT: the 2-Series TV's ro.product.cpu.abilist = "armeabi-v7a,
  armeabi" (2026-11-30 11:32; the 64-bit .apk: "does not support the
  selected target platform architecture") - every Fire TV needs the
  ANDROID 32-BIT build: EpubUnum and EpubUnumFMX built for Android
  32-bit, then EpubReader (Base_Android = Base_Android64's icons and
  splash, the TV banner deployed for both - zip 495). No TWhisper or
  FFmpegAPI on Android (uPlayer takes uPlayerAndroid). For the Play
  Store: the Android 64-bit target can generate both ABIs into one
  bundle (item 1d). THE LOG ON A FIRE TV: adb pull and run-as cat of
  Android/data are both "Permission denied" - since zip 496 every log
  line goes to logcat too (tag epubunum):
    cmd /c "adb -s <IP>:5555 logcat -d -v raw -s epubunum > C:\video\EpubReader-debug-ember32.log"
  (the 2-Series TV is 192.168.1.190).
- ANDROID TV (NVIDIA Shield P2897, Android 11): the Shield's "menu"
  button is its Settings button (Android keeps it): OK on the page opens
  the menu, Up from the library's top row too, OK held in the library.
  DPAD_CENTER / MENU are mapped through FMX's key mapping service.
- iOS (learnt in zips 403 - 410, keep):
  - APPLE APIs ARE CALLED BY RAW IDS THROUGH objc_msgSend (dlsym in
    /usr/lib/libobjc.A.dylib), NOT through Delphi's Objective-C bridge:
    through the bridge, and with CMTime by value, every AVPlayer seek
    raised an access violation try/except did not catch. A record over
    16 bytes is passed as a POINTER to a copy (AAPCS64 written out);
    times read by valueForKey: + NSValue getValue:size:; objects as
    Pointer, retained / released by message. Same for every other API
    with structs. A block with nothing captured = a GLOBAL block literal
    in a unit-level variable (isa _NSConcreteGlobalBlock, flags
    BLOCK_IS_GLOBAL); a CGSize / CGPoint by value = two Double arguments
    (zip 440, the lock screen's artwork).
  - Broadcast UDP needs Apple's multicast entitlement; unicast does not.
    Until the Local Network question is answered connections fail with
    "No route to host"; the question makes the app INACTIVE, so the link
    stops only at EnteredBackground (zip 410). Auto-lock would end a
    batch: idleTimerDisabled while the link panel is open.
  - A reinstall moves the app's container: the library drops the old
    path and finds the book again (its reading place is lost).
  - DEBUGGING through PAServer is broken: RUN WITHOUT DEBUGGING. "Can't
    connect to the Mac": restart PAServer (a reboot fixed it once).
  - Provisioning: Xcode's "iOS Team Provisioning Profile: *" PICKED in
    Project > Options > Deployment > Provisioning (Auto pointed at a
    deleted file). Bundle com.epubunum.reader, SDK iPhoneOS27.0, Mac mini
    M4 with PAServer.
  - The 12 iOS build warnings are the owner's global library path (BOSS
    entries), not the project.
  - Files to / from the iPad from the Mac (Finder's Files tab does not
    open the app's folders) - the device's id from `xcrun devicectl list
    devices`:
      xcrun devicectl device copy to --device <id> --domain-type appDataContainer --domain-identifier com.epubunum.reader --source <file> --destination Documents/<name>.epub
      xcrun devicectl device copy from --device <id> --domain-type appDataContainer --domain-identifier com.epubunum.reader --source "Library/Application Support/EpubUnum/EpubReader-debug.log" --destination ~/Desktop/EpubReader-debug.log
    (the log before the app is started again - each start begins a new
    one). The archive's session 18 handover has the owner's device id.

### How the link works (phones, TVs, iPad)
- THE READER STARTS IT: "Get books from BookManager" (main menu, the
  empty library's menu, the Folders menu; on an iPhone / iPad Select
  library > BookManager since zip 471); it runs only while its panel
  is open (TLinkServer on 47821+, TLinkFinder on 47820, screen kept on,
  low-latency Wi-Fi lock on Android). Ends at Cancel, Done, leaving the
  app, or BookManager's goodbye (POST /bye + a "bye" broadcast).
- BookManager: beacon every 2 s, asks to pair by itself when the chosen
  device is heard unpaired (6-digit code shown on the device); /books +
  /space every 20 s; EPUBs one at a time; the queue held while the
  device's link is off. Pairings persist (the reader's linkId /
  linkTokens; BookManager's [Paired]).
- STREAMING (a TV, and the iPad): BookManager serves its fetch folder to
  paired readers (/books, /book by 512 KB blocks, /slice with HTTP
  ranges for the audio; the token may come as ?token=). The reader's
  library lists them as bookmanager://ID/path, faint "Unavailable" when
  BookManager is away; the audio plays from /slice by URL.
- iOS (and the Apple TV): no UDP taken in (zip 438 - UDP reached the iPad
  13 - 40 s late); BookManager advertises itself by Bonjour
  (_epubunum._tcp, TXT app / id / v - uBonjour, zip 433) and the reader
  finds it so (zips 434 - 438: a new browse every 10 s while nothing has
  an address), or by a TYPED ADDRESS (Address... in the link panel, kept
  as "managerHost"); both are asked GET /info every 2 s (TLinkFinder.Watch)
  and the announcements go unicast to them.
- THE APPLE TV READER is WhisperBooks/ReaderTVOS (Swift, its own
  CLAUDE.md; built from notes/Link-protocol.md): streams only, as the
  iPad's streaming; paired and read on the owner's Apple TV 4K. Since
  its zip 37 it also reads the PUBLIC LIBRARY (notes/Link-protocol.md
  section 10): Select Library (BookManager / Public) replaces Get books
  from BookManager there; the iPhone / iPad reader has it since zip 471,
  Android (phone, tablet, TV) since zip 480 - and an Android PHONE
  streams BookManager's books since zip 480 too.
- Finding each other: usually 1 - 3 s; ~60 s on the first run of a
  freshly built BookManager.exe (Windows Defender / firewall suspected,
  not proved).

## Where it stands (2026-11-30 20:50, session 24 - THE FIXUPS: 1b first half in zip 531)

- 20:27 the owner: a book's identity = dc:identifier. Zip 531 keys its
  FILES by it (BookKey); zip 533 the library's matching (SameBookKey);
  532 = notes/Vega.md. NEXT: 1c, group 2 (the library) - after the
  Shield's log of 529 - 533. 21:34 the owner: "We've got Android to finish
  first" - Vega waits; ReaderVega's repository to be made by him.

- SESSION 24 (2026-11-30 19:23): the repository at 3196494 "Fixing
  Android UI" = zips to 528. Zip 529 = fixup 1a (FetchWhole) - built and
  LOGGED on the Shield (0.0.529, 20:14): right. Zip 530 = the library's
  cover frame yellow. 1b (a book's identity) ASKED at 20:25 - group 2
  waits for the answer.

- THE REPOSITORY: b5f420a "Fixing Android UI" = ZIPS TO 527, checked
  file by file at 19:14 ("sync + validate"): every file as the zips made
  it, pasdoc_check / project_check 0, EpubReader.dproj's 326 deploy
  entries all kept (the IDE re-ordered them; the owner's default
  Platform is Android64 now); 29602a7 untracked the Android 32-bit
  build's output (the reader's android\ icons still tracked). Zip 528 =
  this handover (not pushed at 19:15).
- SESSION 23 (2026-11-29 21:50 - 2026-11-30 19:15) brought Android to
  the iPad's and then mended what the Shield showed: Select library,
  Public and streaming on phones (480), Downloaded (483), the desktops'
  Select library (484 - 489), the Android 32-bit build for Fire TVs
  (495) and the log in logcat (496), the TV remotes' pictures (502 -
  510), Download to a card or drive (501, 511), the download's dialog
  with progress and Cancel (512 - 515), a download never sized ahead
  (516: Indy zero-filled the FAT stick first - 523 MB took 200 s, now
  ~50 - 76 s), missing books really checked (517), a book not opened
  said in words (518), the reader's own Android/data files read by path
  (519), the empty library = Select library's rows (520, 524, 525),
  the cover chosen kept (521), THE CODE AUDIT (522, notes/Code-audit.md)
  and its groups 3 (523, Say) and 1 (526, BookState), Remove the copy in
  Downloaded only (527). Each zip's section: archive/CLAUDE.002 (zips
  480 - 527).
- THE READERS - last built where:
  - Shield (Android 11, adb 192.168.1.60:5555): built and run through
    the session; the last LOG read was 0.0.519 (17:40) - 520 - 527 were
    run (screenshots, the owner's words) without a log read: their TO SEE
    lines are still owed a log (Next 2).
  - Pixel 10a: 0.0.489 (06:28). Fire TV Ember 32" 2-Series: the 32-bit
    build (495 - 496; archive). iPad: 478. Apple TV: ReaderTVOS 43.
  - Desktop EpubReader 2026-11-26; a Steam build not since session 18;
    EpubBuilder zip 354; BookManager: 459 known built - 473 (/books
    fields) and 516 (uLink's TLinkGrowStream) to be built: ask.
- LEARNT THIS SESSION (keep):
  - A USB stick on the Shield: FAT, no sparse files - a file sized ahead
    is written with zeros at the stick's ~5 MB/s before any byte (Indy's
    ReadStream sizes its target: TLinkGrowStream / TCountingStream ignore
    growing). Android's memory takes the first 100 - 170 MB at 50 - 160
    MB/s, then the stick's own speed. One FUSE service serves the
    built-in storage and the stick: covers from /storage/emulated took
    0.2 - 0.7 s each while the stick was written.
  - Android 11 lists the reader's own Android/data on a stick through a
    chosen books folder but will not open it that way (ENOENT after 20 s):
    those files are read by path (519).
  - A stick formatted by the Shield as DEVICE storage is the TV's own (not
    a drive to the reader); as removable it is "USB Drive".
  - Playing a BookManager book keeps a copy in the cache (zip 443): that
    is not "a copy on this device" to the user (527).
- WATCH: zip 513's freeze after a big download to the drive (14:17 - the
  window's thread suspected, on the stick) has not come back since 516.
- THE OWNER'S PRIORITY (2026-11-28 21:27): "a properly functioning
  application" before Learn to read; 17:42: "there is a LOT of redundant
  code" - the audit's groups, one zip each, are the work now.

## Next, in this order

1. THE FIXUPS - notes/Code-audit.md's groups, in its order, ONE ZIP EACH,
   no behaviour change unless said, the owner's Shield build (and its
   log) after each:
   a. DONE IN ZIP 529 (to build and log on the Shield) - GROUP 4 - ONE
      WHOLE-BOOK FETCH (uStreamBook): FetchWhole(ABook,
      ATarget, AOnBytes) from the cache's copy, BookManager's /book or a
      web library's ranges, used by TakeOffers' TakeOne, StreamCacheBook
      ("cache: keeping a copy" - so a big book's cache copy gets
      progress lines, stall logging and a cancel) and StreamDownloadBook;
      ONE counting, never-sized-ahead stream in uLink (TLinkGrowStream
      gains the count; uStreamBook's TCountingStream goes); ONE "a client
      for this book's BookManager" in place of four TLinkClient.Creates.
      notes/Link-protocol.md: only the routine's name. Risk medium.
   b. DONE IN ZIPS 531 (files) AND 533 (matching) - to build and log.
      ANSWERED 20:27 - dc:identifier (the file name when a book has
      none; the indexes and covers on devices re-keyed once). The catch:
      the index is opened BEFORE the book is read (OpenBookIndexed), so
      the id must be known from the file name first - TRecentBook keeps
      it (learnt at the first open / preparation), BookIndexFile /
      CoverFile take the id when known, the old MD5-of-name files moved
      over once; streamed books learn it from their first open (or later
      from /books - a protocol change, ReaderTVOS too). Two zips: the
      keys, then RehomeBooks / DropDoubleBooks / RecentIndexOf by id.
      WAS: A BOOK'S IDENTITY - the owner's decision BEFORE group 2 (the
      audit's group 6, = item 4c below, the lending library's need):
      today the FILE NAME keys the index, the covers' MD5, RehomeBooks,
      DropDoubleBooks and RecentIndexOf; the alternative is dc:identifier
      (with the file name when a book has none). Ask; write nothing
      until answered.
   c. FIRST HALF DONE IN ZIP 534 (ShowLibrary = RefreshBooks +
      DrawLibrary, no change, NO new unit - see notes/Code-audit.md);
      ZIP 535: RedrawLibrary (order, a book not opened) and no second
      listing when the app comes back in front within 3 s of one.
      LEFT OF GROUP 2: RefreshBooks' slow parts (ListBooksFolders' SAF
      queries, EnsureCover) off the window's thread - after the
      Shield's log of 534 - 535 shows where the time goes.
      WAS: GROUP 2 - THE LIBRARY: first uMain's split stage 4 (TLibraryView,
      a new unit - in the .dpr AND the .dproj: PULL FIRST, the IDE's
      Platform / Config lines as they are), NO change; then RefreshBooks
      (listing, re-homing, dropping - once per event: a start, a folder
      chosen, a download in, a library chosen, the app in front again;
      the slow parts off the window's thread) out of ShowLibrary, which
      only draws. Mends "the library shown twice / five times at a
      start" (Known, not done) and the slow covers during a download.
      Built for Android64, Android 32, iOS, Win64 and a Steam build.
      Risk higher: two zips.
   d. DONE IN ZIP 536 (TDownWatch list, DownDialogHide).
      WAS: GROUP 6 - the small ones left: one "download view" for the dialog
      (514) and the bar at the foot (512) (ShowStartMenu's old texts:
      done in 524).
   e. GROUP 5 - LAST, with the Steam Input work: keys turned into
      actions in one place (uReaderInput's tables), one dispatch by mode
      (FormKeyDown, TvKey, PadPress, PadMenuChoose - zip 217's open rule).
   OFFERED, NOT ANSWERED (19:10): a "Clear the cache" row under Book
   storage (the streaming copies of 443 - the budget keeps them now).
2. THE SHIELD'S LOGS OWED for 520 - 527 (each zip's TO SEE, archive):
   the empty box = Select library with Choose a books folder last;
   Downloaded faded when empty; the cover chooser's Back; the cover
   chosen kept after a download / removal; BookState's notes (Not there
   now, Not on the network, Not there any more); Remove the copy only in
   Downloaded. Then the PIXEL with today's zips (streaming on a phone,
   Download to on a phone, the touch menu's rows), and a FIRE TV with
   the 32-bit build of today's zips (its real Menu key: the empty box's
   Menu opens the main menu since 524). The Play Store when the owner
   says: the icons (make_icons.py's Android set or the Apple TV's
   design - ask), versionCode / versionName from the zip (1 / 1.0.0 -
   VerInfo_Keys Android64), the release key (an uninstall when
   switching), the unused permissions out (location, camera, phone),
   target SDK 37's ACCESS_LOCAL_NETWORK.
3. iOS, OPEN: TestFlight's processing result (the privacy manifest -
   above); before App Review: NSAllowsArbitraryLoads out (BookManager by
   IP and 127.0.0.1 need no ATS exception - an
   NSAppTransportSecurity key the IDE writes: find where it comes from),
   the launch image (still Delphi's FM_LaunchImage - the Apple TV's
   launch logo on navy), the store page (screenshots, privacy policy URL
   on www.epubunum.com, the public books' rights - Carol is Project
   Gutenberg #46). "Open in" (CFBundleDocumentTypes) - ask.
4. THE iOS READER vs THE APPLE TV'S, still to check (session 22 did a -
   b): c. a book's identity by dc:identifier (RecentIndexOf, the index's
   and covers' MD5 still key by FILE NAME - one entry per file name is how
   471's library and 474's download move a book between libraries); d. a
   re-made book (same name, another size) read again; e. a held Up / Down
   that does not move the sound does not restart it (ReaderTVOS zip 40).
5. THE PUBLIC LIBRARY'S SITE: library.epubunum.com (web/, Plesk PHP:
   library.json with "downloadable" / "streamable", counts by country
   only); WEB_LIBRARIES' ListUrl (uStreamBook) and the Apple TV's
   Libraries.directory change with it. The bucket and its address:
   archive/CLAUDE.002, zips 466 - 468, and ReaderTVOS's CLAUDE.md.
6. A BUILD OF EVERY OTHER READER and BookManager with today's zips (Win64
   desktop, a Steam build; the Mac when used) - the log first.
- Then the plan's order (owner 21:04): Android finished -> A VEGA
  READER (Fire TV Sticks) -> a headless BookManager -> Fire OS TVs ->
  Kindle Fire 8 last; the reader free + EpubBuilder a paid DLC on Steam.
- Later: BookManager's index sent ahead of a stream; family / local
  users; place sync through BookManager; a Storyteller interop test.
- AN IDEA (owner 2026-11-30 07:31): a BookManager on a Shield with
  storage, or on a RASPBERRY PI through FPC (wiki.freepascal.org/Skia:
  skia4delphi 6.1.0's sk4d for Win64 / macOS / Linux64 only, FPC 3.3.1,
  LCL controls - no aarch64 build, no FMX). Told: the Pi fits a HEADLESS
  BookManager (no Skia, no window; lib/ compiles with FPC already; uLink
  is the port - System.JSON and Indy -> fpjson and Indy for FPC or
  fphttpserver); a Pi READER needs an sk4d built for aarch64 and an LCL
  view and UI in place of fmx/ and uMain - a project of its own. A
  Shield as BookManager: the reader's link server exists on Android,
  but serving needs a foreground service.
- VEGA OS - FULL NOTES IN notes/Vega.md (zip 532; keep both in step).
  (owner 2026-11-30 10:56: "Make a note about vega os for
  future"): Amazon's Linux-based OS, first on the Fire TV Stick 4K
  SELECT (2025-10; the other Fire TVs - Stick 4K / 4K Plus / 4K Max, the
  2 / 4 Series and Omni TVs - stay Fire OS = Android). NOT ANDROID: no
  .apk, no sideloading; apps are React Native for Vega (TypeScript,
  React Native 0.72 - 0.83 by SDK 0.24) or web apps, native code only as
  C++ Turbo Modules; the Vega SDK + Vega Studio (a VS Code extension)
  run an app on a Vega stick in developer mode; the Amazon Appstore
  publishes. USB drives mount but are not usable for media yet. So the
  Delphi reader cannot run there: A VEGA READER = A NEW APP, as
  ReaderTVOS is - written from notes/Link-protocol.md, streaming
  (BookManager, Public) like the Apple TV's. lib/ through FPC as an
  aarch64 .so behind a C++ Turbo Module is possible in principle but
  saves only the EPUB parsing (the view is FMX + Skia). Decided: Fire OS
  first; Vega only if Amazon moves more devices to it.
  UPDATE 2026-11-30 20:44 (the owner: "Aargh - FireTV Stick is a Vega
  OS"): the Fire TV Stick 4K ordered is the 3rd gen (2026, AFTCR001,
  Vega OS 2.0) - Amazon: every Fire TV Stick from the 4K Select on runs
  Vega; the Stick HD (2026) too. FIRE OS STILL SOLD: Fire TV Stick 4K
  Max (2nd gen), Fire TV Cube, and the TVs with Fire TV built in (the
  Ember 32" 2-Series = Fire OS 8, our Fire OS test). Settings > My Fire
  TV > About: an OS version starting 1 or 2 = Vega. Told: return it for
  a 4K Max or a Cube; a Vega reader is a new app.
  DECIDED 2026-11-30 21:04 (owner: "This means after Android it'll be
  Vega"): A VEGA READER IS THE NEXT PLATFORM AFTER ANDROID - a new app
  and repository (as ReaderTVOS), written from notes/Link-protocol.md,
  streaming BookManager and Public as the Apple TV's does; the Vega
  stick he has is its test device (keep it). Before starting: read
  Amazon's Vega SDK docs (React Native for Vega, the media player for
  the book's audio by /slice, text layout and the word highlight,
  developer mode on the stick) - nothing assumed from memory.
  21:07 the owner: an OLDER Fire Stick (Fire OS - a second Fire OS test,
  likely 32-bit) is somewhere too; "limited Vega apps so a smaller pond
  to play in"; installing the Vega SDK on the Mac. Asked: SDK version,
  Vega Studio, the stick seen in developer mode, the repository's name
  (WhisperBooks/ReaderVega suggested).
  21:20 THE VEGA SDK on the Mac mini: Vega CLI 1.4.9, SDK 2.0.15159
  (main channel; components on the SN770 volume, vega/sdk), the Vega
  Virtual Device with it; VS Code not installed (Vega Studio skipped -
  the CLI is enough). The owner sets up WhisperBooks/ReaderVega after
  the stick is connected. DEVELOPER MODE (Amazon's Vega 2.0 page): on the
  stick Settings > My Fire TV > About > the device's name, centre button
  x7, Back, Developer options > Developer Mode > Continue (a 6-character
  code); on the Mac `vega devmode login` (browser, Allow), `vega devmode
  enable-device --code <code>`, the stick reboots; `vega device list`,
  `vega device shell`. Not listed: `adb kill-server` (an adb server
  conflicts), or by network `vega exec vda connect <IP>:5555` and
  `vega exec vda devices`.
  21:32 THE VEGA STICK CONNECTED by TCP/IP (Developer Options >
  Connection Mode > TCP/IP, port 5555): 192.168.1.225:5555 -
    vega exec vda connect 192.168.1.225:5555
    vega device list     (then vega device shell)
  (no adb on the Mac). Next: the owner makes WhisperBooks/ReaderVega;
  read the Vega docs (audio by URL with seeking, text + word highlight,
  the remote's keys) and give a plan before its first zip.
- 3D REMOTES (owner 2026-11-30 10:56: 3D models of the Fire TV, Shield
  and Siri remotes "would make for a nicer control display"): told -
  Android and FMX do 3D (TViewport3D / TModel3D load .obj, .dae, .ase;
  OpenGL ES), tvOS has SceneKit; advised PRE-RENDERED images instead
  (Blender: one picture per remote, the button lit per action) - the
  same look on every reader (Vega too), no 3D cost on a TV stick's small
  memory and GPU; the models' licences and the makers' trademark rules
  to check (Apple gives its remote's artwork in its design resources).
  STARTED IN ZIP 502: the owner's models (commissioned, CC0 - "This and
  the ones following are mine"), art/remotes/ and tools/render_remote.py
  (Blender: a PNG per button; all 13 right at zip 505; rendered on
  demand, not tracked - zip 506). Shown at each press on a TV (zip 507)
  and on the Remote page, a TV's Controls (509) - the Fire TV's on every TV for now;
  the Shield's and the Siri remote's models when they come (each its
  own button layout in the script; ReaderTVOS needs its own copy).
- LATER, BUT DESIGN FOR IT NOW - A LENDING LIBRARY (owner 2026-11-28
  12:41): a book's identity is not its file name (a title id and a copy
  id); BookManager the lending desk (rights, copies, loans in /books -
  "downloadable" / "streamable" of zip 473 are the first of these
  fields: owner 19:04 "more options may happen in future if
  restrictions are encountered"); the reader's TRecentBook gains rights,
  copy id, due date; a lent copyrighted book streamed only (downloadable
  never) or its copy is the loan; OPEN, THE OWNER'S: protection of a lent
  copy is a policy decision; the older-reader use overlaps Learn to read.

### Reminders for the owner
- THE MULTICAST ENTITLEMENT: the form
  developer.apple.com/contact/request/networking-multicast can be sent
  before alpha (give https://www.epubunum.com as the URL and say why).
  Granted, it needs an EXPLICIT App ID com.epubunum.reader with
  Multicast Networking, a profile made for it by hand, the entitlement
  in demos/EpubReader/Entitlement.TemplateiOS.xml and IOS_BROADCAST =
  True in uReaderLink (uMain's until zip 430). A request has been refused with "use Bonjour instead".
- Before App Store review: Delphi's unused usage strings are out (zip
  478); NSAllowsArbitraryLoads (written by the IDE) still to go.
- Before anything goes on a store page under a feature name ("Recito" is
  the favourite, archive: "A NAME FOR THE FEATURE"): the UK IPO search,
  classes 9 and 41.

### Open, the owner's to decide or answer
- ABOUT_COPYRIGHT is a placeholder; the repository has no licence file;
  Skia4Delphi's exact copyright line to check; Android libraries' Apache
  2.0 given as a notice, not the full text.
- The .dproj version info: iOS is 0.0.N / N since zip 478 (set by the
  zip before an upload); Android (1 / 1.0.0) and Windows (1.0.0.0) not yet.
- The reader's page keys under the Steam Input rule (zip 217).
- Offered, not taken up: the ISBN lookup (Open Library); a "remove from
  library" on the phone; a narrower indent in a narrow column; the
  Defender exclusion test; the website's boards inside the program;
  names on the leaderboard (three tiers, archive zip 284); one speed for
  listening and another for read-along.

### Known, not done
- The desktop copies a book's audio out at the first Play (FFmpeg's
  subfile protocol could play it in place); "library: layout" 50 times
  in a row on the desktop.
- Compressed audio inside a book is copied out in the window's thread
  (phones).
- The library is shown twice per book received (the start's second
  showing: gone in zip 535).
- gen_projects.py writes no Android64 group.
- EpubBuilder still calls EpubUnumMove.
- The calibration log says "no graphics card here could run it" when
  the CPU is simply fastest (Mac).
- uInhibit takes desktop Big Picture (SteamGamepadUI=1) for Game Mode.
- TWhisper's aligner front / back edges (a lone match at the book's
  edges; archive Later tests 6).

## Session 19 (2026-11-28 09:58 - 16:17)
- Zips 409 - 457 (the typed address, uMain's split stages 1 - 3b,
  Bonjour, the lock screen, streaming copies and offers, Remove the copy,
  the touch library and its menu, BookManager's "device"): their sections
  are in `archive/CLAUDE.002` (412 - 430 moved in zip 448, 431 - 457 in
  zip 464; `grep -n "## Zip 443" archive/CLAUDE.002`).

## Session 21 (2026-11-29 10:58 - 13:55)
- The Apple TV's session (ReaderTVOS zips 35 - 42). Here: 467 - 468
  (the library's domain, r2.dev off), 469 (what the TVOS work owed).
  The Gutenberg <div id> question (owner 13:45): the Delphi readers are
  not affected - TEpubView lights the unit's text range from its first
  word to its last (Skia's GetRectsForRange), not by element ids.

## Session 20 (2026-11-28 16:20 - 21:33) and zips 458 - 470
- The link protocol note for the Apple TV (458), BookManager chooses the
  device linking (459), autoplay (460 - 461), the sentence default (462),
  Play in the background (463), the handovers (464 - 465), the public
  library's bucket and domain (466 - 468), the Apple TV's notes (469),
  the iOS handover (470): their sections are in `archive/CLAUDE.002`
  (moved in zip 479; `grep -n "## Zip 460" archive/CLAUDE.002`).

## Session 22 (2026-11-29 18:11 - 21:46) - the iOS reader to the Apple TV's
- Select library and the Public library (471), its audio by the reader's
  own /slice (472), "downloadable" / "streamable" (473), Download book
  (474), the "Downloaded" label (475), tap / hold in the library (476),
  the link panel closing itself (477), the App Store build (478), the
  handover (479): their sections are in `archive/CLAUDE.002` (moved in
  zip 492; `grep -n "## Zip 474" archive/CLAUDE.002`).

## Session 23 (2026-11-29 21:50 - 2026-11-30 19:15) - Android to the iPad's, then the fixups
- 21:50 the owner: "Android Phone + TV need the new stuff on iOS now";
  "Reader". The repository at 228b2fa "iOS Store Submitted" (version
  479: zips to 479 in). Asked, answered: (1) a phone STREAMS BookManager's
  books as the iPad does; (2) Select library replaces only Get books from
  BookManager (Books folders stays); (3) the Pixel / Shield not built
  with 459 - 479 yet - write the zip anyway.

## Zips 480 - 489 (2026-11-29 21:50 - 2026-11-30 06:10)
- Select library, Public and streaming on Android (480), the
  "Downloaded" label (481 - 482), the Downloaded library (483), the
  desktops' Select library, Public, pairing and streaming (484 - 489):
  their sections are in `archive/CLAUDE.002` (moved in zip 501; `grep -n
  "## Zip 483" archive/CLAUDE.002`).

- 06:12 - 06:25 the owner: "Are we set up for multiple BookManagers on
  local network?" - told: each pairs and streams (a tree per BookManager
  id, tokens per name), but all show as ONE "BookManager" library and a
  file name in two of them is one entry. The owner: "fine for now" -
  "Multiple BookManagers will have to wait as I'll need to build
  libraries". Back to Android.
- 06:28 THE PIXEL, 0.0.489 (Android 17): Public's list by HTTPS (item 1c
  of Next - works; 14 s after asked, the same second BookManager was
  first heard - Wi-Fi coming up); Carol played through 127.0.0.1:47840 by
  MediaPlayer (item 1b - works; open 1.3 s), its 87 MB copy kept in 2.1 s.
  The debugger's signal at closing (Exception Object Address 0x0) came
  after "app: left - place and settings saved" - Android ending the
  process; harmless.
- 06:40 THE SHIELD, 0.0.489 (adb over the network, 192.168.1.60:5555):
  "none chosen yet ... Downloaded shown" (its 30 books on the memory card
  720D-25F6 kept in view); BookManager heard in 2 s, 12 books; OK held =
  the menu; Select library > Public: list in 0.7 s, both books, covers,
  prepared; > BookManager: EMPTY, the "No books yet" box stayed - the
  owner 06:44: "Yes, books are duplicated. After selecting BookManager
  though and it finding nothing new it just stayed open on the Library
  selection dialog". He is putting books on new SD cards and spreading
  them over machines for tests. Not tried on the Shield yet: a Public
  book played, Download book, a BookManager book played.

## Zips 490 - 501 (2026-11-30 06:48 - 12:41)
- The empty library's box (490), a download's log line (491), a card or
  drive taken out keeps its books (492), books folders kept writable
  (493), notes - Vega OS, Fire TVs, 3D remotes (494), the Android 32-bit
  build for Fire TVs (495), the log in logcat (496), a downloaded book's
  cache copy dropped (497), a TV remote on the page as the Apple TV's
  (498 - 500: Up / Down a paragraph), Select library's rows alone (499),
  Download to (501): their sections are in `archive/CLAUDE.002` (moved in
  zip 512; `grep -n "## Zip 498" archive/CLAUDE.002`).

## Zips 502 - 511 (2026-11-30 12:41 - 14:05)
- The Fire TV remote's model and render_remote.py (502 - 505: all 13
  pictures right), the pictures git-ignored (506), a TV shows the
  remote's picture at each press (507 - 508: the .dproj's deployment,
  Android 32-bit output ignored), the Remote page (509 - 510), Download to
  names a card or drive as Android does (511): their sections are in
  `archive/CLAUDE.002` (moved in zip 518; `grep -n "## Zip 507"
  archive/CLAUDE.002`).

## Zips 512 - 527 (2026-11-30 14:05 - 19:10)
- The download's bar (512), Play / Pause first in the page's menu
  (513), the download's dialog with Cancel (514 - 515), never sized
  ahead (516), books really checked (517 - 519), the empty library and
  the cover chosen (520 - 521), the code audit (522), Say (523), the
  empty library = Select library and the cover chooser's Back (524 -
  525), BookState (526), Remove the copy in Downloaded only (527): their
  sections - with the owner's words and the Shield's numbers - are in
  `archive/CLAUDE.002` (moved in zip 528; `grep -n "## Zip 516"
  archive/CLAUDE.002`).
- 19:14 the owner: "sync + validate" - b5f420a = zips to 527 (above).
- 19:15 the owner: "write handover with next lot of fixups listed as
  next".

## Zip 528 (on top of zip 527): the handover - session 23's state, the fixups next
NO PACKAGE REBUILD; no .dproj; NO CODE CHANGED. Files: CLAUDE.md,
archive/CLAUDE.002, demos/common/uVersion.pas (528).
- CLAUDE.md: Where it stands (19:15) and Next (1 = the audit's fixups
  4, identity, 2, 6, 5; 2 = the logs owed and the other Android
  devices; the old 2 - 5 now 3 - 6; the old 6 - uMain's split stage 4 -
  is 1c); zip sections 512 - 527 moved to archive/CLAUDE.002.

## Session 24 (2026-11-30 19:23 - )
- 19:23 the owner: "continue" - Next 1a.

## Zip 529 (on top of zip 528): ONE WHOLE-BOOK FETCH (the audit's group 4)
NO PACKAGE REBUILD; no .dproj. Files: demos/EpubReader/src/uStreamBook.pas,
demos/common/uLink.pas, demos/common/uVersion.pas (529),
notes/Link-protocol.md, notes/Code-audit.md, CLAUDE.md.
- uStreamBook: FetchWhole(ABook, ATarget, AKey) - the cache's copy, a
  web library's ranges or BookManager's /book into a .part, put in place
  when whole - used by TakeOffers' TakeOne, StreamCacheBook and
  StreamDownloadBook (their three copies of it gone). Every fetch has a
  TDownState in DownloadParts (Title = its log lines' start; keys: the
  book / CACHE_KEY + book / OFFER_KEY + book; NewDownState, FetchBegin,
  FetchEnd), so DownloadBytes logs all three. ServerClient(AServer): the
  one TLinkClient.Create of the reader's (StreamRefresh, TakeOffers,
  FetchWhole); TakeOffers lost its client-name parameter.
- uLink: TLinkGrowStream moved to the interface, counts its bytes and
  tells them (AStart, AOnBytes); uStreamBook's TCountingStream gone
  (WebDownload uses TLinkGrowStream). BookManager and EpubBuilder
  compile uLink: unchanged for them (Download passes F.Size as the start).
- BEHAVIOUR, NEW: "cache: Carol.epub - N of M MB after T s (X MB/s)"
  lines while a cache copy is fetched (none before), "stream: <file> -
  ..." while an offer is taken; an OFFER with a copy in the cache is
  copied from it, not fetched again; an offer whose BookManager has gone
  from the list meanwhile fails "its BookManager is not on the network
  now" (was: tried at its old address); a reader with no name yet calls
  itself "EpubReader" for a cache copy / download too (was '').
- TO SEE on the Shield (the log): Download book from BookManager and
  from Public as at 516 (progress lines, Cancel, the .part gone);
  Play a BookManager book not yet copied: "cache: keeping a copy",
  then "cache: <file> - N of M MB" lines and "kept here"; Send from
  BookManager's Reader tab to the Shield: "stream: <file> - ..." and
  "taken in".

- 20:18 THE SHIELD, 0.0.529 (built 20:13): Download book from
  BookManager (Foundation, 489 MB, to the USB stick: 38.6 s, a line
  every ~49 MB, 61 MB/s falling to 15 MB/s - the stick's speed) and from
  Public (Carol, 87 MB: 0.5 s - its cache copy dropped after); an OFFER
  (Foundation and Empire, 523 MB, to the built-in storage) logged
  "stream: ... - N of 523 MB" and was taken in 9.5 s. Not tried: Cancel,
  a cache copy (a BookManager book played with no copy yet) - still TO
  SEE. The library is still listed 2 - 3 times per event (group 2).
- 20:18 the owner: "While doing the next one change the Highlight colour
  to Yellow - it often clashes with the books border ATM".

## Zip 530 (on top of zip 529): the chosen cover's frame yellow
NO PACKAGE REBUILD; no .dproj. Files: demos/EpubReader/src/uMain.pas,
demos/common/uVersion.pas (530), CLAUDE.md.
- uMain: COVER_SEL_COLOR = $FFFFD400 (yellow) for recCoverSel's stroke
  in ShowCoverSelection - it was View1.TextColor (white in dark mode,
  black in light), the colour of many covers' own borders. Light and dark
  the same. The page's word / unit highlights are not changed.
- TO SEE: the library on the Shield (dark and light) - the frame yellow
  round the chosen cover, moving with Left / Right / Up / Down.

- 20:24 the owner: "next" - 1b, its first zip.

## Zip 531 (on top of zip 530): a book's files kept by its identity (1b, first half)
NO PACKAGE REBUILD; no .dproj. Files: demos/EpubReader/src/uReaderFiles.pas,
uReaderCovers.pas, uReaderSettings.pas, uMain.pas,
demos/common/uVersion.pas (531), notes/Code-audit.md, CLAUDE.md.
- uReaderFiles: BookKey(AName) = 'id:' + BookIdOf (dc:identifier + '|'
  + title, lower case - the title because some books share a made-up
  identifier) once LearnBookId has been told it for the FILE NAME, else
  the file name in lower case (as before). BookIndexFile (and so the
  chapters and page layouts beside it) and CoverFile (uReaderCovers) are
  MD5(BookKey) - unchanged for a book whose id is not known. The
  identities: a dictionary under a lock (the preparation and the scan
  threads ask too). LearnBookId(AName, AId, AMove) renames the file
  name's files (index\<md5>.* - .euix, .chapters.json, .N.eul - and
  covers\<md5>.png) to the identity's ONCE (a .tmp, or one there by the
  identity already, left), logging "library: <file> - kept by its
  identifier now (N file(s) renamed ...)"; IndexFolder / CoversFolder.
- uReaderSettings: TRecentBook.Id (settings key "id"); SetBookMeta sets
  it and calls LearnBookId - so it is learnt wherever a package is read:
  a book added (AddScanned, ScanRead's thread), the details pass, an
  open (RememberBook). uMain: LoadSettings tells LearnBookId the kept
  ids without renaming; RememberBook points the open book's
  LayoutCache at the new key (its index / chapters were read by the old
  one just before).
- A book on the device from before learns its id the FIRST TIME IT IS
  OPENED (or added again); until then it is kept by its file name, as
  before. No pass reads every book's package for it (the details pass
  runs only for a library in another order) - zip 532 or group 2 may add
  one off the window's thread.
- Not changed yet (zip 532): RehomeBooks, DropDoubleBooks, RecentIndexOf
  and uMain 5842 still match by file name; uStreamBook's cache copies
  stay by address.
- TO SEE on the Shield: open a book read before - "library: <file> -
  kept by its identifier now (N file(s) renamed ...)" once (not at its
  next open), opened "from its index" both times, its chapters and
  cover kept; a new book from BookManager / Public: no rename line (its
  files are made by the identity); the store line at a start counts the
  same books.

- 20:44 - 21:32 the owner: the Fire TV Stick is Vega; Vega after
  Android; the Vega SDK installed on the Mac; the stick in Developer
  Mode and connected by TCP/IP (the VEGA OS item above).
- 21:34 the owner: "make full notes in notes/Vega.md (I really should
  have a TVOS one too) We've got Android to finish first".

## Zip 532 (on top of zip 531): notes/Vega.md
NO PACKAGE REBUILD; no .dproj; NO CODE CHANGED. Files: notes/Vega.md
(new), demos/common/uVersion.pas (532), CLAUDE.md.
- notes/Vega.md: what Vega is; which Fire TVs run it (every stick from
  the 4K Select on) and which stay Fire OS; the owner's devices; the
  decision (Vega after Android, ReaderVega a new app from
  notes/Link-protocol.md); the SDK on the Mac (CLI 1.4.9, SDK 2.0.15159
  on the SN770, the Virtual Device, telemetry); Developer Mode; the
  stick by TCP/IP (192.168.1.225:5555); NINE THINGS TO READ in Amazon's
  Vega 2.0 docs before ReaderVega's first zip (the app, cleartext HTTP
  to the LAN, finding BookManager, a ZIP over ranges, the audio by URL,
  the page and the highlight, the remote, storage, the store); sources.
- CLAUDE.md: notes/Vega.md in the layout; the Vega item points at it;
  notes/tvOS.md owed; the next code zip (identity matching) is 533.

- 21:39 the owner: "Next" - 1b's second zip.

## Zip 533 (on top of zip 532): the library matches a book by its identity (1b, second half)
NO PACKAGE REBUILD; no .dproj. Files: demos/EpubReader/src/uReaderFiles.pas,
uReaderSettings.pas, uMain.pas, demos/common/uVersion.pas (533),
notes/Code-audit.md, CLAUDE.md.
- uReaderFiles: SameBookKey(A, B) = BookKey(A) = BookKey(B) (the
  identity once known for each file name, else the file name).
- Now by it: RecentIndexOf (uReaderSettings - so RecentIndex, AddScanned's
  "never twice", the scan batch's insert, Consider's "already in the
  library"), DropDoubleBooks, RehomeBooks (Best keyed by BookKey; its
  open-book test), Consider's open-book test, StreamTwinOf, Remove the
  copy's open-book test.
- Left BY FILE NAME on purpose: FSeen (the books taken off - kept in the
  settings by name), the scan queue's checks (a file under another name
  must still be read once to learn its identity), the cover chosen kept
  across a re-show (WasName), uStreamBook's cache copies (by address).
- BEHAVIOUR, NEW: two FILES of one book (the same dc:identifier and
  title) under different names are ONE library entry once both have been
  read (a copy in Books and one on the card, "Foundation (2).epub" ...):
  the second is not added, or DropDoubleBooks takes the later entry out
  ("library: N double(s) taken out"); RehomeBooks moves an entry to the
  other file as it did for the same name. Before an identity is known
  (a book not opened / added since 531) it is matched by name, as before.
- TO SEE on the Shield: the 531 lines (rename once, "from its index");
  a book copied under ANOTHER NAME into a books folder shows once, not
  twice; Download book from BookManager / Public still moves the entry
  to the device's copy ("now read from another copy"); Remove the copy
  goes back to BookManager's.

- 21:47 the owner: "next (didn't crash)" - 533 built and run.

## Zip 534 (on top of zip 533): ShowLibrary split into RefreshBooks and DrawLibrary (group 2, first half)
NO PACKAGE REBUILD; no .dproj. Files: demos/EpubReader/src/uMain.pas,
demos/common/uVersion.pas (534), notes/Code-audit.md, CLAUDE.md.
- uMain: ShowLibrary keeps its start (the "library: showing" line, the
  cover chosen and its book's name taken, StopPlaying, the contents
  panel hidden, RememberBook) and calls RefreshBooks (DropDoubleBooks;
  a phone / TV: ListBooksFolders, RehomeBooks, DropMissingBooks; a
  desktop: WebLook, ListBooksFolders; ScanTranscribed; EnsureLibraryMeta
  for an order other than Recent) then DrawLibrary(WasSel, WasName)
  (everything after, as it was). The only move: EnsureLibraryMeta now
  runs before the old covers are freed instead of after - it reads
  packages, not covers.
- NO new unit: TLibraryView (uMain's split stage 4) would take the
  drawing's sixteen form fields / controls and a dozen
  form methods with it - a .dproj change
  for nothing the owner sees. Kept in uMain.
- NO BEHAVIOUR CHANGE; the log reads as before.
- TO SEE on the Shield: the library as before (start, Select library,
  a download in, a book opened and Back).

- 21:54 the owner: "Next".

## Zip 535 (on top of zip 534): the library drawn without listing where nothing changed
NO PACKAGE REBUILD; no .dproj. Files: demos/EpubReader/src/uMain.pas,
demos/common/uVersion.pas (535), notes/Code-audit.md, CLAUDE.md.
- uMain: RedrawLibrary - the cover chosen taken, EnsureLibraryMeta for
  an order other than Recent, DrawLibrary; no StopPlaying, no
  RememberBook, nothing listed; logs "library: drawn again (nothing
  listed anew)". Used by SetLibrarySort (a new order) and tmLibraryTimer
  (a touched book not opened after all - its covers' 0.25 fade undone).
- FLibraryRefreshed (RefreshBooks' tick) and LIBRARY_FRESH_MS = 3000:
  AppEvent's BecameActive lists the books again only when the last
  listing is older than that - "library: listed N ms ago - not again"
  (the Shield's start: "window ready" showing at 11.844, the second at
  12.497 after "app: in front again").
- The other ShowLibrary calls are left - each is an event that changes
  the books (a folder chosen / taken off, a library chosen, a download
  in, an offer taken, BookManager's list, a book failed, the start).
- TO SEE on the Shield: at a start ONE "library: showing" before
  BookManager is heard, then "app: in front again" + "listed N ms ago -
  not again"; leaving the app (Home) and coming back after 3 s lists
  again; a change of order (Desktop / phone menu) = "drawn again".

- 22:03 the owner: "next" (no log of 534 - 535 yet: group 2's last
  part waits for it) - group 6.

## Zip 536 (on top of zip 535): the download's dialog and bar from one list (group 6)
NO PACKAGE REBUILD; no .dproj. Files: demos/EpubReader/src/uMain.pas,
demos/common/uVersion.pas (536), notes/Code-audit.md, CLAUDE.md.
- uMain: TDownWatch (Book, Title, Place) and FDownWatches in place of
  FDownBooks / FDownTitles / FDownPlaces (three lists kept in step by
  hand in DownloadWatch / DownloadUnwatch / DownTimerTimer);
  DownDialogHide(AWhy) - Finish, FDownFrameBook cleared, the bar brought
  up to date - used by FormKeyDown's Back on the dialog and by
  DownloadUnwatch when the dialog's own download ends.
- NO BEHAVIOUR CHANGE; the log lines the same.
- TO SEE on the Shield: Download book - the dialog, Back (the bar at the
  foot), a second download, Cancel in the dialog, both ending.

- 22:08 THE SHIELD, 0.0.536 (built 22:05): ONE "library: showing" at
  the start, then "app: in front again" + "listed 506 ms ago - not again"
  (535 right). Where the time goes in a showing: the USB drive's folder
  listed in 150 - 183 ms, the covers drawn in ~290 ms (19.203 -> 19.496)
  - about 0.5 s on the window's thread per showing; BookManager heard
  (20.698 "its books not listed yet") and its list (21.231) = TWO
  showings 0.5 s apart. Download book x2 to the USB drive (Forward the
  Foundation 846 MB in 80.3 s; The Dark Forest 632 MB alongside),
  Back on the dialog -> the bar, Cancel -> "cancel asked for at 65 of
  632 MB", "not downloaded - cancelled" (536 right). The "18.7 s after
  Cancel" was the IDE stopped on EDownloadCancelled (the owner: "got an
  IDE exception for Cancel which I hadn't set to ignore") - not the
  fetching. Not tried: a book from before opened (531's rename line), a
  new order ("drawn again").
- Told: moving the listing off the window's thread would save ~0.15 s a
  showing - not worth the risk now; better: BookManager's "heard, not
  listed yet" showing skipped when its list is asked for at once (one
  showing in place of two) - offered as zip 537. Add EDownloadCancelled
  (and ELinkCancelled) to the IDE's ignored exceptions.

- 22:11 the owner: "continue" - zip 537.

## Zip 537 (on top of zip 536): one library showing when BookManager is heard
NO PACKAGE REBUILD; no .dproj. Files: demos/EpubReader/src/uStreamBook.pas,
uMain.pas, demos/common/uVersion.pas (537), notes/Link-protocol.md,
CLAUDE.md.
- uStreamBook: StreamListing(ATree) - the BookManager has been heard (a
  port), has not answered since, and its list is being asked for (a
  BookManager just come; not one gone with a call still out).
- uMain StreamUpChanged: PrepList as before; then, when any BookManager
  tree is StreamListing, no showing now - "library: <name> heard -
  shown when its list comes"; the list's answer shows it
  (StreamRefresh's first answer always tells, zip 431). Otherwise as
  before (a BookManager gone: shown at once, its books faint).
- Left: a BookManager heard whose list then FAILS shows nothing new -
  its books stay faint, as they were (they could not be read anyway).
- TO SEE on the Shield: at a start "stream: ... is on the network",
  "library: BookManager on MONSTER heard - shown when its list comes",
  "has 12 book(s)", ONE "library: showing" (was two 0.5 s apart);
  BookManager closed - its books faint at once.

Last number used: 537
