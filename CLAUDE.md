# CLAUDE.md - working rules for this repository

Read README.md first, then this file. Keep both up to date with every
change. The rules follow TWhisper's and TFFMpegAPI's CLAUDE.md (same
owner, same conventions); where this file is silent, theirs apply.

THE HISTORY IS IN `archive/CLAUDE.001`: every zip's section from 01 to
411 (the owner's words, what was measured, what went wrong), the
handovers of sessions 7 - 18 and the plans parked on the way; zips 412 -
457 are in `archive/CLAUDE.002`. It is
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
- PULL BEFORE CHANGING A .dproj, make the change on the repository's
  file; its `<Platform Condition="'$(Platform)'==''">` and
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
moves books between machines and streams them.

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
  (bookmanager://ID/path books read by blocks), uLicences; uMain's plain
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
  test_leaderboard.py, test_link.py. (make_bookmanager_icon.py is
  replaced by make_icons.py: to delete.)
- `notes/Building-distributions.md` (how every library and file of a
  distribution is made - keep in step), `notes/Windows-on-Arm.md`,
  `notes/Link-protocol.md` (zip 458: BookManager's link as the readers
  speak it - the tvOS reader's reference; KEEP IN STEP with uLink,
  uBonjour, uStreamBook, uReaderStreams, uReaderLink).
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
  empty library's menu, the Folders menu); it runs only while its panel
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
  from BookManager there; the Delphi readers do not have it yet.
- Finding each other: usually 1 - 3 s; ~60 s on the first run of a
  freshly built BookManager.exe (Windows Defender / firewall suspected,
  not proved).

## Where it stands (2026-11-29 14:27, end of session 21 - NEXT SESSION: THE iOS READER)

- SESSION 21 (2026-11-29 10:58 - 13:55) was the Apple TV's: the public
  library's domain and ReaderTVOS zips 35 - 42 (Select Library, the
  Public library streamed, the sentence's spaces, Carol's jerky sync, a
  book known by its dc:identifier) - see ReaderTVOS's CLAUDE.md. Here:
  zips 467 - 468 (notes) and 469 (what the TVOS work owed these notes).
- THE REPOSITORY: the owner's push c4487c2 "make UIs act same - more work
  needed + updates" = zips to 465 (checked 2026-11-28 21:39: every file as
  delivered); then 2b467d0 "r2 testing" = zip 466 (checked 2026-11-29
  11:00); then b4ed02d "r2 bucket public" = zip 467 (checked 14:26 - 468
  and 469 were not in it; 469 carries 468's notes too). Zips 469 - 470
  (notes) on top of it; PULL FIRST and check they are in.
- THE APPLE TV READER WAS UPLOADED to App Store Connect (2026-11-29
  14:24, build 43 - ReaderTVOS's push 8871974): the record "epubunum
  reader", Apple ID 6840623273, bundle com.epubunum.reader, free.
  OPEN, THE OWNER'S: "more work needed" to make the readers' UIs act the
  same - ask what is meant before guessing (the Apple TV's menus,
  library menu, Top Shelf and Play in the background vs the Delphi
  readers'?).
- Built: the iPad to zip 461 (20:25 "looks OK"); 462 - 463 applied, not
  reported on.
- THE READERS - what was last built where:
  - iPad: zip 461 (20:25 "looks OK": autoplay, also the open book chosen
    again). Done to zip 455 before (owner 16:15 "OK - iPad done").
  - Apple TV: the Swift reader WhisperBooks/ReaderTVOS - its zips to
    42 built and tested (2026-11-29 13:55 "Everything has been tested
    (just not thoroughly)"); the TVOS work paused - see its CLAUDE.md.
  - Android TV (Shield): last built at zip 402. Pixel 10a: before
    session 18. Desktop EpubReader: 2026-11-26. EpubBuilder: zip 354
    (uLink changed since - its pairing / sending to test). A Steam build:
    not since session 18. All of them carry today's zips (autoplay,
    the sentence default, Play in the background) unbuilt.
- BookManager: zip 459 applied (the device that is linking chosen) - its
  build with today's zips is part of item 2 below.
- THE OWNER'S PRIORITY (21:27): "Learn to read is outstanding but that's
  less important than a properly functioning application" - testing and
  fixing what is built comes first.
- uMain's split: stages 1 - 3b done (zips 416 - 430); stage 4 (the
  library grid, TLibraryView) not started - uMain is ~320 KB.

## Next, in this order

1. THE iOS READER TO MATCH OR SURPASS THE APPLE TV'S (owner 2026-11-29
   14:27: "Right - iOS next I guess - needs to match or surpass TVOS
   functionality. I'll do that in another session"). The Apple TV reader
   (WhisperBooks/ReaderTVOS, its CLAUDE.md and README) is the reference
   for what is new; the iOS reader is EpubReader (uMain and its units).
   What the Apple TV has that the iOS reader does not - CHECK EACH IN THE
   CODE FIRST, then one small zip each, the iPad built after each:
   a. SELECT LIBRARY (ReaderTVOS zip 37; notes/Link-protocol.md section
      10): a library chosen - BookManager or Public - instead of "Get
      books from BookManager" (the main menu, the empty library's menu,
      the Folders menu); none chosen = BookManager when paired, else
      Public; the library's title names it. ASK THE OWNER FIRST how it
      sits beside the iOS reader's OWN books (Documents, the Files app):
      a third row "This iPad", or the device's books always shown with
      the chosen library's?
   b. THE PUBLIC LIBRARY STREAMED: library.json (asked only while
      Public is shown, every minute until it answers; size optional - a
      1-byte range), the book by 512 KiB HTTP ranges (uStreamBook's
      blocks from https://public.libunum.com/... - TNetHTTPClient with a
      Range header, 206), the audio by ranges at its offset in the EPUB.
      THE AUDIO is the hard part - the iOS player is AVPlayer by raw ids
      (uPlayerIOS) and R2 has no /slice. Two ways, THE OWNER TO CHOOSE:
      (1) an AVAssetResourceLoaderDelegate made at run time as
      uNowPlaying makes its command target (objc_allocateClassPair /
      class_addMethod; plus a dispatch queue by dlsym), answering
      AVPlayer's byte requests with ranges of the book - the Apple TV's
      RangeAudio does this in Swift; (2) A LOCAL /slice: the reader
      serves http://127.0.0.1:PORT/slice?... itself, fetching the ranges
      from R2 (the HTTP side exists - TLinkServer; plain http to an IP
      address is outside ATS - the iPad's AVPlayer already plays
      BookManager's /slice by IP, with no ATS key in the iOS plist) - one way
      for every platform (Android's MediaPlayer, the desktops' FFmpeg
      take an http URL too). (2) is the recommendation.
   c. A BOOK'S IDENTITY BY dc:identifier (ReaderTVOS zip 41; the lending
      library's note below): the reading place and Recent kept under
      "id:" + the package's dc:identifier, so one book in two libraries
      is one book; today RecentIndexOf, the index's and the covers' MD5
      keep by file name. The old keys read once and moved.
   d. A RE-MADE BOOK READ AGAIN (ReaderTVOS zip 38): a book with the same
      name but another size gets its title, cover (and here its index)
      made again - check what the Delphi index / cover cache does now.
   e. A HELD UP / DOWN THAT DOES NOT MOVE THE SOUND does not restart it
      (ReaderTVOS zip 40: at a chapter's heading every repeat started
      clip 1 again) - check uMain's move while playing.
   f. Already the same - check only: autoplay (460 - 461), the sentence
      default (462), Play in the background (463), Now Playing's next /
      previous = a sentence (uNowPlaying nextTrackCommand /
      previousTrackCommand). The unit's spaces are lit (TEpubView lights
      the range - not affected by Gutenberg's <div id>).
   g. The iOS reader already does MORE than the Apple TV: its own books,
      copies kept and offers taken, Remove the copy, Learn to read, the
      lock screen.
   THE STORE (the same record - App Store Connect > "epubunum reader" >
   Add Platform > iOS; the app is free): CFBundleDisplayName is
   $(MSBuildProjectName) = "EpubReader" in all four iOS VerInfo_Keys -
   "epubunum" as the Apple TV's Home screen name (owner 2026-11-28 19:47);
   UIRequiredDeviceCapabilities = arm64 (the Apple TV's upload was
   refused without it - ReaderTVOS zip 43); the privacy manifest and the
   unused usage strings (item 3); a build number higher at each upload
   (CFBundleVersion is 1.0.0 - the .dproj's version info is not yet the
   zip's, see Versions); "Open in" (item 5). Ask the owner which of these
   he wants before the first iOS upload.
   OPEN, FROM SESSION 20: "more work needed" to make the readers' UIs act
   the same - ask what is meant (it may be this item).
2. A BUILD OF EVERY READER and BookManager with today's zips (Win64
   desktop, a Steam build, the Pixel, the Shield, the iPad; the Mac
   when it is used) - what the owner finds, fixed: THE LOG FIRST.
   Today's to see on each: a book opened plays at once (460 - 461), a
   new install highlights the sentence (462), Play in the background
   Off pauses on leaving / locking (463 - phones, tablets, TVs only).
3. The iOS app's TestFlight (with the Apple TV's - one App Store Connect
   record, Universal Purchase, bundle com.epubunum.reader): the Delphi
   app needs a privacy manifest too (PrivacyInfo.xcprivacy in the
   deployment - the APIs it uses: file dates, disk space; ask the owner
   how Delphi deploys it), ITSAppUsesNonExemptEncryption is in its
   VerInfo_Keys already; Delphi's unused usage strings out first.
4. THE PUBLIC LIBRARY (planned in ReaderTVOS's CLAUDE.md, owner 19:32 -
   19:46): library.epubunum.com (web/, Plesk PHP: library.json + counts
   by country only, nothing per person) with the EPUBs on Cloudflare R2
   under a domain of its own; a third source in the readers (the Apple
   TV first - App Review has no BookManager - then uStreamBook /
   uReaderStreams); its protocol beside BookManager's in
   notes/Link-protocol.md section 10 (zip 469); LibriVox books checked
   for UK / EU copyright.
   DONE ON THE APPLE TV (ReaderTVOS zips 37 - 41, tested): Select Library
   (BookManager / Public - owner 11:50: "a directory of libraries in
   reader ... publishers may require DRM ... no list just an option for
   now"; none chosen = BookManager when paired, else Public), the list
   from the bucket for testing, the books and audio by ranges, a book's
   identity its dc:identifier. NEXT HERE: (a) library.epubunum.com -
   owner 13:54: library.json "will eventually come from
   library.epubunum.com" (the Plesk PHP + counts by country; the list
   gives each book's full https://public.libunum.com/... address; then
   the Apple TV's list address changes); (b) the Delphi readers' Select
   Library and the web library (uStreamBook / uReaderStreams: blocks by
   HTTP Range, the audio by ranges at its offset - Android's MediaPlayer
   / FFmpeg / AVPlayer each need a way to play part of a remote file);
   (c) a book's identity by dc:identifier in the Delphi readers too
   (RecentIndexOf, the index's / covers' MD5 of the name - the lending
   library's note). THE APP IS FREE (owner 13:54).
   Owner 2026-11-29 11:04: it belongs to "a properly working app" - not
   a later extra.
   THE BUCKET: R2 librivox-library with a-christmas-carol.epub (91.89
   MB, 64 kbps) and a-scandal-in-bohemia.epub (27.39 MB). ITS ADDRESS
   (zip 467): https://public.libunum.com - the domain libunum.com
   registered at Cloudflare (2026-11-29, $11.17 a year), "public"
   because the books are open; the bucket's custom domain, minimum TLS
   1.2. Byte ranges served (the owner's curl 11:24: 206, Content-Range
   bytes 0-99/27390563, application/epub+zip, LHR). The r2.dev address
   is DISABLED (owner 11:31) - public.libunum.com is the only one. The
   costs: ~28 MB an hour of LibriVox audio, 100 novels ~23 GB ~$0.20 a
   month, egress free. Details in ReaderTVOS's CLAUDE.md, "The public
   library". library.json: in the bucket for testing (owner 11:50), at
   library.epubunum.com for real (owner 13:54).
5. NOT DONE (iOS): "Open in" (CFBundleDocumentTypes for epub) and the
   document picker - the owner called the iPad done without it; ask.
6. uMain's split stage 4 (TLibraryView: the library grid and the
   new-book scan - the biggest and riskiest, many form fields) - when the
   owner says. As stages 1 - 3b (zips 416 - 430): Delphi cannot spread
   TfrmMain over units, so what moves is what is not the form; ONE ZIP,
   NO BEHAVIOUR CHANGE, the new unit in EpubReader.dpr AND .dproj (pull
   first), its IFDEF branches kept exactly, built by the owner for Win64,
   Android64, iOS and a Steam build before anything else.
- Then the plan's order: a headless BookManager (activation through
  link.epubunum.com) -> Fire TVs -> Kindle Fire 8 last; the reader free
  + EpubBuilder a paid DLC on Steam (archive: "NEXT PLAN OF ACTION:
  EpubReader free, EpubBuilder a paid DLC"); the two builders
  (benchmark-only and full - ask which form the limited one takes).
- Later: BookManager's index sent ahead of a stream; family / local
  users with pictures and their own lists (owner: "for later on"); place
  sync between devices through BookManager; an interop test with a
  Storyteller-aligned book.
- LATER, BUT DESIGN FOR IT NOW - A LENDING LIBRARY (owner 2026-11-28
  12:41: another use besides learning to read is older people with
  failing mental capacity; "Assuming we were to open a Library we would
  have to account for books On Loan ... a count of books. For public
  domain we just mark our ownership as infinite but for books covered by
  copyright we would need to obtain and limit loans"). What it asks of
  the design:
  - a book's IDENTITY is not its file name (today RecentIndexOf, the
    index's and covers' MD5 of the name): a title id (the package's
    dc:identifier / ISBN + edition) and a copy id - new work in stages 3
    and 4 must not add to the file-name keying;
  - BookManager is the lending desk: per title its rights (public domain
    = unlimited) and copies owned; a loan = a copy lent for a time;
    /books carries rights, copies free, the due date;
  - the reader's TRecentBook gains rights, the loan's copy id and its
    due date; TReaderLink (stage 3) is where a loan is taken / returned;
  - Send to phone and the local copies (stage 4) would get round a
    count: a lent copyrighted book is streamed only, or its local copy
    is the loan and goes when it ends;
  - OPEN, THE OWNER'S: licensed lending normally means the publisher
    asks for enforcement (protection of the lent copy) - today the
    reader refuses copy-protected books; adding protection of our own
    is a policy decision, not to be assumed.
  - The older-reader use overlaps Learn to read (large text, a phrase at
    a time, a simpler menu): its own note when it comes.

### Reminders for the owner
- THE MULTICAST ENTITLEMENT: the form
  developer.apple.com/contact/request/networking-multicast can be sent
  before alpha (give https://www.epubunum.com as the URL and say why).
  Granted, it needs an EXPLICIT App ID com.epubunum.reader with
  Multicast Networking, a profile made for it by hand, the entitlement
  in demos/EpubReader/Entitlement.TemplateiOS.xml and IOS_BROADCAST =
  True in uReaderLink (uMain's until zip 430). A request has been refused with "use Bonjour instead".
- Before App Store review: take Delphi's unused default usage strings
  (location, contacts, camera ...) out of the iOS VerInfo_Keys.
- Before anything goes on a store page under a feature name ("Recito" is
  the favourite, archive: "A NAME FOR THE FEATURE"): the UK IPO search,
  classes 9 and 41.

### Open, the owner's to decide or answer
- ABOUT_COPYRIGHT is a placeholder; the repository has no licence file;
  Skia4Delphi's exact copyright line to check; Android libraries' Apache
  2.0 given as a notice, not the full text.
- The .dproj version info is not 0.0.N yet.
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

## Session 20 (2026-11-28 16:20 -)
- 16:20 "pull + continue": the push 7a1d9f7 "iOS Reader done - TV Time" =
  zips to 457 (version 457; BookManager's "device" texts there).

## Zip 458 (on top of the push 7a1d9f7): the link protocol note for the Apple TV
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files: NEW
notes/Link-protocol.md, demos/common/uVersion.pas (458), CLAUDE.md.
- Written from uLink, uBonjour, uStreamBook, uReaderStreams, uReaderLink
  and BookManager's uManager as they are at 457: the pieces and
  constants, ids and names, the UDP announcements and goodbye, finding
  BookManager without UDP (Bonjour + /info watching), every HTTP call
  with its answers and errors, pairing (ONE token, made by the reader,
  both ways; the reader keys it by BookManager's NAME, BookManager by the
  reader's id), streaming (/books every 20 s, /book blocks, /slice for
  the stored audio, cache copies, offers + /taken), uploads, and the
  Apple TV's list (section 9). Nothing of the code changed.
- RULE: a change to the link in those units changes the note in the same
  zip.

- 16:32 - 18:20: the Apple TV reader in Swift, WhisperBooks/ReaderTVOS
  (its own CLAUDE.md, its own zips ReaderTVOS-01 - 07: the project, the
  log, Bonjour + /info, the link panel and pairing, BookManager's books
  in its library, the icon, the launch screen). Built and run on the
  owner's Apple TV 4K (2017, tvOS 26.6.1): found, paired, 14 books
  listed - zip 458's protocol note was enough to write it from.

## Zip 459 (on top of the push dd39f53): BookManager chooses the device that is linking
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/BookManager/src/uManager.pas, demos/BookManager/README.md,
demos/common/uVersion.pas (459), CLAUDE.md.
- Owner 18:20 (the Apple TV reader deleted and installed again: a new
  linkId, the same name "Apple TV"): "Manager had a stale code so sat
  there waiting - had to change and pair". BookManager kept the old id
  chosen; it asks to pair by itself only for the device chosen.
- PhonesHeard, first: the device chosen not among those linking (FPhones,
  heard announcing) and exactly ONE other device linking = that one
  chosen (ChoosePhone: the stale code row closed, its pairing state
  reset), logged "phone: <name> (<id>) is linking and the device chosen
  (<name>) is not - <name> chosen"; the rest of PhonesHeard then asks it
  to pair at once when it is not paired.
- Also when the device chosen is an iPad that only streams and an Android
  phone opens its Get books from BookManager: the phone is chosen (the one
  in the user's hand).
- TO SEE: BookManager running with a device chosen, a reader installed
  again (or another device) opening Get books from BookManager: chosen
  within 2 s, the code on the device at once, nothing typed or picked.

- 20:11 the owner, with the Apple TV reader stable (ReaderTVOS zips 08 -
  21): "can we make the default action on entering a book to play
  automatically. For a newly opened book this is just the start, for one
  that's in-progress it's highlighted word. This should apply to all
  existing Delphi apps as well" - zip 460 (ReaderTVOS-22 the same).

## Zip 460 (on top of zip 459): a book plays as soon as it is opened
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uMain.pas, demos/EpubReader/README.md,
demos/common/uVersion.pas (460), CLAUDE.md.
- OpenPage (the open's last step, every platform) ends by queueing
  AutoPlay(FBookFile) (TThread.ForceQueue: the page is drawn first).
  AutoPlay: the same book still open, not opening, not playing, not in
  the library, not in Learn to read (Play says the unit again there), the
  book has clips - then btnPlayClick, as the Play button: from
  RestoreWord's FSeekClip (the word it was left at), else the first
  document's first clip (a new book's start). Logged "open: playing at
  once (clip N, where it was left)" / "(from its start)".
- TO SEE (each build: Win64, Android64, iOS, a Steam build): open a book
  read before - the sentence lit and the voice at once; a new book - from
  its start; Learn to read on - nothing plays. Not known until it runs:
  a desktop's first Play copies the book's audio out (Known, not done) -
  that wait now comes right after the open; a book reopened at the
  program's start (if the desktop does that) plays then too.

- 20:21 (460 on iOS): "open book - autoplay. Menu -> Library + open same
  book - no autostart" - zip 461.

## Zip 461 (on top of zip 460): the open book chosen again in the library plays too
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uMain.pas, demos/EpubReader/README.md,
demos/common/uVersion.pas (461), CLAUDE.md.
- Cause (the code, no log needed): OpenCover of the book already open
  only hides the library (the book is not read again), so OpenPage and
  its AutoPlay never ran. Now that branch queues AutoPlay(FBookFile) too
  - from where it was (FSeekClip / the clip it was paused at: btnPlayClick
  resumes), nothing when it still plays.
- TO SEE (iPad): a book playing, Menu -> Library, its cover opened: back
  on the page and playing at once; the log "open: playing at once ...".

- 20:25 461 built ("looks OK"); 21:02: "Make the default reading mode for
  new installs Highlight = Sentence + Highlight Type = All + Highlight
  Word = On. Do this across all platforms" - zip 462 (ReaderTVOS-27).

## Zip 462 (on top of zip 461): a new install highlights the sentence
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uMain.pas, demos/EpubReader/README.md,
demos/common/uVersion.pas (462), CLAUDE.md.
- FormCreate (before LoadSettings): FHighUnit := huSentence, FHighTrailing
  := False, FHighWord := True (it was huWord - Default). LoadSettings
  takes EpubReader.json's "highlight" over it, and SaveSettings always
  writes it, so an install that has a settings file keeps its own
  choice (also one never changed: written as "word"); only a new
  install (no file, or a file without the key) starts with Sentence /
  All / On.
- TO SEE: a fresh install (Android: the app's data cleared; iOS: the app
  deleted; desktop: EpubReader.json moved away) - a book read with its
  sentence lit pale and the word over it; the menu Highlight Sentence,
  type All, word On.

- 21:18 - 21:22 (the Apple TV, ReaderTVOS-29: Play in the background, Off
  by default): "you can't see the highlight out of app - which is it's
  big selling point ... minimal attraction to target market"; asked
  whether the iPad / Android get the same row: "OK" - zip 463.

## Zip 463 (on top of zip 462): Play in the background - a menu row, Off at first (phone, tablet, TV)
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uMain.pas, src/uReaderSettings.pas,
demos/EpubReader/README.md, demos/common/uVersion.pas (463), CLAUDE.md.
- MENU_BACKGROUND = 20 (MENU_LAST 20; "Play in the background" last in
  both TEXTS): on a TouchBuild only - the page's rows after
  MENU_HIGH_WORD, the library's after MENU_SPEED (MainMenuIds); value
  ON_OFF[FPlayBackground]; a choice / Left / Right toggles it
  (SetPlayBackground: kept, logged, SaveSettings).
- TReaderSettings.PlayBackground, EpubReader.json "playInBackground"
  (False when not there - a new install and every install so far).
- AppEvent, the app left (Android: WillBecomeInactive / EnteredBackground;
  iOS: EnteredBackground only - its inactive is a system question or
  Control Centre): FPlaying and not FPlayBackground = StopPlaying (paused:
  Play goes on from the word), logged "app: left - the book paused (Play
  in the background is Off)". iOS locking = EnteredBackground: the book
  pauses; the lock screen's player shows it paused and can play it.
- UIBackgroundModes=audio stays in the iOS VerInfo_Keys (On needs it).
- TO SEE (iPad, Pixel, Shield): a book playing, Home / the lock button -
  paused; back - paused at the word, Play goes on; the row On - the voice
  goes on as before. Desktops: no row, nothing changed.

## Zip 464 (on top of zip 463): notes only - session 20's handover
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files: CLAUDE.md,
archive/CLAUDE.002, demos/common/uVersion.pas (464).
- Owner 21:27: "do the handovers and we'll check them for completeness.
  Learn to read is outstanding but that's less important than a properly
  functioning application".
- "Where it stands" and "Next" written again; the Apple TV reader's
  repository in the map; the iOS link paragraph (Bonjour, no UDP); the
  rules of zips 432 / 440 / 458 copied to the rules; the sections of zips
  431 - 457 moved to archive/CLAUDE.002 (CLAUDE.md was 79 KB).

- 21:33 "pull + check both": the push 928c1b9 = zips to 463; 464 not in
  it - zip 465.

## Zip 465 (on top of the push 928c1b9): the handover again (464 was not pushed)
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files: CLAUDE.md,
archive/CLAUDE.002, demos/common/uVersion.pas (465).
- Zip 464's notes (the handover; zips 431 - 457 moved to the archive)
  with "Where it stands" saying the pushes (Epubunum 928c1b9, ReaderTVOS
  e61a738) and the owner's "make UIs act same - more work needed" as an
  open question.

## Zip 466 (on top of the push c4487c2): notes only - the public library's test bucket
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files: CLAUDE.md,
demos/common/uVersion.pas (466).
- 2026-11-29 10:15 - 10:40: R2's costs for 100 books; both reference
  read-along books uploaded to the R2 bucket librivox-library, public at
  its r2.dev address, byte ranges confirmed by the owner's curl (Next,
  item 3); "Where it stands" names the push c4487c2. The Apple TV reader
  had zip 32 meanwhile (ReaderTVOS: a new chapter shown from its top).

## Zip 467 (on top of the push 2b467d0): notes only - the library's domain, public.libunum.com
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files: CLAUDE.md,
demos/common/uVersion.pas (467).
- Owner 11:04: the public library belongs to "a properly working app";
  libunum.com registered at Cloudflare ($11.17 a year); 11:12 the
  subdomain "public" (the books are open). Connected as the bucket
  librivox-library's custom domain (R2 > the bucket > Settings > Custom
  Domains > Add - R2 makes the DNS record itself; Continue stays grey
  until the page is reloaded after the domain turns Active), minimum
  TLS 1.2 (Apple's apps need 1.2; 1.3 would shut out Windows 10's
  WinHTTP and Fire OS on Android 9). 11:24 the curl: 206 from
  public.libunum.com. Next, item 3 written again.
- cf-cache-status DYNAMIC: Cloudflare does not cache .epub by default -
  every read goes to R2 (10 M reads a month free). A Cache Rule for
  public.libunum.com can come later if the reads grow.

## Zip 468 (on top of zip 467): notes only - r2.dev disabled; no unzip commands
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files: CLAUDE.md,
demos/common/uVersion.pas (468).
- Owner 11:31: "I know how to unzip" (a standing rule now, "Working with
  the owner"); "I've already disabled the r2.dev" - Next, item 3 says so.

## Zip 469 (on top of zip 468): notes only - what the Apple TV's session 21 owed these notes
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files: CLAUDE.md,
notes/Link-protocol.md, demos/common/uVersion.pas (469).
- Owner 13:55: "That's the end of TVOS for now" - the notes ReaderTVOS's
  CLAUDE.md listed as owed: notes/Link-protocol.md section 10 (web
  libraries - the directory, Select Library and its default, library.json,
  ranges, the audio, a book's identity; "Open" is section 11 now); here
  the rule "one repository's zips at a time", the Apple TV's public
  library, Next item 3 (library.epubunum.com, the Delphi readers' side,
  the identity), the free app, session 21.

## Zip 470 (on top of zip 469): notes only - the handover for the iOS reader
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files: CLAUDE.md,
demos/common/uVersion.pas (470).
- Owner 14:24 - 14:27: the Apple TV reader uploaded to App Store Connect
  (build 43); the pushes checked (ReaderTVOS 8871974 = its zips to 43;
  Epubunum b4ed02d = zip 467 - 468 / 469 not in it); "iOS next I guess -
  needs to match or surpass TVOS functionality. I'll do that in another
  session so write a handover": Next item 1 (what the Apple TV has that
  the iOS reader does not, the audio's two ways, the store), the other
  items one down.

Last number used: 470
