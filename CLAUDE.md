# CLAUDE.md - working rules for this repository

Read README.md first, then this file. Keep both up to date with every
change. The rules follow TWhisper's and TFFMpegAPI's CLAUDE.md (same
owner, same conventions); where this file is silent, theirs apply.

THE HISTORY IS IN `archive/CLAUDE.001`: every zip's section from 01 to
411 (the owner's words, what was measured, what went wrong), the
handovers of sessions 7 - 18 and the plans parked on the way; zips 412 -
430 are in `archive/CLAUDE.002`. It is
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

Related repositories (each with its own CLAUDE.md): WhisperBooks/TWhisper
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
    with structs (lock-screen controls next).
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
- iOS: no broadcast without the entitlement - BookManager is found by a
  TYPED ADDRESS (asked at "Get books from BookManager", kept as
  "managerHost"; TLinkFinder.Watch asks GET /info every 2 s;
  announcements go unicast to it). BookManager shows its address on the
  Send to phone tab. Bonjour next (below).
- Finding each other: usually 1 - 3 s; ~60 s on the first run of a
  freshly built BookManager.exe (Windows Defender / firewall suspected,
  not proved).

## Where it stands (2026-11-28 16:15, end of session 19)

- THE REPOSITORY: the owner's push bb0fe66 "iOS Reader done - TV Time"
  = zips to 456 EXCEPT zip 449 (BookManager's "device" texts: its
  uManager.pas and README.md were 448's) - sent again as zip 457. Pull
  before touching a .dproj.
- iPad DONE (owner 16:15 "OK - iPad done"), built and run to zip 455:
  Bonjour (BookManager found whichever starts first), no UDP taken on
  iOS, the lock screen + Control Centre with the cover, streaming with
  copies kept in Library/Caches, books sent while streaming (BookManager
  offers, the reader takes them into its Books folder and reads its own
  copy), Remove the copy on this device (the only copy too), the touch
  library (tap selects, hold 0.25 s opens), the library's menu without
  faded rows, no key hints by touch, BookManager gone faint in ~10 s.
- BookManager (Windows) to zip 449/451: lists a reader that only streams
  ("iPad - streaming"), Send checked / Send all new offer to it; "device"
  in its texts; Bonjour advert.
- Android TV (Shield) last built at zip 402; Pixel 10a before session
  18; desktop EpubReader last seen 2026-11-26; EpubBuilder not built
  since zip 354 (uLink changed since - its pairing / sending to test).
  The zips since touch them too (uLink, uPadMenu, uMain): a build of
  each is due.
- uMain's split: stages 1 - 3b done (zips 416 - 430); stage 4 (the
  library grid, TLibraryView) not started - uMain is ~316 KB again.

## Next, in this order (owner: "Now iOS then tvOS")
0. SPLIT uMain (owner 2026-11-28 11:25 "y") - stages 1 - 3b DONE; stage 4
   waits until the owner says (tvOS comes first: item 3).
   uMain.pas is 350 KB / 10,200 lines (30 % PasDoc - KEPT: the owner
   asked whether to strip it; no). Delphi cannot spread TfrmMain over
   units, so what moves is what is not the form, in stages, ONE ZIP A
   STAGE, each built by the owner for Win64, Android64 and iOS (and a
   Steam build) and seen to behave the same before the next. NO
   BEHAVIOUR CHANGE in any stage.
   1. DELIVERED, NOT BUILT (zip 416): every plain routine out (uMain 350
      -> 302 KB, 10,217 -> 8,861 lines) into uReaderFiles, uChapters,
      uReaderCovers, uOpenWith, uReaderUtil.
   1b. BUILT on iOS (11:43 "same as before"); Win64 / Android64 not said.
   2. DELIVERED (zip 420): uReaderSettings - built on iOS (12:15
      "Looks OK").
   3. The link and streaming as classes the form owns - BEFORE Bonjour,
      so Bonjour goes in them, not in uMain. 3a DELIVERED, NOT BUILT (zip
      427, BUILT on the iPad 13:00 - streaming as before): the streaming,
      TReaderStreams (Bonjour's place: it feeds its
      finder's Watch). 3b DELIVERED, NOT BUILT (zip 430): the link server
      of Get books from BookManager, TReaderLink (the panel itself
      stays).
   4. The library grid and the new-book scan (TLibraryView) - the
      biggest and riskiest (many form fields).
   Each new unit: in EpubReader.dpr AND EpubReader.dproj (pull first),
   PasDoc on everything, its IFDEF branches kept exactly. Expected
   uMain ~280 KB after 1 - 2, ~180 - 200 KB after all four.
1. DONE in session 19: Bonjour (zips 433 - 438), the lock screen and
   Control Centre (439 - 440).
2. NOT DONE (iOS): "Open in" (CFBundleDocumentTypes for epub) and the
   document picker - the owner called the iPad done without it; ask.
3. tvOS (Apple TV) - NEXT, IN A NEW SESSION (owner 16:15 "Might be an
   idea to do Apple TV on new session"). THE LAST READER TO BUILD, in
   Swift, a NEW repository; owner 2026-11-28 13:05: "Exactly the same
   functionality, different platform" (500 KB persistent storage there;
   caches purgeable - so its books streamed from BookManager, copies in
   the cache as zip 443). What it must speak is BookManager's link as
   the Delphi reader does - the reference is demos/common/uLink.pas
   (TLinkServer's routes: /info, /pair, /books with "offers", /book by
   512 KB blocks, /slice with HTTP ranges, /taken, /bye; tokens as a
   header or ?token=; X-Link-Client) and demos/common/uBonjour.pas
   (_epubunum._tcp, TXT app / id / v); the reader's side in
   demos/EpubReader/src/uStreamBook.pas and uReaderStreams.pas. THE
   PROTOCOL NOTE IS WRITTEN (zip 458, session 20): notes/Link-protocol.md
   - section 9 is the Apple TV's list. Next: the new repository (its name
   and owner the owner's - ask), its CLAUDE.md, then the Swift app. The
   tvOS app is NOT Delphi: none of this file's Delphi rules apply there;
   its own CLAUDE.md.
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

## Session 19 (2026-11-28 09:58 -)
- Zips 409 - 430 (the typed address, the screen kept on, uMain's split
  stages 1 - 3b, BookManager's tabs and paired names, the lending library
  note): their sections are in `archive/CLAUDE.002` (moved in zip 448;
  `grep -n "## Zip 427" archive/CLAUDE.002`).

## Zip 431 (on top of zip 430): a BookManager's books reachable only once it answered
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uStreamBook.pas, demos/common/uVersion.pas (431),
CLAUDE.md.
- TStreamServer.Answered: set when a list came (StreamRefresh's success),
  reset by StreamServerLost and when the BookManager is heard at another
  address or port; StreamReachable needs it. A one-off failed list does
  NOT reset it (no new flicker while BookManager runs).
- Its first answer counts as a change (the library is shown again even
  when the list is the same as before - BookManager back after a
  restart).
- What it means: at a start, BookManager's books are faint until its list
  comes (normally well under a second); an announcement with nothing
  answering leaves them faint. (A typed NAME, not an address, could flip
  the host between the name and the announced address and so reset it -
  not the case here: 192.168.1.63 both ways.)

- 13:39 zip 431's logs (the iPad started with BookManager closed, then
  BookManager): the books "not heard on the network yet" and faint until
  its list came - as meant. Refuse, then a pairing: "when pairing if a
  pair is successful the dialog should automatically close. Currently you
  have to press Done" - zip 432.

## Zip 432 (on top of zip 431): the link panel closes by itself after a pairing (TV, iPhone / iPad)
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uMain.pas, demos/EpubReader/README.md,
demos/common/uVersion.pas (432), CLAUDE.md.
- Where FStreams is made (a TV, iOS) the BookManager's books are streamed
  after pairing: LinkPairedHere starts tmLinkClose (1.5 s, made at the
  first pairing) and LinkAutoClose does what Done did (now LinkDone: stop,
  hide, the library) - if the link is still running; log "link: stopped -
  paired - its books are streamed, the panel closed by itself".
- Not at once: TLinkServer queues OnPaired BEFORE it writes the pairing's
  answer (the token) - freeing the server in the event could cut it off.
  RULE: never free a TLinkServer inside one of its own events.
- An Android phone keeps the panel open: books are sent through it.

- 13:45 "bonjour": BookManager's side zip 433, the reader's zip 434 (the
  name with /books, planned as 433, waits).

## Zip 433 (on top of zip 432): BookManager as a Bonjour service (Windows)
NOT COMPILED. NO PACKAGE REBUILD. A .dproj IS IN THE ZIP
(demos/BookManager/BookManager.dproj: one DCCReference added, nothing
else). Files: NEW demos/common/uBonjour.pas, demos/BookManager/
BookManager.dpr, BookManager.dproj, src/uManager.pas, README.md;
demos/common/uVersion.pas (433); CLAUDE.md.
- uBonjour: TBonjourAdvert (Windows: dnsapi.dll's DnsServiceConstruct-
  Instance / Register / DeRegister / FreeInstance by GetProcAddress -
  Windows 10 1809 on, an older one starts and logs why not). Service
  "<name>._epubunum._tcp.local", host "<DNS host name>.local" (Windows'
  own addresses), the server's port, TXT app / id / v. The completion
  callback (Windows' thread) logs and sets an event in a record of its
  own (TAdvertSignal) - left behind if the deregistration is not
  confirmed in 2 s, so a late callback finds it. An instance the
  callback is handed is freed unless it is the request's.
  TBonjourBrowser (iOS, dns_sd by dlsym) is in the unit too - used from
  zip 434.
- BookManager: FBonjour made after StartServer (only with a server),
  "bonjour: <State>" logged; freed in FormClose right after SayGoodbye
  (deregistration = mDNS goodbye) and in FormDestroy.
- TO SEE: BookManager's log "bonjour: advertised as ..." then "bonjour:
  "...". is on the network"; from the Mac `dns-sd -B _epubunum._tcp
  local.` lists it, `dns-sd -L "BookManager on <PC>" _epubunum._tcp
  local.` gives host and port; at closing "taken off the network".

## Zip 434 (on top of zip 433): the iPhone / iPad reader finds BookManager by Bonjour
NOT COMPILED. NO PACKAGE REBUILD. A .dproj IS IN THE ZIP
(demos/EpubReader/EpubReader.dproj: one DCCReference added, nothing
else). Files: demos/EpubReader/EpubReader.dpr, EpubReader.dproj,
info.plist.TemplateiOS.xml, README.md, src/uReaderStreams.pas;
demos/common/uVersion.pas (434); CLAUDE.md.
- uBonjour's TBonjourBrowser (zip 433's unit): a thread - DNSServiceBrowse
  (_epubunum._tcp, local.), poll on DNSServiceRefSockFD (250 ms steps,
  ends within a second), ProcessResult runs the callbacks on it; a name
  added is resolved (DNSServiceResolve, 5 s) and its host's IPv4
  addresses asked (DNSServiceGetAddrInfo, 3 s; 169.254 left out); every
  change reported as all 'address:port' (OnFound queued with its own
  copies). dlsym from /usr/lib/libSystem.B.dylib (poll too). Errors named
  in the log: -65555 NoAuth (no NSBonjourServices), -65570 PolicyDenied
  (Local Network off).
- NSBonjourServices = (_epubunum._tcp) written as an array in
  info.plist.TemplateiOS.xml (VerInfo_Keys has no arrays) - not a .dproj
  change.
- TReaderStreams (iOS): FBonjour made in Start, freed first in Destroy;
  FHost (typed) + FFound watched together by Rewatch (a found address the
  same as the typed host is left out); SetHost goes through Rewatch.
- TO SEE (the iPad, BookManager 433 running): "bonjour: looking for ...",
  "bonjour: found "BookManager on <PC>" at <ip>:47821 (<PC>.local.)",
  "stream: Bonjour finds BookManager at ..."; BookManager closed: "...
  left the network", "Bonjour finds no BookManager now". The real test:
  managerHost emptied (or a wrong address typed) and BookManager still
  found. Not known until it runs: the callbacks' calling (arm64 C ABI),
  the sockaddr layout read, and whether iOS asks Local Network again.
- NEXT: the typed address optional (Get books from BookManager asks only
  when Bonjour found none), the panel's announcements to Bonjour's
  address; the name with /books.

- 14:03 zip 434 RUNS (the iPad reinstalled, BookManager 434): the Local
  Network question 13:56:08 - 13:57:49; BookManager registered 13:58:00
  ("is on the network" from Windows' callback); the iPad's Bonjour found
  it 13:59:08 (192.168.1.63:47821, Monster.local.) - 68 s after the
  registration (the browse had started before the question was
  answered; iOS's browse queries back off - a reader started with
  BookManager running is the next look). Paired through the panel with
  1.2.3.4 typed (the watcher: "1.2.3.4 does not answer; BookManager ...
  answers at 192.168.1.63:47821"), the panel closed by itself (432), 14
  books in, prepared, Foundation streamed with audio. Each watcher round
  now waits for 1.2.3.4's time-out (/info every ~3.8 s, not 2). Also an
  "announcement from 192.168.1.63" heard at 13:58:40 with no address
  watched - so some UDP from BookManager does reach the iPad.

## Zip 435 (on top of zip 434): no address asked when Bonjour has found BookManager
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uMain.pas, src/uReaderLink.pas, README.md;
demos/common/uVersion.pas (435); CLAUDE.md.
- StartLink (iOS): a BookManager among FStreams' peers (App
  BookManager, a port) = StartLinkServer at once, "link: BookManager
  heard at <host> - no address asked"; none = AskManagerHost as before.
  An address typed that no heard BookManager has as its host (port cut
  off) is forgotten (SetManagerHost(''), logged) - 1.2.3.4 here.
- The link's announcements already go to every BookManager heard
  (TLinkServer.Direct), so Bonjour's find needs nothing more there.
  TReaderLink's log line says "finds BookManager by Bonjour" / "asks ...
  and where Bonjour finds it".

## Zip 436 (on top of zip 435): a streaming reader's name with its list call too
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/common/uLink.pas, demos/EpubReader/src/uStreamBook.pas,
demos/BookManager/README.md; demos/common/uVersion.pas (436); CLAUDE.md.
- TLinkClient.NewHttp sends X-Link-Client (URL-encoded) whenever its
  client name is set - every call of every TLinkClient (BookManager's
  own calls now carry "BookManager on ..." too; nothing reads it there
  but BookManager's OnClient).
- StreamRefresh's client is made with StreamClientName ('EpubReader'
  when empty), so /books every 20 s names the reader: the iPad of 14:00
  ("paired: 34babef9... ()") and the Shield (192.168.1.60) are named
  without a book block.
- TO SEE: BookManager's log "paired: <id> is iPad", the Reader tab
  "Paired with: iPad (streaming now)". Built: the reader (iPad) and
  BookManager (uLink).

- 14:13 "manager must be running before reader otherwise it just ask for
  an address" (435: nothing heard = AskManagerHost). 14:14 logs of the
  other order (BookManager first, 14:11:32): Bonjour found it 5 ms after
  the browse started, no address asked, paired, the panel closed by
  itself, "paired: d22adfb9... (iPad)" - zips 434 - 436 work. The
  reader-first case is zip 434's 68 s.

## Zip 437 (on top of zip 436): Get books from BookManager never asks for the address first
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/common/uBonjour.pas, demos/EpubReader/src/uReaderStreams.pas,
src/uMain.pas, README.md; demos/common/uVersion.pas (437); CLAUDE.md.
- TBonjourBrowser: while nothing is found the browse is deallocated and
  started again every BONJOUR_AGAIN_MS = 10 s (a new browse queries at
  once; iOS's own backs off - zip 434: 68 s); LookAgain (any thread, a
  flag) does it at once ("bonjour: looking again (asked)").
  TReaderStreams.LookAgain passes it on (iOS).
- StartLink (iOS), nothing heard: "link: no BookManager heard yet -
  Bonjour looks again; the panel waits", FStreams.LookAgain,
  StartLinkServer - the panel opens and waits as on a TV.
- The panel (iOS): "Looking for BookManager on this network (Bonjour).
  Not found? Address... types the one its Reader tab shows." when no
  address is kept, else the address; the watch note under either. A row
  Address... (AskManagerHost; its answer goes to SetManagerHost and the
  panel again; an empty answer drops a kept address). The rows are
  FLinkRows (LINK_ROW_ADDRESS / REFUSE / CANCEL / DONE) - the choose
  handler reads them instead of counting.
- TO SEE: the reader started first, BookManager ~20 s later: the panel
  opened at once, then BookManager found within ~10 s ("bonjour: found
  ..."), BookManager asks to pair by itself.

- 14:20 "Once paired it goes back to No Books yet and sits there"; 14:24
  logs of another try (436, the reader first at 14:21:17, BookManager
  14:21:25 - the clocks within 0.1 s by the /pair call): 14:21:23.5 "an
  announcement from 192.168.1.63" BEFORE BookManager started (the one
  before closed 14:20:58.5); Bonjour heard the name (iOS's cache - the
  closed one's) and "no host or port in 5 s" at 14:21:27.3 (the new one
  registered 14:21:26.1) - and never again; the panel opened on the
  stale announcement, BookManager asked to pair (35.4), then 14:21:38
  "link: stopped - BookManager closed" - a "bye" heard 40 s after the old
  one's goodbye, BookManager running all the while. So UDP reaches the
  iPad 13 - 40 s late (also 13:00:59, 13:25:51 - the "phantom"
  announcements). The second try (14:22:11, a fresh announcement)
  paired, closed by itself, 14 books in. The first report's own log was
  gone (its BookManager log: /books only 20 s after pairing).

## Zip 438 (on top of zip 437): iOS takes no UDP; Bonjour resolves again
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/common/uLink.pas, demos/common/uBonjour.pas,
demos/EpubReader/src/uReaderStreams.pas, README.md;
demos/common/uVersion.pas (438); CLAUDE.md.
- TLinkFinder.IgnoreAnnouncements: UdpRead returns at once (peers only
  from Watch). TReaderStreams.Start sets it on iOS and logs "stream:
  announcements on UDP not taken here ...". The link panel on iOS uses
  that finder, so a late "bye" no longer ends it (BookManager's goodbye:
  POST /bye, and Bonjour's "left the network").
- TBonjourBrowser: the 10 s re-browse runs while no name has an address
  (437: while no name at all), and each name without an address is
  resolved again then ("bonjour: "..." resolved again") - a name iOS kept
  from a closed BookManager answers once the new one is up.
- TO SEE: the reader first, BookManager after: no "stream: heard ... an
  announcement" lines; "bonjour: ... resolved again" then "found ..." ;
  Get books from BookManager waits (437) and pairs; no "link: stopped -
  BookManager closed" while it runs.

- 14:29 zips 437 - 438 built: "OK, looks good now - continue" - next in
  the order: the lock-screen controls.

## Zip 439 (on top of zip 438): the lock screen and Control Centre (iOS)
NOT COMPILED. NO PACKAGE REBUILD. A .dproj IS IN THE ZIP
(demos/EpubReader/EpubReader.dproj: one DCCReference added, nothing
else). Files: NEW demos/EpubReader/src/uNowPlaying.pas,
demos/EpubReader/EpubReader.dpr, EpubReader.dproj, src/uMain.pas,
src/uPlayer.pas, src/uPlayerIOS.pas, README.md; demos/common/uVersion.pas
(439); CLAUDE.md.
- uNowPlaying (iOS; stubs elsewhere): NowPlayingStart makes a class at run
  time (objc_allocateClassPair "EpubUnumRemoteTarget", class_addMethod
  'q@:@' cdecl routines, objc_registerClassPair), one object of it, and
  adds it as the target of MPRemoteCommandCenter's play / pause /
  togglePlayPause / nextTrack / previousTrack / changePlaybackPosition
  (setEnabled: YES); skipForward / skipBackward off. Each method only
  ForceQueues the command (own copies) and answers Success.
  changePlaybackPosition's event: positionTime by objc_msgSend as a
  Double (arm64: no _fpret). NowPlayingShow: an NSMutableDictionary with
  MediaPlayer's own key constants (dlsym of the NSString variables:
  MPMediaItemPropertyTitle / Artist / PlaybackDuration,
  MPNowPlayingInfoPropertyElapsedPlaybackTime / PlaybackRate) into
  MPNowPlayingInfoCenter.defaultCenter's nowPlayingInfo; NowPlayingClear
  sets nil. MediaPlayer.framework dlopen'ed.
- uMain (iOS): StartSound ends with NowPlayingStart ("lock screen: ..."
  logged); NowPlayingCommand: play (if paused) = btnPlayClick, pause (if
  playing) = StopPlaying, toggle = btnPlayClick, next / previous =
  btnNextClipClick / btnPrevClipClick (the sentence), seek = GoClip of
  ClipAt(FAudioPath, t); logged "lock screen: <button>". UpdateNowPlaying
  from UpdateControls (every clip change, play, pause): told again only
  when playing / paused changed, the file changed, or the place is 2 s
  off where iOS has moved it on to (FNowElapsed + ticks x FNowRate);
  cleared in the library. The FNow* fields and NowPlayingCommand are
  {$IFDEF IOS} (no H2219 elsewhere).
- uPlayer: TReaderPlayer.Duration (virtual, 0); uPlayerIOS returns
  FDuration.
- TO SEE (the iPad): play a book, lock it - the title, author, bar and
  place; pause / play / next / previous from the lock screen and Control
  Centre move the reader the same (the highlight follows when unlocked);
  the bar dragged goes to that place; the library shown = the lock
  screen's player gone. Not known until it runs: class_addMethod's IMPs
  being called (the types string), the keys found by dlsym, whether iOS
  shows the bar without an artwork.

- 14:40 zip 439 on the iPad: "Yes with no image" - the lock screen and
  its buttons work; no cover (none was sent).

## Zip 440 (on top of zip 439): the cover on the lock screen
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uNowPlaying.pas, src/uMain.pas, README.md;
demos/common/uVersion.pas (440); CLAUDE.md.
- NowPlayingShow gains ACoverFile (uMain passes CoverFile(FBookFile), the
  library's PNG). Artwork(file): made once per file (the one before
  released): [UIImage imageWithContentsOfFile:] retained, then
  [[MPMediaItemArtwork alloc] initWithBoundsSize:{600,600}
  requestHandler:block] - the CGSize as two doubles (HFA: d0 / d1), the
  block in x2. The block is a GLOBAL block literal written out (Blocks
  ABI: isa = _NSConcreteGlobalBlock by dlsym from libSystem, flags
  BLOCK_IS_GLOBAL, invoke = ArtImage(block, w, h) cdecl returning the
  retained UIImage, a descriptor {0, size}) - Block_copy hands a global
  block back as it is. Skipped when the class does not answer
  initWithBoundsSize:requestHandler: or the file is not there yet.
- RULE (Apple APIs by raw ids): a block with nothing captured = a global
  block literal in a unit-level variable; CGSize / CGPoint by value = two
  Double arguments.
- TO SEE: the cover beside the title on the lock screen and in Control
  Centre. A crash when the lock screen shows = the block (the log's last
  lines say how far it got).

- 14:43 "Manager says the phone iPad - Connection inactive when it's
  streaming. Won't let me pass a book over ... I want to send the entire
  book I'm playing right now"; asked how (the iPad pulling, or
  BookManager sending while streaming): "2)" - BookManager sends while
  the iPad streams. 14:46 "The connection isn't inactive - it's
  streaming".

## Zip 441 (on top of zip 440): BookManager offers books to a reader that streams
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/common/uLink.pas, demos/BookManager/src/uManager.pas,
demos/BookManager/README.md; demos/common/uVersion.pas (441); CLAUDE.md.
- uLink TLinkServer: SetOffers(id=path lines), FOffers under FLock;
  BooksJson(AToken) adds "offers" (path, name, size) for the caller's id
  (FTokens' value of its token); MayGet(APath, AToken) also lets an
  offered path be read, wherever it is; POST /taken?path=&error= drops
  the offer and queues OnTaken(AId, APath, AError) (own copies).
  TLinkClient.Taken(APath, AError).
- BookManager: StreamingNow(id) (a call in the last STREAMING_MS = 30 s,
  now a unit const); the chosen device not heard but streaming shows
  "<name> - streaming", lblPhoneLink "Streaming - books sent to it are
  offered ...", PhonesHeard's status says so; tmPeers runs FillPhones +
  UpdatePhoneLink. SendToPhone: paired + not linking + streaming =
  OfferToPhone (FOffers id=path, FOfferNotes path=state, server told,
  "offer: ..." logged) instead of PhoneReady's refusal; the phone's
  space check is the reader's then. ServerTaken: "on <name>" / "refused
  by <name>" in the list and the status.
- The reader that takes them: zip 442. Until then BookManager only lists
  them (a reader before 442 ignores "offers").

## Zip 442 (on top of zip 441): the reader takes the books offered
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uStreamBook.pas, src/uMain.pas, README.md;
demos/common/uVersion.pas (442); CLAUDE.md.
- uStreamBook: StreamOfferFolder / StreamOfferReceived (set in
  StartStreaming: FBooksFolder, StreamOfferArrived - the library shown).
  StreamRefresh reads /books' "offers" and, after the list is kept,
  TakeOffers in the same thread: per offer (Taking, under ServersLock, so
  a later list does not take it twice) OfferFileName (BookManager's name,
  no folders), here already with the same size = taken, another of that
  name = " (2)", LinkFreeSpace - size < LINK_RESERVE_PHONE (500 MB) =
  refused "no room", else TLinkClient.Download (.part, put in place when
  whole); then TLinkClient.Taken(path, why) either way.
- TO SEE (BookManager 441 + the iPad 442, the iPad streaming): drop the
  book being played on BookManager's Reader tab: "offered to iPad", then
  within 20 s the iPad's log "stream: ... offers ... - taking it", "...
  taken in N s", BookManager "on iPad"; the library reads it from the
  iPad's own copy (the device's own first). Not known until it runs:
  whether swapping the open, streamed book's copy is seamless (zip 399
  says the open book is left as it is until it is opened again).

- 14:52 "The TV box does have SOME storage - can we use it if nobody
  else does?" - offered: copies kept in the system's cache (emptied by
  the system when another app needs it) and 1 GB kept free for offers
  too; 15:00 "ok". 15:02 "we also want a remove option to delete an
  on-device copy" - zip 444.

## Zip 443 (on top of zip 442): whole copies of the books played, in the system's cache
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uStreamBook.pas, src/uMain.pas, README.md;
demos/common/uVersion.pas (443); CLAUDE.md.
- uStreamBook: STREAM_KEEP_FREE = 1 GiB (TakeOffers uses it - it was
  LINK_RESERVE_PHONE, 500 MB, against CLAUDE.md's rule). StreamCacheFolder
  (StartStreaming: TPath.GetCachePath/EpubUnum/Books - Android's
  getCacheDir, iOS's Library/Caches; logged "cache: copies ... kept in").
  CopyFileOf(name) = MD5 of the address + .epub. StreamCachedCopy: the
  copy, touched (SetLastWriteTime = the last used), dropped when its size
  is not BookManager's listed size. StreamCacheBook: one at a time
  (Caching under ServersLock), room = (free + copies - 1 GiB) / 2, the
  least used copies deleted until it fits, else "no copy ... kept";
  TLinkClient.Download in a thread (.part, put in place when whole).
  OpenStreamBook opens the copy first (every reader of a streamed book:
  the opening, the preparation, the covers); StreamReachable says yes for
  a book with a copy (offline).
- uMain OpenClipAudio: a streamed book's audio = OpenPart on the copy
  when there is one, else StreamCacheBook + /slice as before.
- TO SEE (the Shield, then the iPad): play a streamed book - "cache:
  keeping a copy ...", then "... kept here"; the next clip's audio
  opened "from this device's copy"; BookManager closed - the book still
  opens and plays (not faint). Not known until it runs: Delphi's
  GetCachePath on Android (getCacheDir expected), SetLastWriteTime on
  both.

## Zip 444 (on top of zip 443): Remove the copy on this device
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uMain.pas, README.md; demos/common/uVersion.pas
(444); CLAUDE.md.
- MENU_REMOVE = 16 ("Remove the copy on this device"); MENU_EXIT /
  MENU_ABOUT now 17 / 18 (iOS: ABOUT 17, EXIT 18 past the end). TEXTS
  both lists. MODE_REMOVE = 12 (Remove / Keep).
- DeviceCopyFile(book, why): a streamed book = its cache copy (zip 443);
  a local book = only inside FBooksFolder (the reader's own - a folder
  the user chose is never touched), and only when StreamTwinOf (the same
  BookFileName in a BookManager's list) is there and StreamReachable -
  else why ('not kept here', 'the only copy', 'BookManager is away',
  'read where it is'). MenuRowOff fades it; PadMenuValue shows the
  copy's size or why.
- RemoveDeviceCopy: StopPlaying, RememberBook, the book closed (Active
  False, View1.Clear, FBookFile '', FAudioPath ''), DeleteFile, then
  ShowLibrary - RehomeBooks moves the entry (and its place) to the
  streamed name, DropMissingBooks keeps it.
- TO SEE: a book sent while streaming (442) or kept (443): the menu's row
  with its size; Remove = the book closes, the library shows it from
  BookManager, opened again at the same place; a book only on the device:
  the row faded "the only copy".

- 15:09 "When in library tap should highlight while press should open it
  - this then allows highlight book to have a selected book to perform
  actions on" - zip 445 ("press" taken as press-and-hold).

## Zip 445 (on top of zip 444): the touch library - a tap selects, a press opens
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uMain.pas, README.md; demos/common/uVersion.pas
(445); CLAUDE.md.
- LibScrollMouseDown keeps FTapTick; LibScrollMouseUp (a tap within
  TAP_SLOP): held >= LONG_PRESS_MS (450) = CoverChosen (opens, as
  before), else SelectCover(I) - FCoverSel, ShowCoverSelection (the pad's
  frame), PrepList, "library: selected <file> (held down, it opens)"; a
  menu box showing or closed < 700 ms ago: nothing (as CoverChosen).
- MenuBook: the selected cover's entry in the library, else the open
  book. MENU_REMOVE's row, value, AskRemoveCopy (title from FRecent) and
  RemoveDeviceCopy use it; the open book is closed only when it is the
  one removed (FRemoveBook).
- Desktops (FLibScroll nil, Img.OnClick) unchanged. Cover of this book
  still the open book's.
- TO SEE (iPad, Shield by touch / D-pad): a tap frames a cover, holding
  opens it; the menu's Remove row shows the selected book's copy size.
  Not known until it runs: whether 450 ms feels right, and FMX's own
  long-tap gesture not getting in the way (no Touch.InteractiveGestures
  set on the scroll box).

- 15:21 the library's menu (a book selected or not, faded rows not
  shown, its title, Open book first); 15:22 the hold 0.25 s; 15:23 a
  scroll in the menu must not choose the row let go on; 15:25 "Still
  can't send a book while reading it" (445 both): BookManager's log
  15:24:10 "No phone heard yet" - zip 446.

## Zip 446 (on top of zip 445): BookManager lists and chooses a reader that only streams
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/BookManager/src/uManager.pas, demos/BookManager/README.md;
demos/common/uVersion.pas (446); CLAUDE.md.
- Cause (logs 15:14 - 15:26): FPhoneId was '' - a device is chosen only
  from FPhones (heard announcing, UDP), and the iPad streaming never
  announces; SendToPhone's offer (441) needs FPhoneId, so PhoneReady
  refused. The iPad called /books and /info all along.
- FillPhones lists StreamingIds (paired, a call in the last STREAMING_MS,
  not heard, not the one chosen; sorted) as "<name> - streaming";
  ServerClient, a reader streaming from now: chosen when none is
  ("phone: ... streams from here - chosen"), else the list again.
  ChoosePhone of one not heard: FPhone made from the id and StreamerName
  (FPairedNames), FPhoneHeard False (it was always True), no RefreshPhone
  (nothing to call), the status says books are offered.
- Send all new (owner 15:28 "should also work for send all") to a device
  that only streams: it cannot be asked what it has, so every book here
  is offered - the reader takes only those it lacks (one of that name
  and size there = "taken" at once, zip 442).
- TO SEE: BookManager 446 with the iPad streaming: the Device row "iPad -
  streaming" within 20 s of BookManager's start; Send checked = "offered
  to iPad", then "on iPad".

- 15:26 - 15:28 zip 446 delivered; "Phone is mentioned a lot - it's
  device (phone, tablet, TV etc)" (BookManager's texts: a zip of its own).

## Zip 447 (on top of zip 446): the library's menu; the hold 0.25 s
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uMain.pas, demos/EpubReader/README.md;
demos/common/uVersion.pas (447); CLAUDE.md.
- Owner 15:21: in the library no faded rows; no book selected = no book
  rows ("only library order, text size, speed, dark mode controls
  storage and about"); a book selected = its title as the menu's title,
  first Open book, Remove (only if stored), Get books from BookManager;
  Cover of this book for the selected one. 15:22: hold 0.25 s, a tap
  less (LONG_PRESS_MS 450 -> 250).
- The rows are no longer their MENU_ ids: FMainRows (MainMenuIds) holds
  each row's id; MainRowId / SelectMain / SetMainValue replace every
  FPadMenu.Select(MENU_...) / SetValue(MENU_..., ...); PadMenuChoose and
  PadMenuStep go by the id. MENU_OPEN_BOOK = 19 (MENU_LAST), its text
  last in TEXTS (iOS's TEXTS: About 17, Exit 18 - Exit's row never made).
  The page: every row 0 .. MENU_ABOUT as before.
- Kept against the owner's list, not book rows: Get books from
  BookManager (else none with a book selected - the empty library's
  menu has it), Books folders (Android) / Open a book (desktop; not on
  iOS), Exit (not iOS; a TV's only way out). Left out of the library:
  Back to the book (Open book on its cover does it), Library, Contents,
  Highlight x3, Learn to read.
- MenuBook in the library = the selected cover only (it was the open
  book when none was selected). ShowCoverChoice(ABookFile): the open
  book, or the selected one's package read for it (CreateHeader,
  BookOpenPath / BookRelease); its own cover again re-reads the package;
  the library shown again after a choice. CoverChosen's work is
  OpenCover (the menu's Open book: no "tap just after the menu" check).
- TO SEE (iPad): the library's menu without a selection, with one (the
  title, Open book opening it, Remove only for a kept copy, Cover of a
  book not open); the hold at 0.25 s; the page's menu unchanged.

## Zip 448 (on top of zip 447): a scroll in the menu chooses nothing
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uPadMenu.pas, demos/EpubReader/README.md,
demos/common/uVersion.pas (448), CLAUDE.md, NEW archive/CLAUDE.002.
- Owner 15:23: "In menu if scrolling when you release don't action the
  button under finger". uPadMenu: RowMouseDown keeps the rows' scroll
  (FDownScrollY) and where it came down (FDownAt, in the form);
  RowMouseUp where it was let go (FUpAt, FUpSet); RowClick chooses
  nothing when the rows scrolled more than TAP_MOVE (10), the finger
  moved more than that, or it came down on another row. A click with no
  press seen (FDownRow -1) is chosen as before. EpubBuilder uses uPadMenu
  too (its Big Picture menus by touch: the same).
- CLAUDE.md past 80 KB: the sections of zips 413 - 430 moved to
  archive/CLAUDE.002 (the rules in them - dlopen's handle, W1029 - copied
  to the Code rules).
- TO SEE (iPad): a menu longer than the screen scrolled with a finger -
  nothing chosen at the let-go; a tap still chooses; a tap on a value's
  arrow still steps back.

## Zip 449 (on top of zip 448): BookManager says "device", not "phone"
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/BookManager/src/uManager.pas, demos/BookManager/README.md;
demos/common/uVersion.pas (449); CLAUDE.md.
- Owner 15:28: "Phone is mentioned a lot - it's device (phone, tablet,
  TV etc)". Every string literal of uManager's (42) phone -> device by a
  script that changed only text in quotes, not comments, not DebugLog
  lines, not the settings' [Phone] section, not "a phone, tablet or TV",
  not iPhone. "To device", "on device", "No device heard yet: open
  EpubReader on a device on this network ...". Identifiers (FPhone...,
  tabPhone) stay.
- TO SEE: BookManager's Reader tab and status line; nothing else changed.

- 15:41 zips 446 - 449 built: "Tap/Hold works nicely now", a book sent
  while streaming, opened offline, its copy removed ("Just about
  there"). Seen: "It took many seconds after closing manager for library
  to become unavailable" (zip 451, from the logs that came at 15:41);
  "Selecting an unavailable
  book then opening the menu gives me the option to Open it" - zip 450.

## Zip 450 (on top of zip 449): no Open book for a book that cannot be read
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uMain.pas, demos/EpubReader/README.md;
demos/common/uVersion.pas (450); CLAUDE.md.
- BookAvailable(name): the library's faint test (BookThere, and a
  streamed one StreamReachable - its BookManager answering or a copy
  kept). MenuRowOff: MENU_OPEN_BOOK and (in the library) MENU_COVER off
  for a book not available, so MainMenuIds leaves them out; the menu's
  title gets " - unavailable". Remove the copy stays as DeviceCopyFile
  says (a streamed book with BookManager away has its copy only).
- TO SEE (iPad): BookManager closed, a faint book selected: the menu has
  no Open book / Cover, its title "... - unavailable"; an available one
  as in 447.

## Zip 451 (on top of zip 450): a closed BookManager's books faint in ~10 s
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uReaderStreams.pas, demos/EpubReader/README.md;
demos/common/uVersion.pas (451); CLAUDE.md.
- The logs (448 both): BookManager closed 15:36:27.8 (Bonjour's
  deregistration 27.77); the iPad's watcher "does not answer (Connect
  timed out.)" 30.9; "no longer on the network" only at 48.5 - 21 s.
  The finder's peers age out (LINK_GONE_SECONDS = 10) only when Look
  runs: on a finder change or the STREAM_LOOK_MS (20 s) timer - its tick
  at 28.5 came while BookManager was still within the 10 s, the next at
  48.5. Bonjour's "left the network" reached the iPad at 15:37:07.9, 40
  s after the goodbye (iOS's cache) - no help.
- TReaderStreams' timer ticks every STREAM_GONE_CHECK_MS = 2 s: Look(False)
  (no call - StreamServerHeard / OnAdopt are cheap and silent once
  adopted), every 10th tick Look(True) + OnLooked as before. Gone = 10 -
  12 s after the last answer. The 10 s grace stays (one missed answer
  must not flicker the library - zip 427's note).
- Offered, not done: gone at the first refused / timed-out /info (~3 s),
  at the cost of a flicker on one lost packet.
- TO SEE (iPad, Shield): BookManager closed - "no longer on the network"
  10 - 12 s after BookManager's "closed".

- 15:50 (451 both) "I sent A Scandal in Bohemia to iPad then quit book
  manager. Everything was unavailable. Repeated test - same results":
  zip 451's ~10 s seen (closed 15:46:45.3 -> gone 15:46:56.0; 15:47:46.5
  -> 15:47:56.0); the offer taken (15:46:34 "taken in 0.6 s") - zip 452.

## Zip 452 (on top of zip 451): a book sent while streaming is read from the device's copy
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uMain.pas, demos/EpubReader/README.md;
demos/common/uVersion.pas (452); CLAUDE.md.
- Cause (the 15:50 logs): the taken file (Documents/EpubUnum/Books/...)
  never became the library's entry. ScanTranscribed's Consider skips a
  file whose name RecentIndex knows - the streamed entry has the same
  BookFileName; RehomeBooks (zip 399) only knows FFolderBooks (Android's
  chosen folders' listings + BookManager's lists), never a plain path in
  the Books folder (iOS Documents, Android's own Books). So the entry
  stayed bookmanager://... and went faint with BookManager. (The 15:39
  Remove deleted the CACHE copy of Foundation - the streamed entry's.)
- Consider: a file here whose entry is a stream name (and not the open
  book) = the entry's FileName becomes the file ("library: <book> read
  from this device's copy from now on - <path>"); BuildRecentMenu +
  SaveSettings once after. Its place, index and cover go with it (all
  keyed by BookFileName). The way back (the copy removed, zip 444):
  RehomeBooks moves it to BookManager's again as before.
- Android (the Shield): the same - its Books folder is a plain path too.
- TO SEE (iPad): a book sent while streaming, then BookManager closed:
  that book NOT faint, opens and plays from the device; the menu's
  Remove the copy on this device shows its size (BookManager away: "BookManager
  is away" - it is the only copy then).

- 16:01 zip 452 works ("Scandal is on device"); "Tap it -> Menu -> ...
  no Remove book option" (BookManager closed: zip 444's "BookManager is
  away" - the row left out since 447); 16:02 "if I'm on a desert island
  there's no way to remove a book I've read 100 times already" - zip 453.

## Zip 453 (on top of zip 452): the only copy can be removed too
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uMain.pas, src/uReaderSettings.pas,
demos/EpubReader/README.md; demos/common/uVersion.pas (453); CLAUDE.md.
- DeviceCopyFile: a local book in FBooksFolder (iOS: anywhere in
  Documents too) on a touch build = removable, twin or not, BookManager
  away or not ('the only copy' / 'BookManager is away' gone); a desktop's
  books and a chosen folder's = 'read where it is'; a streamed book's
  cache copy as before.
- AskRemoveCopy says what follows: stream (cache copy) "read from
  BookManager again while it is on the network"; twin reachable "still
  has it"; twin away "can be read again ... when BookManager is back";
  no twin "goes from this <device> for good, and from the library".
- RemoveDeviceCopy: with a twin the entry's FileName becomes the twin at
  once (logged "read from BookManager from now on") - RehomeBooks only
  moves to a twin that is reachable, and DropMissingBooks would have
  dropped the entry (and its place) while BookManager is away; no twin =
  DropMissingBooks takes it off ("no BookManager has it: taken off the
  library"). Its index / chapters / cover files stay (keyed by name; the
  store's budget trims).
- TRecentBook.Stream (EpubReader.json "stream", written only when set):
  the streamed name an entry was read as before it went to the device's
  copy (set by 452's Consider and RehomeBooks). TwinFor = StreamTwinOf,
  else Stream - after a restart with BookManager closed its list is not
  known (StreamBooks: "not heard on the network yet") and StreamTwinOf
  is '' though BookManager has the book. Neither known and a paired
  BookManager's list unknown (StreamListsUnknown): the question says so
  ("... whether it has this book is not known ... comes back (from the
  start) if BookManager has it") - Scandal on the owner's iPad, moved by
  452 before Stream existed, is such a case until BookManager is heard.
- TO SEE (iPad): BookManager closed, Scandal (local) selected: Remove
  shown with its size; the question "BookManager has it, but is not on
  the network now ..."; after it Scandal faint, back (same place) when
  BookManager runs. A book only on the iPad: "goes ... for good", gone
  from the library.

## Zip 454 (on top of zip 453): no keys at the menu's foot on a phone / tablet used by touch
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uMain.pas, demos/EpubReader/README.md;
demos/common/uVersion.pas (454); CLAUDE.md.
- Owner 16:05: "There's text at the bottom of menu relating to keys
  whether I have a keyboard or not". PadFootHints = nil (no foot) on a
  touch build that is not a TV, has no Steam pad, and has had no key
  (FKeyUsed); SetPadKeys(True) - a key reaching the menu - sets FKeyUsed
  ("menu: a key came - ..." logged once), and the next menu shown has the
  foot (the one open is not re-made). FormKeyDown: the system's Back
  (vkHardwareBack, turned into Esc for the menu) does not count
  (SystemBack).
- TO SEE (iPad, Pixel): the menus without the foot line; with a keyboard
  (the iPad's Magic Keyboard / a Bluetooth one): after the first key, the
  next menu has "Enter choose  Esc back". The Shield: as before.

## Zip 455 (on top of zip 454): a change kept while the menu was open shown within 2 s of it closing
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uReaderStreams.pas, demos/EpubReader/README.md;
demos/common/uVersion.pas (455); CLAUDE.md.
- Owner 16:10: "Menu is single thread? Quit manager - nothing happens
  while menu open. Close menu after waiting and it still takes 10+s for
  no Manager". Not a thread: StreamListChanged does not redraw the
  library under a menu box (FStreamPending kept), and StreamLooked - the
  only one to show it later - ran on the 20 s look alone. TimerTick now
  calls OnLooked every 2 s tick too (it does nothing unless pending).
- The menu itself is not re-made while open (its rows / title as when
  it opened).
- TO SEE (iPad): the library's menu open, BookManager closed, wait 15 s,
  close the menu: the covers faint within ~2 s.

- 16:15 "OK - iPad done. Might be an idea to do Apple TV on new session"
  - zip 456.

## Zip 456 (on top of zip 455): notes only - the handover after the iPad
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files: CLAUDE.md,
demos/common/uVersion.pas (456). "Where it stands" and "Next" written
again for the next session (tvOS in Swift, a new repository).

- 16:17 "sync + verify": pulled bb0fe66; every file the same as here but
  BookManager's uManager.pas and README.md (zip 449 not in the push -
  only its "phone" -> "device" texts missing; 446's StreamingIds there).

## Zip 457 (on top of the push bb0fe66): zip 449's two files again
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/BookManager/src/uManager.pas, demos/BookManager/README.md (as zip
449 made them - nothing new), demos/common/uVersion.pas (457), CLAUDE.md.
Not 449's zip itself: its CLAUDE.md and uVersion.pas are older than the
push.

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

Last number used: 463
