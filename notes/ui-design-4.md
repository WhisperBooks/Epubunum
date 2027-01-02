# The readers' UI, part 4 of 4: where each reader stands, not decided, BookManager's own window (sections 7, 8, 9)

Part of `notes/ui-design.md` - split by its sections on 2026-12-08
(zip 760: it had passed 128 KB). The note's rules, the marks (DECIDED /
BUILT / PROPOSED / OPEN) and which part holds which section are in
`notes/ui-design.md`. A section keeps its number: "ui-design 6" is
section 6 wherever it is. EACH PART STAYS 64 KB OR LESS
(tools/project_check.py); one that would pass it is split again.

## 7. Where each reader stands (2026-12-03; rows of 2026-12-04 to 2026-12-08 added)

THE ORDER (DECIDED, the owner 2026-12-06 19:18: "We do need to apply
ui-design after devices have passed basic functionality checks"): a
device first passes the basic check (link 2: paired, its BookManagers'
books listed, a book opened and played); then this table's column for
it is gone through as a checklist, the "not run" rows first, and every
difference mended. THE BASIC CHECK, 2026-12-06: the Shield PASSED
(paired with link 2 at 19:04, 53 books - the Mac mini's, the Pi's, its
own; the sound start mended in 702); the Pixel 10a PASSED ("Good");
MONSTER (Windows) and the Mac PASSED (690 - 700); the Steam Deck and
every SteamOS build are on 0.0.700 (the owner 21:09 - updated from 0.0.667,
which took an offer into Books beside the program but did not list it in
Downloaded: TO SEE on 0.0.700). 2026-12-07: the Fire TV Stick (Fire OS
7, the 32-bit build) PASSED on 0.0.737 (pairing, listing, opening,
closing). 2026-12-08: THE iPAD PASSED on 0.0.756 - 757 (Bonjour finds both
BookManagers - the Mac's since 757; paired with both, the Pi by the link
site's ticket; "All 54 now"; a book plays from both servers; Public). Its
column WAITS FOR THE APPLE TV (the owner 15:59: "iOS will be a chore. May
as well wait for AppleTV to be available again and do them all at once").

| | Delphi desktop | Big Picture / Deck | Android, iOS | Apple TV | Vega |
|---|---|---|---|---|---|
| The menus, one set of tables; Look and Feel; Books folders in Settings; no Back rows; Reading (6; 0.0.728 - 734) | 0.0.734; ran in 0.0.737 ("fine") | 0.0.734; ran in 0.0.737 ("fine") | the Fire TV Stick 0.0.737 (the basic check); the iPad 0.0.757 - a book closed by the Library row; not gone through | OWED (reader-menu.json) | OWED (reader-menu.json) |
| A tap beside a box / Back from a row's page = its caller (6; 0.0.729) | 0.0.729, not run | 0.0.729, not run | the iPad 0.0.757: NO - a tap beside closes everything (a fault, 6); Android not run | OWED | OWED |
| "Closing book" (3a; 0.0.735) | 0.0.735, not run | 0.0.735, not run | SEEN: the Fire TV Stick 0.0.737 (1.7 s) | not checked | not checked |
| Covers one by one, updated where they are (3; 0.0.736 - 737) | 0.0.737 | 0.0.737 (seen 14:10: "Far nicer") | SEEN: the Fire TV Stick 0.0.737; the iPad 0.0.757 | not checked | not checked |
| Settings > Controls (3d) | the keyboard's page / the pad's (0.0.621 - 635, seen) | the pad's (seen) | WRONG on a touch build - the keyboard's page (the iPad 2026-12-08); PARKED (8) | its remote | its remote |
| An iPad keyboard | - | - | NO KEY REACHES THE READER (FMX on iOS; the iPad 2026-12-08) - PARKED (8) | - | - |
| BookManager found by Bonjour, its address asked on every interface (5; 0.0.757) | - (UDP) | - (UDP) | iOS: SEEN 0.0.757 ("All 54 now" - the iPad, cabled to the Mac) | TO CHECK (its own browse) | - |
| A reader and BookManager on one Mac share UDP 47820 (0.0.738 - 739) | SEEN the Mac 0.0.740 ("fixed") | the Mac: the same | - | - | - |
| Reading modes: Normal / Learning / Bedtime / Recall; Library order into Settings (6b) | 0.0.705, not run | built from 0.0.705; the Steam builds are 0.0.700 ("bedtime not being important there" - the owner 21:09) | 0.0.705 - the Shield SEEN 2026-12-07 night (Recall found the place); 0.0.708 bookmarks changed, not run | not built (and maybe never - 6b) | not built (and maybe never - 6b) |
| Themes, table-driven (3b2) | part 1 0.0.714, Colour e-ink 0.0.719, part 2 0.0.720 - not run | part 1 0.0.714, not run | part 1 0.0.714; the iPad 0.0.757: "Themes seemed to work" (2026-12-08) | not built (reader-themes.json to follow; reader-menu.json's DARK is THEME) | not built (the same) |
| Screen preview - Mono / Colour e-ink (3b2; "debug" only - everyone in 0.0.715 - 0.0.716; the library too 0.0.716; debug by About's Build x 7, 0.0.717) | 0.0.713, not run | 0.0.713, not run | 0.0.713, not run | not wanted (a testing aid) | not wanted (a testing aid) |
| Settings > Battery logging - a line a minute to logs/battery.log ("debug" only, never kept; 6, About; 0.0.764) | - (Android only) | - (Android only) | Android: the Boox 0.0.764 SEEN 2026-12-09 17:20 (a line a minute, the off line at the close; its CURRENT_AVERAGE not given); iOS - not built | not wanted (a testing aid) | not wanted (a testing aid) |
| The menus framed on e-ink - the e-ink themes (6; 0.0.768) | 0.0.768, not compiled | 0.0.768, not compiled | Android 0.0.768 SEEN 2026-12-11 (the Boox) | OWED (reader-themes.json's eInk) | OWED (the same) |
| The touch bar's buttons in the theme's colours (6; 0.0.767) | - (no touch bar) | - (no touch bar) | Android 0.0.767 SEEN 2026-12-11 (the Boox) | - (their own bars) | - (their own bars) |
| Follow reading - Scroll / Page turns (6; 0.0.766; a whole line at the foot 0.0.769) | 0.0.766, not compiled | 0.0.766, not compiled | Android 0.0.768 SEEN 2026-12-11 (the foot cut - 769) | OWED (reader-menu.json's FOLLOW) | OWED (the same) |
| Network while reading - Paused / On (6; 0.0.772) | 0.0.772, not compiled | 0.0.772, not compiled | 0.0.772, not compiled | OWED (reader-menu.json's NET_READING) | OWED (the same) |
| A TV remote's Back in the library asks Exit? Yes / No (0.0.835) | - (no remote) | - (no remote) | Android TV: 0.0.835, not compiled | - (Apple's Back is the system's) | - (theirs to decide) |
| "Select library" is "Library" (6; 0.0.827) | 0.0.827, not compiled | 0.0.827, not compiled | 0.0.827, not compiled | OWED (reader-menu.json's LINK, revision 36) | OWED (the same; the webOS reader too) |
| Highlight Off (6; 0.0.765) | 0.0.765, not compiled | 0.0.765, not compiled | 0.0.765, not compiled | OWED (reader-menu.json's HIGHLIGHT) | OWED (the same) |
| The cache's copy waits for the sound (3a.4) | 0.0.702; heard, not asked for 0.0.810, not run | the same | 0.0.702 (seen: the Shield); heard 0.0.810, not run | TO CHECK | TO CHECK |
| Audiobooks | `notes/ui-audio-only.md` 8 | the same | the same | the same | the same |
| A streamed book's pictures and chapters never waited for (3a.6; 0.0.812) | 0.0.812, not run | 0.0.812, not run | 0.0.812, not run | TO CHECK | TO CHECK |
| "Opening the sound" with its Cancel, the window never waiting (3a.5; 0.0.810 - 811) | 0.0.811, not run | 0.0.811, not run | 0.0.811, not run | TO CHECK | TO CHECK |
| No limit (1.1) | 0.0.558 | 0.0.558 | 0.0.558 | not checked | not checked |
| All of a library's books (1.2) | 0.0.561 | 0.0.561 | 0.0.561, not run | no files kept | no files kept |
| Files looked for (2.1) | 0.0.563 (seen) | 0.0.563, not run | yes | no files kept | no files kept |
| Grid scrolls (3.1) | 0.0.559 | 0.0.559 | yes | yes | yes |
| 8 columns by shape (3.2) | 0.0.559 | 0.0.559 | no - by width | no - 5, fixed | no - 6, fixed |
| Current book double (3.3) | yes | yes | yes | no - every cover one size | no - every cover one size |
| Library bar (3.10) | 0.0.562 | no bar - the menu; title line 0.0.644 | title line with Menu | its own header | its own header |
| Names Private / Public / Downloaded, title "<name> - <n> Books" (1, 3.7) | 0.0.644 | 0.0.644 | 0.0.644, not run | OWED | OWED |
| Author by one key (3.8) | 0.0.642 | 0.0.642 | 0.0.642, not run | not checked | not checked |
| One cover across editions (1.6a) | 0.0.643 | 0.0.643 | 0.0.643, not run | OWED (three copies of every book) | not checked |
| Code-only pairing (5.3) | 0.0.639 (seen: the Mac's and the Pi's BookManager) | 0.0.639 | 0.0.639, not run | OWED | OWED |
| What it remembers (3e) | all of 3e | all of 3e | all of 3e | TO CHECK | TO CHECK |
| First start: Public, dark (1) | 0.0.653 | 0.0.653 | Public since 0.0.471; dark 0.0.653 | OWED (check) | OWED (check) |
| "Library : " before the title; Private's line "From your own server (if installed)" (1) | 0.0.653 | 0.0.653 | 0.0.653 | OWED | OWED |
| A BookManager shown by its nick (9.3) | 0.0.650 | 0.0.650 | 0.0.650, not run | OWED | OWED |
| The time at the library's top (3.10) | no (a window: the system's clock) | 0.0.647 (seen: Steam Deck) | no (the system's clock) | OWED | OWED |
| The page's foot: title / author, time (3c0) | title / author 0.0.647 | 0.0.647 | title / author 0.0.647 | OWED | OWED |
| Progress box 80 % wide; "Getting books from <its own name>" (1; 3) | 0.0.649 | 0.0.649 | 0.0.649 | not checked | not checked |
| This book: Download / Remove (6) | 0.0.648 + 651 (not seen) | 0.0.648 + 651 (648 seen: no mark - mended in 651) | since 0.0.588 | n/a (keeps no files) | n/a (keeps no files) |
| Choice waits for a pairing (1.5) | 0.0.560 | 0.0.560 | 0.0.560, not run | not checked | not checked |
| Downloaded never Cached (3.6) | 0.0.664 | 0.0.664 (seen) | 0.0.664, not run | n/a (keeps no files) | n/a (keeps no files) |
| No tooltips but a window's mouse (3.11) | a window keeps them | 0.0.667 (not seen - 3.11) | 0.0.667 | not checked | not checked |
| A swipe / drag scrolls the library (3.12) | 0.0.665 (the mouse drags) | 0.0.665 | yes (touch builds) | no touch screen | no touch screen |
| A cover always chosen: the book just read, a new library's first (3.5) | 0.0.689 | 0.0.689 | 0.0.689 | TO CHECK | TO CHECK |
| No book open behind the library (3.13) | 0.0.687 | 0.0.687 | 0.0.687 | TO CHECK | TO CHECK |
| A box over the window takes the pad and the keys (3) | 0.0.678 | 0.0.678 (the Deck's report) | 0.0.678 | not checked | not checked |
| Storage page: places on, Other drives, two limits, order (3 Storage 2 - 3, 8) | 0.0.676 (seen) | 0.0.676 | iOS one place; Android 0.0.669 | OWED: one place, Cache up to, Clear the cache | OWED: the same |
| Downloads where the places say; Download to, the last place first (3 Storage 4 - 5) | 0.0.677 - 683 (seen) | 0.0.683 | iOS one place; Android its own Download to (its zip) | n/a | n/a |
| A book on any place removable; Move to... (3 Storage 4, 6) | 0.0.684 - 686 (684 seen) | 0.0.686 | iOS one place; Android its zip | n/a | n/a |
| Cached copies where the places say; checked before use (3 Storage 5, 11) | 0.0.679; 0.0.669 | the same | the same, not run | TO CHECK | TO CHECK |
| An empty library is left (4) | 0.0.680 | 0.0.680 | 0.0.680 | OWED | OWED |
| Last address watched; Look on this network (5) | 0.0.671 - 673 (seen: MONSTER) | 0.0.673 | 0.0.673 (iOS too) | OWED | OWED |
| Link panel: a row per BookManager (5) | 0.0.675 (seen) | 0.0.675 | 0.0.675 | OWED | OWED |
| An address checked before it is taken (5) | 0.0.691, not run | 0.0.691 | 0.0.691 | no box | OWED (its address panel) |
| Proof before anything is sent; link 1 refused, "needs updating" (5) | 0.0.690, not run | 0.0.690 | 0.0.690, not run | OWED (link 2) | OWED (link 2) |
| Streams from BookManager | yes (0.0.567 and bookmanagerd 0.0.20, seen) | not run | yes | yes | yes |
| Streams from Public | yes | yes | yes | yes | yes |

"Not checked" means this note's writer has not read that reader's code
against the rule - do so before relying on the cell.

## 8. Not decided

- Audiobooks: `notes/ui-audio-only.md` 9 (what needs work), 10 (to decide).
- The menus (section 6).
- Download book and the remote library's view (1.6).
- Where BookManager's Account... belongs (9.2).
- The list of offered books taken (5).
- Reading modes (6b): which devices keep Bedtime besides the TVs ("more
  suitable for TV-based builds"); the default mode's name - Normal or "Reading" (the
  owner's word, 20:40); a real long press on the pads and keys. (The
  2 minutes and the 12: answered 2026-12-07, 6b - 20 kept, the current
  bookmark moved within 2 minutes; 0.0.708.)
- Themes (3b2): part 3 only - an e-ink device found, when the Boox comes
  (the owner 2026-12-08 16:05: it "may arrive tomorrow (or day after)").
- PARKED - iOS'S OWN CONTROLS (the owner 2026-12-08 15:57: "Park - the
  iOS ecosystem has very specific UI control requirements anyway"; with
  the Apple TV's work, 15:59): (a) THE CONTROLS PAGE ON A TOUCH BUILD -
  offered 15:49: a touch page (a tap opens a book, a hold its menu, a
  drag scrolls; the bar at the foot; a tap beside a box closes it), and
  / or Controls left out on touch builds as Exit is on iOS; today it is
  the keyboard's page there ("Controls menu mesed up - needs some
  thought though anyway"). (b) AN iPAD KEYBOARD: no key reaches the
  reader ("No keyboard at all") - FMX on iOS takes a hardware keyboard's
  keys only into a focused text box; the way found, nothing built:
  UIKit's pressesBegan:withEvent: on FMX's view by raw objc calls, then
  every key of the table, the keyboard's Controls page when a key was
  used last, and Cmd+. (Apple's Esc where a keyboard has none) as Menu.
  The owner's keyboard has a Home key where Esc would be (iPadOS keeps
  it); iPadOS can make Caps Lock an Escape meanwhile.
- Reading modes on the iPad: not tried until its UI is sorted (the owner
  2026-12-08 16:02).
- (The cache's size: DECIDED 12:40 - 3, "Storage - a general rule".)

**Offered, not answered** (gathered 2026-12-05 from CLAUDE.md's "Next",
where they were the only record - the owner's to take up or drop):

- COLLECTIONS, a library in folders (the owner 2027-01-02 12:52; notes only so
  far): tiles for Public's Books, Plays and Children. DECIDED 12:54: a library's
  setting "Show folders", on for Public, off for private libraries at first.
  The rest is in notes/collections.md.
- THE WORDS OF A BOOKMANAGER THAT HAS NOT PROVED THE PAIRING (zip 690, the
  writer's - 5): "paired - checking / could not be checked / not
  answering" in the link panel, "<name> could not be checked" in an empty
  Private library.
- PAIRING BY THE LIBRARY'S CODE (zip 821, the writer's - 5's last entry;
  the digits' layout is decided, zip 822: cells across): a phone's own
  number pad for it; OK = Pair, or OK = the next cell and Pair after the
  last; the list's rows' words ("paired - not on the network" /
  "away" - its title is decided, 5: Private library); Forget it for
  a library that IS on the network; a paired row chosen opening its
  library, not only asking it again.
- A SETTINGS VERSION and a "Reset settings" row: a changed default never
  reaches an old settings file (the Deck kept an old Highlight word).
- "BACK TO WHERE I WAS" after a jump (Contents, a chapter, Find) - a free
  key (Insert / Delete) and a pad's?
- A MOUSE'S DRAG still moves the page WHILE PLAYING (the wheel does not
  since 0.0.609 - 3c's "Stop this UNLESS the player is paused").
- LEARN TO READ'S "say it again" has no key since 0.0.607 (R went); its
  click on a word was kept.
- A windowed desktop's Ctrl+O / Ctrl+F / F3 / Ctrl+Plus / Minus are kept
  as its menu bar's - whether they stay.
- A desktop PREPARING BOOKS in the background as a phone does (the
  first opening then quick).
- THE SHIELD: the page menu's Download book shown faint (omit_off - "valid
  for some Android devices"): left out instead (6, "No faded rows").
- A touch build's library emptied by Show unavailable books says nothing
  of the books hidden (4).
- A touch build's "Getting books" words, the Cached library's labels and
  the spinner on a phone / TV - to see when Android is next built.
- A remote's or the system's Back in the submenus (the stack, 6) on
  Android.
- THE TV'S HOME SCREEN: the books being read as a row there, as the Apple
  TV's Top Shelf ("Continue reading": a cover, the title, a link that
  opens the book at its place) - Android TV / Google TV by the TV
  Provider's channel; Fire TV only through the shared "Recommended By
  Your Apps" row; Vega has none for a book app (CLAUDE.md "Next" 3 has
  what was read of Amazon's and Android's pages).
- EVERY PAGE REACHABLE (3c's OPEN): Up at a chapter's top = the chapter
  before (ReaderVega's rule, its zip 21) - in the Delphi reader and
  ReaderTVOS.
- The link site's pages (link.epubunum.com): to be made simpler (the
  owner 15:49: "That web page still needs simplifying but that can come a
  little later") - after 0.0.639's one press, still a sign-in by mailed
  link first and the whole "Your installations" page around "Yes, add
  it". OPEN. Zip 763 (the owner 2026-12-09 09:03: "The link site should
  have the code at the top of the page (it actually needs a complete
  re-design later)"): signed in, the page begins with the code's box
  (the title band only before signing in) - BUILT, not seen; THE
  COMPLETE REDESIGN still OPEN.
- The phones' and TVs' columns (3.2) and the look's settings and
  defaults (3b).
- Whether a desktop window takes the page-and-menu layout the phones and
  Big Picture have, in place of the menu bar, the reading bar and the
  contents panel beside the page.
- How the library is drawn with hundreds of books: today every cover is
  loaded when the library is drawn; not measured.
- THE SYSTEM DRIVE AS A PLACE (Windows' C:) - asked 2026-12-05 14:34 (3,
  Storage 2).
- THE READER LISTS ALL ITS BOOKS TO BOOKMANAGER (offered 2026-12-06
  17:28, after "no books listed - they're in a folder on an external
  drive"): the reader's link serves its own Books folder only, so
  BookManager's Reader tab misses the books in the other storage places
  and the folders chosen, and Send all new could send them again.
- AN UNAVAILABLE BOOK'S THIS BOOK naming its server ("On Mac mini - not
  on the network now") (5). ANSWERED 2026-12-29: Technical details (5).

## 9. BookManager's own window (the Delphi program)

Not a reader, but its UI goes here too (the owner, 2026-12-04 15:46: "All
UI changes belong in notes/ui-design.md").

1. **The Library tab** - DECIDED 2026-12-04 13:51 ("Some machines have
   limited drive space ... allow Delphi Manager to add extra library
   locations ... remote storage to add space and more books"). A sixth
   tab, between Reader and Progress: the folders whose books the paired
   readers read - the folder Books Made fetches to first (changed there,
   not removable here), then those added (a drive, a share of another
   computer); each with its count of books when the tab is shown, or
   "cannot be read now"; Add folder..., Remove (the files stay), Count
   again. A folder in the library already, or inside one, is not added.
   BUILT 0.0.640, SEEN on the Mac mini (/Volumes/SN770/Books, 30 books,
   streamed to MONSTER). bookmanagerd (the Pi) has the same in its admin
   program's Library tab. The Reader tab (sending books to a device)
   offers the books of EVERY library folder since 0.0.700 (the owner
   2026-12-06 17:35: "Still no books listed ... They're not in the
   standard place as a book library folder has been added" - it offered
   the fetch folder's only), newest first; a folder that cannot be read
   now is left out. BUILT 0.0.700, not compiled. Both tabs count, list
   and send only what the server lists (zip 749, book-server.md 4.24):
   no name that begins with a dot, no file that is a link. Settings
   that cannot be written: the status line says so, and that it is
   tried again every half minute (zip 751).
2. **Account...** (the link site) is on the EpubBuilder row of the
   Creator tab - since 0.0.636 it is also what lets READERS pair by
   ticket, so its place there misleads (the owner asked "The account
   button is on the Builder page - that one?"). OPEN: where it belongs.
3. **The name readers show it by - a nickname** (DECIDED 2026-12-04
   21:52 - 22:07, the owner: "it would be better if you could name the
   server(s) ... both BookManager and the headless fpc server" / "There
   is no need to rename a server. This is only the displayed name, it's
   nickname which need have no internal relation to anything ... The
   server should just advertise itself as AKA e.g. "Bedroom server".
   This nickname can default to the current default but be changed by
   the user" / "This then allows the server to have a friendly name when
   shown to the user"): the Library tab's first row - "Shown to readers
   as:", the name (its own, "BookManager on <machine>", until one is
   given), Set - at once (the next announcement, every 2 s). The
   machine's own name, or nothing, takes the nick away. Readers show it
   wherever they name a BookManager ("Getting books from Bedroom
   server", the library's words). BUILT 0.0.650 (649 had renamed the
   NAME, from the next start - taken back). bookmanagerd (fpcBookManager
   delivery 21): its admin program's "The name readers see / Rename"
   became "Shown to readers as / Set" - it sets the nick, no question, no
   pairing lost; delivery 22: `--nick NAME` / `--no-nick` on its command
   line. Not compiled.
4. **bookmanagerd's command line** (the headless BookManager - its only
   UI besides the admin program; DECIDED 2026-12-04 22:42, the owner: "I
   would like to deamonize the fpc server now. Once converted to a demon
   bookmanagerd with no arguments should display a list of options
   available for configuration one of which should be --server which
   will start daemon-mode. It should be possible to use further config
   switches to alter the configuration of a running daemon. There should
   also be system-friendly server auto-start as found with most server
   applications"): `bookmanagerd` alone lists the options; `--server`
   serves; `--status` says whether it runs and how; every option that
   changes a setting (`--add-folder`, `--remove-folder`, `--nick`,
   `--no-nick`, `--code-pairing on|off`, `--admin-token`,
   `--no-admin-token`, `--activate` / `--label`, `--name`; `--port` from
   the next start) tells the server running on the same computer, which
   takes it at once - else the file, for its next start; asked as
   another user than the running server's, it refuses and names that
   user. `sudo bookmanagerd --install-service [--user NAME]` /
   `--uninstall-service`: a systemd service started with the computer
   (Linux; Windows and macOS not yet - asked). BUILT fpcBookManager
   delivery 23, not compiled.
5. **The box with a pairing code: one at a time** (zip 659, the code
   review of 2026-12-05 - not the owner's words). A device that asks to
   pair (`/pair`, no token needed) opens "A device asks to pair with this
   BookManager ... Type this code on the device"; while that box is open
   a second asking opens no other, and the server tells of a code still
   good at most every 10 s. The status line still shows the code each
   time it is told. BUILT 0.0.659, not compiled.
6. **The version in the window's caption** (DECIDED 2026-12-06 15:47 -
   the owner: "Can you stick the version number in the caption of
   BookManager - the Log tab doesn't log anything"): "BookManager
   0.0.693" - the build at a glance. BUILT 0.0.693, not compiled.
7. **The Log tab: BookManager's own log, and Creator's** (DECIDED
   2026-12-06 15:50 - offered three ways after "the Log tab doesn't log
   anything" (until then it was Creator's log alone, empty with no
   Creator), the owner chose "1"): BookManager's own debug log lines as
   the file has them - those since the start when the window opens, then
   each second's - and, while a Creator is connected, its lines with
   "Creator: " before each, in one list; the last 5000 kept; the tab's
   name stays "Log". BUILT 0.0.694, not compiled.
8. **macOS keeping BookManager off the network is said in its window**
   (offered 2026-12-05 after 13:31; DECIDED 2026-12-06 17:29 - the owner,
   after the second time ("No route to host, no books listed"): "OK, fix
   manager"): a call to a device that announces itself failing with
   "No route to host" (Socket Error # 65) on a Mac - the Local Network
   permission missing, often after a new build - shows "Blocked by macOS:
   Local Network permission (see below)" in the device's row (Reader tab;
   Creator's the same) and in the status line "macOS is keeping
   BookManager off your network: System Settings > Privacy & Security >
   Local Network > BookManager on (after a new build: off, then on
   again), then start BookManager again." Only on a Mac. BUILT 0.0.699,
   not compiled. A PAIRING THAT DID NOT START for it says the same
   ("Pairing did not start: macOS is keeping ...") - 0.0.701 (the owner
   2026-12-06 18:48: the Shield's pairing "Socket Error # 65 No route to
   host" after the Steam deploy's new build).
