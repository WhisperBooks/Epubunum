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
- WHAT A FILE OR A CALLER SAYS IS CHECKED BEFORE IT IS USED (zip 557,
  notes/code-audit-20261202.md): two lengths from a file are never ADDED
  before they are checked (range and overflow checks are off: write
  `K <= Length - P`, not `P + K <= Length`); nothing is allocated by a
  size a file gives before the size is checked against the file; a
  search goes on in the text itself (`Pos(X, S, From)`), never in
  `Copy(S, From, MaxInt)`; whatever needs no token (/pair) is limited
  for everybody together, not per try.
- A change to what Epub.Xml's tree or the walker makes raises
  INDEX_VERSION and LAYOUT_CACHE_VERSION (Epub.Book): the saved indexes
  and layouts are stamped by the ZIP's entries and do not notice.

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
- "From one place" (every limit) is PHP's REMOTE_ADDR; only behind a
  proxy of the site's own is `trusted_proxies` set in the settings file
  (zip 557). A `steam_id` proves nothing until Steam tickets are
  checked: it joins no other machine's person. On the link site a
  sign-in button and a code's "Yes, add it" are the two steps another
  site must not be able to take for a visitor.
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
  (TRecentBook, TLibrarySort, THighlightUnit, the KEYS,
  TReaderSettings + Read / WriteReaderSettings = EpubReader.json,
  SetBookMeta, LibraryOrderOf, RecentIndexOf); since zip 427
  uReaderStreams (TReaderStreams: the streaming finder, the watcher,
  Look = StreamLook, STREAM_LOOK_MS; the form's FStreams); since zip
  430 uReaderLink (TReaderLink: the link server and its finder, the
  panel's state, IOS_BROADCAST; the form's FReaderLink, kept for the
  form's life); since zip 552 uDifferences (the desktop's Differences
  window: a grid, rows given by uMain, a double-click calls back).
- `demos/EpubBuilder` - uBuilder (window, queue, Big Picture pad flow,
  benchmarks, link server), uCalibration (calibration on the clearest
  120 s of a reference text, diagnostics), uHistory (build history and
  estimates), uModels (catalogue, downloads, Core ML encoders),
  uCovers / uCoverPick, uBenchProgress, uMacWindow, EpubBuilder.sh;
  since zip 546 uBookMatch (folders dropped: TBookScan walks them on a
  thread, MatchFind pairs EPUBs with .m4b audiobooks - the rules in its
  header and the builder's README).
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
  needs read in Amazon's docs first), `notes/ui-design.md` (zip 564:
  THE READERS' UI - every decision on the library, its checks, its
  layout, pairing and the menus, marked DECIDED / BUILT / PROPOSED /
  OPEN, and where each reader stands; for ReaderTVOS and ReaderVega
  too. A CHANGE TO A READER'S UI OR LIBRARY RULES CHANGES IT IN THE
  SAME ZIP). OWED (owner 21:34 "I really should
  have a TVOS one too"): notes/tvOS.md - the Apple TV reader's notes.
- `art/remotes/` - the TV remotes' 3D models (the owner's, CC0; its
  README has each model's buttons and coordinates).
- `media/` - the reference texts (A Scandal in Bohemia = calibration and
  the Short benchmark, A Christmas Carol = Long; the .m4b git-ignored).
- `web/` - www, leaderboard, link (see above).
- `external/FastMM5` - a GIT SUBMODULE (github.com/pleriche/FastMM5,
  zip 548; GPL v3 or commercial): EpubBuilder's Windows DEBUG builds use
  it for leak stacks, never a release build. tools/project_check.py
  skips external/. A fresh clone needs `git submodule update --init`.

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

## Where it stands (2026-12-02 11:20, session 27 - a code review; the builder's queue as session 26 left it)

- SESSION 27 (2026-12-02 09:10 - ), on df0c6a5 "differences + drag
  folder queue": the owner asked for a code review, then for its first
  eight findings mended - ZIP 557, ONE zip for all of it (the files went
  to him as unnumbered zips on the way; 557 is all of them, the note,
  this file and the version). NOTHING OF IT IS BUILT OR RUN: no Delphi,
  no FPC, and the session was not allowed to run tools/test_link.py /
  test_leaderboard.py (test_link.py was CHANGED - its new checks have
  never run). What was found, what was changed, what it costs, what to
  check and what was left: `notes/code-audit-20261202.md` - read it
  before touching uLink's pairing, Epub.Xml's parser, Epub.Mobi,
  Epub.Zip's ReadBytes or either site.
- 557 RAISED INDEX_VERSION (4) AND LAYOUT_CACHE_VERSION (2): every book
  is indexed and laid out again once (owner 11:13: "I'll rebuild all
  books - makes for a good test"). The first thing to hear back: do the
  three packages and the programs compile, do the two Python tests
  pass, do well-made books give the same words (EpubConsole) - then
  pairing on the devices and the link site in a browser (the note's
  "To check before merging").
- TO UPLOAD with 557 (no SQL): leaderboard lib.php, api/register.php,
  api/submit.php; link index.php, lib.php.
- The session's deliveries from here: the zip and the note's changes,
  nothing else (owner 11:13).
- 00:35 the owner: "I'm processing a big queue now so claude.md handover
  seems like a good idea" - zip 556. The queue was made by the drop box
  (546 - 555). The next session: read what the owner sends from it
  first (Next 1); otherwise ask whether the Vega work (Next 2) or the
  Android TV shelf (Next 3) comes next.
- SESSION 26 (2026-12-01 21:16 - 00:35), zips 546 - 555 on 830ae67
  "sync", NOT PUSHED as far as known (ask which zips are in before the
  next one - 556 is on top of 555). EpubBuilder ("Creator"):
  - THE DROP BOX (546 - 547, non-Steam): folders dropped beside the
    queue, scanned (uBookMatch's TBookScan), EPUBs paired with .m4b by
    title words (MatchFind - each the other's best by 0.25, or no pair),
    pairs queued; the rest stay for Book / Audio. The owner's run 21:50:
    71 files, 24 jobs, 23 left; Wool unmatched (Next 1a).
  - OUTPUT NAMES: the book's dc:title to its first ':', ' - ', ' (' or
    ' [' (TitleFileName, 555), cleaned by OutputBaseName (547: bracket
    suffixes, _nodrm, spaces as underscores); the file name when there
    is no title. "Titles are a lot better now" (00:34).
  - FASTMM5 (548): external/FastMM5, a git submodule (a fresh clone
    needs `git submodule update --init`), Debug + Windows only; it found
    uMachine's never-freed gate - a TSpinLock since 549.
  - THE DIFFERENCES (550 - 554): where the text and the narration
    disagree, from the aligner's fixed points (Exact / Similar, rising)
    and a word-by-word comparison after normalising (554: hyphens,
    numbers as words, apostrophes). <output>.differences.txt; in the
    book as epubunum-differences.xml (manifest id eu-differences, not
    in the spine - older readers never open it; TEpubBook.Differences,
    DifferenceWords; TEpubWriter.AddDifference) - 551 CHANGED lib/: the
    PACKAGE REBUILD. The desktop reader's View > Differences... (552 -
    553, uDifferences: a grid, a double-click goes there) - a sketch,
    "will become a proper UI item later".
- BUILT AND RUN: 547 (the drop box, the names), 548 (FastMM5's log),
  554 / 555 by the owner's words. 549 - 553 compiled (552 after 553's
  fix); the differences in a built book and the reader's window: not
  reported yet.
- THE READERS - last built where: unchanged since session 24 (Shield
  0.0.537; Pixel 10a 0.0.489 / 537 being built; Ember 32" 495 - 496;
  iPad 478; Apple TV ReaderTVOS 43; desktop EpubReader 2026-11-26 -
  552 - 553 now; BookManager: 539 added the self-pairing - built?
  ask). ReaderVega: its own CLAUDE.md.
- LEARNT THIS SESSION (keep): TListBoxItem.ListBox is protected (use
  Owner); a TObject made in an initialization and never freed is a leak
  FastMM reports with no stack; TWhisper's WhisperSplitBookWords splits
  at spaces and long dashes only, so a hyphenated word is ONE book word
  Whisper hears as several - compare normalised tokens, not words.
- THE OWNER'S PRIORITY (2026-11-28 21:27): "a properly functioning
  application" before Learn to read.


## Next, in this order

1. THE BUILDER'S OPEN ENDS (session 26, zips 546 - 555) - the owner is
   running a big queue made by the drop box (00:35); read what he sends
   FIRST (the debug log's "drop:" lines, the .differences.txt files):
   a. WOOL DID NOT MATCH (00:30, before 555) - the owner drops the
      folder again. If it stays in the box: ask for the .m4b's file name
      and its title tag (the debug log), then a zip: the audio's MAIN
      title (cut at "_ " / ':' as TitleFileName does) counted for the
      half-of-the-audio's-words rule, and a "drop: not matched - X: best
      Y (book cover a, audio cover b, score s)" line per file left, so
      the next miss explains itself. MATCH_MARGIN and "if in doubt don't
      match" stay.
   b. THE DIFFERENCES (550 - 554): a book built again with 554 (Use
      saved transcript - quick): are the places real; send the wrong
      .differences.txt lines; DIFF_MIN_WORDS (3) / DIFF_CHANGED_MIN_WORDS
      (6) tuned from them. 551 (lib/, the package rebuild) and 552 - 553
      (the desktop reader's window) - built? a built book opens in the
      Shield / iPad / Apple TV as before (backward compatible)?
   c. OFFERED, NOT ANSWERED: the drop box's rows showing titles (the
      file name as the hint); Book / Audio's own drops limited to .epub
      / .m4b; a pad / TV way to step through the differences (Steam
      Input actions - gen_reader_input.py) and the lists in the other
      readers (ReaderTVOS, ReaderVega, Android); the drop box in a Steam
      build (today created only when NOT SteamBuild - the owner: "non-
      Steam for now").
   d. FASTMM5: a git SUBMODULE (external/FastMM5, Debug + Windows only);
      FastMM_FullDebugMode64.dll beside the Debug exe. 549's run should
      end with no box and no new event-log entry - not confirmed yet.

2. (WAS 1) A VEGA READER - WhisperBooks/ReaderVega (owner 2026-11-30 22:46
   "next vega"; the decision and the devices: notes/Vega.md). A NEW
   APP, as ReaderTVOS is: React Native for Vega (TypeScript), written
   from notes/Link-protocol.md, STREAMING ONLY (BookManager and the
   Public library), the Apple TV reader's behaviour as the model.
   STARTED IN SESSION 25 - ITS OWN CLAUDE.md IS THE STATE (attach it,
   add_repo WhisperBooks/ReaderVega; pushes are the owner's): zips 01 -
   21 by 2026-12-01 13:00 - pairing itself on BookManager (EpubUnum 539),
   the stick plays /slice (a cleartext policy in its manifest), seeks,
   speed, places kept by identity, the word lit, every page reachable
   (its zip 21). The owner builds on the Mac mini
   (his ReaderVega folder on the SN770 volume; the .vpkg under
   build/private/kepler/...). PUBLIC'S SOUND: the
   Worker (544 - 545) deployed 20:05 at
   https://epubunum-public-slice.libunum.workers.dev; zip 545's route
   (public.libunum.com/slice*) and the curl test - not reported back:
   ask, then the ReaderVega zip that uses it. ONE REPOSITORY'S ZIPS AT
   A TIME: Epubunum's notes owed by ReaderVega are listed in its
   CLAUDE.md.

3. (WAS 2) THE ANDROID TV SHELF - the books being read on the TV's home screen,
   as the Apple TV's Top Shelf ("Continue reading": ReaderTVOS's
   TopShelf.swift and its TopShelf extension) - the owner 2026-12-01
   11:31: the next Epubunum task, after the Vega work. Read 2026-12-01
   (Amazon's and Android's pages - to be read again before the code):
   - FIRE TV (Fire OS): no shelf of the app's own. Apps send
     recommendations to ONE shared "Recommended By Your Apps" row
     (Amazon's "Recommendations Overview (Fire TV)"); it shows only when
     at least 5 recommendations exist from all apps together; Fire TV
     orders it; not on the Fire TV Stick Basic Edition. The API by
     version (Amazon's "Send Recommendations that Include Amazon
     Extras"): before Android 14 the Android recommendations classes
     (Fire OS 5 / 6 / 7 - notification-based, with Amazon's extras);
     Android 14 and later the TV Provider library (channels).
   - ANDROID TV / GOOGLE TV (the Shield): the TV Provider's channels -
     the app's first ("default") channel is a row of its own on the
     home screen (Android's "Recommend content on the home screen").
   - EACH CARD: the cover, the title (and author), a deep link that
     opens the book at its place - the Recent list, kept by the book's
     identity (dc:identifier + '|' + title).
   - NOT KNOWN: what Delphi's Androidapi units reach of these classes
     (JNI imports of NotificationCompat / TvContractCompat, or a small
     Java .jar), and where the cover's picture must live for the
     launcher to read it (a content:// provider?). Ask before a zip
     that needs Java.
   - VEGA: NO HOME-SCREEN SHELF for a book app - Amazon's Vega 2.0 pages
     have only Content Personalization (Continue Watching / Next Up for
     movies and TV shows) and Live TV (channels, the Recent and On Now
     rows) - recorded in ReaderVega's CLAUDE.md too.

4. (WAS 3) EVERY PAGE REACHABLE IN EVERY READER - the owner 2026-12-01 13:00
   ("this needs to go in epubunum too"). The pages before a book's first
   narrated chapter (title page, epigraph, preface - files with no media
   overlay) cannot be reached on the Apple TV (owner 12:55, Death's End):
   ReaderTVOS opens at the first file with an overlay and its Up / Down
   stop at a file's ends; only Left at the very first sentence goes back.
   ReaderVega zip 21 is the model: Up at a file's top = the file before,
   at its last block; Down at its foot = the next file; Play on a file
   without a voice = the next file with one, from its start; the waiting
   line named by the contents, else the book's title. To do: ReaderTVOS
   the same (a ReaderTVOS zip, its own session); check the Delphi readers
   on a TV remote / game pad (EpubReader's chapters list and Prev / Next
   go by FChapterWord - whether a TV's keys reach those files) and on the
   phones; copy what is missing.

5. (WAS 4) THE FIXUPS - ALL DONE BUT e (group 5) - notes/Code-audit.md's
   groups, in its order, ONE ZIP EACH,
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
6. (WAS 5) ANDROID - THE LOGS, READ FIRST WHENEVER THEY COME: the PIXEL with
   537 (the owner building it at 22:40) and the EMBER 32" with the
   32-bit build of 537 (tomorrow; the logcat command under FIRE TV):
   streaming and Download to on a phone, one "library: showing" at a
   start then "listed N ms ago - not again", "heard - shown when its
   list comes", 531's "kept by its identifier now" once at a book
   read before, the touch menu's rows, the Ember's Menu key on the
   empty box. THE SHIELD'S LOGS OWED for 520 - 527 (each zip's TO SEE, archive):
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
7. (WAS 6) iOS, OPEN: TestFlight's processing result (the privacy manifest -
   above); before App Review: NSAllowsArbitraryLoads out (BookManager by
   IP and 127.0.0.1 need no ATS exception - an
   NSAppTransportSecurity key the IDE writes: find where it comes from),
   the launch image (still Delphi's FM_LaunchImage - the Apple TV's
   launch logo on navy), the store page (screenshots, privacy policy URL
   on www.epubunum.com, the public books' rights - Carol is Project
   Gutenberg #46). "Open in" (CFBundleDocumentTypes) - ask.
8. (WAS 7) THE iOS READER vs THE APPLE TV'S, still to check (session 22 did a -
   b): c. a book's identity by dc:identifier (RecentIndexOf, the index's
   and covers' MD5 still key by FILE NAME - one entry per file name is how
   471's library and 474's download move a book between libraries); d. a
   re-made book (same name, another size) read again; e. a held Up / Down
   that does not move the sound does not restart it (ReaderTVOS zip 40).
9. (WAS 8) THE PUBLIC LIBRARY'S SITE: library.epubunum.com (web/, Plesk PHP:
   library.json with "downloadable" / "streamable", counts by country
   only); WEB_LIBRARIES' ListUrl (uStreamBook) and the Apple TV's
   Libraries.directory change with it. The bucket and its address:
   archive/CLAUDE.002, zips 466 - 468, and ReaderTVOS's CLAUDE.md.
10. (WAS 9) A BUILD OF EVERY OTHER READER and BookManager with today's zips (Win64
   desktop, a Steam build; the Mac when used) - the log first.
- Then the plan's order (owner 21:04; Vega moved up 22:46): Android
  finished (its logs, 3) -> A VEGA READER (1) (Fire TV Sticks) -> a headless BookManager -> Fire OS TVs ->
  Kindle Fire 8 last; the reader free + EpubBuilder a paid DLC on Steam.
- OTHER PLATFORMS after the Vega work (the owner 2026-12-01 17:32 -
  17:43; notes/OtherPlatforms.md): BookManager's CORS, then ONE web
  reader for LG webOS (the owner's TV and developer account) and Samsung
  Tizen (a ~GBP 160 F6000 test set). The public library's /slice: zip 544.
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

(Zips 480 - 557 - sessions 23's zips, 24 - 27, the handovers 528 and 556,
the code review's zip 557: moved to `archive/CLAUDE.002` in zip 562;
`grep -n "## Zip 557" archive/CLAUDE.002`.)

## Session 28 (2026-12-03 04:00 - ) - the readers to one UI; first the desktops' own library
- THE OWNER'S AIM (04:15): "epubunum's readers all need a standardised UI
  and functionality. Android / TVOS have the closest to required layout.
  The Win / Mac / Linux readers currently only work with local book
  folders. They need to also be able to use remote book libraries
  provided by BookManager / fpcBookManager and the remote R2 public
  library" - then (04:16) "To start with the local library on Windows /
  Mac / Linux needs attention" and (04:17) "Only 10 out of a larger
  number of titles are currently visible. There should be no limit to
  the number of books in a library."
- TOLD: uMain already has File > Select library..., Public, pairing and
  BookManager's streaming on a desktop (zips 484 - 489, run on Win64 as
  far as pairing; never against a BookManager on another machine) - not
  answered yet whether his build shows otherwise. HIS STEAM INSTALL IS
  OLD: the log's "Build: 2026-11-24 13:45, bf53bf2" (no Version line) -
  before zip 325 and before 484 - 489, so it has neither.
- This session cloned all four repositories (Epubunum, fpcBookManager,
  ReaderVega, ReaderTVOS) read-only; no Delphi, no FPC, nothing built.

(Zips 558 - 563 - this session's first six: no limit, the scrolling grid,
the BookManager choice, a library's whole view, the library bar, the
files looked for - moved to `archive/CLAUDE.002` in zip 569; what they
decided is in `notes/ui-design.md`.)

(Zips 564 - 570 - notes/ui-design.md begun, the kept copy played, the
look's settings proposed, FFmpeg and "Connection: close", the
narration's start, the spinner, the pad's steps: moved to
`archive/CLAUDE.002` in zip 578.)

## Zip 583 (on top of zip 582): the library menu's "Show unavailable books"
NO PACKAGE REBUILD. No new unit, no .dproj (581's still owed its line).
NOT COMPILED. Files: tools/gen_reader_menu.py, the three GENERATED
(uReaderMenu.pas, notes/reader-menu.md, notes/reader-menu.json),
demos/EpubReader/src/uMain.pas, demos/EpubReader/src/uReaderSettings.pas,
notes/ui-design.md, demos/common/uVersion.pas (583), CLAUDE.md.
- 08:20 the owner: "Currently AppleTV has 3 versions of the same library
  showing when only one is active (Pi5). That needs verifying here soon
  as well." READ IN THE CODE (nothing run): ReaderTVOS StreamLibrary
  keeps `lists` by BookManager id for ever and `entries(of:)` shows every
  book of every list - no merge by identity. THIS reader: one entry per
  book (DropDoubleBooks, BookKey = id, else the file name) moved to the
  copy that is there (RehomeBooks). ASKED TO CHECK: BookManager's count
  in the title against the Pi's; the log's "double(s) taken out" /
  "now read from another copy". NOT ANSWERED YET.
- 08:32, of a book only an absent BookManager has (faint, or left out):
  "Both are valid - could make it a user choice in the menu 'Show
  unavailable books?'"
- The table: UNAVAILABLE "Show unavailable books" (MENU_UNAVAILABLE 23),
  in "library" after SORT, no condition. MENU_REVISION 3. Rows: state 1
  12, state 2 16.
- uMain: FHideUnavailable (settings "hideUnavailable", absent = shown,
  as before); UnavailableHidden(name) - bsAway / bsUnreachable, not the
  open book, not bsUnreachable within LIB_LOOK_MS (the spinner; tmLibLook
  draws again and it goes); DrawLibrary skips them (Hidden), both titles
  "... (N unavailable, not shown)"; an empty library with Hidden says so.
  The row: On / Off, the menu stays, RedrawLibrary behind it.
- Also: Big Picture's empty Downloaded said "the menu's Open a book" -
  the row 582 took out; the words now name Select library only.
- NOT KNOWN: all of it running; whether the cover selected (the pad's
  frame) lands sensibly when books leave; a touch build's empty library
  (its box of rows) says nothing of the hidden ones.
- OWED: ReaderTVOS - one cover per book across its kept lists, and this
  choice (its own zip, its own repository); notes/ui-design.md 1 rule 6a
  is the rule.

## Zip 584 (on top of zip 583): Text size and Speed out of the library's menu
NO PACKAGE REBUILD. No new unit, no .dproj (581's still owed its line).
NOT COMPILED; uMain.pas NOT CHANGED (the table only). Files:
tools/gen_reader_menu.py, the three GENERATED (uReaderMenu.pas,
notes/reader-menu.md, notes/reader-menu.json), notes/ui-design.md,
demos/common/uVersion.pas (584), CLAUDE.md.
- 08:41 the owner: "Text Size + Speed = Only in Book".
- The table: SIZE and SPEED out of "library". MENU_REVISION 4. Rows:
  page 21, state 1 10 (a desktop 9), state 2 14.
- uMain's branches for the two rows are by MENU_ number and are left:
  they answer only when the row is in the list (the page's).
- NOT KNOWN: it running. A desktop's Ctrl +/- and the bar's speed are
  not the menu and are as they were.

## Zip 585 (on top of zip 584): the library "Cached"; the library's rows out of the page's menu; Exit below About
NO PACKAGE REBUILD. No new unit, no .dproj (581's still owed its line).
NOT COMPILED. Files: tools/gen_reader_menu.py, the three GENERATED
(uReaderMenu.pas, notes/reader-menu.md, notes/reader-menu.json),
demos/EpubReader/src/uMain.pas, demos/EpubReader/src/uStreamBook.pas,
notes/ui-design.md, demos/common/uVersion.pas (585), CLAUDE.md.
- 08:49 the owner: "Select Library, Library, Library Order, Cover of
  this book, Book storage, Remove the copy on this device = Not in Book
  / Exit below About (All menus) / Remove the copy on this device =
  Library - Book selected and downloaded/cached / New library marked
  'Cached' - same as 'Downloaded' but only in cache".
- The table (MENU_REVISION 5): LINK, SORT, COVER, STORE, REMOVE out of
  "page"; LIBRARY there with "touch" - MY CAUTION, SAID TO HIM: a pad's
  B, Esc and a desktop's bar button go back to the library; whether an
  iPhone / iPad has any way but this row was not found in the code. One
  line of the table to take it out. ABOUT before EXIT in both menus.
  Rows: page 16 (a desktop 15), state 1 10, state 2 14.
- MenuRowOff(MENU_REMOVE) = no book, or DeviceCopyFile gives none: in
  ANY library, and the cache's copy of a streamed book counts again
  (527's "only in Downloaded, never a stream" is REVERSED by the owner's
  line). A desktop's own files: never (DeviceCopyFile, as before).
  AskRemoveCopy's words name the book's library, not always BookManager.
- CACHED: uStreamBook LIBRARY_CACHED = 'cached', StreamHasCopy (the
  file is there - no check, no drop, no "used" mark). uMain: ShownLibrary
  takes it (both branches), LibraryName 'Cached', LibraryHides (Cached
  shows the streamed books with a copy and nothing else), CachedCount,
  LibraryRows' row after Downloaded (faded with none; Android's Choose a
  books folder is now index +3), LibraryChosen, EmptyLibraryTitle
  'Nothing cached', the desktop's empty words, WebLook and
  LibraryListedCount leave it alone, the bar button's hint.
- NOT KNOWN: all of it running. A desktop's cache is written only while
  a streamed book is read (StreamCacheBook: "when there is room") - so
  whether the owner's desktop HAS any cached book is to be seen (the row
  faded = none). A cached book in Cached with its library away should
  open (StreamReachable is true with a copy) - not seen. Covers in
  Cached carry no "Cached" label.
- OWED: ReaderTVOS / ReaderVega have no Cached library (do they keep
  whole copies at all? not looked).

## Zip 586 (on top of zip 585): a cached book's cover says "Cached"
NO PACKAGE REBUILD. No new unit, no .dproj (581's still owed its line).
NOT COMPILED. Files: demos/EpubReader/src/uMain.pas, notes/ui-design.md,
demos/common/uVersion.pas (586), CLAUDE.md.
- 08:57 the owner: "Some will be moved to submenus / If server is off
  Downloaded / Cached don't show but the books do"; 08:58 "If a book is
  cached do we have all of it?" (YES: FetchWhole into a .part, put in
  place when whole; its size checked against the library's when read);
  09:02 a screenshot, BookManager's library with the Pi off: "Foundation,
  Interesting Times and Guards, Guards are all in cache but not marked
  like Ender's Shadow is (it is in local library)". (Magician and The
  Stars My Destination were bright and unmarked too.)
- MarkDownloaded(AImg, AWord = 'Downloaded'); DrawLibrary: a streamed
  book with StreamHasCopy gets 'Cached', in every library.
- SEEN IN THAT SCREENSHOT: the build's grid (7 columns, the current book
  2x2), Unavailable shades, the Downloaded label. Which build - not said.
- NOT KNOWN: it running; the label on a cover whose copy is being made
  appears at the next drawing of the library, not when the copy lands.
- NEXT: submenus (the owner: "Some will be moved to submenus").

## Zip 587 (on top of zip 586): submenus - "Reading" and "Settings" (a first cut)
NO PACKAGE REBUILD. No new unit, no .dproj (581's still owed its line).
NOT COMPILED. Zips 578 - 580 moved to archive/CLAUDE.002 with this one.
Files: tools/gen_reader_menu.py, the three GENERATED (uReaderMenu.pas,
notes/reader-menu.md, notes/reader-menu.json),
demos/EpubReader/src/uMain.pas, notes/ui-design.md,
demos/common/uVersion.pas (587), archive/CLAUDE.002, CLAUDE.md.
- 08:57 the owner: "Some will be moved to submenus"; 09:03, of two more
  cached books in his screenshot, "Yeah, missed them :)". WHICH ROWS GO
  WHERE HE HAS NOT SAID: the layout here is MINE, to be marked up.
- The table (MENU_REVISION 6): SUBMENUS {parent row: rows}, each ending
  BACK; new rows READING 24, SETTINGS 25, BACK 26; new condition
  "library" (mcLibrary). The script refuses: a submenu in a submenu, no
  BACK last, a row in a menu AND in that menu's submenu, BACK in a
  menu's own list. Generated: TReaderSubRow, READER_MENU_SUB (flat:
  Parent, Id, Conds); the note's table says "in Settings".
  page: Play, Back to the book, Contents, Speed, Text size, Reading >,
  Library (touch), Download book (touch), Settings >, About, Exit = 9 on
  a desktop, 11 at most. library: Open book, Download book, Remove,
  Cover (the four with a book), Select library, Library order, Books
  folders (Android), Settings >, About, Exit = 5 / 9 on a desktop.
  Reading: Highlight, Highlight type, Highlight word, Learn to read,
  Back. Settings: Dark mode, Show unavailable books and Book storage
  (library), Play in the background (touch), Controls, Back.
- uMain: FSubRow (the parent's MENU_ + 1; 0 = none), FSubKeep;
  MainMenuIds (RowShown; a submenu's rows from READER_MENU_SUB);
  ShowPadMenu (FSubRow := 0 when the menu was not showing; the arrow;
  the title); SelectMain OPENS the list the row is in when it is not in
  the one shown (so every "ShowPadMenu; SelectMain(MENU_X)" in the unit
  lands on its row wherever the table puts it); PadMenuChoose
  (IsSubMenu, MENU_BACK); PadPress: B / Esc in a submenu = SubMenuBack,
  Menu closes.
- NOT KNOWN: all of it running. A KNOWN EDGE: the menu closed inside a
  submenu, then Select / View (the chooser, not ShowPadMenu) and Back -
  LibraryChooserBack's SelectMain(MENU_LINK) puts it right in the
  library; elsewhere the stale submenu could show once.
- A STANDING RULE: a submenu and its rows are the tables' (SUBMENUS);
  uMain knows no submenu by name.

## Zip 588 (on top of zip 587): the submenu "This book"; a submenu closed shows its caller
NO PACKAGE REBUILD. No new unit, no .dproj (581's still owed its line).
NOT COMPILED. Files: tools/gen_reader_menu.py, the three GENERATED,
demos/EpubReader/src/uMain.pas, notes/ui-design.md,
demos/common/uVersion.pas (588), CLAUDE.md.
- 09:10 the owner: "Library, book selected / Leave Open Book as an
  option then add a submenu 'This Book...' -> Download book, Remove the
  copy, Cover of this book / Rule - Submenus should be stack-like - i.e.
  close one and the calling menu is visible."
- The table (MENU_REVISION 7): THIS_BOOK "This book" (MENU_THIS_BOOK 26;
  BACK is 27 now - the numbers are the generator's, never written in
  uMain), a book's row; library: OPEN_BOOK, THIS_BOOK [book], LINK ...;
  SUBMENUS THIS_BOOK: DOWNLOAD, REMOVE, COVER (each omit_off), BACK.
  Rows on a desktop: state 1 5, state 2 7, page 9. Its words are "This
  book" (the row's arrow in place of his "...").
- uMain: MainMenuIds.HasRows - a submenu's row is left out when none of
  its rows but Back would show; the box's title in "This book" is the
  book's; STACK: PadPress Menu as Back = SubMenuBack in a submenu,
  PadMenuClose (a tap beside) too.
- NOT KNOWN: it running. The stack is ONE deep (FSubRow; the script
  refuses a submenu in a submenu) - deeper needs a list of parents.

## Zip 589 (on top of zip 588): the book's submenu is "Highlighting" (three rows)
NO PACKAGE REBUILD. No new unit, no .dproj (581's still owed its line).
NOT COMPILED; uMain.pas NOT CHANGED (it names no submenu but
MENU_THIS_BOOK, for the title). Files: tools/gen_reader_menu.py, the
three GENERATED, notes/ui-design.md, demos/common/uVersion.pas (589),
CLAUDE.md.
- 09:14 the owner: "In a book / Highlighting... -> Submenu Highlight,
  Highlight Type, Highlight Word / = smaller menu".
- The table (MENU_REVISION 8): READING renamed HIGHLIGHTING
  ("Highlighting", MENU_HIGHLIGHTING 24), its rows the three and Back;
  LEARN back in "page" after it. page on a desktop: Play, Back to the
  book, Contents, Speed, Text size, Highlighting >, Learn to read,
  Settings >, About, Exit = 10 (12 at most on a touch build).
- ASKED: where Learn to read goes (the book's menu is over 8 with it).

## Zip 590 (on top of zip 589): a book's menu is headed with its title
NO PACKAGE REBUILD. No new unit, no .dproj (581's still owed its line).
NOT COMPILED. Files: demos/EpubReader/src/uMain.pas, notes/ui-design.md,
demos/common/uVersion.pas (590), CLAUDE.md.
- 09:15 the owner: "In Book - Menu should be headed with Book Title".
- ShowPadMenu: Title := MenuBookTitle whenever MenuBook <> '' (the open
  book on a page - MenuBook gives FBookFile there; it was the library's
  selected book only). Cut at 40 characters, as before. Submenus:
  their row's words ("This book": the book's title).
- NOT KNOWN: it running. Learn to read's place: still not answered.

## Zip 591 (on top of zip 590): BookManager chosen while it is away shows its library when books of it are known
NO PACKAGE REBUILD. No new unit, no .dproj (581's still owed its line).
NOT COMPILED. Files: demos/EpubReader/src/uMain.pas, notes/ui-design.md,
demos/common/uVersion.pas (591), CLAUDE.md.
- 09:20 the owner: "If you select a library (BookManager) that is
  offline you get the 'Get books from BookManager' screen. It is
  POSSIBLE that you already have some content from that BookManager. It
  seems more sensible to display that library IF you have downloads or
  cached copies (the Get Books can remain I guess - you can just cancel
  it to get at the cached books this way) ... without this tweak there
  is no way to access cached copies". (Which build he ran - not said;
  585's Cached library is another way, if he has it.)
- LibraryChosen, row 0: Known also counts what BookManager's view would
  show (ShownBookCount with the choice set for the count); the link
  panel only when BookManager was the library shown ALREADY (chosen
  again) - or, as before, with nothing known and none up (the library
  shown stays, FLibraryPending). Else: the choice kept, ShowLibrary.
- NOT KNOWN: it running. With "Show unavailable books" Off and nothing
  cached, the library shown is empty and says so (583's words).

## Zip 592 (on top of zip 591): Learn to read in Settings; Play / Pause a TV's row, Back to the book a phone's
NO PACKAGE REBUILD. No new unit. THE .dproj: uReaderMenu.pas (zip 581,
now in archive/CLAUDE.002 with 582) is in the .dpr - the owner built
581 - 586 at 09:26, so his .dproj has it; not pushed yet (project_check
says so here until it is). NOT COMPILED. Files:
tools/gen_reader_menu.py, the three GENERATED,
demos/EpubReader/src/uMain.pas, notes/ui-design.md,
demos/common/uVersion.pas (592), archive/CLAUDE.002, CLAUDE.md.
- 09:23, of 591: "this is consistent with what the user sees if a
  library is disconnected while they are viewing it" (ui-design 6).
  09:25 "going to try out the latest batch then if that's all OK I'll do
  a full Steam build and deploy across platforms"; 09:26 "581-586 are
  already in" (BUILT by him - nothing said against them).
- 09:32: "Learn to Read can go into Settings / Play/Pause + Back To Book
  have little function with keyboard/joystick so should be omitted (but
  the play/pause has uses in TV Readers)".
- The table (MENU_REVISION 9): conditions page (mcPage), tv (mcTV),
  finger (mcFinger); PLAY [tv]; RESUME [finger] - MINE, said to him;
  LEARN in SETTINGS [page]. A desktop's page: Contents, Speed, Text
  size, Highlighting >, Settings >, About, Exit = 7.
- uMain.MainMenuIds.RowShown: the three conditions (FTV; TouchBuild and
  not FTV; not LibraryShowing).
- NOT KNOWN: it running; 587 - 591 not reported on yet.

## Zip 593 (on top of zip 592): a long title heading a menu is cut at its subtitle
NO PACKAGE REBUILD. No new unit, no .dproj. NOT COMPILED. Files:
demos/EpubReader/src/uMain.pas, notes/ui-design.md,
demos/common/uVersion.pas (593), CLAUDE.md.
- 09:35 the owner: "Download is valid for some Android devices (e.g.
  ShieldTV)" - OWED: omit_off on the page's DOWNLOAD (no faded rows),
  held until he has tried the batch.
- 09:39 a screenshot - SEEN: 592 BUILT AND RUNNING (so 587 - 592
  compile): a desktop's book menu, keyboard, 7 rows (Contents, Speed,
  Text size, Highlighting >, Settings >, About, Exit), headed
  "Magician: The Sunday Times..." - "The advertising dc:.... they put in
  books makes it thru to menus".
- MenuBookTitle: longer than TITLE_MAX (40) -> cut at the first of
  ': ', ' - ', ' (', ' [' (not within the first 3 characters), then
  "..." if still too long. The library's record is not touched.
- NOT KNOWN: it running. The same title elsewhere (a desktop's window
  caption, notes, the Remove question) is as it was.


Last number used: 593
