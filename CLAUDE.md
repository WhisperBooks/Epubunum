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
  and on a Remote help page (508) - the Fire TV's on every TV for now;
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

## Zip 490 (on top of zip 489): the empty box says the library's books are in Downloaded (phone, tablet, TV)
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uMain.pas, demos/EpubReader/README.md,
demos/common/uVersion.pas (490), CLAUDE.md.
- LibraryListedCount(ALibrary) (new, after miSelectLibraryClick): the
  books FFolderBooks lists for a library (0 for Downloaded); zip 488's
  desktop text uses it.
- ShowStartMenu (iOS and Android): when the library shown lists books
  but shows none (all the device's own - Downloaded), the title "No new
  books in <library>", the text "All N of <library>'s books are on this
  <device> already, so they are in the Downloaded library: Select
  library > Downloaded to read them.", Select library chosen first; the
  rows unchanged (START_LINK / START_FOLDER / START_EXIT, iOS's Look
  again). The log "library: empty - all N of BookManager's books are this
  TV's own, in Downloaded".
- TO SEE (Shield): Select library > BookManager: the box "No new books in
  BookManager" with the line; Select library > Downloaded: the 30 books.

- 06:48 the owner: the Shield on 0.0.489 again (490 not built yet), two
  tests. THE LOG: BookManager still the library chosen (kept), so the
  empty box at the start (490 says why). Select library > Public: list in
  0.6 s; Carol opened from its index (prepared before) and PLAYED at once
  - ONE /slice call (0 - 90871927, from the web), MediaPlayer open 1.0 s,
  the copy kept in 1.9 s; Download book (Scandal, 26 MB): on the Shield in
  0.8 s, the library reads it from Books/ - out of Public's view;
  Downloaded chosen: shown (no "empty"). One wrong line: "is here now
  (BookManager sent it while streaming)" of the book downloaded from
  Public - BookDownloaded went through StreamOfferArrived.

## Zip 491 (on top of zip 490): a download's log line no longer says BookManager sent it
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uMain.pas, demos/common/uVersion.pas (491), CLAUDE.md.
- BookDownloaded shows the library again itself (LibraryShowing and not
  FOpening) instead of calling StreamOfferArrived - whose line "is here
  now (BookManager sent it while streaming)" is now an offer's only. The
  "download: <title> is on this device - the library reads it from ..."
  line stays. No behaviour change.

- 07:31 - 07:42 the owner: the badge was there (Download book passes on
  the Shield); Creator (above); the Pi / Shield idea (Next, AN IDEA).
  THE SHIELD'S LOG (0.0.489, the app resumed at 07:36 after the memory
  card 720D-25F6 was taken out and an empty 8 GB USB drive put in):
  (1) THE CARD'S 30 BOOKS WERE TAKEN OFF THE LIBRARY, their places with
  them - "0 book(s) in 720D-25F6" with no error (the SAF query of a tree
  whose volume is gone answers nil - DocumentsProvider returns null on
  FileNotFoundException), so DropMissingBooks took them for gone; zip
  399's "Not there now" was meant to keep them. The Books folders menu
  still listed 720D-25F6 as if there ("it still lists the now-removed
  old storage as seemingly valid"). (2) The 12 BookManager books, no
  longer the Shield's own, came in streamed (Adding books 7 s); Download
  book of Foundation (489 MB) from BookManager in 6.2 s - into the
  BUILT-IN Books folder (the only place downloads go). The owner: "if
  there are multiple storage locations available it would be wise to
  ask which one to use" - asked how (below, zip 492's delivery).

## Zip 492 (on top of zip 491): a books folder whose card or drive is taken out keeps its books
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uBookImport.pas, src/uMain.pas,
demos/EpubReader/README.md, demos/common/uVersion.pas (492), CLAUDE.md,
archive/CLAUDE.002 (session 22's line and zips 471 - 479 moved there).
- uBookImport BookFolderBooks: the tree's own folder answering no cursor
  = the note "its storage is not there now (a memory card or drive taken
  out?)" (a folder inside it with none: skipped, as before).
- uMain: FAwayTrees (new field, last) - the SAF trees that could not be
  read at the last ListBooksFolders; a folder not read already set
  FFolderBooksOK False, so DropMissingBooks / BookThere keep every book;
  BookOnAwayVolume(AName) (new, last method): faint "Unavailable" in
  ShowLibrary and not BookAvailable (the menu's "- unavailable"); opening
  one says zip 399's "Not there now ... Put it back"; the Books folders
  menu's row of such a folder has the value "not there".
- The 30 books already taken off on the Shield come back when the card is
  put in again, as new entries (their places were lost before this zip).
- TO SEE (Shield): the card in - the books there; out (the app resumed
  or started again) - "could not be read - its storage is not there
  now", the books faint "Unavailable", Books folders: 720D-25F6 "not
  there"; one opened: "Not there now"; the card back - the books normal.

- 07:47 the owner: "can't you just grant read/write when choosing?" -
  yes: the folder picker grants both; the reader kept (persisted) READ
  only. Still to answer: ask at each download, or a "Download to"
  setting.

## Zip 493 (on top of zip 492): a books folder chosen is kept writable too
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uBookImport.pas, demos/EpubReader/README.md,
demos/common/uVersion.pas (493), CLAUDE.md.
- BookFolderChoose: the picker's intent asks FLAG_GRANT_WRITE too; the
  result is persisted READ or WRITE (READ alone when that is refused);
  BookFolderForget releases both (READ alone when that is refused).
- A folder added before keeps READ only: added again (Menu > Books
  folders > Add a folder, the same folder) for writing. Nothing writes
  yet - Download book into a chosen folder is the next zip.
- TO SEE (Shield): Add a folder > the USB drive - the picker as before
  (Android TV's may say "Allow epubunum to access files in ..."); the log
  "books folder: A090-7C7A ..." as before. Not known until it runs:
  whether the Shield's picker grants writing on a USB drive.

- 10:38 - 10:56 the owner: the Fire TV Stick 4K vs 4K Select (Vega OS),
  "would vega os work?" (no - Next, VEGA OS), a Fire TV Stick 4K ordered
  and the 2-Series TV (Platform notes, FIRE TV), 3D remotes (Next, 3D
  REMOTES). Still unanswered: Download book's place - ask at each
  download or a "Download to" setting.

## Zip 494 (on top of zip 493): notes only - Vega OS, the Fire TVs, 3D remotes
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files: CLAUDE.md,
demos/common/uVersion.pas (494).
- Next: VEGA OS and 3D REMOTES; Platform notes: FIRE TV.

- 11:30 - 11:35 the owner: the 2-Series Fire TV refused the 64-bit .apk;
  abilist "armeabi-v7a,armeabi" (Fire OS is 32-bit); "What about TWhisper
  and TFFMpeg?" - not used on Android; then the 32-bit build: "E8200
  AndroidManifest-merged.xml:49: resource drawable/tv_banner not found" -
  the banner's DeployFile entries (Class File, res\drawable-xhdpi) were
  Android64's only.

## Zip 495 (on top of zip 494): the Android 32-bit build for Fire TVs - the banner and the icons
NOT COMPILED. NO PACKAGE REBUILD (but EpubUnum and EpubUnumFMX must be
BUILT FOR ANDROID 32-BIT once). A .dproj IS IN THE ZIP:
demos/EpubReader/EpubReader.dproj (made on 228b2fa's - the pushed one;
its Platform / Config condition lines untouched). Files: that,
demos/common/uVersion.pas (495), CLAUDE.md.
- <Platform value="Android">True (the IDE's switch the owner made);
  Base_Android's launcher icons, adaptive icon, vectorized splash and
  notification settings = Base_Android64's (they were Delphi's FM_
  defaults); android\TvBanner_320x180.png deployed for Android too
  (Debug and Release, res\drawable-xhdpi\tv_banner.png).
- TO SEE (the 2-Series TV): Android 32-bit active, Run: installed, in
  Your Apps with the banner; the log's first line "Android" (no
  "64-bit"); the start as the Shield's. NOT KNOWN UNTIL IT RUNS: Skia's
  32-bit library deployed by the IDE; the SAF reader's pread64 on 32-bit
  ARM (an Int64 offset); the Fire TV remote's keys.

- 11:55 - 11:56 the owner: the 2-Series TV's log could not be pulled -
  adb pull "failed to stat ... Permission denied", run-as ... cat
  "Permission denied" (Fire OS keeps Android/data from adb and from
  run-as).

## Zip 496 (on top of zip 495): the debug log in logcat too (Android)
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/common/uDebugLog.pas, demos/EpubReader/README.md,
demos/common/uVersion.pas (496), CLAUDE.md.
- uDebugLog (ANDROID only): WriteRaw also hands its text to logcat -
  liblog's __android_log_write (declared here), priority INFO, tag
  "epubunum", in pieces of 3000 characters; the file as before.
- TO SEE (the 2-Series TV): the reader started, then
  cmd /c "adb -s 192.168.1.190:5555 logcat -d -v raw -s epubunum > C:\video\EpubReader-debug-ember32.log"
  - the same lines as the file (the header first). NOT KNOWN UNTIL IT
  RUNS: liblog.so found by name on Fire OS (it is on every Android);
  how much logcat keeps on the TV.

- 11:57 - 12:10 the owner: "it worked anyway - doesn't seem to download
  (could be slow?)"; logcat with 496 (12:06 - 12:08): logcat WORKS (tag
  epubunum, persist.log.tag = I on Fire OS; the buffer had lost the
  header). The TV: AFTCUD6595, Fire OS 8.1.8.6 (Android 11, SDK 30),
  2 GB RAM, 1366 x 768, zygote32. Public's list 0.9 s; Carol from the
  copy here (clip 74, the place kept); BookManager's Foundation and Empire
  streamed at once (1.5 s), its 523 MB copy kept in 16.9 s; DOWNLOAD BOOK
  WORKED - 17.9 s, copied from the cache's copy (eMMC ~30 MB/s) - so the
  book was kept TWICE (cache + Books, 1 GB on a small TV); and it left
  BookManager's view for Downloaded (the "nothing happened").

## Zip 497 (on top of zip 496): a downloaded book's copy in the cache is dropped
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uStreamBook.pas, src/uMain.pas,
demos/EpubReader/README.md, notes/Link-protocol.md,
demos/common/uVersion.pas (497), CLAUDE.md.
- uStreamBook: StreamDropCopy(AName) (new, after StreamCachedCopy): the
  cache's copy deleted, logged "cache: <book> - its copy dropped, the book
  is downloaded (N MB back)"; kept (logged) when it cannot be deleted.
- uMain DownloadBook: the closure (Book, a local of its own) calls it
  when the download came and the book is not the open one (FBookFile -
  that one is read from the copy until it is opened again).
- TO SEE (the TV): Download book of a streamed book played before (not
  the open one): "download: ... is on this device", then "cache: ... its
  copy dropped ... (523 MB back)". NOT KNOWN UNTIL IT RUNS: nothing new -
  a file delete.

- 12:17 the owner (497 not tried yet - the TV is upstairs): "the dpad
  left/right/up/down moved page around a little but not word so it
  immediately snapped back to current place again. Chapter change,
  however, works. Check what TVOS does". The code: a TV's remote on the
  page went to PadPress' pad actions - Up / Down View1.ScrollBy (3 lines),
  Left / Right View1.Page - and the reading's follow pulled the page back.
  ReaderTVOS (7f350e9, BookModel.move / sentence): Up / Down move the
  cursor a BLOCK, playing the sound from its first clip (not restarted
  when that is the clip lit - its zip 40), paused the place there; Left /
  Right the sentence back / on (the other readers' sentence rules; past a
  chapter's end the next chapter); nothing lit = the first clip at the
  cursor.

## Zip 498 (on top of zip 497): a TV remote on the page as the Apple TV's
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uMain.pas, demos/EpubReader/README.md,
demos/common/uVersion.pas (498), CLAUDE.md.
- PadPress (the page, FTV, a book with clips): Up / Down = TvMoveText(-1
  / 1); Left / Right = btnPrevClipClick / btnNextClipClick (sentence back
  / on - BACK_GRACE as before), TvMoveText(0) first when nothing is lit
  (CurrentWord < 0). A book with no sound, a pad, the keys: unchanged.
- TvMoveText(AStep) (new, last method): View1.ScrollBy(3 lines); the word
  in the middle of the page (WordAt at the middle line, then lines below
  and above, at 50 / 30 / 15 / 70 % across); its clip (ClipOfWord, else
  the next - ClipFromWord); the clip lit already = nothing (Apple TV zip
  40); else GoClip - playing, the sound from there; paused, lit, Play
  starts there. Logged "tv: remote Up - the reading from clip N (word W,
  the middle of the page)". A step is 3 lines, not the Apple TV's block
  (TEpubView has no block step).
- TO SEE (a TV): playing, Down - the text moves and the voice jumps to
  the sentence now in the middle; Up - back; Left / Right - the sentence
  before / after, the voice with it; paused, the same moves light the
  sentence and Play starts there. NOT KNOWN UNTIL IT RUNS: whether 3
  lines is too small a step on the TV (say - a bigger step is one number).

- 12:24 - 12:32 the owner, the Shield on 0.0.498 (12:29): screenshots by
  adb (screencap -p to /sdcard, then pull); "getting lots of these -
  ignore?" - the debugger's first-chance Exception "its storage is not
  there now ..." (zip 492's raise in BookFolderBooks: the old card
  720D-25F6 is still a books folder, read at every library shown - the
  log shows 4 - 6 showings in 30 s; the first one took 2 min with the
  debugger stopping); "Select Library is much too wordy - no space to
  actually see libraries" (the screenshot: the paragraph filled the box,
  Public cut off) - "BookManager : Your Own Books / Public : Free Older
  Books / Downloaded : Books you've copied here". The log also shows the
  USB drive as storage 2 (/storage/A090-7C7A/Android/data/... 7.47 GB
  free) - getExternalFilesDirs lists it: the reader has a folder of its
  own on the USB drive (for "Download to").

## Zip 499 (on top of zip 498): Select library's rows alone; a missing card without an exception
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uMain.pas, src/uStreamBook.pas, src/uBookImport.pas,
demos/EpubReader/README.md, notes/Link-protocol.md,
demos/common/uVersion.pas (499), CLAUDE.md.
- ShowLibraryChooser: FPadMenu.Show (no text) - BookManager "Your own
  books", each web library its About ("Free older books" - uStreamBook's
  WEB_LIBRARIES About shortened, its comment says it is the row's
  value), Downloaded "Books you've copied here", Back; the library shown
  selected first (the "Shown" values gone). LibraryChosen unchanged (the
  same rows).
- uBookImport BookFolderBooks: the missing root folder is a flag
  (Missing), its note set after Walk - no exception raised; "not a
  folder's address" said without one too.
- TO SEE (Shield): Menu > Select library: four rows with their words,
  all on the screen; no first-chance stops for the missing card; the log
  as before ("could not be read - its storage is not there now").

- 12:35 the owner (the Shield, 498): "Left/Right seem OK but Up/Down are
  erratic to say the least. Somtimes they end up half way thru a
  sentence" - zip 498 took the clip of the word in the MIDDLE OF THE PAGE
  after a 3-line scroll: mid-sentence, and where it landed depended on
  the layout.

## Zip 500 (on top of zip 499): Up / Down on a TV - a paragraph back / on, from its first sentence
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uMain.pas, demos/EpubReader/README.md,
demos/common/uVersion.pas (500), CLAUDE.md.
- TvMoveText: no scroll and no middle word while a word is lit; from
  CurrentWord - Down: the next paragraph's start (UnitEndOf(W,
  UNIT_PARAGRAPH) + 1, then ClipFromWord - past the document's end = the
  next chapter); Up: the paragraph before this one, going back past
  paragraphs with no clip of their own before the one being read (a
  heading); GoClip (playing: the sound from there; paused: lit). Nothing
  lit: the middle word as the start (Up / Down) or its sentence's start
  (AStep 0 - Left / Right). Logged "tv: remote Down - the next
  paragraph, from clip N".
- TO SEE (Shield): playing, Down - the voice at the next paragraph's
  first words, the page with it; Up - the paragraph before; never in the
  middle of a sentence.

- 12:38 the owner (500 on the Shield): "That's a lot better". 12:41
  (asked: ask at each download, or a Download to setting?): "Remember
  last download location and make that the default answer so there is
  as little need for user interaction as possible".

## Zip 501 (on top of zip 500): Download to - a memory card or USB drive, the last place first
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uMain.pas, src/uReaderSettings.pas,
demos/EpubReader/README.md, demos/common/uVersion.pas (501), CLAUDE.md,
archive/CLAUDE.002 (zips 480 - 489 moved there).
- uReaderSettings: TReaderSettings.DownloadTo ("downloadTo", written when
  set).
- uMain: FDownloadTo / FDownloadBook / FDownloadPlaces (new fields, last);
  MODE_DOWNLOAD_TO = 14. OwnBooksFolders (new): FBooksFolder + on Android
  <volume app folder>/EpubUnum/Books of every other volume StorageFolders
  lists (the Shield's USB drive: /storage/A090-7C7A/Android/data/...).
  DownloadBook: one place - DownloadBookTo(FBooksFolder) as before; more -
  Download to (FPadMenu.Show: "This TV" / "Drive <volume>", each "N GB
  free", Back; the row of FDownloadTo selected first); DownloadToChosen
  keeps the choice (SaveSettings) and calls DownloadBookTo (new - the old
  DownloadBook's body, the folder a parameter; the No room note names the
  place). The library: ScanTranscribed reads every own folder; the
  "Downloaded" label and Remove the copy's "own" test use them all
  (InOwnFolder, new). OnMissingVolume (new; Android /storage/<volume>/
  not there): BookThere keeps such a file, BookOnAwayVolume makes it faint,
  OpenRecent says "Not there now" - a drive taken out keeps its books.
- TO SEE (Shield, the USB drive in): Download book of a streamed book -
  Download to: This TV / Drive A090-7C7A with their free space, This TV
  first; Drive chosen - "download: Download to Drive A090-7C7A", the book
  on the drive, in Downloaded with the label; the next Download book -
  Drive first. The drive out: its books faint, "Not there now". NOT KNOWN
  UNTIL IT RUNS: the Shield writing to the drive's app folder (Android
  makes it; LinkFreeSpace of it).

## Zip 502 (on top of zip 501): the Fire TV remote's model and a Blender script that renders it a picture per button
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
tools/render_remote.py, art/remotes/firetv-remote.fbx,
art/remotes/README.md, demos/common/uVersion.pas (502), CLAUDE.md.
- The owner's Remote.fbx (an Amazon Fire TV voice remote, commissioned,
  CC0 - the README says so, no names): one mesh, materials Black / Grey /
  Logos, every button a loose part; the D-pad ring is hollow (no OK).
- render_remote.py (Blender 4.x, --background): splits the loose parts,
  puts each symbol with its button, names the buttons by place, adds the
  OK disc, then renders idle + voice, ok, back, home, menu, rewind,
  playpause, fastforward (pushed in 0.05, lit amber) and up / down / left
  / right (the ring tilted 4 degrees, its quarter lit) - RGBA, transparent,
  orthographic, 20 degrees from straight on; --height, --tilt, --blend.
  The render folder is not tracked yet (art/remotes/render/ - to commit or
  ignore when the pictures are kept).
- NOT KNOWN UNTIL IT RUNS (written without Blender): the parts found
  (the console's "render_remote: buttons ..." line and any "NOT FOUND"),
  the light (LIGHT_KEY / LIGHT_FILL at the top - a first guess), the
  press's depth and the ring's tilt (PRESS / RING_TILT), the FBX's axes
  after import (the camera is built from the model's own +Z / +Y).

- 13:04 - 13:07 the owner: PowerShell refused the command as given (a
  quoted program path needs "&", and "--%" keeps its own parsing off the
  arguments); with both, Blender 4.5.0 ran it: "buttons back (3 parts),
  fastforward (3), home (3), menu (4), ok (1), playpause (4), rewind (3),
  ring (1), voice (3)" - every button found, 13 PNGs in ~10 s. THE
  PICTURES: only the pressed button (and the ring's quarter) showed,
  cream-white - the body and every other button INVISIBLE: the FBX's
  materials carry TransparentColor 1,1,1, which Blender's importer takes
  as Alpha 0; the amber bleached by AgX and the glow. Placement and
  camera right (voice at the top, the rows, the ring's quarter where
  pressed).

## Zip 503 (on top of zip 502): the remote's pictures - the body and buttons opaque, the amber as amber
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
tools/render_remote.py, art/remotes/README.md,
demos/common/uVersion.pas (503), CLAUDE.md.
- material(): Alpha 1 and blend OPAQUE on every material (any other
  material name than Black / Grey / Logos made dark grey too); the view
  transform Standard, look None (not AgX); the lit glow GLOW = 0.4 (was
  1.5), a constant at the top beside LIGHT_KEY / LIGHT_FILL.
- The docstring and the README give the PowerShell form (& ... --%).
- TO SEE: the remote black with dark grey buttons and white symbols in
  every picture, the pressed one amber and in; the ring tilted. NOT
  KNOWN UNTIL IT RUNS: the brightness now that the body shows (LIGHT_KEY
  / LIGHT_FILL), whether a 0.05 press and a 4 degree tilt read at the
  size the readers show them.

- 13:10 the owner: 503 run - the whole remote shows now, but its face
  is a WHITE GLARE in every picture: the key area light (as big as the
  remote) sat where the face mirrors it into the camera (light 23 degrees
  above the normal, camera 20 below); the pressed button lost in it
  (Back vanished in firetv-back), no amber anywhere. The ring's tilt and
  the rows' places right.

## Zip 504 (on top of zip 503): the remote's pictures - lit from where the face cannot mirror it
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
tools/render_remote.py, demos/common/uVersion.pas (504), CLAUDE.md.
- The lights are SUN lights (strength independent of the FBX's units):
  key from the top left in front (SUN_KEY 3), fill from the right
  (SUN_FILL 1), a rim from behind the top (SUN_RIM 2 - outlines a black
  remote on a dark screen), the world an even white AMBIENT 0.35; none
  where the face reflects it at the camera. LIGHT_KEY / LIGHT_FILL gone.
- Materials satin (roughness 0.6, specular level 0.2); the body 0.025,
  the buttons 0.09 (a little lighter, to tell them from the body).
- The Pressed material: near-black surface + amber EMISSION 1.0 (GLOW) -
  amber whatever the light.
- TO SEE: a dark remote, the buttons a shade lighter, white symbols, the
  edges lit from behind; the pressed button amber and sunk. NOT KNOWN
  UNTIL IT RUNS: the brightness (SUN_* / AMBIENT at the top).

- 13:12 the owner: 504 run - THE PICTURES ARE RIGHT for voice, back,
  home, menu, rewind, playpause, fastforward and idle (a dark remote,
  lighter buttons, white symbols, the pressed one amber). Wrong: OK -
  the disc pushed under the body's face (top 0.60 - 0.05 below the face
  at 0.568), the ring's centre empty; up / down / left / right - the 4
  degree tilt sank the quarter pressed and its band into the body (two
  amber tips showing).

## Zip 505 (on top of zip 504): the remote's OK and D-pad pictures
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
tools/render_remote.py, demos/common/uVersion.pas (505), CLAUDE.md.
- A press never takes a button's top under the body's face: depth =
  min(PRESS, its top - the body's top - PRESS_CLEAR 0.012); the body's
  top measured from its parts and logged ("the body's face at 0.568").
- The OK disc's top 0.62 (was 0.60 - level with the ring's top 0.605);
  its press 0.04.
- RING_TILT 1.5 degrees (was 4).
- TO SEE: firetv-ok - the disc amber in the ring; up / down / left /
  right - the ring whole, the quarter pressed amber.

- 13:15 the owner: 505 run - ALL 13 PICTURES RIGHT (OK amber in the
  ring, each direction its quarter, the ring whole; "the body's face at
  0.568"). 13:17: "render on demand but keep the model, Remember to
  gitignore .blend1 as well as .blend etc". Still the owner's: where the
  pictures show in the readers (a Remote help page, or the picture
  beside a button's hint when pressed).

## Zip 506 (on top of zip 505): the remotes' pictures and Blender's files git-ignored
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files: .gitignore,
art/remotes/README.md, demos/common/uVersion.pas (506), CLAUDE.md.
- .gitignore: art/remotes/render/, *.blend, *.blend[0-9]* (Blender's
  numbered backups .blend1, .blend2 ...).
- The README: the pictures are rendered on demand, only the models kept.
- A reader that shows them will need them deployed (Android resources,
  a copy for ReaderTVOS) - rendered as a build step then, not tracked.

- 13:19 the owner: "As we're still testing use the amazon remote to
  represent the Shield (less walking up+down stairs) - tonight the Fire
  Stick arrives" (plugged into one of his monitors). Asked where the
  pictures show: "try both to start - I can always change my mind" -
  the picture at each press (507) and a Remote help page (508).

## Zip 507 (on top of zip 506): a TV shows the remote's picture at each press
NOT COMPILED. NO PACKAGE REBUILD. A .dproj IS IN THE ZIP:
demos/EpubReader/EpubReader.dproj (on 228b2fa's + zip 495 - nothing
pushed since; its Platform / Config condition lines untouched). Files:
that, demos/EpubReader/src/uMain.pas, demos/EpubReader/README.md,
art/remotes/README.md, demos/common/uVersion.pas (507), CLAUDE.md.
- .dproj: the 13 firetv-*.png from ..\..\art\remotes\render\firetv\ deployed
  (Class File, Android and Android64, Debug and Release) to
  assets\internal\remote\ - System.StartUpCopy (in the .dpr) puts them in
  TPath.GetDocumentsPath/remote. THEY ARE NOT TRACKED: rendered before
  an Android build (zip 506), or the deployment cannot find them.
- uMain: FRemoteBox / FRemoteImage / FRemoteText / FRemoteTimer /
  FRemoteShown / FRemoteLogged / FTvWhat (new fields, last); REMOTE_PRESS_MS
  1500, REMOTE_MODEL 'firetv', REMOTE_FOLDER 'remote' (after
  TV_OK_HOLD_MS); RemotePressed(AKey), ShowRemotePress(AName, ACaption),
  RemoteTimerTimer (new, last methods). TvKey keeps its words in
  FTvWhat; FormKeyDown calls RemotePressed after TvKey took a key, and
  for Back. The box: the window's bottom right, 45 % of its height, the
  picture fitted, the words under it ("OK: Menu", "Up", "OK - the book
  when it comes up, the menu when held" ...), 1.5 s, over everything.
  Logged once: "remote: the press pictures from <folder> (the first, up:
  504 x 1200, N ms)" or "remote: no picture <file> - rendered ... and
  deployed?".
- TO SEE (Shield / Fire TV): each D-pad, OK, Play / Pause, Back, Menu
  press - the remote, that button amber, its words; gone after 1.5 s.
  NOT KNOWN UNTIL IT RUNS: the IDE deploying files from outside the
  project's folder (..\..\art); whether System.StartUpCopy overwrites a
  picture already in the files folder (re-rendered pictures may need the
  app's data cleared or an uninstall); the load time of a 504 x 1200 PNG
  on the TV (logged - a smaller --height if slow); rewind / fast forward,
  Home and voice have no key here (no picture at their press).

- 13:25 the owner pushed 023645f "Remotes" = zips to 506 (507 came
  after). The push carries (1) his .dproj as the IDE keeps it - Config
  condition Debug, TargetedPlatforms 169106, the IDE's own entries -
  which 507's .dproj (made on 228b2fa's + 495) would have overwritten
  (his Config back to Release: zip 275 again); (2) the Android 32-bit
  build's output, demos/EpubReader/android/Debug and Release (196 files,
  80 MB: EpubReader.apk 24 MB each, classes.dex ...) - Delphi's
  Android\<config> output folder is the reader's own android\ icons folder
  on Windows, and .gitignore had Android64/ only.

## Zip 508 (on top of zip 507): 507's .dproj made again on the pushed one; Android 32-bit output ignored
NOT COMPILED. NO PACKAGE REBUILD. A .dproj IS IN THE ZIP:
demos/EpubReader/EpubReader.dproj - 023645f's (the push) + zip 507's 26
DeployFile entries, nothing else (its Platform / Config condition lines
as pushed). Files: that, .gitignore, demos/common/uVersion.pas (508),
CLAUDE.md.
- APPLY 507 AND 508 TOGETHER: 507's .dproj alone resets the Config.
- .gitignore: **/[Aa]ndroid/Debug/ and **/[Aa]ndroid/Release/. The files
  already pushed stay tracked until the owner untracks them (his commit):
  git rm -r --cached demos/EpubReader/android/Debug demos/EpubReader/android/Release
  (the 80 MB stay in the history).
- LEARNT: a .dproj zip is made on the LAST PUSH's file - fetch first
  even when "nothing was pushed" an hour ago.

Last number used: 508
