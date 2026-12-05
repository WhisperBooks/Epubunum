# The readers' UI: what is decided, and why

For whoever writes or changes a reader: the Delphi reader here (Windows,
macOS, Linux, Steam Big Picture and the Steam Deck, Android, iOS),
WhisperBooks/ReaderTVOS (Apple TV, Swift) and WhisperBooks/ReaderVega
(Fire TV on Vega OS, React Native). The aim (the owner, 2026-12-03): every
reader has the same UI and the same functions. The Apple TV's and Vega's
layouts are the closest to what is wanted - a starting point, not the
specification: rows may be grouped, changed, added or removed as the
work goes on.

How the data moves is in `Link-protocol.md`; this note says what a reader
shows, where it gets it and what it must check first. Keep it in step: a
change to a rule below changes this file in the same delivery.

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
     unavailable, not shown)"). Never the open book; never while the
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
     an author. The cover shown is the best copy: the open book, then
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
6. **Labels on a cover.** BUILT.
   - "Downloaded": the book is read from a file on this device and the
     view is BookManager's or a web library's; in Downloaded's own view,
     only a book that came from a library or sits in the reader's own
     Books folder.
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

### A window on a desktop

10. **The library has its own bar; the reading controls are not shown
    there.** DECIDED: "The top toolbar has no useful functions for the
    library screen." BUILT 0.0.562 (seen). The bar: Select library,
    Open a book, the order, the title line (its Back to the book button
    went in 0.0.577 - rule 13). With a page showing, the reading bar is back, its
    first button Library.
11. **No File > Library.** DECIDED ("Remove"). BUILT 0.0.562.

### Getting back to the open book

13. **From the library, a book is opened in ONE way: by choosing its
    cover - the open book too.** DECIDED (the owner, 2026-12-03: "[A]
    opens the book (same thing)"; of the other ways, "disable those as
    well"). BUILT 0.0.576 - 0.0.577 in the Delphi reader: in the library
    a pad's Back and Select / View, the keyboard's Esc and the library
    bar do not return to the book. The open book is the large cover, the
    first one, so it is one press away.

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
| Dark mode | On / Off | as today |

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

OPEN: the TV's number (6 is a guess between today's 5 and 6); whether
dark mode gains "as the system has it"; the options still to come.

## 3a. Opening a book

1. **A book plays by itself when it is opened: from the place it was
   left, or from its start when it is new.** DECIDED (the owner,
   2026-11-29 and again 2026-12-03). BUILT, seen with a book of the
   computer's own. The same when the open book is chosen again in the
   library. Not in Learn to read.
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
| The store's size | `storeMB` | the device's default |
| Download to (Android: the last place) | `downloadTo` | the built-in Books folder |
| The books Download book wrote (a desktop removes only those) | `downloads` | none |
| Android's books folders chosen | `booksFolders` | none |
| The pairings: this reader's id, its tokens, each BookManager's id | `linkId`, `linkTokens`, `linkIds` | made at the first pairing |
| The link site: its key (secret), in an account, the pairings by ticket | `siteKey`, `siteClaimed`, `siteTokens` | none |
| An iPhone / iPad: BookManager's address typed | `managerHost` | none |

NOT remembered: the book OPEN when the reader closed - it starts in the
library, the book read last the large first cover (13); the cover
selected; a menu's place; the clock (3.10). Debug notes (`debug`) is
written every time, set by hand.

## 4. An empty library says why

Never a bare "No books". BUILT 0.0.560 - 0.0.562 on the desktops (the
phones and TVs word their own box of rows):

| The library shown | What it says |
|---|---|
| Downloaded, nothing in it | how to open a book, and that Select library has BookManager and Public |
| BookManager, in the first 5 s after a start | "Looking for BookManager on this network..." |
| BookManager, one heard but not paired | its name, and that this device is not paired with it |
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

- **"In touch with BookManager" only for a paired one** (zip 660, the
  code review of 2026-12-05 - not the owner's words): the link panel
  said so, and let Done be chosen, after ANY call that reached the
  reader - /info of anybody on the network too. Now after the first
  call that carries a good token. BUILT 0.0.660, not compiled.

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
no book selected, (2) in the library with a book selected, (3) in a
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
submenu holds no submenu.

**Submenus are a stack** (DECIDED, the owner 2026-12-03 09:10: "Submenus
should be stack-like - i.e. close one and the calling menu is visible"):
whatever closes a submenu - Back, B, Esc, the Menu button, a tap beside
the box, its Back row - shows the menu it was opened from, on the row
that opened it; closing THAT closes the menu. BUILT 0.0.588 (587 had the
Menu button and a tap beside close everything). One level deep today.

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
| Library (no book selected) | Select library, Library order, Open a book (Android: Books folders), Settings >, Exit |
| Book (a cover selected or held; titled with the book) | Open book, Download book, Remove the copy, Cover of this book |

Reading > : Highlight, Highlight type, Highlight word, Dark mode, Play in
the background (phones and TVs), Learn to read. Settings > : Dark mode,
Book storage, Controls (a TV: Remote), About. The title "epubunum".

Already DECIDED and BUILT, whatever the menus become:

- The page menu's first row is Play or Pause, named for what it does now.
- The library's menu shows no row that does nothing there.
- Exit is not shown on iOS; on a TV the menu's Exit is the only way out.
- Every button is shown as its glyph with a pad and as its key with a
  keyboard; a Steam build defines every button through Steam Input.

## 7. Where each reader stands (2026-12-03; rows of 2026-12-04 added)

| | Delphi desktop | Big Picture / Deck | Android, iOS | Apple TV | Vega |
|---|---|---|---|---|---|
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
| Streams from BookManager | yes (0.0.567 and bookmanagerd 0.0.20, seen) | not run | yes | yes | yes |
| Streams from Public | yes | yes | yes | yes | yes |

"Not checked" means this note's writer has not read that reader's code
against the rule - do so before relying on the cell.

## 8. Not decided

- The menus (section 6).
- Download book and the remote library's view (1.6).
- Where BookManager's Account... belongs (9.2).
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
   program's Library tab. Send to phone (the Reader tab) still offers
   the fetch folder's books only.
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
