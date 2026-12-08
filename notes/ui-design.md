# The readers' UI: what is decided, and why

THE READERS' NOTE ONLY (the owner 2026-12-05 11:31: "This is only for
Reader though, Creator will have it's own design later"): Creator
(EpubBuilder) gets a design note of its own when its design is begun -
its UI is not written here. BookManager's own window (section 9) is here
by the owner's word of 2026-12-04 ("All UI changes belong in
notes/ui-design.md") - a reader's other end.

For whoever writes or changes a reader: the Delphi reader here (Windows,
macOS, Linux, Steam Big Picture and the Steam Deck, Android, iOS),
WhisperBooks/ReaderTVOS (Apple TV, Swift) and WhisperBooks/ReaderVega
(Fire TV on Vega OS, React Native). The aim (the owner, 2026-12-03): every
reader has the same UI and the same functions. The Apple TV's and Vega's
layouts are the closest to what is wanted - a starting point, not the
specification: rows may be grouped, changed, added or removed as the
work goes on.

ReaderTVOS AND READERVEGA TAKE ON AS MUCH OF THIS NOTE AS IS PRACTICABLE
(the owner 2026-12-05 11:39: "TVOS + Vega are coming soon and they will
take on as much of the main ui-design as practicable"): section 7's
OWED rows are their list; what cannot apply to a reader that keeps no
files or has no touch screen is said there. Their code-only pairing is
written for link 2 (`Link-protocol.md` 12), once.

How the data moves is in `Link-protocol.md`; this note says what a reader
shows, where it gets it and what it must check first. Keep it in step: a
change to a rule below changes this file in the same delivery.

ITS SIZE (the owner 2026-12-05 10:26: "ui-design.md can grow a little
more if needed but warn urgently if it gets to 128k - it's an important
document"; 2026-12-07 10:49: "At 128k split ui-design into 64k or smaller
blocks"): this note is NOT split at the notes' ~60 KB; AT 128 KB IT IS
SPLIT, by its sections, into blocks of 64 KB or less (notes/ui-design-1.md,
-2.md ...; ui-design.md then only says which sections each holds) and the
owner is told. `tools/project_check.py` warns from 112 KB, fails at
128 KB, and fails a block past 64 KB.

Each rule carries one of:

- **DECIDED** - the owner asked for it or accepted it.
- **BUILT** - in the Delphi reader, with the version it came in. "Seen"
  means the owner ran it; otherwise it has only been written.
- **PROPOSED** - put to the owner, not answered. Do not build from it.
- **OPEN** - nobody has decided.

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

### A window on a desktop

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
    book; Back never leaves the app (the menu's Exit does). A touch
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
clock, cut with "..." - never under them. BUILT 0.0.736, not run. Since
0.0.737 a list that comes leaves the covers where they are (no drawing
again unless the books themselves change); lists and proofs within 250 ms
are one update (the Shield had drawn its library 7 times in 10 s).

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

## 3b2. Themes - a table of them, in Settings (DECIDED 2026-12-07 10:33; ANSWERED 10:43 - 10:54; PART 1 BUILT 0.0.714, PART 2 0.0.720)

The owner, 2026-12-07 10:33 (after asking how Light and Dark will look
on an Onyx Boox Go Color 7 Gen II and its monochrome twin, the Go 7): "I
think that a table-driven "Themes" settings option would be a good
addition. This would allow the user to alter the defined default light +
dark themes as well as include more variants and some e-ink options".

DECIDED: **Themes** in Settings, driven by a table; the built-in Light
and Dark can be ALTERED by the user; MORE VARIANTS; E-INK OPTIONS.

ANSWERED 2026-12-07 10:43 (the owner, to the five questions below): "If
the user wanted to change one of the colours we could show a HSV Colour
definition box"; "That sounds mostly good." (1) "The Theme options look
OK for now but I think there should be one "User-Defined" Theme"; (2)
"Pick colour = left/right HSV rows - pop-up"; (3) "Not testable until I
get one but if we can identify e-ink then yes"; (4) System - "A good
addition"; (5) the menus and the library themed - "A good addition". So
DECIDED: the built-in list below as it is, plus ONE User-Defined theme;
a colour is picked in a pop-up of H, S and V rows stepped Left / Right;
an e-ink device that can be told starts on E-ink light; System is a
choice; a theme colours the menus and the library too. What is still
the writer's (PROPOSED) is marked so.

WHY E-INK NEEDS ITS OWN (worked out 10:26 from today's colours - a 16-grey
screen, 0 black .. 15 white; not seen on a device): Light - page 15,
text 2, word lit 13, sentence lit 14, note 14, link 5; Dark - page 2,
text 13, word lit 5, sentence lit 3, note 3, link 10. In both the
sentence and the notes are ONE SHADE from the page (gone), the word two
or three. Kaleido 3 (the colour Boox) is a monochrome panel under a
colour filter: text as sharp, colours soft at 150 ppi, dark colours near
grey - Dark's amber word and navy sentence look like dark greys.

A THEME (PROPOSED): one row of the table - a name and every colour the
reader uses today, by its role, plus how the lit word and sentence are
MARKED (e-ink wants marks, not tints):

| Role | Light (today) | Dark (today) |
|---|---|---|
| Page | FBF7EF warm paper | 1E1E1E |
| Text | 222222 | D8D8D8 |
| Word lit (fill) | FFE08A | 6B5310 dark amber |
| Word lit, Learning | 8FDC9E | 2F6E3C |
| Sentence lit (fill) | DCE8F7 | 2A3850 |
| Note's background | EDE6D6 | 2C2C34 |
| Link | 1A5FB4 | 7AB8FF |
| Window, contents panel / its text | (system) | 2B2B2B / E0E0E0 |
| Menu / its row chosen | FBFAF7 / D9E5F6 | 23262E / 34405A |
| Learning's band | BFE8C6 | 1E5A2C |
| The chosen cover's frame | FFD400 | FFD400 |
| Word mark (NEW) | Fill | Fill |
| Sentence mark (NEW) | Fill | Fill |

The marks: Word - Fill, Box (a frame round it), Fill + Box; Sentence -
Fill, Underline, None. A frame or a line is seen on any screen; a pale
tint is not.

THE BUILT-IN THEMES (PROPOSED - the list and the colours to settle):
- **Light** and **Dark** - today's, as above.
- **Sepia** - a warmer, darker paper, brown text.
- **Black** - a true black page (phones' OLED screens), grey-white text.
- **High contrast** - white page, black text, strong yellow word.
- **E-ink light** - white page (FFFFFF), black text; the word a mid-grey
  fill (A0A0A0, 9 of 15 - black text still reads on it) with a box; the
  sentence underlined; notes a rule down their left side, no tint;
  links in the text's colour, underlined.
- **E-ink dark** - black page, white text; the word boxed in white (or a
  606060 fill, 6 of 15); the sentence underlined; the rest as E-ink
  light.

ALTERING (10:33 "alter the defined default light + dark themes"; 10:49
below): the built-in rows in the table never change; a built-in theme
the user alters is kept as its changes beside the built-in's name, and
its list row says so ("Dark - changed"); "Back to the built-in" undoes it
(PROPOSED: the words).

**User-Defined** (DECIDED 10:43 "there should be one "User-Defined"
Theme"; 10:49: "User defined is an extra theme option - it can be a basic
one. It is always considered to be in a changed state even if unused"):
ONE MORE ROW of the list, not made from the others: it starts from basic
colours of its own - LIGHT'S (the owner 10:54: "The User starting colours
can be either those for light or dark - makes no difference"; Light's
taken), and it is ALWAYS
"changed" - its colours are the user's from the start, kept in the
settings even if never altered or used, and it has no "Back to the
built-in". (A writer's reading of 10:43 - User-Defined as a copy of the
built-in one changed - was asked and set aside by 10:49.)

WHERE (PROPOSED): Settings' **Dark mode** row (On / Off) becomes
**Theme** - its value the theme's name, Left / Right step through the
list with the page (or the library) behind the menu drawn anew at each
step, as Font and Columns do (3b). Its submenu, **Change this theme**:
a row per role - OK opens THE COLOUR'S POP-UP (below; the palette of
named colours proposed at 10:33 is replaced by it) - the page redrawn at
each step; the two marks as lists. Kept as "theme" (its name)
"themeChanges" (a built-in theme's changes, by theme and role) and
"themeUser" (User-Defined's colours, every role); an old settings
file's "dark" read once - true = Dark, false = Light.

THE COLOUR'S POP-UP (DECIDED 10:43: "Pick colour = left/right HSV rows -
pop-up"; 10:52: "Hue can be 0-359 while Saturation and Lighness can be
0-255 so steps of 8 (may double later)"; 10:54, asked HSL or HSV:
"Lightness - i think will be more understandable to users"): a small box
over the page, titled by the role ("Word lit"), with three rows - **Hue**
(0 - 359 degrees), **Saturation** (0 - 255), **Lightness** (0 - 255) - each
stepped Left / Right, round again at the ends (PROPOSED); a swatch of the
colour, and the page (or the library, or the menu, for their roles)
behind it drawn anew at each step. HSL: Lightness 0 is black, 255 white,
128 the colour at its fullest; Saturation 0 a grey (an e-ink screen's
greys). STEPS OF 8 on every row (Saturation and Lightness: the owner's;
Hue: the writer's reading of "steps of 8" - 45 steps round - not
answered); "may double later" (16). OK keeps the colour; Back leaves it
as it was. A desktop also shows its hex (RRGGBB) and takes one typed
(PROPOSED). A colour stored as RRGGBB, shown as H / S / L: a stored
colour between the steps is shown at its own values and stepped on from
there (PROPOSED).

THE LIST (DECIDED 10:43 "look OK for now"): Light, Dark, Sepia, Black,
High contrast, E-ink light, E-ink dark, **System** (Light or Dark as the
device's own setting says, followed when it changes - 3b's OPEN "as the
system has it", answered) and **User-Defined**.

THE MENUS AND THE LIBRARY (DECIDED 10:43): a theme colours them too - the
menu, its chosen row, the library's page and words, the boxes (the
download's, the move's) - the roles in the table above; today they follow
Light / Dark through colours of their own in the code.

DEFAULTS: Dark stays the first start's theme (section 1, 0.0.653) -
EXCEPT AN E-INK DEVICE THAT CAN BE TOLD (DECIDED 10:43: "if we can
identify e-ink then yes"): E-ink light. Android tells a Boox by its maker
("ONYX" - PROPOSED; other e-ink makers' names to look up). TO SEE: only
when the owner's Boox Go Color 7 Gen II comes ("Not testable until I get
one").

EVERY READER (PROPOSED): the table is the same for every reader (the
Delphi reader, ReaderTVOS, ReaderVega) - one file, notes/reader-themes.json,
and a generator as the menus have (tools/gen_reader_menu.py,
notes/reader-menu.json), each reader's own table made from it.

BUILT 0.0.714 - PART 1 OF 3 (the owner 11:14: "next", after the three
parts were offered; not compiled): the table - tools/gen_reader_themes.py
writes uReaderThemes.pas, notes/reader-themes.md and .json (revision 1;
every colour above as a role, the two marks; the e-ink rows checked 2 or
more of 16 greys from the page); Settings' Dark mode row is **Theme**
(menu revision 17), Left / Right (a tap a step) round Light, Dark, Sepia,
Black, High contrast, E-ink light, E-ink dark, (0.0.719) Colour e-ink,
System, the page, the
library and the menu in it at each step, kept as "theme" (and "dark");
System by FMX's IFMXSystemAppearanceService, followed on
TSystemAppearanceChangedMessage (a device that does not say: Dark); the
menus, the progress / move boxes, the cover's frame, Learning's band and
a dark theme's panels from the theme; the word's frame and the sentence's
line drawn by the page view (TEpubView.WordMark / UnitMark). A desktop's
View > Dark mode and its button: Light / Dark. NOT YET: the links
underlined and the notes' rule in the e-ink themes (their notes are a
grey 3 of 16 from the page instead); PART 2 - a theme's colours changed
("Dark - changed", Back to the built-in), User-Defined, the HSL pop-up;
PART 3 - an e-ink device found and started on E-ink light.

BUILT 0.0.720 - PART 2 OF 3 (the owner 12:14: "continue"; not compiled):
Settings' **Theme colours** (after Theme; its value the theme it changes;
**"Modify Theme Colours"** since 0.0.722 - the owner 12:35: "rather than
labelling it Theme Colours - Modify Theme Colours"; the page's title too)
opens a page: a row per role (its words - Page, Text, Word read ... - and
its RRGGBB), **Word mark** (Colour / Frame / Colour and frame) and
**Sentence mark** (Colour / Line under / None) stepped Left / Right (a tap
a step), **Back to the built-in <name>** when a built-in theme has been
changed, and Back. A role's OK opens THE COLOUR'S POP-UP: Hue, Saturation,
Lightness (Left / Right, steps of 8 - Hue 0 .. 352, the others 0, 8 .. 248,
255, round again; a colour between the steps starts from its own values),
Keep (its RRGGBB) and Cancel (Back too); the page, the library and the
menu behind it change at each step, Cancel takes it back, Keep keeps it.
CHANGED 0.0.722 (the owner 12:34: "It would be better if the HSL has a
small abount of preview text with highlights that would reflect the
current settings before they were applied"): the steps change only A
PREVIEW in the pop-up (the menu's picture area; the box wider) - a few
lines of text on the theme's page, the sentence read marked and the word
read in it marked as the theme marks them (the Learning word's colour
when that is the role), a link underlined, a note on its background, the
colour chosen in its role, and a swatch of the colour beside them (the
roles the text does not show - the menu's, the cover's frame - are seen
there); KEEP PUTS IT IN (the page, the library, the menu), Cancel changes
nothing. SEEN on the Shield 12:41 (a screenshot: Page - Black, the preview
right) - but the box 60 % wide and the preview a third of that high hid
Hue and Cancel; the owner: "Making this slightly wider will allow more
lines to be visible - maybe 80%?" - 0.0.723: the box 80 % of the window's
width, the preview 20 % of its height. SEEN 12:46 (a screenshot: the text
on one line, the note's strip tall, Cancel still off the box): "A note at
the foot can now be 1 row which will give us 2 more if the image to the
right is not as high"; "Keep 0000000 - that's the Hex Colour..." -
0.0.724: the preview AS HIGH AS ITS LINES NEED - its text 85 % of the
menu's, the words measured across the box (one line at 80 %), the note
one line, the swatch square at that height; the colours shown as
"#RRGGBB" (Keep, the Modify Theme Colours page's rows). SEEN 12:54 (the
text on two lines, Cancel still off): "The sample text can be of a
slightly smaller size than defined by fonts. It's only an illustration
for colour styling. This will make the preview 1 line less allowing for
the Cancel button"; "It looks like the colour #000000 is attached to the
Keep - put that in the caption - Hex #000000 right aligned and it'll look
better" - 0.0.725: the preview's text 60 % of the menu's; the title's
right "Hex #RRGGBB" (uPadMenu's NextTitleRight, new); Keep alone.
A built-in theme changed: Theme's value "<name> - changed". **User-Defined**
is after the built-in themes in Theme's list (then System): Light's colours
written for it at the first start and kept, always the user's - no "Back
to the built-in"; dark when its page is (its panels, a pad's glyphs).
Kept as "themeColours": a line each, "<theme>.<role>=RRGGBB",
"<theme>.wordMark=...", "<theme>.sentenceMark=..." (System changes Light's
or Dark's, whichever it shows). A desktop's typed RRGGBB: DROPPED (the
owner 12:58: "There is no need for keyboard entry on desktop - this is
only really for extremely fussy people"). Hue's step: 8, ANSWERED 13:02
("That's fine"). NOT YET: PART 3 - an e-ink device found (when the Boox
comes).

SCREEN PREVIEW - A TESTING AID (the owner 2026-12-07 10:57: "Is it
possible to add an optional monochrome screen shader for testing. This
would allow easy simulation of a mono device without purchase"; 10:58:
"As this is only for testing there is no need for it on non-Skia
platforms"; 11:00: "OK, build it"). BUILT 0.0.713 (not compiled): a
book's Settings, only with "debug": true in the settings file (0.0.715:
shown to everyone - the owner 11:50: "I can't connect to the shield over
USB to set debug. Just default to on for now"; 0.0.717: "DEBUG" AGAIN - it
is turned on by About's Build chosen 7 times, section 6) - **Screen
preview**: Normal, Mono e-ink, Colour e-ink, stepped Left / Right; never
kept. The page view (Skia on every build) is drawn into a layer through
a Skia colour filter: Mono - each pixel's brightness (Rec. 601) rounded
to 16 greys (E Ink Carta); Colour - saturation 0.45, white at 0.88, 16
levels a channel (E Ink Kaleido 3, ROUGH - the real one when the Boox
comes). Text, highlights, notes and the book's pictures are filtered.
THE LIBRARY TOO since 0.0.716 (the owner 11:56: "The preview should be
available on library too"): the row in the library's Settings as well,
and an FMX effect on the library (TEpubPreviewEffect, DisablePaint: its
picture drawn instead of the library's) doing the same sums on the CPU -
the covers, their labels and frames, the titles; slower than the page's
(every pixel each time the library is drawn). The menus are not filtered. Not shown: refresh,
ghosting, 300 / 150 ppi, the front light. TO SEE: Light and Dark in Mono
e-ink - the sentence highlight and the notes as good as gone (the
greys worked out above).

SEEN 2026-12-07 12:12 (the owner, 0.0.718 - the Shield): "The Screen
Previews are really effective at simulating the difference. Naturally
there will be issues with refresh but we can't work around those until a
real device is available" - refresh and ghosting wait for the Boox.

COLOUR E-INK (DECIDED 12:14: "Add a Colour e-Ink theme what would show the
highlights better"; BUILT 0.0.719, theme revision 2): white page, black
text, an AMBER word (FFC800) with a frame, a SKY-BLUE sentence fill
(9CCFFF), light-orange notes (FFD9A0), strong blue links (0044CC), an
orange cover frame (FF6A00). Through the preview's Kaleido sums the word
is 7 levels from the page, the sentence 4 (and another hue), the notes 3;
on a monochrome screen 4, 3 and 2 greys - gen_reader_themes.py checks
both. After E-ink dark in the list.

COLOUR E-INK DARK (DECIDED 12:20: "Do a dark colour e-ink theme as well";
BUILT 0.0.721, theme revision 4): black page, white text, an AMBER word
(B07800) with a white frame, a BLUE sentence fill (245C96), brown notes
(5A3E1C), light-blue links (7AB8FF), an amber cover frame (FFB000).
Through the Kaleido sums the word is 8 levels from the page, the sentence
6 (5 from the word), the notes 4; white text 9 - 10 levels from every fill;
on a monochrome screen 7, 5 and 4 greys. After Colour e-ink.

ASKED 2026-12-07 10:33, ANSWERED 10:43 (above): (1) the built-in list;
(2) how a colour is chosen; (3) e-ink devices' first theme; (4) System;
(5) the menus and the library. User-Defined: ANSWERED 10:49 and 10:54
(ALTERING above). The pop-up: HSL, steps of 8 - ANSWERED 10:52 - 10:54.
Hue's step: ANSWERED 13:02 - 8. THE POP-UP SEEN 12:58 (0.0.725, the
Shield): "Finally - a nice dialog" - the title "<role> - <theme>" with
"Hex #RRGGBB" at its right, the preview (one line of text, the note's
line, the swatch), Hue / Saturation / Lightness / Keep / Cancel all in the
box. THEMES DONE but PART 3.

## 3a. Opening a book

1. **A book plays by itself when it is opened: from the place it was
   left, or from its start when it is new.** DECIDED (the owner,
   2026-11-29 and again 2026-12-03). BUILT, seen with a book of the
   computer's own. The same when the book read last is chosen again in
   the library - since 0.0.687 it was closed when the library showed (3.13),
   so it is opened again ("Opening book", briefly) and plays from its
   place. Not in Learn to read.
   "Its start" is where the NARRATION starts, not always the first clip:
   a built book's title page can be timed at the audio's end (its words
   matched to the closing credits), and a reader that begins at the
   first clip plays the last seconds and turns to the last chapter. A
   new book starts at the last place, within its first 500 clips, where
   the audio's time goes back by more than a minute; when there is none,
   at the first clip. BUILT 0.0.568 in the Delphi reader, not run.
2. **A streamed book's sound comes from the copy on the device once
   there is one**, not from the network. BUILT 0.0.565 on the desktops
   (their player plays whole files: the audio is copied out of the kept
   copy); the phones, tablets and TVs play it where it lies in the copy.
3. A desktop's FIRST Play of a streamed book, before the copy is in,
   asks BookManager's `/slice`. FFmpeg 8.1 could not play the `/slice`
   of a bookmanagerd (2026-12-03): the server's answers did not say
   `Connection: close`, so FFmpeg read the whole 232 MB to ask again on
   the same connection and found it closed. Mended in bookmanagerd's
   delivery 20 (not run yet); `Link-protocol.md` section 5 has the rule
   for every server. With an older bookmanagerd the first Play fails and
   the next one, a few seconds later, plays from the copy. SEEN
   2026-12-03 with bookmanagerd 0.0.20: sound 0.4 s after Play.
4. **The sound first: the copy waits.** A streamed book's whole copy
   for the cache (2) starts 10 s after the book is opened and is kept to
   20 MB/s, so the sound's `/slice` is never starved by it (the Shield,
   2026-12-06 19:05: "a definite issue starting sound and synching ...
   Ender had a long pause" - the copy took the Wi-Fi while the sound
   waited). Every reader that keeps a copy. BUILT 0.0.702; SEEN on the
   Shield 19:13: "OK, that's better". Link-protocol.md has the rule.

**Closing a book** (DECIDED, the owner 2026-12-07 13:49: "When pressing
Back to exit a book there is a brief but notable pause - Show a pop-up
dialog like the Opening book one simply saying "Closing Book""): Back,
the system's Back and the menu's Library stop the sound at once and show
"Closing book" (the title, "Keeping your place") while the place is kept,
the book closed and the library listed. BUILT 0.0.735, not run.

## 3c0. The page's foot

**DECIDED** (the owner, 2026-12-04 16:04: "The time could also show in
the reading screen at the bottom right in status bar with title /
author bottom left status bar (keep the bar size)"): the strip under the
text keeps its height and its percentage in the middle; at its LEFT the
book's title and authors ("Foundation - Isaac Asimov"), at its RIGHT the
time (HH:MM:SS) where the library shows it (3.10: Big Picture, a TV);
each cut with "..." before it would reach the percentage, left out on a
page too narrow for them. BUILT 0.0.647 (TEpubView.FooterLeft /
FooterRight), not seen.

## 3c. The page with a pad or a remote

**DECIDED** (the owner, 2026-12-03: "The joypad's D-pad should be able to
step through the audio with matching highlighting. Use the same plan as
tvOS does to start"). The Apple TV's plan is the one for every pad and
remote; it may change as it is used.

| Control | On a page |
|---|---|
| Up / Down | the paragraph before / the next one: the reading and the highlight move there, and a book that is playing reads on from there. Held, it keeps moving |
| Left / Right | the sentence before / the next one. Left first goes to the start of the sentence being read; again, or within 1.5 s of its start while playing, to the one before |
| Play / Pause (a pad: its lower face button) | play, pause |
| Back (a pad: its right face button) | the library the book was opened from (the owner: "[B] should return to the calling library"). In the library Back does NOTHING - the book is opened by choosing its cover (3.13) |
| Menu (a remote: Select / OK; a pad: Start) | the page's menu |
| A pad's Select / View | Select library - the libraries' rows; choosing one shows it, Back closes the rows (the same in the library and in a menu). BUILT 0.0.580, not run; the owner: "it may prove a nice way to select the library to use" |

- Nothing lit yet: the first press lights the sentence in the middle of
  the page.
- The step is always to a place that has sound: a paragraph without any
  (a heading) is passed.
- The line being read is kept in view; the page is never moved away
  from the reading by these controls.
- A book with no sound: Up / Down move the text a little, Left / Right
  a page.

BUILT: ReaderTVOS (the model); the Delphi reader on Android TV and Fire
OS since 0.0.498 - 0.0.500; a game pad (Big Picture, the Steam Deck, a
pad in a window) 0.0.570, not run. The Delphi reader's pad keeps what a
remote has no button for: the triggers (chapter back / on), the upper
face button (dark mode), the left face button (say it again, Learn to
read), Select / View (the library). The shoulders do nothing since
0.0.571 and the right stick since 0.0.572 (DECIDED: "Unbind the shoulder
button actions"; "the stick scroll - turn that off. When paused the
D-pad can do the scrolling"): THERE IS NO FREE SCROLLING with a pad -
the page moves only with the reading, by the D-pad's steps, paused or
playing. **The menu's Controls page lists exactly what the buttons do
now** (DECIDED) - a change to a control changes that page in the same
delivery. OPEN: Every page reachable (Up at
a chapter's top = the chapter before - ReaderVega's rule) in the Delphi
reader and ReaderTVOS.

**Every control method can open the menu, in every state** (a rule
since 0.0.601): a pad's Menu / Start, a remote's Menu, a finger's menu
button - and the keyboard's Esc, on a page AND in the library (in a menu
Esc is Back). From 0.0.577 to 0.0.600 Esc did nothing in the library
and a keyboard alone could not reach its menu. What to check when a
key or button is taken away from one screen: that each method still
has a way to the menu there.

**The keyboard is the pad** (DECIDED 2026-12-03 19:12: "ESC = This
Menu, make <Enter> = [A] and <BackSpace> = [B]. Arrow Keys already =
DPad"). One table for every reader with a keyboard:

| Pad | Key | On a page | In the library | In a menu |
|---|---|---|---|---|
| A | Enter | play / pause | open the cover chosen | choose |
| B | Backspace | the library | nothing | back |
| D-pad | the arrows | paragraph / sentence | the cover chosen | the rows, a value |
| Menu / Start | Esc | the menu | the menu | back |
| Select / View | Tab | Select library | Select library | Select library |
| (none) | Page Up / Page Down | the chapter before / after | - | - |
| (none) | Home | the start of the book | - | - |
| (none) | End | Contents (the chapter list) | - | - |

**These are ALL of a page's keys** (DECIDED 19:51: "There should be no
other bindings in-page other than those specified"). "The start of the
book" is its first SPOKEN word (rule 3a's narration start), not its
first page. The Delphi reader's old letter keys - P, Space, D, L, R,
[ ] - are gone (0.0.607; End is Contents since 0.0.608: "pointless
making it jump to end"); the menu has what they did. A windowed
desktop's own commands with Ctrl (open a file, find, text size) are its
menu bar's and are left.

The mouse (DECIDED 19:35 - 19:51): its buttons are A and B IN MENUS
ONLY - left chooses a row; right is B: back, which in a submenu is the
menu it was opened from. Outside a menu: a cover's click opens that
book; on a page a click does NOTHING - not even on a word ("In book
Left click sets the current word and jumps there (bad)"; "stray clicks
can mess things up"). The wheel and a drag move the page by hand.
Learn to read keeps its click on a word (that mode's way of saying
one). BUILT 0.0.607 (the reader's menus had never taken a right click
until then), not seen.


**Playing and paused** - what the readers have defined, gathered here
2026-12-03 (the owner: "We have player pause actions defined in one of
the other readers"):

| | While PLAYING | While PAUSED |
|---|---|---|
| The page | follows the reading: the line read is kept in view, moved there AT ONCE (ReaderTVOS, the owner: scrolling smoothly "should only happen when not playing") | stays where it is put; moved by hand it glides smoothly |
| Up / Down (a paragraph) | the sound goes on from the new place - unless that is the clip already lit (a held key must not start it again and again) | the place moves; the first word there is lit (ReaderVega's way - DECIDED 20:09; ReaderTVOS clears the highlight and is to follow); the place is KEPT at once; Play starts from it |
| Left / Right (a sentence) | plays from that sentence | lights it; Play starts from it |
| Play / Pause | pauses, the place kept at once | plays from the place - the first clip at or after it |
| Free scrolling (a wheel, a stick) | NONE: "Stop this UNLESS the player is paused" (2026-12-03); a pad has none at all | a mouse's wheel moves the page by hand; "When paused the D-pad can do the scrolling" |
| The screen | kept on | may sleep (ReaderVega keeps it on in both - its answer 2) |
| Left for another app (a TV) | silence unless Play in the background is On | stays paused on coming back |

**THE RULE** (DECIDED 2026-12-03 20:09): "the while paused actions
should do what the other bindings do but leave the pause state alone"
- every control does paused what it does playing, except that nothing
starts the sound but Play. "This also allows the reading of ePub with
no audio ... as they will always be treated as 'Paused'": A BOOK WITH
NO SOUND IS A BOOK THAT IS ALWAYS PAUSED - the same steps (a paragraph,
a sentence, a chapter, the start of the book), the sentence at the
place lit, the wheel free. ReaderVega is the model ("the last one
before this lot and we started defining a proper UI"). Play in the
background is not a desktop's.

BUILT in the Delphi reader: the wheel's rule 0.0.609; a book with no
sound stepped by paragraph and sentence with its sentence lit 0.0.610
(it had moved the text a little / a page) - neither seen. A book with
sound was this way already (GoClip: paused, the place is shown and
Play starts there).

## 3d. The control method

**DECIDED** (the owner, 2026-12-03): "The last used control method
should be deemed the current control method. ALL menus should show the
correct bindings for the current method. So if the last used control was
stick-based we show stick controls everywhere and if it was keyboard /
mouse we show keyboard bindings."

1. A reader that can be driven in more than one way keeps ONE current
   method: the one the last input came from - a pad's button; a key; the
   mouse (a click on a cover, a word or a menu, the wheel). A TV's remote
   is its only method; a finger on a touch screen names no keys.
2. Everything that names a control follows it at once, also while it is
   on the screen: the hints at a menu's foot (a pad's buttons as the
   platform draws them - Steam's glyphs - or the keys' names), and the
   Controls page, which is the method's OWN list (a pad's buttons and
   what they do; or the keyboard and mouse's keys - they are not the
   same functions row for row).
3. Never a button's letter or a key's name written into a text that is
   shown whatever the method ("press A", "Esc: back").
3a. **Several pads at once** (DECIDED, the owner 2026-12-04 01:03:
   "rare but valid ... the current control method should be the pad
   that last provided input"): THE PAD IN USE is the one whose button
   was pressed (or stick pushed) last; until any is used, or once that
   one is disconnected, the first connected - one is always assigned
   while any pad is connected. Its glyphs, its name and its picture are
   the ones every menu and the Controls page show. BUILT 0.0.635, not
   run (TSteamPad: a press is new per pad; "pad: in use now - <name>").

4. **The same directions do the same thing in every method**
   (DECIDED: "When in a menu the up/down/left/right keys should control
   the menu. When reading they should do what the D-pad does"): a
   keyboard's arrows are the D-pad - in a menu the rows and values, in
   the library the cover chosen (Enter opens it), on a page the
   paragraph and the sentence (3c). A key pressed while a menu is open
   never reaches what is behind the menu. BUILT 0.0.579, not run.

BUILT in the Delphi reader: the foot's hints since 0.0.454 (a key in a
menu, a pad's press); every key, the mouse and the Controls page 0.0.578,
not run.

**THE CONTROLS PAGE** (the owner, 2026-12-03 22:25: the "proper control
page" before Android). DECIDED: a picture beside the rows - the selected
row's button or keys lit - for every method; its rows come from ONE
table (tools/gen_reader_input.py's CONTROLS: a row per use, with its pad
actions, its keys and mouse, the parts lit), so the pad's page and the
keyboard's can never say different things. The pads' models: Xbox
Series, PS5 (DualSense), the Steam Controller (the owner's GLBs, one
armature and a press animation per button). WHICH PAD SHOWS WHICH
(DECIDED, the owner 22:33): "Any Playstation = PS5; Steam Controller =
itself + Steam Deck; XBox = itself + anything else" (Switch, generic
...) - every pad has a picture. A TV keeps its Remote page (0.0.509).
BUILT 0.0.621, not run: the table, and the keyboard and mouse's page - a
keyboard (the main block, Home / End / PgUp / PgDn, the arrows) and a
mouse DRAWN by the reader on the left of the rows, the keys it uses
named, the others faint, the selected row's keys and mouse button lit in
the readers' amber. BUILT 0.0.622, not run: the pad's page with the pad's
picture on the left (the model by the pad in hand, one PNG per button
rendered in Blender by tools/render_pad.py: the pad posed at the press,
the button lit amber - the D-pad's arm only); a row of two buttons
shows them in turn; the picture is the DEFAULT layout's button (a player
who rebinds in Steam sees Steam's glyph for his binding in the row, the
default's in the picture). No pictures rendered or staged: the rows
alone, as before. ReaderTVOS and ReaderVega have one method each.
LAYOUT (DECIDED, the owner 2026-12-03 23:59 - the Shield's Remote page
as the model: "The right pane scrolls while the left pane highlights
button. This will need laying out differently owing to image aspect
ratio"; chosen: "Picture above, rows below"): ONE box, its title, the
picture across its width, the rows under it scrolling, the foot's
hints; the box 80 % of the window's width (no wider than 1.3 heights),
the picture at most 42 % of the window's height. The tall TV remote
keeps its picture BESIDE the rows. BUILT 0.0.628, not run (uPadMenu's
NextPictureHeight / PictureArea). SEEN 0.0.630 (Windows, Big Picture, the
three pads). A box the window cuts short shows a WHOLE number of rows,
never half of the last (every pad menu; BUILT 0.0.632, not run). A pad
swapped while the page is open: the page is made again for it, on the
same row (BUILT 0.0.633, not run). (The page following a pad swap:
0.0.633, below.)
THE STEAM DECK (DECIDED, the owner 2026-12-04 00:18: the keyboard and
mouse page is "not relevant for Steam Deck anyway"): on the Deck the
Controls page is ALWAYS its own controls' page, whatever was used last.
BUILT 0.0.629, not run.

## 3e. What a reader remembers between runs

**DECIDED** (the owner, 2026-12-04 23:42: "There as several things that
persist such as current library, book, dark mode, text settings etc.
Add those to ui-design"). Every reader keeps these on its own device
and comes back to them as they were left; a user who never changed one
gets its default. The Delphi reader keeps them in EpubReader.json (the
key in brackets; the settings folder - `%APPDATA%\EpubUnum`,
`~/.config/EpubUnum`, the app's own on a phone); ReaderTVOS and ReaderVega
in their own stores - which of these they keep: TO CHECK (section 7).

| What | Kept as | Default (nothing kept yet) |
|---|---|---|
| The library shown (Select library) | `library` | Public; Private when paired; Downloaded when it has books of its own (1, THE FIRST START) |
| The library's books, the one read last first - so the book being read is the large first cover, one press away (13) | `recent` | none |
| Each book's place (the word, the document and the word in it), how often and when it was opened, its title, author, year, genre and identity | `recent`: `word`, `doc`, `docWord`, `opens`, `lastOpen`, `title`, `author` ... | the book's start (where its narration starts) |
| Dark mode | `dark` | ON (0.0.653) |
| The library's order | `librarySort` | Recent |
| Columns, Current book larger (3b) | `libraryColumns`, `libraryPlain` | Auto; larger |
| Show unavailable books | `hideUnavailable` | On (shown, faint) |
| Text size | `textSize` | the view's own (a Steam Deck's larger) |
| The page's font | `font` | the device's |
| Reading speed | `speed` | 1.0 |
| Highlight, Highlight type, Highlight word | `highlight`, `highlightTrailing`, `highlightWord` | sentence; whole; word on |
| Play in the background (a phone, tablet, TV) | `playInBackground` | Off |
| A TV's remote pictures | `remotePresses` | On |
| The store's size (Book indexes) | `storeMB` | the device's default |
| The storage places, in their order of use, each on / off with its two limits (3, Storage - from 0.0.669) | `storage` | this device's own, on, Auto / Auto; drives found: off |
| Download to's first place: the last place downloaded to (Android since 0.0.501, every reader 0.0.683) | `downloadTo` | the built-in Books folder |
| The books Download book wrote (a desktop removes only those) | `downloads` | none |
| Android's books folders chosen | `booksFolders` | none |
| The pairings: this reader's id, its tokens, each BookManager's id | `linkId`, `linkTokens`, `linkIds` | made at the first pairing |
| The link site: its key (secret), in an account, the pairings by ticket | `siteKey`, `siteClaimed`, `siteTokens` | none |
| An iPhone / iPad: BookManager's address typed | `managerHost` | none |
| Where each paired BookManager was last reached - asked there all the time (5; Link-protocol 4) | `linkHosts` (id=host:port) | none - the first announcement or Look on this network |

NOT remembered: the book OPEN when the reader closed - it starts in the
library, the book read last the large first cover (13); the cover
selected; a menu's place; the clock (3.10). Debug notes (`debug`) is
written every time, set by hand.

## 4. An empty library says why

**AN EMPTY LIBRARY IS LEFT** (DECIDED 2026-12-05 14:07, the owner, of
Downloaded left empty in Big Picture: "If you are left with an empty
library you should switch to private if available or public if no
private"): a library that has nothing to show is not shown - Private
instead when a paired BookManager is on the network and has answered,
else Public. Not in a run's first 5 s (the look window, 2.4), not while a
paired BookManager's list is coming, not while a library chosen waits for
a pairing (1.5); never away from Public (it is always there - its list
may still be coming). The choice is kept as if the user made it. BUILT
0.0.680 (every Delphi reader); OWED to ReaderTVOS, ReaderVega. The words
below are for what is left: Public before its list has come, or a
library with every book hidden as unavailable (3, Show unavailable books
Off). The title line is shown empty too, in every layout (3.7 - Big
Picture hid it until 0.0.680).

Never a bare "No books". BUILT 0.0.560 - 0.0.562 on the desktops (the
phones and TVs word their own box of rows):

| The library shown | What it says |
|---|---|
| Downloaded, nothing in it | how to open a book, and that Select library has BookManager and Public |
| BookManager, in the first 5 s after a start | "Looking for BookManager on this network..." |
| BookManager, one heard but not paired | its name, and that this device is not paired with it |
| BookManager, paired, of link 1 (0.0.690) | "<name> needs updating" - nothing is sent to it |
| BookManager, paired, did not prove the pairing (0.0.690) | "<name> could not be checked" - nothing is sent to it |
| BookManager, paired, no list or no books | "No books from <name> yet" |
| BookManager, none heard | that none is heard, and to start it |
| a web library | that its list has not come |

The words name what the user can actually reach: "File > Select
library..." only where there is a menu bar; "the menu's Select library"
in Big Picture and on a TV.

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
    "paired - 27 books", "paired - getting its books", "paired - not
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
words; its last row is Back (a finger has no Back button); the pad's B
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
0.0.730, not run: Settings is Look and Feel, Font (a book),
Storage (the library), Play in the background (touch), Sign out, Controls,
Books folders (0.0.731); in a book Look and Feel has only Theme, Modify Theme Colours and
Screen preview. Its Back is Settings, on its row. No deeper.
**No Back rows; Reading** (DECIDED, the owner 13:37 - 13:46: Settings,
Look and Feel, then "Remove Back from Storage, Select Library, This Book,
Highlighting, Combin reading menu options Speed, Text Size, Reading Mode
into a new menu option called Reading (no Back). These changes make nearly
all menus non-scrolling"): BUILT 0.0.731 - 734, not run. No submenu, nor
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
bar still closes.

**The library with a book selected** (DECIDED 09:10): Open book, then
"This book" - a submenu of Download book, Remove the copy on this
device and Cover of this book (each only when it can be done; the
submenu's row left out when none can) - then the library's own rows.
BUILT 0.0.588, not seen.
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
Highlighting, Settings, About, Exit.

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

TO SEE (0.0.708, the Shield): two presses within 2 minutes - one row in
Recall, the second's time; one more after 2 minutes - a second row; OK
held - the menu and no new row; Recall's newest row is the last short
press.

## 7. Where each reader stands (2026-12-03; rows of 2026-12-04 and 2026-12-05 added)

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
Downloaded: TO SEE on 0.0.700); the iPad NOT YET.

| | Delphi desktop | Big Picture / Deck | Android, iOS | Apple TV | Vega |
|---|---|---|---|---|---|
| Reading modes: Normal / Learning / Bedtime / Recall; Library order into Settings (6b) | 0.0.705, not run | built from 0.0.705; the Steam builds are 0.0.700 ("bedtime not being important there" - the owner 21:09) | 0.0.705 - the Shield SEEN 2026-12-07 night (Recall found the place); 0.0.708 bookmarks changed, not run | not built (and maybe never - 6b) | not built (and maybe never - 6b) |
| Themes, table-driven (3b2) | part 1 0.0.714, Colour e-ink 0.0.719, part 2 0.0.720 - not run | part 1 0.0.714, not run | part 1 0.0.714, not run | not built (reader-themes.json to follow; reader-menu.json's DARK is THEME) | not built (the same) |
| Screen preview - Mono / Colour e-ink (3b2; "debug" only - everyone in 0.0.715 - 0.0.716; the library too 0.0.716; debug by About's Build x 7, 0.0.717) | 0.0.713, not run | 0.0.713, not run | 0.0.713, not run | not wanted (a testing aid) | not wanted (a testing aid) |
| The cache's copy waits for the sound (3a.4) | 0.0.702 | 0.0.702 | 0.0.702 (seen: the Shield) | TO CHECK | TO CHECK |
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

- The menus (section 6).
- Download book and the remote library's view (1.6).
- Where BookManager's Account... belongs (9.2).
- The list of offered books taken (5).
- Reading modes (6b): which devices keep Bedtime besides the TVs ("more
  suitable for TV-based builds"); the default mode's name - Normal or "Reading" (the
  owner's word, 20:40); a real long press on the pads and keys. (The
  2 minutes and the 12: answered 2026-12-07, 6b - 20 kept, the current
  bookmark moved within 2 minutes; 0.0.708.)
- Themes (3b2): part 3 only - an e-ink device found, when the Boox comes.
- (The cache's size: DECIDED 12:40 - 3, "Storage - a general rule".)

**Offered, not answered** (gathered 2026-12-05 from CLAUDE.md's "Next",
where they were the only record - the owner's to take up or drop):

- THE WORDS OF A BOOKMANAGER THAT HAS NOT PROVED THE PAIRING (zip 690, the
  writer's - 5): "paired - checking / could not be checked / not
  answering" in the link panel, "<name> could not be checked" in an empty
  Private library.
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
  it". OPEN.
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
  on the network now") (5).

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
