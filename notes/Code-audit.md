# The reader's code audit (zip 522, 2026-11-30)

Asked for by the owner (17:42: "there is a LOT of redundant code"; 17:54:
"go audit before I find more problems"). A report only - nothing in the
code is changed by it. Each group below says where the copies are, what
they should become, the risk of merging them and the bugs they have
already caused. Every merge is its own zip with NO change in behaviour
(except where a group says a bug goes with it), built and checked on
the devices as usual.

Scope: demos/EpubReader/src/uMain.pas (11,347 lines, 395 KB, 289
methods) and uStreamBook.pas (92 routines), with the units they call.
Not looked at here: EpubBuilder, BookManager, lib/ and fmx/.

## What was measured

- Methods never called: NONE in uMain (every method name is used outside
  its own declaration, the form file or another unit). The redundancy is
  repeated LOGIC, not dead code.
- The biggest methods (lines): PadMenuChoose 324, ShowLibrary 257,
  FormCreate 254, ShowCoverChoice 224, OpenBook 211, FormKeyDown 203,
  ScanTranscribed 183, PadPress 175, OpenClipAudio 115, ShowBooksMenu 113.
  The top 25 hold 3,348 lines - over a quarter of the unit.
- Platform branches: TouchBuild 34 places, FTV 24, iOS conditionals 39,
  Android conditionals 27; menu modes (MODE_*) 15.
- ShowLibrary is called from 33 places; SaveSettings from 30;
  BuildRecentMenu from 15.

## 1. "Can this book be read now?" - answered in seven places

The copies:
- BookThere (a path exists / a folder's listing has it / its folder not
  read) - DropMissingBooks, OpenRecent, ShowLibrary.
- BookExists (uBookImport: a path exists / Android's SAF query) -
  OpenRecent's re-check, BookOpenFailed (518).
- BookOnAwayVolume / OnMissingVolume (a card or drive taken out).
- StreamReachable (its BookManager or web library answering).
- BookAvailable = BookThere and not unreachable and not away - the
  library's faint covers, MENU_OPEN_BOOK, MENU_COVER, Download book.
- RehomeBooks' own nested Here (a fourth set of rules: a hidden
  library's streamed book counts as absent).
- OpenRecent re-tests all of these in its own order, re-lists the
  folders, then words three different notes.

Cost so far: zip 492's flag (one card away = no book anywhere gone) got
into BookThere only, so the library kept deleted books while Open failed
on them (517); BookExists said "there" where opening said ENOENT (518 /
519); OpenRecent called a stick that was in "taken out" (518).

To become: ONE BookState(AName): (bsHere, bsAway - its card / drive /
folder not there, bsUnreachable - its library not answering, bsGone -
its folder read and the book not in it), from the last listing, plus
one "open it now" check that may ask Android again. Every caller asks
it; the notes are worded from the state in one place. RehomeBooks'
"a hidden library counts as absent" becomes an argument, not a copy.

Risk: MEDIUM (every library view and Open go through it; the logs name
every decision - "is gone - taken off", "unavailable", "now read from
another copy" - so a change shows at once).

## 2. The library: listing and drawing are one routine, called 33 times

ShowLibrary lists every books folder (Android's SAF queries, the USB
drive, BookManager's and Public's lists), re-homes, drops the missing,
scans for new books, then frees and rebuilds every cover and lays them
out - all in the window's thread, at each of its 33 calls. A start shows
"library: showing" five times in two seconds (the Shield's log
17:32:47 - 49; "the library is shown twice" has been in Known, not done
since session 18).

Cost so far: the covers loaded from the built-in storage took up to
0.7 s each while the stick was written (16:21), the window stopped for
good after a big download (14:17 - suspected), and the cover chosen was
lost at every rebuild (520, 521).

To become: RefreshBooks (the listing, re-homing, dropping - once per
event: a start, a folder chosen, a download in, a library chosen, the
app back in front; the slow parts out of the window's thread) and
ShowLibrary (drawing what RefreshBooks found, keeping the choice). This
is uMain's split stage 4 (TLibraryView, Next item 6): do it with this
group, after group 1.

Risk: HIGHER (the heart of every reader); two zips - the split first
with no change, then the refresh moved out.

## 3. Telling the user something - two ways, chosen by hand each time

The copies: 9 ShowMessage calls (a system box - on a TV the one with
Android's raw words, 17:05) and 10 ShowNote calls (the reader's own
box), most written as "if TouchBuild then ShowNote(...) else
ShowMessage(...)" with the text written twice.

Already wrong: ShowCoverChoice (Cover of this book - IN THE TV'S MENU)
still uses ShowMessage four times ("This book has no pictures to choose
from.", "The cover was not changed: ...", "The book could not be read:
...", "Open a book first ..."): a system box on a TV. And zip 518 added
the "was not found" note twice itself (OpenRecent and BookOpenFailed) -
the pattern this audit is about.

To become: ONE Say(ATitle, AText) - the note on a phone / tablet / TV /
Big Picture, the box on a desktop - and every message through it; the
"not found" wording once (OpenRecent calls BookOpenFailed).

Risk: LOW. Quick, and it mends the TV's cover chooser.

## 4. Fetching a whole book - three routines in uStreamBook

The copies:
- An offered book taken in (TakeOffers' TakeOne: TLinkClient.Download,
  no progress, no cancel).
- A copy kept in the cache after the first Play (StreamCacheBook,
  "cache: keeping a copy": TLinkClient.Download or WebDownload, no
  progress, no cancel, no progress lines in the log).
- Download book (StreamDownloadBook: the cache's copy, BookManager or a
  web library - with progress, cancel, stall logging since 514 - 516).
- Four TLinkClient.Create calls with the same arguments; two wrapper
  streams doing nearly the same job (uStreamBook's TCountingStream and
  uLink's TLinkGrowStream - both "never sized ahead" since 516, only one
  counts).

Cost so far: 516's zero-filling fix had to be made in two places; a
cache copy of a big book still cannot be cancelled or followed in the
log.

To become: ONE FetchWhole(ABook, ATarget, AOnBytes) - from the cache's
copy, BookManager's /book or a web library's ranges - that all three
use; one counting, never-sized-ahead stream in uLink; one
"a client for this book's BookManager" function.

Risk: MEDIUM (downloads are what the Shield tests most today). No
change to the link itself (notes/Link-protocol.md unchanged but for
naming the one routine).

## 5. Keys: four places map a key to what it does

FormKeyDown (203 lines), TvKey (79), PadPress (175) and PadMenuChoose
(324) each decide what a key or a row means, by mode. The Steam Input
rule ("no key named in a program's own code") has been open since zip
217 for exactly this.

To become: keys turned into ACTIONS in one place (uReaderInput's tables
already exist for Steam), and one action dispatch by mode.

Risk: HIGH, and wide (every device's controls). Last - with the Steam
Input work, not before.

## 6. Smaller ones

- ShowStartMenu still carries the first start's two texts (iOS and
  Android) behind EmptyLibraryWords (520) - into EmptyLibraryWords.
- Two progress displays for one download: the dialog (514) and the bar
  at the foot (512) - kept as a design (Back = on in the background),
  but they share no code; one "download view" object would hold both.
- A book's identity is its FILE NAME in the index, the covers' MD5,
  RehomeBooks, DropDoubleBooks and RecentIndexOf (Next item 3c, and the
  lending library's need of a title id / copy id) - not a duplicate,
  but the rule every group above leans on; settle it before group 2.

## Done

- Group 3 in zip 523: Say(ATitle, AText) - every ShowMessage and
  ShowNote caller goes through it; OpenRecent's "not found" through
  BookOpenFailed (its words once).
- Group 1 in zip 526: BookState(AName) = bsHere / bsAway /
  bsUnreachable / bsGone, from the last listing - BookThere and
  BookAvailable gone into it; the library's faint covers, the menu's
  Open book / Cover, a book's "- unavailable", Download book,
  DropMissingBooks, the books' metadata pass and RehomeBooks' Here (the
  hidden library and "listed this time" kept as its own two tests) ask
  it. OpenRecent: its re-check (Android asked again - BookExists) as
  before, then one case on the state; the away / unreachable notes
  worded in SayNotReadable, gone in BookOpenFailed. Left as they are:
  StreamReachable of a folder (BookManagerUp, the twin's) and the
  preparation list's skip (it does not ask gone).

## Suggested order (one zip each, the owner's build after each)

1. Group 3 - Say(), the TV's cover chooser mended (low risk, visible).
2. Group 1 - BookState (the source of today's bugs).
3. Group 4 - FetchWhole and one stream.
4. Group 2 - uMain's split stage 4, then RefreshBooks out of the drawing.
5. Group 6 - the small ones, as their code is touched.
6. Group 5 - with the Steam Input work.
