# The readers' UI, part 3 of 4: pairing with BookManager, the menus, reading modes (sections 5, 6, 6b)

Part of `notes/ui-design.md` - split by its sections on 2026-12-08
(zip 760: it had passed 128 KB). The note's rules, the marks (DECIDED /
BUILT / PROPOSED / OPEN) and which part holds which section are in
`notes/ui-design.md`. A section keeps its number: "ui-design 6" is
section 6 wherever it is. EACH PART STAYS 64 KB OR LESS
(tools/project_check.py); one that would pass it is split again.

## 5. Pairing with BookManager

What exists (Link-protocol 6 and 6a): a 6-digit code, shown on one side
and typed on the other.

1. **The panel names the BookManagers it hears and says where the
   pairing is asked from.** BUILT 0.0.560: BookManager's Reader tab; for
   a BookManager server with no window, its admin program's Devices tab.
   The code to type there is then shown on the reader.
2. **A reader that pairs closes the panel by itself** and shows
   BookManager's library. BUILT.
3. CODE-ONLY LINKING - DECIDED (the owner, 2026-12-04 01:07 - 01:15:
   "one last thing that it would be wise to get working before the other
   platforms are modified to match"): one code shown by the reader and
   entered at link.epubunum.com pairs it with every BookManager of the
   account (Link-protocol 6b; the proposal fpcBookManager's
   notes/code-only.md). The site's code is the FIRST way in; the 6-digit
   code the second. Signing out of the site forgets the tokens paired by
   ticket. Tested against both BookManagers (the Pi's takes tickets
   already; the Delphi one since 0.0.636). Desktops first, then the
   other readers.
   BUILT 0.0.638 (the Delphi reader, not run yet): Select library >
   BookManager with no BookManager paired at all opens "Pair with
   BookManager" - the site's code and address (Open in browser on a
   desktop), "Pair with a 6-digit code", Cancel; in an account it says
   so (Pair with a 6-digit code / Done). Settings > "Sign out of the
   link site" (only while in an account, or holding a pairing got
   through it): Sign out / Keep. The pairing by ticket: the next zip.
   0.0.639 (the owner 13:09 - 13:15: "very confusing that there are two
   link options"; "The link site should just have button to Pair the
   reader"): ONE WAY ON THE PANEL - the site's code with Open in browser
   and Cancel; in an account "Looking for your BookManagers ... closes by
   itself" with Close; "Pair at BookManager instead" (the 6-digit code)
   ONLY when the site cannot be reached. The site: Open in browser lands
   on "Add this program? ... Yes, add it" - one press. Paired by ticket,
   the panel closes and BookManager is the library shown.

- **A BookManager whose announcements never arrive is still reached**
  (zip 671 - the owner's MONSTER, 2026-12-05 13:00: "The unavailable
  server (see faded books) is Pi5 - why no link code?" - they were the
  Mac's, which MONSTER never heard by UDP; its address answered by TCP):
  every reader keeps where each paired BookManager was last reached and
  asks it there all the time (Link-protocol 4). BUILT 0.0.671, not seen.
  AN ADDRESS IS CHECKED BEFORE IT IS TAKEN (DECIDED 2026-12-06 15:04 -
  the owner, of a mistyped "192.1668.1.164" kept from before 673 and
  asked every 2 s: "I shouldn't be able to type an invalid IP address and
  have it continue"; the rules: Link-protocol 4, point 2). BUILT 0.0.691
  (Delphi readers, not compiled): one kept in the settings that is not an
  address is forgotten at the start, and never asked. A reader with a box
  to type an address in (ReaderVega's address panel - OWED there) refuses
  a bad one in the box, saying why, and keeps the box open.
  To find one the first time: 0.0.671 - 0.0.672 put the iPad's Address...
  (the SYSTEM'S dialog) on every reader - the owner 13:21: "This dialog
  goes directly against all UI-design rules". DECIDED (his choice of two,
  13:2x): **Look on this network** - a row of the link panel on EVERY
  reader (the iPhone / iPad too: "Same as the others"), nothing typed;
  every address of the device's networks asked for BookManager (about 10
  s), its progress and what it found in the panel's own words ("Looking
  on this network: 120 of 254 addresses asked - found Mac mini at
  192.168.1.164"), Stop looking while it runs; a paired one found comes
  back by itself, one not paired is paired as any heard. **No system
  dialog in a reader, ever** - every question is the readers' own box.
  BUILT 0.0.673; SEEN WORKING 13:32 on MONSTER (it found the Mac at .70
  and .164, the Pi at .128 and .130).
- **THE LINK PANEL: A ROW PER BOOKMANAGER, ITS STATE THE VALUE, NO TEXT**
  (DECIDED 2026-12-05 13:33 - the owner, of 673's panel of paragraphs:
  "That UI is UGLY"; "y" to this layout). Titled **Private library**:
  - a row per BookManager - heard now, or paired and not heard - by its
    nick, else its name without "BookManager on"; the value its state:
    "paired - 27 books" (of all its libraries; "paired - no library (no
    card)" when it has none - BUILT IN ZIP 854, notes/Link-libraries.md 8,
    which has the names a source is shown by), "paired - getting its books", "paired - not
    answering", "paired - not on the network", "not paired" ("not paired -
    pairing through your account" in one). One row a BookManager however
    many addresses it answers at;
  - **Look on this network** - its value the look's progress ("120 of
    254"), then "found 2" / "none found"; Stop looking while it runs;
  - **Done** - never faded: the panel's way out.
  NO BODY TEXT - only a phone's "Received: ..." while books are sent
  through the panel. Choosing a NOT PAIRED BookManager opens its own box,
  "Pair with <name>": in an account, it pairs by itself (Try again now;
  why it failed, when it did); else **Pair through the link site** (the
  site's code, its Cancel back to the panel) - and in both the 6-digit way
  in one paragraph (choose this device on BookManager's Reader tab, or a
  server's admin program). A paired one chosen is asked again. A pairing
  code that comes is its own box, "Pair with <name>": the code, Refuse,
  Cancel - nothing else. BUILT 0.0.675; SEEN 13:46 ("It just paired this
  time" - MONSTER with the Mac's BookManager). (The proposal of 13:0x it
  answered: every paired BookManager and its state, pairing only for one
  not paired - built so. Still PROPOSED, not answered: an unavailable
  book's This book names its server - "On Mac mini - not on the network
  now".)
- **A BookManager on a Mac needs macOS's Local Network permission**
  (SEEN 2026-12-05 13:31 - the Mac's BookManager logged "phone:
  192.168.1.63:47821: Socket Error # 65 No route to host"; its books faint
  on MONSTER though Look on this network found it): until System Settings
  > Privacy & Security > Local Network has BookManager on, it reaches no
  reader and its books are unavailable everywhere; given (13:46), it
  paired at once. A BookManager built on the Mac through PAServer may
  lose the permission at each build. What the readers show meanwhile:
  "paired - not answering". BookManager says so in its own window (9.8):
  BUILT 0.0.699.
- **"In touch with BookManager" only for a paired one** (zip 660, the
  code review of 2026-12-05 - not the owner's words): the link panel
  said so, and let Done be chosen, after ANY call that reached the
  reader - /info of anybody on the network too. Now after the first
  call that carries a good token. BUILT 0.0.660, not compiled.
- **Proof before anything is sent** (DECIDED 2026-12-05 10:26 - the
  owner: "nonce sounds good"; Link-protocol 12; 12a BUILT 0.0.690 in the
  Delphi readers, not compiled). A paired BookManager is sent nothing - no
  token, no call, no ticket - until it has proved the pairing at the
  address it was heard at; meanwhile its books are faint
  ("Unavailable"). What the user sees of it - PROPOSED by the writer,
  not answered (8): the link panel's row says "paired - checking" (for
  the moment the question takes), "paired - could not be checked" (no
  proof, a wrong one, another id - asked again every 10 s) or "paired -
  not answering" (the same) - never asked of the user. One of link 1 (an old BookManager,
  bookmanagerd before its link 2 delivery): REFUSED - DECIDED 2026-12-05
  10:32 (the owner chose "refuse" of the two offered; Link-protocol 12d),
  and 14:5x of zip 690 ("Refuse it now" - not a setting until bookmanagerd
  is done): "paired - needs updating" in the link panel; an empty Private
  library (desktop) says "No books from BookManager yet: <name> needs
  updating - it cannot prove that it is the BookManager this computer
  paired with, so nothing is sent to it." (and "<name> could not be
  checked - it did not prove ..." for the other); its books faint;
  nothing is sent to it - a ticket pairing with it is not tried either
  (the link panel's ticket note: "it speaks link 1 - needs updating").
  Code-only linking stays ONE step: the question "pair with the
  BookManager at <address>?" offered in the review (book-server.md 6.2)
  is not needed with 12c. ALSO 0.0.690: a BookManager is known by its ID
  first, then its name - a BookManager set up anew under an old name
  (another id) is not paired, and pairs again.
- **Books offered are taken without a question** (book-server.md 6.3):
  right for the owner's own BookManager; once 12 is built only a
  BookManager that proved the pairing can offer. OPEN whether a reader
  also lists what came ("3 books added from <name>").
- **THE LIBRARIES' LIST IS THE WAY IN; THE CODE IS ALWAYS THE LIBRARY'S,
  TYPED ON THE READER; THE LINK SITE IS AN EXTRA** (the owner 2026-12-19
  17:38, every installation taken off the link site on purpose and a
  PicoPanel beside the Shield: "I removed everything on link so I could
  only pair with panel" - "Should be able to pair"; 18:18, a Pi paired at
  last: "that worked but was a bit weird ... reader needs changing and
  some thought"; 18:21 "Yeah" to the library showing the code and it being
  typed on the reader, and "people may not want to use link site anyway -
  probably a premium option". PicoPanel's handoff 12 - 14, notes/
  picopanel.md). IT CHANGES 3 ABOVE: the site's code is no longer the
  first way in. BUILT 0.0.821, NOT COMPILED, NOT RUN:
  - Select library > BookManager with nothing of one to show opens
    **Private library** - the list of 675 - ALWAYS, also with none paired
    (638 - 820: the link site's box, with no way on from it in an account).
    Nothing is asked of the link site, and the reader is not made known to
    it, until its row is chosen.
  - The list: the BookManagers' rows as before; **Look on this network**;
    **Sign in to pair them all** (value link.epubunum.com; only while this
    reader is in no account) - the site's code box of 638, its Cancel back
    to the list; **Done**. With no library heard and none paired it says
    so above the rows: "No library is heard on this network yet. Is it
    switched on, and on the same network as this TV? It shows here by
    itself when it is."
  - TWO OF ONE NAME (a PicoPanel reset is a new BookManager with the nick
    given again - the owner 17:02: "So which one is Presto?"): each with
    the end of its id, "Presto (f204)" - as a PicoPanel's own name ends.
  - A row NOT PAIRED, chosen, is paired there and then: **Pair with
    <name>** says "Asking <name> to show its code...", then "<name> shows a
    code of 6 digits - on its screen, in its window or in its admin
    program." over THE CODE'S SIX CELLS ACROSS and two rows, **Pair**
    (selected: OK pairs) and **Back**.
    THE CELLS (DECIDED - the owner 2026-12-20 13:55, with the Shield's
    0.0.821 box, a row of the menu for each digit and four of its eight
    rows on the screen: "the pair layout is bad - it would work
    horizontally and the up/down/left/right keys could enter the code".
    BUILT 0.0.822, not compiled, not run): six framed cells in one line,
    three and three ("047 112"), each a number; the cursor's cell in the
    chosen row's colour with a mark over it and one under it - up, down.
    **Left / Right**: the cell (the first and the last are ends). **Up /
    Down**: its number, 9 and 0 next to each other. **OK**: Pair. **Back**:
    back to the list. A keyboard's digits and a remote's number keys type
    the cursor's cell and go on to the next; Backspace goes back a cell
    (on the first it is Back); the mouse's wheel is Up / Down. A FINGER (a
    phone, a tablet): a cell's upper half takes its number up, its lower
    half down - every cell has its marks there, there being no cursor to
    move. The cells are drawn in the box's picture area (as the colour
    pop-up's preview), not rows: nothing scrolls. A box made again by the
    network keeps its cursor and its digits; so does one whose library is
    not heard for a moment. A wrong code: "That is not the code <name>
    shows - look again." IN PLACE OF the text, and the digits as they
    were. Anything else: the library's own
    words, **Try again** (a new code), and in one sentence the other end's
    way (choose this device on BookManager's Reader tab - the code to type
    there then shows here, the box of 675 as it was). Paired, the panel
    closes by itself and BookManager is the library shown, as ever.
  - IN AN ACCOUNT a row chosen tries its ticket first ("pairing through
    your account", **Pair with a code instead**, **Try again now**) and
    goes on to the code BY ITSELF when the ticket is refused or the library
    takes none - no error first. A library whose own /info says it takes
    no tickets (a PicoPanel) is "not paired" in the list, never "pairing
    through your account".
  - A row PAIRED AND NOT ON THE NETWORK, chosen: its box - "<name> is
    paired with this TV, but is not on the network now. Is it switched on,
    and on the same network? / Forget it: the pairing ends and its books
    leave the library here. To read them again it is paired again." -
    **Look again**, **Forget it**, **Back**. (Until 821 nothing forgot one
    pairing: Books folders' Take it off took the books and kept the token.)
    A paired row that IS on the network is asked again, as before.
  - A PAIRING ENDED AT THE LIBRARY (a PicoPanel's "End it", its build 100
    - PicoPanel's handoff 18): the reader forgets it when the library's
    own proof says it holds none, and its row says **not paired - it ended
    our pairing**; chosen, it pairs again as any library not paired (a
    panel: by the code it shows). Never paired again by a ticket by
    itself. BUILT 0.0.828, not compiled. (Until 828 the row said "paired -
    could not be checked" and the reader asked again every 10 s.)
  - A PAIRING ASKED FROM THE OTHER END (675's box, "Pair with <name> - Type
    this code on <name>: NNN NNN"): <name> is the BookManager's NICK when
    it is heard and has one, as its row in the list (the owner 2026-12-20
    13:44, of "Pair with PicoPanel-08ea" for the panel the list calls
    ResTouch: "Note the non-nick name"). BUILT 0.0.824, not compiled.
  - 0.0.822 SEEN (the owner 2026-12-20 14:21, PicoPanel's handoff 15):
    "pairing is good now" - the cells across, the Shield and a panel.
  - 0.0.821 SEEN (the owner's screenshot, the Shield 2026-12-20 13:45): it
    compiles and runs; Private library > ResTouch (a Pi's panel) > its box
    asked for the code and showed the digits' rows.
    OFFERED, NOT ANSWERED (8): a phone's own number pad for the code; OK
    on a cell going on to the next and pairing after the last (as some
    TVs' PIN boxes) in place of OK = Pair; the rows' words of the
    handoff's table ("away", "its books"); Forget it on a row that is on
    the network too; a paired row chosen opening its library.
  - THE TITLE STAYS **Private library** (DECIDED - the owner 2026-12-19
    23:17, asked "Private library" or "Libraries", the handoff's word:
    "Private library"). As built; nothing to change.

## 6. The menus

**ONE DEFINITION** (DECIDED, the owner 2026-12-03: "It would be good if
we had some structured way to design the menu layout and actions"): the
tables of `tools/gen_reader_menu.py` - every row once, and each menu's
list of rows with their conditions. The script writes the Delphi
reader's unit (`uReaderMenu.pas`), `notes/reader-menu.md` (the menus as
they are BUILT - read that, not this section, for what is where) and
`notes/reader-menu.json` for the readers that are not Delphi. BUILT
0.0.581 with the menus as they were, nothing moved: the mechanism
first. A row is added, moved or taken out in the tables only.

- **"SELECT LIBRARY" IS "LIBRARY"** (DECIDED - the owner 2026-12-21 09:16:
  "On All Readers menus change the text for "Select library" to
  "Library""). BUILT 0.0.827 in the Delphi reader, not compiled: the
  library's menu's row (LINK - reader-menu.json's revision 36), the box it
  opens (its title), the empty library's and Books folders' row and their
  sentences ("the menu's Library", "File > Library..."), a desktop's
  library bar ("Library...") and File menu ("&Library..."), Settings >
  Controls ("Library - Tab / Select"). The page's menu on a phone has had
  a row "Library" since 585 (LIBRARY: from a page to the library): the two
  are never in one menu. OWED: ReaderTVOS, ReaderVega and the webOS
  reader, from the json. The notes before this entry, and the code's
  comments, say "Select library" still: the same row.

**The three states** (DECIDED): a menu is opened (1) in the library with
no book selected - ONLY AN EMPTY ONE since 0.0.689 (3.5: a library with
books always has a cover chosen), (2) in the library with a book selected, (3) in a
book. "(1) is a subset of (2) and should include no book-related
functionality" - so the library has one list and its book rows are
marked; the script refuses a book's row in state 1. "(3) has too many
options so some need to go into submenus" - NOT DONE: which rows go
where is the next thing to decide, and it will change.
BUILT 0.0.587 (not seen): the mechanism, and a FIRST CUT that is the
owner's to change - "Reading" (Highlight, Highlight type, Highlight
word, Learn to read) in a book's menu; "Settings" (Dark mode, Show
unavailable books and Book storage in the library only, Play in the
background on a phone / TV, Controls) in both. How a submenu behaves,
for every reader: its row shows an arrow; the box's title is the row's
words; its last row WAS Back (a finger has no Back button) - none since
0.0.734 ("No Back rows" below); the pad's B
/ Esc goes back to the menu on the row that opened it; the Menu button
closes everything; a menu opened anew always starts at its own rows; a
row's own page (Controls, say) comes back to the submenu it is in. A
submenu holds no submenu - but for ONE level since 0.0.730 (below).

**Submenus are a stack** (DECIDED, the owner 2026-12-03 09:10: "Submenus
should be stack-like - i.e. close one and the calling menu is visible"):
whatever closes a submenu - Back, B, Esc, the Menu button, a tap beside
the box, its Back row - shows the menu it was opened from, on the row
that opened it; closing THAT closes the menu. BUILT 0.0.588 (587 had the
Menu button and a tap beside close everything). Two levels deep since
0.0.730: **Settings > Look and Feel** (DECIDED, the owner 2026-12-07 13:32:
"New submenu Settings -> Look & Feel: Library Order, Columns, Current
Book Larger, Show Unavailable Books, Theme, Modify Theme, Screen Preview
(if in Debug Mode)"; "This applies to Steam too" - the one table, every
reader; named "Look and Feel" since 0.0.733 - the owner 13:39). BUILT
0.0.730 (0.0.737 ran on Windows, Linux / the Deck, the Fire TV Stick -
"fine", 2026-12-07; not gone through row by row): Settings is Look and Feel, Font (a book),
Storage (the library), Play in the background (touch), Sign out, Controls,
Books folders (0.0.731); in a book Look and Feel has only Theme, Modify Theme Colours and
Screen preview. Its Back is Settings, on its row. No deeper.
**No Back rows; Reading** (DECIDED, the owner 13:37 - 13:46: Settings,
Look and Feel, then "Remove Back from Storage, Select Library, This Book,
Highlighting, Combin reading menu options Speed, Text Size, Reading Mode
into a new menu option called Reading (no Back). These changes make nearly
all menus non-scrolling"): BUILT 0.0.731 - 734 (ran in 0.0.737, as above). No submenu, nor
Storage or Select library, has a Back row (Back, B, Esc, a tap beside).
A book's menu: (Play - a TV), (Back to the book - a phone), Contents,
**Reading >** (Speed, Text size, Reading mode), Highlighting >, (Library,
Download book - a phone), Settings, About, Exit - 6 rows on Steam, 7 on
a TV, 9 on a phone. Bedtime's menu keeps Reading mode at its top.
**A row's page too** (DECIDED, the owner 2026-12-07 13:28: "Back from
About should return to the calling menu (this is a general rule,
submenus should return to their caller)"): About, Books folders, Download
to and Remove the copy closed everything; BUILT 0.0.729, not run - their
Back (row, B, Esc, the system's) shows the menu again on their row, and a
tap beside any page does what its Back does. About from a desktop's menu
bar still closes. NOT SO ON THE iPAD (0.0.757, the owner 2026-12-08
16:02: "Tap beside box closes menu (but doesn't show caller)"): a fault,
not looked into - PadMenuClose sends a tap beside to PadPress(PAD_BACK),
which logs "pad: Back"; whether the tap reaches it there is for a log.
The Android phone runs the same code: looked at there first.

**The library with a book selected** (DECIDED 09:10): Open book, then
"This book" - a submenu of Download book, Remove the copy on this
device and Cover of this book (each only when it can be done; the
submenu's row left out when none can) - then the library's own rows.
BUILT 0.0.588, not seen.
**Technical details...** (DECIDED 2026-12-29 20:28, the owner: "Can we add a
new option to This Book -> Technical Details... This could also be an
option in the "unavailable" menu.... It will list the filesize, filetype and
location ... Possibly if only one location then just list it but if multiple
that becomes a sub-menu with all available locations and status"): This
book's last row, for every book - one that is unavailable too, which is
when it is wanted ("useful if you've forgotten where a book is"). File type;
File size; then Location and Status, or with several Locations >: a list,
those that can be read now first. The words: "Private - Pi5", "Public",
"Storage - This Shield" (a drive's name, a computer's folder), "Cached -
This Shield"; "available", "not on the network now", "not there now" (a card or
drive out), "not looked at yet" (Public, its list not come this run). SEEN
0.0.861 (0.0.862: a long value ends in "..." and leaves the row's name its
room). ReaderTizen 1.0.15 has it too.
**Book details...** (DECIDED 2026-12-29 20:56, the owner: "We also want to add
a Book Details option to about this book that lists authour, title,
publication year and sysnopsis - possibly genre + anything else that's
available"): This book, above Technical details, for every book. Rows, each
only when the book says it: Title, Author, Narrator, Published (the year),
Publisher, Genre (five at most), Series ("Name, book 3"), Length (one with
sound), Language, ISBN, Synopsis. The page shows at once with what the library
knows, "reading..." on Synopsis; the rest comes when the file is read. OK on
Synopsis, or on a value too long for its row: its text in full, in pages (Next
page, round to the first; Back by its key - a row for it on a touch screen, or
when there is one page). The pages - a licence's too - are cut to what the box
holds at the text's size (0.0.865: they ran out of it on the Shield), and with
several the box is 90 % of the screen wide and 95 % tall, the line and the row
at its foot at the same place on every page (0.0.866, the owner 21:30). Synopsis says "none in the book", or "when the book
can be read" for one that is unavailable. Text only, never the markup of the
file; nothing is looked up online. Back: the page, then This book. BUILT
0.0.863, not seen. No cover on it and no chips (notes/book-details.md 3 had
both, from Storyteller's page).
**Download / Remove on EVERY reader** (DECIDED 2026-12-04 16:31, the
owner: "In Libraries. Menu -> This Book. If you've downloaded a book you
should be able to remove it. If it's not been downloaded you should be
able to download a copy. There may be restrictions later"): a streamed
book its list lets be kept ("downloadable" - the restrictions to come
go there) and that can be read now: Download book; a downloaded copy,
or a whole copy in the cache: Remove the copy on this device. Until
0.0.648 a desktop (and Big Picture) had neither for a downloaded book:
Download was a touch build's only, and a desktop never removed a file
("the user's own"). BUILT 0.0.648: a desktop downloads into its Books
folder (Documents/EpubUnum/Books) and removes ONLY the files Download
book wrote (the settings' "downloads") - that folder also holds
EpubBuilder's books on its computer, which are never removed here. The
page's menu keeps Download on a touch build only. SEEN 648 (the owner
23:02): the book downloaded, but no "Downloaded" mark, Download still
offered, not in the Downloaded library - the desktop's library never
looked in its Books folder. 0.0.651: it takes in the files Download book
wrote (only those), so the entry moves to the copy - labelled
Downloaded in its library's view, in Downloaded, Remove offered and
Download not; Remove puts it back to streamed (Download again). Not
seen.

**The menus framed on e-ink** (BUILT 0.0.768, SEEN 2026-12-11 10:55 on
the Boox in Colour e-ink dark and E-ink light: "Nice in both themes" - the
owner
2026-12-11 10:49, the Boox with 0.0.767: "Good buttons on reading screen.
Vanish in menus, menus would be better with a border"; his grab: the
box's frame grey 48, the rows' frames 78 on 16, the bar below at 95
under the shade): with an e-ink theme (the theme table's "eInk", the
four e-ink rows) the menu's box, its rule and every button row are framed
in the text's colour, 2 px; the shade behind is lighter ($60, was $A0),
so the bar below stays seen; no fade in (each step a redraw on e-ink).
Other themes as before.

**The touch bar's buttons in the theme's colours** (BUILT 0.0.767, SEEN
2026-12-11 10:47 on the Boox, Colour e-ink dark: white frames and icons;
not compiled - the owner 2026-12-11 10:39, the Boox in Colour e-ink dark:
"the button bar at the bottom is invisible on the photo"; his grab: the
platform's dark buttons grey 46, their icons grey 34, on black): every
touch bar button (a phone, tablet, e-reader - every theme) has a face
over the platform's style - the page's colour, a 2 px frame and the icon
in the text's colour, corners 6 px. The desktops' tool bar keeps the
platform style. Lost: the platform's pressed look (a face covers it).

**Follow reading** (BUILT 0.0.766, not compiled - the owner 2026-12-11
09:32: "build a version that does page turning rather than scrolling so
we can compare"; offered in zip 765 after the Boox's battery runs - the
app ~15 s of CPU a minute, ~275 mA with the front light off): Reading's
last row (after Reading mode), Scroll / Page turns, round; the desktop's
View > Page turns, not scrolling (a tick). Scroll: as before - each new
line glides to the middle (about 20 redraws a line). Page turns: the page
is left still while the line read is wholly on it; when it is not, that
line is put at the top at once (one redraw, no glide) - backwards too.
Kept as `followPage` (Off). The page's foot a whole line (BUILT 0.0.769 -
the owner 2026-12-11 14:11: "page mode has partial lines at end"): the
text stops above the line the foot would cut, a picture cut by it is
left for the next page. No theme or device turns it on by itself yet -
the owner compares first.

**Network while reading** (BUILT 0.0.772, not compiled - the owner
2026-12-11 19:12: "A useful switch in Reader would be No Wifi while
Reading from Reader itself ... When you come back out or reading you can
then accept network again. Some menu options do use wifi - these could
either be disabled or allowed for brief intervals"): Reading's last row
(after Follow reading), Paused / On, round; the desktop's View > Network
paused while reading (a tick). Paused (the default): while a book read
from the device shows - a file here, or a streamed book's whole copy -
the reader asks nothing of the network and hears no BookManager (no
/info, no lists, no proofs, UDP closed). On again by itself in the
library, while any menu shows (the brief intervals: every menu row that
uses the network is in a menu), for Get books from BookManager and Look
on this network. A streamed book with no copy yet keeps the network
while its copy is made (as before, when it plays); the copy kept, the
open book reads from it and its sound goes on from it at the same
moment - then paused. Kept as `networkWhileReading` (false = Paused).
The battery log has a "network" column and a line at each change.

**Highlight Off** (BUILT 0.0.765, not compiled - the owner 2026-12-09
17:55: "Highlight is word/phrase/sentence - we'll want to add "Off" and
get it to do just that"): Highlight steps Word, Phrase, Sentence, Off
(round); Off lights nothing - the page still follows the reading, and
Learn to read keeps its own word. Highlight type and Highlight word are
faded with Off, as with Word. The desktop's View > Highlight has Off
(its key F). Kept as `highlight` "off" (an older build reading it keeps
its default). For the battery runs (the Boox Go Color 7 Gen II, Settings
> Battery logging): no highlight against Sentence and Sentence + word.

**In a book** (DECIDED 09:14): "Highlighting" - a submenu of Highlight,
Highlight type and Highlight word. BUILT 0.0.589 (it was 587's
"Reading", which also held Learn to read - that row is the book menu's
own again; where it belongs is NOT ANSWERED).
DECIDED 09:32: "Learn to Read can go into Settings" (shown there only in
a book). "Play/Pause + Back To Book have little function with
keyboard/joystick so should be omitted (but the play/pause has uses in
TV Readers)": a menu does not repeat what a button of the control
method in use does - Play / Pause is a TV's row only; Back to the book
is left on a phone or tablet only (OPEN: whether there either). BUILT
0.0.592, not seen: a desktop's book menu is Contents, Speed, Text size,
Highlighting, Settings, About, Exit. (SINCE 0.0.734: Contents, Reading >,
Highlighting >, Settings, About, Exit - "No Back rows; Reading" below.)

**An offline library looks one way** (DECIDED 09:23): choosing a
library whose server is away shows what the user would see had it gone
away while they were looking at it (rule 6c).

**Opening** (DECIDED, the owner 2026-12-03: "You can't open a book if
none are selected (1) or if you're reading one (3)"): opening is a
book's action. State 2 has Open book (only when it can be opened);
states 1 and 3 have no row that opens one. BUILT 0.0.582: the Delphi
reader's "Open a book" (a file from the disk) is out of the page's menu
and out of a desktop's library menu; Android keeps the row in the
library's menu because there it is "Books folders" - where the library
looks, not a book. A desktop's File > Open and the library bar's Open a
book button are left (not this menu) - OPEN whether the button stays.

**What is not in a book's menu** (DECIDED, the owner 2026-12-03 08:49):
Select library, Library, Library order, Cover of this book, Book storage
and Remove the copy on this device are the library's. BUILT 0.0.585 -
but Library is still in a TOUCH build's page menu until it is seen that
a phone has another way back to the library. Remove the copy: the
library, a book selected that is downloaded or cached (in whichever
library it is shown). Exit is below About in every menu.

**About** (BUILT 0.0.717, not compiled - the owner 2026-12-07 12:01: "When
you open about let the OK key do nothing. Then, like in Android phones, if
you press it 7 times in a row while on About enable debug mode. This gets
around not being able to alter the json easily and the Screen Preview can
be only when debug enabled"; 12:01: "Show a message after 7 OKs that dev
mode is enabled"): its rows are **Build** (the version - selected first;
OK or a tap on it only counts, as Android's Build number), **Licences**
and **Back** (closes, as the system's Back; it was the OK row). The 7th
choice of Build in a row turns debug ("developer mode") on, kept as the
settings file's "debug": a box says "Developer mode is now on", and that
Settings has Screen preview; OK or Back - About again. From the 3rd press
About's foot says how many are left; with it on already, "Developer mode
is on already". Another row, or About opened again, begins the count
again. TURNED OFF THE SAME WAY since 0.0.726 (offered; the owner 13:02:
"OK, good idea"): with it on, the foot counts down "N more presses:
developer mode off", the 7th says "Developer mode is now off" - Screen
preview put back to Normal and out of Settings.

**Battery logging** (BUILT 0.0.764, not compiled - the owner 2026-12-09
16:56: "Add a debug-only menu item to settings that enables "Battery
Logging". This is usually false unless turned on in debug mode and does
not persist. When enabled log the data we need once per minute to
logs/battery.log ensuring it is flushed after each write so I can stick
the Boox in a cupboard and leave it alone"): Settings' last row, On /
Off, with developer mode on and only where the battery can be read
(Android - left out elsewhere). OFF AT EVERY START (never in the settings
file); developer mode turned off turns it off too, and its box says so.
On: a run's heading (the time, the version and build, the device) and the
columns' line, then a line at once and one a minute - the time, the
minutes since it was turned on, the battery (level %, charge counter
uAh, current now and average uA, voltage mV, temperature C, plugged,
status), the app's CPU seconds so far, playing, the highlight, the theme,
the screen preview and the reading mode; "# book:" when the book read
changes, "#" lines when the app is left or in front again and when it is
turned off (why). Each write closed and fsync'd: a line written stays when
the battery runs out. logs/battery.log is beside the settings and the
debug log; runs follow one another in it (never emptied by the reader).

**Forget everything** (DECIDED - the owner 2026-12-19 17:07: "Add a debug
option that forgets everything - clear all pairings, any cache, books
downloaded etc". BUILT 0.0.820, not run): Settings' last row, with developer
mode on and in the library only. Its box says what goes, with the number of
pairings, and the book files with their size and the first three names; its
rows are **Forget everything**, **Forget, but keep the book files** and
**Cancel** - the one selected first, and Back.

- FORGOTTEN: every pairing and who this reader is (BookManager sees a new
  one); the link site (signed out of first; not reached, the box says to
  remove the reader there); the library, the place in every book, Bedtime's
  bookmarks; every choice - the theme, developer mode itself; the covers,
  indexes, chapters and page layouts; the cached copies in every storage
  place; which folders were chosen on Android (the right to read them is
  given back).
- DELETED, unless kept: on Android and iOS every book file in the reader's
  own Books folders (iOS: the app's Documents), WHOEVER PUT IT THERE - a
  book BookManager sent is not told from one copied in over USB; on a
  desktop only what this reader downloaded or was sent, that Books folder
  being EpubBuilder's too.
- NOT TOUCHED: books in folders chosen, downloads on a drive taken out,
  EpubBuilder's and BookManager's settings beside the reader's, the logs,
  Windows' graphics choice and "Open with". What a BookManager or PicoPanel
  keeps of this reader is theirs: its old id stays in their list.
- It is written down, the reader closes, and the NEXT START does it, before
  anything is read (iOS: the user closes the app). The log's "forget:" lines
  say each thing done.

**Rules that hold whatever the layout** (DECIDED - found for ReaderVega,
2026-12-01, and confirmed "all are valid" 2026-12-03):

- Text size and Speed belong in the book's menu only. (BUILT 0.0.584 in
  the Delphi reader: out of its library menu; not seen.)
- Autoplay belongs in the library's menu, in every reader. (ReaderVega
  has it; the Delphi reader and ReaderTVOS do not yet.)
- No faded rows: a row that can do nothing is left out. (The Delphi
  reader's page menu still shows some faint.)
- The menu opened IN a book is headed with that book's title too
  (DECIDED 2026-12-03 09:15; BUILT 0.0.590, not seen). A submenu is
  headed with its row's words - "This book" with the book's title.
- A title heading a menu is the book's dc:title; when that is too long
  for the box it is cut at its subtitle (the first ": ", " - ", " (" or
  " [") before it is cut with "..." - publishers put advertising there
  ("Magician: The Sunday Times..." became "Magician"). A title that
  fits is whole. BUILT 0.0.593. The library's own records are not
  changed: the full title is what is sorted and searched.
- A book's menu is titled with the book, "... - unavailable" when it
  cannot be opened now; Open book only when it can be.
- On a TV a book's menu is OK held on its cover; the Menu key is the
  library's own menu.
- The aim: no menu longer than 8 rows, so that none scrolls (the script
  says which are over).

Today the Delphi reader's page menu has 20 rows and scrolls; it carries
library rows, and the library's menu carries reading rows. The owner:
"menus need streamlining". PROPOSED 2026-12-03, NOT ANSWERED - three
short menus, the same in every reader:

| Menu | Rows |
|---|---|
| Page (a book open) | Play / Pause, Back to the book, Contents, Speed, Text size, Reading >, Library |
| Library (no book selected - an empty library, 3.5) | Select library, Library order, Open a book (Android: Books folders), Settings >, Exit |
| Book (a cover selected or held; titled with the book) | Open book, Download book, Remove the copy, Cover of this book |

(Since 0.0.705, 6b: Library order is in Settings, and Learn to read's
row is the page menu's "Reading mode" - Learning is one of its modes.)

Reading > : Highlight, Highlight type, Highlight word, Dark mode, Play in
the background (phones and TVs), Learn to read. Settings > : Dark mode,
Book storage, Controls (a TV: Remote), About. The title "epubunum".

Already DECIDED and BUILT, whatever the menus become:

- The page menu's first row is Play or Pause, named for what it does now.
- The library's menu shows no row that does nothing there.
- Exit is not shown on iOS; on a TV the menu's Exit is the only way out.
- Every button is shown as its glyph with a pad and as its key with a
  keyboard; a Steam build defines every button through Steam Input.

**Android in line with Steam** (the owner 2026-12-07 13:10: "bring
Android menus in line with Steam menus as far as possible"; 13:23: "make
Android TV like Steam to start"): the Steam menus (Big Picture, the Deck)
are the model; a row differs only for a real need of the control method.
THE TV (the Shield, a Fire TV) against Steam's:

| Menu | Steam | A TV |
|---|---|---|
| Page | Contents, Speed, Text size, Reading mode, Highlighting, Settings, About, Exit (since 0.0.734 Speed, Text size, Reading mode are in Reading >) | Play / Pause first (DECIDED 2026-12-03: not every remote has the key); Library and Download book OUT - BUILT 0.0.728, not run (Back is the library, 3c; the library's This book downloads) |
| Library | Open book, This book, Select library, Settings, About, Exit | the same since 0.0.731: Books folders is Settings' last row (DECIDED, the owner 13:37: "Move Book Folders into Settings, replacing Back (no longer needed)" - Settings has no Back row; Back, B, Esc, a tap beside close it) |
| Settings | Theme ... Controls, Back | + Play in the background (a TV's need, 3c); Controls is "Remote" (its page) |

The same as Steam's already: the empty library's box (Select library's
rows), This book, Highlighting, About, Contents; the foot names the
remote's OK and Back. Next: a phone / tablet (Back to the book, Library
and Download book on its page - "finger").

## 6b. Reading modes - Normal, Learning, Bedtime, Recall (DECIDED 2026-12-06 20:30; FIRST CUT BUILT 0.0.705; BOOKMARKS CHANGED 0.0.708)

The owner, 2026-12-06 20:30 ("Another ui-design addition"), for every
reader:

1. **Library order moves into Settings**; its place in the menu goes to
   **Reading mode**, with four choices: **Normal, Learning, Bedtime,
   Recall**.
2. **Learning = Learn to read.** The Learn to read row goes ("I can't
   find it anyway" - since 0.0.589 it is in Settings and shown there only
   with a book open, section 6); Learn to read becomes the Learning mode.
3. **Normal** is the reading as it is now.
4. **Bedtime is per book.** In Bedtime the main buttons simply record the
   current reading position ("this is regularly saved"): if the reader
   falls asleep while listening, the last press says when they stopped
   pressing - a timed bookmark.
   - THE BOOKMARKS: the last **12** kept, each with its time (several
     presses while dozing). **20 since 0.0.708** (below).
   - AT LEAST **2 MINUTES** between two bookmarks: a press within 2
     minutes of the last one recorded is thrown away (a press by
     accident). **CHANGED 0.0.708**: such a press MOVES the current
     bookmark (below).
   - OUT OF BEDTIME: a **long press** opens the menu - which may itself be
     an accident while asleep, so only CHANGING THE MODE there leaves
     Bedtime (typically back to Normal); the menu closed again, Bedtime
     goes on.
5. **Recall** shows the list of the times a button was pressed (the
   bookmarks); choosing one jumps there and plays. Recall's bookmarks
   are reset the next time Bedtime is chosen.

ANSWERED 2026-12-06 20:40 (the owner):
- a. THE MODE IS NEVER KEPT: "Mode is never stored. It must be manually
  set each time. The default mode is Reading" (= Normal - its name to
  settle). A restart, or another book, is Normal again. (The bookmarks
  are the book's - Recall lists the open book's.)
- b. THE PAGE'S MENU ONLY: "The book has to be open for this to make any
  sense" - the Reading mode row is in a book's menu; the library's menu
  keeps no mode row (Library order is in Settings).
- c. IN BEDTIME THE BOOK PLAYS AS NORMAL; EVERY BUTTON IS ONLY A POSSIBLE
  BOOKMARK (thrown away within 2 minutes of the last). Nothing else
  happens - no pause, no move. "The only way to do anything is to Long
  press Menu and change the mode to a different one at which point
  things return to normal. A recall is also valid - which skips to the
  bookmark. You could actually exit or About I guess but not much else."
  So the menu in Bedtime: Reading mode (a change leaves Bedtime; Recall
  jumps to a bookmark and plays), Exit, About - nothing more.
- d. NO SLEEP TIMER: "It just plays without interruption until the user
  does something."
- THE OWNER: "This idea needs some research so this is the initial plan
  and it will quite likely be altered"; 20:42: "Do it now".

BUILT 0.0.705 (the Delphi reader, every build; not compiled) - THE FIRST
CUT:
- The page's menu has "Reading mode" (its value the mode in use); OK
  opens its list: Normal, Learning, Bedtime ("(now)" beside the one in
  use), and "Recall - N bookmark(s)". Library order is in Settings (the
  library's); Learn to read's row is gone (the L key and a desktop's
  View > Learn to read still turn it on and off - the mode follows).
- Bedtime: every press on the page - a pad's button, a key, a TV
  remote's key, a tap on a word - is only a possible bookmark (the clip
  lit, the time; 2 minutes at least apart, the newest 12 kept, saved at
  once: settings "bedBook", "bedMarks"). THE MENU IN BEDTIME: the pad's
  Menu, the menu's key (F5, a remote's Menu), or ON A TV OK HELD as in the
  library - A PRESS, NOT A LONG PRESS, except a TV's OK (a pad's buttons
  come from Steam Input with no release, so a hold cannot be told there
  yet); the menu shows only Reading mode, About, Exit.
- Recall: the bookmarks, the newest first, each its time (its day when
  not today) and chapter; one chosen = its clip, played. Bedtime stays as
  it was.
- Never kept: a start, or a book opened, is Normal (Bedtime off).
- NOT YET: a long press on the pads and keys; the other readers
  (ReaderTVOS, ReaderVega).

THE OWNER ON THE FIRST CUT (2026-12-06 20:52 - 20:58): "Not bad at all
for a first try - I like it. I have a habit of reading/listening at
bedtime and tend to drop off to sleep. I'll try this mode out properly
tonight when I listen while in bed" - ON THE SHIELD: "this may only get
into certain devices but is a good feature". So BEDTIME NEED NOT BE IN
EVERY READER. 21:11: "Bedtime is more suitable for TV-based builds as the
remote makes for a good "I'm still awake" button" - THE TV READERS FIRST
(the Android TV / Fire TV build; ReaderTVOS and ReaderVega when their turn
comes); "bedtime not being important" on the Steam builds (21:09). Whether
the phones, tablets and desktops keep it, or lose the mode: OPEN (they
have it in 0.0.705).

BEDTIME ON THE SHIELD (and any Android TV / Fire TV), 0.0.705: OK HELD
opens the menu (Reading mode, About, Exit); every other remote key -
Back too - is only a possible bookmark, so a press half asleep never
leaves the book; the remote's Home is the system's and still leaves the
app (the book's place kept as on any leaving).

TO SEE (the owner's night on the Shield): the log's "bedtime:" lines
(each press: a bookmark at clip N, or N s after the last, not kept) and
Recall's list in the morning - do 2 minutes and 12 suit how one drifts
off; is OK held easy to find half asleep; did the screen or the TV's own
screensaver stop the sound.

SEEN - THE SHIELD'S NIGHT, 2026-12-07 01:49 - 04:22 (0.0.705, Shadow
Puppets from the Pi): Bedtime from 01:51:48; 9 bookmarks 01:52:51 -
02:26:58, 2 - 8 minutes apart, none thrown away (the nearest 2m12s and
2m09s); the sound never stopped - the book's time kept pace with the
clock to the second all night ("screen: kept on (reading aloud)": the
screen stayed lit, the Shield's screensaver never came); at 04:22:08 OK
held - the menu - Exit, the place kept. Recall in the morning found the
place (the owner 10:20: "Yes"). FOUND: OK held made a bookmark on its way
down (04:22:08, clip 31681 - Recall's newest was the press that turned the
book off, the real place second).

DECIDED 2026-12-07 10:20 (the owner, on the night): "Lets make it 20
bookmarks to be safe"; "When a button press is detected within 2 mins
update the current bookmark. After 2 mins that bookmark is no longer
"current" and a new bookmark is created that is the new "current"". And
10:22, on darkening the page in Bedtime (offered: a black cover after a
few minutes, the sound on): "No, don't darken - just leave alone" - the
page stays as it is.

BUILT 0.0.708 (not compiled):
- 20 bookmarks kept (BED_MARKS_KEPT).
- THE CURRENT BOOKMARK: the newest; a press less than 2 minutes after it
  was BEGUN moves it to the press (its clip and time); a press 2 minutes
  or more after it was begun is a new bookmark, the current one from
  then. (2 minutes from its beginning, not from its last move - presses
  every minute make a bookmark every 2 minutes, not one moving for ever.)
  Nothing is thrown away now, so the newest bookmark is always the last
  press. A start or Bedtime chosen again begins with no current one.
  Log: "bedtime: X - a new bookmark at clip N" / "... the current
  bookmark (begun N s ago) moved to clip N".
- A TV's OK in Bedtime: its bookmark waits for its coming up (at the clip
  and time it came down); HELD it is the menu and NO bookmark ("tv: OK
  held 700 ms in Bedtime - the menu, no bookmark").
- OK held opened no menu in Bedtime unless OK had been pressed in the
  library first (its timer was made there only) - a book opened from the
  menu left Bedtime with no way out but Home. Mended (made at first use).

AUDIOBOOKS TOO - DECIDED 2026-12-19 13:56 (the owner: "bedtime for all
books"). BUILT 0.0.814, not run. The rules above hold for one; what is only
an audiobook's: `notes/ui-audio-only.md` 5.

TO SEE (0.0.708, the Shield): two presses within 2 minutes - one row in
Recall, the second's time; one more after 2 minutes - a second row; OK
held - the menu and no new row; Recall's newest row is the last short
press.

### Parts (a play only; BUILT 0.0.880, SEEN on the Shield; CHANGED 0.0.882, COLOURS 0.0.883, CHOSEN 0.0.884; the list worked with OK from 0.0.885, not run)

The owner, 2027-01-02: "that part needs highlighting so they know they have to
say it - also highlighting the name makes sense" (13:19); "Play speed could
control how the part you're playing is timed, not the rest" (13:20); "Only
applies to Plays though so reader needs to know the style" (13:30). Of 880's
fifth row in Reading mode (15:42): "this is just bad UI design. If you click on
the play you haven't chosen a part yet but it immediately starts reading ... I'd
expect that Play starts with Plart selection then start playing. If you've
already chosen a part then OK, continue. Would also need a way to clear part
selection do someone else can try - This Play -> Clear part selection for
example from main library screen. Having said that, once it's started it's fine.
Allowing multiple people to play parts would also be good as that way "the whole
family can play"".

1. **A play asks before it begins: "Who are you playing?"** Nothing is heard until
   it is answered. ONLY a book whose package says style `play` and whose script
   file names speakers; no other book asks or has a row for it.
2. The list: **Start** first (hear everyone / 1 part / 3 parts), then each speaker,
   those with most to say first, "202 speeches, 26 min" beside it. OK on a name
   shows **a grid of 12 colours** (4 by 3) for that part; the one chosen is then
   behind the name in the list, and the next person goes on (the owner 15:51:
   "People may want specific colours so show a colour grid they can select for
   their part, the name in the list then becomes that colour and next person
   continues until all done"). A colour taken says whose it is, and may be taken
   again: A COLOUR IS A PERSON'S, who may have several parts - so up to 12 people,
   any number of parts. The frame begins on the first colour nobody has. Under the
   grid of a part taken, one row: "Nobody plays Jack". Back: the list as it was. A
   colour chosen: the list, on Start - one press for somebody alone, the next
   person goes down. **Clear everyone** is the last row when somebody has a part
   (the owner 16:07: "no way to reset players"), one press up from Start.
   **In the play (Reading > Parts) each change is taken at once** (the owner 16:28:
   "You should be able to add / remove parts at any time"): the reading goes on from
   the words it is at; the first row is Done, and a paused play stays paused. OK on Start begins (Play / Pause does nothing over a menu). Start at once =
   everyone is heard. Back from the list: the page, silent; Play asks again.
3. **What was chosen is kept for that play** (nobody too) and it does not ask
   again. Library > This book > **Reset book** makes it ask (and start from its
   beginning); in the play, Reading > **Parts** shows the list again.
4. **The parts' words and names are marked pale on every page**, as an actor marks
   a script. The others are heard, and lit as in any book.
5. **In a turn of yours the sound waits.** Its text is lit, the cue; then its
   words one clip at a time, stronger, in the part's colour, whatever Highlight is
   set to. THE NAME KEEPS ITS MARK, the same before, in and after the turn (the owner
   16:38: "The part name should not change colour when it is the next "word" ... this
   should only happen to the text the part is meant to speak"; until 0.0.890 it was
   lit as the cue). Then the sound goes on after the turn.
   What two of them say together is one turn.
   **Each part has the colour chosen for it** (the owner 15:49: "so people know what
   their colour is") - its marks, its cue and its words, in a dark theme's shades
   too; kept with the choice. Said together by two people: grey. The black and
   white e-ink themes have one grey for all and no grid: OK turns a part over, the
   name tells.
6. **Speed is your turns' alone** while there is a part; the menu's row says "your
   part"; the others play at 1x. With no part it is the book's, as before.
7. Play / Pause, back and next work in a turn. Pausing in one: Play begins it
   again at the words lit.
8. Learning and Bedtime put the parts aside; Normal, or Play after them, takes them
   again. What is kept is not touched.
9. OPEN: "wait for me" (the play goes on at a key). The order: the Shield, then Roku (the owner 13:31, 13:46), then
   Vega and Tizen.

### Reset book (every book; BUILT 0.0.887, not run)

The owner, 2027-01-02 16:09: "all books need a reset - just make it reset book for
all books. For normal books this clears place etc for plays it additionally clears
part lists". Library > This book > Reset book, on a book with something to forget.
Asked first (Reset / Keep, on Keep). Forgotten: the place (an audiobook's too),
Bedtime's bookmarks in it, a play's parts. Kept: the book and its copies, the cover
chosen, when it was last opened (the library's order).
