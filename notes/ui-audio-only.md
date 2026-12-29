# The readers' UI: audiobooks only

Everything that is ONLY an audiobook's - an .m4b, .m4a or .mp3 book with no
words to show - as opposed to our own books (EPUBs with their sound and
their words timed). What both share is in `notes/ui-design.md` and its
parts and is not said again here; nor is anything here true of our own
books. Asked for by the owner, 2026-12-19 14:05: "create a new
notes/ui-audio-only.md and note everything related exclusiverly to
audiobooks as opposed to our own books". It takes the place of
`notes/audiobooks.md` (zips 813 - 814), which is gone.

The marks - DECIDED, BUILT, PROPOSED, OPEN - are those of
`notes/ui-design.md`. WHERE NOTHING ELSE IS SAID, WHAT IS HERE IS BUILT
0.0.813: how it is done now, not what the owner chose.

WHERE IT STANDS (the owner 2026-12-19 14:51, after 0.0.817 was sent): "OK,
needs work but its functional". A FIRST VERSION THAT WORKS, NOT A FINISHED
ONE. What he means by "needs work" he has not said; what is known to be
missing or wrong is section 9, the questions for him section 10. His picture
(14:40) was of Windows; no word yet of Android, iOS, the Mac, Linux or the
Deck.

## 1. The owner's words

- 2026-12-19 13:35: "I want to extend the capabilities of reader to also
  play AudioBooks. These will, obviously, not have any words to print on
  the screen but displaying the cover, chapter etc on screen along with
  Play/Pause/Fwd/Rew makes sense. Fwd/Rew can do 10s jumps with >> and <<
  handling chapter jumps. At least we'll try it this way to start. If an
  m4b is used then good chapter info can be retrieved. mp3 will be more
  difficult - even the name of the book may be problematic."
- 2026-12-19 13:56, asked whether Bedtime should work for audiobooks:
  "bedtime for all books".
- 2026-12-19 14:18: "The audiobook version should also work with Android
  and iOS".
- 2026-12-19 14:42, of one that BookManager listed and the reader could not
  play ("FFMpeg cound not open...."): "These should be streamed exactly the
  same way audio is".
- 2026-12-19 14:51: "OK, needs work but its functional, Writer it all up".

So DECIDED: a screen with the cover, the chapter and the player's buttons;
10 s steps; `<<` and `>>` the chapters (a first try); Bedtime; Android and
iOS too; streamed as a book's sound is.

## 2. Where it differs from our own books

| | Our own book | An audiobook |
|---|---|---|
| Files | one .epub | one .m4b / .m4a, or one or many .mp3 |
| On the screen | the page, the word or sentence lit | the cover, the chapter, the place, five buttons (3) |
| The small step (Left / Right) | a sentence | 10 s |
| The big step (Up / Down) | a paragraph | a chapter |
| Its place | a word | seconds from the book's start |
| Chapters | the contents list, or the audiobook's it was built from | the file's, or a file each (6) |
| Cover in the library | the book's, changed with Change cover | the file's own, or a picture beside it (7) |
| Reading modes | Normal, Learning, Bedtime, Recall | no Learning (5) |
| A bookmark in Bedtime | a sentence (its clip) | a second |
| Prepared in the background | yes | nothing to prepare |
| Opened from | the library, File > Open, BookManager, Public | a desktop: File > Open, then the library; Android, iOS: the library; everywhere: a server's library (8) |
| Known by | its identity, else its file's name | its first file's name and its folder's (6) |

## 3. Its screen

In place of the page, in the theme's colours. A window clearly wider than
high has the cover on the left; any other has it on top. Every size goes by
the window's. From the top:

1. the title, the author, "Read by ..." (each left empty when not known);
2. the chapter's name, and "Chapter 3 of 24" (not for a single chapter);
3. the chapter's bar, with the time in it and the time left ("-12:40");
   a press on it goes there;
4. five round buttons: `<<`, -10 s, Play / Pause, +10 s, `>>` - `>>` faint
   in the last chapter;
5. the place in the whole book: "1:02:10 of 11:30:00 (9 %)";
6. what went wrong, when something did.

A press anywhere else does nothing (in Bedtime it is a bookmark). The
window's status line says "<title> - audiobook, 11:30:00".

## 4. Its controls

| Control | Does |
|---|---|
| Left / Right; the tool bar's two sentence buttons | 10 s back / on |
| Up / Down; Page Up / Down; the tool bar's two chapter buttons | the chapter before / the next |
| Play / Pause, Enter, a pad's lower face button | play, pause |
| Home | the book's start |
| End, the menu's Contents, the contents panel | the chapters; one chosen is gone to |
| Back; the menu's key | as on a page |

- Every step goes on playing when it plays; paused, it moves the place and
  Play starts there.
- Chapter back goes to the start of this chapter; within 3 s of that
  start, to the one before. Past the last chapter there is no step.
- A 10 s step goes over the join of two files as if there were none.
- Opened, it plays at once from where it was left. Played to its end it
  stops there; the next Play, or opening it again, is from the start.
- The speed (the slider; the menu's Reading) is as a book's.

Left / Right are the 10 s because they are pressed most on a remote: not
the owner's words (10).

## 5. Its menu, and Bedtime

- Reading mode: Learning is faint and does nothing - no words. The tool
  bar's Abc does nothing either.
- **Bedtime and Recall** - DECIDED (1), BUILT 0.0.814, not seen. The rules
  are ui-design-3.md 6b's: the book plays on and any press is only a
  possible bookmark; 2 minutes; 20 kept; no sleep timer. An audiobook's own:
  a press anywhere on its screen counts, its five buttons and its bar too;
  the bookmark is a whole second; a row in Recall adds the place in the
  chapter, chapters being long ("23:41:07 - Chapter 12, 14:20").
- Change cover, Download, Remove and Move to... are not there for one (it
  may be a folder of files).
- STILL THERE THOUGH THEY DO NOTHING FOR ONE: Highlighting, the text's size
  and font, Follow reading; the desktop's Find. To be faint or left out: 10.

## 6. What is read out of the files

| | M4B / M4A | MP3 |
|---|---|---|
| Name | the album tag, else the title, else the file's name | the album tag; with none, one file: its title, else its name; many files: their folder's name |
| Author | the album's artist, else the artist ("Various Artists" is nobody) | the same |
| Read by | the narrator tag, else the composer when not the author - where many audiobooks put the reader | the same |
| Chapters | the chapter track or Nero's list, whichever has more | CHAP frames; else OverDrive's markers; else each file is a chapter |

- "(Unabridged)" and "(Abridged)" are left out of a name. A folder called
  "Disc 1", "CD 2", "Part 3", "MP3" or "Audio" is not a name: the folder
  above it is.
- **Many .mp3 files are one book** when any one of them is opened and the
  others IN THE SAME FOLDER have the same album tag - or, with no album
  tag, names that differ only in their numbers ("Dune 01.mp3",
  "Dune 02.mp3") or that all begin with a number ("01 - Arrakis.mp3").
- Their order: the disc and track numbers when every file has its own, else
  the names', numbers counted as numbers (2 before 10).
- A chapter that is a file is named by its title tag, else by its file's
  name without the number in front ("03 - The Duke.mp3": "The Duke") - not
  when every file says the same, or only the book's name: then "Chapter 3".
- **A book is named by its first file** (0.0.816), whichever was opened, with
  its folder's name - and the one above a "CD 1" - for many books have a
  "01.mp3". So it has one cover and one place. A file added to its folder
  joins it, its place kept.
- A file that is not sound, or is damaged, is refused, and why is said; in
  a books folder it is left out of the library (the log says so) and tried
  again after 10 minutes - it may have been still copying.
- Not read: copy-protected files (Audible's .aax and .aa); .flac, .ogg,
  .opus and .wma.

## 7. Its cover

The picture in the file (one of the first three of an .mp3 book); else
cover.jpg or folder.jpg (.jpeg and .png too) beside it; else the library's
made one, with the title and the author.

Read in a thread, never while the library is drawn (0.0.817): at a start a
server is not heard yet, and the made cover put in then stayed for good. One
with no cover is read again.

An EPUB and an audiobook of the same title and author both show: one is no
edition of the other (0.0.816 - until then the library's "one cover across
editions" hid one of them).

## 8. Where each reader stands

"Works" is the owner's 14:51 on Windows, no part of it named; "not seen" is
built and nothing heard of it.

| | Windows | Mac, Linux, Big Picture / Deck | Android (phone, tablet, TV) | iOS | Apple TV, Vega |
|---|---|---|---|---|---|
| The screen and its controls (3, 4) | WORKS (its look SEEN in 0.0.816) | 0.0.813, not seen | 0.0.816, not seen | 0.0.816, not seen | - |
| Chapters and tags of an .m4b | SEEN 0.0.816 (14 chapters, by their names) | not seen | not seen | not seen | - |
| .mp3 books (6) | not seen | not seen | not seen | not seen | - |
| Bedtime and Recall (5) | 0.0.814, not seen | 0.0.814, not seen | 0.0.816, not seen | 0.0.816, not seen | - |
| Opened with | File > Open; its cover | the same; Big Picture its cover | its cover | its cover | - |
| Found in the books folders | no (10) | no (10) | 0.0.816, not seen | 0.0.816, not seen | keep no files |
| Streamed from a server (below) | WORKS, 0.0.817 | 0.0.817, not seen | 0.0.817, not seen | 0.0.817, not seen | - |
| The lock screen | - | - | none, as for books | 0.0.816, not seen | - |

**Android** (0.0.816): audiobooks are found where books are - the books
folders chosen in Settings, and the reader's own Books folder on the device,
a card or a drive - and their folders. A folder of .mp3 files for each book.
"Adding books" shows while they are read, the first time. They are in the
DOWNLOADED library (the device's own files), not in Private or Public. The
file is made ready without the window waiting.

**iOS** (0.0.816): anywhere in the app's Documents, which Finder and the
Files app show as "epubunum". The lock screen and Control Centre show the
book, its cover and the whole book's bar; their next and previous buttons
are the 10 s steps.

**Leaving the app** is as for a book: it pauses unless Settings' Play in the
background is On. Its place is kept every minute while it plays, and
whenever it is left.

**Streamed** (0.0.817): an audiobook that a server lists is in that server's
library, and its sound comes as a book's own does (ui-design-2.md 3a.2 -
3a.5; `notes/Link-protocol.md` 7): "Opening the sound" with its Cancel after
a second, "No sound" and why when it fails, Play asking again from the same
place, a copy kept on the device once it is heard and played from the next pause,
jump or chapter on (zip 860; at once before, a gap of half a second).
Back in the library nothing more is asked of the server (3a.7; 0.0.819).
Seen before it: 0.0.816 read one's chapters from a server and could not play
it.

WHICH SERVER listed his .m4b is not known here: BookManager's and the
PicoPanel's own code, as pushed on 2026-12-19, list .epub files only.

## 9. What needs work

Known to be missing or wrong; the first ones matter most.

1. **Things shown that do nothing for an audiobook.** A desktop's tool bar:
   the Sentence box, Abc, A- and A+. The menu: Highlighting, the text's
   size, the font, Follow reading. Find (Ctrl+F) opens its bar and finds
   nothing. The tool bar's tips still say "sentence".
2. **The same buttons twice**: the screen's five, and the tool bar's (a
   phone's touch bar) under or over them.
3. **Download** is not offered for one that a server lists, nor **Remove**
   and **Move to...** for one on the device: a book of many files needs all
   of them handled together.
4. **No server of ours lists them** as pushed: BookManager's /books and the
   PicoPanel's are to have them (`notes/Link-protocol.md` 7 has what the
   reader expects). A reader older than 0.0.816 shows one as a book it
   cannot read.
5. **A name or an author wrong in the files** cannot be put right, nor the
   cover changed.
6. **"Disc 1" and "Disc 2" as folders are two books.**
7. **The kept copy** (read in the code, not seen): Clear the cache, and the
   making of room, spare the open EPUB's copy but not an open audiobook's.
   Its "Cached" mark goes by
   the first file of an .mp3 book.
8. **Network while reading: Paused** never pauses it for an audiobook: the
   reader takes it for no book open.
9. **One both on the device and at a server**: where the device's is in the
   reader's own Books folder the library may go on streaming it (read in
   the code; a folder chosen on Android is taken first).
10. **From one .mp3 file to the next** there is a moment's silence; how long
    has not been heard.
11. **The readers that keep no files** (Apple TV, Vega) have none of it.

NOT MEASURED: a long .m4b's first Play and its jumps on each player; how
long a folder of hundreds of .mp3 files takes to be read, over Android's
picker or from a server.

## 10. For the owner to decide

- Left / Right the 10 s and Up / Down the chapters, or the other way round;
  whether 10 s is right; whether a held button goes further.
- **With the screen off, or another app in front**, it pauses as a book
  does, unless Play in the background is On (Off at first). A book pauses
  because its highlight cannot be seen; an audiobook has none. PROPOSED: it
  always plays on.
- The rows and buttons that do nothing for one (9.1): faint, or left out.
- A desktop's books folders: audiobooks are not looked for there. EpubBuilder
  works from .m4b files in those folders, and each would be a second cover
  beside the book made from it.
- Whether the library marks an audiobook's cover as one.
- The screen is kept on while it plays, as for a book. With no words to
  follow it might go off; on a Steam Deck the sleep that follows would stop
  the sound.
- Which comes first of 9.

## 11. Where the code is

- `demos/common/uAudioBook.pas` - TAudioBook: what section 6 says. No
  FFmpeg and no FMX: every platform, any thread.
- `demos/EpubReader/src/uAudioScreen.pas` - TAudioScreen: section 3. It
  shows what it is given and says what was pressed.
- `demos/EpubReader/src/uMain.pas` - OpenAudioBook and the Audio... methods
  after it. An audiobook is NOT an EPUB made behind the scenes: FAudio is
  it, EpubUnum1.Book is nil and FBookFile is ''. AudioShowing is asked first
  by the buttons, keys and pad steps both kinds share; ReadingFile is the
  open book's file of either kind.
- The folders: uBookImport lists the files, NewAudio says which are new,
  ScanReadAudio reads a folder's in a thread (AudioBooksOf: each file once),
  AudioMerged gives a book that is there already its new files.
- The players: TReaderPlayer.OpenBookFile - on Android prepareAsync, and a
  books folder's file by its address.
- EpubReader.json: "files" in a library entry, the names of a book's .mp3
  files; "place", seconds; "bedMarks" holds seconds for an audiobook where a
  book has clips.
- Streamed: AudioOpenPart asks as OpenClipAudio does (FindBookSound, an
  empty Entry = the whole file); SoundWatch, SoundFailed and
  StreamCopyWasKept serve both kinds.
- The log: lines beginning "audiobook:" - its name, files, length, chapters
  and where they came from, each file opened, "streamed from", each chapter step; "library:" for what
  is found and read.

How it came about, zip by zip: 813 the reading of the files, the screen and
File > Open; 814 Bedtime; 815 this note; 816 Android and iOS, a book named
by its first file; 817 streamed as a book's sound, the contents' colours,
the covers read in a thread; 818 this writing up.
