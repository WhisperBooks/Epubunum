# CLAUDE.md - working rules for this repository

Read README.md first, then this file. Keep both up to date with every
change. The rules follow TWhisper's and TFFMpegAPI's CLAUDE.md (same
owner, same conventions); where this file is silent, theirs apply.

THE HISTORY IS IN `archive/`: every zip's section (the owner's words,
what was measured, what went wrong), the old handovers and the plans
parked on the way - in numbered files (`archive/CLAUDE.NNN`) of about
60 KB each, SMALL ENOUGH TO READ ONE WHOLE, and `archive/INDEX.md`, a
table of which zips and handovers each holds. Find a zip: the table, or
`grep -n "## Zip 392" archive/CLAUDE.*`. This file holds what every
session needs: the rules, the map, where things stand, what is next.
Zip sections go at the end of THIS file; when it grows past ~80 KB, move
the older ones to the archive (owner 2026-11-28 11:11: "put important
information in CLAUDE.md and rename the current one to
archive/CLAUDE.NNN" - he said .001, the first).
EVERY FILE STAYS A SIZE THAT IS EASY TO READ (owner 2026-12-03 20:23 -
20:27: "The whole reason for it is to avoid overloading context window
... this is why they're numbered"; "Make everything sensibly sized for
easy access by Claude"): sections moved out of this file go on at the
end of the LAST numbered archive file until it passes ~60 KB, then the
NEXT NUMBER is begun (its first lines say what it holds) and
archive/INDEX.md gets its row in the same zip - never one file growing
for ever. A note under notes/ that passes ~60 KB is split by subject
the same way - EXCEPT notes/ui-design.md (owner 2026-12-05 10:26: "can
grow a little more if needed but warn urgently if it gets to 128k - it's
an important document"): kept whole; AT 128 KB TELL THE OWNER AT ONCE, at
the top of the reply (tools/project_check.py warns from 112 KB and fails
at 128 KB).
A FINDING OR AN ITEM CLOSED AND THEN OPEN AGAIN is marked RE-OPENED with
the zip and WHY (owner 2026-12-05 10:26: "anything that was earlier
closed but that is now open again has been re-opened for some unexplained
reason (a reason would be nice)"); one still open without that mark was
never closed - only a part of it was, and it says which.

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

- EVERY UI CHANGE GOES INTO notes/ui-design.md IN THE SAME ZIP (owner
  2026-12-04 15:46: "All UI changes belong in notes/ui-design.md - I hope
  you're updating this" - zips 640, 642 and 643 had not; 645 caught up):
  the readers' AND BookManager's (its section 9), with DECIDED / BUILT and
  the owner's words. NOT CREATOR'S (owner 2026-12-05 11:31: "This is only
  for Reader though, Creator will have it's own design later"): its own
  note when its design is begun. An idea offered and not answered goes
  into ui-design.md 8 ("Offered, not answered"), not only into "Next".
  ui-design.md MAY GROW TO 128 KB (the owner 11:31) - the rule at the top.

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
- A unit-level const OR VAR is visible only BELOW its declaration (put a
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
- In uMain - and in ANY unit that uses Winapi.Windows (uBookStore, zip
  670: its FindClose hid SysUtils') - names Winapi.Windows also has
  (TBitmap, DeleteFile, FindClose) are written qualified (FMX.Graphics.TBitmap, System.SysUtils.DeleteFile).
  A unit using FMX.Objects writes System.IOUtils.TPath (FMX.Objects has
  a TPath shape). Hints on the owner's compile are cleared in the next
  zip.
- Never build a file name on disk from a path inside a book.
- A BOX OVER THE WINDOW (a progress box, a chooser) is routed in BOTH
  PadPress (Steam Input's buttons) and FormKeyDown (the keys): zip 678 -
  the download's box took the keys and not the pad for 30 zips.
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
  render_pad.py (zip 622: run BY BLENDER - a game pad's GLB, one PNG
  per button pressed, for the reader's Controls page), pad_logo.py (zip
  626: the pads' centre-button picture swapped in the GLBs; the
  picture itself: make_ios_icons.py --pad-logo, zip 627),
  test_leaderboard.py, test_link.py. (make_bookmanager_icon.py is
  replaced by make_icons.py: to delete.)
- `notes/Building-distributions.md` (how every library and file of a
  distribution is made - keep in step), `notes/Windows-on-Arm.md`,
  `notes/Link-protocol.md` (zip 458: BookManager's link as the readers
  speak it - the tvOS reader's reference; KEEP IN STEP with uLink,
  uBonjour, uStreamBook, uReaderStreams, uReaderLink),
  `notes/book-server.md` (zip 659: the code review of both book servers
  - TLinkServer and fpcBookManager's bookmanagerd; zip 660: the reader's
  side of the link - every finding, what was changed, what is OPEN; a
  finding closed moves out of its "Open", one re-opened says why),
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
- `art/pads/` - the game pads' 3D models (zip 622; the owner's, CC0 -
  "pads = mine = CC0"): xbox.glb, ps5.glb, steamcontroller.glb, one
  armature and a press animation per button; its README says how they
  are rendered (art/pads/render, git-ignored) and staged (pads/ beside
  the reader: postbuild.bat on Windows, deploy_redist.py --media-only
  for Linux / macOS). THE ROUND TRIP (render, check, deploy, the logo,
  a new model): notes/pad-renders.md (zip 626) - keep it in step with
  render_pad.py, pad_logo.py, postbuild.bat, deploy_redist.py.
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
  activity under Power = Fastest); Big Picture: the window covers the
  display before it is shown (uMacWindow.MacCoverAtStart, zip 618 - FMX's
  FullScreen and Cocoa's toggleFullScreen both showed a window first);
  the owner codesigns.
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

## Where it stands (2026-12-05 00:25, END OF SESSION 30 - code-only linking works; the UI round of the evening) - READ THIS FIRST

SESSION 30 (2026-12-04 12:03 - 2026-12-05 00:25): zips 638 - 656 here, and
fpcBookManager deliveries 21 - 23 in ITS repository.

AFTER SESSION 30 (2026-12-05 00:26 - 01:27, a session of its own): THE
CODE REVIEW OF THE TWO BOOK SERVERS and its fixes - fpcBookManager
deliveries 24 and 25 (its repository), EpubUnum zip 659 (TLinkServer,
BookManager) - then THE READER's side of the link, zip 660. ALL OF IT IS
IN notes/book-server.md: the findings, what was changed, what is open
(its sections 4 and 6). 659 AND 660 ARE PUSHED (25fe207 "Code Review",
01:27) BUT NOT KNOWN TO COMPILE: ask for the compiler's messages first -
and both NEED A STEAM REBUILD of BookManager, EpubReader and EpubBuilder
(uLink). THE TWO THAT MATTER MOST (book-server.md 6.1, 6.2: a reader gives
its token, and a ticket, to whatever announces its BookManager) - THE CURE
DECIDED 2026-12-05 10:26 ("nonce sounds good"): LINK 2,
notes/Link-protocol.md 12 (zip 661 - the design only, NOT BUILT; "Next"
0 a4). SEEN 10:40 - 11:18: 659 - 663 compile (Windows, the Mac); the
Deck on 663 against the Mac's BookManager 663 and the Pi's bookmanagerd 25:
"Everything works" (book-server.md 1, "Not known"). 12d DECIDED 10:32: a reader of link 2 REFUSES a BookManager of
link 1 ("<name> needs updating") - the servers go out first.

FIRST, ASK the owner (nothing of this was seen when the session ended):
- WHAT IS PUSHED. e8ef736 "Start code-only Steam" had 638 - 648 and the
  pads' Deploy entries (he ran deploy_redist.py --media-only, 16:20).
  649 - 656 were delivered after; he built at least 648 (23:02), and 653,
  then 656 on the Steam Deck (00:09 - 00:23). PULL FIRST; a .dproj changed
  since - pull before touching one.
- 647 NEEDS THE PACKAGE REBUILT (EpubUnumFMX -> dclEpubUnumFMX, Win64 too:
  TEpubView.FooterLeft / FooterRight) - "Undeclared identifier
  'FooterRight'" at 16:08 was the old package; whether he got past it.
- 650 NEEDS A STEAM REBUILD of EpubReader AND EpubBuilder (uLink).
- 653 SEEN on the Deck (00:09): Public at the first start, "Library :
  Public - 2 Books" - but dark half applied: 655 mends it (no settings
  file: ApplyTheme never ran), 656 the library's title / time after Dark
  set by hand (they ignored ApplyTheme). 656 SEEN, 00:23: "OK, that's
  good"; then 00:24, the session's last words: "Everything is fine now -
  all tested and good". Take the reader's side of 638 - 656 as tested;
  ask only about what he may not have reached (the fpc 21 - 23 daemon,
  the Steam rebuild).
- What he saw of: 649 (the 80 % box, "Getting books from pi5"), 650 (the
  nick: BookManager's Library tab "Shown to readers as"), 651 (a desktop's
  Download: the "Downloaded" mark, the Downloaded library, Remove), 653
  (first start: Public, dark; "Library : Public - 2 Books"; Private's
  line "From your own server (if installed)").
- fpcBookManager 21 (nick in settings / announcements / admin "Set"), 22
  (--nick / --no-nick), 23 (THE DAEMON: no arguments = the options;
  --server; changes reach a running server through a local token;
  --status; sudo --install-service / --uninstall-service - systemd) -
  NONE COMPILED; no fpc here. A hand-made unit file needs --server now.
  ASKED, not answered: Windows / macOS auto-start of bookmanagerd.

SEEN WORKING THIS SESSION:
- CODE-ONLY LINKING END TO END (14:16, 15:15): the reader's Select library
  > BookManager -> the site's code -> Open in browser -> "Yes, add it" ->
  in the account -> paired by ticket with the Mac mini's Delphi
  BookManager in 0.12 s, then the Pi's (0.0.20) by itself. BookManager
  636's ticket check (12:47, after an OLD SHORTCUT ran an old build - ask
  for the log's Version line first when "nothing changed").
- BookManager's Library tab (640): /Volumes/SN770/Books served from the
  Mac; Big Picture on the Steam Deck with the clock and "Private - N
  Books" (21:31: "Steam Deck layout - looks good...").

THE OWNER'S UI DECISIONS OF THE DAY - ALL IN notes/ui-design.md (standing
rule since 15:46: every UI change into it in the same zip):
- the library "Private" (was BookManager), the title "Library : Public -
  2 Books", the time HH:MM:SS at its right (Big Picture, TV), the page's
  foot title / author left, time right (3c0); one cover per book across
  editions; Author sorted by one key per author; the count a book once;
  This book: Download / Remove on every reader; the progress box 80 %
  wide; Dark from the menu turns every word of the library's top at once
  (656); a BookManager's NICKNAME ("Bedroom server" - only shown, nothing
  depends on it; 649's rename taken back by 650); the first start Public
  and dark; what a reader remembers (3e, written at the end).
- One way on the pairing panel: the site's code only; "Pair at
  BookManager instead" (6 digits) only when the site cannot be reached.
  The site: Open in browser lands on "Add this program? ... Yes, add it"
  (one press; the confirmation KEPT - a link with someone else's code).
  "That web page still needs simplifying but that can come a little
  later" (ui-design 8, OPEN).

OWED, in the other repositories (ui-design section 7's rows say which):
ReaderTVOS and ReaderVega - code-only linking (6b), "Private" and the
title, the nick, keeping a pairing by the BookManager's id, one cover
across editions, the first start, what they remember (3e: to check).
Then Android ("Next" 0 b - "Assuming no issues next time Android").

OPEN (the owner's): Account...'s place in BookManager (ui-design 9.2);
the link site's pages; Windows / macOS auto-start of bookmanagerd.

(Before session 30 - where it stood at the end of session 29: moved to
archive/CLAUDE.022 in zip 661.)

## Next, in this order

(Session 30 did 0 a3 for the Delphi reader and BookManager - code-only
linking - and the day's UI round: see "Where it stands". Next: the
asks there, then 0 a4 (link 2), then the OWED list, then 0 b, Android.)

0 a5. STORAGE - A GENERAL RULE (DECIDED 2026-12-05 12:40 and his answers;
   notes/ui-design.md 3, "Storage - a general rule"): places (this device,
   drives found, folders chosen), two limits each, the order the user's,
   1 GiB always free, the cache gives way to a download, nothing stored is
   moved unless the user moves a downloaded book (12:47 - This book > Move
   to...); a cached copy checked before use (12:50). ZIPS: 669 the Storage
   page and settings, the check; THEN IN THIS ORDER (a zip each, numbered
   as they come): downloads and offers obey; cached copies obey; Add a
   folder; Move to...; then Android's Download to and the TVs. Asked by the owner while the Deck was being tested -
   it comes BEFORE 0 a4 unless he says otherwise.

0 a4. LINK 2 - PROOF IN PLACE OF THE TOKEN (DECIDED 2026-12-05 10:26;
   the design notes/Link-protocol.md 12, written in zip 661 - read it
   first and change it there before any code). BEFORE THE OWED LIST:
   ReaderTVOS's and ReaderVega's code-only linking is then written once,
   for link 2. 12d ANSWERED 10:32: a link 2 reader REFUSES a link 1
   BookManager - so bookmanagerd's link 2 must be ready when the Delphi
   reader's is put out (the Pi). Then, a zip each,
   not compiled until the owner builds: (1) uLink - 12a /info with a
   nonce, the server's proof bound to its socket's address, the client's
   check, no X-Link-Token on /info - and the Delphi reader's StreamTokenOf
   by id (book-server.md 6.1's first bullet); (2) 12b - sessions, proofs
   on calls and on /slice addresses, link 1's token still taken; (3) 12c
   - web/link's `secret` (a settings key; tools/test_link.py), /pair/ticket
   kept under the site's install id (book-server.md 4.1), the token made
   at both ends; (4) bookmanagerd (fpcBookManager, its own repository -
   ITS SHA-256 TO CHECK, 12d); then ReaderTVOS, ReaderVega. Also wanted:
   tools/test_link.py run against BOTH servers (book-server.md 4.21).
   STARTED 2026-12-05 14:49 ("Done all that. Link 2" - 687 - 689 built
   and tried), then handed to a fresh session at 14:51 (context full).
   FOUND, for zip (1) - nothing written yet:
   - SERVER (uLink TLinkServer.CommandGet, `if Doc = '/info'` ~2536):
     /info adds "paired" from TokenOk(X-Link-Token) - link 2 reads
     `client` + `nonce` instead. FTokens is "token=CLIENT ID" lines (its
     comment says name - it is the id: /pair/confirm and /pair/ticket add
     Token + '=' + Client) - K for a caller = the LAST line whose value is
     its id. The address the call came in on: AContext.Binding.IP / .Port
     (Indy's local side; PeerIP is the caller's). LINK_VERSION = 1 (const
     at ~69; also in announcements and LinkSayBye ~1355). HMAC: System.Hash
     THashSHA2.GetHMAC (check its overloads in Delphi 13); nonce: 32 hex
     from a secure source - CreateGUID's on POSIX NOT CHECKED (12d).
   - CLIENTS OF /info: TLinkClient.Info (GetJson('/info') - NewHttp ~3620
     ALWAYS adds X-Link-Token: drop it for /info); uManager.pas ~2346
     (BookManager pairing to a reader); uMain.pas ~9924 (the reader's
     pairing); TLinkWatcher.GetInfo ~3433 (no token - discovery; stays);
     uReaderStreams' TReaderScan (Look on this network - no token).
   - WHERE THE READER SENDS ITS TOKEN: TReaderStreams.Look (uReaderStreams
     ~760) - FOnTokenOf = TfrmMain.StreamTokenOf(Id, Name) (uMain ~11729:
     by NAME first, then FLinkIds by id - book-server 6.1's hole; make it
     by id first) -> StreamServerHeard(Id, shown, Host, Port, Token) ->
     uStreamBook's calls with the token. Look runs on the main thread
     every 2 s (TimerTick) - THE PROOF MUST BE ASKED OFF IT: e.g. a proved
     cache (id + host:port -> proved / refused / asking) filled by a
     thread, Look passing Token '' (books faint) until proved; refused /
     link 1 logged once per id per run ("<id> at <address> speaks link 1 -
     needs updating" / "did not prove our pairing"), the link panel's
     state "needs updating" (LinkManagerState, ui-design 5).
   - The Pi's bookmanagerd is link 1 until fpcBookManager's zip: with
     reader zip (1) in, the Pi's books go faint ("needs updating") - say so
     when delivering, or hold the reader's refusal behind a setting until
     bookmanagerd is done (ASK the owner which).

0. SESSION 29 (the owner, 2026-12-03 20:18): "Assuming no issues next
   time Android, if issues - fix those then Android."
   a. / a2. DONE - the desktops' Steam deploy tested (597 - 619) and THE
      CONTROLS PAGE (621 - 635, seen): the items as they stood moved to
      archive/CLAUDE.022 in zip 661.
   a3. CODE-ONLY LINKING, THE DELPHI READER (desktops first) - BEFORE
      ANDROID. The design: notes/Link-protocol.md 6b (DECIDED 01:15: the
      site's code FIRST, the 6-digit code second; Sign out of the link
      site = the reader forgets the tokens it got by ticket; tested
      against the Pi's fpcBookManager - takes tickets already - AND the
      Delphi BookManager - 636). 636 ANSWERED 12:47 (seen working). ZIP
      638 = (1) below, the site account - SEEN WORKING 13:16 (code,
      Open in browser, claimed). 639 = (2), the pairing by ticket, and
      the owner's 13:09 - 13:15 simplification (one way on the panel;
      one press on the site). FOUND for the reader:
      - uLinkSite (demos/common, TLinkSite: Register / Status(installs)
        / AskCode / Ticket(server id) / Release; LinkSiteId lower-cases)
        is NOT in EpubReader.dpr yet - add it there by its path
        (..\common\uLinkSite.pas) and say the IDE adds the DCCReference
        (or PULL the .dproj first). It uses System.Net.HttpClient: fine
        on every platform.
      - THE MODEL TO COPY: the Delphi BookManager's own account flow -
        uManager AskSite (register, status, AskCode in a thread; the
        key kept whatever follows; 401 = made known again) and
        SiteAnswered / tmSite (the code shown until claimed, polled every
        code.Interval s), and PairWithTicket (TLinkClient.Info "ticket",
        TLinkSite.Ticket(server id), TLinkClient.PairTicket).
      - THE READER'S IDS: its site install id = its reader id (S.LinkId,
        uReaderSettings - "linkId"); it passes client=<reader id> to
        /pair/ticket (BookManager keeps readerId=token, ServerPaired);
        it keeps the token for BookManager's NAME in S.LinkTokens
        ("token=name" lines, as for a code - uReaderStreams.TokenFor).
        New settings: the site key (a secret - never logged) and
        claimed; perhaps the BookManager names paired BY TICKET (Sign
        out forgets those - or all, if simpler: ASK).
      - WHERE THE PAIRING HAPPENS: uReaderStreams.Look sees every heard
        BookManager (TLinkPeer: Name, Id, Host, Port; Token '' when not
        paired) - an unpaired one whose LinkSiteId(Id) is in the
        account's installs (status.php, cached for a while) -> a thread:
        Info (ticket?) -> Ticket -> PairTicket -> the token stored ->
        the library refreshed. Once per BookManager per run when it
        fails (404 / 403 logged), not every Look.
      - THE UI: notes/ui-design.md 5.3 and reader-menu (gen_reader_menu.py
        - the ONE table): Select library > BookManager with none paired
        shows the SITE'S CODE (ABCD-EFGH + link.epubunum.com) first,
        "Pair with a 6-digit code" the second row; Settings gains "Sign
        out of the link site" (only while in an account) and perhaps the
        account's state. A pad / TV can only show the code (no QR
        generator in the Delphi code - a desktop shows the address).
      - ZIPS: (1) the site account (register, code page, status poll,
        Sign out); (2) the pairing by ticket in Look; then the other
        readers (ReaderTVOS, ReaderVega, Android - the same 6b), each in
        its own repository / session.
   b. THEN ANDROID (a phone, a tablet, the Shield / Fire TV) with the
      whole of 558 - 610 - none of it has run there. To look at, said
      or asked during the session:
      - the menus on a touch build: Library and Back to the book are
        STILL in a book's menu there ("touch" / "finger" - MINE; is
        there another way back to the library on a phone / iPad?), a
        TV's Play / Pause row, Books folders (Android) in the library's
        own list - into Settings?; a book's menu is up to 9 - 11 rows;
      - OWED: omit_off on the page's Download book (the Shield has it -
        "valid for some Android devices"), so it is not shown faint;
      - an empty library that Show unavailable books emptied says
        nothing of the hidden ones on a touch build (583);
      - Columns' Auto on a phone / a TV (a TV's own default is OPEN,
        6 was proposed); Font's list there;
      - the Cached library, the labels, the spinner, "Getting books"
        (the phones' own "Adding books", reworded), the 60 % box;
      - a remote / the system's Back in the submenus (the stack).
   b2. WAITS FOR HARDWARE (the owner 22:24: "MacIntel can wait - I've
      decided to obtain a old, cheap, MacIntel Mini and an updated
      AppleTV. This will take over a week to arrange") - an Intel Mac
      mini to build and try on, and a newer Apple TV (ReaderTVOS's next
      test device: ask its model and tvOS when it comes).
      THE MAC ON INTEL (OSX64) - THE READER ONLY (the owner, 20:42
      "How easy / hard would MacIntel be?", 20:43 "Reader only for
      MacIntel"; not EpubBuilder - Whisper has no Metal there). After
      Android unless he says otherwise. FOUND, nothing built:
      - every .dproj lists OSX64 already; notes/Building-distributions.md
        has dccosx64 and redistributable_bin/OSX64/ (parts 4c, 5, 13);
        no CPU-specific code in the reader, demos/common, lib/ or fmx/;
      - NEEDED: FFmpeg's libraries built for x86_64 (tools/redist.sh
        collect uses the machine's OWN architecture - an Intel Mac, or
        a cross build that is not set up); TSteamAPI's packages for
        OSX64; the deployment's OSX64 entries (his .dproj /
        .deployproj); on Steam ONE UNIVERSAL APP, not a second depot
        (DECIDED 20:44: "Universal") - the program and every library in
        the bundle holding both architectures (lipo joins an arm64 and
        an x86_64 file; FFmpeg's dylibs each need it, and Steam's own
        library must be universal too - LOOK). Delphi is believed to
        have a project option that makes the universal program when
        both platforms are built ("Generate macOS universal binary
        file", under the OSXARM64 platform) - NOT CHECKED: look it up
        in his Delphi 13 before planning round it;
      - TO CHECK: the least macOS the app says it runs on (Intel Macs
        stop at an older macOS than his 27); a real Intel Mac to try it
        (Rosetta on his shows only that it starts and plays);
        uMacWindow's full screen there.
      - "MAYBE MANAGER" (20:43): BookManager for the Intel Mac too -
        NOT DECIDED, and which one not said: demos/BookManager (Delphi;
        its .dproj lists OSX64) or fpcBookManager's bookmanagerd + admin
        (FPC / Lazarus, its own repository - built on the Mac itself).
        What either needs there has NOT been looked at. ASK.
   c. OWED OR OFFERED, his to choose (none urgent):
      - a settings version + a "Reset settings" row (a changed default
        never reaches an old settings file - the Deck's Highlight word);
      - "Storage" as a submenu (books here, cached + Clear, working
        files, free) in place of "Book storage 2.0 GB, 0 MB used";
      - ReaderTVOS: one cover per book, Show unavailable books, the
        paused highlight - its own zips, its own repository;
      - code-only pairing (the third step of the order agreed);
      - EpubBuilder's F5 / F6 (its Menu / Queue keys - the shared table;
        the reader has none now): to change too?
      - a mouse's DRAG still moves a page while playing; Learn to
        read's "say it again" has no key (R went in 607), its click on
        a word was kept; Ctrl+O / Ctrl+F / F3 / Ctrl+Plus / Minus kept
        as a windowed desktop's menu-bar commands;
      - "back to where I was" after a jump (a free key: Insert / Delete);
      - a desktop preparing books in the background as a phone does;
      - the Steam overlay's log line every 6 s (uSteam - both programs).
   The builder's open ends below (1) are as session 26 left them.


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
   the archive, zips 466 - 468, and ReaderTVOS's CLAUDE.md.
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
  are in the archive (412 - 430 moved in zip 448, 431 - 457 in
  zip 464; `grep -n "## Zip 443" archive/CLAUDE.*`).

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
  the iOS handover (470): their sections are in the archive
  (moved in zip 479; `grep -n "## Zip 460" archive/CLAUDE.*`).

## Session 22 (2026-11-29 18:11 - 21:46) - the iOS reader to the Apple TV's
- Select library and the Public library (471), its audio by the reader's
  own /slice (472), "downloadable" / "streamable" (473), Download book
  (474), the "Downloaded" label (475), tap / hold in the library (476),
  the link panel closing itself (477), the App Store build (478), the
  handover (479): their sections are in the archive (moved in
  zip 492; `grep -n "## Zip 474" archive/CLAUDE.*`).

## Session 23 (2026-11-29 21:50 - 2026-11-30 19:15) - Android to the iPad's, then the fixups
- 21:50 the owner: "Android Phone + TV need the new stuff on iOS now";
  "Reader". The repository at 228b2fa "iOS Store Submitted" (version
  479: zips to 479 in). Asked, answered: (1) a phone STREAMS BookManager's
  books as the iPad does; (2) Select library replaces only Get books from
  BookManager (Books folders stays); (3) the Pixel / Shield not built
  with 459 - 479 yet - write the zip anyway.

(Zips 480 - 557 - sessions 23's zips, 24 - 27, the handovers 528 and 556,
the code review's zip 557: moved to the archive in zip 562;
`grep -n "## Zip 557" the archive`.)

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
files looked for - moved to the archive in zip 569; what they
decided is in `notes/ui-design.md`.)

(Zips 564 - 570 - notes/ui-design.md begun, the kept copy played, the
look's settings proposed, FFmpeg and "Connection: close", the
narration's start, the spinner, the pad's steps: moved to
the archive in zip 578.)

(Zips 611 - 617 - the session 28 handover, the Controls page and the
Intel Mac into "Next", the archive in numbered files: moved to the
archive in zip 620.)

(Zips 618 - 620 - the Mac's Big Picture start covered (618, seen
working), the desktops tested, the Intel Mac waits: moved to the
archive in zip 622.)

(Zip 621 - Settings > Controls from one table, the keyboard page drawn:
moved to the archive in zip 624.)

(Zip 622 - the pad's Controls page, render_pad.py, art/pads/, the
staging: moved to the archive in zip 625.)

(Zip 623 - render_pad.py: the frame cut to the pad, the exact amber:
moved to the archive in zip 627.)

(Zip 624 - render_pad.py: the D-pad at rest: moved to the archive in
zip 628.)

(Zip 625 - render_pad.py: square to the view, equal margins, the D-pad
cut along its diagonals: moved to the archive in zip 629.)

(Zip 626 - notes/pad-renders.md, tools/pad_logo.py: moved to the archive
in zip 630.)

(Zip 627 - the reader's logo on the pads' centre button: moved to the
archive in zip 631.)

(Zip 628 - the Controls page's picture above the rows (uPadMenu's
NextPictureHeight / PictureArea): moved to the archive in zip 632.)

(Zip 629 - the Controls page: the Deck always its own controls: moved to
the archive in zip 634.)

(Zip 630 - render_pad.py: the readers' amber exact; the pads copied with
a hand-copied build: moved to the archive in zip 635.)

(Zip 631 - render_pad.py: the D-pad's arm only: moved to the archive in
zip 636.)

(Zips 632 - 635 - the menus' whole rows, the Controls page following a pad
swap, the owner's three hints, the pad in use with several pads: moved to
the archive in zip 637.)

(Zip 636 - code-only linking, 1 of N: the Delphi BookManager takes
readers' tickets - SEEN WORKING 2026-12-04 12:47 ("ticket":true once
re-claimed; the owner's first run was an old shortcut's build): moved to
the archive in zip 638.)

(Zip 637 - the session 29 handover: moved to the archive in zip 639.)

(Zips 638 - 641 - code-only linking, 2 - 3 of N: the reader's site
account, the pairing by ticket, one way on the panel and one press on the
site - SEEN WORKING with the Mac's and the Pi's BookManager; 640
BookManager's Library tab - seen; 641 the Steam overlay's log line: moved
to the archive in zip 645.)

(Zips 642 - 646 - the Author order by one key, one cover per book
across editions, "Private" and the library's title, ui-design.md caught
up, the count a book once: moved to archive/CLAUDE.022 in zip 649.)

(Zips 647 - 651 - the clock and the page's foot, Download / Remove on a
desktop, the 80 % box and "Getting books from pi5", the NICKNAME (650),
a desktop's download taken in: moved to archive/CLAUDE.022 at session
30's handover.)

(Zip 659 - the code review of BookManager's server, its nine findings
mended - THE LIST IS notes/book-server.md 1 and 4: moved to
archive/CLAUDE.022 in zip 661.)

(Zips 660 - 662 - the review of the reader's side of the link (THE LIST
IS notes/book-server.md 5 and 6), link 2 decided and its design
(notes/Link-protocol.md 12), a reader of link 2 refuses a BookManager of
link 1: moved to archive/CLAUDE.022 in zip 664.)

(Zip 663 - the hint of 659's first compile: moved to archive/CLAUDE.022 in
zip 666.)

(Zip 664 - a downloaded open book moves to its file (SEEN WORKING 12:14), the
covers' tooltips (not enough - 667): moved to archive/CLAUDE.022 in zip 668.)

(Zip 665 - a drag scrolls a desktop build's library: moved to
archive/CLAUDE.022 in zip 669.)

(Zip 666 - ui-design.md is the readers'; the offered ideas gathered; the
reader's README keys: moved to archive/CLAUDE.022 in zip 671.)

(Zips 667 - 668 - no tooltips on the Deck (the hint text gone), the storage
rule written: moved to archive/CLAUDE.022 in zip 671.)

(Zips 669 - 672 - Settings > Storage (the places, limits, order, Clear the
cache; a cached copy checked before use; the Cached marks), its compile
errors (670: Winapi.Windows' FindClose), a paired BookManager asked where
it was last reached (671), 671's compile errors (672): moved to
archive/CLAUDE.022 in zip 673 - THEIR "TO SEE" LISTS ARE STILL OPEN:
`grep -n "## Zip 669" archive/CLAUDE.022`.)

(Zips 673 - 676 - Look on this network (the system's address dialog gone),
its compile error, the link panel a row per BookManager, Storage's Other
drives: moved to archive/CLAUDE.023 in zip 677 - their "TO SEE" lists are
still open: `grep -n "## Zip 67" archive/CLAUDE.023`.)

(Zips 677 - 680 - downloads and offers go where the storage places say
(SEEN 14:00: a download went), the download's box takes the pad, cached
copies go where the places say, an empty library is left for Private or
Public: moved to archive/CLAUDE.023 in zip 682 - their "TO SEE" lists are
still open there.)

(Zips 681 - 684 - 679's compile error, Download to (SEEN 14:19), the last
place first in it, a book downloaded to a drive removable (SEEN 14:25):
moved to archive/CLAUDE.023 in zip 685.)

## Zip 685 (on top of zip 684): This book > Move to...
NO PACKAGE REBUILD. No .dproj. EpubReader only. NOT COMPILED. Files:
demos/EpubReader/src/uMain.pas (MovableFile, MoveTargetsFor, ShowMoveTo,
MoveToChosen - the copy's thread, QueueMoveStep / QueueMoveDone, MoveStep,
MoveDone, MoveCancelClick; MODE_MOVE_TO; FMoveFrame routed in PadPress and
FormKeyDown), uReaderMenu.pas + notes/reader-menu.md / .json (generated:
MENU_MOVE in This book, MENU_REVISION 14), tools/gen_reader_menu.py,
notes/ui-design.md (3 Storage rule 6), CLAUDE.md (681 - 684 to the archive),
archive/CLAUDE.023 + INDEX.md, demos/common/uVersion.pas (685).
- 2026-12-05 14:25 the owner: "OK, that's all good - next" (684 SEEN).
- THE MOVE: room made in the place chosen (StoreChooseDownload - its
  cached copies may give way), <name>.part written in 1 MB blocks (the box
  told every 200 ms), checked (size, LinkLooksWhole), renamed, THEN the
  old file deleted (not deleted: the new one goes, "in use?"); FRecent's
  FileName and FDownloads follow (the book's key is its name - the same).
  Cancel: the .part deleted, nothing changed.
- TO SEE: Forward the Foundation (on D:): This book > "Move to...  on
  Drive D: >" > This computer - Moving, the bar; then on This computer,
  Downloaded, opens at its place; D:\EpubUnum\Books without it. The open
  book: no Move to... row.

## Zip 686 (on top of zip 685): Move to... for the open book too
NO PACKAGE REBUILD. No .dproj. EpubReader only. Files:
demos/EpubReader/src/uMain.pas (MovableFile; MoveToChosen closes the open
book first), notes/ui-design.md (3 Storage rule 6), CLAUDE.md,
demos/common/uVersion.pas (686).
- 2026-12-05 14:34 "If a book is on D there is no option toi move it back
  to C"; told the two cases (the open book left out; C: is the system
  drive - never found, and This computer here is E:\SteamLibrary\...\
  Books); 14:35 a screenshot: Forward the Foundation, the large first
  cover (the open book), This book = Remove 846 MB, Cover, Back: "Forward
  the Foundation is on D: No option to move here". NOW: offered; chosen:
  StopPlaying, RememberBook, EpubUnum1.Active := False, View1.Clear,
  FBookFile := '' - then the copy as 685.
- OPEN, NOT ANSWERED: whether C: (the system drive) should be offered as
  a place (StoreDrivesFound leaves it out).
- TO SEE: This book on the open book on D: - Move to... on Drive D: >;
  This computer - Moving; its cover then opens it at its place.

## Zip 687 (on top of zip 686): the library has no book open behind it
NO PACKAGE REBUILD. No .dproj. EpubReader only. NOT COMPILED. Files:
demos/EpubReader/src/uMain.pas (CloseOpenBook, called by ShowLibrary after
RememberBook; 686's move uses it), notes/ui-design.md (3.13), CLAUDE.md,
demos/common/uVersion.pas (687).
- 2026-12-05 14:37 the owner: "That isn't the open book - it's the last
  one I was reading / It should not be open when on the library screen".
  Until 687 the book stayed open behind the library (OpenCover's "the open
  book: back to it, where it was" - an instant return), and every rule
  that spares "the open book" (664's download, the copy kept, 685's move,
  Clear the cache) held for the large first cover. NOW: ShowLibrary ->
  StopPlaying, RememberBook, CloseOpenBook (EpubUnum1.Active := False,
  View1.Clear, FBookFile / FAudioPath / FClip reset). Those rules still
  stand for a book open on its PAGE (a menu over the page).
- TO SEE: read a book, back to the library - the log "library: <file>
  closed - its place kept"; This book on it offers Move to... / Remove;
  its cover opens it ("Opening book" briefly) at the place left, playing
  as before (3a.1).

## Zip 688 (on top of zip 687): ui-design.md caught up with the session
NO PACKAGE REBUILD. No .dproj. Notes only (no code). Files:
notes/ui-design.md, CLAUDE.md, demos/common/uVersion.pas (688).
- 2026-12-05 14:39 the owner: "OK, all of this stuff needs to be in
  ui-design". Checked zips 661 - 687 against it; put in: Storage's status
  (BUILT 0.0.669 - 687, "the open book" = one open on its page), the
  system drive left out and the open question (rule 2), the Download to
  box's words as seen (rule 4), rule 6 / 9 / 3.6 / 3a.1 / 1's
  "never the open book" after 687, `linkHosts` in 3e, the Mac's Local
  Network permission (5), the 13:0x proposal marked answered, twelve rows
  in section 7 (3.6 - 3.13, the box, storage, empty library, Look on this
  network, link panel), three items in 8's "Offered, not answered".
- RULE KEPT: every UI decision goes into ui-design.md IN THE SAME ZIP as
  the code - CLAUDE.md's zip sections are the history, not the record.

## Zip 689 (on top of zip 688): a library with books always has a cover chosen
NO PACKAGE REBUILD. No .dproj. EpubReader only. NOT COMPILED. Files:
demos/EpubReader/src/uMain.pas (DrawLibrary's AFromBook and FDrawnLibrary;
ShowLibrary passes the book just closed), notes/ui-design.md (3.5, 6's
state 1, a row in 7), CLAUDE.md, demos/common/uVersion.pas (689).
- 2026-12-05 14:43 the owner: "When you have finished reading a book the
  book you were just reading should be highlighted in the Library / When
  switching Library always make the first item in it the active one / The
  only time you should see the no book selected library menu is when there
  are no books"; 14:44 "Add this to ui-design of course".
- NOW: DrawLibrary always chooses a cover when there are any - the book
  just read (ShowLibrary: RememberBook put it first; matched by
  BookFileName(FBookFile), else cover 0); the first when ShownLibrary is
  not the library drawn last (FDrawnLibrary - every way of switching:
  LibraryChosen, EmptyLibraryMove, a pairing); else the cover kept (521);
  else the first. Zip 520's "none until the pad moves it" is gone.
- TO SEE: read a book in Title order, back to the library - its cover
  framed, scrolled to (log "library: the book just read chosen - cover
  n"); Select library > another - the first cover framed ("library: <name>
  shown - its first book chosen"); the menu (Menu / Start, a phone's Menu
  button) has the book rows; an empty library - the menu of no book.

Last number used: 689
