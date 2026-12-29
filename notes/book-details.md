# Book details - narrator, genres and synopsis, from the files to every reader

Written in zip 742 (2026-12-07 19:05, the end of session 33) for a session of
its own. BUILT SINCE: step 3's page in the Delphi reader, zip 863 ("Book
details...", a menu page: notes/ui-design-3.md 5) - it reads the package and the
.m4b's tags itself (uReaderFiles: ReadBookDetails), so lib/ was not changed.
Steps 1, 2 and 4 are NOT built. Read this whole, then CLAUDE.md's rules, then
start at "The zips".

## Why

The owner (2026-12-07 18:58) tried Storyteller (open source, self-hosted, the
nearest thing to Creator - an EPUB and an .m4b in, an EPUB 3 with media
overlays out) on the IdeaPad (Ubuntu, GTX 1650) with Armada's EPUB and .m4b.
Its book page showed:

- the cover - the EPUB's in front, the audiobook's behind it, overlapping;
- the title, "by" the author, "narrated by" the narrator;
- the genres as chips (Fiction, Science Fiction, Action & Adventure, Space
  Opera, Alien Contact);
- the synopsis (the publisher's blurb, several paragraphs, italics kept),
  with Hide;
- its own controls (the processing state, Download as book / audio, a
  reading status "To read").

He asked "How can we do that?", was told the four steps below, and answered
(19:01): "All that including synopsis" - DECIDED: all four steps, the
synopsis included. 19:02: "We'll do this in a new session".

## Where the information is

Not looked at in Storyteller's code; it can only come from the two files:

- THE EPUB's package document (the .opf): dc:title, dc:creator (with
  file-as), dc:subject (genres), dc:description (the synopsis - often
  HTML-escaped markup: <p>, <i>, &lt;p&gt;), dc:publisher, dc:date, and in
  EPUB 3 `<meta property="media:narrator">`.
- THE .m4b's tags (MP4 'ilst' atoms): ©nam title, ©alb album, ©ART artist,
  aART album artist (usually the author), ©wrt COMPOSER (where Audible /
  Libation / OpenAudible put the NARRATOR - check on the owner's files),
  ©gen genre (one, or several joined by ',' / ';' / '/'), desc (short
  description), ldes (long description), ©cmt comment (sometimes the
  description), cprt, ©day. Plus the cover (covr).

THE FIRST THING IN THE SESSION - which file holds what, on the owner's own
Armada (the IdeaPad has both; ffprobe if installed):

    ffprobe -hide_banner "Armada.m4b" 2>&1 | grep -iE "title|artist|composer|genre|desc|comment"
    unzip -p "Armada.epub" "*.opf" | grep -iE "dc:description|dc:subject|narrator"

(the file names as they are; if the EPUB has more than one .opf, the one
META-INF/container.xml names). Ask him to run it on two or three books of
different origins before deciding the precedence below.

## What exists today (2026-12-07, 0.0.741)

- lib/Epub.Book.pas, TEpubBook.ReadPackage (about line 1262 - 1340): reads
  Title, Creators, CreatorFileAs, SUBJECTS (dc:subject, kept in order,
  empty ones skipped - already there), Language, Identifier, Publisher,
  Date, and from the metas cover, EPUB_WRITER_META, file-as, media:active-
  class, media:duration. NOT READ: dc:description, media:narrator.
  The package document is read at every open (CreateIndexed too, through
  OpenFile - CONFIRM that ReadPackage runs on the indexed path before
  relying on it); nothing of the metadata is in the saved index, so adding
  fields there needs NO INDEX_VERSION / LAYOUT_CACHE_VERSION change (the
  rule is about Epub.Xml's tree and the walker) - check SaveIndex once.
- lib/Epub.Writer.pas: TEpubWriter.Narrator (property, about line 238)
  writes `<meta property="media:narrator">` and removes the book's old one
  (about lines 1675 and 1772); the new metas are gathered in Metas and put
  in by AppendChildren(Meta, Metas). NOT WRITTEN: dc:description,
  dc:subject. ONLY EpubConsole sets Narrator (--narrator, EpubConsole.dpr
  about line 258); CREATOR NEVER DOES.
- demos/EpubBuilder/src/uBookMatch.pas: reads an .m4b's ilst tags itself
  (TagText, about line 397; BOX_NAME, BOX_ALBUM, BOX_ALBUM_ARTIST,
  BOX_ARTIST, about line 435) for the drop box's matching. The place to add
  ©wrt, ©gen, desc, ldes, ©cmt.
- The readers: no page shows a book's details. The library's per-book menu
  is "This book" (tools/gen_reader_menu.py's THIS_BOOK submenu: Download,
  Remove, Move to..., Cover - menu revision 30). OK / Enter / a tap on a
  cover OPENS the book - that stays.
- The link: BookManager's /books lists path, title, author, size, ... (see
  notes/Link-protocol.md); no narrator, genres or synopsis. ReaderTVOS and
  ReaderVega are written from that note.

## The four steps (DECIDED 19:01 - "All that including synopsis")

1. CREATOR WRITES IT INTO THE BOOK IT MAKES (standard EPUB 3, so any reader
   shows it): the narrator as media:narrator; the audio's genres as
   dc:subject and its description as dc:description - ONLY WHERE THE EPUB
   HAS NONE (the book's own are kept - the publisher's EPUB is the better
   source; to confirm with the owner after the ffprobe look). The writer
   learns Description and Subjects (as Narrator); Creator fills them from
   uBookMatch's tags. Creator's window may show / let the user edit the
   narrator before a build - ASK (not decided).
2. lib/ READS IT BACK: TEpubBook.Description (dc:description, the first;
   kept as written - markup or escaped markup - and a plain-text helper for
   display: paragraphs kept, tags dropped, entities decoded, NEVER
   rendered as HTML) and TEpubBook.Narrators (media:narrator - there may
   be several; EPUB 2 books sometimes name the narrator as a dc:contributor
   with role "nrt" - read that too).
3. A BOOK PAGE IN THE READERS: the cover, title, author(s), narrator(s),
   the genres as chips, the synopsis (scrolling; on a TV scrolled by the
   remote). Opened by a new row in "This book" ("About this book" / "Book
   details" - THE OWNER'S WORDS TO ASK) - a menu table change
   (gen_reader_menu.py, MENU_REVISION up) and so in every reader, Steam
   too. ASK: also from the page's own menu while reading? what the page's
   buttons are (Read / Play from it? Back only?) - one question at a time.
   The page is a box over the window: routed in PadPress AND FormKeyDown
   (the standing rule), Back / a tap beside = back to the caller (729).
4. STREAMED BOOKS: BookManager (uManager / uLink's /books) and bookmanagerd
   (fpcBookManager, its own repository) send narrator and subjects in
   /books; the synopsis is long, so probably not in /books but asked when
   the page opens (a new call, or a field of /book's answer) - a LINK
   CHANGE: notes/Link-protocol.md in the same zip, ReaderTVOS and
   ReaderVega later in their own sessions (one repository's zips at a
   time). The Public library's library.json gains the same fields.

## The zips (suggested - small, one thing each)

1. lib/: Epub.Book reads Description and Narrators; Epub.Writer writes
   Description and Subjects (only where the book has none) - PACKAGE
   REBUILD (EpubUnum -> EpubUnumFMX -> dclEpubUnumFMX, then the programs),
   an FPC build of lib/ if set up; EpubConsole --info prints them (and
   --narrator exists already) so the owner can check a book from the
   command line.
2. Creator: uBookMatch's tags (narrator, genres, description) to the
   writer; its log says what it took from where.
3. ui-design.md: the book page DECIDED / PROPOSED (with the owner's words);
   NOTE: ui-design.md is 126.5 KB - this entry takes it past 128 KB, so
   THE SPLIT into notes/ui-design-1.md, -2.md ... (64 KB or less each, by
   sections; ui-design.md then only an index) goes in this zip, and the
   owner is told at the top of the reply (the rule at the top of
   CLAUDE.md).
4. The readers' book page (uMain; the menu tables).
5. The link: /books' fields and the synopsis call (uLink, uManager,
   uStreamBook; notes/Link-protocol.md); then bookmanagerd's zip in
   fpcBookManager.

## Not decided (ask, one at a time, when the work reaches it)

- Which wins when the EPUB and the .m4b disagree (genres, synopsis);
  whether the .m4b's genres are added to the EPUB's or only used when it
  has none.
- The row's name; where else the page opens from; its buttons.
- Storyteller's two overlapping covers (the book's and the audio's): today
  epubunum keeps ONE cover per book (ui-design 1.6a, 3.5; the cover
  chooser) - show both on the book page? Offer, don't assume.
- Whether the library itself shows anything of it (the narrator under the
  title, a genre filter / order) - offer later, not part of "all that".

## Not to do

- Never render a synopsis as HTML (it comes from a file: text only).
- Nothing looked up on the internet (no Open Library / Audible calls) - the
  files only; an online lookup was offered once (the ISBN lookup) and not
  taken up.
- Copyrighted test books stay local: the owner sends the commands' output,
  not the files; nothing of a synopsis is committed or quoted in notes.
