# The readers' UI, part 1 of 4: the libraries, what a reader checks, the library screen, the look (sections 1, 2, 3, 3b)

Part of `notes/ui-design.md` - split by its sections on 2026-12-08
(zip 760: it had passed 128 KB). The note's rules, the marks (DECIDED /
BUILT / PROPOSED / OPEN) and which part holds which section are in
`notes/ui-design.md`. A section keeps its number: "ui-design 6" is
section 6 wherever it is. EACH PART STAYS 64 KB OR LESS
(tools/project_check.py); one that would pass it is split again.

## 1. The libraries

A reader shows ONE library at a time, chosen in Select library:

| Library | What it is | Where its list comes from |
|---|---|---|
| Downloaded | the books that are files on this device | the device's own folders (section 3) |
| Private (was "BookManager") | the books of the paired BookManagers on this network | `/books` of each (Link-protocol 7) |
| Public (and other web libraries) | free read-along books on the web | the library's `library.json` (Link-protocol 10) |

A reader that keeps no files (Apple TV and Vega today) has no Downloaded.

**THE NAMES** (DECIDED, the owner 2026-12-04 15:44: "It would be better
to call it "Private" then we'll have Private, Public and Downloaded
libraries"): BookManager's library is **Private** wherever a library is
named (Select library, the menu's value, the title, an empty library's
words); the PROGRAM keeps its name ("BookManager is not here"). **THE
TITLE** (same message: "add a header to the Library with its Title and
Count - e.g. Public - 2 Books or Private - 40 Books"): every reader's
library shows "<name> - <n> Books" at its top (" (<m> unavailable)"
after it when some are faint). BUILT 0.0.644 in the Delphi reader (Big
Picture got the title; a desktop's window has it in its library bar);
OWED to ReaderTVOS, ReaderVega.
- Then (DECIDED 2026-12-04 23:32, the owner: "with the library heading
  of Library Name, e.g. Public prefix that with "Library : ""): the
  title reads **"Library : Public - 2 Books"**. Select library's line
  under Private: **"From your own server (if installed)"** (it was "Your
  own books, from BookManager"). An empty library's words name "Private
  (your own server) or Public". BUILT 0.0.653; OWED to ReaderTVOS,
  ReaderVega.

**THE FIRST START** (DECIDED 2026-12-04 23:32, the owner of the first
start's empty Downloaded - "No books yet: the menu's Select library for
BookManager or the Public library." - "When in this state (initial
load) this is very confusing. Instead the user should be switched to
Public (as it will always be available) with the initial Public library
automatically loading. This way the user has some content to begin with
whether they use private libraries or not"): a reader with no library
chosen yet shows **Public**, its books fetched at once (the "Getting
books from Public library" box) - on every reader. Paired with a
BookManager already: Private; books of its own already (a reader from
before): Downloaded, as before. A library chosen in Select library is
kept as always. Phones, tablets and TVs had this since 0.0.471 / 0.0.480
(Public when not paired); BUILT for the desktops and Big Picture 0.0.653
(they showed Downloaded, empty). And **dark mode is the default** (the
same message: "To start with the default should be Dark Mode") - every
reader, until the user turns it off (3b). BUILT 0.0.653 in the Delphi
reader; OWED to ReaderTVOS, ReaderVega (to check).

1. **No limit to the number of books in a library.** DECIDED. BUILT
   0.0.558 (seen). Nothing may cap the list, and nothing may keep a book
   that is in the library's source out of the view (the Delphi reader
   once kept a list of names "seen" that did exactly that).
2. **A library's view is ALL its books.** DECIDED by the result (an
   empty BookManager view when the computer had the same books). BUILT
   0.0.561 (seen). A book that BookManager or a web library lists and
   that this device also has as a file is shown in that library's view,
   labelled "Downloaded", and opened from the file. It is in Downloaded's
   view as well.
3. **One entry for one book.** BUILT. A book is known by its identity -
   `dc:identifier` and title, the file name until the package has been
   read - not by its file name or where it is read from. The reading
   place, the cover and the index belong to the identity, so they stay
   when the book is read from another copy.
4. **The copy on the device is read first.** BUILT. When a book is both
   a file here and in a library's list, the file is what opens.
5. **Choosing a library that has nothing to show does not change the
   library shown.** BUILT 0.0.560. Select library > BookManager with no
   paired BookManager on the network and none of its books known opens
   the pairing panel and leaves the view as it was; BookManager becomes
   the library shown when a pairing is made. Cancel changes nothing.
6. Download book leaves the book in its library's view, labelled. BUILT
   0.0.561 as a consequence of rule 2. OPEN: the owner has not said
   whether a downloaded book should leave the remote library's view (it
   did before 0.0.561).
6b. **Cached is a library of its own.** DECIDED 2026-12-03 ("New library
   marked 'Cached' - same as 'Downloaded' but only in cache"): Select
   library's row after Downloaded. Its books: the streamed ones -
   BookManager's and the web libraries' - a whole copy of which is kept
   in the reader's cache, so they can be read with their library away.
   What to check: the copy's file is there (nothing else - its size
   against the library's is checked when the book is read). The row is
   faded with none. A book stays in its own library as well; the system
   may empty the cache, and the book leaves Cached when it does. BUILT
   0.0.585 in the Delphi reader, not seen. Its cover carries the label
   "Cached" in every library, as a downloaded book's carries
   "Downloaded" (DECIDED and BUILT 0.0.586: with the server off the
   cached books were the readable ones and nothing said why).
6c. **A library with something to show is shown, its server up or
   not.** DECIDED 2026-12-03 09:20: BookManager chosen while none is on
   the network used to give the link panel ("Get books from
   BookManager") and never the library - "without this tweak there is no
   way to access cached copies". Now: if the reader knows ANY book of
   that library (streamed before, cached, downloaded from it) the
   library is shown - what can be read bright, the rest by rule 6a; the
   link panel is the same row chosen again. With nothing known of it the
   library shown stays and the panel comes (0.0.560). BUILT 0.0.591 in
   the Delphi reader, not seen.
6d. **A library's first loading shows its progress.** DECIDED
   2026-12-03 13:31: a BookManager just paired has every book's title
   and cover fetched before the library is shown - 24 books took 21 s
   on the Mac with nothing on the screen ("a lengthy pause with no sign
   of what's going on ... infinitely better if progress and detail was
   shown"). Every reader: a box over the library, titled "Getting books
   from <the BookManager's name>" - its OWN name, without "BookManager
   on" (DECIDED 2026-12-04 21:52, the owner: "we don't really need the
   "BookManager on" text so those would say "Getting books from Pi5"";
   BUILT 0.0.649) -, a bar, and "Book n of N - fetching
   <name>" (the file's name until the title is known). The window is
   never held while a book is fetched (one at a time, off the window's
   thread); the covers appear together when all are in. BUILT 0.0.599
   on the desktops (the phones' "Adding books" of 0.0.394, now theirs
   too), not seen.
6a. **One cover per book, and the user says whether an unavailable one
   is shown.** DECIDED 2026-12-03. The owner's Apple TV showed every
   book three times with only the Pi up: ReaderTVOS keeps each paired
   BookManager's last list (by its id, for ever) and shows every book of
   every list - NOT FIXED there yet. The rule for every reader:
   - the same book (rule 3's identity) listed by several BookManagers is
     ONE cover, read from one that is on the network now;
   - a book that only an absent BookManager (or a card that is out) has:
     "Both are valid - could make it a user choice in the menu 'Show
     unavailable books?'" - On (the default, as before): shown faint,
     "Unavailable"; Off: left out, the title saying how many ("... (3
     unavailable, not shown)"). Never the open book (since 0.0.687 that is
     only a book open on its page - the library has none behind it, 3.13,
     so the book read last is hidden like any other); never while the
     start's spinner has it (3, the look window).
   The Delphi reader: one entry per book since 0.0.533 (DropDoubleBooks,
   RehomeBooks - NOT SEEN with three BookManagers); the choice BUILT
   0.0.583 (the library menu's row, "hideUnavailable" in the settings),
   not seen. ReaderVega keeps no BookManager list between runs.
   - **ACROSS EDITIONS TOO** (DECIDED 2026-12-04 15:35, the owner of the
     Mac's and the Pi's books in one library: "It's also got
     duplicates"): two BookManagers with different files of the same book
     (another edition - another dc:identifier) are ONE cover: the same
     title (cut at ':', ' (' or ' [', without a leading The / A / An) by
     the same first author (8's key) - never merged without a title or
     an author. The cover shown is the best copy: the open book (none in
     the library since 0.0.687 - 3.13), then
     one that can be read now, then one on this device (its own file or
     a whole cached copy), then the one read last. The others stay in
     the library, each with its own place in its book (two editions
     share no word positions); the cover moves to another copy when the
     one shown cannot be read and that one can. BUILT 0.0.643 (the
     Delphi reader, EditionsShown), not seen. **The title's count is of
     covers** - a book once, however many copies (the owner 15:59: "The
     book count appears to include duplicates?"); a copy left out is not
     "unavailable, not shown" either (0.0.646).
7. **Several BookManagers: ONE shelf** - "Private" (1, THE NAMES), every
   paired BookManager's books together, one cover per book (6a). AS
   BUILT and SEEN 2026-12-04 15:28 (the Mac mini's and the Pi's books in
   one library on MONSTER); one entry per BookManager was never asked
   for. (OPEN before: "one entry per source or one merged shelf".)

## 2. What a reader checks before it shows a book

"Check the files are there rather than rely on some list" (the owner,
2026-11-30) and "Verify downloaded books are still there" (2026-12-03).
Every time the library is listed - at a start, when the app comes back
in front, when a library is chosen, when a list arrives:

1. **A book read from a file: does the file exist?** BUILT 0.0.563 on
   the desktops (the phones and TVs since earlier).
   - The file is there: shown.
   - The file is gone and a library lists the same book: the entry is
     read from that library from now on, its place kept. It no longer
     carries the "Downloaded" label.
   - The file is gone and no library lists it: taken off the library.
   - The file's FOLDER cannot be reached (a card or drive taken out, a
     share away): the book is kept and shown as unavailable. It is not
     gone.
2. **A book read from BookManager or a web library: is the source
   answering?** BUILT. Not answering: kept, shown as unavailable. No
   longer in the source's list (and the list was read): taken off.
3. **Nothing is taken off because a list has not come yet.** BUILT. A
   source that could not be read is "not known", never "gone". For the
   first 5 s after a start, with a pairing kept and no BookManager heard
   yet, a missing file is kept: the BookManager that lists it is usually
   heard a moment later.
4. **While a book's state is not sure, its cover shows a spinner - not
   "Unavailable".** DECIDED (the owner, 2026-12-03). BUILT 0.0.569. At
   a start the reader does not yet know whether a BookManager
   or a web library will answer: for the first 5 s a book whose source
   has not answered, or whose file is gone while a paired BookManager
   not heard yet may list it, is drawn under a pale veil with a spinner,
   and the title line says "checking N...". When its source answers the
   cover is drawn as it is; when the 5 s are over the library is listed
   again and what is still unanswered is unavailable, or taken off. A
   card or drive that is out is known at once: no spinner. SEEN
   2026-12-03 on Windows ("that looks much better").
5. **A book is never opened to find out it cannot be.** BUILT. The state
   is one answer for the whole reader - here, away (its volume or
   folder), unreachable (its source), gone - and every place that shows
   or opens a book asks for it.

## 3. The library screen

1. **Covers in a grid that scrolls up and down.** DECIDED. BUILT 0.0.559
   (seen in Big Picture and in a window). Never all the covers on one
   screen made smaller to fit.
2. **The number of columns follows the screen's shape.** DECIDED: "a
   base number of columns, for example 8, that work on a Full HD / 4K
   screen in full screen". BUILT 0.0.559 on the desktops:

       columns = round(8 x (width / height) / (16 / 9)), at least 3

   and no more than leave each column 230 wide (in the screen's own
   units, after its scaling): columns = min(the above, width / 230), at
   least 3. DECIDED 2026-12-03 from the Steam Deck (1280 x 800, a 7 inch
   screen): the shape alone gave 7, too small to read - "Might need to
   be less columns"; this gives 5 there, still 8 on Full HD and on 4K,
   and fewer in a small window. BUILT 0.0.594 in the Delphi reader, not
   seen.

   of the area the covers have. So 8 on any 16:9 screen in full screen
   whatever its resolution, 7 at 16:10, more on a wider screen. A cover
   is then about 0.31 of the height and about three rows show.
   The phones, tablets and Android TVs still take one column per 130
   units of width, at least 3. OPEN: whether they move to the rule above
   (an upright phone would keep 3; an Android TV would have 8).
3. **The current book - the one read last - takes a double space**: two
   columns and two rows, at the top left; the others go beside it in the
   first two rows, then in full rows. DECIDED. BUILT.
4. A cover's space is 1 wide by 1.5 high; the picture is fitted inside
   it. The gap between covers and round the grid is 16 units. BUILT.
5. **The selection** (a pad, a remote, the arrow keys) is a frame round
   a cover; the grid scrolls just enough to keep the whole selected
   cover and its frame in view. BUILT.
   **A LIBRARY WITH BOOKS ALWAYS HAS ONE COVER CHOSEN** (DECIDED
   2026-12-05 14:43, the owner: "When you have finished reading a book
   the book you were just reading should be highlighted in the Library /
   When switching Library always make the first item in it the active
   one / The only time you should see the no book selected library menu
   is when there are no books"):
   - back from a book: THE BOOK JUST READ is chosen (wherever the order
     puts it - Recent makes it the first; Title, Author, Year, Genre
     elsewhere, scrolled into view); not in the library shown: the first;
   - ANOTHER LIBRARY shown (Select library, an empty library left - 4, a
     pairing that brings Private): its FIRST cover;
   - the same library drawn again (a new order, a book removed, a
     download, books coming in): the cover chosen stays on its book, else
     the one in its place;
   - the start, or nothing chosen yet: the first.
   So the frame is always on a cover - on a phone and a desktop window
   too - and the menu of no book selected (6, state 1) is seen only in a
   library with no books. Until 0.0.689 nothing was chosen until the pad
   or the keys moved (zip 520), and a desktop's or a phone's menu was
   state 1 over a full library. BUILT 0.0.689 (every Delphi reader), not
   seen; ReaderTVOS / ReaderVega: TO CHECK.
6. **Labels on a cover.** BUILT.
   - "Downloaded": the book is read from a file on this device and the
     view is BookManager's or a web library's; in Downloaded's own view,
     only a book that came from a library or sits in the reader's own
     Books folder.
   - A DOWNLOADED BOOK IS "Downloaded", NEVER "Cached", the open book too
     (DECIDED 2026-12-05 11:18, the owner of Ender's Shadow downloaded
     while open and still marked Cached, Download still offered: "If you
     download a cached book its location and status should change"): the
     entry moves to the downloaded file at once (This book then offers
     Remove, not Download; it leaves the Cached library) and the cache's
     copy goes - at once, or for the open book at the first listing after
     it is closed or another is opened (the next start at the latest).
     Choosing the open book's cover then opens the downloaded file. A
     book is in Books AND the cache only for that while (the owner 11:26:
     "Can there ever be a copy in both downloads and cached?" - during a
     download made from the copy, and the open book's until it is closed;
     a copy Windows holds open is tried at every listing). BUILT
     0.0.664, not seen (0.0.497 - 0.0.663 left the open book's entry and
     copy as they were until it was opened again from the library - which
     its entry being the stream never did). SINCE 0.0.687 NO BOOK IS OPEN
     IN THE LIBRARY (13): the copy of the book read last goes at once too;
     only a book open on its page waits (its copy goes when it is closed).
   - "Unavailable", over a dark shade: it cannot be read now (section 2).
     A fade alone was not enough to see on a TV.
   - A spinner over a pale veil: not sure yet, at a start (2.4).
7. **The title line**: the library's name and its count - "Library :
   Private - 24 Books (2 unavailable)", "Library : Public - 1 Book" (the
   "Library : " since 0.0.653 - section 1), the bracket only when there
   are any (section 1, THE TITLE - DECIDED 2026-12-04 15:44; "BookManager
   - 24 books available" before 0.0.644). Shown at the library's top in
   EVERY layout - BUILT: a desktop window's library bar since 0.0.562;
   phones and TVs since 0.0.396; Big Picture since 0.0.644 (it had none -
   "you're never quite sure which one it is"), as large as a TV's -
   SEEN 2026-12-04 21:31 on the Steam Deck (3.10).
8. **The order**: Recent, Title, Author (the Delphi reader also has Year
   and Genre). Recent puts the book read last first, so it is the large
   one. **Author sorts by ONE key per author** (DECIDED 2026-12-04 15:28,
   the owner: "sorted by Author (it says) but plainly this is not
   true"): the FIRST creator's name as the book shows it, surname first
   ("Card, Orson Scott"; "Le Guin, Ursula K." - a particle stays with
   the surname; "Asimov, Isaac" written so by the book kept as it is) -
   NOT each publisher's file-as, which split one author into two or three
   places ("Isaac Asimov", "Cixin Liu" as file-as). Then by title. Year
   and Genre use the same key second. BUILT 0.0.642 (AuthorKeyOf), not
   seen.
9. **A book without a cover** gets a made one: its title and author on a
   plain colour. BUILT.
10. **The time** (DECIDED 2026-12-04 16:04, the owner: "As we've got a
   load of space at the top lets add the current time HH:MM:SS to the
   screen"): HH:MM:SS at the right of the library's title line, as large
   as the title - in Big Picture and on a TV (a phone, a tablet and a
   desktop window have the system's clock in sight: MINE, say if wanted
   there too). BUILT 0.0.647; SEEN 2026-12-04 21:31 on the Steam Deck
   ("Private - 27 Books" at the left, 21:31:36 at the right - the owner:
   "Steam Deck layout - looks good...").
11. **No tooltips but a windowed desktop's mouse** (DECIDED 2026-12-05
   11:18, the owner of the Steam Deck: "it's showing ToolTips - these do
   not go away, better if they never showed in the first place"): a
   cover's tooltip (title - author (year) - genre) only in a desktop
   window, never in Big Picture (the Deck's Game Mode), on a TV or on a
   touch screen. BUILT 0.0.664 (the covers' ShowHint off in Big Picture;
   a touch build's covers took no mouse already) - SEEN NOT WORKING
   2026-12-05 12:14 on the Deck (0.0.666: the tooltip of Ender's Shadow,
   over the About box too - FMX showed the hint with ShowHint off).
   0.0.667: a cover has NO hint text at all in Big Picture, on the Deck
   (in Game Mode or not) and in a touch build; not seen (the owner
   2026-12-06 17:04, asked: "I think the tooltip only affected windows" -
   his Steam deploy of 0.0.696 next; TO SEE there: none on the Deck). SEEN WORKING
   the same day: a downloaded open book marked "Downloaded" (3.6, 664).
12. **A swipe up / down scrolls the library on every touch screen**
   (DECIDED 2026-12-05 11:18, the owner: "It would also be nice if touch
   devices Library responded to swipe-up/down by scrolling the library"):
   a finger dragged up or down moves the covers, a tap still opens one.
   The Delphi reader's TOUCH BUILDS (phones, tablets) have it - the box
   under the covers takes the finger (LibScrollMouseUp). A DESKTOP BUILD
   (the Steam Deck's own screen, a desktop's touch screen - the finger
   comes as the mouse) since 0.0.665: a press on a cover or between them
   and a move of more than TAP_SLOP (12) up or down drags the covers with
   it, as far as the last row; let go, the click opens nothing; a press
   without the move is a click as before. So a mouse in a desktop window
   drags them too (the wheel as before). BUILT 0.0.665, not seen.
   ReaderTVOS and ReaderVega: no touch screen.

### Windows: always full screen (DECIDED 2027-01-02 16:32; BUILT 0.0.890, not run)

The owner: "make Windows reader always full screen - the same thing Steam in Big
Picture does". So no menu bar, tool bar, contents panel or library bar on Windows;
the pad's menu has what is used, in Big Picture's sizes. The window has no frame and
is its screen's size before it first shows. A mouse: a cover clicked opens; THE
RIGHT BUTTON IS THE MENU, on a cover that book's - MINE, as there is nothing else to
click (in 0.0.606 a right click that went BACK on a page was taken out: "stray clicks
can mess things up"; this one only shows the menu). The library says "Esc or right
click for the menu". Ctrl+O and Ctrl+F still work; View > Graphics, View >
Differences and the menu bar's other rows do not show. EPUBREADER_WINDOW=1 in the
environment: the window as before, for testing. macOS and Linux desktops: their
window, as below.

### A window on a desktop (macOS, Linux)

10. **The library has its own bar; the reading controls are not shown
    there.** DECIDED: "The top toolbar has no useful functions for the
    library screen." BUILT 0.0.562 (seen). The bar: Select library,
    Open a book, the order, the title line (its Back to the book button
    went in 0.0.577 - rule 13). With a page showing, the reading bar is back, its
    first button Library.
11. **No File > Library.** DECIDED ("Remove"). BUILT 0.0.562.

### Getting back to the book read last

13. **From the library, a book is opened in ONE way: by choosing its
    cover - the book read last too.** DECIDED (the owner, 2026-12-03: "[A]
    opens the book (same thing)"; of the other ways, "disable those as
    well"). BUILT 0.0.576 - 0.0.577 in the Delphi reader: in the library
    a pad's Back and Select / View, the keyboard's Esc and the library
    bar do not return to the book. The book read last is the large cover,
    the first one, so it is one press away.
    **THE LIBRARY HAS NO BOOK OPEN BEHIND IT** (DECIDED 2026-12-05 14:37 -
    the owner, of the large first cover the reader kept open: "That isn't
    the open book - it's the last one I was reading / It should not be
    open when on the library screen"): going to the library stops the
    sound, keeps the place and CLOSES the book; its cover opens it again
    at its place ("Opening book" as for any book - quick, its index kept).
    So nothing in the library is held as "the open book": it may be
    downloaded, removed, moved, its cached copy dropped, at once. BUILT
    0.0.687 (every Delphi reader); ReaderTVOS / ReaderVega: to check.

### Phones, tablets and TVs

12. No bar of player buttons in the library; the Menu button is in the
    title line. A TV: OK held on a cover opens its menu, OK opens the
    book; Back in the library asks "Exit EpubReader?" (since 0.0.835, 8's
    remote table; until then it did nothing there). A touch
    screen: a tap opens the book, a hold opens its menu. BUILT.

**Opening shows what it is doing** (DECIDED 2026-12-03 13:56: "The
first launch of a book can take a while - need a progress pop-up there
as well (this kind of thing is already in VegaOS)"). Every reader:

- the book is read off the window's thread; the window never stops
  answering;
- a box over the page says what is happening - ReaderVega: a spinner
  and one line ("Opening <title>", "Reading <chapter>", "Starting the
  sound"; shown only when the wait has lasted a moment, so a quick step
  does not flash it; no dots at a line's end - they read as cut off).
  The Delphi reader: "Opening book", the title, a bar 0 - 100 and the
  stage ("Reading the book - the first time takes longest", "Finding
  the chapters", "Building the view");
- a book with nothing kept of it yet shows the page it was left at as
  soon as its package is read, the rest following behind the box.

- **a box over the window takes every control method** (zip 678 - the
  owner 2026-12-05 14:00, the Downloading box in Big Picture: "the dpad
  moved around the library. This means there is no way to press Cancel
  with the DPad"): its buttons are the pad's and the keys' alike - A /
  Enter its Cancel, B / Menu / Esc go on in the background (a download),
  nothing reaches what is under it; "Opening book" and "Getting books"
  take no button and no key until they are done. A NEW BOX OVER THE WINDOW
  IS ROUTED IN PadPress AS IN FormKeyDown (the pad and the keys come by
  two ways). BUILT 0.0.678.
- the box is at least 60 % of the screen's width, its shape kept - its
  words and bar grow with it (DECIDED 19:33, of the desktop's: "OK but
  way too small"; BUILT 0.0.604 for every progress box of the Delphi
  reader - Opening book, Getting books, a download).
- and then WIDENED to 80 % of the screen's width, its words the size
  above (DECIDED 2026-12-04 21:52, of the Steam Deck's: "The dialog is
  fine - size wise but the dialog should be wider - lets's make it
  80%"; BUILT 0.0.649 - uProgressFrame's FRAME_WIDE - every box).

The Delphi reader had this on phones, tablets and TVs (0.0.327 - 0.0.390);
BUILT 0.0.600 on the desktops and Big Picture too - the same path - not
seen there.

**Checking, cover by cover** (DECIDED, the owner 2026-12-07 13:54, a Shield
screenshot - 50 covers under spinners: "If they were checked in horizontal
library order with each changing its status when know the illusory
"stall" would go away"; "Note the clock is overwritten by checking X"):
a book's state comes with its library's list, so a list that comes shows
its books' covers one by one, every 30 ms, in the library's order (left to
right, row by row) - the veil off, or "Unavailable" - with "checking N"
counting down. The title's words have the room left of the hint and the
clock, cut with "..." - never under them. BUILT 0.0.736; SEEN on the
iPad 2026-12-08 ("Covers are 1 by 1"). Since
0.0.737 a list that comes leaves the covers where they are (no drawing
again unless the books themselves change); lists and proofs within 250 ms
are one update (the Shield had drawn its library 7 times in 10 s) - SEEN
0.0.737 (2026-12-07 14:10: "Far nicer"; the Fire TV Stick: one drawing at
a start, the update in place 210 ms).

## 3b. The look is the user's to choose

**DECIDED** (the owner, 2026-12-03): the grid and other look-and-feel
choices are settings the user changes - the number of columns, the
double-sized current book, dark mode, "with some more options TBD". A
TV's defaults may differ from a desktop's; the Apple TV's covers are "a
bit big" today (5 columns, fixed).

So the rules of section 3 are DEFAULTS, and each reader keeps the
choices in its own settings, per device. **Dark mode is ON by default**
(DECIDED 2026-12-04 23:32 - section 1, THE FIRST START; BUILT 0.0.653:
the Delphi reader with no settings file starts dark - SEEN WRONG
2026-12-05 00:09 on the Steam Deck: the menu's panel dark, the page and
every word light - the theme was never applied without a settings file;
mended 0.0.655. Also SEEN 00:13: Dark turned on from the menu left the
library's title and time dark grey on black (they took their colour only
when the library was drawn) - they follow the theme at once, 0.0.656;
the page's foot was right).

BUILT 0.0.595 in the Delphi reader (not seen), in the library's Settings
submenu: **Columns** - Auto, 3 .. 12, stepped left / right and round
again; a number is used as it is whatever the screen (the rows scroll;
the rule that keeps the large cover on the screen is NOT applied to
it); **Current book larger** - On (2 x 2 tiles) / Off (one tile like
the rest). Kept as "libraryColumns" (0 = Auto) and "libraryPlain". The
library behind the menu is laid out anew at each step, so the user sees
the choice as it is made. Dark mode was there already. The table below
was the proposal; a TV's own Auto is still OPEN.

**Font** (DECIDED 2026-12-03 13:00: "Could go in settings to keep it
out of the way"; BUILT 0.0.598 in the Delphi reader, not seen): Settings'
row in a book - Default (the device's own), then the reading fonts FOUND
ON THE DEVICE, stepped left / right; the page behind the menu is set
anew at each step. What to check: a font is offered only when the
system gives a face under that very name (asked for an unknown name it
gives a stand-in - not offered). None is shipped with the reader yet, so
the list differs by device and may be empty (OPEN: shipping a few open
fonts - a reading serif, a sans, one for dyslexia - so that every device
has the same list). The book's own fonts and its bold / italic are as
they were. Kept as "font" ('' = Default); a name not found on this
device (settings from another) reads as Default.

PROPOSED, not answered:

| Setting | Values | Default |
|---|---|---|
| Columns | Auto, or a number from 3 to 12 | Auto |
| Current book double-sized | On / Off | On |
| Dark mode | On / Off | as today - to become Theme (3b2) |

Auto is the device's own rule, always for a 16:9 screen and scaled by
the screen's shape as in 3.2:

| Device | Auto means |
|---|---|
| A desktop window, Big Picture, the Steam Deck | 8 |
| A TV (Apple TV, Vega, Android TV, Fire OS) | 6 - today 5, 6 and by width |
| A phone or tablet | by width (130 units a cover, at least 3) |

- A number chosen is used as it is, whatever the screen's shape; the
  large cover is still never taller than the screen.
- Where the choices live: one group of the library's menu (the menu
  plan's "Settings >", section 6), and a desktop window's View menu.
- In the settings file: `libraryColumns` (0 = Auto), `libraryLarge`,
  `dark`.

OPEN: the TV's number (6 is a guess between today's 5 and 6); the
options still to come. ("As the system has it": DECIDED 2026-12-07 -
the theme System, 3b2.)

### Storage - A GENERAL RULE FOR EVERY READER

**DECIDED** (the owner 2026-12-05 12:40, of "Book storage 100 MB, 25 MB
used" beside a 605 MB cached copy: "Add the storage menu to settings. Let
it limit cache size and download sizes. There must never be a situation
where the user fills up their storage. Storage should also be allowed on
external drives with their own limits. The order of usage of storage
should be user-definable. This is a general design rule"; his answers
12:4x: two limits per place, the cache gives way to a download, books
already stored stay where they are, places are drives found by themselves
AND folders chosen). BUILT 0.0.669 - 0.0.687 on the desktops and iOS
(each rule below says how far; section 7 has a row each); Android's
Download to, Add a folder and the TVs still to come (THE ZIPS, below).
"THE OPEN BOOK" in these rules is a book open ON ITS PAGE (a menu over
it): since 0.0.687 the library never has one behind it (13).

BEFORE 0.0.669 (why the rule was made): downloads went to the reader's Books folder (a desktop:
Documents/EpubUnum/Books; a Steam build: Books beside the program;
Android: the app's Books or the volume Download to chose; iOS: the app's
Documents/Books); cached copies to the SYSTEM'S CACHE folder, EpubUnum/
Books under it (Linux and the Deck: ~/.cache; Android and iOS: the app's
cache), named by a hash of the book's address - never the same folder,
and a book is in both only while it is downloaded from its copy or is the
open book (3.6). "Book storage" (storeMB) held only the books' indexes
and page layouts; the cache had no limit of its own (a copy was kept when
it fitted in half of the free space beyond 1 GiB, the least used dropped).

THE RULE:

1. **Never full.** Every place keeps 1 GiB free whatever its limits
   (STORE_RESERVE / STREAM_KEEP_FREE): nothing the reader writes - a
   download, a cached copy, an offer taken, an index - takes a place
   below it. "There must never be a situation where the user fills up
   their storage."
2. **The places.** This device's own storage (always there; first until
   the user moves it) and every drive the system mounts - an SD card, a
   USB drive, another disk - FOUND BY ITSELF (Windows: the drive letters,
   fixed and removable, not the system's; macOS: /Volumes but the
   start-up disk; Linux and the Deck: /run/media/<user> and
   /media/<user>; Android: the app's folder on each volume; iOS: none -
   only the app's own), and on a WINDOWED DESKTOP any folder chosen ("Add
   a folder..."). A drive found is LISTED but OFF until the user turns it
   on: nothing is written to a drive unasked. THE SYSTEM DRIVE (Windows'
   C:, the Mac's start-up disk, Linux's /) is NOT among the drives found:
   This device's own storage is the reader's own folder, wherever that is
   (a Steam build's Books beside the program - on MONSTER E:\SteamLibrary
   \...\Books, so C: is not offered at all - the owner 14:34: "If a book
   is on D there is no option to move it back to C"). OPEN, asked
   2026-12-05 14:34, not answered: whether the system drive is offered as
   a place too (off until turned on, as any drive). On a place: its downloads in
   `<place>/EpubUnum/Books`, its cached copies in `<place>/EpubUnum/Cache`
   (this device's own: as today).
3. **Two limits per place** (answer 1): **Downloads up to** and **Cache up
   to** - each Off, Auto, 100, 250, 500 MB, 1, 2, 5, 10, 20, 50, 100,
   200, 500 GB, 1 TB (the small sizes: the owner 12:45, "Some devices
   have extremely limited storage" - a device with less than the 1 GiB
   free keeps nothing new at all, and its page says what it has free).
   Off: that place takes none of it. Auto: downloads - all but the 1 GiB;
   the cache - today's rule (half of the free space beyond the 1 GiB).
4. **The order is the user's** (Move up / Move down): a new download, an
   offer taken or a new cached copy goes to the FIRST place in the order
   that is there now, on, turned on for that kind, and has room under its
   limit and above the 1 GiB. **DOWNLOAD BOOK ASKS** (DECIDED 2026-12-05
   14:14, the owner: "With C + D drives available if I download a book I
   am not asked if it should go to C or D"): with more than one place on
   that has room for the book, **Download to** lists them (each its free
   space, or "its cached copies give way"), the first in the order chosen
   - one press; THE PLACE DOWNLOADED TO LAST IS FIRST, when it has room
   (DECIDED 14:19, the owner: "If a drive has space and was the most
   recently downloaded location then it should appear at the top of this
   list - a sort of MRU for drives. This minimised user interaction";
   BUILT 0.0.683 - `downloadTo`), the others in the Storage order. The box
   (SEEN 14:19 on MONSTER, 0.0.682): titled "Download to", its line "873
   MB - the places with room for it, in your order", a row a place - its
   name and its free space ("This computer  851.5 GB free", "Drive D:
   475.4 GB free") - then Back (nothing downloaded). One
   place: straight there; none: "No room for this book"
   with each place's reason. A place that is OFF is not offered (Other
   drives - turn it on first). An offer BookManager sends is not asked
   about: the first place with room. BUILT 0.0.682 (the desktops, iOS;
   Android keeps its own Download to until its zip). The download's box
   names the place as the Storage page does ("Drive D:" - it said
   "Drive"). A book downloaded to ANY place is removable there (This book
   > Remove the copy on this device): the reader's own file wherever it
   put it, and anything in a place's EpubUnum/Books (0.0.684 - the owner
   14:21, a book downloaded to D: offered only Cover of this book).
5. **The cache gives way** (answer 2): a download that does not fit a
   place drops that place's cached copies - the least used first, never
   the open book's - when that makes room; else the next place. Nowhere:
   refused, saying why (the book's size, each place's limit and free
   space, what can be done). A cached copy that does not fit drops the
   place's own least used copies, else the next place; nowhere: not kept
   (the book streams as before).
6. **What is stored stays** (answer 3): a change of order, of a limit or
   a place added moves nothing BY ITSELF. **The user may move a downloaded
   book** to another place (DECIDED 12:47, the owner: "User should be able
   to move books to alternate storage if downloaded"): This book > **Move
   to...** - the places that are on and have room for it under their
   downloads limit; the book's entry, place and index go with it; the
   file is copied, checked whole, and only then the old one deleted.
   BUILT 0.0.685: This book's row "Move to...  on Drive D: >" (for a
   downloaded book with another place that has room - THE OPEN BOOK TOO
   since 0.0.686, the owner 14:35: "Forward the Foundation is on D: No
   option to move here" - it is closed first, its place kept, and its
   cover opens it from the new place; since 0.0.687 it is closed already,
   the library having no book open behind it - 13); a box "Moving" with its bar and
   Cancel (A / Enter, B / Esc too - routed for the pad and the keys); a
   book a place keeps is the reader's from then on (Remove). A limit
   LOWERED: cached copies over it go
   at once (least used, not the open book's); downloaded books are NEVER
   deleted by a limit - the place takes no more until it is under it (its
   row says so). A place turned off keeps its books (they are still
   read); it takes no new ones.
7. **A place that is away** (a card or drive out, a folder's share
   gone): its books are "away" (2.1), and it is passed over for new ones.
8. **THE STORAGE PAGE** - Settings > **Storage** (the row "Book storage"
   was; a page of its own as Controls is, since a submenu holds no
   submenu). ONLY THE PLACES THAT ARE ON (DECIDED 13:49 - the owner, of a
   computer's every drive on the page: "OK, loads of places to store on my
   laptop of course"; "OK" to this), then **Other drives  n >** - a page
   of the drives found that are off, each opening its page (Use this place
   On: it is on the Storage page from then, LAST in the order; turned Off:
   back under Other drives, its books still read); the order (Move up /
   down) is of the places on. BUILT 0.0.676. Each row: a place IN THE
   ORDER OF USE - its name ("This Steam
   Deck", "SD card", "Backup (E:)"), On / Off, and "books 1.2 GB, cache
   605 MB, 42 GB free" - then **Book indexes** (the old row: 100 MB ... -
   indexes and page layouts, in the settings folder), **Add a folder...**
   (a windowed desktop), Back. A place chosen opens ITS page: On / Off,
   Downloads up to < >, Cache up to < >, Move up, Move down, Clear the
   cache here (a question first), what is used, Back (to the Storage
   page).
9. **Kept** as `storage`: one object per place in the order of use -
   `place` ('' = this device's own; else the drive's or folder's path),
   `on`, `downloadsMB` and `cacheMB` (-1 Off, 0 Auto); a drive found
   that is not in the list is added at its end, off. Book indexes stay
   `storeMB`. `downloadTo` is the place downloaded to last - first in
   Download to while it has room (rule 4, 0.0.683, every reader; Android's
   own Download to kept it since 0.0.501).
10. **Every reader.** The Delphi reader on every platform (iOS: one
   place); ReaderTVOS and ReaderVega keep only cached copies - one place,
   Cache up to and Clear the cache.
11. **A cached copy is checked before it is used** (DECIDED 12:50, the
   owner: "The cache should be verified before it is used. I manually
   deleted it on Deck causing a System Exception earlier"): it is there,
   it is the size its library says (as before), and it ends as a ZIP does
   (a copy cut short or changed by hand) - else it is dropped and the
   book read from its server. A copy that cannot be opened when it is
   used (deleted since it was looked at) is passed over the same way: the
   book is read from its server, its audio streamed. BUILT 0.0.669, not
   seen. **The "Cached" marks follow** (the owner 12:52: "Remember to
   update cached markers"): a copy gone - cleared, dropped by a check, a
   limit, a download, or deleted by hand - takes its mark and its place in
   the Cached library with it at the library's next listing; Clear the
   cache here lists the library again at once.

THE ZIPS (each built and seen before the next): 669 the page and the
settings (places found, listed with what they hold, limits, order, on /
off, Clear the cache, Book indexes) - nothing obeys them yet but Clear -
and rule 11. DOWNLOADS AND OFFERS OBEY (rules 1, 3 - 5) - BUILT 0.0.677
on the desktops and iOS (Android keeps Download to until its zip), not
seen: Download book and a book BookManager sends go to the first place in
the order that is on, under its downloads limit with the book (this
device's own on a desktop: what Download book wrote there counts, not
EpubBuilder's books) and keeps 1 GiB free after it - that place's cached
copies deleted, least used first, when that makes the room (never the
copy the download is made from, else the open book's); none: "No room for
this book" with each place's reason; a desktop keeps a taken offer as a
download (its library, its limit, Remove). CACHED COPIES OBEY (rules 1,
3 - 6) - BUILT 0.0.679, not seen: a copy is looked for in every place's
Cache folder (the Cached mark, the Cached library, reading from it,
dropping it when the book is downloaded); a new one is kept in the first
place in the order whose cache is not Off and has room under its Cache up
to (Auto: half of what is free beyond the 1 GiB, its copies counted - as
before) - its own least used copies dropped for it, but only when that is
enough; none: not kept, the book streams. A place's Cache up to LOWERED
(or Off): its copies over it go at once, the least used first, never the
open book's. THEN, IN THIS ORDER (a zip each; numbers as they come):
Add a folder (a windowed desktop); then Android's Download to replaced,
and the TVs. (This book > Move to...: BUILT 0.0.685 - rule 6.)

BUILT 0.0.669, compiled 0.0.670, the places-on layout 0.0.676 (SEEN
2026-12-05 13:49 on MONSTER: This computer, Drive D: under Other drives 1,
turned on): Settings > Storage (the row was
Book storage - MENU_REVISION 13), a row per place: "books 1.2 GB, cache
605 MB, 42 GB free", "off - 42 GB free" or "not here now", then Book
indexes and Back; a place's page: Use this place (this device's own:
"always"), Downloads up to < >, Cache up to < >, Move up / Move down
(the neighbour named), Clear the cache here (when it holds any; Clear /
Keep; the open book's copy kept), Back; its use at the foot. The drives
found (Windows' letters, macOS' /Volumes, Linux's /run/media, /media,
/mnt mounts) are merged in each time the page opens, off. Kept as
`storage`.
