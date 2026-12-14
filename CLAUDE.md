# CLAUDE.md - working rules for this repository

Read README.md first, then this file. Keep both up to date with every
change. The rules follow Epubunum's CLAUDE.md (same owner, same
conventions) as ReaderVega's and fpcBookManager's do; where this file is
silent, that one applies.

## What this is

ReaderWebOS: epubunum's reader for LG TVs (webOS) - a packaged WEB APP
(`app/`; the reader's sources in `src/`), streaming only, written from
Epubunum's notes/Link-protocol.md with ReaderVega's behaviour as the
model (its plain TypeScript - Zip, Inflate, Xml, Epub, Book, Settings,
Log - is what the reader is being made from; Epubunum's
notes/OtherPlatforms.md 5: Zip, Inflate, Xml, Slice and Epub's
archive and package are here since zip 07; all of Epub and Book since
zip 09, Sound since zip 11 - Settings and the menus' rows are still
to come). It speaks LINK 2 from
its first line (Link-protocol 12: "A reader written now writes section
12's calls, not the token's"). Its servers: fpcBookManager's
bookmanagerd and the Delphi BookManager; later the Public library.
Samsung's TVs (Tizen) are meant to take the same code with another
packaging (OtherPlatforms 4 - 5) - nothing of that here yet.

Started 2026-12-12 (the owner, 16:32: "I want to create a streaming
reader for LG SmartTVs ... it will also be fed by the sever at
fpcBookManager. I have a LG TV and think I have a dev account but have
never written a webapp for it").

## Rules

- THE SCREENS ARE THE OTHER READERS': Epubunum's notes/ui-design-*.md
  and notes/reader-menu.md ARE READ BEFORE A SCREEN OR A MENU IS MADE -
  where a row is, what it is called, what Back does. What a TV cannot
  have is left out, nothing is put elsewhere (zip 04 put "Private
  library" beside Menu; the owner looked for it in the menu, three
  starts running).
- NEVER commit or push, and never offer to. The owner applies the zips,
  packages, installs on his TV and pushes.
- Zips: ReaderWebOS-NN-topic.zip, only the files changed since the one
  before, paths from the repository's root, each saying what it goes on
  top of. A number is never reused. No unzip commands with a delivery.
  A zip's summary BEGINS with "NO PACKAGE CHANGE" or with what changed
  in package.json (then: `npm install`). What is built is never in a
  zip (`app/js/reader.js`, its map, `build/`, `node_modules/`): he
  builds. A command he knows is not repeated; a new or changed one is
  given in full.
- VERSIONS 0.0.N: every zip sets VERSION_BUILD in `app/js/version.js`
  (the probe's) AND "version" in `app/appinfo.json` (LG wants three
  numbers, no leading zeros; the reader's own version is built from it)
  to its own number, and "Last number used" at the end of this file.
  Major / minor only when the owner says.
- "NEXT" AFTER A ZIP MEANS IT RAN AND WAS RIGHT; what is wrong he says.
  Each zip says ONCE, in its summary, what is not known until the TV
  has run it.
- THE LOG FIRST: never a cause before the TV's log is read (README:
  "Getting the log off the TV"); its first line has the version that
  ran. A command given to the owner is given in full, every time -
  never "the command from earlier".
- THE OWNER'S EAR IS A FINDING, THE CLOCK IS NOT ITS JUDGE: what he
  hears or sees is written as he says it and is not explained away by
  what the test was doing (zips 01 - 03 put his "keeps cutting out"
  down to the test's seeks; it was the TV playing every speed but 1
  silent - the clock ran, so the log said "real").
- NOTHING ABOUT webOS FROM MEMORY: LG's own pages, named in
  notes/webOS.md with the day they were read; a third party's word is
  marked so; what only the TV can say is TO PROBE until a log says it.
  A fact learnt goes into notes/webOS.md in the same zip.
- THE OLDEST TV DECIDES THE JAVASCRIPT: CHROMIUM 68 (webOS TV 5.x,
  2020) and later - the owner, 22:08: "that base sounds good". THE
  READER is TypeScript in `src/`, bundled by esbuild into ONE classic
  script, `app/js/reader.js`, target chrome68 (tools/build.js); never a
  module script (notes/webOS.md 1). esbuild writes the language down,
  not what the engine lacks: nothing in `src/` or `app/css/reader.css`
  that Chromium 68 has not (notes/webOS.md 1 names them; tools/check.js
  looks for each - what is met is added to its list). No framework, no
  package that goes into the bundle, without the owner. THE PROBE
  (`app/probe.html`, `app/js/*.js`, `app/css/probe.css`) stays plain
  ES5 scripts. CHECKED BEFORE A DELIVERY: `npm run check` says "all
  right", and the page has run in Chrome (below).
- ONE media element (notes/webOS.md 5) - src/Sound.ts's, for the
  reader's life. SEEN (0.0.16 - 0.0.17, notes/webOS.md 9n, 9p): THE TV PAUSES ONE
  MEDIA ELEMENT WHEN ANOTHER STARTS - a second one stops the book. SO
  Keep the screen on's video (src/ScreenOn.ts, zip 19) plays ONLY
  while the book is paused for it, and is let go before it plays on. ONE SESSION PER SERVER (zip 11, Link-protocol 12b): a
  server that has proved is NOT asked to prove again while it answers
  (each proof is a new session, the server keeps a caller's newest
  four, and a playing book's /slice address holds one) - src/Servers.ts's
  check. A /slice ADDRESS IS NEVER LOGGED (it holds a proof).
- A KEY'S DOING CHANGED IN Library.ts OR Page.ts IS CHANGED IN
  MenuBox.ts's openControls (Settings > Controls) AND IN THE README IN
  THE SAME ZIP. Every screen works by the
  5-way keys AND by the pointer; a held key is one press where a press
  acts (OK, Back). The choice stands where the next press is wanted
  (the first book once there are books; OK once a code's six digits
  are typed; the address kept, OK chosen): the owner counts presses.
- ASCII-only sources; a comment on every declaration.
- SECRETS: a pairing's token is never logged, never shown, never in an
  address but link 1's - and link 1 is not spoken here. A /slice
  address's proof is cut from what is logged.
- WHAT A SERVER SAYS IS CHECKED BEFORE IT IS USED: lengths of a ZIP are
  never added before they are checked; a proof is compared before
  anything else goes to that address; a name of the other end is one
  line before it is shown. A BOOK IS THE SERVER'S WORD TOO (zip 07):
  its directory must lie within it, a file of its package is refused
  over 16 MiB before it is asked for and is never inflated past that
  (src/Zip.ts, Epub.ts, Inflate.ts's `most`), what it says of itself
  is cut to 300 characters and made one line before it is kept or
  shown - and what the storage gives back is checked the same.
- THE READER SENDS ITS LOG TO THE OWNER'S COMPUTER BY ITSELF
  (src/LogSend.ts: the address typed once, asked at each start) - for
  the making of it. OUT, or behind a setting, before any store.
- A change to what the reader sends is a change to the link: Epubunum's
  notes/Link-protocol.md first (its repository, its zips - ONE
  REPOSITORY'S ZIPS AT A TIME; what is owed to another repository's
  notes is listed here until its zip is made).
- No absolute paths, user names, machine names or addresses of the
  owner's network in tracked files.

## What the workspace can do (and did for zips 01 - 05, 07 - 14)

- `npm run check` (tools/check.js): the compiler, the build, the built
  script as ES2018, the probe's seven as ES5 (acorn), nothing newer
  than Chromium 68 in `src/` or the reader's CSS, ASCII, the versions.
- THE PAGE RUNS IN CHROME THERE: `app/index.html` as a file in headless
  Chrome (Playwright, a kept profile so what is kept stays between
  runs), against a bookmanagerd built in the workspace (fpcBookManager's
  CLAUDE.md says how: apt's fp-compiler-3.2.2 and fp-units-rtl / -base
  / -fcl / -net-3.2.2; `fpc -Fu../common bookmanagerd.lpr`; a book
  folder with an EPUB whose audio is STORED, made with ffmpeg and
  Python's zipfile). The pairing code is read from the server's own
  state as the command line reads it (/admin/status with the settings
  file's local token, from 127.0.0.1). Chrome as it is refuses to read
  the server's answers (no CORS there yet): `--disable-web-security`.
  No TV there to tell the network: `index.html?bm=127.0.0.1`, or a
  stand-in for the TV's service bridge (window.PalmServiceBridge)
  giving 127.0.0.9 - every 127.0.0.x answers there, so a look finds
  the server at once. A pairing forgotten by the server: its settings
  file's "paired" emptied while it is stopped. A server away: killed
  and started again. ZIP 07'S WAY: `apt-get update` first (the
  packages are not found without); the server built with `-FE` / `-FU`
  into a folder outside the clone; TWO SERVERS at once, each with its
  own `--config FILE` (set before the first start: `--add-folder`,
  `--nick`, `--port 47841` for the second), the page loaded once with
  `?bm=127.0.0.1:47821` and once with `?bm=127.0.0.1:47841` (both are
  kept from then on); the code is "pairing"."code" in the JSON of GET
  /admin/status with the header `X-Link-Token: <the settings file's
  localToken>`; test EPUBs by Python's zipfile (a package of 700 KB:
  9000 manifest items; "not whole": the first 2.5 MB of a book with a
  600 s sound; a lying size: the directory's field patched). A SLOW
  SERVER: XMLHttpRequest's `send` put off by an init script IN THE
  PAGE (200 ms for "/book?", 1.5 s for "/books") - Playwright's own
  page.route with a sleep holds the Python that sends the keys, and
  the keys then come late. ZIP 08'S: covers drawn by Pillow (1200 x
  1800 JPEG and PNG, stored and deflated; one 4000 x 6000, one wide,
  an SVG, a JPEG's first bytes with nonsense after); THE TV'S STATE
  AFTER 0.0.7 by an init script that takes the four "cover..." numbers
  out of each kept book and calls indexedDB.deleteDatabase('reader')
  BEFORE the reader's script runs (from the running page it is held up
  by the open database); a TV without a database: `indexedDB` made a
  getter that throws. Background servers do not outlive a reply: start
  them again. ZIP 09'S: a READ-ALONG test book by Python (a title page
  without a voice; chapters whose every word is a span with an id, a
  SMIL clip for each; a br, an em, an entity, an h3, an aside footnote;
  a nav; one chapter of 700 paragraphs); A HELD KEY is keydown events
  dispatched in the page with `repeat: true` (Playwright's
  keyboard.down sends one); THE POINTER LEFT OVER A COVER chooses that
  cover when the library shows again - move it away before judging
  which cover is chosen. ZIP 11'S: Chrome with
  `--autoplay-policy=no-user-gesture-required` (headless Chrome plays:
  its clock runs); a SPOKEN test book - 300 s of ffmpeg's sine as
  audio/a.m4a STORED, a clip of 0.3 s for each word one after the other
  through the chapters; THE TV'S STEPPED CLOCK by an init script that
  gives HTMLMediaElement.prototype.currentTime a getter flooring to 0.2
  s (the true time kept aside to judge the lit word by); a player's
  error: an "error" event dispatched on the element. NOT THERE: a
  sound too large for Chrome to have whole (a server killed under a
  2 MB sound is not heard: it plays on from memory). ZIPS 12 - 14'S: a
  file GROWING on the server (written longer every 6 s by the test)
  for a book being copied; a contents list of 41 entries (a book of 40
  two-paragraph chapters); A MEDIA KEY or a held OK: keydown events
  dispatched on `document` with the keyCode (19, 415, 179; 13 with
  `repeat: true` every 80 ms, then a keyup); TWO MINUTES LATER without
  waiting: an init script that wraps Date.now with an offset the test
  moves on (Bedtime's 2 minutes; the log's stamps move with it); what
  the test reads back: `.pagemode`, `.lit`, `.w.unit`, the element
  `audio,video` (its `paused`, `currentTime`), localStorage's
  "readerBedMarks".
- THE TEST SCRIPTS ARE A SESSION'S OWN (never in the repository, gone
  with the session): a small Python driver over Playwright (start
  Chrome with a kept profile so pairings, details and covers stay; the
  page's `Reader.log()` read back; keys pressed; screenshots LOOKED AT
  - a wrong class name and a row out of its window were both found by
  the eye, not by a number), the books' maker, one script a question.
  A new session writes them again from this section; half an hour.
- PACKAGING: `npm i @webos-tools/cli`, then `npm run pack` with its
  .bin on the PATH.
- A stand-in Creator (a few lines of Python answering /info with
  "app":"EpubBuilder" on 47822) for what a look must not list; a sound
  whose index is at its end: `ffmpeg -i in.m4a -c copy -movflags
  -faststart out.m4a` (the ffmpeg there writes it first by itself).
- THE WEB IS REACHED FROM THERE: curl and the headless Chrome (with
  `--ignore-certificate-errors`) reach public.libunum.com - the Public
  library's row runs to its end there; Playwright's page.route can
  answer an address with a 404 to see what the probe makes of it. A
  book "still being copied": the first 2.5 MB of a test book under
  another name. LG's forum is read by WebFetch.
- THE TEST SCRIPTS ARE NOT IN THE REPOSITORY (Playwright, Python; a
  session writes its own from the lines above): what each zip saw is
  in its "SEEN HERE" - enough to write them again. The repository is
  cloned read-only there (`git fetch` works; a push is refused, and is
  never tried): what the owner pushed is compared with the zip's tree
  by `git archive origin/main`.
- NOT there: a TV, its engine, its player (CHROME PLAYS EVERY SPEED
  WITH SOUND - the TV does not), its remote, its Luna bus, Chromium 68.

## Where it stands (2026-12-13 23:50, zip 20 - A HANDOVER; zip 15's brought up to date)

THE READER READS BOOKS ALOUD ON THE TV, AND KEEPS THE SCREEN ON WHILE
IT DOES. In one day (zips 07 - 14) it went from a list of file names
to: a grid of covers, a book opened on its page at its kept place, read
aloud with the word lit, its menu (Contents, Text size, Highlighting,
Reading mode), Bedtime with Recall. THE EVENING (zips 15 - 20) WAS THE
SCREEN SAVER: three tries failed (a moving frame, the sound through a
<video>, a silent video beside the book - the TV plays one media
element at a time, 9l - 9p), the test came out (18), and KEEP THE
SCREEN ON (19) WORKED: every 28 minutes without a key, a second of
video with the book paused - three refreshes in 84 minutes, no screen
saver (9r). Zip 20 tunes it (On by default, the pause at a sentence's
end, a temporary test row) and asks the TV's settings - NOT RUN (9s).
He asked for this handover at 23:45 ("May as well do handover as
well"), with zip 20.

WHAT THE APP IS, by its files (src/, one bundle by `npm run build`):
- main.ts - the start. Servers.ts - the BookManagers kept, found, each
  proved ONCE and then asked whether it is there (one session a
  server), its books every 20 s. Link.ts, Sha256.ts, Http.ts - link 2.
  Store.ts, Tv.ts, Log.ts, LogSend.ts.
- Books.ts - each listed book's package read once by /book calls and
  kept (localStorage "readerBooks"); a book not whole waits. Shelf.ts -
  one entry a book across servers. Covers.ts - each cover read, made
  small, kept (IndexedDB). Epub.ts, Zip.ts, Inflate.ts, Xml.ts,
  Slice.ts - ReaderVega's, an EPUB read by ranges.
- Library.ts - the grid, the title line, the first loading's box.
  LinkPanel.ts, PadBox.ts, Box.ts - pairing. Ui.ts - layers, keys, the
  pointer. MenuBox.ts - EVERY MENU (the library's, a book's, the
  page's and its submenus, Settings, Controls).
- Book.ts - an open book (ReaderVega's, nearly whole): chapters, clips,
  the place, the sound's steering. Sound.ts - the ONE media element,
  its time reckoned between the TV's 0.2 s steps. Page.ts - the page:
  the text drawn, the lit word, the keys, the text size, what is lit,
  Bedtime. Bedtime.ts - its bookmarks. ScreenOn.ts - Keep the screen
  on (zip 19). (Awake.ts, the screen saver test of zips 14 - 17: OUT
  in zip 18.)
WHAT IS KEPT ON THE TV (all forgotten by the probe's "Forget
everything kept"): localStorage "reader" (the id, the servers, the
log's computer), "readerBooks", "readerPlaces", "readerOpened",
"readerTextSize", "readerHighlight", "readerBedMarks",
"readerKeepScreen" (zip 19) ("readerAwakeTest" is left on a TV that ran 0.0.14 - 0.0.17: unread,
the probe still forgets it); IndexedDB "reader" / "covers".

WHAT THE TV HAS SAID OF THE READER, shortest (each in notes/webOS.md):
67 books' details in 7.2 s the first time, none after (9e); covers
kept by IndexedDB, 4 - 5 s to fill the grid at a start (9f, "Later");
a chapter read and drawn in 1 - 3.7 s by its words (9g); the sound's
first 1 - 1.6 s from the Pi 5, 8.1 s from the Pi Zero (a 1.1 GB .m4b);
"the sync seems good - possibly not as good as others (but it is a new
book I'm less used to)"; 7 h 55 min unbroken, one session (9h, 9j); a
headset's Pause / Play are KEYS 19 / 415 (9j); THE SCREEN SAVER COMES
30 MINUTES TO THE SECOND AFTER THE LAST KEY over a playing page, no
setting, LG gives an app no call (9j) - the sound goes on under it
(9l); THE VOLUME'S KEYS NEVER REACH THE PAGE (9l); A SECOND MEDIA
ELEMENT STOPS THE OTHER - the newest takes the player (9n, 9p); A 1 s
FULL-SCREEN VIDEO RESETS THE SAVER'S COUNT, the book back 0.1 s after
it, no index read again (9r); the TV is a 2023 43QNED756RA on webOS TV
9.2.2 (2024's), not an OLED - an OLED's timeout is "a few minutes"
(9q).

WHAT HE IS IN THE MIDDLE OF, AND WHAT WAITS FOR HIS WORD:
- KEEP THE SCREEN ON IS DONE (9w, 9x; 0.0.25 to 12:35, 2026-12-14:
  "the hidden screen saving pause works well"): hidden, 80 ms, the
  test row OUT (zip 26). ZIP 26 TO RUN: the one sentence rule - "to
  I.F. to American" one sentence (Left / Right, the sentence's
  shading, the refresh's pause).
- BEDTIME has never had its night: zip 14's Bedtime and Recall are
  built, not run (9k) - the headset's button as the "still awake" mark.
- THREE BAD BOOKS: his "HP 3 Prisoner of Azkaban" (and two others)
  hold U+FFFD for every curly quote and dash IN THE SOURCE (13 712 in
  one book) - "I'll just replace them" (23:17). Nothing for the reader
  to do. A strict UTF-8 decoder (a stray byte of a Windows-1252 book
  swallows the two after it today) was built and DROPPED that evening -
  a hardening for later, at his word.
- KEY 424, once, from the headset: "possibly = volume up" - not
  confirmed; the reader ignores it. Keys 33 / 34 (the chapter before /
  after) are likely the remote's CH + / - - he was asked to try them
  (20:49); no answer.
- NOT ANSWERED: whether OK on a page should play / pause at once (it
  opens the menu with Play / Pause chosen: OK, OK) - "Open".
- OWED AT HIS WORD: Epubunum's notes/WebOS.md ("later ... after the
  reader is nearer final", 16:11) - "Owed". THE DELPHI READER'S CRASH
  ON DOWN ARROW (19:04) - "Owed".
- FUNDING (talked over 22:06 - 23:31; EpubUnum zip 793 wrote it up as
  Epubunum's notes/supporter-packs.md): supporter status on the
  link-site account, perks outside the apps (a Discord, help with a
  private server), Steam supporter packs on the desktop, tips on
  phones, the website for everyone - A TV READER SELLS NOTHING (LG's
  own billing is gone: Paymentwall). His last idea (23:31): read-along
  editions of public-domain books (Lady Chatterley's Lover, LibriVox's
  2024 recording) as a supporters' shelf - content unlocked in an app
  is then the stores' in-app purchase; NOT YET IN supporter-packs.md -
  "Owed".
HE PUSHED UP TO ZIP 17 ("Bedtime mode", 2cb952e - its tree is zip 17's:
0.0.17, Awake.ts, media/awake.mp4). Zips 18 - 20 were delivered after:
ZIP 18 DELETES src/Awake.ts AND app/media (he was given the command) -
look (`git fetch`) first, as the rules ask.

HOW HE WORKS (learnt today, beyond the rules): he sends the log and a
line; "next" is the next step as "Next" has it; a remark that
something would help ("size will help", "Reading modes would be nice
...") IS a request - built at once as a small zip of its own; he says
when to wait ("Wait", "We can worry about it later") and that is kept
to; he corrects a wrong guess in a few words ("The bad one will have
been done with an earlier builder") - then the work-around comes OUT.
He tests for real: a night's listening with a headset. He reads the
summary, not the notes: what is his to decide goes in the summary,
once, plainly. (The evening's:) he thinks out loud in questions ("Maybe
our frame rate is too low?", "Could we fake user interaction?", "what
if every 29 mins we played 1 second ...") - answered straight, the
idea taken up when it is his; he times his own tests ("22:30 is
pass/fail time", "it either works or doesn't - if it works we can
fine-tune later") and sends the log mid-test; side questions come
between (R2's price, Patreon, a book's copyright) - answered briefly,
from sources, the work then goes on.

UP TO ZIP 06 (the day before; notes/webOS.md 9c, 9d): the bundle
runs; the probe's pairing stayed; ALL THREE of his BookManagers paired
from the TV (two of them once updated - an old server's code shows
nowhere, "Owed"); every start proves and lists within 0.45 s; the log
comes to his computer by itself; the menu where the other readers
have it ("All seems OK"); a held arrow repeats (0.5 s to the first);
OK held on a book opens its menu ("works"); Exit ends `npm run tv`.
The probe is `probe.html`, a row of Settings.

THE PROBE HAS RUN THREE TIMES ON THE OWNER'S TV, an LG 43QNED756RA
(0.0.1 at 17:37, 0.0.2 at 19:24, 0.0.3 at 22:15): notes/webOS.md 9, 9a
and 9b have every finding. In short, what the reader is built on:
- Chromium 108 (a 2023 set on the table's 2024 engine): modern
  JavaScript throughout. The build's floor is Chromium 68 all the same.
- NO CROSS-ORIGIN RULE BIT: bookmanagerd as it is (builds 46, 50, 66)
  was found, paired by its code, proved (link 2), listed and read by
  signed calls, its /slice played. NO SERVER CHANGE IS NEEDED for this
  TV. What is kept (the id, the pairing) survives restarts and an
  install over.
- THE SOUND: plays from /slice and from the Public library's route,
  seeks in about a second. ITS CLOCK MOVES IN 0.2 s STEPS (currentTime
  and timeupdate alike): the lit word needs the time reckoned between
  steps. THE FIRST SOUND of an .m4b with its index at the end, from a
  Pi Zero 2 W: 3.6 - 11.2 s, growing with the sound (11.2 s for 15.7
  hours); 1.1 s from the Public library, index first.
- SPEED: ANY playbackRate BUT 1 IS SILENT (the clock runs at it). LG's
  forum: so for every packaged app. No reading speed by playbackRate.
- THE REMOTE: arrows 37 - 40, OK 13, Back 461, 33 once by mistake (a
  key by the volume's), and a pointer with a wheel; no media or colour
  key has come from it. The page stands still while hidden;
  `webOSRelaunch` when it comes back.
NOT YET SAID: how fast a held key repeats after its first 0.5 s; a
sound with its index first from BookManager (is the index the wait?);
whether the sound returns at once when a speed goes back to 1; what
powers the TV off hours into a book (9j); anything of an older TV.

THE OWNER'S SET-UP: Windows, PowerShell, the repository in
C:\src\ReaderWebOS, Node 22.24, LG's tools 3.2.6 (global), the TV
named `tv` in them (by its cable's address). From zip 04: `npm install`
once, then `npm run tv` each time - it ends showing the TV's log
(reader.txt, which he uploads; the probe's is probe.txt). He had not
used npm or the tools before: every step met is in README. HE FOUND
THE PROBE "horrible to use" (22:21): few presses, nothing that waits
on him, nothing that takes the sound over.

## Next, in this order

0. ZIP 26 ON HIS TV: a sentence through "I.F." (Right passes it, the
   sentence shading holds it). An OLED's try of Keep the screen on
   (preferredType 2): whoever has one.
1. Bedtime's night and Recall (zip 14, never run - 9k): the
   "bedtime:" lines, OK held told from a short OK, Recall in the
   morning. THE SYNC: "seems good"; a lit word evenly late or early is
   one number in Sound.update (Bluetooth headphones add their own
   delay).
2. AT HIS "next": THE LIBRARY'S OWN FOR A BOOK READ: the book
   read last DOUBLE at the top left (ui-design-1 3.3 - Covers.ts's
   small pictures are already its size; Book.openedAt has the times),
   back from a book: that cover chosen (it is), the order (Recent /
   Title / Author - 3.8; ui-design-3 6b moved it to SETTINGS for every
   reader), "Show unavailable books?" (1.6a) - Settings > Look and
   Feel: reader-menu.md first. LEARNING (the third reading mode: learn
   to read) is faint in Reading mode's list - what it is in the Delphi
   reader (grep LearnToRead in uMain.pas, ui-design-3 6) before a word
   of it here; ask him whether a TV wants it. Reading's other rows
   (Follow reading, Network while reading) when they can do something.
3. Code-only linking (Link-protocol 6b) - the link site called from
   the page (by https; no cross-origin rule on this TV).
4. The Public library's books and sound in the reader (its route plays
   on the TV).
5. Other TVs: an LG of another year (does it hold the page to CORS?
   does Chromium 68 run the bundle?), Tizen's packaging and keys -
   BookManager's CORS only if one asks (notes/webOS.md 7); the stores
   (LG's rules to read then - Back on the first page, notes/webOS.md 3;
   whether a store install behaves as a Developer Mode one; the log's
   sending out).

## Later (the owner: "We can worry about it later")

- THE KEPT COVERS TAKE SOME 4 s TO FILL THE GRID at a start (9f: one
  at a time - IndexedDB read, blob, a drawing of the grid each). To
  mend when he raises it: those on the screen read in one transaction
  and drawn once.

## Open, the owner's

- ON A PAGE, OK IS THE MENU (zip 09, ui-design-2 3c: a remote's Select
  / OK = the page's menu; Play is a remote's own key, which LG's does
  not have). Since zip 11 its first row is Play / Pause, chosen when
  the menu opens: OK, OK. If he would rather OK played and paused at
  once (and the menu were elsewhere - OK held?): his to say (asked
  03:30; no answer yet - he looked for Text size, "Found it").
- A BOOK PLAYS BY ITSELF WHEN OPENED (zip 11, ui-design-2 3a, DECIDED
  for every reader; ReaderVega has an Autoplay row for it - not here).
- THE TEXT SIZE'S ROW by the pointer only goes up (a click is OK: a
  step up); Left / Right are the remote's. And its sizes: ReaderVega's
  8 - 48 and 54, 60, 68 more for a TV; "pt" as ReaderVega words it.
- NO "Closing book" BOX (ui-design-2 3a has one for a notable pause):
  closing is at once here.

- THE FIRST LOADING'S BOX TAKES NO KEY (zip 07, as ui-design-1 has it
  for every reader). On his TV it held the screen 7.2 s for 67 books,
  once; he has not complained. Open only if he does.
- NOTHING UNDER A COVER (zip 08, as ui-design-1 3 has the grid: covers
  only - the title is the cover's). ReaderVega, the other TV reader,
  has a line of title and one of author under each. His to say.
- THE LOG'S LINES ARE OFF THE LIBRARY SCREEN (zip 08). Back - a row of
  Settings to show them - if he misses them.
- AN AUTHOR "Unknown" (four of the Pi 5's books, 9e): the file's fault,
  "done with an earlier builder" (00:11) - the reader does nothing
  about it; those books are two covers until they are built again.
- A BOOK THAT CANNOT BE READ AS ONE (not whole on its server, copy-
  protected, no EPUB) is still a row, under its file's name, as zips
  04 - 06 listed everything; OK on it says why. Left out instead:
  his to say (fpcBookManager's Proposal A is the server's side of it).
- OF TWO COPIES THAT CAN BOTH BE READ the one shown - and opened - is
  the one that names its author, then the first by its BookManager's
  name (the Delphi reader takes the one read last; here the place is
  the book's, so either copy opens at it - but the Pi Zero's first
  sound is 8 s and the Pi 5's 1 s: the quicker server first would be a
  reason of its own. His to say).
- IN BEDTIME THE TOP LEFT SAYS "Bedtime - marked HH:MM:SS" (zip 14):
  not in ui-design-3 6b ("nothing else happens"; "don't darken - just
  leave alone") - added as the only sign a press was taken. Out, if he
  says so.
- BEDTIME CHOSEN STARTS A PAUSED BOOK (zip 14): 6b has the book
  "play as normal" and no button to start it in Bedtime; mine.
- LEARNING, the third reading mode, is a faint row (zip 14): whether a
  TV wants it - ask before building.

- READING SPEED ON LG: playbackRate is silent there (notes/webOS.md 5,
  9b). Either the LG reader has no speed, or another way is probed
  first - none tried: `preservesPitch = false`, a `<video>` element,
  Media Source Extensions, the sound decoded by the page and played
  through Web Audio (the page then stretches it itself: the largest of
  them). Told him 22:27; the reader has NO speed row (README says so);
  his to say if he wants one probed.
- Back on the first screen: the readers' rule or LG's (notes/webOS.md 3).
- The app's id `com.epubunum.reader` (the other readers') and its title
  "epubunum" - both cannot change once published.
- The first sound of a book whose .m4b has its index at the end (up to
  11.2 s from the Zero for 15.7 hours): Creator could write the sound
  with its index first - Epubunum's, not this repository's. Likely the
  wait, not shown. SEEN IN THE READER (9j): 8.1 s from the Pi Zero for
  a 1.1 GB .m4b, 1 - 1.6 s from the Pi 5 for a 157 MB one - the server
  and the size both in it.
- A log sent to BookManager and shown by its admin program (he asked
  19:21 "Can we use bookmanager in pc to see log?"; told: not in the
  link today - a proposal if he wants one). Since zip 04 the reader's
  log shows on his computer as it is written: perhaps answered.
- This repository has no licence file (as the others).

## Owed to other repositories' notes

- Epubunum, lib/Epub.Layout.pas EpubEndsSentence and its caller
  (demos/EpubReader/src/uMain.pas, the unit's end - it has the next
  word): A FULL STOP WITH A LOWER-CASE WORD AFTER IT ENDS NO SENTENCE
  (the owner, 2026-12-14 15:03 / 15:08: "throughout his transfer to
  I.F. to American government" is split at "I.F." - "Same problem" on
  Android). ReaderWebOS has it since zip 26 (src/Sentence.ts) - so all
  the readers split alike.

- Epubunum, notes/supporter-packs.md (written in EpubUnum zip 793):
  the owner's idea of 23:31 - a SUPPORTERS' SHELF of read-along
  editions of public-domain books ("it would make a great supporter
  perk"; the read-along timing is the project's own work - the text and
  the recording are free elsewhere): books unlocked in an app are the
  stores' in-app purchase (Apple, Google), a Steam DLC on the desktop,
  shown by the account on a TV; explicit titles and the stores' age
  ratings; UK age checks for text / audio erotica NOT READ. Under its
  "Open". With Epubunum's next zip.

- Epubunum, THE DELPHI READER: it CRASHES on Down Arrow on a book's
  page (the owner, 19:04, 2026-12-13: "Delphi player has issues with
  Down Arrow - played without issue" otherwise; found on "HP 3
  Prisoner of Azkaban"). Steps beyond that: his to give. (The same
  book's U+FFFD are its source's, not Creator's - nothing owed.)

- Epubunum, A NEW notes/WebOS.md beside its notes/Vega.md (the owner,
  2026-12-13 16:11: "it seems wise it also have a WebOS.md - this can
  come later though after the reader is nearer final"): Vega.md's
  shape (what it is, which devices, his, the decision, the tools,
  Developer Mode, connecting, what a reader needs, sources), drawn
  from this repository's notes/webOS.md. A zip for Epubunum, at his
  word.
- fpcBookManager: the Pi Zero, while books were being copied onto it,
  once answered a signed /book with HTTP 401 "not paired - pair with
  this BookManager ..." and was right a minute later (notes/webOS.md
  9j; the reader's log of 0.0.12 at 2004 s) - the settings read while
  they were being written?
- Epubunum, notes/OtherPlatforms.md: its map (LG TVs: WhisperBooks/
  ReaderWebOS, the probe run, the reader begun - since zip 07 it reads
  its books by ReaderVega's Zip / Inflate / Xml / Epub, one entry a
  book by the Delphi reader's EditionKey); section 3 - CORS NOT
  enforced on the owner's TV (so section 7's order: no BookManager zip
  before the web reader), the origin "file://<app id>-webos", the
  engine by the log not the year, webOS TV 26's ACG, no cookies in a
  packaged app, module scripts, THE CLOCK'S 0.2 s STEPS, NO SOUND AT
  ANY SPEED BUT 1 (LG's forum: every packaged app); section 5 - the
  build as chosen (TypeScript, esbuild, ONE classic script, Chromium
  68); section 6 - only if a TV asks. With its next zip.
- Epubunum, notes/Web-libraries.md and web/public-slice/README.md: THE
  WORKER'S workers.dev ADDRESS IS OFF (404, "error code: 1042") since
  the deploy that gave it its route; https://public.libunum.com/slice
  answers (206, the right headers - asked 2026-12-12) AND PLAYS ON THE
  TV (9b). Both notes still give the workers.dev address as the one
  that works; its CLAUDE.md's "zip 545's route and the curl test - not
  reported back" is answered. ReaderVega already uses the route.
- Epubunum, notes/Link-protocol.md 4.3 / 4.5: a look meets Creator's
  /info on the link's port ("app":"EpubBuilder") - a reader lists only
  "app":"BookManager" (it says so already; the probe did not do it).
  Its section 7: the paragraph on books not whole, written out in
  fpcBookManager's notes/books-not-whole.md 8.
- Epubunum (Creator): a book's sound written with its index FIRST -
  the first sound of a long book waits up to 11 s on a TV for an index
  at the end (notes/webOS.md 9b; likely, not shown).
- fpcBookManager: its deliveries 73 (notes/books-not-whole.md) and 74
  (kickstarter 5.5) took what this repository had found; its Proposal
  A (leave out a book with no end record) is the owner's to say there.
  NEW (notes/webOS.md 9c): a reader asked a server of BUILD 50 for a
  6a code, the server took the call, and the code did not show in the
  admin program (the owner 22:52) - its delivery 65 has the admin
  program refuse a server before 65: if that is it, the admin program
  should SAY so where the code would be, and a reader's /pair to such
  a server leaves a code nobody can read. (That server updated to 74:
  its code showed and the TV paired - 23:00.) AND: the admin program
  0.0.74 on Windows, "Find": "2 heard" - the two Linux servers, NOT
  the Mac's (build 74, restarted two minutes before, running, on the
  same network; the TV's look finds it) - his screenshot of 23:12.
  KNOWN of that computer since Epubunum's zip 671 (ui-design-3 5: it
  never hears the Mac's announcements by UDP; the Mac's address answers
  by TCP - why the readers got "Look on this network"). THE ADMIN
  PROGRAM HAS NO LOOK: its "Find" only hears; an address typed is its
  only way to such a server. To offer there.

## Zip 01 (on top of the empty repository): the probe

Files: everything - README.md, CLAUDE.md, .gitignore, app/ (appinfo.json,
index.html, css/probe.css, js/version.js, sha256.js, ui.js, link.js,
zip.js, sound.js, probe.js, icon.png, largeIcon.png), tools/make_icons.py,
notes/webOS.md.
- WHAT IT IS: README.md's "The probe". One screen: a list of rows (the
  5-way keys or the pointer), the log, a pad for digits (the pairing
  code, an address). js/link.js is link 2 as a reader speaks it (/pair
  and /pair/confirm with client=NAME&id=UUID, /info?client=&nonce= and
  its proof against the address called, signed calls, the signed /slice
  address); js/sha256.js checks itself at each start against FIPS's and
  RFC 4231's vectors and Link-protocol's 12a and 12c ones; js/zip.js is
  ReaderVega's Zip.ts in ES5 (the directory from the tail, a stored
  entry's data offset); js/sound.js the one <audio> and its test.
- SEEN HERE (Chrome 158 headless, bookmanagerd 0.0.72 built here): all
  seven scripts parse as ES5; the hashes agree with Node's crypto (12
  lengths, 5 keys) and the link's vectors. As a browser is: /info "the
  server answers but the page may not read it" (found by a second,
  no-cors question), and the log sent to `nc -l 8099` arrives whole
  with the call's own lines (`Origin: null` from Chrome). With Chrome's
  cross-origin checks off: a wrong code refused, paired by the code,
  the pairing PROVED, /books signed (a book whose name has accents, an
  apostrophe, "&" and brackets among them), a 512 KiB block, the
  directory, the sound by the signed /slice - played, speeds 1 / 1.25 /
  1.5 / 0.75 measured as asked, two seeks, a pause; the server's log
  "LG TV (webOS) paired by the code". The look round a network (a
  stand-in bridge): found once, its other addresses said once. The pad
  and the rows by keys and by the pointer. ares-package 3.2.6 made
  com.epubunum.reader_0.0.1_all.ipk from `app/`.
- NOT KNOWN UNTIL THE TV: everything of the TV's - that the app
  installs and starts; that the service bridge answers as written (the
  model, the version, the TV's address) and that webOS 26's ACG lets it;
  whether `requiredACG` troubles an older TV's installer; the layout on
  the TV's screen; every key code; and all that notes/webOS.md marks TO
  PROBE. The Public library's row has met only this workspace's proxy:
  nothing is known of it.

## Zip 02 (on top of zip 01): what the TV said; only BookManagers; the clock; the sound's index

Files: README.md, CLAUDE.md, notes/webOS.md, app/appinfo.json,
app/js/version.js, probe.js, sound.js, link.js (comments only).
- THE OWNER'S FIRST RUN (the logs of 17:52 and 17:59) is written up:
  notes/webOS.md 9 and its "SEEN" marks, README's Status and its
  Windows steps (Node 20 or later - the tools' own floor; PowerShell's
  execution policy; the Key Server and port 9991; which address;
  "prisoner"; the log by the inspector).
- probe.js: only "app":"BookManager" with an id is listed (the owner's
  look listed Creator, running on his PC: "Builder is running ATM");
  the others are said in one line. mp4Index: an MP4 sound's first 4
  KiB read by /book, its boxes walked - the index (moov) before the
  sound (mdat) or after it - said before the sound starts (the 5.4 s
  to the first sound of his .m4b: to be explained or not by it). The
  pointer's button down and up said once each (he "tried clicking" a
  row and no click came; later clicks did).
- sound.js: the test says it begins and names its seeks ("the gaps and
  jumps heard are the test's" - the owner 17:59: "a clip started
  playing then keeps cutting out"); after speed 1, currentTime is read
  every 20 ms for 3 s: how often it changes and its largest step (the
  lit word follows the sound by it; timeupdate comes every 200 ms).
- A comment on every function, the inner ones too.
- SEEN HERE (Chrome 158 headless, bookmanagerd 0.0.72): ES5 parse of
  all seven; the stand-in Creator said and not listed; mp4Index on two
  real files (index first, index last) and on nonsense; the whole run
  as zip 01's with the new lines - "index ... at its END", "currentTime
  read 150 times in 3 s: it changed 150 times, its largest step 22 ms"
  (Chrome's own clock: the TV's is the question); the package made.
- NOT KNOWN UNTIL THE TV: what the two new questions answer there; that
  an install over 0.0.1 keeps the pairing.

## Zip 03 (on top of zip 02): run 2's findings; the Public sound's address; a book that is not a ZIP; the speed row; the log taken by Node

Files: README.md, CLAUDE.md, notes/webOS.md, .gitignore (as zip 01's -
see below), app/appinfo.json, app/js/version.js, probe.js, sound.js,
tools/logcatch.js (new).
- THE LOG OF 0.0.2 (the owner's probe.txt, 19:35) is written up:
  notes/webOS.md 9a and the "SEEN" marks it moves.
- "Nothing happening" (the owner 19:28, after OK on the paired row):
  the log - the smallest book was "not a ZIP (no end record)" and the
  probe stopped there, twice; he was copying books onto that server.
  Now the chain goes on to the next book and says what such a book
  looks like.
- THE PUBLIC SOUND: the TV's player gave error 4 at once. Not the TV:
  the workers.dev address answers 404 "error code: 1042" (curl, from
  here), the route answers as it should. PUBLIC_SLICE is the route now.
  And a sound the player refuses is asked for again by the page (16
  bytes): its status, type, Content-Range and first bytes are logged -
  the 404 would have been in the log.
- "Sound: speed 1 > 1.25 > 1.5 > 0.75" in both lists (Sound.speed): the
  playing book at the next speed at each OK - for the owner's ear (the
  pitch), not said yet: the test's 5 s a speed among its jumps is no
  way to judge it.
- tools/logcatch.js (Node): takes the POSTed log into probe.txt, prints
  the computer's addresses and each log's size, sender and Origin -
  what the one-line listener given in the chat at 19:21 did (he used
  it: this probe.txt came by it). README's "Getting the log" leads with
  it.
- .gitignore (the owner 19:35: "Add probe.txt to gitignore"): it has
  named probe.txt since zip 01; the same file is in this zip again in
  case that one did not land.
- SEEN HERE (Chrome 158 headless, bookmanagerd 0.0.72): ES5 parse of
  all seven; the chain past a 2.5 MB "partial copy" to the next book;
  the Public row to its end by the route (first sound 1.6 s); its
  /slice made to answer 404: the same two error lines as the TV's log,
  then "HTTP 404 ... its first bytes "error code: 1042""; the speed row
  1.25, 1.5; logcatch.js taking the probe's log ("sent - HTTP 200");
  the package made.
- NOT KNOWN UNTIL THE TV: that its player takes the route's /slice
  (https, the Worker's headers).

## Zip 04 (on top of zip 03): the reader begins - the build, the link kept, the BookManagers and their books; run 3's findings; the log by itself

PACKAGE CHANGE: package.json is NEW (esbuild 0.28.2, typescript 7.0.2,
acorn 8.19.2 - the build's and the check's, nothing that goes onto the
TV) - `npm install` once.

Files: README.md, CLAUDE.md, .gitignore, notes/webOS.md, package.json
(new), package-lock.json (new), tsconfig.json (new), src/ (new: main,
Servers, Link, Sha256, Http, Store, Tv, Log, LogSend, Version, Ui,
Library, LinkPanel, PadBox, Box, MenuBox), app/appinfo.json,
app/index.html (now the reader's page), app/probe.html (new: the
probe's page, index.html as it was), app/css/reader.css (new),
app/js/version.js, app/js/probe.js, tools/build.js (new), tools/tv.js
(new), tools/check.js (new), tools/logcatch.js.
- THE BUILD (the owner 22:08: "OK, going to do #3 now and that base
  sounds good"): tools/build.js - esbuild bundles src/main.ts into
  app/js/reader.js, one classic script for Chromium 68, its version
  from appinfo.json. `npm run tv` (tools/tv.js): build, ares-package,
  ares-install, ares-launch, then the TV's log in the same window.
- THE READER SO FAR (Next 2a): Store.ts keeps the id and each
  BookManager (id, name, nick, where it answered, other addresses, the
  token) under ONE key; the probe's "readerId" and "linkTokens" are
  read over it and written with it, so the probe and the reader are
  one reader to a server and the pairing made by the probe on the
  owner's TV stays. Servers.ts: each known server asked every 10 s (a
  paired one to PROVE - nothing else is sent before; one not paired
  only /info), /books every 20 s, the look round the TV's /24 (32 at a
  time, 1.5 s each) at the first start, when a paired one has failed
  twice, every 5 minutes while one is away, and from its row; another
  address of its own tried first; "not on the network" after a whole
  look; a server that says it holds no pairing is believed (the token
  forgotten); one only ever found and gone thrice is dropped. Ui.ts:
  layers, the arrows / OK / Back (461, and Esc / Backspace on a
  keyboard), 1536 / 1537 never keys, a held OK or Back one press, the
  pointer's hover, click and wheel. Library.ts: the list (9 rows, the
  arrows past its ends, 33 / 34 a screenful, the wheel), "Unavailable"
  for a book whose server is away. LinkPanel.ts: ui-design-3 5's
  "Private library" - opens by itself while nothing is paired, closes
  by itself on pairing. PadBox.ts: the code or an address by the pad's
  keys, the pointer or number keys. MenuBox.ts: the log, the probe, the
  version, Exit.
- THE LOG BY ITSELF (the owner 22:25: "Your log instructions make it
  stay waiting for log before we try launching it"): LogSend.ts - the
  computer's address typed once and kept; asked once at each start (and
  once 8 s later); while it answers, new lines are POSTed to
  /reader-log?at=N as they are written. tools/logcatch.js prints them
  and writes reader.txt (at=0 begins it anew); the probe's whole log
  still goes to probe.txt. `npm run log` is the listener alone.
- THE PROBE: its page is probe.html; a row "Back to the reader" before
  Exit; "Forget everything kept" forgets the reader's too.
- RUN 3 (0.0.3, his probe.txt of 22:21) is written up: notes/webOS.md
  9b, 5 (SPEED), 3 (key 33), 8 (LG's forum). What it corrects: zips 01
  - 03 called the speeds "real" by the clock; they are silent.
- SEEN HERE (Chrome 158 headless, bookmanagerd 0.0.72): `npm run
  check` all right. A first start with ?bm=: the panel opens by
  itself, OK asks for a code, a wrong code "Not paired: wrong code
  (HTTP 403)", the right one by the arrows and OK alone - PAIRED,
  proved, 5 books, the panel closed, the choice on the first book. A
  second start: proved and listed in 40 ms with no code. THE TV'S
  STATE AFTER ZIP 03 (only the probe's "readerId" and "linkTokens"
  kept, a stand-in bridge): "1 pairing(s) taken from the probe", the
  look finds where it is, proved, listed - no code, no panel. The probe
  from the menu: it finds the server "PAIRED with this reader", proves,
  lists; "Back to the reader": proved again. With the stand-in bridge:
  the look (253 addresses; the server once, its other addresses said).
  19 books: Down past the 9th row, PageDown / PageUp, the wheel, Up to
  the buttons. The server killed: "no answer", the look, "not on the
  network", its books "Unavailable"; started again: back in 8 s. Its
  pairings emptied: "holds no pairing ... forgotten here", the panel
  open by itself, no token kept. The log: asked for once from the menu
  - the listener prints the lines; a second start sends by itself.
  `npm run pack` made com.epubunum.reader_0.0.4_all.ipk.
- NOT KNOWN UNTIL THE TV: all of it there - that the bundle runs; that
  the probe's pairing is taken over (the server paired at once, no
  code); the look's 11 s with three BookManagers of two addresses
  each and Creator; the layout and the size of the letters on the
  screen; the list by the remote and the pointer; that the log reaches
  the computer from `npm run tv` on Windows (the listener and LG's
  tools in one window).

## Zip 05 (on top of zip 04): the library's menu as the other readers'; a book's menu by OK held; the pairing box says what happens; Exit ends `npm run tv`

NO PACKAGE CHANGE.

Files: README.md, CLAUDE.md, notes/webOS.md, app/appinfo.json,
app/js/version.js, app/css/reader.css, src/Library.ts, MenuBox.ts,
LinkPanel.ts, PadBox.ts, Ui.ts, LogSend.ts, main.ts, tools/logcatch.js,
tools/tv.js.
- THE MENU WHERE HE LOOKS FOR IT (the owner 23:17: "I'm used to opening
  the menu to change library - see ui-design.md"; zip 04 had a "Private
  library" button beside Menu, and his first presses in three starts
  were Up, Right, OK - the Menu). As ui-design-1 1 / 3.12, ui-design-3
  5 - 6 and reader-menu.md: the title line "Library : Private - N Books
  (m unavailable)" with the ONE Menu button; the library's menu Select
  library (its value the library shown), Settings, About, Exit; a
  submenu over the menu, Back one level back to the row that opened it
  (Ui.ts: a box under another is not drawn); no Back rows. Select
  library: Private ("From your own server (if installed)") and Public
  (faint - "not in this version yet"); PRIVATE CHOSEN WHILE SHOWN
  OPENS THE LINK PANEL (1.6c). The panel's Done, and a pairing made,
  close every box; its Back only itself. Settings: Send the log to a
  computer, The probe (the making's rows; the real ones with what they
  set). About: the version, the TV's model and webOS. Back does
  nothing in the library.
- A BOOK'S MENU BY OK HELD (3.12: "A TV: OK held on a cover opens its
  menu, OK opens the book"; ReaderVega's LibraryMenu): its title the
  book's ("... - unavailable"), Open book first when it can be opened,
  then the library's rows. This book is left out (no files kept: none
  of its rows can do anything). Ui.ts: an item with a `hold` acts on
  OK's "up"; 0.6 s down is the hold; the pointer's button held too.
- THE PAIRING BOX SAYS WHAT HAPPENS IN IT (22:43's two requests left
  nothing in the log but "asking"): "the pad is open", "the pad says
  ...", "the pad closed with nothing sent (N typed)"; its words say
  where the code shows (the server's panel, or the admin program WHILE
  CONNECTED TO THAT SERVER). A failure inside a promise is logged
  ("unhandledrejection"). A held key is said once ("key: N held - it
  repeats"). WHICH number key came is never logged (a code is typed
  with them: the first-seen lines of 0.0.4 would have held its digits
  on a remote with number keys).
- EXIT ENDS `npm run tv` (the owner 23:15: "Why doesn't npm run tv exit
  when I exit the TV app?"): the menu's Exit sends the last lines with
  "&end=1" (LogSend.sayEnd, a second at most), then window.close();
  tools/logcatch.js says "the reader has ended", tools/tv.js ends
  there (`npm run log` goes on listening). Home only hides the reader:
  nothing can be sent then.
- THE LOGS OF 0.0.4 (22:38, 22:59, 23:13) and what was learnt of the
  servers' side are written up: notes/webOS.md 9c; "Owed" here.
- SEEN HERE (Chrome 158 headless, bookmanagerd 0.0.72): `npm run
  check` all right. A first start: the panel by itself; Back, then
  Menu > Select library > Private > the server > the pad; Back in the
  pad ("closed with nothing sent"); two digits and OK ("Six digits,
  please."); the code - PAIRED, every box closed, the first book
  chosen. OK short on a book: its box; OK held 0.9 s: its menu while
  the key is still down, Open book; the pointer held and clicked the
  same. Up to Menu, OK, OK, OK: the panel; Back x3: Select library on
  Private, the Menu on Select library, the library; a fourth Back:
  nothing. Settings and Back; About and Close: the menu again on their
  rows; the panel's Done: the library. 19 books: 10 rows, the arrows,
  33 / 34, the wheel. The probe's pairing taken over; a pairing the
  server forgot: the panel by itself. Exit with a listener that ends
  as tools/tv.js does: "the reader has ended", the listener gone.
- NOT KNOWN UNTIL THE TV: that OK's "up" comes from LG's remote as from
  a keyboard (if it does not, OK on a book does nothing for 0.6 s and
  then opens its MENU - the log will say "menu: of ..."); whether a
  held key repeats; that window.close() still ends the app after the
  wait for the listener; how the title line and the boxes look there.

## Zip 06 (on top of zip 05): a handover - notes only

NO PACKAGE CHANGE. No code changed: the version's number only.

Files: CLAUDE.md, notes/webOS.md, app/appinfo.json, app/js/version.js.
- The owner, 23:36: "you want to switch session?" - yes: this file and
  notes/webOS.md carry what the session knew.
- notes/webOS.md 9d: zip 05 on the TV (23:31 - 23:36) - OK's "up"
  comes; a held arrow repeats, 0.5 s to the first; OK held on a book
  opens its menu ("works"); Exit; "All seems OK".
- This file: where it stands, what zip 07 is (Next 1), that the test
  scripts are a session's own.
- NOT KNOWN UNTIL THE TV: nothing new - 0.0.6 is 0.0.5 with another
  number.

## Zip 07 (on top of zip 06): the library reads its books - titles and authors, kept; one entry for one book; "Getting books from ..."

NO PACKAGE CHANGE.

Files: README.md, CLAUDE.md, notes/webOS.md, app/appinfo.json,
app/js/version.js, app/js/probe.js, app/css/reader.css, src/Books.ts
(new), Shelf.ts (new), Epub.ts (new), Zip.ts (new), Inflate.ts (new),
Xml.ts (new), Slice.ts (new), src/Library.ts, MenuBox.ts, Servers.ts,
main.ts, tools/check.js.
- FROM READERVEGA: Slice.ts and Xml.ts as they are; Inflate.ts with a
  `most` its output may not pass; Zip.ts with the directory and each
  entry checked to lie within the book before any length is used (and
  bytes that are no UTF-8 give U+FFFD, not an exception); Epub.ts -
  EpubArchive and readPackage, for what the library wants: title,
  EVERY dc:creator, the unique dc:identifier, the cover's path, type
  and which rule found it (only when the book holds that file). The
  chapters, the contents and the overlays are not taken over yet.
- Books.ts: each listed book's package by signed /book calls
  (Servers.readBook; 512 KiB at most a call, the answer must be
  exactly what was asked) - 3 calls a book: its last 64 KiB,
  container.xml, the OPF (4 with an encryption.xml). ONE BOOK AT A
  TIME, the thread given back every 40 ms. KEPT in localStorage
  "readerBooks" by "<server id> <path>" with the size and "modified"
  it was listed with: another size or date reads it again; a book no
  longer listed, a server no longer paired: forgotten. NOT A ZIP: kept
  as that, one log line, read when it is listed anew. A book's own
  fault (copy-protected, no container.xml, too large to be a package):
  kept with its problem. A CALL'S fault keeps nothing: this book again
  in a minute; the server's (no answer, 401, 403) - its books wait
  until it has proved anew.
- Shelf.ts: ONE ENTRY FOR ONE BOOK (ui-design-1 1.3, 1.6a) - copies
  joined by dc:identifier + title, or by the Delphi reader's
  EditionKey (the title cut at ':', ' (' or ' [', no leading The / A /
  An; the first author surname first - AuthorSortOf's particles and Jr
  / II too); by the file's name until a book is read; never by a title
  alone. The copy shown: one that can be read now, then one whose
  package is read, then by its BookManager's name.
- Library.ts: the rows are the shelf's - title, the author at the
  right, by TitleSortOf; the count is of entries. OK on a book: its
  authors, the BookManagers that have it, why it cannot be read. THE
  FIRST LOADING'S BOX (1.6d; "Phones, tablets and TVs"): 80 % wide,
  "Getting books from <name>", a bar, "Book n of N - fetching <file>",
  no key and no click until it is done; the list stays as it was under
  it and is drawn from its top after, the first book chosen; the box
  goes at once when its BookManager stops answering; with a menu open
  there is no box - the title line says "Getting books from <name>: n
  of N". Later books: "Reading new books from <name>: n of N" there.
- The probe's "Forget everything kept" forgets "readerBooks" too.
  tools/check.js looks for DecompressionStream, Object.hasOwn,
  findLast.
- SEEN HERE (Chrome 158 headless, two bookmanagerd 0.0.74 built here -
  "Pi5" with 25 books, "Mac mini" with 6): `npm run check` all right.
  A first start: paired by the code, the box from "Book 1 of 25" to
  "Book 25 of 25", 3 calls a book in 8 - 25 ms, the list by title with
  authors, the first book chosen. Read rightly: a title with entities,
  accents and a character beyond U+FFFF; two creators; an OPF with a
  BOM; EPUB 2's meta cover, a cover by name, a cover named and not in
  the book ("no cover"); a package of 700 KB stored (two /book blocks)
  and deflated; no title (the file's name stands). Kept with their
  problem: rights.xml, an AES encryption.xml (a font-only one is
  read), no container.xml, an end record of nonsense, an OPF of 20 MB
  ("too large" - not asked for), the same with its size written as
  100 ("inflate: more than 16777216 bytes"). Passed over: an empty
  file, the first 2.5 MB of a book - and read at the next list (20 s)
  after the whole book replaced it. A second start: no "books:" line at all. THE
  SECOND SERVER paired from the menu: its box, then 31 files = 28
  books - Ender's Game three times (the same file on both; "Ender's
  Game (Special Edition) [2010]" by "Card, Orson Scott") one row, "The
  Left Hand of Darkness" and "Left Hand of Darkness: A Novel" one row,
  two "Poems" without an author two rows; OK on the merged one: "From
  Mac mini, Pi5"; OK held: its menu under its title. A book removed on
  the server: its row and its kept details gone. A pairing the server
  forgot: its books' details forgotten. EVERY /book CALL 250 ms LATE:
  the box up 19 s for 24 books, a /books list coming in between - the
  count went on; Up, OK, Back, OK held, a click on Menu did nothing
  and the list under it did not change. The server KILLED in its
  loading: the box gone within the 10 s it takes to say "not
  answering", "Pi5: not answering" in the title line, the menu at
  once; started again: read from its first book some 5 s later, once
  it had proved.
  With the menu open first: no box, the title line counting, the menu
  moving; the menu closed: the box. The pointer's hover, wheel, click
  and hold as before. 9 KB kept for 30 books. `npm run pack` made
  com.epubunum.reader_0.0.7_all.ipk.
- NOT KNOWN UNTIL THE TV (notes/webOS.md 9e): how long a book takes
  there (the TV's engine, a Pi Zero's answers) and so how long the box
  holds the screen at the first start of 0.0.7 - EACH OF HIS THREE
  BOOKMANAGERS IS A FIRST LOADING THEN, 67 books; that the remote
  answers at once after it; that a second start reads nothing (the
  storage keeping some 20 KB); how the box, its bar and the rows with
  authors look; which of his books come out as one row that should be
  two, or two that should be one - the log names every book read.

## Zip 08 (on top of zip 07): the covers and the grid; a curly quote is a plain one; 0.0.7's log written up

NO PACKAGE CHANGE.

Files: README.md, CLAUDE.md, notes/webOS.md, app/appinfo.json,
app/js/version.js, app/js/probe.js, app/css/reader.css, src/Covers.ts
(new), src/Books.ts, Library.ts, Shelf.ts, tools/check.js.
- THE LOG OF 0.0.7 (00:05), "straight back in" (00:09), his screenshot
  (00:10) and how a screen is grabbed: notes/webOS.md 9e.
- Shelf.ts: a typographic quote is the plain one in the keys and in
  the order ("Foundation's Edge", two rows on his TV). "Unknown" is
  left alone - "Open".
- Books.ts: a book's details now hold WHERE ITS COVER LIES (offset,
  bytes, size once inflated, stored or deflated) - one call of 30
  bytes more while the book is open (4 calls a book with a cover). A
  cover that does not lie right in the book is no cover. readAt,
  CallFailed and coverPlace are Covers.ts's too; keepCoverPlace takes
  a place found later.
- Covers.ts: ONE COVER AT A TIME, in the order the library asks (the
  screen's first). From the kept ones (IndexedDB "reader" / "covers",
  by server id + path + size + modified) with no call; else read by
  /book (512 KiB a call; 12 MiB at most in the book, 24 MiB inflated),
  inflated when deflated, taken for what its first bytes say (JPEG,
  PNG, GIF, WebP - else no cover), decoded by the engine from a blob:
  address, drawn on a canvas of 444 x 666 at most (the double cover
  space - never larger than the picture), written as JPEG 0.86, kept,
  shown from a blob: address. A book whose details 0.0.7 kept without
  a place: its directory and the cover's local header first (2 calls),
  the place then kept. A cover that cannot be shown is kept as "none".
  A call's failure: again in a minute. No IndexedDB: said once, made
  again each start. Kept covers of books no longer listed are
  forgotten once every paired BookManager has listed. NOT the player's
  way (/slice in an <img>): a picture of another origin closes the
  canvas, and 67 full-size covers are too much to hold.
- Library.ts: THE GRID (ui-design-1 3.1 - 3.7, 3.9, 3.10): 8 columns,
  a cover's space 222 x 333, 16 between and round; the frame round the
  chosen cover (a shadow in the gap); the grid scrolled just enough
  for the chosen cover by a key, not by the pointer's hover; the wheel
  a row, 33 / 34 two rows; a made cover (title, author, one of eight
  colours by the title) until the picture has come and where there is
  none; "Unavailable" over a dark shade; the time HH:MM:SS left of
  Menu. A cover's element is kept while its book is as it was;
  pictures are in the page only within 4 rows of what shows. The log's
  lines and the version are off this screen.
- The probe's "Forget everything kept" forgets the covers too.
  tools/check.js looks for OffscreenCanvas, createImageBitmap and
  Blob.arrayBuffer().
- SEEN HERE (Chrome 158 headless, two bookmanagerd 0.0.74 - 30 and 47
  books): `npm run check` all right. A first start: the box, then the
  grid, the first cover framed, covers coming one by one - 46 read and
  made small at 34 ms each; JPEG and PNG, stored and deflated, a 4000
  x 6000 PNG, a wide one fitted inside its space; a JPEG that is
  nonsense ("the engine cannot show it") and an SVG ("not a JPEG ...")
  as made covers. A second start: "65 from the kept ones, 0 read" at
  0.3 s. THE TV'S STATE AFTER 0.0.7 (details kept without places, no
  covers kept, every /book call 60 ms late): no box, the titles on
  colours at once, the arrows moving the frame while covers came, 63
  covers in 15 s (255 ms each), 65 places kept after. No database: one
  line, then all read (32 ms each). Down x3, Right x2: the grid 448
  down, the frame whole at the screen's foot; to the last row and back
  up to Menu. The pointer over the cut third row: chosen, nothing
  moved; the wheel: one row; a key after it: the grid follows again;
  click: the book's box; held: its menu. A server killed: 43 covers
  under "Unavailable", "(43 unavailable)"; back: none. The curly
  "Foundation's Edge" and the straight one: one cover. `npm run pack`
  made com.epubunum.reader_0.0.8_all.ipk.
- NOT KNOWN UNTIL THE TV (notes/webOS.md 9f): whether a packaged app
  there has IndexedDB and keeps it (the log says: "NO PLACE TO KEEP
  THEM", or at the SECOND start "N from the kept ones, 0 read"); that
  its engine decodes a blob: picture and gives the canvas back; how
  long a cover takes (the log's "ms each" - 67 covers, the first time
  or every time); how the grid looks and moves there - the size of a
  cover from the sofa, the frame, the made covers, a held arrow.

## Zip 09 (on top of zip 08): a book opens on its page at its kept place; 0.0.8's log written up

NO PACKAGE CHANGE.

Files: README.md, CLAUDE.md, notes/webOS.md, app/appinfo.json,
app/js/version.js, app/js/probe.js, app/css/reader.css, src/Book.ts
(new), Page.ts (new), Sound.ts (new), src/Epub.ts, Library.ts,
MenuBox.ts, main.ts, tools/check.js.
- THE LOG OF 0.0.8 (00:33) and his words: notes/webOS.md 9f; "Later".
- Epub.ts: the rest of ReaderVega's, as it is - a chapter's XHTML as
  blocks (chapterBlocks), a media overlay's clips (overlayClipsFromBytes
  - the quick way, the byte way, the old parser), the contents
  (readContents: EPUB 3's nav, EPUB 2's NCX), audioType; the package
  has its `chapters`, `navPath`, `ncxPath` again; the archive its
  `lastTimes`.
- Book.ts: ReaderVega's Book, nearly whole. Changed: what is kept is
  localStorage's ("readerPlaces", "readerOpened" - checked when read);
  `open` takes a SliceFor OR NULL (null: no audio file is looked for,
  no autoplay - the book is always paused); a call's failure while a
  chapter is read is a problem said ("could not be read from its
  BookManager just now ... Back, and open it again"), not the next
  chapter tried. Everything of the sound is in it and asleep.
- Sound.ts: ReaderVega's Sound as the book sees it, with nothing
  behind it.
- Page.ts: the page (ReaderVega's Page in HTML): one element a block,
  one a word, one a part of a word; the lit word, its sentence, the
  cursor's bar - only what changes is touched; the text moved by a
  transform so the lit word's line is 0.35 down, else the cursor's
  block 0.2 down; "Opening <title>" / "Reading <chapter>" in a box
  after 0.4 s; the chapter's name top right; the foot (ui-design-2
  3c0): title - authors, the percentage, the time, a line for how far.
  Keys: Up / Down Book.move, Left / Right Book.sentence, 33 / 34
  Book.go, OK the page's menu, Back closes (the place is kept at every
  step and at the close). The wheel moves the text by hand; a click
  does nothing.
- MenuBox.ts: openPageMenu - the book's title, Settings, About, Exit
  (the rows of reader-menu.md's Page that can do something yet).
  Library.ts: OK on a cover opens it (one that cannot be opened says
  why); the book's menu's Open book the same.
- The probe's "Forget everything kept" forgets the places too.
- SEEN HERE (Chrome 158 headless, two bookmanagerd 0.0.74, a read-along
  test book of 5 chapters): `npm run check` all right. OK on the first
  cover: the first chapter that is read aloud, its heading under the
  cursor's bar; Down: the first word of the next paragraph lit, its
  sentence shaded; Right x2, Left: the sentences; Down x6: the lit
  line a third down, the text 563 px up; a br, an em, an entity, a
  smaller heading, a note set apart as they should be. Up past a
  chapter's top: the chapter before at its end; Down past its foot:
  the next. 34 x2: the chapter of 703 paragraphs - read and made in
  166 ms, 16 103 words drawn in 68 ms; Down held (120 repeats at 40
  ms): kept up; 700 at 10 ms: 17 ms a step, on into the next chapter;
  the book's end: stays. OK: the menu under the book's title; Back
  from it: the book. The wheel: 138 px; a click: nothing. Back: the
  library, the cover chosen; OK again: "its place kept", the same word
  lit; the same after the reader was started again. OK held, Open
  book: the same. The server killed, then 34: the problem's words at
  once, OK still the menu, Back the library. `npm run pack` made
  com.epubunum.reader_0.0.9_all.ipk.
- NOT KNOWN UNTIL THE TV (notes/webOS.md 9g): how long a book takes to
  open and a chapter to be read and drawn there (the log times each
  step) - one of his own word-by-word books has a SMIL of megabytes;
  whether a held arrow keeps up on a long chapter; whether the text's
  0.2 s move is smooth; the size of the letters from the sofa; that
  his own books' chapters, contents and notes come out right - built
  by Creator, none of them was read here.

## Zip 10 (on top of zip 09): the text size; 0.0.9's log written up

NO PACKAGE CHANGE.

Files: README.md, CLAUDE.md, notes/webOS.md, app/appinfo.json,
app/js/version.js, app/js/probe.js, app/css/reader.css, src/Page.ts,
src/MenuBox.ts.
- THE LOG OF 0.0.9 (01:11) and "Text is legible but size will help":
  notes/webOS.md 9g.
- MenuBox.ts: a row can hold a VALUE ("<  32 pt  >"): Left / Right on
  it step it, OK steps it up. The page's menu: Reading > first (reader-
  menu.md's order), its submenu Reading with Text size (its other rows
  when they can do something).
- Page.ts: the text size - the paragraph's px, one of 8 ... 48
  (ReaderVega's) and 54, 60, 68; kept ("readerTextSize") at each step,
  DRAWN 350 ms after the stepping rests (every word is laid out again:
  the log says how long), the reading kept where it is on the screen.
  The CSS's sizes are ems of it (at 32: ReaderVega's). And the text's
  end may come up to the reading line (0.7 of the window empty under
  it, ReaderVega's foot): in a short chapter the lit line sat lower.
- The probe's "Forget everything kept" forgets the text size too.
- SEEN HERE (Chrome 158 headless): `npm run check` all right. OK on a
  page: Reading, Settings, About, Exit; Reading: "Text size  <  32 pt
  >", "Left / Right: smaller / larger" under it; Right x3: 44 pt, the
  page drawn at 44 px with the lit word still at its line; OK: 48;
  Left x30: 8; Right x40: 68; Back, Back: the page; the steps at the
  new size; the size kept over a restart. The lit line 0.35 down in a
  short chapter too. `npm run pack` made
  com.epubunum.reader_0.0.10_all.ipk.
- NOT KNOWN UNTIL THE TV: which size he settles on, and how long the
  TV takes to lay a long chapter out again (1.5 s to draw 13 000 words
  the first time - 9g).

## Zip 11 (on top of zip 10): the sound and the lit word; one session per server

NO PACKAGE CHANGE.

Files: README.md, CLAUDE.md, notes/webOS.md, app/appinfo.json,
app/js/version.js, app/css/reader.css, src/Sound.ts, src/Link.ts,
Servers.ts, Book.ts, Page.ts, MenuBox.ts.
- Sound.ts: ReaderVega's Sound on the page's ONE <audio> element (the
  probe's): an address given, the seek made when the index is here,
  played after the seek (never the file's start first); a clip in the
  file loaded is a seek. THE TIME IS RECKONED BETWEEN THE ELEMENT'S 0.2
  s STEPS (looked at every 25 ms while it plays; from the moment a
  step is seen, by performance.now(), 0.25 s ahead at most). `moving`:
  sound is really coming (the page's "Starting the sound" until then).
  The log: "its index is here after N ms", "the first sound N ms after
  its address was given", each seek, pause, waiting, stalled, ERROR
  with its code - never an address.
- Link.ts: sliceUrl (12b: id, session, proof in the address).
  Servers.ts: sliceOf; AND ONE SESSION PER SERVER - a server that has
  proved and lists is asked /info (nothing of ours in it) every 10 s
  and its books by signed call every 20 s; it proves again when it
  does not answer, answers as another, or refuses its books (a pairing
  forgotten there is found so). Before: a proof - a NEW session -
  every 10 s; bookmanagerd keeps a caller's newest four used sessions
  (uServer.pas, LINK_SESSIONS_PER_CLIENT), so a playing book's /slice
  address would have been refused at its next seek within the minute.
- Book.ts: the audio's addresses found in one place (findAudio) and
  made anew on asking (renewAudio); a chapter that cannot be read from
  the server while the sound plays on stops the sound.
- Page.ts: a book is opened WITH its sound and plays by itself
  (ui-design-2 3a); "Starting the sound" in the page's box while
  asked and not moving; the text moves at once while playing (the CSS
  transition off); the server's session changed - the addresses made
  anew; a player's error - the book paused, the addresses made anew, a
  box "The sound stopped"; the page hidden while playing - paused.
- MenuBox.ts: the page's menu's first row Play / Pause, chosen at its
  opening, closing the menu.
- SEEN HERE (Chrome 158 headless, its media clock made to step by 0.2
  s; a spoken test book - a clip of 0.3 s a word): `npm run check` all
  right. OK on the cover: "sound: autoplay", the first sound 73 ms
  after the address; 21 words lit in 6 s, 0.28 - 0.30 s apart, each
  within 22 ms of its clip's start. OK: the menu, Pause chosen; OK:
  paused, the time still, the cursor's bar back; Down x2: the place
  moved, silent; OK, OK: plays from there. Right, Down while playing:
  a seek, played on. Over a chapter's end: "read on without a seek",
  the next chapter's words lit; Down at a chapter's foot: the next
  from its first clip. A seek 70 s after the only proof: played (no
  new session in between). The page hidden: paused, and still paused
  when shown; OK, OK: plays. An error on the element: "The sound
  stopped", the book paused, Play after it plays. A book opened at its
  kept place: "prepared at 154.20 s", plays from there. The book's
  end: "sound: the book's end", paused. The server restarted: "has
  given another session - the sound's addresses made anew". Back: the
  element's address taken away. `npm run pack` made
  com.epubunum.reader_0.0.11_all.ipk.
- NOT KNOWN UNTIL THE TV (notes/webOS.md 9h): EVERYTHING HEARD - that
  the lit word is with the voice there (the reckoning takes the
  element's stepped time to be true when it changes: if not, the words
  are evenly late - his eye and ear, then one number); how long the
  first sound of each of his books takes; a seek's second; a long
  chapter read while the sound plays on (the lit word behind for up to
  3.7 s, then caught up); the screen saver over a playing page; the
  sound when Home is pressed; that the one session holds through a
  long reading on his three servers (two of them older builds? - the
  log names a refusal).

## Zip 12 (on top of zip 11): a headset's Play / Pause tried; a book being copied waits; 0.0.11's log written up

NO PACKAGE CHANGE.

Files: README.md, CLAUDE.md, notes/webOS.md, app/appinfo.json,
app/js/version.js, src/Page.ts, src/Books.ts, src/Ui.ts.
- THE LOG OF 0.0.11 (03:15) and his words: notes/webOS.md 9h.
- Page.ts: PLAY / PAUSE FROM OUTSIDE THE MENU - the engine's media
  session asked for play, pause and stop (said in the log at the
  start: asked, or there is none); keys 415 (Play), 19 (Pause), 413
  (Stop), 179 (the web's Play/Pause) taken whatever is on top of the
  page. Each asking is a log line with the way it came. A TRY: his
  headset's button gave the page no key in 0.0.11, and nothing of
  LG's says the media session gets it.
- Books.ts: a book that was NOT WHOLE when last read waits until the
  server has listed it with the same size and date for 25 s; any other
  changed book is read at once as before.
- Ui.ts: KEY's PLAY, PAUSE, STOP, PLAY_PAUSE.
- SEEN HERE (Chrome 158 headless): `npm run check` all right. The
  start's line "the engine's media session is asked for play, pause,
  stop". On a playing page: 179 pauses, 179 plays, 19 pauses (again:
  stays), 415 plays (again: stays), 413 pauses - with the page's menu
  open too. A file growing every 6 s for a minute, then whole: read
  once at first ("not a ZIP"), NOT AT ALL while it grew, and once
  after it had been whole for the wait - its title then. `npm run
  pack` made com.epubunum.reader_0.0.12_all.ipk.
- NOT KNOWN UNTIL THE TV (notes/webOS.md 9i): whether the headset's
  button comes at all - the log's line at the press, or none.

## Zip 13 (on top of zip 12): the page's menu - Contents, Highlighting, Settings > Controls; menus that scroll

NO PACKAGE CHANGE.

Files: README.md, CLAUDE.md, notes/webOS.md, app/appinfo.json,
app/js/version.js, app/js/probe.js, app/css/reader.css, src/MenuBox.ts,
src/Page.ts.
- "Headset play/pause work" (03:50): notes/webOS.md 9i.
- MenuBox.ts: A MENU SCROLLS - 11 rows show; with more the list moves
  just enough to keep the chosen row in view, the wheel a row; a row
  has its own key where words may repeat, a level (set in), and a
  value's row can be FADED by another row's value (its steps then do
  nothing). The page's menu, reader-menu.md's order: Play / Pause,
  Contents > (not in a book without contents), Reading >, Highlighting
  >, Settings >, About, Exit. CONTENTS: every entry, set in by its
  level, the one being read chosen ("here") in the middle of what
  shows; OK goes there (Book.goTo) and closes both menus.
  HIGHLIGHTING: Highlight, Highlight type, Highlight word - the last
  two faint with Word or Off. SETTINGS > CONTROLS: what each key does
  in the library and on a page (11 rows, read not chosen; the rule
  above keeps it true).
- Page.ts: WHAT IS LIT. Highlight Sentence (as it was), Phrase (the
  sentence's words between two words ending in a comma, semicolon,
  colon or dash - a closing quote may follow), Word (the word alone,
  in its colour), Off (nothing; the page still follows). Highlight
  type Trailing: the shading stops at the word. Highlight word Off:
  the word not in its own colour (the class "nolit" on the text). Kept
  ("readerHighlight", checked when read), shown at once behind the
  menu. The probe's "Forget everything kept" forgets it.
- SEEN HERE (Chrome 158 headless, a spoken test book of 41 contents
  entries): `npm run check` all right. The page's menu: Pause,
  Contents, Reading, Highlighting, Settings, About, Exit. Contents: 41
  rows, the entry being read chosen in the middle; Down to the last,
  Up to the first: the chosen row always whole in the list's window;
  the wheel a row; OK on "Chapter 9": both menus closed, chapter 9
  read aloud; Contents again: "here" at Chapter 9. Highlighting:
  Sentence / All / On as the page was; Phrase: fewer words shaded;
  Trailing: only up to the word; the word Off: no colour of its own;
  Word: nothing shaded, the two rows under it faint and their steps
  nothing; Off: nothing lit, the page still moving. Controls: its 11
  rows whole in the box, from the library's menu and the page's. The
  library's menus, Select library (Public still faint), a book's menu
  as before. `npm run pack` made com.epubunum.reader_0.0.13_all.ipk.
- NOT KNOWN UNTIL THE TV: how his own books' contents read (27 - 37
  entries, Creator's levels); a held arrow down a long contents list;
  whether the highlighting's change can be SEEN behind the menu's
  shade - the menu's box lies over the middle of the page and the
  shade is dark: if not, his to say (the box could stand aside, or
  the shade lighten, while Highlighting is open).

## Zip 14 (on top of zip 13): Bedtime and Recall; the screen saver test; a copying book waits longer; two logs written up

NO PACKAGE CHANGE.

Files: README.md, CLAUDE.md, notes/webOS.md, app/appinfo.json,
app/js/version.js, app/js/probe.js, app/css/reader.css, src/Awake.ts
(new), src/Bedtime.ts (new), src/Book.ts, Books.ts, MenuBox.ts,
Page.ts, Sound.ts.
- THE LOGS OF 0.0.12 (the night) AND 0.0.13, the screen saver's 30
  minutes, LG's words on it: notes/webOS.md 9j.
- Bedtime.ts: the bookmarks as the Delphi reader's since 0.0.708 - the
  current one moved by a press less than 2 minutes after it was BEGUN,
  else a new one; the newest 20 of a book, by its identity
  ("readerBedMarks", checked when read; 40 books' kept); Bedtime chosen
  resets the book's and begins with no current one.
- Page.ts: READING MODE (never kept). Bedtime: every key on the page -
  arrows, Back, 33 / 34, a headset's or a remote's 19 / 415 / 413 /
  179, the pointer's click - is only a mark; OK waits for its coming
  up (a mark at the place it came DOWN), HELD 700 ms it is the menu
  and no mark; Bedtime chosen plays the book when it is paused; the
  top left says "Bedtime - marked HH:MM:SS". Recall: Book.goTo to the
  mark's chapter and text, played. THE SCREEN SAVER TEST: Colour - a
  frame of 8 px round the screen while a book plays, a degree of hue a
  second; Video - Sound.useVideo at a book's opening.
- Sound.ts: the one element may be a <video> the size of the screen
  under everything (class "soundvideo"); the other kind's element is
  let go first; an element let go is no longer listened to.
- Awake.ts: the test's value, kept ("readerAwakeTest").
- MenuBox.ts: Reading > Reading mode > Normal, Learning (faint: not in
  this version), Bedtime, Recall - N bookmarks > its list (time,
  chapter). IN BEDTIME THE MENU IS Reading mode, About, Exit. Settings
  > Screen saver test (a value's row). Controls: 14 rows that can be
  chosen (so the list scrolls) and do nothing; Bedtime's keys in it.
- Book.ts: identityNow, placeNow (the text and clip being read).
  Books.ts: a book that was not whole waits 25 s of unchanged listing,
  then 50, 100 ... 300 s each time it is still not whole.
- The probe's "Forget everything kept" forgets the bookmarks and the
  test.
- SEEN HERE (Chrome 158 headless, the page's clock moved on by
  script): `npm run check` all right. Reading mode's list, Down from
  Normal skipping Learning; Bedtime chosen: playing, "Bedtime" top
  left. Down, Right, Back, 33: the page still open, still playing, the
  place not moved, ONE bookmark moved four times; key 19: still
  playing, the same bookmark moved; 2 minutes later key 415: a second
  bookmark; a short OK: a third, no menu; OK held with its repeats:
  the menu (Reading mode, About, Exit), no bookmark, and its coming up
  none either; Back from the menu: Bedtime goes on; a click: a mark.
  Recall: four rows, the newest first, time and chapter; the oldest
  chosen: the sound 11 s back, playing, Bedtime still on. Normal
  chosen: key 19 pauses again, Back closes the book. The book opened
  again: Normal, Recall still "4 bookmarks". THE TEST: Colour - the
  frame shown while playing, its colour moving, gone when paused;
  Video (set from the page's Settings, the book opened again): "the
  player is a <video> element", the sound and the lit word as before,
  pause and play; Off: an <audio> again. `npm run pack` made
  com.epubunum.reader_0.0.14_all.ipk.
- NOT KNOWN UNTIL THE TV (notes/webOS.md 9k): whether either try keeps
  the screen saver away - and whether his TV's player plays the sound
  through a <video> element at all; whether OK held is told from a
  short OK on his remote in Bedtime, and found half asleep; a night's
  bookmarks and the morning's Recall.

## Zip 15 (on top of zip 14): a handover - notes only

NO PACKAGE CHANGE. No code changed: the version's number only.

Files: CLAUDE.md, app/appinfo.json, app/js/version.js.
- The owner, 17:05: "OK, write session handover".
- This file: "Where it stands" written anew as a handover (the app by
  its files, what is kept, what the TV has said, what he is in the
  middle of, how he works); the test rig of zips 12 - 14 and that the
  scripts are a session's own; "Open" brought up to date (which copy
  is opened, Bedtime's top-left words, Bedtime starting a paused book,
  Learning, the speed, the first sound as seen).
- NOT KNOWN UNTIL THE TV: nothing new - 0.0.15 is 0.0.14 with another
  number; zip 14's list stands.

## Zip 16 (on top of zip 15): the screen saver test's Silent video; 0.0.15's log written up

NO PACKAGE CHANGE.

Files: README.md, CLAUDE.md, notes/webOS.md, app/appinfo.json,
app/js/version.js, app/css/reader.css, app/media/awake.mp4 (new),
src/Awake.ts, MenuBox.ts, Page.ts.
- THE LOG OF 0.0.15 and his words (18:29): Colour and Video both
  failed; the <video> element plays the .m4b; the sound went on under
  the screen saver; the volume's keys never reach the page -
  notes/webOS.md 9l.
- Awake.ts: a fourth try, SILENT VIDEO - app/media/awake.mp4 (the
  ffmpeg line is in Awake.ts's head), a muted looping <video> the size
  of the screen, the page's bottom-most child, played while a book
  plays, paused while it is paused, hidden when no book is open; its
  events in the log ("awake: the silent video ..."; the loop's wrap
  said once). With any try on, "awake: N minutes without a key or the
  pointer ... the screen saver is due" once, while a book plays.
- Page.ts: awake() drives it; watchIdle. reader.css: .page has
  z-index 0 (its own stack), .awakevideo under its text. MenuBox.ts:
  the row's words.
- SEEN HERE (Chrome 158 headless, bookmanagerd 0.0.74, a two-chapter
  spoken test book): `npm run check` all right. Silent video: "the
  player is a <audio> element", the video playing beside it (both
  clocks moving, video 1920 wide, muted, under the page); key 19 pauses
  both, 415 plays both; Back: the video gone with the page; the book
  opened again: one video, playing; the loop said once in 35 s; the
  page's clock moved 31 minutes on: the "due" line once; the page the
  same to the eye (looked at). Off: one <audio>; Video: one <video>;
  Colour: the frame - as before.
- NOT KNOWN UNTIL THE TV (notes/webOS.md 9m): whether the screen saver
  stays away; whether the TV lets the book's sound play on beside a
  second media element; whether the volume's keys reset the TV's 30
  minutes.

## Zip 17 (on top of zip 16): the silent video waits for the sound and is asked again; 0.0.16's log written up

NO PACKAGE CHANGE.

Files: CLAUDE.md, notes/webOS.md, app/appinfo.json, app/js/version.js,
src/Awake.ts, src/Page.ts.
- THE LOG OF 0.0.16 (notes/webOS.md 9n): the silent video was paused
  90 ms after the book's <audio> was given its address, its play() cut
  short (AbortError), and 0.0.16 gave it up - NO FRAME PLAYED; the
  screen saver came as due ("the screen saver is due" was right to the
  minute). Something of the TV's hid the page 6.7 s at 19:18:53.
- Page.ts: the video is asked to play only while the book's sound
  PLAYS (Sound.current.playing), not while it loads. Awake.ts: a play
  cut short is asked again 10 s on; a pause not the reader's is said
  "NOT BY THE READER" and played again; five of them a book and it is
  given up.
- A NUMBER NOT DELIVERED BEFORE: none - the encoding work of 19:05 (a
  decoder that honours a chapter's declared encoding, Windows-1252 when
  it is plainly not UTF-8, strict UTF-8) was DROPPED when his chapter
  proved to hold U+FFFD itself; strict UTF-8 is a hardening for later,
  at his word.
- SEEN HERE (Chrome 158 headless, bookmanagerd 0.0.74): `npm run
  check` all right; the video plays after the first sound; with an
  init script pausing the video 90 ms after any <audio>.load() (the
  TV as 0.0.16 saw it) the video still plays (it starts after); the
  video paused from outside six times: "NOT BY THE READER (n of 5)",
  played again each time, the fifth given up; key 19 / 415 pause and
  play both.
- NOT KNOWN UNTIL THE TV (notes/webOS.md 9o): whether the TV lets the
  video play beside the book's sound at all; whether a playing video
  keeps the screen saver away.

## Zip 18 (on top of zip 17): THE SCREEN SAVER TEST OUT - every try failed

NO PACKAGE CHANGE. DELETED: src/Awake.ts, app/media/awake.mp4 (and the
folder app/media) - a zip cannot delete; he is told to.

Files: README.md, CLAUDE.md, notes/webOS.md, app/appinfo.json,
app/js/version.js, app/css/reader.css, src/MenuBox.ts, Page.ts,
Sound.ts.
- THE LOG OF 0.0.17 (notes/webOS.md 9p): the silent video started
  once the book's sound played - and 6 ms later the TV paused the
  book's sound ("paused by the system"), the reader followed, the
  video was paused with it. With 0.0.16's (the <audio> loading paused
  the video) the TV's one player at a time is seen both ways round:
  the newest takes it. The owner, 21:33, to taking the test out: "y".
- Out: Settings > Screen saver test, the frame (Colour), the sound's
  <video> (Video - Sound.ts is zip 12's again, to the byte), the
  silent video, the "screen saver is due" line, their CSS. The
  reader is as zip 13 had it in these.
- SEEN HERE (Chrome 158 headless, bookmanagerd 0.0.74): `npm run
  check` all right; Settings: Controls, Send the log to a computer,
  The probe; a book opened with "readerAwakeTest" still kept as
  "Silent video": one <audio>, playing, no video, no "awake:" line.
- NOT KNOWN UNTIL THE TV: nothing new - the reader as before the
  test.

## Zip 19 (on top of zip 18): KEEP THE SCREEN ON - a second of video every 28 minutes

NO PACKAGE CHANGE.

Files: README.md, CLAUDE.md, notes/webOS.md, app/appinfo.json,
app/js/version.js, app/css/reader.css, app/media/screen.mp4 (new),
src/ScreenOn.ts (new), src/MenuBox.ts, Page.ts, app/js/probe.js (its
Forget forgets "readerKeepScreen").
- The owner, 21:44: "what if every 29 mins we played 1 second
  (possibly less) of full screen video?"; 21:48: "We can add it as a
  feature specific to LG TVs that once every 30 you get a brief
  refresh". LG: the count is reset when full-screen playback starts
  (notes/webOS.md 9q). He asked whether a video of the screen could be
  made on the fly: not needed - the video is the page's colour UNDER
  its text, the screen the same (looked at here).
- ScreenOn.ts: the steps in its head; "readerKeepScreen" (Off by
  default). Page.ts lends it the page, the lit word, pause and play;
  show() looks at each change (a sentence's end is the lit word ending
  in . ! ? or an ellipsis, closing marks after, giving way). MenuBox:
  Settings > Keep the screen on (Off / On). reader.css: .page z-index
  0 again, .screenvideo.
- He asked (21:52): "Could we fake user interaction?" - a page's own
  key event never leaves the page; LG has no call (9q). And: an OLED's
  timeout is "a few minutes" - 28 minutes is for his LCD; "Later".
- SEEN HERE (Chrome 158 headless, bookmanagerd 0.0.74, a book of
  sentences, the page's clock moved on by script): `npm run check` all
  right; On: 29 minutes on, the refresh at "dog." giving way - the
  book paused, the video playing 43 - 103 ms later, let go after 1 s,
  the book again from the next word ("the", not lost): THE GAP 1.4 s;
  21 minutes later none; 29 minutes later the second; the screen the
  same while the video played (looked at); Off set from the menu: none
  at 40 minutes; the row: "< Off >" with its words.
- NOT KNOWN UNTIL THE TV: whether a 1 s video resets the TV's count;
  the gap there (the TV may make the sound come from the server
  again); whether the screen shows anything of the video.

## Zip 20 (on top of zip 19): Keep the screen on tuned - On by default, the pause at a sentence's end, a test row; the settings asked

NO PACKAGE CHANGE.

Files: README.md, CLAUDE.md, notes/webOS.md, app/appinfo.json,
app/js/version.js, src/ScreenOn.ts, Book.ts, MenuBox.ts, Page.ts, Tv.ts,
main.ts.
- 0.0.19 RAN AND WORKED (notes/webOS.md 9r): three refreshes in 84
  minutes, no screen saver; gaps 2.5 / 1.6 / 1.7 s; the sentence's end
  never found (Creator's full stop is after the word's tag).
- The owner, 23:37: "On by default / A temp menu option that will
  trigger the video interrupt. When triggered it should calculate the
  next available video point and replace the clock temporarily with a
  countdown in seconds returning to clock after it's done. / The video
  is in-reader only. If not reading then screen saver as normal. / Add
  the rest too".
- ScreenOn.ts: On unless set Off. A refresh due (or the test): Book.
  nextSentenceEnd finds, within 20 s ahead, the end of the next clip
  whose page word ends a sentence (Page.endsSentence: the whole word -
  the full stop drawn in it - or the last word of its block); the book
  is paused when the sound's clock passes that end + 0.08 s (a look
  every 0.1 s; none found: in 20 s); paused or closed meanwhile: no
  refresh (the screen saver as always). The test (screenTest): a paused
  book played first, then the same, the clock "Refresh in N s" /
  "Refreshing", then the clock. The log gives the sound's time and the
  pause's.
- MenuBox: the page's menu > Test the screen refresh (after
  Highlighting; FOR THE MAKING). The Settings row's words.
- Tv.ts askScreenSettings (main.ts, not waited for): getSystemSettings
  for "general", "option", "picture" without keys (LG's page has that
  case; no key of the timeout is written down): the keys' names, and
  the values of those named like the screen, saver, timeout, standby,
  sleep, energy, power. Only logged.
- appinfo.json "screenSaverProperties": {"preferredType": 2} (LG: OLED
  TVs of webOS 5.0 and later only - their timeout 30 minutes, the UI
  dimmed meanwhile; an LCD's 30 already).
- NOT DONE - "load the video before pausing": the video given its
  address while the book plays may itself pause the book (9n: the
  <audio> given its address paused the video), mid-sentence, before the
  refresh; and the slow start was the first time only (1331 ms, then
  445 / 468). Told him.
- SEEN HERE (Chrome 158 headless, bookmanagerd 0.0.74, a book in
  Creator's way - the full stop after the word's tag): `npm run check`
  all right; nothing kept: On; the menu's row: "Refresh in 1 s",
  "Refreshing", the clock again; four tests: the next sentence's end
  found (0.6 - 2.7 s ahead), the pause 0.0 - 0.1 s past it, the book
  again from the next sentence's first word, the gap 1.1 s (once, the
  first test after an opening, it played again from the word before the
  sentence's last - not seen again in four); paused at 29 minutes: none;
  a key, then 29 minutes on: the refresh at a sentence's end.
- NOT KNOWN UNTIL THE TV: the gap there and where it falls; what the
  settings service answers; anything of preferredType on an LCD.
- AND A HANDOVER (the owner, 23:45: "May as well do handover as
  well"): "Where it stands" written anew (the evening's screen saver
  work, what the TV has said, what waits for him, how he works),
  "Next" put in order (0.0.20's log, Bedtime's night, the library),
  "Owed" (the supporters' shelf for Epubunum's supporter-packs.md).

## Zip 21 (on top of zip 20): the refresh's video hidden under the page (the grey differed)

NO PACKAGE CHANGE.

Files: README.md, CLAUDE.md, notes/webOS.md, app/appinfo.json,
app/js/version.js, app/css/reader.css (a comment), src/ScreenOn.ts,
MenuBox.ts.
- The owner, 23:52, of zip 20's test row: "The test shows the
  background colour change - it's noticable but not a show-stopper.
  Could we possibly make the colour the same as background?" - the TV's
  picture processing, not the value (notes/webOS.md 9t).
- ScreenOn.ts refreshVideo / stepRefreshVideo ("readerRefreshVideo",
  Hidden by default): Hidden - the video the body's first child (under
  the page's stack, its background over it); Shown - the page's
  bottom-most child (as before). The log says which. MenuBox: Settings
  > Refresh video (FOR THE MAKING).
- SEEN HERE (Chrome 158 headless): `npm run check` all right; the test
  row with Hidden: the video playing in the BODY, the gap 1.1 s; the
  row set Shown: the video in the page, the gap 1.1 s; the Settings
  row "< Hidden >" with its words (looked at).
- NOT KNOWN UNTIL THE TV: whether a hidden video resets the screen
  saver's count (a 35-minute run); whether the grey is then unseen.

## Zip 22 (on top of zip 21): logcatch keeps the last log; the night and the settings' refusal written up

NO PACKAGE CHANGE.

Files: README.md, CLAUDE.md, notes/webOS.md, .gitignore, tools/
logcatch.js, app/appinfo.json, app/js/version.js.
- The owner, 09:37 - 09:39 (2026-12-14): "Full night without
  screensaver - next test is hidden video"; "it created a new log when
  I switched on TV this morning - bye,bye overnight log as no rotation".
- logcatch.js keepLast: before a new start's log is written, the
  reader.txt there is moved to logs/reader-<its "started:" time,
  YYYY-MM-DD_hh-mm-ss>.txt (the file's own time if no such line; -2,
  -3 ... if the name is taken), the newest 50 kept; said in the window.
  .gitignore: logs/.
- notes/webOS.md 9u: the night (0.0.20, no screen saver, its log lost);
  the settings service "Access denied" for all three categories - the
  timeout cannot be read: the 28 minutes stay; askScreenSettings to come
  OUT with the test row.
- SEEN HERE: `npm run check` all right; logcatch on a port, three
  starts POSTed (at=0, then a later line each): logs/ held the first two
  by their start times, reader.txt the third whole.
- NOT KNOWN UNTIL HIS COMPUTER RUNS IT: nothing new (Node's own
  rename / mkdir on Windows).

## Zip 23 (on top of zip 22): Refresh length - is a frame or two enough?

NO PACKAGE CHANGE.

Files: README.md, CLAUDE.md, notes/webOS.md, app/appinfo.json,
app/js/version.js, src/ScreenOn.ts, MenuBox.ts.
- The owner, 09:57: "Actually there is one other thing to test here.
  Making the hidden video shorter. We know one sec works but what about
  a frame or two?" - notes/webOS.md 9v. He was told to install it only
  after the hidden-video run (begun 09:53:45, its verdict about 10:26).
- ScreenOn.ts refreshLength / stepRefreshLength ("readerRefreshLength",
  '1 s' unless set; 1 s, 0.5 s, 0.2 s, 2 frames); countFrames: frames
  counted by requestVideoFrameCallback where the engine has it (a
  callback of an earlier refresh not counted - refreshNo), "2 frames"
  ended at the second counted, 80 ms at the most; end() logs the
  engine's getVideoPlaybackQuality count and the count. MenuBox:
  Settings > Refresh length (FOR THE MAKING).
- SEEN HERE (Chrome 158 headless): `npm run check` all right (the
  callback felt for, not assumed: Chromium 68 clean); 1 s: the gap 1.1
  s, 26 frames counted; 0.5 s: 0.6 s, 13; 2 frames, three in a run: 2
  counted each, let go 19 - 34 ms after the start, the gap 0.10 s (a
  first try counted an earlier refresh's frames too - mended by
  refreshNo, then seen right).
- NOT KNOWN UNTIL THE TV: whether 2 frames (or 0.2, 0.5 s) still resets
  the count; the gap there (its start 0.45 - 1.3 s).

## Zip 24 (on top of zip 23): the pause just into the next sentence (the last word was played again); the hidden video written up

NO PACKAGE CHANGE.

Files: CLAUDE.md, notes/webOS.md, app/appinfo.json, app/js/version.js,
src/ScreenOn.ts, Book.ts, Page.ts.
- 0.0.22's log (notes/webOS.md 9w): THE HIDDEN VIDEO RESET THE COUNT
  (no screen saver past 10:23:34; "All good"); the sentence's end found;
  the reading went on from the sentence's last word again (the silence
  between sentences).
- Book.nextSentenceEnd -> nextSentencePause: the next sentence's first
  clip's start + 0.15 s (the clip after the sentence's last, in the
  same file, starting within 3 s of its end); else the last clip's end
  + 0.08 s. ScreenOn.ts: PAST_END_S gone - the pause is Book's; the log
  "the next sentence ends: the pause in N s".
- SEEN HERE (Chrome 158 headless, a book with 0.6 s of silence after
  each sentence): three tests - paused 0.02 - 0.03 s past the moment,
  the reading on from the next sentence's first word (or the next
  paragraph's - a block's last word counts as a sentence's end), none
  played again; the gap 1.1 s.
- NOT KNOWN UNTIL THE TV: the same there (0.15 s into the word - the
  TV's clock steps 0.2 s, its reckoning between).

## Zip 25 (on top of zip 24): Keep the screen on settled - 80 ms, hidden, on from the next sentence by its clip; the rows for the making out

NO PACKAGE CHANGE.

Files: README.md, CLAUDE.md, notes/webOS.md, app/appinfo.json,
app/js/version.js, app/js/probe.js, app/css/reader.css (a comment),
src/ScreenOn.ts, Book.ts, Page.ts, MenuBox.ts, Tv.ts, main.ts.
- 0.0.24's log (notes/webOS.md 9x): "2 frames was OK" - 80 ms of
  hidden video reset the count; the TV counts no frames (its own
  plane); the reading went on a word late.
- ScreenOn.ts: PLAY_MS 80; the video always the body's first child
  (hidden); OUT: Refresh video, Refresh length, the frame counting.
  MenuBox: their rows OUT. probe.js's Forget forgets their keys
  ("readerRefreshVideo", "readerRefreshLength" - left on his TV).
  Tv.ts askScreenSettings OUT (refused, 9u), main.ts's call with it.
- Book.nextSentencePause -> {at, next}: in the silence after the
  sentence's last clip (its end + 0.15 s, but before the next clip's
  start - 0.02 s; no silence: at its end), next = the next sentence's
  first clip; Book.resumeAt(index) plays from it (startClip). Page lends
  it: resumeClip kept from nextEnd, used by resume.
- STILL FOR THE MAKING: the page's menu > Test the screen refresh - out
  when he says the resume is right on the TV.
- SEEN HERE (Chrome 158 headless, the book with silences): `npm run
  check` all right; the video in the BODY; three tests: paused in the
  silence (16.05 s after a sentence ending 15.90; 22.65 after 22.50; at
  a paragraph's end with no silence, at the end), on from the next
  sentence's first clip (c0w45 at 16.50, c0w63 at 23.10, c0w25), let
  go after 81 ms, THE GAP 0.20 s.
- NOT KNOWN UNTIL THE TV: the same there; the gap (its video's start
  0.45 - 1.1 s).

## Zip 26 (on top of zip 25): one sentence rule - Epubunum's, and "I.F." not an end; the test row out

NO PACKAGE CHANGE.

Files: README.md, CLAUDE.md, app/appinfo.json, app/js/version.js,
src/Sentence.ts (new), Book.ts, Page.ts, MenuBox.ts, ScreenOn.ts.
- The owner, 2026-12-14 15:03: "There is a small issue with sentence
  split ... throughout his transfer to I.F. to American government ....
  This does a sentence split at I.F. which is a made-up acronym ...
  Other than that the hidden screen saving pause works well" (0.0.25,
  run to 12:35); 15:08, of Android: "Same problem". Epubunum's
  EpubEndsSentence (lib/Epub.Layout.pas) has 14 abbreviations and
  initials, not "I.F."; THIS READER HAD NEITHER (".", "!", "?" only - it
  split at "Mr." and "J." where the others do not).
- Sentence.ts endsSentence(word, next): EpubEndsSentence to the letter
  (closers passed over, the 14 abbreviations, an opening quote before
  one, an initial) AND: a full stop with a lower-case word after it ends
  nothing (owed to Epubunum - "Owed").
- Book.makeSentences asks it (the clip's text and what follows it, the
  next clip's); Book.nextSentencePause takes a sentence's last clip from
  the sentences (makeSentences') - Page.endsSentence and its own pattern
  OUT: ONE RULE for Left / Right, the sentence's shading and Keep the
  screen on.
- OUT: the page's menu > Test the screen refresh, its countdown
  (Page.clockWords), ScreenOn's test.
- SEEN HERE: `npm run check` all right; endsSentence, 15 cases (I.F.
  before "to" / "The", Mr., a curly-quoted Mr., J., "etc. and",
  "dog." with a curly quote, "?" before "he", "1990." before "2",
  U.S.A. before "then") - right; Chrome 158 headless, a book of
  "throughout his transfer to I.F. to American government. Next came
  Mr. Smith." (its full stops after the words' tags): Right went to the
  next sentence's start past "I.F." and "Mr."; a refresh at 29 minutes
  paused after "government." (not at "I.F.") and went on from "Next",
  the gap 0.20 s; the built reader holds no "Test the screen refresh".
- NOT KNOWN UNTIL THE TV: nothing new - the same rule.

Last number used: 26
