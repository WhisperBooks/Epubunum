# The readers' UI, part 2 of 4: Themes, opening a book, the page, the control method, what a reader remembers, an empty library (sections 3b2, 3a, 3c0, 3c, 3d, 3e, 3f, 4)

Part of `notes/ui-design.md` - split by its sections on 2026-12-08
(zip 760: it had passed 128 KB). The note's rules, the marks (DECIDED /
BUILT / PROPOSED / OPEN) and which part holds which section are in
`notes/ui-design.md`. A section keeps its number: "ui-design 6" is
section 6 wherever it is. EACH PART STAYS 64 KB OR LESS
(tools/project_check.py); one that would pass it is split again.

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
   A PLAY starts at the play, after the recording's opening (who reads
   whom), where its script file says so (`start`, drama-and-lines.md) -
   the owner, 2027-01-02 13:26: "there's a lot of part + player stuff at
   start". Going back still plays it. BUILT 0.0.880, not run.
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
   for the cache (2) starts 10 s after its sound is HEARD (0.0.810;
   until then 10 s after it was asked for) and is kept to
   20 MB/s, so the sound's `/slice` is never starved by it (the Shield,
   2026-12-06 19:05: "a definite issue starting sound and synching ...
   Ender had a long pause" - the copy took the Wi-Fi while the sound
   waited). Every reader that keeps a copy. BUILT 0.0.702; SEEN on the
   Shield 19:13: "OK, that's better". Link-protocol.md has the rule.
5. **A streamed sound that takes its time says so** (the owner 2026-12-19,
   the Shield closed by Android while a slow network's sound was opened;
   the plan answered "y" 10:34). The window goes on. A second after Play,
   with no sound yet: "Opening the sound", the title, "From <its server>
   - N s" ("The network to <its server> is slow - N s" from 15 s), the
   bar, Cancel. OK / Enter / Space / Play, Back / Esc, a pad's A / B /
   Menu are all its Cancel; nothing reaches what is under it. Cancelled
   or stopped: the sound let go, Play asks again from the same clip.
   Failed, or nothing in 3 minutes: "No sound" and why; the next Play
   opens it anew. NOT over a menu, the library, or in Bedtime (its keys
   are bookmarks; nothing lights the night). BUILT 0.0.810 - Android; on
   EVERY platform since 0.0.811 (the owner 2026-12-19 11:08: "Shouldn't
   freeze etc on any device"): a jump in a streamed sound on a desktop
   too, and a desktop's sound copied out of a book ("From this device" -
   however long it takes). Not run.
6. **A page never waits for the network** (the owner 2026-12-19 11:08:
   "Shouldn't freeze etc on any device"; 11:22: "There is an image at the
   start of hte test book"). A book read from a server, with no copy here:
   a picture's room is left empty until it comes, and the text on the
   screen does not move when it does; a chapter not laid out before is an
   empty page, after half a second with "Getting this page from <its
   server>...". The next chapter is made ready while this one is read.
   BUILT 0.0.812, not run.

7. **Back in the library, nothing more is asked of the server.** DECIDED
   (the owner 2026-12-19 14:55: "when streaming anything when you return to
   library stop requesting data from the server/picoPanel etc"). A book and
   an audiobook alike, by whatever way the library is reached, and when
   another book is opened over one: the sound's connection is closed (a
   paused player kept it open), the copy being kept stops where it is and
   goes on from there when the book is played again, the page's pictures and
   next chapter are no longer fetched, and no other book of a server is read
   to be ready for later while the library shows - so a streamed book's
   first opening may take longer. STILL ASKED, the library's own: the
   server's list, and a new book's title and cover. STILL GOING: a Download
   the user asked for, and a book BookManager sends. BUILT 0.0.819, not run.

**Closing a book** (DECIDED, the owner 2026-12-07 13:49: "When pressing
Back to exit a book there is a brief but notable pause - Show a pop-up
dialog like the Opening book one simply saying "Closing Book""): Back,
the system's Back and the menu's Library stop the sound at once and show
"Closing book" (the title, "Keeping your place") while the place is kept,
the book closed and the library listed. BUILT 0.0.735; SEEN on the Fire
TV Stick 0.0.737 (1.7 s). The iPad (2026-12-08): a book is closed by the
page menu's Library row - a finger's (0.0.728).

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
| Back (a pad: its right face button) | the library the book was opened from (the owner: "[B] should return to the calling library"). In the library a pad's Back does NOTHING - the book is opened by choosing its cover (3.13). A TV REMOTE'S BACK THERE ASKS "Exit EpubReader?" Yes / No, No selected, Back again = No (DECIDED, the owner 2026-12-22 16:02: "make the Back button in the remote Exit the App asking for Y/N confirmation first - this is a common pattern on Android"; "This should only happen from the Library's main menu" - read as the library with no menu over it, an empty one's box too). BUILT 0.0.835, Android TV, not compiled |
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
| Highlight, Highlight type, Highlight word | `highlight` (word, phrase, sentence, off - off since 0.0.765), `highlightTrailing`, `highlightWord` | sentence; whole; word on |
| Play in the background (a phone, tablet, TV) | `playInBackground` | Off |
| Follow reading (Scroll / Page turns; 0.0.766) | `followPage` | Off (Scroll) |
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

## 3f. An audiobook's screen

All that is only an audiobook's is in `notes/ui-audio-only.md`: its screen
and controls are its sections 3 and 4 (until 0.0.814 they were here).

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
