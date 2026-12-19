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
0.0.813 AND HAS NOT RUN: how it is done now, not what the owner chose.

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

So DECIDED: a screen with the cover, the chapter and the player's buttons;
10 s steps; `<<` and `>>` the chapters (a first try); Bedtime.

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
| Opened from | the library, File > Open, BookManager, Public | File > Open, then the library (8) |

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
the owner's words (9).

## 5. Its menu, and Bedtime

- Reading mode: Learning is faint and does nothing - no words. The tool
  bar's Abc does nothing either.
- **Bedtime and Recall** - DECIDED (1), BUILT 0.0.814, not run. The rules
  are ui-design-3.md 6b's: the book plays on and any press is only a
  possible bookmark; 2 minutes; 20 kept; no sleep timer. An audiobook's own:
  a press anywhere on its screen counts, its five buttons and its bar too;
  the bookmark is a whole second; a row in Recall adds the place in the
  chapter, chapters being long ("23:41:07 - Chapter 12, 14:20").
- Change cover, Remove and Move to... are not there for one (it may be a
  folder of files).
- STILL THERE THOUGH THEY DO NOTHING FOR ONE: Highlighting, the text's size
  and font, Follow reading; the desktop's Find. To be faint or left out: 9.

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
- A file that is not sound, or is damaged, is refused, and why is said.
- Not read: copy-protected files (Audible's .aax and .aa); .flac, .ogg,
  .opus and .wma.

## 7. Its cover

The picture in the file (one of the first three of an .mp3 book); else
cover.jpg or folder.jpg (.jpeg and .png too) beside it; else the library's
made one, with the title and the author.

## 8. Where each reader stands

| | Delphi desktop | Big Picture / Deck | Android, iOS | Apple TV, Vega |
|---|---|---|---|---|
| The screen and its controls (3, 4) | 0.0.813, not run | 0.0.813, not run | in the build, NO WAY TO OPEN ONE | - |
| Bedtime and Recall (5) | 0.0.814, not run | 0.0.814, not run | the same | - |
| Found in the books folders | - | - | - | keep no files |
| From BookManager | - | - | - | - |
| The lock screen | - | - | - (iOS) | - |

The slices, in the order PROPOSED:

1. BUILT: opened with File > Open (or named on the command line); from then
   on its cover is in the library.
2. Found in the books folders, as EPUBs are: the way in on a phone, a tablet
   and a TV - and where Bedtime is wanted most.
3. From BookManager: listed and streamed.
4. The lock screen (iOS).

## 9. Not decided

- Left / Right the 10 s and Up / Down the chapters, or the other way round.
- Whether 10 s is right, and whether a held button should go further.
- THE SAME .MP3 BOOK OPENED BY ANOTHER OF ITS FILES is a second cover in the
  library with a place of its own: the library knows a book by the file it
  was opened by. A fault to mend with slice 2, which needs one name for a
  folder of files.
- "Disc 1" and "Disc 2" as folders are two books now.
- A wrong name or author in the files: nowhere to correct it.
- An EPUB and an audiobook of the same title: two covers.
- Whether the library should mark an audiobook's cover as one.
- The rows that do nothing for one (5).
- The screen is kept on while it plays, as for a book. With no words to
  follow it might go off; on a Steam Deck the sleep that follows would stop
  the sound.
- From one .mp3 file to the next there is a moment's silence (how long: to
  be heard).

## 10. Where the code is

- `demos/common/uAudioBook.pas` - TAudioBook: what section 6 says. No
  FFmpeg and no FMX: every platform, any thread.
- `demos/EpubReader/src/uAudioScreen.pas` - TAudioScreen: section 3. It
  shows what it is given and says what was pressed.
- `demos/EpubReader/src/uMain.pas` - OpenAudioBook and the Audio... methods
  after it. An audiobook is NOT an EPUB made behind the scenes: FAudio is
  it, EpubUnum1.Book is nil and FBookFile is ''. AudioShowing is asked first
  by the buttons, keys and pad steps both kinds share; ReadingFile is the
  open book's file of either kind.
- EpubReader.json: "place" in a library entry, seconds; "bedMarks" holds
  seconds for an audiobook where a book has clips.
- The log: lines beginning "audiobook:" - its name, files, length, chapters
  and where they came from, each file opened, each chapter step.
