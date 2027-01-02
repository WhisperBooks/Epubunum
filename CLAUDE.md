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
an important document"): kept whole; AT 128 KB IT IS SPLIT (owner
2026-12-07 10:49: "At 128k split ui-design into 64k or smaller blocks"):
by its sections into notes/ui-design-1.md, -2.md ..., each 64 KB or less,
ui-design.md then only saying which sections each holds - in the zip that
takes it past 128 KB, the owner told at the top of the reply
(tools/project_check.py warns from 112 KB, fails at 128 KB and fails a
block past 64 KB). SPLIT IN ZIP 760 (2026-12-08, at 131 KB): four parts,
notes/ui-design-1.md - -4.md, ui-design.md their index; a part that
would pass 64 KB is split again.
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
- THE OWNER BUILDS AND TESTS EACH ZIP AS IT COMES (2026-12-08 03:32: "I
  build and test incrementally - all up to 753 are tested" - said after
  he had been asked for a build four times in a night of "next"s): "NEXT"
  AFTER A ZIP MEANS IT BUILT AND WAS RIGHT; what is wrong he says. Never
  ask him for a build before going on, never count "zips not compiled",
  never hold work back for one. Each zip still says what is not known
  until it is built - once, in its own summary.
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

- WHAT IS ONLY AN AUDIOBOOK'S, its UI too, goes into
  notes/ui-audio-only.md (zip 815), not into ui-design.
- EVERY UI CHANGE GOES INTO notes/ui-design.md - ITS PART, ui-design-N.md
  since zip 760 (ui-design.md says which holds which section) - IN THE SAME ZIP (owner
  2026-12-04 15:46: "All UI changes belong in notes/ui-design.md - I hope
  you're updating this" - zips 640, 642 and 643 had not; 645 caught up):
  the readers' AND BookManager's (its section 9), with DECIDED / BUILT and
  the owner's words. NOT CREATOR'S (owner 2026-12-05 11:31: "This is only
  for Reader though, Creator will have it's own design later"): its own
  note when its design is begun. An idea offered and not answered goes
  into ui-design.md 8 ("Offered, not answered"), not only into "Next".
  ui-design.md MAY GROW TO 128 KB (the owner 11:31), then is split into
  64 KB blocks (2026-12-07 10:49) - the rule at the top; split in zip 760.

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
- A routine's declaration never goes between two types of a type section:
  it ends the section, and the next type has no "type" (zip 716 - the
  package did not compile; 718 mended it).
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
  window: a grid, rows given by uMain, a double-click calls back);
  since zip 813 uAudioScreen (an audiobook's screen); since zip 820
  uForget (Forget everything: what goes written down, done at the next
  start); since zip 821 uReaderPair (pairing begun on the reader, the
  plain routines: a code's six digits, two libraries of one name, a
  pairing's lines in the settings added and forgotten - under FPC by
  themselves); since zip 823 uStreamBlocks (a streamed book's blocks kept
  for EVERY opening of it - uStreamBook's TStreamBookStream asks it before
  it asks the server; under FPC by itself).
- `demos/EpubBuilder` - uBuilder (window, queue, Big Picture pad flow,
  benchmarks, link server), uCalibration (calibration on the clearest
  120 s of a reference text, diagnostics), uHistory (build history and
  estimates), uModels (catalogue, downloads, Core ML encoders),
  uCovers / uCoverPick, uBenchProgress, uMacWindow, EpubBuilder.sh;
  since zip 546 uBookMatch (folders dropped: TBookScan walks them on a
  thread, MatchFind pairs EPUBs with .m4b audiobooks - the rules in its
  header and the builder's README); since zips 788 - 789 LoadQueue takes
  a queue file's relative names from its own folder (PublicRead's).
- `demos/BookManager` - uManager (window, tabs, Send to phone, serves
  its books to readers), uTransfers (worker, poller), uRoute.
- `demos/EpubConsole` - the command-line tool (--words, --overlay ...).
- `demos/PublicRead` - a console program (zip 778): for every book of a
  reading list (TheLittleRead.json beside it) the LibriVox recordings,
  their Internet Archive downloads, the Project Gutenberg texts and the
  Open Library record; --winner / --popular choose one match a book
  (783 - 785), --download DIR fetches its EPUB and .m4b files into DIR and
  writes EpubBuilder's queue file there, every name relative (786 - 789); src/uPublicRead (the lookups, TPublicFetcher and
  its cache - no console or window code). Delphi's own HTTPS and JSON:
  no package, no demos/common but uVersion. Its README has the usage, the
  matching rules, the results file's names and the known limits.
- `demos/common` - uLink (UDP discovery 47820, HTTP 47821-47830,
  pairing, /books /book /slice /upload /bye, TLinkFinder.Watch for typed
  addresses), uLinkSite (link.epubunum.com client), uDebugLog, uVersion,
  uMachine, uEpubUnum (shared folders), uProgressFrame ("Opening book" /
  "Adding books" frames), uSteam / uSteamPad / uSteamBoard, uWebBoard,
  uGpuPower, uInhibit (keep awake, Game Mode sleep), uQuitSignal,
  uRedraw, uCards (memory cards), uAudioBook (zip 813: an audiobook's
  files, chapters, names - m4b, m4a, mp3; no FFmpeg).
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
- `notes/ui-audio-only.md` (zip 815: everything that is only an
  audiobook's, its UI too; it took the place of notes/audiobooks.md),
  `notes/Building-distributions.md` (how every library and file of a
  distribution is made - keep in step), `notes/Windows-on-Arm.md`,
  `notes/Link-protocol.md` (zip 458: BookManager's link as the readers
  speak it - the tvOS reader's reference; KEEP IN STEP with uLink,
  uBonjour, uStreamBook, uReaderStreams, uReaderLink),
  `notes/book-server.md` (zip 659: the code review of both book servers
  - TLinkServer and fpcBookManager's bookmanagerd; zip 660: the reader's
  side of the link - every finding, what was changed, what is OPEN; a
  finding closed moves out of its "Open", one re-opened says why; its
  1a - 1i, what zips 744 - 752 built, are `notes/book-server-built.md`
  since zip 753, and Link-protocol's section 10 is
  `notes/Web-libraries.md`),
  `notes/Vega.md` (zip 532: Vega OS - the devices, the decision, the SDK
  on the Mac, Developer Mode, the stick by TCP/IP, what a Vega reader
  needs read in Amazon's docs first), `notes/ui-design.md` (zip 564:
  THE READERS' UI - every decision on the library, its checks, its
  layout, pairing and the menus, marked DECIDED / BUILT / PROPOSED /
  OPEN, and where each reader stands; for ReaderTVOS and ReaderVega
  too. A CHANGE TO A READER'S UI OR LIBRARY RULES CHANGES IT IN THE
  SAME ZIP; since zip 760 in four parts, ui-design-1.md - -4.md, by
  section - 1 - 3b / 3b2 - 4 / 5 - 6b / 7 - 9 - ui-design.md their index). OWED (owner 21:34 "I really should
  have a TVOS one too"): notes/tvOS.md - the Apple TV reader's notes.
  `notes/book-details.md` (zip 742): the book page - narrator, genres,
  synopsis - DECIDED, nothing built; "Next" 0 a2.
  `notes/whisper-bugs.md` (zip 776): faults in whisper.cpp / ggml
  themselves that a build ran into - seen, the cause in the source,
  verified / inferred, the ways round. THE OWNER REPORTS AND FIXES
  UPSTREAM BY HAND ("they don't like AI bug reports"): no text for
  upstream; a fault that cannot wait is patched in whisper-dev (its
  patches/ folder). 1: the DTW abort on a 2-frame window (OPEN upstream,
  PATCHED HERE - whisper-dev zip 30).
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
  .old; past 8 MB (BookManager 1 MB, zip 740) it goes to .old and a new
  one starts with the version and build again. A file that cannot be
  renamed (Windows: another program has it open) is copied to .old and
  emptied in place (zip 755 - before, it grew without limit).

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
- ANDROID TV (NVIDIA Shield P2897, Android 11; 192.168.1.60 - the owner
  2026-12-14): the Shield's "menu"
  button is its Settings button (Android keeps it): OK on the page opens
  the menu, Up from the library's top row too, OK held in the library.
  ITS LOGS (zip 801): ours,
    cmd /c "adb -s 192.168.1.60:5555 logcat -d -v raw -s epubunum > C:\video\EpubReader-debug-shield.log"
  and when the reader is closed with no line of ours saying why, Android's
  own (an ANR, a native crash, the low-memory killer):
    cmd /c "adb -s 192.168.1.60:5555 logcat -d -b crash -v time > C:\video\shield-crash.log"
    cmd /c "adb -s 192.168.1.60:5555 logcat -d -b main,system,events -v time > C:\video\shield-all.log"
  (adb connect 192.168.1.60:5555 first if adb has lost it).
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
- THE READER PAIRS FROM ITS OWN END TOO (zip 821, Link-protocol 6a - as
  webOS and Vega): Library ("Select library" until zip 827) > BookManager ALWAYS opens the list of
  libraries (Private library); a row "not paired" is asked to show ITS
  code (BookManager's window, a server's admin program, a PicoPanel's
  screen), the six digits are set on the reader - SIX CELLS ACROSS in the
  pad menu's picture area (zip 822; FCodeBox, CodeBoxPaint; uReaderPair's
  PairCellRect is the sum for drawing them and for a finger on them): the
  pad's four directions are the code's while that box shows (PadPress:
  LinkCodeShows -> LinkCodeKey), OK is the row selected (Pair). No account,
  no internet. The link site is a row of that list (Sign in to pair them
  all) and is asked nothing before it is chosen. A row paired and not on
  the network: Look again / Forget it. uMain: StartPairing,
  ShowLinkPanel (its boxes: LINK_BOX_*), LinkManagerChosen, LinkCodeAsk /
  LinkCodeAsked / LinkCodeSend / LinkCodeAnswered, LinkForget;
  TReaderLink.SetTokens keeps the running link server's tokens in step.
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

## PublicRead - where it stands (2026-12-14 12:42: THE 51 BOOKS ARE ON R2 AND LISTED; the Worker as the cap - zip 800) - READ THIS FIRST FOR PublicRead

2026-12-15 (ZIP 807): library.json HAS 44 BOOKS - the 8 whose sound
carries a picture track are out (the LG TV never plays them) and held
back in r2_upload.py's LEFT_OUT until built with the sound only; zip
807's section has the fix and the long-chapter files.

UPLOADED 2026-12-14 (zips 796 - 799, the owner's runs; zip 800's section
has it all): 51 books (49 titles, the Forsyte Saga three) in the bucket,
library.json 52 with A Scandal in Bohemia - read from
https://public.libunum.com/library.json at 12:37. NEXT HERE: the Worker
deployed as the library's only way in and its route FAIL CLOSED (zip 800,
web/public-slice/README.md); a reader's look at Public's 52; then the
takedown page and his open six (below). The block that follows is the
handover as it was BEFORE the upload.

THE NEXT SESSION'S WORK (the owner 2026-12-14 10:28 - 10:35): "In just
over an hour Builder will have finished this batch. They then need
uploading to R2"; "refresh the handover - I'll get this done in another
session as I won't be able to use the dashboard for upload".
- WHAT THERE IS: E:\Gut on his Windows machine - PublicRead --popular
  --download's folder (180 files, the .m4b files 24155 MB) and
  E:\Gut\output, the read-along books EpubBuilder built from
  E:\Gut\PublicRead-queue.json: 54 jobs = 52 titles (The Forsyte Saga
  three), 46 done by 10:13 (model ggml-large-v3-turbo; 2 min 36 s for
  Alice to 58 min 55 s for War and Peace), the last 8 running. Each is
  "<title> (Gutenberg N).epub", about the size of its audio.
- WHAT GOES UP NOW: 49 TITLES IN 51 JOBS. WINNIE-THE-POOH WAITS (the
  owner 2026-12-14 10:43: "Winnie the Pooh will be re-done in two
  weeks" - Milne's text is free in the UK / EU from 1 January 2027):
  not uploaded now, built again and put up then. STILL TO SETTLE FOR
  IT: E. H. Shepard's pictures (he died 1976 - protected to the end of
  2046) - look into Gutenberg 67098's EPUB before it is built again; a
  no-images EPUB is the way round. The owner also LEAVES OUT Anna
  Karenina (10:16; the Dutch recording, Gutenberg 13214) and All Quiet on
  the Western Front (10:24; Gutenberg 75011: Remarque died 1970, the
  translator A. W. Wheen 1971 - free in the US since 2025, protected in
  the UK / EU to the end of 2040 / 2041). TOLD, NOT ANSWERED:
  Heidi (1448) - the translator Marion Edwards'
  dates not found; Monte Cristo (1184) - no translator named in the
  record. The other translations (Hapgood d. 1928, Garnett d. 1946, the
  Maudes d. 1938 / 1939) are past life + 70. NOT A LAWYER'S CLEARANCE:
  the catalogue's dates and the general rules.
- WHERE: the public library's R2 bucket and its list -
  notes/Web-libraries.md (the bucket librivox-library, library.json,
  what a reader asks, the /slice Worker under web/public-slice) and the
  archive's zips 466 - 468. DECIDED 2026-12-14 10:56 (ZIP 796): rclone
  with an R2 API token, run by tools/r2_upload.py (Python on the Windows
  machine) on E:\Gut\output; the keys are the titles' slugs ("Slug
  only"), the Forsyte Saga's three -1 / -2 / -3; library.json made by the
  tool from the web's list (path, downloadable, streamable, size) and
  uploaded last. His upload is 110 Mbps: 23 GB in about half an hour.
- THE COST (10:28 "I imagine the cost here is trivial"; 10:33 "Anything
  under 10GBP is nothing to worry about"): R2 $0.015 a GB-month, 10 GB
  free, no egress charge - about $0.20 - $0.35 a month for 23 GB; "for
  the next few months myself and a tester or two will be the only users".
  notes/supporter-packs.md (zip 793) has the cost at volume.
- A TAKEDOWN PAGE (the owner 10:24: "something similar to a DMCA takedown
  page for any problem titles that slip thru") - told: worth having as
  the backstop, but no safe harbour for books he chooses and publishes
  himself (the DMCA's is for users' uploads, and is US law). NOT BUILT:
  a page on www.epubunum.com, and a way to take a title out (the
  bucket's object and its line in library.json).
- PUSHED: 778 - 790 as 097a921, 791 - 792 as 998feaf (2026-12-13 20:18),
  793 (notes/supporter-packs.md, written in ReaderWebOS's session) as
  43ff45a; the clone here was reset to 43ff45a before this zip.

THE SESSION AS IT WAS HANDED OVER ON 2026-12-13 18:40 (still true but
where the block above says otherwise):

ONE SESSION, 2026-12-13 (16:00 - 18:40, three contexts): zips 778 - 790,
all here, nothing in the other repositories. The clone here was
origin/main f64bd5d (= zip 777); NOTHING OF 778 - 790 WAS SEEN PUSHED.
The readers' state is the section below (session 33's, with what zips
742 - 777 added in their own sections - archive/CLAUDE.025 - .026).
- WHAT IT IS (the owner 16:20): the public-domain titles of the BBC's
  Big Read (TheLittleRead.json / .md: 58 books; title, author, language,
  author's country and birth country, year, the year each enters the
  public domain in US, UK, EU, AU, CA, IN, CN - FROM THE GENERAL RULES,
  NOT CHECKED BOOK BY BOOK) looked up for a free recording AND its text:
  "a library of candidate recordings to make a good public library out
  of (subject to vetting + laws)" (18:18).
- demos/PublicRead (console; src/uPublicRead has every lookup; its
  README has the usage, the rules, the results file's names):
  - a MATCH = a finished LibriVox recording + the Project Gutenberg text
    it names (781 - 782); 52 of the 58 have one; NO MATCH: Swallows and
    Amazons, Sunset Song, Gone with the Wind, The Little Prince, Animal
    Farm, Nineteen Eighty-Four;
  - --winner (783): the text most matches were read from, its complete
    recordings, solo / several readers / dramatic, then downloads;
  - --popular (785): no vote - the most downloaded complete recording
    and its text, alone (downloads = the Internet Archive's all-time
    figure; a set of parts counts as its least downloaded part);
  - --download DIR (786 - 789): the chosen text's EPUB 3
    ("<title> (Gutenberg N).epub") and the recording's .m4b files, ALL
    IN DIR, and DIR\PublicRead-queue.json for EpubBuilder - every name
    relative, the output "output/<the book's file name>"; --model NAME;
    a file there with the right size is kept (run it again after a
    break). 100 .m4b files, about 26 GB, for --popular's 52.
    SINCE ZIP 791 the files are fetched after the last book, --parallel
    N at once (4); since 792 a .part is gone on with (Ctrl+C
    loses nothing).
- EpubBuilder (788 - 789): uBuilder.LoadQueue takes a relative name from
  the queue file's folder (QueueFilePath), a bare model name from the
  models folder, and gives a job with no model the window's.
- WHAT THE OWNER HAS BUILT AND RUN: ALL OF IT. 778 - 781 (his output
  quoted); 791 (19:48: "Fetching 180 file(s) into e:\gut, 4 at once",
  4 - 13 MB/s a file); the queue he sent 2026-12-14 10:13 shows 786 -
  789 at work in Delphi - PublicRead's files and queue, EpubBuilder's
  LoadQueue (the files found, the window's model given), 46 books built.
  792 (the .part gone on with) was pushed; whether a Ctrl+C was tried is
  not known.
- HOW IT WAS CHECKED HERE (not in the repository; a new session makes it
  again): Free Pascal 3.2.2 (apt: fp-compiler, fp-units-rtl / fcl / net /
  base), `fpc -Mdelphiunicode`, with STAND-IN units for System.JSON
  (over fpjson - ITS TJSONNumber MUST NOT BE A TJSONString WITH A VALUE:
  778's bug hid behind that), System.Net.HttpClient (fphttpclient +
  opensslsockets; Get(URL) and Get(URL, stream)), System.Net.URLClient,
  System.NetConsts, System.Hash, System.IOUtils and a uVersion stub; the
  sources go through sed (System.SysUtils -> SysUtils, System.Classes ->
  Classes, System.DateUtils -> DateUtils, the Generics.Collections line
  out, " in '...'" out of the .dpr). All 58 books run in about 2 s from
  the cache once the sites have answered (about 250 requests).
- OPEN, THE OWNER'S (asked, not answered):
  1. the list's place - he runs C:\src\epubunum\notes\TheLittleRead.json,
     the zips put it in demos/PublicRead;
  2. a LANGUAGE for --popular / --winner: every language competes alike,
     so --popular's Anna Karenina is the DUTCH recording (the English is
     only in eight parts) - he dropped the title by hand (2026-12-14);
     an English-only (or named-language) rule OFFERED twice;
  3. a PROBABLE text for the 44 finished recordings that name no
     Gutenberg text (781);
  4. --winner's rules that are mine: votes count recordings; a work's
     number of parts = the highest any recording names;
  5. a better registry than Open Library (first year wrong for 25 of 58;
     its ISBNs are modern editions');
  6. Project Gutenberg asks programs not to crawl its pages: PublicRead
     asks one catalogue record a text, and --download one EPUB a text -
     a mirror or the catalogue feed if that grows.
- TO SEE (SEEN on Windows 2026-12-13 / 14 but the last step - the folder
  copied to the Mac and loaded there, NOT REPORTED; the queue file he
  sent has WHOLE E:\Gut paths, as KNOWN below says it will after a job):
    C:\src\epubunum\demos\PublicRead\Win64\Debug\PublicRead.exe C:\src\epubunum\notes\TheLittleRead.json --popular --only christmas --download E:\PublicRead
  "fetched epub 626 KB", "fetched m4b 89 MB", "1 job(s) for EpubBuilder";
  E:\PublicRead\PublicRead-queue.json loaded in EpubBuilder (Load...):
  "1 job(s) name their files without a whole path", "name no model:
  given ..."; the book built into E:\PublicRead\output; then the folder
  copied to the Mac and the same there.
- A SET THROUGH --download RAN RIGHT (his queue): Les Miserables one job
  of ten files, War and Peace one of eight in the volumes' order, The
  Forsyte Saga three jobs. NOT RUN ANYWHERE: --download with --winner; two items' .m4b
  files of one name in the one folder (not looked for among the 100).
- KNOWN: EpubBuilder saves the queue file again after each job WITH
  WHOLE PATHS - a folder moved after that carries the first machine's
  paths (copy it before the first job, or keep the queue file's
  original); no progress while one file downloads; the rights of a text
  or a translation where the library is offered are NOT checked
  (LibriVox's recordings are public domain; TheLittleRead's years are
  the general rules).

## Where it stands (2026-12-07 15:35, END OF SESSION 33 - the menus one set for every reader; Closing book; covers in place; the Mac's discovery port; BookManager's log) - READ THIS FIRST

SESSION 33 (2026-12-07 13:10 - 15:35, two contexts): zips 728 - 741 here;
nothing in the other repositories. PUSHED by the owner as 144554a (0.0.737;
checked against 728 - 737). 738 - 741 NOT PUSHED YET (the clone here was
reset to origin/main after the check, then 738 - 741 made on it).
(Session 32's "Where it stands": archive/CLAUDE.025.)
- THE MENUS (728 - 734; ui-design 6; notes/reader-menu.md, MENU REVISION
  30): one set of tables for EVERY reader, Steam too ("This applies to
  Steam too..."). A TV's page menu as Steam's (728: Library and Download
  book a finger's only); Back from a row's page goes to its caller -
  About, Books folders, Download to, Remove; a tap beside a box = Back
  (729); Settings > Look and Feel - one level of submenu in a submenu
  (730, 733); Books folders into Settings (731); no Back rows anywhere,
  Reading = Speed, Text size, Reading mode (732, 734) - "nearly all menus
  non-scrolling".
- "CLOSING BOOK" (735): Back to the library shows the "Opening book" box
  saying Closing book while the library is drawn (1.7 s on the Fire TV
  Stick).
- THE LIBRARY'S COVERS (736 - 737): the covers known shown one by one in
  the library's order (no "stall"), the library title clear of the clock;
  a list that comes later updates the covers WHERE THEY ARE (one drawing
  at a start; SEEN 14:10 "Far nicer").
- THE MAC'S DISCOVERY PORT (738 - 739): a reader and BookManager on one
  Mac share UDP 47820 (SO_REUSEPORT by TIdUDPServer.OnBeforeBind; macOS /
  iOS code only) - SEEN 15:20 "fixed".
- BOOKMANAGER'S LOG (740): a new file every 1 MB, the first lines again -
  SEEN 15:20 "manager has reasonable log".

THE DEVICES (2026-12-07 15:35): the FIRE TV STICK (AFTSS, Fire OS 7, the
Android 32-bit build) 0.0.737 PASSED (pairing, listing, opening, closing)
and is the FIRE OS TEST DEVICE now (the logcat command under FIRE TV with
its IP; the Ember waits - "it involved climbing stairs"); the Shield
0.0.737; Steam: Windows and Linux / the Deck 0.0.737 (fine), the Mac's
reader and BookManager 0.0.740 (fine); the Pi's bookmanagerd 26; THE iPAD
NOT CHECKED YET - session 34.

(The notes owed to ui-design.md here - section 6's two stale lines,
section 7's rows for 728 - 740 - DONE in zip 760 with its split, and the
iPad's findings of 2026-12-08 with them.)

THE APPLE TV IS UNAVAILABLE FOR SEVERAL WEEKS (the owner 2026-12-06
15:05): nothing is tried on it until he says it is back.

A BOOX IS COMING: the owner is getting a second-hand Onyx Boox Go Color 7
(Gen II) - Android 13, E Ink Kaleido 3 (colour 150 ppi, black and white
300 ppi). Until it comes, Settings' Screen preview stands in for it (SEEN
12:12: "really effective at simulating the difference. Naturally there
will be issues with refresh"). When it comes: Themes part 3 (it found,
E-ink light at the first start), the moving highlight's ghosting / lag in
Boox's refresh modes, the library's redraws.

OPEN (the owner's): as session 31 left them (Account...'s place in
BookManager; the link site's pages; Windows / macOS auto-start of
bookmanagerd; the reader listing all its books to BookManager; which
devices keep Bedtime besides the TVs; "Normal" or "Reading"); "Modify
Theme Colours" or "Modify Theme" (asked in 730); the TO SEE lists of 708,
713 - 726 (archive/CLAUDE.024) and 729 - 736 (archive/CLAUDE.024).

## Next, in this order

0 t. A STREAMED BOOK OF SOUND SLOW TO START (PicoPanel's handoff 16,
   2026-12-20 - the owner: "book streaming was REALLY slow to start", 78 s
   from a panel; notes/picopanel.md has the four answers). PicoPanel's
   build 97 (its handoff 17, zip 828): a sound comes at a book's speed now
   - "the panel has no more to give there"; the wait left is the index.
   ZIP 823 BUILT TWO OF THEM - SEEN 2026-12-20 15:03 (the Shield's log
   and the Presto's of one opening; notes/picopanel.md's last section):
   four blocks asked where eight were, none beside the sound, the
   background held until the sound was heard. 824 compiles (the log's
   0.0.824). WHAT IS LEFT IS THE INDEX: 18 of that opening's 24 s. ANSWER
   1 WAS PUT RIGHT THERE: the reader asks for the sound itself when the
   opening ends (AutoPlay), not at a press. The two small things of that
   log (the background as the library comes; the copy's first rate):
   MENDED IN ZIP 826, not compiled. PICOPANEL'S WORD (its handoff 17, in
   notes/picopanel.md): (b) for the index, not (a); nothing against the
   sound asked early; the sound's own speed is the panel's to mend. THE
   OWNER'S TO SAY, NOT BUILT: (a) THE SOUND'S
   INDEX KEPT ON THE DEVICE (16 MB before the first sound, every time) -
   only with the reader's own /slice between the player and the server
   (TWebSliceServer, a web library's way already), two ways written
   there, and PicoPanel's session has a word in it (what a panel sees of
   the sound); (b) THE SOUND ASKED FOR WHEN THE BOOK'S PACKAGE IS KNOWN,
   not at Play. NOT LOOKED AT: the 21 s of a first opening with nothing
   asked (words, chapters, the index - the Shield's processor), and 11's
   "the player took the index twice".
0 s. PAIRING FROM THE READER (PicoPanel's handoff 12 - 14, 2026-12-19; the
   owner 17:38 "Should be able to pair", 18:18 "reader needs changing and
   some thought"). ZIP 821 BUILT IT - SEEN 2026-12-20 13:45 as far as the
   code's box (the Shield, the owner's screenshot); ZIP 822 has the code's
   digits across (the owner 13:55) - SEEN: it compiles (pushed as
   delivered, 515b060) and, PicoPanel's handoff 15, the owner 14:21:
   "pairing is good now". The handoff's 15 is in notes/picopanel.md (zip
   823); ITS PROPOSAL - the box of a pairing asked from outside names the
   panel by its nick - is BUILT IN ZIP 824 (LinkAskerShown: by the name
   heard), not compiled. NOT YET SEEN OF 821: a wrong code, Forget it, two
   of one name, an account.
   THEN, the owner's to say (ui-design 8, notes/picopanel.md): OK = Pair or
   OK = the next cell; a phone's number pad; the list's words (its title:
   DECIDED 2026-12-19 23:17, "Private library" stays); Forget it for a
   library that is on the network; a paired row opening its library. OWED TO THE
   OTHER SESSIONS: ReaderTVOS pairs by 6 still (the Apple TV has no 6a);
   a pairing ended at the library (Link-protocol 12b, zip 828) is
   forgotten by the Delphi reader only;
   fpcBookManager's panel shows "Link site - join" first; a server cannot
   say in /info that its code pairing is off (Link-protocol 6a's end).
0 r. AUDIOBOOKS IN THE READER (the owner 2026-12-19 13:35). A FIRST VERSION
   WORKS - 14:51, after 0.0.817, on Windows: "OK, needs work but its
   functional". EVERYTHING IS IN notes/ui-audio-only.md: 8 where each reader
   stands, 9 WHAT NEEDS WORK (the order is ours, not his), 10 what he has to
   decide. ASKED AND NOT ANSWERED: what he means by "needs work"; whether it
   plays on with the screen off; which server lists his .m4b (BookManager and
   the PicoPanel, as pushed, list .epub only). Not seen: Android, iOS, the
   Mac, Linux, .mp3 books, Bedtime with one. Zips 813 - 816:
   archive/CLAUDE.027.
0 q. THE ANDROID READER FROZE AND WAS CLOSED WHEN A STREAMED BOOK'S SOUND
   WAS OPENED OVER A SLOW NETWORK (the owner 2026-12-19 01:32, the Shield,
   0.0.808): zip 810 (Android's prepare), zip 811 (every other wait on the
   way to a sound, every platform: 11:08 "Shouldn't freeze etc on any
   device"). NO WORD YET OF EITHER ON ANDROID: his "android still crashes"
   (11:16) was 0.0.809 (built 11:13 at fd29b3b, his log) - the same freeze,
   MediaPlayer.prepare again in Android's record of 11:14:32. A STREAMED
   BOOK'S PICTURES AND CHAPTER TEXT: zip 812 (a picture on the test book's
   first page - the owner 11:22). (Their sections: archive/CLAUDE.027.)
   Zip 811's and 817's streamed sound plays on Windows (an audiobook's,
   14:51); no word yet of the Shield. STILL READ OVER THE NETWORK IN THE
   WINDOW'S THREAD, read in the code: Change cover's pictures (uMain), and
   the library making a streamed book's cover when its file is missing
   (DrawLibrary's EnsureCover - the reading thread has made it normally).
   LEFT OPEN besides: another book's copy dropped only for one
   that gets in (StreamCacheBook); LEARNING ON ANDROID (AND iOS): NOTHING
   STOPS A WORD AT ITS END, read in the code and in zip 810's simulation,
   not seen on a device - their PlayRange ends only when Position or Ended
   is asked, tmPlayTimer asks only while FPlaying, and SayWords does not
   set it; TFFMpegAPI could cut a network read short (an interrupt callback
   for avformat) - then a desktop would not wait up to 1.5 s at its close.
   THE REST PICOPANEL'S SESSION FOUND (a Cancel that takes 60 s, a 503
   taken as a failure ...): the table at the top of notes/picopanel.md.
0 p. PUBLICREAD - UPLOADED 2026-12-14 (51 books, the list 52). THE
   SHIELD's ANR on War and Peace's Contents: zip 801 (TO SEE there). OPEN: zip
   800's Worker deployed by the owner (`npx wrangler deploy` on the Mac,
   the route public.libunum.com/* FAIL CLOSED, the curl that shows the
   Worker answering - web/public-slice/README.md); Public's 52 seen in a
   reader, a big book (War and Peace) played; then the takedown page and
   his open six. WAS: THE UPLOAD TO R2 (the owner 2026-12-14 10:35: "I'll
   get this done in another session"; "PublicRead - where it stands"
   above has what, which 50 and where): TOOL WRITTEN IN ZIP 796
   (tools/r2_upload.py; its section has his commands) - RUN for A
   Christmas Carol 11:31 (zip 798's section), the rest waits for the
   batch; costs / cap / cache in notes/Web-libraries.md (Winnie-the-Pooh NOT in it: January 2027, built
   again - its pictures looked at first). After
   it: the takedown page; his open six (the language first: it changes
   what is downloaded). SAID FOR LATER: "This will very
   likely change but this is a good starting point" (16:20); "the
   recording may not be the best but we can work that out later"
   (18:07); the vetting and the law of each book before anything is
   offered (18:18).
0 a. iOS - SESSION 34, BY ITSELF (the owner 2026-12-07 15:35: "ios can be
   by itself") - the iPad (the iPhone too if he has it at hand: ASK). The
   last of the test order of 14:12 (the Fire TV Stick, Steam, iOS). Build:
   the packages EpubUnum and EpubUnumFMX for iOS, then EpubReader; RUN
   WITHOUT DEBUGGING (PAServer); the log copied off by the devicectl
   command under iOS (before the app is started again).
   1. THE BASIC CHECK (ui-design 7's ORDER): link 2 has NEVER RUN on iOS
      (690 - 698: proofs, signed calls, pairings by id, tickets): the
      Local Network question; BookManager found by Bonjour (the Mac's) or
      a typed address (the Pi's: Look on this network / Address...);
      paired - by the link site's ticket (the reader in the account) and
      by the 6-digit code; both BookManagers' books listed; a book
      opened, played (/slice), closed; Public too. The 738 code is under
      MACOS, so it is in the iOS build - harmless (iOS takes no UDP in,
      zip 438), but the finder's log line says whether it bound.
   2. THEN SESSION 33's UI ON A TOUCH BUILD (ui-design 6, 3, 3a): the
      menus as the tables give them with "touch" / "finger" (Resume,
      Library, Download book on the page's menu; no Exit - not_ios); NO
      SYSTEM BACK on iOS: every submenu, Look and Feel inside Settings,
      About, Download to, Remove (Books folders is Android's only -
      "folders") left by a TAP BESIDE THE BOX (729)
      - the one way out, so it must work everywhere; Closing book; the
      covers one by one and updated in place; Themes and Reading modes
      (never run on iOS); the library title's own clock rule (none on
      iOS - the system's).
   3. THEN ui-design 7's "Android, iOS" column for the iPad as a
      checklist, the "not run" rows first; every difference mended, small
      zips. (The Android devices' own run of the column - the phone, the
      Shield, the Fire TV Stick - after iOS, before ReaderVega.)
   WAITS FOR THE APPLE TV (the owner 2026-12-08 15:59: "iOS will be a
   chore. May as well wait for AppleTV to be available again and do them
   all at once"): steps 2 - 3 and 0 a1 with ReaderTVOS's next work, the
   iPad and the Apple TV together. Step 1 is done (below). Until then the
   Android devices' run of the column comes first.
   SO FAR (2026-12-08 15:31 - 15:57, 0.0.756 - 757): STEP 1 PASSED on
   the iPad - Bonjour finds both BookManagers (the Mac's since 757),
   paired with both (the Pi by the link site's ticket; the Mac "paired
   it last run"), "All 54 now", a book plays from both servers, Public
   fine. STEP 2 begun: Settings > Controls is WRONG on a touch build
   ("Controls menu mesed up - needs some thought though anyway") - with
   no pad it falls to the keyboard and mouse's page and its drawn
   keyboard (ShowControlsMenu: FPad = nil); Android's phones / tablets
   the same - PARKED, below.
0 a1. PARKED - iOS'S OWN CONTROLS (the owner 2026-12-08 15:57: "Park -
   the iOS ecosystem has very specific UI control requirements anyway"),
   with iOS's interface rules, its own design:
   - THE CONTROLS PAGE ON A TOUCH BUILD (offered 15:49, not answered): a
     touch page (a tap opens a book, a hold its menu, a drag scrolls; the
     bar at the foot; a tap beside a box closes it), and / or Controls
     left out on touch builds as Exit is on iOS. Today it shows the
     keyboard's page there.
   - AN iPAD KEYBOARD: NO KEY REACHES THE READER ("No keyboard at all",
     15:54) - FMX on iOS takes a hardware keyboard's keys only into a
     focused text box. The way found, nothing built: UIKit's
     pressesBegan:withEvent: added to FMX's view by raw objc calls (as
     AVPlayer), UIKey's keyCode turned into FormKeyDown's vk codes - then
     every key of the table works, the keyboard's Controls page when a
     key was used last, and Cmd+. (Apple's Esc where a keyboard has
     none) as Menu beside Esc. The owner's keyboard has no Esc: a HOME
     key in its place (a square - iPadOS keeps it, the app never sees
     it). Meanwhile iPadOS can make Caps Lock an Escape (Settings >
     General > Keyboard > Hardware Keyboard > Modifier Keys).
   - IN ui-design 7 and 8 since zip 760 (Controls on touch, the
     keyboard, a tap beside a box on the iPad).
   (0 a of session 33 - ANDROID'S MENUS IN LINE WITH STEAM'S - DONE in
   728 - 734 as far as the owner asked; its text as it stood:
   archive/CLAUDE.025. Of 0 b's touch-build items below, Library / Download
   book (728) and Books folders into Settings (731) are DONE; the emptied
   library's words on a touch build, Columns' Auto on a phone / TV and
   the submenus' Back on Android (729 routes it - not run there) are
   still to see.)
0 a2. BOOK DETAILS - ITS OWN SESSION (the owner 2026-12-07 19:01 "All that
   including synopsis", 19:02 "We'll do this in a new session"): the
   narrator, genres and synopsis from the EPUB and the .m4b, written by
   Creator, read by lib/, shown on a book page in every reader, sent by
   BookManager for streamed books. EVERYTHING IS IN notes/book-details.md
   (what exists, the four steps, the zips, what to ask) - read it first.
   DECIDED - LAST (the owner 2026-12-08 15:25: "Everything will want the
   full details. May as well just add it once at the end in case any
   other design issues occur"): after iOS and every other design change,
   once, for every reader.
0 b1. THEMES - DONE but PART 3 (an e-ink device found, E-ink light at its
   first start): WAITS FOR THE BOOX (b2). Their item as it stood:
   archive/CLAUDE.024.
0 c. ReaderVega: link 2 + code-only linking (its own repository and
   CLAUDE.md; one repository's zips at a time), then ReaderTVOS when the
   Apple TV is back. NEXT (the owner 2026-12-08 16:05: "can move to vega,
   boox may arrive tomorrow (or day after)") - attach WhisperBooks/
   ReaderVega and read its CLAUDE.md first. When the Boox comes: 0 b1's
   Themes part 3 (and b2). The Android devices' run of ui-design 7's
   column (0 a step 3's note) - with the Boox or after Vega: ASK.

(DONE in session 31 - their text as it stood: archive/CLAUDE.024: 0 a5
STORAGE (669 - 689) and 0 a4 LINK 2 (690 - 698, bookmanagerd 26). Left of
them: tools/test_link.py against BOTH servers (book-server.md 4.21);
Android's own Download to and the TVs' storage rows (ui-design 7). SINCE
ZIP 743: what bookmanagerd's deliveries 28 - 29 mended and uLink's server
still has - book-server.md 4.22 - 4.30; ZIPS 744 - 752 BUILT THEM ALL, AND
THE OWNER HAS BUILT AND TESTED EVERY ONE (2026-12-08 03:32; each zip's
section: notes/book-server-built.md); 27 is DECIDED, NO (03:23).
fpcBookManager's delivery 30 (4.31, 4.32) he pushed as delivered
(b112a72). NOTHING OF THE COMPARISON IS LEFT TO DO but 4.33, the
features bookmanagerd lacks by design.)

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
      one press on the site). (what was found for it - uLinkSite, the model in
      uManager, the ids, where the pairing happens, the UI, the zips: moved
      to archive/CLAUDE.023 in zip 690; built in 638 - 639, seen working.)
   b0. MOVED UP - "0 b0" at the top of this list (2026-12-06).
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
   b2. WAITS FOR HARDWARE - THE BOOX GO COLOR 7 (Gen II) (2026-12-07):
      Themes part 3 (Android's maker "ONYX" - to check on it), the
      highlight's refresh / ghosting, Screen preview's Colour e-ink against
      the real screen. AND (the owner 22:24: "MacIntel can wait - I've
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
- FOR LATER (owner 2026-12-31 16:24): "builder should have the ability to alter the encoding of audio e.g. to
  drop from 128k to 64k". NOW the audio is copied into the book as it is (TEpubWriter.AddAudioFile). To be
  made: TFFmpegAPI has a decoder only, no encoder; which encoders the libraries in redist hold is not looked
  at. Transcribe the original; encode after. The clips' times must stay true: AAC's own delay at the start
  (about 1024 - 2112 samples), several .mp3 parts. Never up (64k to 128k). The same setting in a queue
  file and in BuilderConsole.
- FOR LATER (owner 2026-12-31 16:31): "for the Desktop-class readers it would be nice to have the ability to
  output a MP4 (or similar) AV file at 1080p or 4k allowing the creation of video for e.g. YouTube, this could
  form the start of an ad-campaign by ending each video with a pre-made ad for epubunum (TBD) before the
  credits (which would be in full)". The order: the book, the ad (a file given), the credits. Needs the encoder
  of the note above, and a picture one: H.264 - x264 is GPL, the graphics card's own encoder is not. Pages drawn
  off the screen at the video's size, by the book's clips, not recorded from a window playing. A frame changes
  only when a word does. Books whose words, pictures AND recording are free to publish only.
  16:39, of his channel: "My longest existing video is 2 hours+ but most are clips. Many are short". So long
  uploads are open to him; and A PART OF A BOOK (a chapter, or from one sentence to another) matters as much as
  the whole, upright (1080 x 1920) too, with a short ad and its credits.
- FOR LATER (owner 2026-12-31 16:43): A TIMING EDITOR, "a way to edit the final ePub to alter the timing for certain
  passages". What one book asked of it: a refrain lit that was not read (Johnny Crow's Garden, 2:04, "In Johnny
  Crow's Garden"): NOT READ; a passage's beginning and end set by ear, its words between shared out; one moved
  by a few hundredths. EpubReader has the page, the sound and the clips; TEpubWriter writes the overlays anew.
  The changes kept beside the book too, so that a book built again does not lose them.
- FOR DELPHI, LATER (owner 2026-12-08 23:27): zip 761's two first-open
  speedups are {$ifdef FPC} only - why they would probably help Delphi
  too, and how to try them, in its section (archive/CLAUDE.025).
- EPUBUNUM UNDER DELPHI DOES NOT MULTI-CORE (owner 23:49): zip 762's
  first open on every core is {$ifdef FPC} only - how Delphi could have
  it, in zip 762's section.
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
- Offered, not taken up: the ISBN lookup (Open Library) in the READERS
  (demos/PublicRead asks Open Library since zip 778); a "remove from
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
- whisper.cpp 1.9.6 aborts the process in DTW on a window that advanced
  2 frames (EpubBuilder gone without a message, the queue stuck on that
  book): notes/whisper-bugs.md 1 - upstream's, the owner's to report.

(Zip 767 - the touch bar in the theme's colours (FTouchFaces,
ApplyTouchFaces) - SEEN on the Boox 2026-12-11 10:47: moved to
archive/CLAUDE.026 in zip 768.)

(Zip 768 - the menus framed on e-ink (the theme table's eInk,
TPadMenu.EInkFrames) - SEEN on the Boox 2026-12-11 10:55: moved to
archive/CLAUDE.026 in zip 769.)

(Zip 769 - page turns: a whole line at the foot (TEpubView.WholeLinesBottom):
moved to archive/CLAUDE.026 in zip 770.)

(Zip 770 - the play icon and the status line set only when they change:
moved to archive/CLAUDE.026 in zip 771.)

(Zip 771 - the battery log across the device's sleep: moved to
archive/CLAUDE.026 in zip 772.)

(Zip 772 - Network while reading, the reader's network paused while a
book is read: moved to archive/CLAUDE.026 in zip 773.)

(Zip 773 - uStreamBook compiles again (CopiesKeptCount, CopyKeptTell):
moved to archive/CLAUDE.026 in zip 774.)

(Zip 774 - "device", not "phone", in the reader's words (Android):
moved to archive/CLAUDE.026 in zip 775.)

(Zip 775 - "device" on iOS too (DeviceWord): moved to
archive/CLAUDE.026 in zip 776.)

(Zip 776 - notes/whisper-bugs.md, whisper.cpp's DTW abort written up:
moved to archive/CLAUDE.026 in zip 777.)

(Zip 777 - the playback timer waits for the next clip; the battery log
counts frames: moved to archive/CLAUDE.026 in zip 778.)

(Zip 778 - PublicRead, a new console program: a reading list's LibriVox
recordings, Project Gutenberg texts and Open Library records
(demos/PublicRead; what it asks, the rules, what was checked without
Delphi, what was found): moved to archive/CLAUDE.026 in zip 779 - its
OPEN list (what "the correct versions" are, how a choice is made and
kept, a better registry, fetching the files for Creator) is still open
there.)

(Zip 779 - PublicRead reads the answers' numbers (ValueText: a JSON
number asked ToString - in Delphi TJSONString's Value gave nothing for
one, so every recording was NOT FINISHED with "?" downloads): moved to
archive/CLAUDE.026 in zip 780 - THE LIST'S PLACE (the owner runs it from
notes\, the zip put it in demos/PublicRead) is still not answered.)

(Zip 780 - PublicRead's twelve H2443 hints cleared
(System.Generics.Collections in uPublicRead's uses); a text's "read by 0
recording(s)" reworded: moved to archive/CLAUDE.026 in zip 781 - that
wording is gone again with 781's matches.)

(Zip 781 - PublicRead, the aim is matches (the owner 17:31: "0 = invalid
for match"; a match = a finished recording + the Gutenberg text it names;
Gutenberg's search not asked; a book with no match reported; 52 of 58
matched): moved to archive/CLAUDE.026 in zip 782 - its OFFERED (a
PROBABLE text for a recording that names none) is not answered.)

(Zip 782 - PublicRead lists only the matches (the owner 17:40 on a
project still being recorded: "which is invalid"; the others only
counted - "left out: 1 not finished, 1 with no Gutenberg text"): moved
to archive/CLAUDE.026 in zip 783.)

(Zip 783 - PublicRead --winner, the popularity contest (the owner 17:56:
the text most recordings use wins; only a complete recording - the whole
work or a set with every part - can win; solo, several readers, dramatic,
then downloads; uPublicRead.PublicPickWinner; 52 of 52 with a winner):
moved to archive/CLAUDE.026 in zip 784 - its MINE, NOT SAID (votes count
recordings; every language competes alike; a work's parts = the highest
number named) is not answered.)

(Zip 784 - PublicRead --popular, the winner alone (--winner's choice
kept by itself - NOT what he meant: 785): moved to archive/CLAUDE.026 in
zip 785.)

(Zip 785 - PublicRead --popular is the most downloaded match (the owner
18:18; no vote; a set counts as its least downloaded part; 19 of 52
differ from --winner; Anna Karenina's is the DUTCH recording): moved to
archive/CLAUDE.026 in zip 786 - its ASKED (a language asked for?) is not
answered.)

(Zip 786 - PublicRead --download DIR, the files and EpubBuilder's queue
(the owner 18:18; GetFile, PublicDownload, PublicQueueJson; a folder per
book and whole paths in the queue - changed in 787; A Christmas Carol
fetched whole here; 100 .m4b files, about 26 GB, for the 52): moved to
archive/CLAUDE.026 in zip 787.)

(Zip 787 - PublicRead --download, one folder and no paths in the queue
(the owner 18:30: "don't include the path anywhere ... transferring
everything to the Mac easy"; book, audio and output by file name only):
moved to archive/CLAUDE.026 in zip 788.)

(Zip 788 - EpubBuilder loads a queue that names no paths
(uBuilder.LoadQueue: a bare name = the queue file's folder, a bare model
= the models folder, no model = the window's; NOT COMPILED here): moved
to archive/CLAUDE.026 in zip 789 - its TO SEE (the folder on the Mac)
is still open there.)

(The pointer notes of zips 558 - 766 that stood here - one paragraph a
zip, each saying where its section went - moved to archive/CLAUDE.026 in
zip 790: archive/INDEX.md has every zip's file.)

(Zip 789 - the queue's output is output/<the book's name> (the owner
18:38; PublicRead writes "output/<name>", uBuilder.QueueFilePath takes
any relative name; uBuilder NOT COMPILED): moved to archive/CLAUDE.026
in zip 790.)

(Zip 790 - the handover of PublicRead's session ("PublicRead - where it
stands", "Next" 0 p; the pointer notes of zips 558 - 766 out to
archive/CLAUDE.026): moved to archive/CLAUDE.027 in zip 791. PUSHED by
the owner as 097a921 (2026-12-13 18:44, 0.0.790) - CHECKED 18:45: every
file of zips 778 - 790 as delivered (the .dproj the IDE's), both
checkers 0 problems; the push also has notes/TheLittleRead.json / .md
(the list a second time - WHICH COPY GOES is his to say) and a newer
notes/whisper-bugs.md (whisper-dev zip 30's patch).)

(Zip 791 - PublicRead fetches several files at once (the owner 19:23:
"getting the m4bs is super slow"; PublicFetchFiles, --parallel N, 4) -
BUILT AND RUN BY THE OWNER 19:48: "Fetching 180 file(s) into e:\gut, 4
at once - the .m4b files are 24155 MB", 4 - 13 MB/s a file: moved to
archive/CLAUDE.027 in zip 792.)

(Zip 793 - notes/supporter-packs.md, how EpubUnum pays its way (written
in ReaderWebOS's session; the supporter status, the public library's
cost on R2 / Workers; NOTHING BUILT): moved to archive/CLAUDE.027 in zip
794.)

(Zip 794 - PublicRead's handover refreshed, the upload to R2 is next
(the owner 2026-12-14 10:35; the first block of "PublicRead - where it
stands"): moved to archive/CLAUDE.027 in zip 795.)

(Zip 795 - Winnie-the-Pooh waits for January (the owner 10:43: "Winnie
the Pooh will be re-done in two weeks"; 49 titles in 51 jobs go up now):
moved to archive/CLAUDE.027 in zip 796.)

(Zip 796 - tools/r2_upload.py, the books into the public library on R2
(rclone, slug names, library.json last; the owner's commands in it): moved
to archive/CLAUDE.027 in zip 797.)

(Zip 797 - r2_upload.py counts a title's parts among the texts
(the-forsyte-saga-1.epub with only 2559 built): moved to archive/CLAUDE.027
in zip 798.)

(Zip 798 - notes: R2's costs, cap and cache (notes/Web-libraries.md
"Costs, a cap and caching"); the upload so far - token and rclone set up
11:22, A Christmas Carol and library.json up 11:31 / 11:37, the full run
waiting for the last books with $env:RCLONE_BWLIMIT="8M": moved to
archive/CLAUDE.027 in zip 799.)

(Zip 799 - notes: the kill switch's real wording, DISABLE DOMAIN on
public.libunum.com's "..." (not Remove domain), and the Worker it does not
stop: moved to archive/CLAUDE.027 in zip 800.)

(Zip 800 - the Worker is the library's only way in, the cap
(public.libunum.com/* FAIL CLOSED; library.json and the books served
beside /slice); the upload done (52 books listed 12:37): moved to
archive/CLAUDE.027 in zip 801. NOT YET DEPLOYED when 801 was written - the
owner was deploying it 12:58.)

(Zip 801 - the pad menu makes a long list's rows as they come into view
(VIRTUAL_ROWS 40): Contents of War and Peace closed the reader on the
Shield (ANR): moved to archive/CLAUDE.027 in zip 802. Its test on the
Shield is still owed.)

(Zip 802 - notes/sentence-ends.md, written in ReaderWebOS's session: "to
I.F. to American" split at "I.F."; the change owed: moved to
archive/CLAUDE.027 in zip 803.)

(Zip 803 - a full stop before a lower-case word ends no sentence:
EpubEndsSentence(AWord, ANext), "I.F. to" one sentence; a curly quote
before "Mr." passed over: moved to archive/CLAUDE.027 in zip 804. TO SEE
on Android and the desktop.)

(Zip 804 - notes/broken-lines.md as first written in ReaderWebOS's
session: EpubBuilder to join a "line-broken" book's <br/>s: moved to
archive/CLAUDE.027 in zip 805, which found the plan's cause wrong.)

(Zip 806 - www.epubunum.com/privacy.html, the privacy policy: moved to
archive/CLAUDE.027 in zip 807. ITS CLAIMS A PROGRAM MUST KEEP TRUE: no
analytics or adverts; a log leaves a device only when its owner sends
it; the link site and the leaderboard keep no address or name.)

(Zip 817 - an audiobook streamed as a book's sound is (AudioOpenPart:
this device's copy, else OpenLater + FindBookSound; the contents' colours,
the cover never made of a file's name): moved to archive/CLAUDE.027 in zip
821. TO SEE there still: the real cover and title, the sound, a jump.)

(Zip 818 - audiobooks written up (notes/ui-audio-only.md 8 - 10; zips 807
- 816 out to the archive): moved to archive/CLAUDE.027 in zip 821.)

(Zip 819 - a book left for the library stops asking its server (the copy,
the player, the background's server reads): moved to archive/CLAUDE.027 in
zip 823.)

(Zip 820 - Forget everything (uForget), a debug option: moved to
archive/CLAUDE.027 in zip 823.)

(Zip 821 - a library paired from the reader by the code the library shows
(Link-protocol 6a; uReaderPair), the libraries' list always, the link site
a row of it, Forget it, two of one name: moved to archive/CLAUDE.027 in
zip 823. SEEN since, with 822: "pairing is good now".)

(Zip 822 - the pairing code's six digits across, the arrows entering
them (uReaderPair's cells; uMain's code box): moved to archive/CLAUDE.028
in zip 827. SEEN: "pairing is good now".)

(Zip 823 - a streamed book's blocks kept for every opening
(uStreamBlocks), the background's preparation waiting for the sound: moved
to archive/CLAUDE.028 in zip 827. SEEN in 0.0.824's logs: 4 blocks asked
where 8 were, none beside the sound.)

(Zip 824 - a BookManager that asks to pair named by its nick
(LinkAskerShown): moved to archive/CLAUDE.028 in zip 827.)

(Zip 825 - the notes only, zips 823 and 824 seen (the Shield's and the
Presto's logs joined - notes/picopanel.md): moved to archive/CLAUDE.028 in
zip 827.)

## Zip 826 (on top of zip 825): the background stopped as the library comes; the copy's speed in the log

NO PACKAGE REBUILD. No .dproj. Files: demos/EpubReader/src/uMain.pas,
uStreamBook.pas, notes/picopanel.md, CLAUDE.md, demos/common/uVersion.pas.
- THE OWNER 2026-12-20 15:18: "Picopanel notes/handoff-epubunum.md then
  fix". The handoff (cb7429a): its 16 grown (a run of 14:38, 823 seen
  from the panel) and a new 17, PicoPanel's word on what was left open -
  both in notes/picopanel.md. Nothing in them asks a change of the reader;
  "fix" taken as the two small things of the Shield's log of 15:03.
- ShowLibrary's first lines: StreamBackgroundStop(True), a server's book
  under way dropped, Hold(PREP_QUIET_MS) - when the library is not
  showing yet. PrepQuiet (DrawLibrary's end) as before.
- TDownState.FirstDone / FirstMs: DownloadBytes' "(N MB/s)" is of the
  bytes since the first ones, over the time since; the first line of a
  fetch has no speed.
- SEEN HERE: both tools (project_check: only FastMM5). FPC 3.2.2:
  DownloadBytes' and NewDownState's own text with stand-ins - the Shield's
  case and a download from nothing (6 checks). ShowLibrary's lines: read
  only. NOT COMPILED BY DELPHI.
- TO SEE: the Shield's log, a book left for the library while its copy
  comes: no "prep: preparing" of a server's book after "library:
  showing"; "cache: ... N of M MB" with no speed first, a true one after.
- NOT BUILT, THE OWNER'S TO SAY ("Next" 0 t): the index kept on the
  device - PicoPanel says (b); the sound asked for when the book's package
  is known.

## Zip 827 (on top of zip 826): "Select library" is "Library" in every menu of the reader

NO PACKAGE REBUILD. No .dproj. Files: tools/gen_reader_menu.py,
tools/gen_reader_input.py, demos/EpubReader/src/uReaderMenu.pas,
uReaderInput.pas, uMain.pas, notes/reader-menu.md, notes/reader-menu.json,
notes/ui-design-3.md, notes/ui-design-4.md, notes/Web-libraries.md,
demos/EpubReader/README.md, CLAUDE.md, archive/CLAUDE.028 (new),
archive/INDEX.md, demos/common/uVersion.pas.
- THE OWNER 2026-12-21 09:16: "On All Readers menus change the text for
  "Select library" to "Library"". WORDS ONLY: no row moved, no action
  changed, no key changed.
- The tables: gen_reader_menu.py's LINK "Library" (MENU_REVISION 36) and
  gen_reader_input.py's Controls row "Library" (the page's text only - no
  LAYOUT_REVISION, the script's own rule; the .vdf files come out as they
  were and are not in the zip). The three menu files and uReaderInput.pas
  are the scripts' output, not edited by hand.
- uMain.pas, the words the tables do not carry: the box's title; the
  empty library's and Books folders' row; "the menu's Library" / "File >
  Library..." in the empty library's sentences; the library bar's
  "Library..."; File's "&Library..." (no other L in File); three log
  lines ("library: the Library box (which one) - <name> shown").
  COMMENTS AND NAMES KEEP "Select library" (miSelectLibraryClick,
  btnLibSelect, ShowLibrarySelect ...): the same row, and so do the notes
  and zip sections before this one.
- TWO ROWS OF ONE WORD: the page's menu has had "Library" (LIBRARY - from
  a page to the library) since 585, on a phone. LINK is in the library's
  menu only and LIBRARY in the page's only, so no menu shows both - said
  to the owner.
- THE OTHER READERS (ReaderTVOS, ReaderVega, the webOS reader) are other
  repositories: OWED there, from reader-menu.json's revision 36
  (ui-design 9's table).
- CLAUDE.md: zips 822 - 825 out to a new archive/CLAUDE.028 (.027 is
  61 KB); 826 stays, not reported seen yet.
- SEEN HERE: gen_reader_menu.py --check unchanged x3; gen_reader_input.py
  run against G3DGames/TSteamAPI's writer - first with nothing changed
  (the unit came out byte for byte: the writer is the one it was made
  with), then with the row; both tools (project_check: only FastMM5).
  NOT COMPILED BY DELPHI.
- TO SEE: any reader - the library's menu's row and its box's title say
  Library; an empty Downloaded; a desktop's File menu and library bar;
  Settings > Controls.

## THE REWIND (2026-12-24) - zips 828 - 849 are withdrawn; READ THIS BEFORE ANY OF THEIR NUMBERS IS MET

- THE OWNER 2026-12-24 14:53: "This is all very wrong, we need to rewind
  the repo to the push before SQLite was added". WHAT WAS WRONG HE DID NOT
  SAY - ask before anything of it is proposed again. The push before:
  9646358 "Pairing good" = zip 827. The four pushes after it (90f24f0
  "Prep for SQLite" = 835, fdc9b67 = 844, acd575e = 845, bad2b0f = 849)
  are the withdrawn line.
- WITHDRAWN, NOT TO BE BUILT AGAIN UNASKED: the library in a database -
  notes/libraries.md, uLibrary (833), uSqlite and uLibraryDb (834),
  SQLite on Android and Windows (836, 837, 843), uLibraryMirror (838 -
  840, 844 - 849), test/fpc/testlibrarydb.pas, tools/postbuild.bat.
- THE OWNER'S CHOICE (asked, three ways offered): rewind, then the four
  zips of that time that were not the database's, again and without it:
  828, 829, 835, 842 - as ZIPS 850 - 853, each on the one before.
- NUMBERS 828 - 849 ARE USED UP: their zips are on the owner's disk, with
  other files in them. Numbering goes on from 850; a "zip 828" in a note
  written before the rewind is that time's zip, and its section below
  says which new one carries it.
- NOT BROUGHT BACK - small things that were not the database's but came
  inside its zips. Said to the owner; his to ask for: 840's "(last heard N
  s ago, last answered N s ago)" on "is no longer on the network" and
  844's proof asked again 2 s after a server answers (uReaderStreams);
  845's DropOldStreams (a downloaded book whose server has it no more
  forgets that address); 847's hints (uLink's FileClose and RenameFile,
  uMain's FDownloadTargets - all three are 827's and will be hinted again
  on a whole build).
- THE DEVICES that ran 838 - 849 have EpubReader-library.db (and -wal,
  -shm) beside the settings: nothing reads them now, and Forget
  everything does not delete them (838's lines in uForget went with the
  rest). EpubReader.json was the library all the time: its list and
  places are whole (its keys did not change between 827 and 849).
- HOW 850 - 853 WERE MADE, here: a tree at 9646358; from the pushes'
  diffs the hunks of each zip alone (uMain's 827 -> 835 diff is 32 hunks:
  8 are 828's, 8 are 829's, 6 are 835's, 10 are 833's and left out), put
  on by git apply; then uMain compared with 90f24f0's - what differs is
  833's hunks and nothing else. EVERY LINE OF THEM WAS COMPILED BY DELPHI
  AND RUN in the builds to 849 - but never without the database's lines
  around them: THIS TEXT IS NOT COMPILED BY DELPHI.

## Zip 850 (on top of 9646358, zip 827 - the repository rewound): zip 828 again - a pairing ended at the library is forgotten; the reader's id in the log

NO PACKAGE REBUILD. No .dproj. Files: demos/common/uLink.pas,
demos/EpubReader/src/uStreamBook.pas, uReaderStreams.pas, uReaderPair.pas,
uMain.pas, notes/picopanel.md, notes/picopanel-early.md (new),
notes/Link-protocol.md, notes/ui-design-3.md, README.md, CLAUDE.md,
demos/common/uVersion.pas. ZIP 828's text, as it was (its number in the
code's comments and the notes stays 828):
- THE OWNER 2026-12-21 15:45: "read ... handoff-epubunum.md for changes";
  15:53 "yes" to building what the reply offered. PicoPanel's 1c36c9b: 17
  added to (build 97: a sound at a book's speed), 18 (a pairing ended at
  the panel - asked: never ask again with the old token) and 19 (two
  pairings of one reader - asked: one id for good?), all in
  notes/picopanel.md with the answers.
- ONLY A PROOF FORGETS A PAIRING: a 401 "not paired" alone does not (the
  same 401 answers a wrong proof). uStreamBook: a list refused as "not
  paired" (StreamNotPaired) drops the session and marks the server
  (TStreamServer.Doubted). uReaderStreams.Proved: a mark taken
  (StreamPairDoubted) proves it again. ProofAnswered: refused with
  LINK_WHY_NO_PAIRING (/info "paired":false) - OnPairingGone, never asked
  again with the old token (until now every PROOF_RETRY_MS, for good).
  uLink: LINK_WHY_NO_PAIRING moved to the interface, nothing else.
- uMain.StreamPairingGone: PairTokensForget (uReaderPair, new - the
  tokens only; its name and address stay), FReaderLink.SetTokens,
  FPairEnded (this run): LinkManagerState "not paired - it ended our
  pairing"; StreamUnpaired pairs it by no ticket by itself. Not kept
  between runs (no PicoPanel takes tickets; a Delphi BookManager in an
  account would be paired again by its ticket at the next start).
- THE READER'S ID IN THE LOG (19): LoadSettings "link: this reader's id
  <id> (kept in the settings)"; EnsureLinkId "... made now - no settings
  had one".
- notes/picopanel.md passed 60 KB: its sections 0 - 11 split out to
  notes/picopanel-early.md (the table stays). NOTES/LINK-PROTOCOL.MD WAS
  60.6 KB BEFORE THIS ZIP (61.3 now): OWED a split by subject.
- SEEN HERE: both tools (project_check: only FastMM5). FPC 3.2.2 on the
  real text of StreamNotPaired, StreamPairDoubted, TReaderStreams.Proved
  and ProofAnswered, TfrmMain.StreamPairingGone, LinkManagerState and
  StreamUnpaired with stand-ins (39 checks: a doubt proves again; no
  pairing forgets the tokens, its and the site's, keeps the others', the
  row, no ticket by itself; a wrong proof and an old answer forget
  nothing); uReaderPair's old tests pass. NOT COMPILED BY DELPHI: the
  listing thread's lines, uLink's moved const, LoadSettings' and
  EnsureLinkId's log lines.
- TO SEE: a panel's "End it" on a reader that is running: "gave no list -
  not paired; its pairing to be proved again", "refused a call as not
  paired - its pairing proved again", "holds no pairing with this reader
  now", "pair: Presto (...) ended our pairing"; its row in Private library
  "not paired - it ended our pairing" and its code pairs it again. The
  same at a start (no list line first). The log's first lines: "link:
  this reader's id ...".

## Zip 851 (on top of zip 850): zip 829 again - the same books on two servers, read from the one that is on, on desktops too

NO PACKAGE REBUILD. No .dproj. Files: demos/EpubReader/src/uMain.pas,
notes/picopanel.md, notes/picopanel-early.md, CLAUDE.md,
demos/common/uVersion.pas. ZIP 829's text, as it was (THE REWIND above
says how it was put back; RehomeBooks here is 829's own - the database's
CopyFor of zip 844 is not in it):
- THE OWNER 2026-12-22 12:07: "If two servers have identical books then
  one seems to take precedence (probably the first seen) ... I have two
  picopanels with the same collection of harry potter books. If one is on
  then they are visible but turning that one off and the other on shows
  them as unavailable even though they are on the connected picopanel".
- READ IN THE CODE: one library entry a book (BookKey), holding one
  server's address. RehomeBooks moves it to a copy that can be read now -
  ON TOUCHBUILD ONLY (RefreshBooks, OpenRecent); a desktop's Consider
  finds the entry by identity and leaves a streamed one alone. So a
  desktop kept the book on the panel switched off. The phone's way looks
  right (a panel lost -> OnListChanged -> RefreshBooks -> RehomeBooks).
- BUILT: RehomeBooks on desktops (RefreshBooks' desktop branch), a
  server's copies and streamed entries only; OpenRecent looks for another
  server for a streamed book whose server is away on every platform (a
  phone's missing file still TouchBuild's); StreamTwinOf a reachable
  server's copy first. The log: "library: <file> read from <panel> while
  <panel> is away (<address>)". Both on: it stays where it is.
- SEEN HERE: pasdoc_check 0, project_check only FastMM5; FPC 3.2.2 on the
  real text of RehomeBooks and StreamTwinOf with stand-ins, a desktop and
  a phone (24 checks: A off -> B with its place; A back -> stays on B; B
  off -> A; both off -> stays; the open book stays; a desktop's own file
  keeps its rules, a phone's missing file goes to a server as before).
  NOT COMPILED BY DELPHI.
- NOT KNOWN: which device the owner saw it on. If it was the Shield the
  phone's way should have moved it already - its log, from switching one
  panel off, is wanted.
- TO SEE: a desktop, the two panels: one on - the books; that one off, the
  other on - the same books readable, their places kept, the log line.

## Zip 852 (on top of zip 851): zip 835 again - a TV remote's Back in the library asks to exit

NO PACKAGE REBUILD. No .dproj. Files: demos/EpubReader/src/uMain.pas,
demos/EpubReader/README.md, notes/ui-design-1.md, ui-design-2.md,
ui-design-4.md, CLAUDE.md, demos/common/uVersion.pas. ZIP 835's text, as
it was - SEEN on the Shield and the Fire TV in the builds that followed
it (the notes still say "0.0.835": that build's number). With 850 and 851
on, uMain differs from the push of 835 (90f24f0) by zip 833's ten hunks
(uLibrary) and nothing else - compared here:
- THE OWNER 2026-12-22 16:02: "With Android can you make the Back button
  in the remote Exit the App asking for Y/N confirmation first - this is a
  common pattern on Android"; "This should only happen from the Library's
  main menu". READ AS: the library with no menu over it (the app's top
  level), an empty library's box too. With the library's MENU open Back
  closes the menu, as before - said to the owner, his to correct.
- AskExit, MODE_EXIT_ASK: "Exit EpubReader?" Yes / No, No selected; Back,
  a tap beside, No: the library again (an empty one's box). Yes:
  ExitReader, as the menu's Exit. FTV only: a phone's Back as before, a
  pad's B does nothing in the library as before.
- The owner's 2026-11-27 trouble (Back held left the app): a held key is
  one press (TvKeyIgnored), and Back never says Yes.
- The Remote page's Back row: "Library; exit".
- SEEN HERE: pasdoc_check 0, project_check only FastMM5. Nothing of it
  compiled or run.
- TO SEE, the Shield: Back in a book - the library; Back there - the
  question; Back - gone; Back, Up, OK - out. Back held - the question, no
  more.

## Zip 853 (on top of zip 852): zip 842 again - a server that cannot be reached is gone, whatever its announcements say

NO PACKAGE REBUILD. No .dproj. Files: demos/common/uLink.pas,
notes/Link-protocol.md, CLAUDE.md, demos/common/uVersion.pas. uLink AS IT
WAS IN THE PUSHES OF 844 AND 845 (fdc9b67), whole - 827's, 828's lines and
842's; nothing of the database was ever in it. With it TLinkPeer.Answered
(840's field: when the address asked last answered), which Reached's
lines use; nothing else reads it now - the log's "(last heard N s ago,
last answered N s ago)" was uReaderStreams' in 840 and is NOT back (THE
REWIND above), so "is no longer on the network" says no times. ZIP 842's
text, as it was - SEEN then on the Fire TV, Windows and the Shield (the
owner's test below is of 2026-12-22):
- THE OWNER 17:38: Presto pulled, waited for, ResTouch pulled, waited for;
  both back; again the other way round. "is no longer on the network":
    Fire TV  last answered 50, 52, 47, 52 s ago - last heard 12, 11, 13, 13
    Shield   last answered 13, 12, 13, 12 s ago - last heard 12, 11, 12, 12
  So the Fire TV went on getting announcements for 34 - 41 s after the
  last answer. As zip 438's iPad did (13 - 40 s late). What holds them on
  the Fire TV is not known.
- TLinkFinder.Reached, called by the watcher (a paired server's address is
  always watched): not reached WATCH_SILENT (3) times running = out of the
  list at once, its announcements not believed until it answers. Reckoned:
  9 - 15 s on both TVs, by how many others are switched off (1.5 s each
  round for one that does not answer).
- NOT COUNTED: a refused port, an HTTP error, connected and no answer in
  time (a busy panel).
- THE PRICE: a server switched on again is believed when it ANSWERS, not
  when it announces: up to 2 - 5 s later than the Shield had it.
- BookManager's finder watches nothing: unchanged. The iOS reader ignores
  announcements already.
- NOT COMPILED BY DELPHI. Heard, Reached and Peers run in FPC, uLink's own
  text (the queue taken out): 9 checks passed.
- TO SEE: the same test on the Fire TV: "last answered 9 - 15 s ago". A
  book read or streamed from a PicoPanel: not taken as gone meanwhile.

## Zip 854 (on top of zip 853): panels and libraries are two things - link 3

NO PACKAGE REBUILD. No .dproj. Files: notes/Link-libraries.md (new),
notes/Link-protocol.md, notes/picopanel.md, notes/ui-design-3.md,
demos/common/uLink.pas, demos/EpubReader/src/uStreamBook.pas,
uReaderStreams.pas, uMain.pas, demos/common/uVersion.pas, CLAUDE.md. GOES WITH
PicoPanel's 117 and fpcBookManager's 82: this reader sends nothing to a server
below link 3 ("needs updating").
- THE OWNER 2026-12-24: 14:45 "If you switch the SD Cards in the PicoPanels
  the Panels need re-pairing, this is obviously wrong"; 15:20 "a PicoPanel has
  an ID and a Nickname ... A Library ... is given an ID ... Cards can now
  freely be swapped between PicoPanels"; 15:36 no id for no card, copies not
  worried about, the same books in two panels are two libraries; 15:56 "All
  readers and panels will be rebuilt according to these specs"; 16:00 "put
  these in notes in the next zip / Build based on these specs"; 16:01 "Readers
  will be using SQLite soon, ATM they are JSON"; 16:02 "Delphi BookManager will
  be deprecated". THE SPEC IS notes/Link-libraries.md.
- WHAT A BOOKS FOLDER OF A SERVER IS NOW: a SOURCE, bookmanager://LIBRARY@SERVER/
  (StreamSourceId, StreamLibraryId, StreamServerId). uStreamBook's Servers has a
  record a server (its connection, no books) and one a source (its books).
- uReaderStreams.Look: a proved server is asked for /libraries (every 20 s, and
  at once when its "changes" is another: TLinkPeer.Changes), and only a source
  whose revision is not ours for /books. OnAdopt for each source; OnLibraries.
- uMain.StreamLibraries: a server says a library is not in it, and the library
  can be read in another - its entries are renamed to that source
  (StreamBookMoved: places kept) and the folder dropped. The last folder of a
  library stays, faint. Not while a book of it is open. StreamAdopt goes by the
  library's id; FStreamSeen holds library ids now.
- 409 "library not here": that source away, the server asked again. Nothing
  taken off by it.
- A cached copy is the library's, wherever its card is (CopyFileOf).
- FOLDERS OF BEFORE (bookmanager://SERVER/) are kept while a book is known by
  them alone, and nothing is read from them; RehomeBooks moves such a book to
  the first copy that is there, its place kept; the folder then goes.
- uLink: LINK_LIBRARIES_VERSION 3, TLinkClient.NeedLink, Library_, Libraries;
  LinkLibrarySliceProof. LINK_VERSION STAYS 2: the reader's own link panel and
  EpubBuilder's server are as they were (EpubBuilder's turn is to come).
  BookManager and EpubBuilder compile against it unchanged, by reading.
- LEFT AS IT IS: the reader's offers code (/taken, TakeOffers) - no server
  makes any now; it goes when BookManager does.
- SEEN HERE: pasdoc_check 0, project_check only FastMM5. FPC 3.2.2 on the real
  text of the functions above with stand-ins, 44 checks: two cards crossed (the
  books go with them, places kept, no folder left over), one out, a copy in both
  panels, a panel off, moved, not proved, the open book, taken off by hand,
  folders of before. NOT COMPILED BY DELPHI: the threads, the JSON lines,
  uReaderStreams.
- TO SEE: the two panels paired (once more: they have new ids); the cards
  swapped - within some 20 s "library: ... is in <panel> now", "N book(s) moved
  with their library, their places kept", no pairing asked. A sound playing at
  the swap stops. Private library's rows: "paired - N books", "paired - no
  library (no card)".
- OWED: Link-protocol.md's split (828's word; it grew by 9 lines); EpubBuilder;
  webOS, Vega, tvOS.

## Zip 855 (on top of zip 854): the libraries' panel opened by itself, and said "getting its books" for ever

NO PACKAGE REBUILD. No .dproj. Files: demos/EpubReader/src/uMain.pas,
notes/Link-libraries.md, demos/common/uVersion.pas, CLAUDE.md.
- THE OWNER 2026-12-24 16:57: "Reader issues - keeps trying to read book list
  from Presto", with the logs of the reader (854, Windows) and both panels (117).
- IN THE LOG: the lists CAME (16:43:41 9 books, 16:51:10 8 books). After 16:49:02,
  the ResTouch back and its pairing proved, the library was never drawn again
  though both panels answered; the same after 16:48:07 until something over the
  library was closed (16:48:26 "library: showing").
- READ IN THE CODE: StreamProved calls LinkRefresh, which opened the link panel
  whenever FMenuMode was still MODE_LINK - it stays that after the panel closes,
  and FReaderLink is there for the form's life. So once the panel had been used, a
  panel coming back opened it over the library, unlogged, its row "paired -
  getting its books" as at the proof's moment; nothing refreshed it when the list
  came, and the library is not drawn under a menu. OLDER THAN 854 in the code; two
  panels restarting made it plain.
- BUILT: LinkRefresh only while the panel shows and its link runs. StreamListChanged
  refreshes the panel's rows.
- FOUND ON THE WAY (not in the log): Forget it left the libraries of that server in
  FStreamSeen as "taken off by hand": paired again they were not listed. LinkForget
  takes them out; a pairing by the panel's code brings them back whether the link's
  own server runs or not. A server whose books are taken off says so in its row.
- bookpanel takes the Delphi BookManager's place (the owner 16:30):
  notes/Link-libraries.md 10.
- SEEN HERE: pasdoc_check 0, project_check only FastMM5; FPC on the real text of
  854's functions and LinkManagerState, 46 checks. NOT COMPILED BY DELPHI.
- TO SEE: the panel used once and closed, a PicoPanel restarted: nothing opens,
  the books faint and then readable. Then the two cards swapped.
- SEEN IN THE LOGS, NOT TOUCHED: the ResTouch's new card said "card can't be
  written" for 4 s before its library file was made at the second try (16:51:06);
  a sound's index from the Presto took 9.6 s to open and 18 s to be heard.

## Zip 856 (on top of zip 855): a streamed sound whose server goes away is stopped, its place kept, and Play carries on from another copy

NO PACKAGE REBUILD. No .dproj. Files: demos/EpubReader/src/uMain.pas,
notes/Link-libraries.md, demos/common/uVersion.pas, CLAUDE.md.
- THE OWNER 2026-12-24 17:27: switched the Presto off while a book played from it,
  on purpose; "It was possible it would continue from the other copy but no - and
  that's fair enough". 17:29: "OK + I'll pull power mid-stream again".
- IN THE LOG (855): the Presto last answered before 17:20:02, "no longer on the
  network" 17:20:09, nothing at all about the sound; at the close, 17:20:28, "1
  streamed sound(s) still waiting for the network".
- WHY, from the code (TFFMpegAPI's lib/FFmpeg.Player.pas, FFmpeg.Media.pas,
  FFmpeg.AudioOut.pas read): no time limit is set on FFmpeg's reads, so one from a
  server without power never comes back; the output's Clock never passes what was
  written, so the place stands still, no error, not Ended. AND THE OTHER WAY: a
  connection CLOSED (a card pulled, a panel started again) makes av_read_frame
  fail, which is taken for the end of the file - an audiobook went on to its next
  file or was "played to its end", its place lost. Not seen, read in the code.
- BUILT (uMain, every platform): SoundDry - the place stands still 3 s while
  playing: "waiting for X" in the status line; stopped when its server is known to
  be gone (StreamReachable of its source), or after 20 s. SoundCutShort - Ended
  more than 5 s before the file's end is not the end; ending at the same place
  again is believed. SoundGone - stopped, the player let go of, the place saved,
  "X has gone - press Play to carry on". ReadElsewhere (Play) - the open book
  cannot be read where it was: another copy by BookKey, RehomeBooks' rules, opened
  as from the library. A sound being opened whose server goes: no longer waited
  for 180 s.
- NEVER BY ITSELF, never while playing: the owner's rule, Link-libraries.md 8.
- NOT DONE: Learn to read's single words (a word that never comes says nothing).
  The thread stuck in FFmpeg's read stays until the program ends (as before): a
  read timeout is TFFMpegAPI's to add (avformat_open_input is given no options).
- FOUND ON THE WAY, not touched: a streamed sound is OPENED TWICE -
  TFFmpegAudioPlayer.Open opens the address, reads its index and closes it, then
  the feeding thread opens it again. Each start in the log: ~6.5 s "its address
  open", then ~6.5 s more until it is heard.
- SEEN HERE: FPC on the real text of the new functions, 30 checks; pasdoc_check 0,
  project_check only FastMM5. NOT COMPILED BY DELPHI.
- TO SEE: power off while playing, then Play with the other panel on; a card pulled
  while an audiobook plays: its place kept.

## Zip 857 (on top of zip 856): "has gone" is said in a box, with Carry on

NO PACKAGE REBUILD. No .dproj. Files: demos/EpubReader/src/uMain.pas,
notes/Link-libraries.md, demos/common/uVersion.pas, CLAUDE.md.
- THE OWNER 2026-12-24 17:40: "wait for what message?" On a desktop 856 said it
  only in lblStatus: the END of a long line, right of the tool bar's buttons.
- BUILT: SoundGoneBox (MODE_SOUND_GONE = 30), every platform: what happened, "Your
  place in the book is kept", Carry on (= Play) and Close. Carry on, or Play, with
  the server still away and no other copy: the box again, saying that.
- SoundFailed still says its words in the status line alone on a desktop.
- SEEN HERE: the FPC checks of 856 again, 31; pasdoc_check 0, project_check only
  FastMM5. NOT COMPILED BY DELPHI.
- TO SEE: 856's list.

## Zip 858 (on top of zip 857): a streamed sound run dry was never noticed on Windows

NO PACKAGE REBUILD. No .dproj. Files: demos/EpubReader/src/uMain.pas,
notes/Link-libraries.md, demos/common/uVersion.pas, CLAUDE.md.
- THE OWNER 2026-12-24 17:42, a picture: "Says it's playing (it's not - pulled
  plug)". No "waiting for". No log came with it, nor which build it was.
- WHY, from TFFMpegAPI's lib/FFmpeg.AudioOut.pas: in an underrun WASAPI's buffer is
  kept full of silence, ReportPlayed is given what was written LESS that padding,
  and Clock runs on from each report: up to 0.1 s forward and back for ever. 856's
  SoundDry took more than 0.001 s for moving, so its count began again each time.
  856's notes said "the place stands still": WRONG on Windows. Its checks had a
  still place.
- BUILT: SOUND_DRY_MOVE_S = 0.5.
- SEEN HERE: FPC, 35 checks, a clock that jitters among them (they fail with
  0.001); pasdoc_check 0, project_check only FastMM5. NOT COMPILED BY DELPHI.
- TO SEE: 856's list.

## Zip 859 (on top of zip 858): a copy kept was never found again - the sound broken every 26 s

NO PACKAGE REBUILD. No .dproj. Files: demos/EpubReader/src/uStreamBook.pas, uMain.pas,
demos/common/uVersion.pas, CLAUDE.md. EVERY DELPHI READER, 854 to 858.
- THE OWNER 2026-12-29 18:49, the Shield's log (858, a book of the Pi5's): "There is a regular
  gap of well under a second that is noticable".
- IN THE LOG: 181 times in 78 minutes, 25.6 to 26.0 s apart - the copy kept (294 MB, 14.8 s),
  "read from this device now", then "streaming ... from Pi5" again, heard 0.45 to 0.71 s
  late, 10 s, and another copy fetched. Some 56 GB.
- WHY: 854's CopyFileOf names a copy without the server; FindCopy still hashed the whole
  address. Written under one name, looked for under another: StreamHasCopy,
  StreamCachedCopy and StreamDropCopy never found one of a server's books. So also: no
  kept book read with its server away, and each fetched whole again when played.
- BUILT: FindCopy takes CopyFileOf's name. StreamCopyWasKept looks for the copy before it
  touches the sound: not found, the sound goes on from the server and the log says so; a
  sound streamed again after a copy begins no other.
- ONE GAP REMAINS, some 0.5 s, 25 s after a book's first Play: the change to the copy (772's).
- 854 to 858's copies are under the right name: found by this one. Those of before 854 are
  not: they go as the least used.
- SEEN HERE: FPC on the real text of SplitSource, CopyFileOf and FindCopy, before and
  after; pasdoc_check, project_check. NOT COMPILED BY DELPHI.
- TO SEE: the log says "playing ... from this device's copy of the book" once, and no second
  "keeping a copy".

## Zip 860 (on top of zip 859): the change to the kept copy made where it is not heard

NO PACKAGE REBUILD. No .dproj. Files: demos/EpubReader/src/uMain.pas,
notes/ui-audio-only.md, demos/common/uVersion.pas, CLAUDE.md.
- THE OWNER 2026-12-29 18:57: "Any way to stop first gap?"; of 859, 19:01: "One noticable
  gap after ~25s for new book" (859 RAN: no other).
- 772 changed the streamed sound to the copy the moment it was in, so that the network
  may pause (a phone, a Deck). Now the sound heard is left alone (FCopyWaits) and opened from
  the copy at the first of: Play after a pause, a jump, Learn to read; a new chapter -
  a book's: when the last words of a document are said, in the silence before the next
  (the next clip from its start); an audiobook's: at the chapter's mark; its server
  gone, or the player failing (CopyTakesOver): the copy goes on, no "has gone" box.
- An audiobook of many files: the next file is opened at its end as ever; nothing to change.
- So the network stays on until then, the first time a book is played. A book that is ONE
  document (A Christmas Carol) changes at a pause or a jump only.
- SEEN HERE: pasdoc_check, project_check.
- RAN (his Shield's log, 19:05; "No gap"): a new book's copy in after 20 s, the sound left alone.
- TO SEE: the log's "its sound changes to the copy at ...",
  then "a new chapter - from this device's copy"; how the chapter's start sounds; the server
  stopped while it streams: a short gap, and on.

## Zip 861 (on top of zip 860): This book > Technical details...

NO PACKAGE REBUILD. No .dproj. Files: tools/gen_reader_menu.py, demos/EpubReader/src/uMain.pas,
uReaderMenu.pas (generated), notes/reader-menu.md, reader-menu.json (generated),
notes/ui-design-3.md, ui-design-4.md, demos/common/uVersion.pas, CLAUDE.md.
- THE OWNER 2026-12-29 20:28: his words and the page are in notes/ui-design-3.md 5. Menu
  revision 37: DETAILS, This book's last row - so in an unavailable book's menu too (the
  table lets a row be in a menu or in its submenu, not both).
- uMain: FindDetailPlaces (every listed copy with the book's key, and the entry's; what can be
  read now first), DetailSize, ShowDetails (MODE_DETAILS), ShowDetailPlaces.
- A server's state is asked of its library's folder: StreamReachable of a BOOK counts a copy
  kept here, and would have said "available" of a server that is off.
- LIMITS: a copy is known by the book's identity (BookKey) - another edition of the same title is
  another book. The Public library's copy only when its list came, or the book was seen in it.
  A folder chosen in Android's picker: no size.
- SEEN HERE: FPC on the real text of the four functions with stand-ins (six places, one server
  off, a cached copy, an audiobook of many files); gen_reader_menu.py --check, pasdoc_check 0,
  project_check. NOT COMPILED BY DELPHI.
- TO SEE: the page on the Shield; Back from it and from Locations.

## Zip 862 (on top of zip 861): Technical details - a long value pushed the rows' words out

NO PACKAGE REBUILD. No .dproj. Files: demos/EpubReader/src/uPadMenu.pas, uMain.pas,
demos/common/uVersion.pas, CLAUDE.md.
- THE OWNER 2026-12-29 20:56, the Shield's picture (861) of an unavailable book: the values
  alone, "ate - BookManager 48f525ba-883e-..." cut at its left. 861 RAN otherwise.
- TPadMenu.Show: the value column was as wide as its widest value, the box or not. Now it
  leaves the rows' texts their room, never under half the row; a longer value ends in "...".
- DetailServer: a server not heard since the start by the name kept of it (FLinkNames), else
  "server 48f525ba".
- NOT COMPILED BY DELPHI. TO SEE: that page; the other menus as before.

## Zip 863 (on top of zip 862): This book > Book details...

NO PACKAGE REBUILD. No .dproj. Files: tools/gen_reader_menu.py, demos/EpubReader/src/uMain.pas,
uReaderFiles.pas, uReaderMenu.pas (generated), demos/common/uAudioBook.pas, uVersion.pas,
notes/reader-menu.md, reader-menu.json (generated), notes/ui-design-3.md, book-details.md,
CLAUDE.md.
- THE OWNER 2026-12-29 20:56: his words and the page are in notes/ui-design-3.md 5. Menu
  revision 38: BOOK_DETAILS, above DETAILS.
- uReaderFiles: ReadBookDetails (an EPUB: its package read again, PackageDetails - EPUB 2 and 3's
  ways of saying narrator, series, date, ISBN; an audiobook: its tags), PlainParagraphs,
  TextPages. uAudioBook: About (ldes, else desc, else the comment).
- uMain: ReadInfo (the first place FindDetailPlaces says can be read; a thread), ShowInfo
  (MODE_INFO), ShowInfoText (MODE_INFO_TEXT).
- LIMITS: an .mp3 book has no synopsis (its comment frames are not read); one of many .mp3 files
  read by an address has no Length. Nothing is kept: an unavailable book shows title, author,
  year and genre only.
- SEEN HERE: FPC on the real text of uReaderFiles' six functions and on uAudioBook: a package
  of each kind, a real EPUB, an .m4b, the paging. gen_reader_menu.py --check, pasdoc_check 0,
  project_check. uMain's part NOT RUN; NOT COMPILED BY DELPHI.
- TO SEE: the log's "book details: ... read in N ms"; Back from the page and from Synopsis; a
  real book's synopsis.

## Zip 864 (on top of zip 863): 863 did not compile

NO PACKAGE REBUILD. No .dproj. Files: demos/EpubReader/src/uReaderSettings.pas, uReaderFiles.pas,
demos/common/uVersion.pas, CLAUDE.md.
- THE OWNER'S BUILD 2026-12-29 21:11: E2003 Undeclared identifier 'TBookDetails' at uMain's form,
  every other error after it. uMain uses uReaderFiles in its IMPLEMENTATION only.
- TBookDetails is uReaderSettings' now, beside TRecentBook. A TYPE OF A FIELD OF uMain's FORM MUST COME
  FROM A UNIT OF uMain's INTERFACE USES (no check here sees it).
- IT BUILT, and RAN (the Shield, 21:23): a synopsis read and shown, too long for its box (zip 865).

## Zip 865 (on top of zip 864): a long text's pages fit the box

NO PACKAGE REBUILD. No .dproj. Files: demos/EpubReader/src/uPadMenu.pas, uMain.pas, uReaderFiles.pas,
uLicences.pas, demos/common/uVersion.pas, notes/ui-design-3.md, CLAUDE.md.
- THE OWNER 2026-12-29 21:24, the Shield's picture: a synopsis' page ran out of the box at the foot,
  Next page and Back with it. Pages were cut at 700 letters, whatever the text's size.
- TPadMenu.FitText cuts a text by the box's own measure (Show's sums: KEEP THE TWO THE SAME).
  uMain: FitPages, ShowTextPage - the synopsis and About's licences. LicencePages and TextPages gone.
- SEEN HERE: FPC on FitText's real text with a stand-in for the text's layout: nothing lost, every
  page fits. pasdoc_check 0, project_check. NOT COMPILED BY DELPHI.
- IT BUILT, and RAN (the Shield, 21:30): four pages, each whole in its box. TO SEE: a licence; a phone's.

## Zip 866 (on top of zip 865): the foot of a long text's pages stands still

NO PACKAGE REBUILD. No .dproj. Files: demos/EpubReader/src/uPadMenu.pas, demos/common/uVersion.pas,
notes/ui-design-3.md, CLAUDE.md.
- THE OWNER 2026-12-29 21:30, four pictures: "The footer keeps changine height + position - make
  them all same layout as 1st". The box was of one height, the text's room as tall as each text.
- TPadMenu.Show: with NextHeightShare a text's room takes what the box has left.
- NOT COMPILED BY DELPHI. TO SEE: the four pages of the same synopsis.

## Zip 867 (on top of zip 866): BuilderConsole, EpubBuilder without a window

NO PACKAGE REBUILD. .dproj: EpubBuilder (two units added), BuilderConsole (new); EpubUnum.groupproj.
STEAM REBUILD: EpubBuilder. Files: demos/BuilderConsole/ (new), demos/EpubBuilder/ (.dpr, .dproj,
uBuilder, uCalibration; new uBuildThread, uBuildBase), demos/common/uVersion.pas, tools/redist.sh,
tools/gen_projects.py, README.md, CLAUDE.md.
- THE OWNER 2026-12-31 09:16: "I'd just need builder as a headless linux"; 09:18: "The WhisperConsole
  benchmark is flawed"; "the point of a headless builder would be to create our epubs". An hour or
  two on a rented card.
- THE SPLIT: the build (TBuildThread and its helpers) from uBuilder into uBuildThread, the reference
  texts, devices, FFmpeg and queue names into uBuildBase, moved as they were: compared line by line,
  only headers and uses clauses differ. NO WINDOW CODE IN THOSE TWO.
- uConsoleBuild: several copies share a queue by a folder <output>.building (CreateDir is the lock; a
  beat each 15 s, stale after 180 s, renamed aside by the one that takes it). At the queue's end a copy
  waits for books others hold; one given back without a book is counted as failed, not tried again.
- setsid, NOT nohup: uQuitSignal installs its own SIGHUP handler over nohup's.
- No guard of the backends (a mark left by a crash), as EpubBuilder has: copies start together.
- SEEN HERE: BuilderConsole whole with FPC trunk, RUN on Linux on the processor with whisper.cpp 1.9.6,
  FFmpeg 8 and a test model: a queue, four copies at once, a killed one, a stopped one (exit 2), going
  on from the part, books with their overlays. The test model hears nothing: the books' words came
  from saved transcripts.
- NOT COMPILED BY DELPHI, neither program; no graphics card here; the signal itself (Stop was
  called instead), the benchmarks and their power line NOT RUN. TO SEE: EpubBuilder builds and builds a book as before.

## Zip 868 (on top of zip 867): BuilderConsole packed for Linux on Windows

NO PACKAGE REBUILD. No .dproj. Files: tools/builder_pack.py (new), demos/BuilderConsole/README.md,
notes/Building-distributions.md, demos/common/uVersion.pas, CLAUDE.md.
- THE OWNER 2026-12-31 09:50, of 867's "tools/redist.sh deploy Linux64 ...": "That's not going to work
  on a Windows build box". A DELIVERY'S COMMANDS ARE FOR HIS WINDOWS PC unless they say otherwise;
  redist.sh is for Linux and the Mac.
- builder_pack.py: one .tar.gz of the Linux64 program, redistributable_bin/Linux64 without ROCm (the
  parts as steam_stage.py reads them), the licences, media/. It sets the executable bits Windows has
  not, makes sftp's copies links again, and prints the lines for the other machine.
- THE CUDA PART NEEDS NVIDIA'S DRIVER 580 (redist's read-me).
- SEEN HERE: run on Linux on a stand-in repository (parts.txt with Windows line ends, a missing
  library, no CUDA, no media); unpacked, the program's --check ran from it. NOT RUN ON WINDOWS.

## Zip 869 (on top of zip 868): BuilderConsole's benchmark takes a model, no number

NO PACKAGE REBUILD. No .dproj. Files: demos/BuilderConsole/BuilderConsole.dpr, src/uConsoleBuild.pas,
README.md, demos/common/uVersion.pas, CLAUDE.md.
- THE OWNER 2026-12-31 10:32: "Pride & Predjudice is a Text Long... the numbers are pointless, should
  only specify model to use". --benchmark MODEL (base, large-v3-turbo, any ggml-*.bin of the models'
  folder), always the long text; one line "Score - MODEL on DEVICE: ...". A model that is not there: those
  that are, listed.
- 867 BUILT AND RAN on his IdeaPad (Ubuntu 26.04, 10:14 - 10:26): both backends, the scores, the power.
  Short text, base: Vulkan1 57.5 s, CUDA0 83.2 s, 30 W of 85 on both; 98.4 / 98.2 % of the words. Vulkan0
  there is the Intel graphics. 4 GB hold ONE copy with turbo (1.6 of 3.6 GB free once loaded).
- SEEN HERE: FPC; no such model, no text, a run without words (no score, exit 1). The score line itself
  NOT RUN (no model that hears here). NOT COMPILED BY DELPHI.

## Zip 870 (on top of zip 868 or 869): BuilderConsole has no benchmark

NO PACKAGE REBUILD. No .dproj. Files: demos/BuilderConsole/ (.dpr, src/uConsoleBuild.pas, README.md),
tools/builder_pack.py, tools/redist.sh, README.md, demos/common/uVersion.pas, CLAUDE.md. GitHub had 868.
- THE OWNER 2026-12-31 10:33: "should be able to try other models on big GPU e.g. medium.en"; 10:42: "This
  is benchmarking A Christmas Carol..."; 10:47: "Get rid of benchmark". EpubBuilder's own stay.
- A test is a book of the queue: --model NAME (any of the folder), --out DIR for each. The BUILT line has
  the model, the device and the card's power now (median, highest, limit), as the benchmark had.
- builder_pack.py packs no media/ and prints the line for turbo only.
- SEEN HERE: FPC; medium.en and large-v2 test models, their alignment heads found (large-v3 NOT); a build that transcribed to
  its end, its BUILT line. The power NOT SEEN here (no card). NOT COMPILED BY DELPHI.

## Zip 871 (on top of zip 868, 869 or 870): several parts of one book at once

NO PACKAGE REBUILD. No .dproj. STEAM REBUILD: EpubBuilder (uBuildThread). Files: 870's, and
demos/EpubBuilder/src/uBuildThread.pas.
- THE OWNER 2026-12-31 12:31, on a rented L40S: "at least ATM we'll only ever want to build one after
  another". SEVERAL COPIES ARE NOT HOW HE BUILDS: speed is one book's. "next" at 12:56.
- MEASURED BY HIM (869, L40S, large-v3-turbo): Alice, 2:58:53 of audio, alone: CUDA 88.0x, Vulkan 64.9x, 99.0 %
  of the words both. Four copies 131x, with NVIDIA's MPS 164x, six 180 - 207x (328 of 350 W, 8 vCPUs busy).
- TBuildThread.PartsAtOnce (1: as before, the old loop untouched); BuilderConsole --parts N. EpubBuilder does
  not set it yet. TranscribeAtOnce: a TPartWorker thread per part, each its own TWhisperModel (TWhisper runs
  one at a time per model); loaded while the first works, while free memory >= 1.5 x what the first took.
  Parts joined in order as they come; the partial file holds the parts up to the first gap, as before.
- SEEN HERE: FPC, on the processor, with a model of random weights (it hears the same nonsense each time):
  1, 3 and 6 at once wrote the same overlays, byte for byte. Stopped, gone on, a part that fails, a book
  without a language, a file cut short.
- NOT COMPILED BY DELPHI. NOT RUN ON A GRAPHICS CARD: the gain, the memory check, ggml's backends with several
  models in one program. TO SEE: Alice with --parts 1, 3, 6 on his laptop, both devices.

## Zip 872 (on top of zip 871): Project Gutenberg's notices are not the book; an .mp3 book's tags in a few KB

NO PACKAGE REBUILD. No .dproj. STEAM REBUILD: EpubBuilder and EpubReader. Files: demos/EpubBuilder/src/uBuildThread.pas,
demos/EpubReader/src/uStreamBook.pas and uMain.pas, demos/common/uAudioBook.pas and uVersion.pas, CLAUDE.md. GitHub had 871.
- THE OWNER 2026-12-31 15:12 (picture books, on the Roku): "The first one I tried (random) had the first text
  being a URL to visit..."; 15:31, with the book (Johnny Crow's Garden): "This is the one that spoke out about
  URLs to download".
- THE CAUSE: the LibriVox opening says "... are in the public domain ... gutenberg.org/etext/10469"; the book's
  file has "[eBook #10469]" before the book and the licence after it, and the aligner matched them: the first
  clip was the eBook number, at 0:26.6, and five words of the licence had 0:04.9.
- OwnWords (uBuildThread): the words between "*** START OF THE PROJECT GUTENBERG EBOOK ... ***" and "*** END OF"
  only are matched; the log says how many were left out. A book without those lines: as before.
- SEEN HERE (FPC, base.en, real books): 10469, 18155, 17254 begin and end with the book's own words, 10557 as before.
- BOOKS BUILT BEFORE KEEP IT: they must be built again.
- THE OWNER 15:22: "Fetching from ResTouch is excritiationgly slow"; 15:23: "I thing it was the mp3s"; logs of
  both. THE CAUSE: 74 books new to the Shield, read in 7:15. Eight of them .mp3 books of 312 files: 3:53 - each
  file 512 KB or 1 MB asked for (a picture in every file's tag) for its name, number and length. One .m4b: 49 s,
  76 blocks = 38 MB, its chapter names lie among the sound. The panel sends 1.2 MB/s, as it always did. Only the
  FIRST time: the facts are kept.
- uAudioBook: a tag over 16 KB is walked, its picture passed over (WantedFrames); the first frame looked for in 8 KB,
  then in 256. AudioFew tells the stream (StreamFewBytes): what is in no block kept is asked for by 16 KB.
- SEEN HERE (FPC, the reads counted): the same facts, old and new, of .mp3 books with ID3 2.3, 2.4, without a Xing
  header, the picture first, no picture, damaged ones: 9017 KB became 256 KB for 8 files with an 865 KB
  picture. An .m4b with 60 names spread: 31.8 MB became 2.5 MB, the names the same.
- NOT COMPILED BY DELPHI, uStreamBook and uMain not by FPC either. TO SEE: how long the .mp3 books take on the
  Shield. Two calls a file remain, about 0.15 s each by his log.

## Zip 873 (on top of zip 872): words after a pause; verse in its own spans; a large picture scrolled past

PACKAGE REBUILD: EpubUnum (lib/Epub.Writer.pas) and EpubUnumFMX (fmx/Epub.FMX.View.pas). No .dproj. STEAM REBUILD:
EpubBuilder and EpubReader. Files: those two, demos/EpubBuilder/src/uBuildThread.pas, demos/common/uVersion.pas, CLAUDE.md.
- 872 BUILT AND RAN: his logs of 16:18 (49 picture books again, from their saved transcripts, notices left out).
- THE OWNER 2026-12-31 16:43: "You picked one of the bad ones...", "We also need a way to edit the final ePub to alter
  the timing for certain passages etc (e.g. JC's Garden)". The editor is NOT here (below, FOR LATER).
- WORDS LIT EARLY: a word after a pause had the end of the word before it and the pause ("In" at 1:07.1, said at
  1:08.0). WhisperTrimWordSilence takes quiet off a word's edges only, and this one's edge is not quiet. TrimWords
  (uBuildThread; the package TWhisper is left as it is): sound of 0.25 s at most, quiet of 0.15 s or more, the
  rest: it begins after the quiet. MEASURED against wav2vec2's forced alignment, a model that knows nothing of
  Whisper: of 239 words moved in five books 2 were within 0.15 s before, 214 after.
- A saved transcript is brought up to date from its audio, once ("word_edges": "after pauses").
- "Internal error: tagging ... changed its words (6294, was 5425)" - The Golden Goose Book: its style sheet has
  ".poem span { display: block }" for a verse's lines, so each word's span was a line. Such a document's spans say
  "display:inline" themselves. Built here.
- THE OWNER 17:03: "Bedtime stories has large images. When scrolling over an image on shield the text can be
  off-screen while it slowly scrolls past the image". The scroll was a fifth of the way EACH TICK, so it took as
  long as twenty frames do, and each frame made the picture smaller anew from its file's size. Now by the clock
  (over in about 0.3 s, whatever a frame takes), and the picture is kept in the size it is drawn (ScaledPicture).
- SEEN HERE: the builder's half (FPC, six real books). NOT SEEN: Epub.FMX.View is compiled by nothing here.

## Zip 874 (on top of zip 873): front and back matter nobody read is not lit

NO PACKAGE REBUILD. No .dproj. STEAM REBUILD: EpubBuilder. Files: demos/EpubBuilder/src/uBuildThread.pas,
demos/EpubBuilder/README.md, demos/BuilderConsole/README.md, demos/common/uVersion.pas, CLAUDE.md. GitHub had 873.
- 873 BUILT AND RAN, Windows and Linux64: 50 picture books built, The Golden Goose Book among them. It needs the
  package EpubUnum built for Linux64 AS WELL (Dcp\Linux64): with the Windows one only, BuilderConsole says 873
  and still fails on that book (his log, 2027-01-01 21:58).
- THE FAULT (his logs, 2027-01-01 and 02): The Golden Goose Book at 0:36, 44 words of the title page timed while the
  reader gives LibriVox's address; Night Watch with large-v3-turbo at 14:39:39, 123 and 28 words of the page about
  the author during the closing credits (large-v3 left them out).
- THE CAUSE: the aligner (TWhisper) gives words not heard the time between their neighbours when they could have
  been read in it. It does not look at what WAS heard there.
- UnreadEdges (uBuildThread; the package is left as it is): in the first and last 1000 words, a stretch of 8 words or
  more not heard, where other words were heard that sound nothing like it, is not spoken. Words only dropped
  (nothing heard in their place) stay timed. ONLY THE EDGES: in the middle, another translation or edition read
  aloud would lose its light.
- SEEN HERE (FPC, his transcripts, Gutenberg's texts): 44 words out of 15661, none out of 11757, 11, 46, 271, 45. The
  Night Watch kind on a made-up ending only. uBuildThread itself: NOT COMPILED BY DELPHI, nor whole by FPC.
- BOOKS BUILT BEFORE KEEP IT: built again from the saved transcript, in a second.
- MEASURED BY HIM, 2027-01-01, RTX 5090 laptop (175 W), Ubuntu 26.04, 873: 48 picture books, 34:00 of audio in 16:11
  (126x), --parts 6, turbo, Vulkan. Night Watch, 14:41:29: turbo --parts 6 5:06 on CUDA and on Vulkan, --parts 8
  5:06; large-v3 --parts 4 14:03 on CUDA, 17:28 on Vulkan (Windows, one part, 2026-11: 39:20 and 29:16).
- OFFERED, not answered: --parts for EpubBuilder's window too.

Last number used: 874
