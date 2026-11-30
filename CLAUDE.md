# CLAUDE.md - working rules for this repository

Read README.md first, then this file. Keep both up to date with every
change. The rules follow TWhisper's and TFFMpegAPI's CLAUDE.md (same
owner, same conventions); where this file is silent, theirs apply.

THE HISTORY IS IN `archive/CLAUDE.001`: every zip's section from 01 to
411 (the owner's words, what was measured, what went wrong), the
handovers of sessions 7 - 18 and the plans parked on the way; zips 412 -
489 are in `archive/CLAUDE.002`. It is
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
  uBonjour, uStreamBook, uReaderStreams, uReaderLink).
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

## Where it stands (2026-11-29 21:46, end of session 22 - NEXT SESSION: ANDROID)

- SESSION 22 (2026-11-29 18:11 - 21:46) was the iOS reader's: zips 471 -
  478, every one built and tested on the iPad by the owner ("all checks
  out" 19:04; "OK everythings good" 19:53): Select library and the Public
  library (471), its audio at once by the reader's own /slice (472),
  "downloadable" / "streamable" in BookManager's /books and library.json
  (473 - a book not streamable is hidden), Download book (474), the
  "Downloaded" label on a cover (475), the touch library's tap = open /
  hold = the book's menu (476), the link panel closing itself when a
  paired BookManager comes (477), the App Store build (478: icons in the
  Apple TV's design, name "epubunum", 0.0.478 / 478, privacy manifest,
  the unused usage strings out). Zip 479 = this handover.
- THE REPOSITORY: still c9a81fb "TV Sync" (= zips to 470) at 21:46 -
  ZIPS 471 - 479 ARE NOT PUSHED; the owner's EpubReader.dproj also carries
  the IDE's App Store provisioning since zip 478 (Release / Application
  Store, the manual iOS profile). PULL FIRST, check 471 - 479 are in, and
  take the pushed .dproj as the one to change.
- THE iOS APP WENT TO APP STORE CONNECT (2026-11-29 ~21:00 - 21:46): the
  .ipa of build 478 made (Release + Application Store) and delivered with
  Transporter to the same record as the Apple TV's ("epubunum reader",
  com.epubunum.reader, free - iOS added as a platform). TestFlight: the
  owner's to add the build to the internal group. NOT CONFIRMED: whether
  ios\PrivacyInfo.xcprivacy reached the bundle - the first deploys'
  logs said "copied: 0 file(s)" for it (DeployFile Class "File", its
  operation 0 on iOSDevice64); App Store Connect's processing would warn
  (ITMS-91053) if it is missing - then deploy it by another class
  (ProjectiOSResource, operation 1, RemoteDir .\).
- HOW AN iOS UPLOAD IS MADE (learnt 20:09 - 20:44, keep):
  - The build type is in the PROJECTS WINDOW, not a menu: EpubReader >
    Target Platforms > iOS Device 64-bit > Configuration > Application
    Store (double-click - bold), with Build Configurations > Release
    bold. Project Options > Provisioning's "Build type" box only chooses
    which build type's signing is EDITED. Debug + Development for the
    iPad (an App Store build does not run from the IDE); Release +
    Application Store for an upload - two double-clicks each way.
  - The profile must be a MANUAL iOS "App Store Connect" profile
    (developer.apple.com > Profiles > + > Distribution > App Store
    Connect, App ID com.epubunum.reader, the Apple Distribution
    certificate), NOT Xcode's managed ones (the export refused "tvOS Team
    Store Provisioning Profile": platform tvOS, Xcode managed, not iOS
    App Store). Delphi lists only the profiles in
    ~/Library/Developer/Xcode/UserData/Provisioning Profiles on the Mac:
    Xcode > Settings > Accounts > Download Manual Profiles puts it there
    (then PAServer restarted, Project Options opened again).
  - Project > Deployment > Deploy (Application Store) ends with paclient
    --ipa; the .ipa is C:\src\epubunum\demos\EpubReader\iOSDevice64\Release\EpubReader.ipa
    (and in PAServer's scratch-dir on the Mac); Transporter (Mac App
    Store) delivers it; the record needs iOS added (App Store Connect >
    the app > + beside the platforms) before the upload.
  - EVERY UPLOAD NEEDS A HIGHER BUILD: the iOS VerInfo_Keys hold
    CFBundleShortVersionString 0.0.N / CFBundleVersion N (478 now) - the
    zip before an upload sets them to its own number (the owner says when
    he uploads). The generated EpubReader.info.plist (iOSDevice64\Release)
    shows what went in; Delphi adds UIRequiredDeviceCapabilities arm64,
    MinimumOSVersion 15.0 and NSAppTransportSecurity
    NSAllowsArbitraryLoads=true by itself.
- THE APPLE TV READER: build 43 in App Store Connect (2026-11-29 14:24);
  ReaderTVOS zip 45 (notes - pushed by the owner, "no other action
  taken yet") lists what the Apple TV owes from session 22: read
  "downloadable" / "streamable" (hide a book not streamable), Download
  book later ("I need a bigger Apple TV").
- THE READERS - what was last built where:
  - iPad: zip 478 (Debug / Development and the App Store build).
  - Apple TV: ReaderTVOS zips to 43 (+ 44 - 45 notes).
  - Android TV (Shield): zip 402. Pixel 10a: before session 18. Desktop
    EpubReader: 2026-11-26. A Steam build: not since session 18.
    EpubBuilder: zip 354. ALL OF THEM CARRY ZIPS 459 - 478 UNBUILT.
  - BookManager: zip 459 built; zip 473 (uLink's /books fields) unbuilt.
- THE OWNER'S PRIORITY (2026-11-28 21:27): "a properly functioning
  application" before Learn to read.
- uMain's split: stages 1 - 3b done (zips 416 - 430); stage 4 not
  started - uMain is ~335 KB.

## Next, in this order

1. ANDROID (owner 2026-11-29 21:46: "Android next"): the Pixel 10a and the
   Shield to what the iPad has now. First A BUILD of both with zips 459 -
   479 (and BookManager with 473) - THE LOG FIRST for what they show:
   autoplay (460 - 461), the sentence default (462), Play in the
   background (463), Download book on the Shield (474 - BookManager's
   books), the "Downloaded" label (475), tap / hold in the library (476 -
   the owner 19:39: "this is true for Android as well"). Then, one small
   zip each, the Android build after each:
   a. DONE IN ZIP 480 (owner 21:50: a phone streams "like the iPad";
      Select library replaces Get books from BookManager only - Books
      folders stays). Was: SELECT LIBRARY + THE PUBLIC LIBRARY ON ANDROID: iOS only -
      the {$IFDEF IOS} gates in uMain: ShownLibrary (BookManager
      elsewhere), the iOS TEXTS' "Select library", PadMenuValue's
      MENU_LINK, the MENU_LINK choice (ShowLibraryChooser), the iOS start
      menu, WebLook after StartStreaming. ASK THE OWNER FIRST: (1) does an
      Android PHONE stream BookManager's books as the iPad does (today a
      phone only takes books sent through its link panel; StartStreaming
      runs on a TV or iOS - FStreams is nil on a phone, and WebLook /
      StreamLooked hang off FStreams' timer), or does a phone get Public
      only beside its link? (2) the Android menu has BOTH "Books folders"
      (SAF, MENU_OPEN) and "Get books from BookManager" (MENU_LINK) -
      Select library replaces the second only? The rule decided for iOS
      (owner 18:11): the device's own books (here: the books folders and
      the Books folder) are ALWAYS shown beside the library chosen.
   b. THE AUDIO: the reader's own /slice on 127.0.0.1 (472) is "one way
      for every player" - Android's MediaPlayer (uPlayerAndroid OpenUrl)
      takes http://127.0.0.1 (usesCleartextTraffic is in the manifest);
      not tried on Android yet. The Shield streams BookManager's /slice
      already.
   c. System.Net.HttpClient on Android (the Public library's HTTPS):
      Android's own TLS - first use there; Fire OS / Android 9 with TLS
      1.2 minimum (zip 467's note).
   d. THE PLAY STORE (when the owner says): the icons (make_icons.py's
      Android set - or the Apple TV's design as iOS got, ask), versionCode
      / versionName from the zip (today 1 / 1.0.0 - VerInfo_Keys
      Android64), the release key (an uninstall when switching - Platform
      notes), the unused permissions out (location, camera, phone),
      target SDK 37's ACCESS_LOCAL_NETWORK.
2. iOS, OPEN: TestFlight's processing result (the privacy manifest -
   above); before App Review: NSAllowsArbitraryLoads out (BookManager by
   IP and 127.0.0.1 need no ATS exception - an
   NSAppTransportSecurity key the IDE writes: find where it comes from),
   the launch image (still Delphi's FM_LaunchImage - the Apple TV's
   launch logo on navy), the store page (screenshots, privacy policy URL
   on www.epubunum.com, the public books' rights - Carol is Project
   Gutenberg #46). "Open in" (CFBundleDocumentTypes) - ask.
3. THE iOS READER vs THE APPLE TV'S, still to check (session 22 did a -
   b): c. a book's identity by dc:identifier (RecentIndexOf, the index's
   and covers' MD5 still key by FILE NAME - one entry per file name is how
   471's library and 474's download move a book between libraries); d. a
   re-made book (same name, another size) read again; e. a held Up / Down
   that does not move the sound does not restart it (ReaderTVOS zip 40).
4. THE PUBLIC LIBRARY'S SITE: library.epubunum.com (web/, Plesk PHP:
   library.json with "downloadable" / "streamable", counts by country
   only); WEB_LIBRARIES' ListUrl (uStreamBook) and the Apple TV's
   Libraries.directory change with it. The bucket and its address:
   archive/CLAUDE.002, zips 466 - 468, and ReaderTVOS's CLAUDE.md.
5. A BUILD OF EVERY OTHER READER and BookManager with today's zips (Win64
   desktop, a Steam build; the Mac when used) - the log first.
6. uMain's split stage 4 (TLibraryView) - when the owner says: one zip,
   no behaviour change, the new unit in the .dpr AND .dproj (pull first),
   built for Win64, Android64, iOS and a Steam build.
- Then the plan's order: a headless BookManager -> Fire TVs -> Kindle Fire
  8 last; the reader free + EpubBuilder a paid DLC on Steam.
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
- VEGA OS (owner 2026-11-30 10:56: "Make a note about vega os for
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
- The library is shown twice at every start and twice per book received.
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

## Session 23 (2026-11-29 21:50 -) - Android to the iPad's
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

## Zip 512 (on top of zip 511): a download closes the menu and shows a progress bar
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uStreamBook.pas, src/uMain.pas,
demos/EpubReader/README.md, notes/Link-protocol.md,
demos/common/uVersion.pas (512), CLAUDE.md.
- uStreamBook: DownloadParts (new var: "<book>#1<.part>#1<size>", under
  ServersLock; made / freed beside Downloading) - StreamDownloadBook's
  thread adds the book's .part once Target is chosen, takes it off where
  it takes the book off Downloading; DownloadPartIndex (implementation);
  StreamDownloadProgress(AName, out ADone, ATotal) (new, after
  StreamDownloading): the .part's size (the file whole: the size) - the
  cache's copy, /book and the web's ranges all write the .part.
- uMain: FDownBox / FDownText / FDownTrack / FDownFill / FDownTimer /
  FDownBooks / FDownTitles / FDownPlaces (new fields, last);
  DOWNLOAD_TICK_MS 500; DownloadWatch, DownloadUnwatch, DownTimerTimer
  (new, last methods). DownloadBookTo: no "Downloading" note - the menu
  hidden, DownloadWatch(book, title, DownloadPlaceName); the closure
  calls DownloadUnwatch before BookDownloaded (which shows the library
  again: the book leaves BookManager's view for Downloaded). The bar: the
  window's foot, 70 % wide, a line a book ("Downloading "<title>" to
  <place> - N of M MB (P%)"), the amber fill = all the bytes done / all
  sizes; hidden when nothing is downloading. Logged "download: <title> -
  the bar at the foot shows it (N downloading)".
- TO SEE (Shield): Download book > Download to > the drive - the box
  closes at once, the bar at the foot fills; at the end the bar goes, the
  book leaves BookManager's library and is in Downloaded. NOT KNOWN UNTIL
  IT RUNS: the size Android reports of a .part still open for writing
  (it should grow); the bar over an open menu at the foot.

- 14:07 the owner: "The in-book menu's first option shuold be
  Play/Pause with the text being the relevant one (so Pause if playing)".

## Zip 513 (on top of zip 512): the page's menu opens on Play / Pause
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uMain.pas, demos/EpubReader/README.md,
demos/common/uVersion.pas (513), CLAUDE.md.
- MENU_PLAY = 22 (MENU_LAST 22; 'Play' at the end of both TEXTS);
  MainMenuIds adds it first on the page (not the library); ShowPadMenu
  names it "Pause" while FPlaying (not in Learn to read, where Play says
  it again); MenuRowOff: no book, no clips or the library; PadMenuChoose:
  the menu hidden, btnPlayClick. Every reader's pad / touch menu (a
  phone's, a TV's, Big Picture's) - not the desktop's menu bar.
- TO SEE: Menu on the page while it plays - "Pause" first and selected;
  OK - the menu gone, paused; Menu again - "Play"; OK - playing.

- 14:11 - 14:18 the owner (the Shield, 0.0.513; screenshot and logs):
  the drive's name EBOOKS (511 works); Foundation's Edge "on this device
  (0.2 s)" - whole from the try before; Foundation and Earth 966 MB from
  BookManager to EBOOKS - zip 512's bar "0 of 966 MB (0%)" for minutes
  ("0 or 100 - only options it seems": the drive's FUSE kept the open
  .part's size at 0); "A Dialog would be nicer with progress bar (sure
  we've done this before). This way it could also have a Cancel button
  (and tidy up if pressed)"; "Needs a callback so progress can be
  granular". The download ended at 14:17:57 (368.6 s), the library shown
  at 14:17:58 - THEN "it's unresponsive to remote and screen still shows
  progress 100": the log has NOTHING after 14:17:58.277 ("library:
  layout"). Not proved; suspected: the window's thread blocked on the USB
  drive (the library reads the new book's cover / list from it while the
  drive writes out the 966 MB Android had buffered - its list took
  1234 ms during the download). Asked: did it come back, and the log.

## Zip 514 (on top of zip 513): a download's dialog - a bar counted as the bytes are written, and Cancel
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/common/uProgressFrame.pas, demos/EpubReader/src/uStreamBook.pas,
src/uMain.pas, demos/EpubReader/README.md, notes/Link-protocol.md,
demos/common/uVersion.pas (514), CLAUDE.md.
- uProgressFrame (the reader's only; demos/common): FCancelBox /
  FCancelText / FHint / FOnCancel (new fields, last); CancelClick
  (private); ShowCancel(AText, AHint, AOnCancel) and Cancel (public) -
  a button under the bar at the right (the bar's colour, as a selected
  row: OK presses it), the hint at its left, 44 px more frame; Start
  hides them, Finish forgets the handler; CANCEL_ROOM / CANCEL_WIDTH /
  CANCEL_HEIGHT. Resize places only once the button exists.
- uStreamBook: DOWNLOAD_CANCELLED = 'cancelled' (interface);
  StreamDownloadCancel(AName) (new); StreamDownloadProgress now reads
  TDownState.Done. TDownState (Size, Done, Cancelled, Client), DownloadParts
  = book -> TDownState (OwnsObjects; added beside Downloading.Add, taken
  off with it); EDownloadCancelled; TCountingStream (a file whose writes
  are told); DownloadBytes(AName, ADone) - kept, and raises when
  cancelled; DownloadWasCancelled; COPY_BLOCK 1 MiB. The three fetches
  tell their bytes: the cache's copy a block at a time (no TFile.Copy),
  BookManager's TLinkClient.Download with its progress callback (was nil;
  the client kept in the state so a cancel closes its connection), a web
  library's WebDownload through TCountingStream (new parameter AOnBytes,
  default nil). Cancelled: the .part deleted, AOnDone('', 'cancelled').
- uMain: FDownFrame / FDownFrameBook (new fields, last); DownFrameCancel
  (new, last method). DownloadWatch starts the dialog ("Downloading",
  "<title> - to <place>", Cancel, "Back: go on in the background");
  DownTimerTimer steps it ("N of M MB") and leaves that book out of the
  foot bar (hidden when the dialog has them all); DownloadUnwatch
  finishes it. FormKeyDown (after TvKeyIgnored - a held OK's repeats do
  not cancel): while the dialog shows, OK = Cancel, Back = hide it (the
  bar at the foot goes on), every other key stops there. BookDownloaded:
  a cancel shows no note.
- TO SEE (Shield): Download book > Download to > EBOOKS - the dialog,
  the bar moving with "N of M MB"; OK - "Cancelling", the dialog gone,
  the log "download: ... not downloaded - cancelled", no .part left on
  the drive; again, Back - the dialog gone, the bar at the foot moving,
  at the end the book in Downloaded. NOT KNOWN UNTIL IT RUNS: Indy's
  OnWork count from the start of the body (ADone = the offset + the
  work); the freeze after a big download to the drive (above).

- 16:23 the owner (the Shield, 0.0.514, log): "Looks stuck again".
  Prelude to Foundation 873 MB from BookManager to EBOOKS at 16:19:59;
  Cancel pressed at 16:20:35 and 13 more times to 16:20:46 - every one
  "cancel asked for", the dialog stayed (it waited for the thread), and
  the thread NEVER ended in the log (to 16:21:48: no "not downloaded",
  no "is on this device") - its fetching neither came back to the
  progress callback (which raises at a cancel) nor out of the read the
  disconnect closes. Where it waits not known (the log had no progress
  lines). The window's thread was fine this time (Sword of Shannara
  opened and played); but each cover from the BUILT-IN storage took 216 -
  661 ms ("SLOW - loading that cover's picture") while the stick was
  written - Android's one FUSE service serves /storage/emulated and the
  stick alike (what froze the window at 14:17 - suspected, not proved).

## Zip 515 (on top of zip 514): Cancel closes the dialog at once; a download's progress and stalls logged
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uStreamBook.pas, src/uMain.pas,
demos/EpubReader/README.md, notes/Link-protocol.md,
demos/common/uVersion.pas (515), CLAUDE.md.
- uStreamBook: TDownState gains Watch, NextLog, MovedMs, StallLogged,
  CancelMs; DOWNLOAD_STALL_MS 15000, DOWNLOAD_LOG_STEP 16 MB.
  DownloadBytes logs "N of M MB after T s (R MB/s)" every tenth of the
  book (the first at the first bytes) and "bytes again after N s, at X
  MB" after a logged stall; StreamDownloadProgress (the window's timer,
  every 500 ms) logs "no bytes for 15 s, at X of Y MB" once per stall;
  StreamDownloadCancel logs "cancel asked for at X of Y MB" (once - a
  second press does nothing); DownloadWasCancelled -> DownloadCancelledFor
  (ms since Cancel, -1); the thread's end "not downloaded - cancelled
  (the fetching stopped N s after Cancel)"; a fetching that ends whole
  after Cancel is not kept (the book deleted, Made). The stray "{ A
  BookManager heard. }" put back over TStreamServer.
- uMain: DownFrameCancel calls DownloadUnwatch after the cancel - the
  dialog and the bar's line go at once.
- TO SEE (Shield, a big book to EBOOKS): the log's progress lines and
  their MB/s; whether "no bytes for 15 s" comes and how long the stalls
  are; Cancel - the dialog gone at once, then (when it comes) "the
  fetching stopped N s after Cancel" and no .part left. BookManager's
  log for the same minutes says whether it was sending. NOT KNOWN
  UNTIL IT RUNS: where the fetching waits - the next fix (fewer bytes
  held in Android's cache: the file flushed every few MB; covers out of
  /storage) waits for these lines.

- 16:40 the owner (the Shield, 0.0.515, log): "1m 35s to get byte 1
  !!!" - Foundation and Empire 523 MB to EBOOKS: asked 16:36:02, "no
  bytes for 15 s, at 0" 16:36:17, the first bytes 16:37:37 (95.0 s),
  then 53 MB every 10 - 15 s (~4 - 5 MB/s), in at 16:39:22 (200.6 s); the
  window fine throughout. 16:41: "trying another after a transfer (not
  looking good)". THE CAUSE (from the numbers): Indy's ReadStream sizes
  the target stream to the whole answer before the body
  (AdjustStreamSize); FAT on the stick has no sparse files, so Android
  wrote 523 MB of zeros first - 95 s at the stick's ~5.5 MB/s, the same
  rate the bytes came at after. It fits every earlier run: zip 512's "0
  or 100" (the .part 0 while zero-filled, then the whole size), 513's
  966 MB in 368 s (~175 s of zeros + ~190 s of bytes), 514's Cancel that
  never landed (the thread inside the ftruncate - 873 MB of zeros, ~160
  s), and the slow covers / 14:17 freeze (Android's FUSE busy writing
  zeros).

## Zip 516 (on top of zip 515): a download's file is never sized ahead
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/common/uLink.pas, demos/EpubReader/src/uStreamBook.pas,
demos/EpubReader/README.md, notes/Link-protocol.md,
demos/common/uVersion.pas (516), CLAUDE.md.
- uLink: TLinkGrowStream (implementation, after TLinkWindowStream) - a
  file whose SetSize ignores growing (a smaller size is kept); reads,
  writes and seeks to the file. TLinkClient.Download hands Indy that,
  not the .part's TFileStream (BookManager's downloads from the builder
  go the same way - nothing changes for them on NTFS).
- uStreamBook: TCountingStream.SetSize the same (a web library's
  download).
- TO SEE (Shield, a big book to EBOOKS): the first bytes within a second
  or two (no "no bytes for 15 s"), about half the old time in all (523
  MB: ~100 s, was 200.6 s), Cancel ending in a second ("the fetching
  stopped N s after Cancel"), covers not slow during it. NOT KNOWN UNTIL
  IT RUNS: that Indy's size is the whole of the wait (a "no bytes for 15
  s" again would say not).

- 16:45 the owner (0.0.515 log): the second download, Second Foundation
  500 MB - 67.8 s before the first byte, then ~5 MB/s, in at 165.4 s
  (the zeros again).
- 16:47 - 16:56 the owner (the Shield, 0.0.516, log): "This is better -
  at least so far" - Foundation 489 MB: the first bytes in 0.2 s, in at
  75.8 s (was 165 - 200 s for that size); Forward the Foundation 846 MB in
  143.5 s; "Starts OK, seems to get slower": the first 100 - 170 MB at 50 -
  160 MB/s (Android's memory takes them), then the stick's own ~5.3 MB/s
  steady to the end (49 MB / 9 s, 85 MB / 16 s) - the average falls
  toward it, the rate itself does not. Prelude to Foundation "on this
  device (0.2 s)" - 514's thread had finished it in the background. And:
  "When showing Downloaded can you actually check the files are there
  rather than rely on some list of what's SUPPOSED to be there (cos it
  doesn't look like 4 are missing)" - 16:49:49 Foundation and Earth
  opened from the stick: "open failed: ENOENT" after 20 s (the
  first-chance EJNIException he saw at 16:47 while deleting books). THE
  CAUSE: BookThere took NO book for gone while ANY books folder could not
  be read (zip 492's FFolderBooksOK) - and the card 720D-25F6 is out in
  every listing ("its storage is not there now"), so no deleted book of
  the stick ever left the library.

## Zip 517 (on top of zip 516): a books folder away keeps only its own books
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uMain.pas, demos/EpubReader/README.md,
demos/common/uVersion.pas (517), CLAUDE.md.
- uMain: FUnreadTrees (new field, last) - every tree ListBooksFolders
  could not read (books folders, BookManager, web libraries); BookThere
  keeps a book only when it is in one of them (BookInFolder), else asks
  the listing (FFolderBookSet). DropMissingBooks then takes the stick's
  deleted books off (their entries, places) at the next ShowLibrary.
- TO SEE (Shield): the library / Downloaded - "library: <file> is gone -
  taken off" for each book deleted from the stick, those covers gone; the
  card 720D-25F6's books still faint "Unavailable". NOT KNOWN UNTIL IT
  RUNS: none expected.

- 17:00 the owner: "Checking things are where you think they are should
  be common sense ... there's nothing to stop someone deleting files
  other ways". Told: the library lists every folder's files each time it
  is shown (and at "app: in front again"), Open checks first - zip 492's
  one flag switched that off for all; 517 mends it.
- 17:05 the owner (screenshot, build not said - Downloaded, 7 books):
  Android's "java.io.FileNotFoundException: open failed: ENOENT (No such
  file or directory)" in a system box with OK - "Then why am I getting
  this super-friendly message?". EpubUnum1OpenFailed ended in
  ShowMessage(AMessage). Note: at 16:49:49 (516) Foundation and Earth
  passed OpenRecent's BookExists (the SAF query found the document) yet
  open failed ENOENT after 20 s - listed but not openable (a damaged
  entry on the stick? the 966 MB written at 14:17 before the freeze) -
  asked for the build, the book and the log.

## Zip 518 (on top of zip 517): a book that cannot be opened is said in words; a missing one taken off
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uMain.pas, demos/EpubReader/README.md,
demos/common/uVersion.pas (518), CLAUDE.md.
- uMain: OpenFailedClear (EpubUnum1OpenFailed's clearing), OpenFailedSay
  (a note "Not opened" - '"<title>" could not be opened.' and why, Java's
  class names cut - on a phone / TV; the box on a desktop),
  BookOpenFailed(AFileName, AMessage) (new, last methods): ENOENT /
  FileNotFound / "No such file" / BookExists false (not a streamed book)
  = gone: its FRecent entries off, saved, the library shown, a note "Not
  there any more" - '"<title>" was not found on this TV - deleted, moved
  or its file damaged. It has been taken off the library.'; else the
  library and OpenFailedSay. Both open failures (BookOpenPath's except,
  OpenDone with no book) call it. OpenRecent: BookThere false says the
  same in a note (was ShowMessage with the address); after the zip 399
  re-list a book not in a folder that WAS read goes the same way (was
  "which is not there now (a drive taken out?)" of a stick that was in).
- TO SEE (Shield): open a book whose file is gone - the note, the cover
  gone from Downloaded, "open: ... taken off the library" in the log. NOT
  KNOWN UNTIL IT RUNS: a file the stick LISTS but cannot open comes back
  at the next listing (the scan reads it as a new book) - if so the stick
  needs checking on a PC (chkdsk) and the reader a list of files it could
  not open.

- 17:08 - 17:17 the owner: the stick in Windows - all 7 books in
  Android/data/com.epubunum.reader/files/EpubUnum/Books (LOST.DIR,
  NVIDIA_SHIELD beside it); Windows offered a repair (pulled without
  unmount - "users do this so I will too"). "If I stick a load of books on
  a stick in the root everything works fine but then Android creates a
  file-system as well like the one above". So: books at the root open
  through the stick's tree, books in Android/data do not - the stick's
  ROOT is also a chosen books folder (A090-7C7A:), its tree lists the
  downloads, RehomeBooks moved each download's entry (bookmanager://) to
  that tree's content:// address, and the Shield's Android 11 will not
  open the app's Android/data through ExternalStorageProvider (ENOENT
  after 20 s), though it lists it. 518 held back by the owner's choice
  until this was known (it would take such a book off as gone).

## Zip 519 (on top of zip 518): the reader's own Android/data files read by path, not through a chosen folder
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uBookImport.pas, demos/EpubReader/README.md,
demos/common/uVersion.pas (519), CLAUDE.md.
- uBookImport: BookFolderBooks' OwnPath (nested): a document id
  "<volume>:Android/data/<the reader's package>/..." is listed as its path
  (/storage/emulated/0/... for "primary", /storage/<volume>/... else; only
  when FileExists); any other Android/data or Android/obb document is
  left out. The package from Context.getPackageName (Own).
- What follows in uMain without a change: RehomeBooks moves each entry on
  such a content:// address to the path (it is not in the listing any
  more; the path is) - "library: N book(s) now read from another copy" -
  places, indexes and covers kept; 518's "taken off" cannot hit them.
- TO SEE (Shield, the stick's root still a books folder): at the first
  library, "N book(s) now read from another copy"; Foundation and Earth
  and the rest open. NOT KNOWN UNTIL IT RUNS: the document ids' form on
  the Shield (assumed "<volume>:<path>", as the 16:49 address shows).

- 17:29 - 17:34 the owner: a new stick, formatted by the Shield as DEVICE
  storage first (gone from the reader - adopted storage is the TV's
  own), then as removable: "USB Drive" (no label; Android's word).
- 17:39 - 17:40 the owner (0.0.519, log + screenshot): two books
  downloaded to the USB drive (6090-6759, its root chosen as a books
  folder again) - each "1 book(s) now read from another copy - 1 from a
  books folder here" (519: by path), 489 MB in 41.9 s, 523 MB in 49.9 s;
  the 7 books of the old stick back to BookManager's ("7 from
  BookManager"); both removed (Remove the copy) - Downloaded empty: the
  first start's "No books yet" box, and behind it the selection frame,
  empty, where the last book had been. "You fixed one empty library but
  left this one - why do they not share a subroutine?" - they did
  (ShowStartMenu), but only zip 490's case had words of its own; "why is
  it still there?" - ShowLibrary set FCoverSel := -1 without hiding
  recCoverSel (ShowCoverSelection not called when no cover is chosen).

## Zip 520 (on top of zip 519): every empty library worded by one routine; the selection frame goes with the covers
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uMain.pas, demos/EpubReader/README.md,
demos/common/uVersion.pas (520), CLAUDE.md.
- uMain: EmptyLibraryWords(AShown, out ATitle, AWhy): Boolean (new, last
  method): Downloaded empty - "Nothing downloaded" (iOS: the Files app in
  place of a books folder); zip 490's "No new books in X"; BookManager
  not heard (BookManagerUp) - "BookManager is not here", or "No books in
  BookManager"; a web library in FUnreadTrees (StreamLibraryOf) - "No
  books from Public", else "No books in Public". Result True = Select
  library chosen first. ShowStartMenu takes its words from it (the old
  first-start texts kept for Why = '').
- ShowLibrary: recCoverSel hidden where FCoverSel := -1.
- TO SEE (Shield): Remove the copy of the last downloaded book - the box
  "Nothing downloaded", no frame behind it; Select library > BookManager
  with BookManager closed - "BookManager is not here".

- 17:42 the owner: "This makes me feel that there is a LOT of redundant
  code". Told yes: uMain 11,347 lines / 395 KB / 289 methods; several
  "is this book here?" answers (BookThere, BookExists, BookOnAwayVolume,
  OpenRecent's re-check, DropMissingBooks, RehomeBooks), ShowMessage /
  ShowNote pairs, iOS / Android texts side by side, three fetch paths in
  uStreamBook. Offered: an AUDIT first (a report, no code), then one
  merge per zip, no behaviour change, with uMain's split stage 4.
  The owner 17:49: "In a minute" - the audit is next.
- 17:49 the owner (screenshots): after a download the frame stayed on the
  cover's old place - Foundation's Edge, moved into it, looked chosen,
  but OK held gave the menu with no book (Select library first, no Open
  book); Left then Right chose it really. The same as 520's frame: ShowLibrary
  set FCoverSel := -1 and left recCoverSel where it was.

## Zip 521 (on top of zip 520): the cover chosen stays chosen when the library is shown again
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uMain.pas, demos/EpubReader/README.md,
demos/common/uVersion.pas (521), CLAUDE.md.
- uMain ShowLibrary: WasSel / WasName (locals) - the cover chosen and its
  book's file name, taken at the start when the library is showing; after
  LayoutLibrary the choice goes back on that book (by BookFileName), else
  on the cover now in its place (Min(WasSel, last)), and
  ShowCoverSelection draws the frame. Nothing chosen before, or no
  covers: none (520's hidden frame).
- TO SEE (Shield): a cover chosen, Download book - the next book in its
  place framed AND chosen (OK held: its own menu, Open book first); Remove
  the copy in Downloaded - the same; the last book removed - no frame.

- 17:54 the owner: "right - go audit before I find more problems".

## Zip 522 (on top of zip 521): the code audit - notes only
NO PACKAGE REBUILD; no .dproj; NO CODE CHANGED. Files:
notes/Code-audit.md (new), demos/common/uVersion.pas (522), CLAUDE.md.
- notes/Code-audit.md: no dead methods in uMain (all 289 called); the
  redundancy is repeated logic, in six groups - (1) "can this book be
  read now?" in seven places (BookThere, BookExists, BookOnAwayVolume,
  StreamReachable, BookAvailable, RehomeBooks' Here, OpenRecent) -> one
  BookState; (2) ShowLibrary lists AND draws, 33 callers, all in the
  window's thread -> RefreshBooks + drawing (= split stage 4); (3)
  ShowMessage / ShowNote chosen by hand (ShowCoverChoice, in the TV's
  menu, still shows system boxes; 518's "not found" note written twice)
  -> one Say; (4) three whole-book fetches in uStreamBook (TakeOne,
  StreamCacheBook, StreamDownloadBook), four TLinkClient.Creates, two
  wrapper streams -> FetchWhole; (5) keys mapped in four places (the
  Steam Input rule, zip 217) -> one action dispatch, last; (6) small
  ones. Suggested order: 3, 1, 4, 2, 6, 5 - one zip each, no behaviour
  change except the TV's cover chooser.
- The owner chooses what is done (the audit's last section).

- 17:58 the owner: "go" - the audit's order, group 3 first.

## Zip 523 (on top of zip 522): one Say for every message (the audit's group 3)
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uMain.pas, demos/EpubReader/README.md,
notes/Code-audit.md, demos/common/uVersion.pas (523), CLAUDE.md.
- uMain: Say(ATitle, AText) (new, last method): logged "said: <title> -
  <text>"; MenuLayout (phone, tablet, TV, Big Picture) - ShowNote, else
  ShowMessage(AText). Every ShowMessage (ShowCoverChoice's four - in a
  TV's menu -, miGpuClick's two, OpenFailedSay's, BookOpenFailed's,
  OpenRecent's) and every ShowNote call (6) now Say. OpenRecent's "no
  longer there" = BookOpenFailed(copy of the name, 'No such file') - the
  words once. BookOpenFailed no longer clears the page itself: its two
  open-failure callers call OpenFailedClear first (OpenRecent's case
  leaves the book open behind the library as it was).
- BEHAVIOUR: a desktop's notes that were the pad box (No room, Not
  downloaded ...) are the system box; Big Picture's boxes are notes.
- TO SEE (Shield): Cover of this book on a book with no pictures - the
  reader's note "No pictures", not Android's box; a gone book opened -
  "Not there any more" once; the log's "said:" lines.

- 18:29 the owner (the Shield, screenshots of "Nothing downloaded" and
  Select library): "We got rid of all that text and replaced it with
  this ... Which is the Select Library link in the previous screen. The
  other two options are rather pointless"; Downloaded with no downloads
  "just loops you - it should be disabled"; "The Cover Of This Book has
  no Back Option"; "Not found - hopefully I never see this again".

## Zip 524 (on top of zip 523): the empty library's box is Select library; Downloaded faded when empty; the cover chooser's Back
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uMain.pas, demos/EpubBuilder/src/uCoverPick.pas,
demos/EpubReader/README.md, demos/common/uVersion.pas (524), CLAUDE.md.
- uMain: LibraryRows(AShown, ABack, out ASel) and DownloadedCount (new,
  last methods) - Select library's rows, Downloaded Dim when it has no
  books (then BookManager chosen first); ShowLibraryChooser uses them
  (with Back). ShowStartMenu = the same rows (no Back) under
  EmptyLibraryTitle(AShown) (was EmptyLibraryWords: the title only, the
  paragraphs gone; "No books from Public" is "No answer from Public");
  iOS the same (its Look again and Files-app words gone). START_LINK /
  START_FOLDER / START_EXIT gone; MODE_START's choice = LibraryChosen
  (FLibraryFrom MODE_START); LibraryChosen: Downloaded with no books
  does nothing (logged). PAD_MENU in MODE_START opens the main menu
  (Books folders, Exit ...); Back there as before. Android's Back closes
  the cover chooser first (with no book a TV's Back did nothing there;
  with one it went to the page behind it).
- uCoverPick (the builder's too): Show's ABackCaption (default '') - a
  last tile of words, CHOICE_BACK, Choose closes without a choice;
  ShowCoverChoice passes 'Back'.
- TO SEE (Shield): Downloaded empty - the box "Nothing downloaded" with
  BookManager / Public / Downloaded (faded, BookManager chosen); OK on
  Downloaded - nothing; Cover of this book - a Back tile last, OK on it
  and the remote's Back both close it. NOT KNOWN UNTIL IT RUNS: none
  expected. (The empty box's missing Books folders: zip 525.)

- 18:43 the owner: "Simply make the last option on Select Library
  dialog "Choose Books Folder"".

## Zip 525 (on top of zip 524): Choose a books folder is Select library's last row
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uMain.pas, demos/EpubReader/README.md,
demos/common/uVersion.pas (525), CLAUDE.md.
- uMain LibraryRows: "Choose a books folder" ("EPUB books on this TV")
  after Downloaded where BookFolderSupported (Android) - the empty box's
  last row, the chooser's before Back; LibraryChosen: index
  Length(WEB_LIBRARIES) + 2 = ChooseBooksFolder. ChooseBooksFolder's
  callback: a folder chosen switches the library shown to Downloaded
  (its books are in no other) - from Books folders too; Cancel changes
  nothing.
- TO SEE (Shield): the empty box and Select library end with Choose a
  books folder; a folder chosen - Downloaded with its books; Cancel in
  the picker - back to the box. NOT KNOWN UNTIL IT RUNS: none expected.

- 18:50 the owner: "next fix" - the audit's next group (1).

## Zip 526 (on top of zip 525): one BookState for "can this book be read now?" (the audit's group 1)
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uMain.pas, demos/EpubReader/README.md,
notes/Code-audit.md, demos/common/uVersion.pas (526), CLAUDE.md.
- uMain: TBookState = (bsHere, bsAway, bsUnreachable, bsGone) (the
  interface's type block, before TfrmMain); BookState(AName) and
  SayNotReadable(AName, AState) (new, last methods). BookThere's rules =
  BookState's "gone" (word for word); then BookOnAwayVolume = away; a
  streamed book not StreamReachable = unreachable. BookThere and
  BookAvailable (declarations and bodies) gone; their callers ask
  BookState (ShowLibrary's faint test, DropMissingBooks, the metadata
  pass, MenuRowOff's MENU_COVER / MENU_OPEN_BOOK, the "- unavailable"
  title, MayDownload, RehomeBooks' Here - which keeps its hidden-library
  and listed-this-time tests). OpenRecent: the re-check as before (its
  away case through SayNotReadable), then one case: gone -
  BookOpenFailed, away - SayNotReadable on a phone / TV (a desktop
  opens it, as before), unreachable - SayNotReadable (web: WebLook and
  "Not reachable now"; BookManager: "Not on the network"), here - open.
- BEHAVIOUR: none meant; the notes' words are the same.
- TO SEE (Shield): the library as before - faint covers for the card
  720D-25F6's books and with BookManager closed; Open on one of them -
  the same notes ("Not there now", "Not on the network"); a book deleted
  from the stick - "is gone - taken off". NOT KNOWN UNTIL IT RUNS: none
  expected.

- 19:06 the owner: "With zero books on device I get offered "Remove the
  copy on this device" - that can only happen on the Downloaded library"
  - MenuRowOff(MENU_REMOVE) asked DeviceCopyFile only, which counts a
  streamed book's cache copy (zip 443).

## Zip 527 (on top of zip 526): Remove the copy in Downloaded only
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uMain.pas, demos/EpubReader/README.md,
demos/common/uVersion.pas (527), CLAUDE.md.
- uMain MenuRowOff(MENU_REMOVE): off also for a streamed book and
  whenever the library shown is not Downloaded (the library's menu is
  its only caller - MainMenuIds' library rows, PadMenuChoose). A
  streamed book's cache copy is no longer removable from the menu (the
  storage budget keeps the cache).
- TO SEE (Shield): BookManager's library, a book played (its cache copy
  kept) - its menu has no Remove the copy; Downloaded - a book's menu
  has it. NOT KNOWN UNTIL IT RUNS: none expected.

Last number used: 527
