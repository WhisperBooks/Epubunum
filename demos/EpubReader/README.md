# EpubReader

The end-user reader: open an EPUB, read it, and - for a book with media
overlays (EPUB 3 synced audio) - listen with the words highlighted as they
are read. The page is drawn with Skia by `TEpubView`; the contents list is
on the left.

## Before the first build

**TFFMpegAPI** (github.com/G3DGames/TFFMpegAPI) plays the sound: build its
`FFmpegAPI.groupproj` first (the reader uses the runtime package FFmpegAPI's
DCUs). Then build epubunum's packages (`EpubUnum.groupproj` builds them before
the demos) and install `dclEpubUnumFMX` to open the form in the designer.
Skia is enabled for this project (Project > Enable Skia), so the IDE
deploys Skia's library (`sk4d.dll`, `libsk4d.so`, ...) next to the program.
**Do not keep the `GlobalUseSkia := True;` line** the IDE adds to the .dpr.

## Using it

THE KEYS, THE PAD, THE REMOTE AND THE MOUSE are in `notes/ui-design.md`
3c (the one table - the keyboard is the pad: Enter = A, Backspace = B, the
arrows = the D-pad, Esc the menu, Tab Library, Page Up / Down the
chapter, Home the start of the book, End Contents) and Settings >
Controls in the reader. The table below is a desktop WINDOW's own bar and
menus.

| | |
|---|---|
| File > Open, Ctrl+O | choose a book |
| Library (the tool bar's first button) | the covers of every book in the library. The library has its own bar there (0.0.562): Library..., Open a book..., the order, and the library's name and count. File's old Library item (to the library) is gone; File > Library... since 0.0.827 is the choice of WHICH library ("Select library..." before) |
| File > Recently Opened | the last 10 books, each reopened where you left off |
| File > Exit | close (the place in the book is kept) |
| Edit > Find, Ctrl+F | the find bar: words or the start of a word, anywhere in the book; Enter / F3 next, Shift+Enter / Shift+F3 previous, Esc closes. A match is lit and Play starts there |
| Contents list | jump to a chapter - the audio follows |
| bar + double triangle | previous / next chapter (contents entries; documents when there are none; the audiobook's chapters when the contents list has no chapters that are read - see below); the audio moves to the chapter's first clip - playing on when playing, else Play starts there. Previous goes to the start of the chapter being read, pressed at its start to the one before |
| triangle + bar | previous / next sentence or paragraph (the drop-down beside them), whatever the clips are (a word-level book has one per word). Previous: the start of the sentence being read; within 1.5 s of that start, the one before |
| moon | dark mode - Light or Dark (page, window, contents; the buttons keep the platform style); the other themes are Settings' Theme |
| Play / Pause, Enter | play or pause the book's audio (books with media overlays) |
| Abc | Learn to read on / off (below) |
| speed slider | playing speed 0.5x - 1.5x in steps of 0.1, the pitch kept (FFmpeg's atempo: needs `swscale-9.dll` and `avfilter-11.dll`); click the `1.0x` label for normal speed; the new speed starts when the slider stops moving |
| a click on the page | NOTHING since 0.0.607 (the owner: "stray clicks can mess things up") - Learn to read keeps its click on a word |
| A- / A+, Ctrl+Minus / Ctrl+Plus | text size |
| Up / Down, Left / Right | on a page: the paragraph before / after, the sentence before / after - the reading and the highlight go with them, as a pad's D-pad (0.0.579; a book with no sound: the same steps, 0.0.610). In the library: the cover chosen (Enter opens it). In a menu: the menu's rows and values |
| the wheel, a drag | move the page by hand - the wheel only while paused (0.0.609; a drag still moves it while playing - OPEN, ui-design.md 8). In the library the wheel and a drag scroll the covers (a drag since 0.0.665) |

The letter keys P, D, L, R, Space and [ / ] went in 0.0.607 (the menu has
what they did); Home / End moved the page until 0.0.608.

### Audiobooks (0.0.813; Android and iOS 0.0.816)

A desktop: File > Open takes .m4b, .m4a and .mp3 files too. ANDROID: put
them in a books folder (Settings > Books folders), or in the reader's own
Books folder, the .mp3 files of one book in a folder of their own. iOS: put
them in the app with Finder or the Files app. The library finds them, as it
does EPUBs - in Downloaded. There are no words: the
cover, the chapter, the place and five buttons - a chapter back, 10 s back,
Play / Pause, 10 s on, a chapter on. The tool bar's buttons and the keys do
the same: Left / Right 10 s, Up / Down (Page Up / Down) a chapter, Enter
Play / Pause, Home the start, End the chapters. Its place is kept and its
cover joins the library.

An MP3 book of many files: open any one of them. The files beside it with
the same album tag (with no tag: names alike but for their numbers) are the
rest of the book, each a chapter. With the screen off, or another app in
front, it plays on only with Settings' Play in the background On.
One that a server lists is streamed as a book's sound is (0.0.817).
`notes/ui-audio-only.md` has every rule, and what is still to come.

### Learn to read

With **Abc** (or L) pressed, the steps drop-down offers Phrase,
Sentence and Paragraph (Phrase chosen: the words between two marks of
punctuation - , ; : . ! ? or a dash - shorter than a sentence for a
learner) and the triangle + bar buttons work differently:
Next / Previous move to the next / previous unit, light it, SAY it and
stop - what is seen is what is heard. Play (or P, or R) says the
highlighted words again - it does not read on; clicking a word picks
the phrase, sentence or paragraph it is in (the drop-down) and says it,
so a hard passage can be clicked and then played as often as needed. Turned on after a pause, Next goes on from where reading stopped.
The mode shows: a green band behind the tool bar, a green highlight
(amber when reading), "LEARN TO READ" in the title and the status line. Words the
recording does not read are lit with no sound. The same mode serves for proof-reading a
book's timings by ear.

### Themes (0.0.714, the first part)

Settings' **Theme** (it was Dark mode, On / Off) steps through Light, Dark,
Sepia, Black, High contrast, E-ink light, E-ink dark, Colour e-ink (0.0.719:
strong colours that stay colours on a Kaleido screen - an amber word with
a frame, a sky-blue sentence), Colour e-ink dark (0.0.721: the same on
black - an amber word with a white frame, a blue sentence), User-Defined
and System (Light or Dark as the device is set, followed when it
changes). A theme colours the
page, the library, the menus and the boxes. E-ink light and dark mark the
word read with a grey and a frame and the sentence with a line under it,
not with pale tints an e-ink screen cannot show. The table is
`tools/gen_reader_themes.py` (`notes/reader-themes.md` lists it); kept as
`"theme"` in the settings file, with `"dark"` beside it for a build before.
A first start is Dark. **Modify Theme Colours** (0.0.720; so named 0.0.722)
changes the theme in use: each colour by its role - chosen in a pop-up of
Hue, Saturation and Lightness, Left / Right in steps of 8, with a preview
in it (0.0.722: a few lines of text on the page with the sentence and the
word read marked, a link, a note, and a swatch of the colour) - nothing
changes until Keep; Cancel leaves it - and how the word and the sentence
are marked. A built-in
theme changed says so ("Dark - changed") and has "Back to the built-in";
**User-Defined** (after the built-in themes) is your own, Light's colours
to begin with. Kept as `"themeColours"`.

### Reading modes (0.0.705, a first cut; bookmarks 0.0.708)

The book's menu has **Reading mode**: Normal, Learning (= Learn to read,
above), Bedtime and Recall. A mode is never kept: a start, or a book
opened, is Normal. Library order moved to Settings.

**Bedtime** - for listening in bed, best with a TV remote ("I'm still
awake"): the book plays on and every press only marks the place - the
clip and the time. A press within 2 minutes of the newest bookmark moves
that bookmark to the press; after 2 minutes a press begins a new one. The
newest 20 are kept. The menu: OK held on a TV (held, it makes no
bookmark), else the Menu button / key; it shows only Reading mode, About
and Exit, and only choosing another mode leaves Bedtime.
**Recall** lists those marks, newest first (time and chapter); one chosen
plays from there. Choosing Bedtime again clears them. Both work for an
audiobook too (0.0.814). notes/ui-design.md 6b has the decisions.

**Parts** (0.0.880, as here since 0.0.882) - only in a play built in
EpubBuilder's style Play. The first time it is opened it asks "Who are you
playing?": choose a speaker and a colour for it, the next person theirs (one
person may have several parts in one colour), or none, then Start. Those parts are marked
on every page and silent when their turn comes - their text lit, then
the words as you should say them - and the others are heard. Each part has the
colour chosen for it, one of twelve (0.0.884). Speed is then your
parts' alone. The choice is kept: the play does not ask again until Library >
This book > Reset book, and Reading > Parts changes it. A play also starts where the play does, after the
recording's list of readers; Previous still goes back to that.

Footnotes, endnotes and asides have a background of their own (a shade
darker than the page; dark grey-blue in dark mode), so they can be told
from the text. A note is what the book marks as one (an `aside`, or
`epub:type` / `class` footnote, endnote or note), or the paragraph a
footnote marker links to - an asterisk, a dagger or a raised number
that is a link (a link back from the note to its marker is ignored).

The highlight covers the word, not the punctuation around it: in
"whales," the comma is not lit.

**Highlight** (the menu; on a desktop View > Highlight) says what is lit
while the book is read aloud: the Word, or the Phrase or the Sentence it
is in. A new install starts with Sentence, All, Highlight
word On (zip 462); a choice made is kept.

**Play in the background** (the menu, on a phone, tablet or TV: on the
page after Highlight word, in the library after Speed) is Off at first:
leaving the app, or locking the device, pauses the book - the highlight
is what the reader is for, and it is not seen from outside the app. On,
the voice goes on (the lock screen's player controls it). Play goes on
from the word when back (zip 463). With a phrase or sentence, **Highlight type** is All (the whole
of it) or Trailing (only up to the word being read), and **Highlight
word** On lights the phrase / sentence pale and the word over it in the
highlight colour (Off: all of it in the highlight colour). With Word the
two are faded and do nothing. Learn to read keeps its own highlighting.

Copy-protected books are refused with a message.

## Remembered between runs

The reader keeps, in `EpubReader.json` (`%APPDATA%\EpubUnum` on Windows,
`~/Library/Application Support/EpubUnum` on macOS, `~/.config/EpubUnum` on
Linux, `Android/data/com.epubunum.reader/files/EpubUnum` on Android - the
folder shared with EpubBuilder): the theme, text size, speed, and the
library's books with the place you left each one. `"debug": true` (by
hand in the file, or - 0.0.717 - **About's Build row chosen 7 times in a
row**, as an Android phone's Build number: from the 3rd the foot counts
down, the 7th says "Developer mode is now on"; OK on that row does
nothing else; the same 7 turn it off again, 0.0.726) shows debugging aids
such as File > Go to Footnote - a list
of the book's notes - and Settings' **Screen preview** (0.0.713; in the
library's Settings too since 0.0.716): Normal, Mono e-ink (16 greys, as a
monochrome e-ink screen) or Colour e-ink (roughly a colour one: weak
colour, 16 levels a channel, a greyer white). The page and the library
are filtered, not the menus; a start is Normal again. The library's
Settings has **Forget everything** too (0.0.820): the reader as just
installed at its next start - pairings, library, places, settings, caches
and, unless kept, the books it downloaded (on a phone or a TV: every book
in its own folder). Any book opens where you
left it - the sentence lit - and plays from there at once; a book not
read before plays from its start (zip 460; the open book chosen again
in the library too, zip 461; not in Learn to read, where
Play says the highlighted words again). Books are matched by
file name for now (a book moved to another folder keeps its place).

## Full screen (Windows)

Since 0.0.890 the reader always has the whole screen on Windows, as in Steam's Big
Picture: no menu bar or tool bar. Esc, a pad's Start or the mouse's right button is
the menu (on a cover, that book's); Exit is in it, and Alt+Tab goes to another
program. With `EPUBREADER_WINDOW=1` in the environment it is a window with its menus,
which View > Graphics below needs.

## Graphics (Windows)

View > Graphics stores Windows' graphics preference for the reader (as
Settings > System > Display > Graphics does): Windows decides, the power
saving GPU (a laptop's integrated one - longer on battery), or the high
performance GPU. Windows uses it from the reader's next start.

## Screen kept on while it reads aloud

While the audio plays, EpubReader asks the system to keep the screen on
and not sleep (Windows: SetThreadExecutionState; macOS: an IOKit power
assertion; Linux: systemd-logind's inhibitor plus
org.freedesktop.ScreenSaver over D-Bus; Android: the window's
FLAG_KEEP_SCREEN_ON; iOS: UIApplication's idleTimerDisabled - the
auto-lock waits until it is paused). SteamOS in Game Mode otherwise
dims, then sleeps, with nobody touching the controller. Pause lets it
idle again. The debug log has a "screen:" line saying how it was asked.

Game Mode (gamescope) can show the window black after Steam's screen
saver or once the display comes back on. On Linux EpubReader then draws
itself again and, in Game Mode only, changes its size by a pixel and back
(full screen, as in Big Picture: leaves full screen and goes back): when
the window is active again, when a display comes back on, and at the
first pad press after a minute without one. Steam's Big Picture on a
desktop is only drawn again (leaving full screen there would be seen and
lose the focus). The debug log says each time ("redraw: ...").

## Game pad (Steam builds)

In a Steam build EpubReader reads the pad through Steam Input, with its
own action manifest (`epubreader_controllers.vdf` and a default layout
per controller type), in `steaminput/` beside the program. The build
puts them there (Win64: tools/postbuild.bat, every configuration;
Linux64: the Deploy entries tools/deploy_redist.py writes), so they are
in the Steam depot before the program first runs - Steam may read them
before it starts. The program also carries them and writes them there
at start-up when they are missing or out of date (on the Mac beside
EpubReader.app, never inside the bundle; beside the settings when that
folder cannot be written), then gives
Steam the manifest. They are made by `tools/gen_reader_input.py` from one
table, with TSteamAPI's generator:

```
python3 tools/gen_reader_input.py
```

It finds TSteamAPI beside this repository (a folder named TSteamAPI or
steamworks); elsewhere, name it with `--tsteamapi` or the TSTEAMAPI
environment variable. The generated files are in the repository, so
this is needed only when the controls change.

| Pad | On the page | In the library | In the menu |
|---|---|---|---|
| A (bottom face button) | play / pause | open the chosen book | choose |
| B (right face button) | the library (0.0.570) | - (0.0.576: A opens the book) | back / close |
| X (left face button) | say it again (Learn to read) | - | - |
| Y (top face button) | dark mode | - | - |
| D-pad, left stick | up / down the paragraph before / after, left / right the sentence before / after - the reading and the highlight go with it, as the Apple TV's (0.0.570; a book with no sound: up / down a little, left / right a page) | choose a cover | up / down; left / right change a value |
| Right stick | nothing since 0.0.572 (layout revision 7): the D-pad moves through the text, paused or playing | - | - |
| Shoulders | nothing since 0.0.571 (layout revision 6): the D-pad steps by sentence. The actions Previous / Next sentence are still there to bind in Steam | - | - |
| Triggers (full pull) | chapter back / on | - | - |
| Start / Menu | the menu | the menu | close |
| Select / View | Library: Downloaded, BookManager, Public (0.0.580; B goes to the library itself) | Library | Library |

The menu: (on a book's page, since zip 513, first **Play** - or **Pause** while the book
plays: the menu closes and the book plays or pauses; faded for a book
with no sound) Back to the book, Open a book, Get books from BookManager (a
phone; faded elsewhere), Library, Library order, Contents, Text size,
Speed, Dark mode, Highlight, Highlight type, Highlight word, Learn to read, Controls, Exit (not on iOS: an iOS app does not quit itself), About (the version and
the copyright, and Licences: the outside components of that build - Skia,
Skia4Delphi, FFmpeg on a desktop, Android's libraries on a phone,
Steamworks in a Steam build - each licence a page at a time; on a desktop
also Help > About EpubReader). Controls lists what each control
does, with Steam's own pictures of the buttons of the pad in hand (the
names, without Steam) - or, when the keyboard or the mouse was used
last, their keys beside a drawn keyboard and mouse with the chosen
row's keys lit (zip 621); with a pad, the pad in hand (an Xbox, a
PS5 or a Steam Controller model - art/pads/) beside its rows, the
chosen row's button pressed and lit (zip 622: the pictures are rendered
by tools/render_pad.py and staged as pads/ beside the program - see
art/pads/README.md). Both lists are one table, CONTROLS in
tools/gen_reader_input.py (generated into uReaderInput.pas). Esc on the page opens the menu with the keyboard
(arrows, Enter, Esc there); a click or tap on a row works too.

In Big Picture the reader shows the page alone - no menu bar, tool bar
or contents panel: the menu has all of them, and Exit.

Steam reads a manifest's layouts once per Steam session: after a new
layout revision, restart Steam (on SteamOS, Steam or the machine). For
players, the partner site's Steam Input setting should be "Custom
Configuration (Bundled with Game)" naming
`steaminput/epubreader_controllers.vdf`.

## Books folder

Open a book (in the menu) lists the EPUB files in the books folder and
its folders - on a Steam Deck the only way to a new book, with no file
dialog to reach - and the books EpubBuilder made: its output folder (the
one in EpubBuilder's settings, else Documents/EpubUnum/Transcribed),
marked "made by EpubBuilder" - and, on Steam hardware, a memory card's
top-level Books and Transcribed folders ("<card>: <book>"). The books folder, made at start-up:

- Steam builds: `Books` beside the program (on the Mac beside
  EpubReader.app) - in Steam, the reader's Manage > Browse local files,
  then Books;
- builds without Steam: Documents/EpubUnum/Books (shared with
  EpubBuilder).

Copy books there (on a Steam Deck in Desktop Mode). Another folder can
be named in the settings file, `"booksFolder": "..."`. Uninstalling the
reader from Steam may delete a Books folder beside the program with it.

## Ended from outside (Steam's Exit Game)

Steam's Exit Game ends EpubReader with SIGTERM (Linux, macOS); so does
the system when it shuts down. EpubReader then closes as from its own
menu: the place in the book and the settings are saved. The debug log
says so, and the next start's debug log says when the last run was
ended. On Windows nothing is trapped.

## Debug log

Every run writes `EpubReader-debug.log` next to `EpubReader.json`: start
up, sound (FFmpeg and the sound output), the library and its covers,
opening a book, chapters, play and stop - each line written to the file
at once, with the time. When the reader stops responding or disappears,
the last line says where. The previous run's log is kept as
`EpubReader-debug.log.old`.

On Android every line goes to logcat too, tagged `epubunum` (zip 496): a
Fire TV lets neither adb nor run-as read the app's folder, so there the
log comes from logcat (from cmd, or PowerShell through `cmd /c`):

    adb -s <IP>:5555 logcat -d -v raw -s epubunum > EpubReader-debug.log

(`-d` = what logcat holds now, then stop; logcat keeps the last few
hundred KB, so take it soon after the run.)

## Library

Started without a book on the command line, the reader shows the
**library** where the page goes: the covers of all its books, the
current one (the last read) large - two columns and two rows of the
grid - and the rest beside and below it, in rows that scroll (the wheel,
the bar, the pad's or the keys' selection). Eight columns in a 16 : 9
window, more in a wider one, fewer in a narrower. Click a cover to read that book; with a book open, its own
cover goes back to it (only its cover since 0.0.577 - not Esc, B or
Select / View). The tool bar's Library button shows it at any time. A
book whose file is gone is read from the library that lists it
(BookManager, Public) from then on, its place kept, or taken off the
library when none does (0.0.563; a file on a drive or share that is not
there now is kept, faint).

**On a phone, a tablet (and by touch on a TV box) a tap OPENS a cover's
book, and a hold (a quarter of a second) SELECTS it - the frame goes
round it - and opens the library's menu for it** (owner 2026-11-29 19:39,
zip 476: "Tap = open book, Hold = open menu for book", the library only;
it was the other way round since zips 445 / 447). The D-pad selects as
before; OK opens. A desktop's click still opens.

**The library's menu** (zip 447) shows only what can be done there - no
faded rows. With no book selected: Get books from BookManager (where
there is a link), Books folders (Android) / Open a book (a desktop),
Library order, Text size, Speed, Dark mode, Controls, Book storage, Exit
(not on an iPhone / iPad) and About. With a book selected its title is
the menu's title and its rows come first: Open book, Remove the copy on
this device (only when there is a copy here that may go), Get books from
BookManager, Cover of this book (the selected book's, open or not). On
the book's page the menu is as before (rows that mean nothing faded).
A selected book that cannot be read now (faint: not there, or its
BookManager away with no copy kept here) has no Open book or Cover row,
and the menu's title says "- unavailable" (zip 450).

Each time the library shows (at start-up too), EpubBuilder's output
folder (Transcribed - or the one set in EpubBuilder) is looked through:
a book there that is not in the library is added to it, after the book
read last, the newest first - so a book just built, or a benchmark's
book kept, is there when the reader opens. The library has no limit:
every book of the folder is in it (until 0.0.558 a book was added only
once and the settings' "seen" names kept it out afterwards; "seen" is
no longer used).

Covers are cached as PNG in a `covers` folder beside `EpubReader.json`,
named by a hash of the book's file name, at most 600 px high: the book's
own cover picture, or - when it has none, or one the reader cannot draw
(SVG) - a made cover with the title and author on a colour of the
title's own. Replace a file there to change a book's cover; delete it to
have it made again.

## A book's cover in the library

**View > Cover of this book...** (the pad: Menu > Cover of this book)
shows the open book's pictures as thumbnails - its own cover, the cover
art of the audiobook inside it (read where it lies in the book, nothing
unpacked), a picture put in Documents/EpubUnum/Covers for this book
(named as the book's file or its title: "Your picture for this book")
and a plain one with its title and author - click one, or move with the
pad and press Play. Other books' pictures and the folder's path are not
shown (zip 398; owner: "should not show path to cover or all other
books"). The one chosen becomes the book's picture in the library; the
book file is not changed (other readers still show its own). "The
book's own" puts it back. Its last tile is Back (zip 524), and the
remote's Back closes it too (with no book open a TV's Back did nothing
there; with one it went to the page behind it).

## Chapters from the audiobook

A book made by EpubBuilder carries the recording's chapter marks (an M4B's
chapters, or one mark per audio file). When the book's contents list has
no chapters that are read aloud - Night Watch has no chapters at all,
its audiobook has 75 - the chapter buttons and the contents list use
those marks instead, together with the contents entries that are not
read (title page, about the author) and the documents no chapter starts
in, so front and back matter can still be reached. Such a chapter starts
at the beginning of the paragraph the recording's chapter starts in (the
audio from there too), and a short rule above it shows the break on the
page.

Under the text, a percentage shows how far through the book you are (by
words, so the text size does not change it; page X of Y can follow if
the view gets pages).

While the book is read aloud the line being read stays in the middle of
the window and the text scrolls up smoothly under it, a line at a time
(near the start and end of a chapter the text cannot move that far).

## Differences (desktop)

A book made by EpubBuilder since zip 551 carries the places where its
text and its narration disagree (another edition, the wrong recording).
**View > Differences...** (on when the book has any; desktop only for
now - a first look, a proper part of the reader later) opens a window
with two lists: **Narration not in the text** (shown first when there
is any - the rarer and more interesting one) and **Text not read**, or
both. Each row: the chapter, the location (how far into the book, and
the time in its audio file), the length (words; for narration also how
long it plays) and the words - what was heard (the recogniser's words,
not printed text), or the first words of the text not read.
Double-click a row to go there: narration not in the text puts you on
the clip read just before it (playing goes on through it); text not
read shows its first word, nothing playing (Play starts there).

## Open with

At start-up the reader puts itself in the system's "Open with" list for
EPUB books, for the current user (no administrator rights): on Windows
in HKEY_CURRENT_USER\Software\Classes, on Linux as
`~/.local/share/applications/epubreader.desktop`. It only writes when the
entry is missing or points elsewhere (the program moved). To make it the
default on Windows: right-click a book, Open with, Choose another app,
EpubReader, Always - Windows lets only you make that choice.

## Running it on another Windows machine

Copy into one folder: `EpubReader.exe` (no runtime packages - the
library's DCUs are linked in), `sk4d.dll` (Skia; the IDE puts it next to
the program), and the six FFmpeg 8 libraries listed under Sound (an LGPL
build such as ffmpeg-dev's will do). Books made by EpubConsole
`--overlay` carry their audio inside, so the .epub is all the reader needs.
The program's icon is `EpubReader_Icon.ico` (Project > Options >
Application > Icons, Win64), one of the epubunum set drawn by
`tools/make_icons.py` (Pillow): an open book with a highlighted word and
a play badge - EpubBuilder's has a sound wave and a gear, BookManager's
books on a shelf and arrows.

## Platform notes (from TSteamAPI)

The files in `src/` named `Fmx*.pas` are **unchanged copies** of
TSteamAPI's (github.com/G3DGames/TSteamAPI, `docs/`); `EpubReader.sh` is
TSteamAPI's launcher with one addition (below, FreeType):

- **Linux in Steam's runtime / SteamOS:** use Steam Linux Runtime 3.0;
  `FmxLinuxGtkGlobal` makes GTK globally visible (otherwise "access
  violation at address 0" with a TListBox); ship `EpubReader.sh` (the ICU
  launcher, LF line endings) as the Linux launch command (otherwise exit
  code 139 on SteamOS).
- **Windows build under Wine / Proton:** `FmxWineCanvas` avoids the white
  window (Wine's Direct2D); `TSAPI_FMX_CANVAS=skia %command%` switches FMX
  to Skia's raster canvas (much faster there).
- **The menu on Linux** is FMX's own `TMenuBar` (drawn in the window), not
  the native GTK menu bar, which shows only the first letter of each item
  (TSteamAPI's `docs/fmx-menu-bug-fix.md`). The reader makes its menu in
  code, so on Linux it is made on the `TMenuBar` directly (no copying, as
  TSteamAPI's `FmxLinuxMenu` needs for a designed menu); Windows and macOS
  keep the native bar. SteamOS runs every main window full screen: the
  drawn bar stays inside it.
- **FreeType in Steam Linux Runtime 3** (found 2026-11-17, Steam Deck):
  Skia (`libsk4d.so`) uses the system's `libfreetype.so.6`, and the
  runtime's 2.10.4 crashes it on the first page drawn ("Access violation
  ... accessing address 0", in `libfreetype.so.6.17.4`). The reader ships
  FreeType 2.11.1 (Ubuntu 22.04's, with brotli) next to it -
  `tools/redist.sh collect` fetches it, Deploy and the depot take it - and
  `EpubReader.sh` puts the program's folder first on `LD_LIBRARY_PATH`
  when a `libfreetype.so.6` is there, so that FreeType is the one loaded
  (before GTK loads the runtime's). Started without the script, inside the
  runtime, the reader crashes as before.

## Android (phone and tablet)

A build for Android 64-bit (zips 317 to 321; first run on a Pixel 10a,
Android 17). What differs from a desktop:

- **Books** are in **books folders** you choose once (Menu > Books
  folders > Add a folder - Android's own folder picker: a folder on the
  phone, Documents/EpubUnum say, one on the memory card, or both). Every
  EPUB in them and in their folders is in the library, read where it is -
  nothing is copied, and the library looks again whenever it shows (a
  book put there later comes in, a book deleted goes). A folder can be
  taken off (Menu > Books folders > the folder: its books leave the
  library and stay where they are). Since zip 493 a folder is kept
  READABLE AND WRITABLE (for Download book into it, to come); a folder
  added before is readable only - add it again to let books be written
  there. With no books yet, the library offers
  a folder, or a link to BookManager, in a box like the menu that a book
  is needed to leave.
- **From BookManager** (zips 354 - 362): **Get books from BookManager**
  (the Menu's third row, Menu > Books folders, or "No books yet"; since
  zip 480 **Library > BookManager** there, and a phone STREAMS
  BookManager's books as the iPad does - see Library) starts
  the link and shows its
  panel; nothing of it runs otherwise. While the panel is open the phone
  says where it is on the network, answers BookManager directly, keeps
  the screen on and its Wi-Fi awake (Android's low-latency Wi-Fi lock).
  BookManager's **Reader** tab lists it by its name ("Google
  Pixel 10a"); not paired yet, BookManager asks to pair at once and the
  code shows in the panel (**Refuse** says no) - typed there, they are
  paired, once. The panel shows each book as it comes ("Receiving "...", book
  2 of 3 - 45 % (41 of 92 MB)") and the books received; they go to
  the reader's own Books folder
  (`Android/data/com.epubunum.reader/files/EpubUnum/Books`) and into the
  library behind the panel; when BookManager is closed it says so, and
  the panel closes by itself. **Cancel** (or Back) ends the link and goes
  back to the menu it was started from; **Done** - faded until something
  has happened (paired, BookManager in touch, a book received) - ends it
  and shows the library. A TV, an iPhone or iPad (they stream
  BookManager's books, nothing is sent to them) needs no Done: the panel
  closes by itself 1.5 s after pairing, and the library shows the books -
  and since zip 477 also when it was opened with no paired BookManager on
  the network (Library > BookManager with BookManager closed) and
  a paired one comes ("link: a paired BookManager is on the network now -
  the panel closes by itself"). Opened while one is there already, it
  stays open (pairing another, or sending books).
  Before zip 480 a phone kept it open (its books came through it); since
  zip 480 it streams, and closes it as the TV does. Leaving the app ends
  it too. EPUBs only; 500 MB of the phone are always left
  free. Uninstalling the reader deletes that folder and its books. The
  pairings are kept in the settings ("linkId", "linkTokens"); every call
  that reaches the phone is in the debug log ("link: GET /books from
  ..."). Since zip 690 (link 2) a paired BookManager is asked to PROVE
  the pairing at the address it was heard at before it is sent anything
  - its books are faint until then; one of link 1 is sent nothing
  ("paired - needs updating" in the link panel; the log's "stream: ...
  speaks link 1" / "did not prove our pairing" / "proved our pairing").
  Since zip 692 the reader never sends BookManager its token: every list
  call, book block and the player's audio address is signed with the
  session the proof gave (notes/Link-protocol.md 12b).
  Since zip 691 an address kept in the settings that is not one (a
  mistyped "192.1668.1.164") is forgotten at the start, with a
  "settings: ... forgotten" line in the log, and never asked.
  Books copied over USB into
  `Android/data/com.epubunum.reader/files/EpubUnum/Books` are found too. The debug log
  (`EpubReader-debug.log`) is in `EpubUnum` beside `Books`.
- **The window** is the page alone, as in Steam's Big Picture: no tool bar
  across the top and no contents panel beside the page. It keeps clear of
  the status and navigation bars.
- **A bar of six buttons at the foot:** Menu, a page back, a sentence
  back, Play / pause, a sentence on, a page on - on the book's page only.
  In the library the bar is hidden (nothing there plays or turns a
  page) and Menu is at the right of the library's title (zip 419).
- **Menu** is the pad's menu, used by touch: Library, Books folders, Get
  books from BookManager, Library order, Contents, Text size, Speed, Dark mode, Highlight,
  Highlight type, Highlight word, Learn to read. A tap on Text size or
  Speed is one step up, and from the top it goes round to the bottom; a
  tap on Library order, Highlight, Highlight type or Book storage is the
  next one. A tap on a value's left arrow (the left half of the value)
  is a step the other way - down, or the one before (zip 421).
  A tap beside the menu closes it.
  A finger that scrolls the menu (or slides more than 10 points) chooses
  nothing when it is let go - only a tap does (zip 448).
  The line of keys at the menu's foot ("Enter choose  Esc back ...") is
  not shown on a phone or tablet used by touch; once a key comes (a
  keyboard, a pad seen as keys - not the system's Back) the menus show it
  from the next one on (zip 454). A TV names its remote's buttons there
  as before.
- **A TV remote's Back** in the library asks "Exit EpubReader?" - Yes / No
  (since 0.0.835; Back again is No).
- **Back** (the system's) leaves the menu; from a book goes to the
  library; from the library goes back to the open book, or with no book
  open leaves the app.
- **The library** fills the window's width and scrolls with a finger;
  held sideways the covers are smaller and more go across. Books copied in
  since last time (or come from BookManager) are read one at a time while
  the library shows, under an **Adding books** frame like the one of
  "Opening book" (the book being read, "book 3 of 7", a bar and its
  count; taps and keys wait for it), and join the library together when
  the last is read. While a book is being read the frame does not show:
  the new books are simply there on going back to the library. A tapped book
  says "Opening ..." while it is read. The book read last is first and
  large; the others are in the order read, or by **Library order** (the
  menu; on a desktop File > Library order): title (without a leading The /
  A / An), author (by surname - the book's own sort form when it has one),
  year (of the book's date, which is often the edition's, not the first
  printing's) or genre (the book's first subject). A book without that
  detail goes last. The place in the book and the library are saved
  whenever the app is left.
- **Tap a word** to read from there. **Drag the page** with a finger to
  scroll it; a quick flick glides on and slows to a stop (the faster, the
  farther; a touch stops it, and it stops at a chapter's end - drag on
  from there for the next; while a book is being read aloud
  the page goes back to the word being spoken).
- **A book's index:** the first time a book is opened its words and
  timings are written to `EpubUnum/index/<name>.euix` (packed: about 25
  bytes a word); later openings read that and not the book's XML. An index that
  no longer fits its book is made again; deleting the `index` folder
  costs only time.
- **A staged open:** a book that has no index yet shows the page you
  left it at straight away, from its package and that one chapter; the
  rest of the book is read behind it and Play comes on when it is there.
  A book never opened shows its first page.
- **A book is opened in a thread:** the window stays alive while a long
  book is read, the library saying "Opening ...".
- **Sound** is Android's own player (no FFmpeg). A book's audio is played
  where it lies inside the book, with no copy made, when it is stored
  there uncompressed - as EpubBuilder's books have it. Compressed audio is
  copied out first, and the app does not answer while that is done.

### "Opening book" (zip 388)

On a phone or a TV, opening a book shows a frame over the dimmed window:
**Opening book**, the book's title, the step under way ("Reading the
book - the first time takes longest", "Reading the book's index",
"Building the view", "Finding the chapters", "Laying out the page"), a
bar and its count from 0 to 100 %. At 100 the book is ready and the
frame goes. While it shows, taps and keys do nothing.

The count is honest about steps, not about time inside one: the book is
read in a thread that says nothing until it is done, so the bar creeps
on by itself towards that step's end (further for a book read for the
first time, which has no index yet) and jumps when the step really ends.
The steps in the window's thread (the page's layout) are run one after
the other from a timer, so the frame is drawn between them. A book read
for the first time has its chapters made in the thread too (zip 389),
the count going up mark by mark (55 - 72 %) - before, that froze the
window: 6.2 s of Night Watch's first open on the Shield.
The frame is `demos/common/uProgressFrame.pas` (built in code - any
program of the group can use it). The desktop opens as before, without
it.

### Books prepared in the background (zip 390)

On a phone or a TV the library's books are prepared one at a time in a
background thread - read, their index written, their chapters made - so
that opening one is the fast, indexed open even the first time. It
starts 15 s after the program starts, after the library has read new
books and after each open, and goes on while a book is being read (and
played). The order: the cover selected in the library; while a book is
open, the books after it in the library (the next of a series), then
the rest.

- **Opening a book the background is preparing right now** waits for
  that job ("Being prepared in the background - finishing that", its
  count) and then opens it the fast way - never slower than reading it
  again.
- **Opening another book** stops the job at its next stage (a book's
  read, once started, runs to its end) and starts no other until the
  open is over; the stopped book is done again later.
- Index and chapter files are written to a temporary name and then
  renamed: a file is there whole or not at all.
- The log: "prep: books to prepare in the background: 29, first ...",
  "prep: preparing ...", "prep: ... read in N ms - ...", "prep: ...
  ready (N s)", "... stopped ... - again later", "... FAILED ...".

The unit is `src/uBookPrep.pas` (the list, the worker, pause / resume,
the join); what preparing a book is lives in `uChapters.pas` (PrepareBook;
in uMain until zip 416).

### Android TV (zip 381, first build for the NVIDIA Shield)

The same APK installs on a TV box (Android TV, Google TV): the manifest
asks for neither a touch screen nor the TV's launcher, and adds the
TV's home-screen entry (`LEANBACK_LAUNCHER`) with a banner. The reader
knows it is on a TV by the system's leanback feature and then:

- **No bar of buttons at the foot** (they make little sense across a
  room); **OK** on the page opens the menu (the way to everything, as
  the Menu button is on a phone), and so does **Up** from the library's
  top row of covers. The Shield remote's top-right button is its
  Settings button: Android keeps it for its own side panel. The page is a little larger (at least 24, as on
  a Steam Deck).
- **A remote or game pad** connected or disconnected does not restart
  the app (the manifest's `configChanges` has `navigation`). Numpad
  Enter is OK too, as Android TV has it.
- **The remote:** the **D-pad** moves in the menu, the library's covers
  and on the page - since zip 498 as the Apple TV's: **up / down** a
  paragraph back / on, from its first sentence (zip 500; playing: the
  sound from there; paused: it is lit and Play starts there - before
  zip 498 the reading pulled the page straight back),
  **left / right** the sentence back / on (a book with no sound: scroll
  and a page as before); **OK** (the
  D-pad's middle) opens the menu on the page and chooses in the menu
  and the library; **Play / Pause** plays and pauses the book and does
  nothing over the menu or the library (zip 382); a remote with a Menu
  key that reaches apps opens the menu with it too; **Back** closes the
  menu and goes from a book to the library, and never back to the book
  (Back never toggles - zip 385). It does NOT leave the app: in the
  library it does nothing, and the menu's **Exit** (the start menu of an
  empty library has one too) is the way out - holding Back went from
  the book to the library and out of the app (owner, zip 395). A held
  Back is one press. FMX gives no key for the remote's OK and
  Menu by itself: the reader maps them (Android's DPAD_CENTER to Enter,
  MENU to FMX's Menu key, zip 382) and logs what it found. The menu is
  Big Picture's list (the remote's names at its foot: OK, Back).
- **The remote's picture at a press** (zip 507): every press of the
  D-pad, OK, Play / Pause, Back or Menu shows the remote in the window's
  bottom right corner for 1.5 s, that button lit amber, with what it did
  under it ("OK: Menu", "Up" ...). The pictures are the Fire TV
  remote's on every TV for now (the Shield's too - owner 2026-11-30):
  `art/remotes/firetv-remote.fbx` rendered by `tools/render_remote.py`
  into `art/remotes/render/firetv/` - NOT tracked, so they must be
  rendered BEFORE an Android build (art/remotes/README.md has the
  command); the .dproj deploys the 13 PNGs to `assets\internal\remote`
  (System.StartUpCopy puts them in the app's files folder). Missing:
  no picture, and the log says so once.
- **The Remote page** (zip 509): on a TV the menu's Controls row is
  **Remote** - first **Picture at each press** On / Off (OK, Left or
  Right turns it over; kept as "remotePresses": false in EpubReader.json
  when Off; zip 510 put it first), then each button of the remote and
  what it does in a word or two (Home, Rewind, Fast forward and Voice
  faded: the reader gets no key for them), then Back. The remote's
  picture is on the left with the selected row's button lit; the menu
  leaves it room (since zip 510 - TPadMenu.NextLeftRoom).
  While the page shows, a press shows no picture of its own.
- **The library scrolls with the selection:** moving the frame with
  the D-pad past the covers in view brings that row in (zip 387).
- **The library's menu:** OK on a cover opens the book when it comes up;
  **held** 0.7 s it opens the menu instead (zip 396; Up from the top row
  still does too). The library's title says so at its right ("Hold OK
  for the menu").
- **The library's title** (every phone and TV, zip 396): "Library - 12
  books available (18 unavailable)" - unavailable are the covers marked
  so (zip 401: a dark shade and "Unavailable" in its middle - faded alone
  was not to be seen on the TV): gone, or their BookManager not
  running. The log names them when the list changes.
  A BookManager that closes is taken for gone 10 s after its last
  answer, looked for every 2 s: its books go faint about 10 - 12 s after
  it closes (zip 451; it was up to 30 s - the 20 s look alone). Its list
  is still asked for every 20 s.
  While a menu is open the library behind it is not redrawn (the change
  waits); it shows within 2 s of the menu closing (zip 455 - it waited
  for the next 20 s look).
- **The menu fades what means nothing there** (zip 396): Back to the
  book, Contents, Learn to read and Cover of this book with no book
  open; Library and Contents over the library. Choosing a faded row does
  nothing; the selection starts on the first row that means something.
- **The page takes no keys of its own** on a TV, so the D-pad in the
  menu does not scroll the book behind it (zip 384).
- **The log** has a line for each of the remote's keys the first time
  it is pressed ("tv: remote key 19 (char 0) - Up"; "not used" for the
  ones that do nothing yet), and a line for each storage volume the app
  can keep books on, with its free space ("storage 2 (another volume):
  /storage/XXXX-XXXX/Android/data/com.epubunum.reader/files - 931.20 GB
  free" - a USB drive set up as portable storage).
- **Books folders** need Android's folder picker, which some TV boxes do
  not have: then the log says "books folder: no folder picker here" and
  BookManager's link is the way books come.

### iPhone and iPad (zip 403 on: being built; first run on an iPad, zip 404)

The reader is built for **iOS Device 64-bit** (the target is on in the
.dproj from zip 403; built on the M4 Mac through PAServer, as macOS
ARM). Its sound is AVFoundation's AVPlayer (`src/uPlayerIOS.pas`):

- a book's stored audio is played where it lies in the book: AVPlayer
  plays an address, not a part of a file, so the reader serves that part
  to itself on 127.0.0.1 (ports 47890 - 47909), with byte ranges -
  nothing is copied out;
- a book streamed from BookManager: its `/slice` address, as on Android;
- the speed: the player's rate, the pitch kept (the "TimeDomain"
  algorithm, for speech); the audio session is playback / spoken audio,
  so the book is heard with the switch on silent and the screen locked
  (Info.plist: UIBackgroundModes audio).

Books: the app's Documents folder shows in the **Files** app (On My iPad >
EpubReader - UIFileSharingEnabled, LSSupportsOpeningDocumentsInPlace)
and in Finder on a Mac (the device, Files, EpubReader): every `.epub`
anywhere in it is in the library (from zip 404 - Finder drops books at
its top and does not open the folders inside), looked for again whenever
the app comes back to the front; not those in a hidden folder (`.Trash`).
An empty library says so, with Look again. From a Mac's Terminal a book
can also be copied straight in:

    xcrun devicectl device copy to --device <UDID> --domain-type appDataContainer
      --domain-identifier com.epubunum.reader --source Book.epub
      --destination Documents/Book.epub

AVPlayer is called through objc_msgSend directly, its objects held as raw
ids (zip 406): through Delphi's Objective-C bridge, and then with CMTime
records passed by value, every seek raised an access violation on the
iPad (zips 403 - 405). Now no record crosses a call by value: a seek
passes pointers to copies of its three CMTimes (what arm64's C calling
convention does for records over 16 bytes), and a time is read with
valueForKey: and NSValue's getValue:size:. On iOS
nothing is written when the free space cannot be measured.

**BookManager on an iPhone or iPad (zip 409): by its address.** iOS lets
an app send or hear network broadcasts only with Apple's multicast
entitlement (com.apple.developer.networking.multicast - asked for on
Apple's form, not granted to every app), so the reader cannot hear
BookManager announce itself. **Get books from BookManager** (Menu, or
"No books yet") asks for BookManager's address - the one its Send to
phone tab shows ("On an iPhone or iPad, type this computer's address
...": `192.168.1.91`; `name:port` when it is on another port; a computer's
name may work too) - and keeps it. From then on the reader asks that
address for `/info` every two seconds (ports 47821 - 47830; the one that
answered is asked first), all the time the app is in front: a
BookManager that answers is "heard" as a broadcast would make it, and
everything after is as on a TV - BookManager lists the iPad on its Send
to phone tab (the reader's announcement goes to the address typed, not to
the network), pairs with the 6-digit code, then its books are in the
library, streamed (read by blocks, the audio played from `/slice`), and
books can be sent to it. The panel shows what the address gives:
"BookManager "..." answers at ...", or "no BookManager answers at ...",
or "... does not answer (...)". To change the address: Cancel, then Get
books from BookManager again (the last one is offered). iOS asks once
whether EpubReader may use the local network (Info.plist's
NSLocalNetworkUsageDescription): without a yes nothing is reached.

**Bonjour (zip 434).** BookManager is a Bonjour service too (`_epubunum._tcp`,
zip 433), and the reader looks for it all the time it streams
(`demos/common/uBonjour.pas`: Apple's C DNS-SD calls - DNSServiceBrowse,
Resolve, GetAddrInfo - from libSystem; no entitlement, as Apple's own mDNS
responder does the multicast). What it finds, `address:port`, is asked for
`/info` beside the address typed (once when they are the same address), so
a BookManager is found with no address typed, and again when its address
changes. Info.plist lists the type (`NSBonjourServices`, in
`info.plist.TemplateiOS.xml`): without it iOS refuses the browse. The log:
"bonjour: looking for _epubunum._tcp ...", "bonjour: found "BookManager on
PC" at 192.168.1.91:47821 (PC.local.)", "stream: Bonjour finds BookManager
at ..."; "... left the network" when BookManager closes. Get books from
BookManager never asks for the address first (zips 435, 437): with
BookManager found the panel opens at once (an address typed before that
BookManager does not answer at is forgotten: "link: BookManager answers at
..., not at the address typed ... - that one forgotten"); with none found
yet - BookManager started after the reader - the panel opens too, says
"Looking for BookManager on this network (Bonjour)", and Bonjour looks
again at once; BookManager is found within seconds of starting (while
nothing is found the browse starts again every 10 s - iOS's own queries
back off to a minute and more). The panel's **Address...** row types an
address (the old way; an empty one drops the address kept).

**UDP is not listened to on iOS (zip 438).** BookManager's announcements
did reach the iPad - but 13 to 40 s late: a BookManager closed half a
minute before was shown as there, and the "bye" of one closed earlier
ended the link panel of the one running then. On an iPhone / iPad
BookManager is heard only by Bonjour and the address typed (asked for
`/info` every 2 s); its goodbye comes by HTTP (`/bye`) and Bonjour ("...
left the network"). A name Bonjour hears without an address (iOS keeps
the name of a BookManager that has closed) is resolved again every 10 s
until it answers.

**A book sent while it streams (zip 442).** BookManager's Reader tab
can send books to the iPad (or a TV) while it streams - its own link is
off then: BookManager offers them (zip 441), and the reader takes them at
its next look (within 20 s) - each downloaded whole into its own Books
folder (1 GB of the device always left - zip 443; one here already with
the same size is not fetched again; another of that name: "(2)"),
BookManager told "taken" or why not. The library then reads the book from
this copy (the device's own first - its place kept; zip 452: before it,
the library kept reading the streamed one, so with BookManager closed it
was unavailable). The log: "stream: BookManager on ... offers <book> (N
MB) - taking it", "... taken in N s", then "library: <book> read from
this device's copy from now on".

**Copies kept of the books played (zip 443).** A TV (and the iPad) keeps
a whole copy of each streamed book it plays, in the system's cache folder
(Android's app cache, iOS's Library/Caches) - the system empties it by
itself when another app needs the room ("use it if nobody else does",
owner 14:52). The copy is fetched in the background the first time the
book's audio is played (10 s after its sound is heard, zip 810), when it
fits in half of the free space beyond 1 GB (the least used copies are dropped first to make room); from then on
the book and its audio are read from it - also when BookManager is off.
A copy whose book changed at BookManager (another size) is dropped. The
log: "cache: keeping a copy of <book> (N MB) here", "... kept here (N s)
- read from this copy from now on", "clip N: playing ... from this
device's copy of the book". Books offered (above) keep 1 GB free too now
(they kept 500 MB).

**Opening the sound (zips 810 - 811).** A streamed book's sound is asked
for and the window goes on: not ready after a second, "Opening the sound"
shows where it comes from, for how long, and Cancel (OK, Play or Back
too); Play asks again from the same clip. A failure, or three minutes
with nothing, is said. The log: "sound: ready after N ms", "sound: heard,
at N s", "sound: failed (...)", "sound: let go before it was ready"; on a
desktop "sound: its address open after N ms", "sound: the streamed sound
let go in N ms", and "sound: copying ... out of ..." when a book's audio is
copied out for FFmpeg (in a thread too).

**Its pages (zip 812).** A streamed book's pictures, and a chapter not laid
out before, are fetched in a thread: the picture's room is empty, or the
page says "Getting this page from <server>...", until they come. The log:
"document N: not on this device - read from <server> in a thread".

**Remove the copy on this device (zip 444).** A row of the menu, for
the open book: its copy here - a copy kept of a streamed book, or one
BookManager sent into this reader's Books folder - is deleted after
Remove / Keep, the book closes (its place kept) and the library reads it
from BookManager again. Since zip 453 the only copy too, BookManager away
or not (owner: "if I'm on a desert island there's no way to remove a book
I've read 100 times already") - the question says what follows:
BookManager still has it (read from there again, from where you were);
BookManager has it but is away (read again when it is back - the entry
and its place wait for it - the entry remembers which BookManager book
it was, "stream" in EpubReader.json); no BookManager has it (gone from
the device and the library); not known (BookManager not heard since the
start, and the entry from before zip 453: it goes, and comes back from
the start if BookManager has it). An iPhone / iPad: any book in its Documents counts as
its own. Not there: "not kept here", "read where it is" (a folder the
user chose, and a desktop's books: never touched). The value says the
copy's size.

**The lock screen and Control Centre (zip 439).** While a book is read
aloud, the lock screen, Control Centre (and a watch, a car) show its title,
its author and the place in its audio (the bar: the audio file's length),
and their buttons work the reader: play, pause, **next / previous track =
the next sentence / the one before** (as the bar's buttons), and a place
chosen on the bar goes to the clip there. Headphones' play / pause too.
The 15-second skips are off (they would take the track buttons' places).
The log says "lock screen: play, pause, next / previous sentence and the
bar sent to the reader" at the start and "lock screen: pause" (...) at
each button. Apple's MPRemoteCommandCenter / MPNowPlayingInfoCenter are
called by raw ids (`src/uNowPlaying.pas`): the buttons reach a little
Objective-C class made at run time. The book's cover is shown there too
(zip 440: the library's own cover PNG, through MPMediaItemArtwork's
request handler - a block made by hand, as Delphi makes none).

**THE DESKTOPS (zip 484): Library** - the choice of WHICH library is
shown; the row, the box, the library bar's button and File's item were
"Select library" until 0.0.827 (the owner 2026-12-21) and are "Library"
now, in every menu of the reader - (File > Library..., and
the pad / Esc menu's row) offers Downloaded - this computer's books, the
default - Public and, since zip 487, BookManager: the desktop reader
pairs (Library > BookManager opens the link panel; BookManager's
Reader tab lists it by the computer's name) and streams BookManager's
books as the iPad does - also with BookManager on the same computer (the
finder shares UDP 47820). There, BookManager's books are this computer's
own files (its Transcribed folder): one library entry per file name, the
computer's copy first, so they are in Downloaded and BookManager's view
is empty - since zip 488 it says so ("All 12 of BookManager's books are
on this computer already - they are in Downloaded"). An empty desktop
library always says why (Downloaded: File > Open / Library;
BookManager not paired or away; Public's list not come). Since 0.0.560
(every reader) Library > BookManager with no paired BookManager
on the network and none of its books known does not change the library
shown: the link panel opens, naming the BookManagers heard and where the
pairing is asked from (BookManager's Reader tab; a server with no
window: its admin program's Devices tab), and BookManager becomes the
library shown once one is paired - Cancel leaves the library as it was.
Since 0.0.821 that panel (**Private library**) is where a library is
paired FROM THE READER, with no account and no internet: choose a row
that says "not paired" and the library - BookManager in its window, a
server in its admin program, a PicoPanel on its screen - shows a code of
6 digits; set it on the reader - six cells across (0.0.822; 0.0.821 had
a row for each): Left / Right go to a cell, Up / Down change its number,
a keyboard types it, a finger on a cell's upper or lower half takes its
number up or down - and choose **Pair** (OK: it is the row selected).
Pairing asked from BookManager's end, the
code then shown by the reader, works as before. **Sign in to pair them
all** (the link site: one code pairs every BookManager of an account) is
a row of the same list - nothing is sent to the site until it is chosen
(0.0.638 - 0.0.820 opened the site's box first when nothing was paired).
A row "paired - not on the network", chosen, offers **Look again** and
**Forget it** - the pairing ends and its books leave the library; two
libraries of one name are told apart by the end of their ids ("Presto
(f204)").
Since 0.0.561 (every reader) a library's view is ALL its books: a book
BookManager or a web library lists that this device has a copy of is
shown there too, labelled "Downloaded" and read from the copy (until
then it was in Downloaded only, and a BookManager serving the same
books as the computer has was an empty library).
A phone, tablet or TV
since zip 490 too: its empty library's box (No books yet) is then "No new
books in BookManager" - "All N of BookManager's books are on this TV
already, so they are in the Downloaded library: Library >
Downloaded" (the Shield, its memory card holding the same books). Since
zip 520 one routine (EmptyLibraryWords) words every library's empty box:
Downloaded with nothing in it ("Nothing downloaded" - what goes in it and
how), all of a library's books here already (above), BookManager not heard
("BookManager is not here") or listing none, a web library not answered
("No books from Public") or listing none - Library chosen first;
the first start's "No books yet" only when none of these says why. Since
zip 524 the box is Library itself (owner: "We got rid of all that
text and replaced it with this"): its title says why (Nothing
downloaded, No new books in BookManager, BookManager is not here, No
answer from Public ...) and its rows are the libraries - no paragraph,
no Choose a books folder or Exit rows (both in the menu, which Menu
opens from the box - a Fire TV's remote, a keyboard). Downloaded is faded in Select
library while it has no books (it used to show the empty box again).
Since zip 525 Library's last library row on Android (phone,
tablet, TV) is Choose a books folder - in the empty box too, so a books
folder is always one step away; a folder chosen (from there or from
Books folders) shows Downloaded, where its books are. The
cover's selection frame goes with the covers (it stayed, an empty square,
where the last book removed had been). A library shown again (after a
download, Remove the copy, a book arriving) keeps the cover chosen on its
book, or on the book that comes to its place when it left the view (zip
521 - the frame used to stay put while nothing was chosen: OK held gave
the menu of no book). Public's books are listed, read by HTTPS
ranges and played through the reader's own /slice on 127.0.0.1, which
FFmpeg opens as an http address (TFFmpegReaderPlayer.OpenUrl); the first
Play keeps a whole copy in the cache (%LOCALAPPDATA% on Windows). Not yet
on a desktop: Download book.

**Library: BookManager or Public (zip 471; Android zip 480).** On
an iPhone / iPad - and since zip 480 on an Android phone, tablet or TV -
the menu's **Library** replaces Get books from BookManager (the
main menu - its value names the library shown - the empty library's
box, and on Android Menu > Books folders; Books folders itself stays):
rows BookManager, Public, Downloaded, Back (to the menu it came from) -
since zip 499 the rows alone, each with a few words ("Your own books",
"Free older books", "Books you've copied here"), the library shown
selected first; no paragraph above them. Since zip 480
an Android PHONE streams BookManager's books as the iPad and the TV do
(owner 2026-11-29 21:50: "Stream, like the iPad") - the streaming finder
runs while the app is open, and books sent from BookManager's Reader tab
with the phone's link off are offered (taken within 20 s). **THE DOWNLOADED LIBRARY (zip
483, owner 2026-11-30 05:13)** is the third choice: every book read from
a file on the device - downloaded (Download book, an offer), sent by
BookManager through the link panel, a books folder's (Android), the Files
app's (iOS) - and ONLY there: BookManager and Public show only their
streamed books (a streamed book with a copy in the cache stays in its
library). Before zip 483 the device's own books were shown in every
library. The title names the library shown ("Public - 2 books
available", "Downloaded - 5 books"). A reader with books of its own and
no library chosen yet (one from before zip 483) is given Downloaded once
at its start ("library: none chosen yet, books of this device's own -
Downloaded shown"). None chosen yet:
BookManager when the reader is paired with one, else Public (a new
install - and App Review - sees Public's books at once). BookManager
chosen with none paired on the network (or chosen while it is shown
already): the link panel, as Get books from BookManager. The choice is
kept ("library" in EpubReader.json). The Public library is
https://public.libunum.com/library.json (notes/Link-protocol.md section
10): its list is asked for only while it is the library shown - at the
start, then every minute until it answers; its books are
`library://public/<name>`, read by HTTPS byte ranges (512 KB blocks,
System.Net.HttpClient), faint until the list has come this run. A book
of the other library with the same file name: one library entry, read
from the library shown (its place goes with it). THE AUDIO (zip 472):
played at once through the reader's OWN /slice - an HTTP server on
127.0.0.1 (port 47840 on; a key made each run in its address) that
answers the player's byte ranges with ranges of the book on the web,
shifted by the audio's offset in it (as BookManager's /slice does from
its file; started again when iOS has taken its socket away). The first
Play also keeps a whole copy in the cache, as for BookManager's books
("cache: keeping a copy of ..."): from then on the audio plays from it,
also offline - the /slice too answers from it once it is in (zip 486; a
desktop's FFmpeg always plays through the /slice), and logs each call
("slice: <book> bytes A-B (N) of the audio - from the copy here"). The log: "slice: the web libraries' audio is played
through 127.0.0.1:47840 ...", "clip N: streaming ... from Public library
(...)". The log:
"library: the Library box (which one) - ... shown", "library: Public chosen", "stream:
the Public library's list asked for - https://...", "stream: the Public
library has 2 book(s) - its books can be read (N s)". WHAT A BOOK
ALLOWS (zip 473): each book of BookManager's /books and of library.json
says `downloadable` ("always" / "never"; one not known yet = never) and
`streamable` (true / false); not given = always / true. Not streamable:
not shown at all (owner 19:07; "stream: ... left out - not
streamable"). DOWNLOAD BOOK (zip 474; a phone, tablet or TV - the Apple
TV not yet): a menu row - on the page after Book storage, in the library
after Open book with a streamed book selected - for a book of
BookManager or Public whose list says downloadable, its value the
book's size ("downloading" while it is). The room is checked first: when
it would leave less than 1 GB free, a note says so and nothing is
fetched; else the menu closes at once (no note to answer - zip 512,
owner 2026-11-30) and the "Downloading" dialog shows it (zip 514): the
title and where it goes, a bar with "312 of 924 MB", and **Cancel** (OK
or a tap: the dialog goes at once, the download stops and its part is
deleted when its fetching ends - zip 515); **Back** hides
the dialog and the download goes on, a bar at the window's foot showing
it ("Downloading "<title>" to <place> - 312 of 924 MB (34%)", a line a
book). The count is the bytes the download writes, told as it writes
them; the log has a line every tenth of the book (MB and MB/s), "no
bytes for 15 s" when the count stands still and "bytes again after N s"
when it moves again (zip 515); the file grows as the bytes come, never
sized to the whole book first (zip 516 - a memory card or USB drive
filled that size with zeros before the first byte) - while the book is fetched whole into the Books folder (from the copy in the cache
if there is one - no second fetch). Once it is in, the library reads it
from that file (its place, index and cover go with it), also offline;
Remove the copy on this device takes it away again. A failure is said
in a note when no menu is open. DOWNLOAD TO (zip 501, Android): with a memory card or
USB drive in, Download book asks where - "This TV" and each card or
drive by the name Android's Settings give it ("SanDisk USB drive", "SD
card"; zip 511 - "Drive <volume id>" only when the system names none),
each with its free space (a drive's measured on the nearest folder that
is there - its Books is made at the first download; zip 501 showed
none) - the last place used chosen first (one OK;
kept as "downloadTo" in EpubReader.json); with none, no question. A
drive's Books folder is the reader's own folder on it
(<drive>/Android/data/com.epubunum.reader/files/EpubUnum/Books - Android
removes it with the app): its books are in Downloaded with the label,
and a drive taken out leaves them in the library, faint ("Not there
now" when opened), until it is back. Since zip 475 its cover in the library
says "Downloaded" in a small label at the top-left - dark, with a white
border inside a black one, so that it shows on any cover - for every
book read from the device's own file that came from BookManager or a web
library (a book taken from an offer too). SINCE ZIP 481 A LOCAL COPY IS
DOWNLOADED (owner 2026-11-30: "If a book has a local copy it is deemed
downloaded"): the label is also (Android, and iOS since zip 482) on every
book in the reader's own Books
folder - Android/data/com.epubunum.reader/files/EpubUnum/Books, on an
iPhone / iPad Documents/EpubUnum/Books (books BookManager sent through
the link panel, also before the phone streamed, and books copied there
over USB or with the Files app). A book of a folder the user chose, or
put elsewhere in the iPad's Documents with the Files app, is the
device's own: no label. (Zip 481 also labelled a streamed book with a
whole copy in the cache; zip 483 took that back - it stays in its
library, unlabelled: the system may empty the cache.) The log: "download: <book> (N MB) from
... into ...", "download: <book> is on this device (N s)", "... not
downloaded - <why>". A book not downloadable is never kept in the cache (a copy
kept before is dropped). A book downloaded no longer keeps its copy in the
cache too (zip 497: "cache: <book> - its copy dropped, the book is
downloaded (N MB back)") - except the book open at the time, which is read
from that copy until it is opened again. Library and the Public library: iOS
(zip 471) and Android (zip 480); the desktops do not have them yet.

The Apple TV is not this program: Delphi has no tvOS target - a separate
Swift app, in a repository of its own (owner, 2026-11-27).

**The App Store (zip 478).** The iPhone / iPad app goes to the same App
Store Connect record as the Apple TV's (bundle com.epubunum.reader,
free). Its icons are the Apple TV's design as one square
(tools/make_ios_icons.py writes `ios/<class>.png`, the .dproj names them),
its Home screen name is "epubunum", its version 0.0.N / build N (zip 478:
0.0.478 / 478 - every upload needs a higher build), Delphi's unused
privacy strings are gone and `ios/PrivacyInfo.xcprivacy` (Apple's privacy
manifest: no tracking, no data collected, the reasons for the file-date,
disk-space, user-defaults and boot-time calls) is deployed to the
bundle's root. Built as iOS Device 64-bit, Release, Application Store;
the .ipa delivered with Transporter.

### One book, two places: the device's own copy first (zip 399)

A book is one entry of the library, by its file name, wherever it is
read from - its place, index, cover and counts go with the name. When
the same book is in a books folder (the TV's USB drive, the phone's
storage) and on BookManager, the library reads it from the copy that is
there now, the device's own first: BookManager's books become the USB
drive's when that folder is added (they were left faint and the
folder's copies skipped as doubles - owner, 21:47: "zero books are
available"), and go back to BookManager's when the drive is taken out
and BookManager runs ("If local becomes unavailable but network makes
it available then the transient copy is available again"). This is
looked at each time the library is shown; opening a book whose copy has
gone since (a drive taken out - "local storage may be swapped at any
time") looks at the folders again first, and says when no copy is
there. The book open at the time is left as it is.

A books folder whose memory card or USB drive is taken out (zip 492)
keeps its books in the library, faint ("Unavailable"), with their
places; Menu > Books folders says "not there" beside it, and they are
read again when the card or drive is back. (Before, Android answered the
folder with no books and no error, and its books were taken off.) Only
THAT folder's books are kept so (zip 517): a book of a folder that was
read and no longer has it - deleted, by the reader or by another app -
leaves the library (Downloaded too) the next time it is shown. Before,
one card out kept every folder's missing books in view.

A book that cannot be opened because its file is not there (deleted,
moved, or the file damaged - Android answers ENOENT) is taken off the
library with a note in the reader's own words: '"<title>" was not found
on this TV - deleted, moved or its file damaged' (zip 518). Any other
failure to open says '"<title>" could not be opened' and why, in a note
on a phone or TV - never Android's own exception text in a system box.
Since zip 523 EVERY message goes through one routine (Say): the
reader's own note wherever its menus are the pad / touch ones (phone,
tablet, TV, Big Picture), the system's box on a desktop - the cover
chooser (Cover of this book, in a TV's menu too) no longer shows system
boxes; each message is in the log ("said: <title> - <text>").
Since zip 526 whether a book can be read is ONE answer (BookState):
here, away (its card, drive or books folder not there - kept, faint),
unreachable (its BookManager or web library not answering - kept, faint)
or gone (its folder read and the book not in it - taken off). The
library's faint covers, the menu's Open book and Cover, Download book,
the books taken off and Open all ask it; the notes for away and
unreachable are worded in one place.
Remove the copy on this device is offered in the Downloaded library
only, for the device's own books (zip 527): a BookManager book's
streaming copy kept in the cache is not "a copy on this device" to the
user - the storage budget looks after the cache.

A books folder chosen at a card's or drive's top (or the device's own
storage) also holds Android's folder for apps, where the reader's
downloads to that drive go (`Android/data/com.epubunum.reader/files/
EpubUnum/Books`). Android 11 lists those files through the chosen folder
but will not open them that way ("open failed: ENOENT"), so the reader
lists its own files there by their path and leaves every other app's
`Android/data` and `Android/obb` out (zip 519). Android itself makes
`Android/data/com.epubunum.reader` on every card or drive the reader is
used with (and `LOST.DIR` on each one it mounts).

### Book storage: held to a size, never the device's last space (zip 397)

What the reader keeps of each book on the device - its index, chapter
list and page layouts (`index\<md5>.*` beside the settings) - is held to
a size: **250 MB on a TV, 1 GB on a phone, 2 GB on a computer**, changed
in the menu (**Book storage**: 100 MB / 250 MB / 500 MB / 1 GB / 2 GB,
with what is used now). Covers are not counted (the library shows them;
a few hundred KB each). When the store is over its size, books make
way (`src/uBookStore.pas`):

1. books no longer in the library;
2. books prepared in the background but never opened, the oldest first;
3. opened books, the one not opened for longest first.

The open book, the one being prepared and the three opened last never
make way. The background preparation stops when the store is full (it
never pushes out an opened book for one never opened); opening a book
always works - its index is written and the store made to fit after.
Each book counts its openings and when it was last opened (the
settings' "opens" and "lastOpen"; a book with a place from before counts
as opened).

**Never the device's last space** (owner: "It must NEVER be possible to
run out of storage space"): nothing the reader writes for itself - an
index, a chapter list, page layouts, a cover, the settings - is written
when it would leave less than **1 GB** free on that volume: the index is
then not kept (the book opens the slow way), no cover is made (the title
shows), the settings stay as they were. When other apps leave the
volume with less than 1 GB free, books make way until it has. Books
received from BookManager (its Reader tab) keep the same 1 GB free. The
settings are written to a temporary file and renamed (a full volume or
a kill half-way can no longer leave half a library), and the debug log
goes to `.old` at 8 MB (at most 16 MB in all) - on Windows too while
another program has it open: then it is copied to `.old` and emptied in
place, as it cannot be renamed.

The start of the log says what the store holds ("store: 180 MB for 32
book(s) - indexes ..., chapters ..., page layouts ...; covers ...; 6.2 GB
free on the volume, 1.0 GB always kept free"), and every book that makes
way is named.

On an Apple TV (a later port) the system may delete these caches at any
time and gives an app 500 KB of persistent storage: everything here is
made again when needed; the settings must stay small. Remote storage
(iCloud, Google) is never required - optional only (owner).

### BookManager's books, streamed to a TV (zip 392)

A TV listens for BookManager all the time (not only while the link panel
is open). Once it is paired with one (Get books from BookManager, then
pairing from BookManager's Reader tab, as a phone), all of that
BookManager's books - its Books tab's fetch folder - are in the TV's
library while BookManager runs, read from the computer: nothing is
copied to the TV (BookManager's Reader tab still stores books, by
hand). The BookManager is one more entry of Books folders ("BookManager
on MONSTER"); taken off, its books leave the library and it is not put
back until the two are paired again.

- A streamed book is named `bookmanager://ID/PATH` (ID: BookManager's id
  on the link, PATH its path there) and goes through the reader as a
  books folder's book does: its text is read by blocks of 512 KB
  (`/book?path&offset&length`, the newest 32 kept) through Epub.Zip's
  EpubStreamOpener (`src/uStreamBook.pas`), so the library, the index,
  the chapters and the background preparation work as for any book.
  One book is opened many times - for the page shown first, whole, for a
  page's pictures, for where its sound begins - and since 0.0.823 a block
  one opening fetched is not fetched again by the next
  (`src/uStreamBlocks.pas`: the newest 64 blocks of all the streamed
  books, ten minutes at most; the log's "stream: ... N block(s) asked of
  its server, M had from the blocks kept"). While a streamed sound is
  asked for and not heard yet the background preparation reads no other
  book from a server (0.0.823: it began the next book 15 s after an
  opening, beside a player still waiting for its sound).
- Its audio is played by Android's player straight from BookManager
  (`/slice`, which answers the player's byte ranges) - the manifest
  allows plain http for that (`usesCleartextTraffic`: Android 9 on
  refuses it otherwise).
- BookManager not on the network (not started, closed, the computer
  asleep): its books stay in the library, faint; choosing one says that
  BookManager is not running, and the background preparation leaves them
  until it is back. The TV looks for BookManagers and asks for their
  lists every 20 s; the log's "stream:" lines say who was heard, paired,
  how many books, who left.
- New books (any, on a phone or a TV) are read into the library in a
  thread since zip 394 - a streamed book's header and cover come over
  the network - so the library and the remote answer meanwhile; the
  cover's picture is made back in the window's thread.
- A held OK, Play / Pause or Menu is one press (its repeats are not
  presses), and the same key coming down again within 0.3 s of coming
  up is not one either: the Shield's Play / Pause did both, one press
  playing, stopping and playing (zip 394; the log says "tv: remote key
  179 ignored - ..."). The D-pad still repeats.

### Its icon

`tools/make_icons.py` writes the Android icons into `android/` beside the
project: `LauncherIcon_36.png` to `_192.png`, and the adaptive icon's
three vector drawables (`AdaptiveIcon_Background.xml`, `_Foreground.xml`,
`_Monochrome.xml`), and the picture shown while the app starts
(`Splash.xml`, `SplashV31.xml` and a `...Dark.xml` of each: the whole icon
on its navy tile), and the TV's banner `TvBanner_320x180.png` (the tile
and the name; deployed to `res/drawable-xhdpi/tv_banner.png`).
`EpubReader.dproj` names them for Android 64-bit.

## Sound

The reader plays through one class, `TReaderPlayer` (`src/uPlayer.pas`),
so that a phone or a TV box can have a player of its own later. On a
desktop that class is `src/uPlayerFFmpeg.pas`:
the book's audio is played by FFmpegAPI's `TFFmpegAudioPlayer`: FFmpeg
streams the audio file (extracted from the book once) to the platform's
output - WASAPI on Windows, PulseAudio / PipeWire on Linux and SteamOS - and
the player's clock (the sound really being heard) picks the sentence to
highlight. Put FFmpeg 8's shared libraries (`avutil-60.dll`,
`swresample-6.dll`, `avcodec-62.dll`, `avformat-62.dll`, and for the speed
slider `swscale-9.dll` and `avfilter-11.dll`) next to the program or on
PATH; a GPL or an LGPL build will do, and its licence is
written to the log. On Linux the same six as `libavutil.so.60`,
`libswresample.so.6`, `libavcodec.so.62`, `libavformat.so.62`,
`libswscale.so.9` and `libavfilter.so.11` - ffmpeg-dev's
`dlls/linux-x64` - next to the program (they find each other there), or
on `LD_LIBRARY_PATH`; the sound goes through `libpulse-simple.so.0`
(PulseAudio, or PipeWire's pulse server - SteamOS has it). Without FFmpeg the book still reads, without sound;
without a sound device it plays silently and the highlight still follows.
macOS sound comes later.

The tool bar's icons are drawn as Sprite3D's results view draws them: a
`TPath` in a `TButton`, coloured by the style.

## Where the code is

`src/uMain.pas` is the form: everything with a field of the window in it.
It is being split, a stage a zip, nothing changed in what it does (owner
2026-11-28). Stage 1 (zip 416) took its plain routines out:

- `src/uReaderFiles.pas` - the program's, the books' and the settings'
  folders, a book's index file, files written whole (a temporary file,
  then renamed), a book opened from its index, the audio inside a book,
  EpubBuilder's output folder.
- `src/uChapters.pas` - a book's chapter list (TChapterList: made from
  the book, kept beside its index, read back) and the background
  preparation's job (PrepareBook).
- `src/uReaderCovers.pas` - the library's cached covers (the book's
  picture, or a made one).
- `src/uOpenWith.pas` - "Open with" for .epub files (Windows, Linux).
- `src/uReaderUtil.pas` - small routines: TouchBuild, MenuLayout, the
  library's title and sort keys, the find box's key, a few log lines.

Stage 2 (zip 420):

- `src/uReaderSettings.pas` - a book of the library (TRecentBook), the
  library's orders (LibraryOrderOf), and EpubReader.json read and
  written (TReaderSettings; the form's LoadSettings / SaveSettings copy
  its fields in and out).

Stage 3a (zip 427):

- `src/uReaderStreams.pas` - BookManager's books streamed (a TV, an
  iPhone / iPad): TReaderStreams, the finder that hears the BookManagers
  all the time, the address typed and Bonjour's finds watched (zip 434),
  and the look through them every 20 s; the form adds a paired one's books folder to the library
  and shows the library again through its events.

Stage 3b (zip 430):

- `src/uReaderLink.pas` - Get books from BookManager: TReaderLink, the
  link's server and finder and what its panel says (status, the pairing
  code, the book coming, the books received); the panel itself stays the
  form's. One object for the form's life: Stop frees the server, a late
  event finds nothing to do.
- `src/uReaderPair.pas` (zip 821) - pairing begun on the reader, its plain
  routines: the six digits of the code a library shows (a step, the
  code, where their cells are across an area - for drawing them and for a
  finger on them, zip 822), two libraries of one name told apart, and a pairing's
  lines in the settings added (PairTokenAdd) or forgotten
  (PairLinesForget). No window, no network: the box, the cells' drawing
  (CodeBoxPaint, in the pad menu's picture area) and the calls
  (LinkCodeAsk, LinkCodeSend, LinkForget) are the form's.

Not a stage of the split (zip 439):

- `src/uNowPlaying.pas` - the lock screen and Control Centre (iOS):
  NowPlayingStart (the buttons to the form's NowPlayingCommand),
  NowPlayingShow / NowPlayingClear; nothing elsewhere.

Audiobooks (zip 813):

- `src/uAudioScreen.pas` - an audiobook's screen; `../common/uAudioBook.pas`
  - its name, chapters and files. The playing is the form's (OpenAudioBook
  and the Audio... methods after it).

Next: the library's grid (stage 4).
