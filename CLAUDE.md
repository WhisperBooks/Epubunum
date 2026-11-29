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
  design, demos/EpubReader/ios/<class>.png),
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
  from BookManager there; the iPhone / iPad reader has it since zip 471
  (Android not yet).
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
   a. SELECT LIBRARY + THE PUBLIC LIBRARY ON ANDROID: today iOS only -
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

## Session 22 (2026-11-29 18:11 -) - the iOS reader to the Apple TV's
- 18:11 the owner: "Reader needs to have access to public server". The
  repository at c9a81fb "TV Sync" (version 470: zips to 470 in). Asked
  (the handover's open questions), answered: the iPad first; THE DEVICE'S
  OWN BOOKS ALWAYS SHOWN beside the library chosen; the audio by A LOCAL
  /slice (the reader serves http://127.0.0.1:PORT/slice, fetching the
  ranges from R2 - one way for every player).

## Zip 471 (on top of the push c9a81fb): Select library and the Public library on the iPad
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uStreamBook.pas, src/uMain.pas, src/uReaderSettings.pas,
src/uReaderUtil.pas, demos/EpubReader/README.md, notes/Link-protocol.md,
demos/common/uVersion.pas (471), CLAUDE.md.
- uStreamBook: web libraries beside BookManager (notes/Link-protocol.md
  section 10). WEB_LIBRARIES (built in: Public,
  https://public.libunum.com/library.json - the Apple TV's words),
  WEB_SCHEME library://, LIBRARY_BOOKMANAGER / LIBRARY_PUBLIC; IsStreamName
  is true of library:// too, so the books folders, the faint covers, the
  preparation and the copies kept carry over; IsWebName, WebTree,
  StreamLibraryOf, WebLibraryInfo, WebListed. StreamRefresh of a web tree
  = WebRefresh (a thread: library.json by THTTPClient, a book's address
  beside the list or its own, https only, no size = a 1-byte range's
  Content-Range); StreamBooks / StreamReachable (the list came this run,
  the book has a size; or its copy) / OpenStreamBook
  (TStreamBookStream.CreateWeb: 512 KiB Range blocks, 206 required) /
  StreamCachedCopy / StreamCacheBook (WebDownload: .part resumed by a
  Range, renamed when whole). StreamAudioUrl gives '' for them (472).
  System.Net.HttpClient: the system's TLS - first use in the reader.
- uMain (iOS): FLibraryChoice ("library" in EpubReader.json); ShownLibrary
  (chosen, else BookManager when paired, else Public); LibraryHides (a
  streamed book of the library not shown - the device's own always shown):
  ShowLibrary leaves them out (the title "Public - N books available",
  LibraryTitle takes the name), RehomeBooks' Here takes them for away (one
  entry per file name moves to the library shown, its place with it),
  BookThere keeps a hidden web book, ListBooksFolders does not ask a web
  library not shown; OfferBooksIfEmpty / LinkCancel count ShownBookCount.
  Select library (MODE_LIBRARIES, ShowLibraryChooser / LibraryChosen /
  LibraryChooserBack) replaces Get books from BookManager in the iOS main
  menu (value: the library shown) and the empty library's box: BookManager
  (shown; the link panel when none paired is up, or when it was shown
  already), Public (WebLook(True): its tree into FBooksTrees, the list
  asked), Back. WebLook: at the start (after StartStreaming) and at every
  stream look (2 s), asking every WEB_LOOK_MS until the list comes; the
  list's arrival = StreamUpChanged (prepared, shown). A web book opened
  before its list came: "Not reachable now", asked again. Play before the
  copy is in: "its audio plays once the book is kept on this device".
- Not on Android / desktops: ShownLibrary is BookManager there, no web
  tree is ever made - nothing changes.
- TO SEE (iPad): paired with BookManager - nothing changes until Select
  library > Public: the title "Public - ...", the two books (A Christmas
  Carol, A Scandal in Bohemia) after "Adding books"; the iPad's own books
  still there, BookManager's gone; a book opened reads (text, highlights);
  Play: the copy is fetched ("cache: keeping a copy ... kept here (N s)"),
  then Play plays from it. Select library > BookManager: its books back,
  Public's gone. A fresh install (not paired): Public's books at once.
  NOT KNOWN UNTIL IT RUNS: THTTPClient on iOS in these threads; the
  covers / "Adding books" over the internet (each book's header, OPF and
  cover by blocks - seconds); the preparation reading Public's books in
  the background.

## Zip 472 (on top of zip 471): a web library's audio at once - the reader's own /slice
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uStreamBook.pas, src/uMain.pas,
demos/EpubReader/README.md, notes/Link-protocol.md,
demos/common/uVersion.pas (472), CLAUDE.md.
- Owner 18:11 chose the LOCAL /slice. uStreamBook: TWebSliceServer (Indy
  TIdHTTPServer on 127.0.0.1, the first free port of WEB_SLICE_PORT =
  47840 - 47849, a key made each run, KeepAlive off) answers
  /slice?book=&offset=&length=&type=&key= as BookManager's /slice does
  (SliceRange = uLink's ParseByteRange, private there - copied, not
  shared, so uLink is untouched): 206 + Content-Range, the body a
  TWebWindowStream (a window of TStreamBookStream.CreateWeb - 512 KiB
  Range blocks fetched while Indy sends). WebSlice makes it at the first
  web audio, under its own SliceLock (not ServersLock: its calls take
  ServersLock and stopping it waits for them), and makes it again when it
  had no port or no longer answers a connection (SliceAnswers - iOS may
  take a listening socket away in the background). StreamAudioUrl gives
  its address for a library:// book. uMain: the log / message name the
  library ("streaming ... from Public library").
- The whole copy is still kept at the first Play (StreamCacheBook): two
  fetches from R2 then, the slice's and the copy's.
- TO SEE (iPad): Select library > Public, a book opened: the voice at
  once (autoplay), the sentence lit; the log "slice: the web libraries'
  audio is played through 127.0.0.1:47840", "clip N: streaming ... from
  Public library", then "cache: ... kept here". A seek (a sentence far
  ahead): plays from there. Home and back (Play in the background Off):
  Play again plays (a "no longer answers - started again" line if iOS
  took the socket). NOT KNOWN UNTIL IT RUNS: AVPlayer with Indy on
  127.0.0.1 (ATS: an IP address, as BookManager's /slice by IP); how
  long the first sound takes (a 512 KiB block per read from R2).

- 19:04 the owner: 471 - 472 "all checks out". "Download Book" - only
  when there is room (checked before, refused if not); not for the Apple
  TV yet ("I need a bigger Apple TV"); library.json and BookManager's
  list get "downloadable" = always / never (more options later), every
  LibriVox book always, BookManager always by default; and "streamable",
  a boolean, true by default. "I'll alter public's json now" - told the
  fields' form (each book: "downloadable":"always","streamable":true).
  OWED TO ReaderTVOS (its zips when the TV work comes back): read the two
  fields (StreamLibrary: leave out a book not streamable - owner 19:07
  "if streamable is false hide the book"; downloadable for when the TV
  can download).

## Zip 473 (on top of zip 472): "downloadable" and "streamable" in the lists
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/common/uLink.pas, demos/EpubReader/src/uStreamBook.pas,
demos/BookManager/README.md, demos/EpubReader/README.md,
notes/Link-protocol.md, demos/common/uVersion.pas (473), CLAUDE.md.
- uLink TLinkServer.BooksJson: every book "downloadable":"always",
  "streamable":true (BookManager's books; a phone's own /books too -
  BookManager ignores them). BookManager must be BUILT for it to send
  them; the readers take not given as always / true, so an older
  BookManager works as before.
- uStreamBook: TStreamListed / TWebListed .Downloadable / .Streamable;
  BookRights (downloadable "always" or not given = yes, any other value -
  "never" or one not known yet - no; streamable a JSON bool, not given
  true; NOT STREAMABLE = THE BOOK LEFT OUT, logged - owner 19:07 "if
  streamable is false hide the book"); a list counts as changed
  when they change; StreamRights(AName) for the reader; StreamCacheBook
  keeps no copy of a book not downloadable, StreamCachedCopy drops one.
- TO SEE: nothing changes with every book always / true. BookManager
  built: /books in a browser (with the token) shows the two fields.

- 19:07 the owner: "if streamable is false hide the book" - zip 473
  changed before it went (a book not streamable left out of the lists).

## Zip 474 (on top of zip 473): Download book
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uStreamBook.pas, src/uMain.pas,
demos/EpubReader/README.md, notes/Link-protocol.md,
demos/common/uVersion.pas (474), CLAUDE.md.
- Owner 19:04: "Download Book. This only works if space is available so
  check space before download then proceed if OK or refuse if storage
  issue"; not the Apple TV yet.
- uStreamBook: StreamBookSize, StreamDownloading (the Downloading list),
  StreamDownloadBook(AName, AFolder, AOnDone) - refused when not
  downloadable, the size not known, or the room would go below
  STREAM_KEEP_FREE (checked before and again in the thread); a file of the
  name and size there = done; another = " (2)"; the source: the cache's
  copy (copied), else WebDownload / TLinkClient.Download; DownloadTell
  queues the answer (a unit routine - an anonymous method cannot call a
  nested one).
- uMain: MENU_DOWNLOAD = 21 (MENU_LAST 21; "Download book" last in both
  TEXTS); TouchBuild only - the page after MENU_STORE, the library after
  MENU_OPEN_BOOK; MayDownload (a streamed book, downloadable, size known,
  BookAvailable, not downloading); value: the size / "downloading" / "on
  this <device>"; DownloadBook: the room note "No room for this book"
  (nothing fetched) or StreamDownloadBook + the note "Downloading";
  BookDownloaded: StreamOfferArrived (the library moves the entry to the
  file, as an offer taken) or "Not downloaded" when no menu shows.
- TO SEE (iPad): Public shown, a book selected in the library (or open):
  the menu's Download book with its size; chosen: "Downloading"; the log
  "download: ... is on this device"; the library (shown again) reads it
  from the file - with the network off it still opens and plays. Remove
  the copy on this device: back to Public's. No room: an iPad with less
  than 1 GB + the book free - the note, nothing fetched. The Shield gets
  the row too (BookManager's books).

## Zip 475 (on top of zip 474): "Downloaded" on a downloaded book's cover
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uMain.pas, demos/EpubReader/README.md,
demos/common/uVersion.pas (475), CLAUDE.md.
- Owner 19:32: "If a book is downloaded add a small marker to the
  top-left of the book saying "Downloaded". As the book cover may be any
  colour make sure it's visible with a 2 colour border".
- MarkDownloaded(Img) (as MarkUnavailable): a black TRectangle at (4, 4)
  of the cover, a dark one inside it 2 px in with a white 2 px stroke, a
  bold white "Downloaded" (11 pt; 17 on a TV), HitTest off. ShowLibrary
  marks every entry read from a file (not IsStreamName) whose
  TRecentBook.Stream is set - it came from BookManager or Public (Download
  book, or an offer taken of a book streamed before); the iPad's own books
  are not marked; Remove the copy takes it back to the stream - unmarked.
- TO SEE (iPad): a book downloaded (474), the library shown again: the
  label at its cover's top-left, readable on a dark and on a light cover.
  Not known until it runs: the size beside the cover's (11 pt is small on
  the iPad's big covers - say if it should be bigger).

## Zip 476 (on top of zip 475): the library - a tap opens, a hold opens the book's menu
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uMain.pas, demos/EpubReader/README.md,
demos/common/uVersion.pas (476), CLAUDE.md.
- Owner 19:39: "Change the way books react to long and short taps. Tap =
  open book, Hold = open menu for book (this is true for Andoid as
  well)"; 19:40 "Only library screen".
- LibScrollMouseUp (the touch library - iPhone / iPad, Android phones
  and tablets, a TV box by touch): under LONG_PRESS_MS (250 ms, the
  owner's 0.25 s of zip 447) = CoverChosen (opened, as before a hold
  did); held = CoverMenu: SelectCover, then ShowPadMenu (the library's
  menu with the book's rows first). The D-pad / keys and a desktop's
  click unchanged; the book's page unchanged.
- TO SEE (iPad, Pixel): a tap on a cover - the book opens (and plays); a
  hold - the frame round it and its menu (Open book, Download book,
  Remove the copy ...). Not known until it runs: the menu opens when the
  finger is lifted, not while it is still down; whether 0.25 s is the
  right hold now that it opens a menu.

## Zip 477 (on top of zip 476): the link panel closes by itself when a paired BookManager comes
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files:
demos/EpubReader/src/uMain.pas, demos/EpubReader/README.md,
demos/common/uVersion.pas (477), CLAUDE.md.
- Owner 19:48: "Switching from Public to Bookmanager with bookmanager
  closed triggered a link session. BookManager automatically connected
  after a while but the link dialog stayed open. It should automatically
  close when a link is established". Cause (the code): the panel closed
  by itself only after a PAIRING (LinkPairedHere -> tmLinkClose, zip
  432); an iPad already paired never pairs again, so nothing closed it.
- FLinkAwaitsManager: set by StartLink (the link not running yet) when
  the reader streams (FStreams) and no paired BookManager is up
  (BookManagerUp). LinkCloseWhenUp (called at the top of
  StreamListChanged - a list come, or a BookManager up / gone): waiting,
  the link running and BookManagerUp = the status "BookManager is on the
  network ...", the panel shown again, StartLinkAutoClose (tmLinkClose
  1.5 s -> LinkAutoClose -> LinkDone; the timer's making moved out of
  LinkPairedHere into StartLinkAutoClose). A panel opened with one up
  already stays open. Android phones (no FStreams) unchanged.
- TO SEE (iPad): BookManager closed, Public shown; Select library >
  BookManager: the link panel; start BookManager: within its first list
  (2 - 20 s) the line, then the panel closes and the library shows
  BookManager's books; the log "link: a paired BookManager is on the
  network now - the panel closes by itself".

- 19:53 the owner: "OK everythings good - it now wants to be archived to
  Apple Connect along with the TVOS version"; 19:54 "It needs icons from
  TVOS". The repository is still c9a81fb (zips 471 - 477 not pushed): the
  .dproj below is made on c9a81fb's - no zip since touched it.

## Zip 478 (on top of zip 477): the iOS app ready for App Store Connect - icons, name, version, privacy manifest
NOT COMPILED. NO PACKAGE REBUILD. A .dproj IS IN THE ZIP:
demos/EpubReader/EpubReader.dproj (made on the pushed c9a81fb's; its
Platform / Config lines untouched). Files: that, NEW
demos/EpubReader/ios/ (14 icon PNGs, PrivacyInfo.xcprivacy), NEW
tools/make_ios_icons.py, demos/EpubReader/README.md,
demos/common/uVersion.pas (478), CLAUDE.md.
- ICONS: tools/make_ios_icons.py draws ReaderTVOS's tools/make_tvos_icons.py
  design (navy ground lighter at the top, the open book, the amber word,
  the play badge; art in the middle 80 %) as one opaque square per icon
  class - iOS_AppStore1024 (RGB, no alpha), iPhone_AppIcon120 / 180,
  Spotlight 80 / 120, Setting 58 / 87, Notification 40 / 60, iPad_AppIcon
  152 / 167, SpotLight80, Setting58, Notification40 - written as
  ios\<class>.png; the .dproj's iOSDevice64 and iOSSimARM64 properties and
  the Debug DeployFile entries name them (were $(BDS)'s FM_ icons).
- VerInfo_Keys (iOSDevice64, iOSSimARM64): CFBundleDisplayName=epubunum
  (the Home screen's name, as the Apple TV's - owner 2026-11-28 19:47);
  CFBundleShortVersionString=0.0.478, CFBundleVersion=478 (the Apple
  TV's form 0.0.N / N; each upload needs a higher build); Delphi's unused
  usage strings OUT (location x3, contacts, photo library x2, camera,
  Face ID, microphone, Siri, Bluetooth x2, calendars, reminders, motion,
  speech recognition); kept: UIBackgroundModes=audio, file sharing,
  open in place, NSLocalNetworkUsageDescription (now "epubunum finds
  BookManager ..."), ITSAppUsesNonExemptEncryption=false (HTTPS by the
  system: exempt). NSBonjourServices stays in info.plist.TemplateiOS.xml.
- PRIVACY MANIFEST: ios\PrivacyInfo.xcprivacy (no tracking, no data
  collected; required-reason APIs: UserDefaults CA92.1, disk space E174.1,
  file timestamps C617.1, system boot time 35F9.1 - TStopwatch /
  GetTickCount64), deployed to the bundle's root (DeployFile Class File,
  RemoteDir .\, every configuration).
- NOT DONE: the launch image is still Delphi's FM_LaunchImage (shown while
  the app starts); UIRequiredDeviceCapabilities (an array - VerInfo_Keys
  writes strings; not needed for an arm64-only app).
- THE OWNER'S STEPS: the App Store profile for iOS (developer.apple.com >
  Profiles > + > App Store Connect, App ID com.epubunum.reader, the Apple
  Distribution certificate the Apple TV upload used); Delphi: iOS Device
  64-bit, Release, build type Application Store, Provisioning = that
  certificate and profile; Project Options > Version Info shows 0.0.478 /
  478; Project > Deployment lists the ios\ icons and PrivacyInfo.xcprivacy
  for Release; Build + Deploy = the .ipa; Transporter on the Mac delivers
  it; App Store Connect > the app > Add Platform > iOS (the same record
  as the Apple TV's - Universal Purchase).
- NOT KNOWN UNTIL IT RUNS: whether the IDE rewrites CFBundleVersion /
  ShortVersion from its Version Info page; whether Release deploys the
  icons without its own DeployFile entries (the IDE adds them from the
  properties); whether Delphi 13 adds a PrivacyInfo.xcprivacy of its own
  (two would clash - say if the deploy warns).

- 20:09 - 20:44 the upload: the .ipa only from Release + Application
  Store (the Projects window), signed with a manual iOS App Store profile
  (the Xcode-managed tvOS one refused) - "Got my ipa"; 20:48 Transporter.
  21:46 "OK - write session handover - Android next".

## Zip 479 (on top of zip 478): notes only - session 22's handover
NOT COMPILED. NO PACKAGE REBUILD; no .dproj. Files: CLAUDE.md,
archive/CLAUDE.002, demos/common/uVersion.pas (479).
- "Where it stands" and "Next" written again (Android next; the iOS
  upload's steps; what is open on iOS); session 20's line and zips 458 -
  470 moved to archive/CLAUDE.002; the link paragraphs say the iPad has
  Select library.

Last number used: 479
