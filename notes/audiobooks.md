# Audiobooks in the reader

An audiobook is a book with no words to show: .m4b / .m4a, or .mp3 files.
The marks (DECIDED / BUILT / OPEN) are those of `notes/ui-design.md`; how
the screen looks and what each key does is `notes/ui-design-2.md` 3f.

The owner, 2026-12-19 13:35: "I want to extend the capabilities of reader
to also play AudioBooks. These will, obviously, not have any words to print
on the screen but displaying the cover, chapter etc on screen along with
Play/Pause/Fwd/Rew makes sense. Fwd/Rew can do 10s jumps with >> and <<
handling chapter jumps. At least we'll try it this way to start. If an m4b
is used then good chapter info can be retrieved. mp3 will be more difficult
- even the name of the book may be problematic."

## 1. What it is in the program

- `demos/common/uAudioBook.pas` (TAudioBook): the files, chapters, title,
  author, narrator, genre, year and length, read out of the files. No
  FFmpeg, no FMX: every platform, any thread.
- `demos/EpubReader/src/uAudioScreen.pas` (TAudioScreen): the screen.
- uMain: OpenAudioBook and the Audio... methods after it.
- NOT an EPUB made behind the scenes: no EPUB is open with it
  (EpubUnum1.Book = nil, FBookFile = ''). It shares the library's list, the
  covers, the player, the tool bar, the contents list and the themes.
- Its place is SECONDS from the book's start: "place" in EpubReader.json's
  entry (an EPUB's is a word). A book's "start" in the second file is the
  first file's length.

## 2. What is read out of the files

| | M4B / M4A | MP3 |
|---|---|---|
| Name | the album tag, else the title, else the file's name | the album tag; one file: its title, else its name; many: their folder's name ("Disc 1", "CD 2": the folder above) |
| Author | album artist, else artist | the same |
| Read by | the narrator tag, else the composer (where audiobooks often put the reader) | the same |
| Chapters | the chapter track or Nero's list, whichever has more | CHAP frames; else OverDrive's markers; else each file is one |
| Cover | in the file | in one of the first three files |

No cover in the files: cover.jpg, folder.jpg (.jpeg, .png) beside them;
else the library's made one.

**Many MP3 files are one book** when one of them is opened and the others
beside it have the same album tag - or, with no album, names that differ
only in their numbers ("Dune 01.mp3", "Dune 02.mp3") or that all begin with
one ("01 - Arrakis.mp3"). Their order: the disc and track numbers when every
file has its own, else the names', 2 before 10.

## 3. The slices

1. BUILT 0.0.813, not run: opened from File > Open (or the command line);
   the screen; its place kept; its cover in the library.
2. Audiobooks FOUND in the books folders, as EPUBs are - the way in on a
   phone, a tablet and a TV, which have no File > Open.
3. From BookManager: listed and streamed.
4. The lock screen (iOS), and playing on with the screen off.

**Bedtime**: DECIDED 2026-12-19 13:56 (the owner, asked whether it should
work for audiobooks: "bedtime for all books"). BUILT 0.0.814, not run -
`notes/ui-design-3.md` 6b. No sleep timer: 6b's answer d stands.

## 4. Not decided

- The screen is kept on while it plays, as for a book read aloud. With no
  words to follow it might go off - on a Steam Deck the sleep that follows
  would stop the sound.
- Going on into the next chapter is seamless inside a file; at the end of
  one MP3 file the next is opened, a moment's silence.
- "Disc 1" and "Disc 2" as folders: each is a book of its own now.
- A name that is wrong in the files: nowhere to correct it yet.
- An EPUB of the same title in the library: two covers.
- Remove and Move to... are off for an audiobook (it may be many files).
