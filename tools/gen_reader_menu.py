#!/usr/bin/env python3
"""EpubReader's menus: which rows there are, and which menu each is in.

    python3 tools/gen_reader_menu.py [--check]

ONE definition (the owner, 2026-12-03: "It would be good if we had some
structured way to design the menu layout and actions"): the tables below.
The script writes

* demos/EpubReader/src/uReaderMenu.pas - the rows' numbers and words and
  each menu's list, which uMain builds its menus from;
* notes/reader-menu.md - the same as tables, to read;
* notes/reader-menu.json - the same for the readers that are not Delphi
  (ReaderTVOS, ReaderVega), to follow.

Never edit those three by hand: change the tables here and run the script
again. Raise MENU_REVISION whenever a table changes. --check writes
nothing and fails when a file is not what the tables give.

A menu is opened in one of three states (the owner):
  1 in the library, no book selected;
  2 in the library, a book selected;
  3 in a book.
State 1 is state 2 without the book's rows - so the library has ONE list
here (MENUS["library"]) and its book rows carry the condition "book".

SUBMENUS (zip 587; the owner: "Some will be moved to submenus"): a row
that opens a list of rows of its own, in whichever menu it is put. Each
ended with BACK (a finger has no Back button) until zips 731 - 734: none
has one now (Back, B, Esc and a tap beside close them - zip 729); BACK is
kept in ITEMS for one that wants it again, and is then its last row.
A submenu may hold ONE level of submenu (zip 730: Settings > Look and
Feel), no deeper.

WHAT A ROW DOES is uMain's (PadMenuChoose, PadMenuStep, PadMenuValue,
MenuRowOff, by the row's MENU_ number); this file says only where it is.
"""
import argparse
import json
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
UNIT = os.path.join(ROOT, "demos", "EpubReader", "src", "uReaderMenu.pas")
NOTE = os.path.join(ROOT, "notes", "reader-menu.md")
JSON = os.path.join(ROOT, "notes", "reader-menu.json")

# RAISE BY ONE WHENEVER A TABLE BELOW CHANGES
#   1 - 2026-12-03 (zip 581): the menus as uMain's MainMenuIds made them,
#       nothing moved - the mechanism only
#   2 - 2026-12-03 (zip 582): "Open a book" out of the page's menu and,
#       on a desktop, out of the library's (the owner: "You can't open a
#       book if none are selected (1) or if you're reading one (3)" - a
#       book is opened by its cover, or Open book with one selected). The
#       row stays in the library's menu only where it is "Books folders"
#       (Android): the condition folders_or_desktop became folders
#   3 - 2026-12-03 (zip 583): "Show unavailable books" in the library's
#       menu (the owner, of a book only an absent BookManager has - shown
#       faint, or left out: "Both are valid - could make it a user choice
#       in the menu")
#   4 - 2026-12-03 (zip 584): Text size and Speed out of the library's
#       menu (the owner: "Text Size + Speed = Only in Book")
#   5 - 2026-12-03 (zip 585), the owner's list: Select library, Library
#       order, Cover of this book, Book storage and Remove the copy "Not
#       in Book" - out of the page's menu; Library too, but KEPT on a touch
#       build until it is seen that a phone has another way back (a pad's
#       B, a key's Esc and a desktop's bar button are the way elsewhere);
#       "Exit below About (All menus)"
#   6 - 2026-12-03 (zip 587): SUBMENUS - "Reading" (the highlight's
#       three rows, Learn to read) and "Settings" (Dark mode, Show
#       unavailable books, Book storage, Play in the background,
#       Controls). A FIRST CUT, the owner's to change. The condition
#       "library" (Book storage and Show unavailable books are "Not in
#       Book"). About and Exit stay the last two rows of both menus
#   7 - 2026-12-03 (zip 588), the owner, of the library with a book
#       selected: "Leave Open Book as an option then add a submenu 'This
#       Book...' -> Download book, Remove the copy, Cover of this book"
#   8 - 2026-12-03 (zip 589), the owner: "In a book / Highlighting... ->
#       Submenu Highlight, Highlight Type, Highlight Word" - the submenu
#       READING is HIGHLIGHTING, those three; Learn to read is a row of
#       the book's own menu again (where he wants it: asked)
#   9 - 2026-12-03 (zip 592), the owner: "Learn to Read can go into
#       Settings / Play/Pause + Back To Book have little function with
#       keyboard/joystick so should be omitted (but the play/pause has
#       uses in TV Readers)" - LEARN in SETTINGS (condition "page"); PLAY
#       only on a TV ("tv"); RESUME only where a finger works the menu
#       ("finger" - MINE: he did not speak of phones; a tap beside the
#       box closes it there too, so it may go altogether)
#  10 - 2026-12-03 (zip 595): Settings' "Columns" and "Current book
#       larger" (the library's; the owner, of 7 then 5 columns on the
#       Steam Deck: "This is why we need user-adjustable columns")
#  11 - 2026-12-03 (zip 598): Settings' "Font", in a book (the owner: "A
#       friend ... mentioned Fonts - great idea... Could go in settings
#       to keep it out of the way")
#  12 - 2026-12-04 (zip 638): Settings' "Sign out of the link site" -
#       code-only linking (notes/Link-protocol.md 6b: "Sign out of the
#       link site" forgets the pairings made by its tickets), only while
#       the reader is in an account or still holds such a pairing
#  13 - 2026-12-05 (zip 669): Settings' "Book storage" is "Storage" - a
#       page of its own (the owner: "Add the storage menu to settings. Let
#       it limit cache size and download sizes ... This is a general
#       design rule"): the places in their order of use, each with its
#       page, and Book indexes (the store's size this row stepped)
#  14 - 2026-12-05 (zip 685): This book's "Move to..." (the owner: "User
#       should be able to move books to alternate storage if downloaded")
#       - after Remove the copy; only for a downloaded book that is not
#       the open one, with another storage place that has room
#  15 - 2026-12-06 (zip 705), the owner (notes/ui-design.md 6b): "Library
#       Order - move that into Settings. This makes space for Reading Mode
#       which replaces it" - SORT in SETTINGS (condition "library"); LEARN
#       is "Reading mode" (Normal, Learning - Learn to read -, Bedtime,
#       Recall: a list), a row of the PAGE's menu ("The book has to be
#       open for this to make any sense"), out of Settings
#  16 - 2026-12-07 (zip 713), the owner: "an optional monochrome screen
#       shader for testing" - PREVIEW ("Screen preview": Normal, Mono
#       e-ink, Colour e-ink) in SETTINGS after DARK, in a book only
#       ("page") and only with "debug": true in the settings file (the new
#       condition "debug")
#  17 - 2026-12-07 (zip 714): DARK ("Dark mode", On / Off) is THEME
#       ("Theme": the themes of tools/gen_reader_themes.py and System,
#       stepped) - notes/ui-design.md 3b2
#  18 - 2026-12-07 (zip 715): PREVIEW without "debug" for now - the owner
#       could not set "debug" on the Shield ("Just default to on for now")
#  19 - 2026-12-07 (zip 716): PREVIEW in the library's Settings too (not
#       "page") - the owner: "The preview should be available on library
#       too"
#  20 - 2026-12-07 (zip 717): PREVIEW with "debug" again (both menus'
#       Settings) - the owner: "the Screen Preview can be only when debug
#       enabled"; debug is turned on by About's build pressed 7 times
#  21 - 2026-12-07 (zip 719): THEME's words name Colour e-ink
#  22 - 2026-12-07 (zip 720): THEME_EDIT ("Theme colours") in SETTINGS after
#       THEME - Themes part 2 (3b2)
#  23 - 2026-12-07 (zip 721): THEME's words name Colour e-ink dark and
#       User-Defined
#  24 - 2026-12-07 (zip 722): THEME_EDIT's words "Modify Theme Colours" (the
#       owner 12:35: "rather than labelling it Theme Colours - Modify Theme
#       Colours")
#  25 - 2026-12-07 (zip 728), the owner 13:23: "make Android TV like Steam
#       to start" (notes/ui-design.md 6, "Android in line with Steam") -
#       the page's LIBRARY and DOWNLOAD "finger" (were "touch"): a TV's
#       page menu is Steam's with its Play row; its Back is the library
#       and its library's This book downloads
#  26 - 2026-12-07 (zip 730), the owner 13:32: "New submenu Settings ->
#       Look & Feel: Library Order, Columns, Current Book Larger, Show
#       Unavailable Books, Theme, Modify Theme, Screen Preview (if in Debug
#       Mode)"; 13:32 "This applies to Steam too" - LOOK in SETTINGS, a
#       submenu in a submenu (one level more, no deeper)
#  27 - 2026-12-07 (zip 731), the owner 13:37: "Move Book Folders into
#       Settings, replacing Back (no longer needed)" - OPEN ("folders",
#       "library") Settings' last row; Settings without BACK
#  28 - 2026-12-07 (zip 732), the owner 13:38: "Remove back from Look&Feel
#       submenu" - LOOK without BACK
#  29 - 2026-12-07 (zip 733), the owner 13:39: "Look Feel => Look and
#       Feel" - LOOK's words (the "&" was a risk in a Windows build too)
#  30 - 2026-12-07 (zip 734), the owner 13:46: "Remove Back from Storage,
#       Select Library, This Book, Highlighting, Combin reading menu
#       options Speed, Text Size, Reading Mode into a new menu option
#       called Reading (no Back). These changes make nearly all menus
#       non-scrolling" - READING in the page's menu; no submenu has BACK
#  31 - 2026-12-09 (zip 764), the owner 16:56: "Add a debug-only menu item
#       to settings that enables "Battery Logging". This is usually false
#       unless turned on in debug mode and does not persist" - BATTERY_LOG
#       Settings' last row, "debug" and "omit_off" (left out where the
#       battery cannot be read: Android only)
#  32 - 2026-12-09 (zip 765), the owner 17:55: "Highlight is
#       word/phrase/sentence - we'll want to add "Off" and get it to do
#       just that" - HIGHLIGHT's words name Off
#  33 - 2026-12-11 (zip 766), the owner 09:32: "build a version that does
#       page turning rather than scrolling so we can compare" - FOLLOW
#       (Scroll / Page turns) in READING, after Reading mode
#  34 - 2026-12-11 (zip 772), the owner 19:12: "A useful switch in Reader
#       would be No Wifi while Reading from Reader itself" - NET_READING
#       (Paused / On) in READING, after Follow reading
#  35 - 2026-12-19 (zip 820), the owner 17:07: "Add a debug option that
#       forgets everything - clear all pairings, any cache, books
#       downloaded etc" - FORGET, Settings' last row, "debug", in the
#       library only
#  36 - 2026-12-21 (zip 827), the owner 09:16: "On All Readers menus
#       change the text for "Select library" to "Library"" - LINK's words.
#       (LIBRARY, a phone's row in the PAGE's menu that goes to the
#       library, is "Library" too: the two are never in one menu - LINK is
#       the library's menu's, LIBRARY the page's)
#  37 - 2026-12-29 (zip 861), the owner 20:28: "Can we add a new option to
#       This Book -> Technical Details..." - DETAILS, This book's last row
#  38 - 2026-12-29 (zip 863), the owner 20:56: "We also want to add a Book
#       Details option to about this book" - BOOK_DETAILS, above it
#  39 - 2027-01-02 (zip 882), the owner 15:42: "I'd expect that Play starts
#       with Plart selection then start playing ... Would also need a way to
#       clear part selection do someone else can try - This Play -> Clear
#       part selection for example from main library screen" - PARTS, first
#       in READING; CLEAR_PARTS, first in This book
#  40 - 2027-01-02 (zip 887), the owner 16:09: "all books need a reset - just
#       make it reset book for all books. For normal books this clears place
#       etc for plays it additionally clears part lists" - RESET in This
#       book, in place of CLEAR_PARTS
MENU_REVISION = 40

# The rows. (name, words, about a book, what it is)
#   name   - MENU_<name> in Pascal; its place here is its number, which is
#            kept in nothing (rows may be added at the END or anywhere once
#            uMain has no number written out)
#   words  - what the menu shows (uMain changes a few as it draws: "Pause"
#            while playing, "Books folders" on Android, "Remote" on a TV)
#   book   - True: the row acts on ONE book (the one selected in the
#            library, or the open one) - never shown in state 1
#   doc    - for the unit's comment and the note
ITEMS = [
    ("RESUME", "Back to the book", False, "Closes the menu: the page again."),
    ("OPEN", "Open a book", False, "Android: its Books folders (the menu's words there). Not in a desktop's menus."),
    ("LINK", "Library", False, "Downloaded, Cached, BookManager or a web library (\"Select library\" until zip 827)."),
    ("LIBRARY", "Library", False, "From a page to the library."),
    ("SORT", "Library order", False, "Recent, Title, Author, Year, Genre (left / right, or chosen: the next)."),
    ("CONTENTS", "Contents", True, "The open book's chapters."),
    ("SIZE", "Text size", False, "Left / right."),
    ("SPEED", "Speed", False, "Left / right."),
    ("THEME", "Theme", False, "Light, Dark, Sepia, Black, High contrast, E-ink light, E-ink dark, Colour e-ink, Colour e-ink dark, User-Defined or System - stepped (notes/ui-design.md 3b2; Dark mode's On / Off until zip 714)."),
    ("HIGHLIGHT", "Highlight", False, "Word, Phrase, Sentence or Off (nothing lit; the page still follows the reading - zip 765)."),
    ("HIGH_TYPE", "Highlight type", False, "All, or Trailing (only up to the word). Faded with Word or Off."),
    ("HIGH_WORD", "Highlight word", False, "On: the word in its own colour. Faded with Word or Off."),
    ("LEARN", "Reading mode", True, "Normal, Learning (Learn to read), Bedtime or Recall - a list, in the open book (notes/ui-design.md 6b)."),
    ("CONTROLS", "Controls", False, "What the buttons or keys do (a TV: the remote's page)."),
    ("COVER", "Cover of this book", True, "Thumbnails to choose the library's picture of it from."),
    ("STORE", "Storage", False, "A page: the storage places in their order of use (each its downloads' and cache's limits, on / off, Clear the cache) and Book indexes (the size of what the reader keeps of the books)."),
    ("REMOVE", "Remove the copy on this device", True, "A downloaded book's file, or a streamed book's copy in the cache."),
    ("EXIT", "Exit", False, "Leaves the reader. Never on iOS."),
    ("ABOUT", "About", False, "The version, the copyright, the licences."),
    ("OPEN_BOOK", "Open book", True, "The book selected in the library."),
    ("BACKGROUND", "Play in the background", False, "On / Off (a phone, a tablet, a TV)."),
    ("DOWNLOAD", "Download book", True, "A streamed book kept whole on this device."),
    ("PLAY", "Play", True, "Play, or Pause while it plays - the page's first row."),
    ("UNAVAILABLE", "Show unavailable books", False, "On: a book that cannot be read now is shown, faint. Off: left out."),
    ("HIGHLIGHTING", "Highlighting", False, "A submenu: what is lit as the book is read aloud."),
    ("SETTINGS", "Settings", False, "A submenu: the reader's own choices."),
    ("COLUMNS", "Columns", False, "The library's columns: Auto (the screen's rule) or 3 to 12."),
    ("BIG_BOOK", "Current book larger", False, "On: the current book's cover is twice the size. Off: as the others."),
    ("FONT", "Font", False, "The page's font: the device's default, or a reading font found on it."),
    ("THIS_BOOK", "This book", True, "A submenu: what can be done with the book selected, other than opening it."),
    ("BACK", "Back", False, "A submenu's last row: the menu it was opened from."),
    ("SIGN_OUT", "Sign out of the link site", False, "Leaves the account at link.epubunum.com; the BookManagers paired through it are forgotten here."),
    ("MOVE", "Move to...", True, "A downloaded book to another storage place: copied, checked, then deleted where it was."),
    ("THEME_EDIT", "Modify Theme Colours", False, "A page: the theme in use's colours by role and its two marks - a colour chosen in a pop-up of Hue, Saturation and Lightness (Left / Right, steps of 8); a built-in theme changed says so and goes back to the built-in; User-Defined is the user's own (notes/ui-design.md 3b2)."),
    ("PREVIEW", "Screen preview", False, "A testing aid: the page as it is, as a monochrome e-ink screen shows it (16 greys) or roughly as a colour one does (notes/ui-design.md 3b2). Never kept."),
    ("LOOK", "Look and Feel", False, "A submenu of Settings: the library's order and layout, which books it shows, the theme and its colours (zip 730)."),
    ("READING", "Reading", False, "A submenu of a book's menu: Speed, Text size, Reading mode (zip 734)."),
    ("BATTERY_LOG", "Battery logging", False, "A testing aid: On - the battery, the app's CPU time and what it is doing, a line a minute to logs/battery.log beside the settings, each line on the storage at once (zip 764). Never kept: Off at every start."),
    ("FOLLOW", "Follow reading", False, "Scroll (the line read kept in the middle, gliding) or Page turns (the page left still, turned whole when the reading leaves it - e-ink; zip 766)."),
    ("NET_READING", "Network while reading", False, "Paused (the default) or On: paused, the reader asks nothing of the network and hears no BookManager while a book read from the device shows - on again in the library, in a menu, and for Get books from BookManager (zip 772)."),
    ("FORGET", "Forget everything", False, "A testing aid: the reader left as if just installed - pairings, the link site, the library and its places, the settings, covers, indexes, cached copies and, if wanted, the downloaded books - done at its next start (notes/ui-design.md 6; zip 820)."),
    ("DETAILS", "Technical details...", True, "A page: the book's file type, its size, and where it is - every place that has it, with whether it can be read there now (zip 861)."),
    ("BOOK_DETAILS", "Book details...", True, "A page: what the book's file says of it - title, author, narrator, year, publisher, genre, series, language, ISBN, length - and its synopsis, a page of its own (zip 863)."),
    ("PARTS", "Parts", False, "A play that says who speaks only (built in the style Play): who in the room says which parts - one, several or nobody. Also asked when such a play is first opened (zip 882)."),
    ("RESET", "Reset book", True, "The book as if never opened here: its place forgotten (Bedtime's bookmarks too), a play's parts as well, so that it asks again - asked first. Only on a book that has something to forget (zip 887)."),
]

# The conditions a row of a menu may carry. (name, Pascal, what it means)
CONDS = [
    ("touch", "mcTouch", "only in a build for a phone, a tablet or a TV (Android, iOS)"),
    ("not_ios", "mcNotIOS", "not on an iPhone or iPad"),
    ("book", "mcBookSelected", "only with a book selected in the library (state 2)"),
    ("folders", "mcFolders", "only where books folders are chosen (Android)"),
    ("omit_off", "mcOmitWhenOff", "left out when the row can do nothing now (else it is shown faint)"),
    ("page", "mcPage", "only in a book (state 3) - for a submenu's row, which both menus show"),
    ("tv", "mcTV", "only on a TV (its remote has no key for it everywhere)"),
    ("finger", "mcFinger", "only on a phone or tablet (a touch build that is not a TV)"),
    ("library", "mcLibrary", "only in the library (states 1 and 2) - for a submenu's row, which both menus show"),
    ("debug", "mcDebug", "only with \"debug\": true in the settings file (a testing aid)"),
]

# The menus: (row, conditions) in the order shown.
#   "page"    - state 3
#   "library" - states 1 and 2 (the rows with "book" only in state 2)
MENUS = {
    "page": [
        ("PLAY", ["tv"]),
        ("RESUME", ["finger"]),
        ("CONTENTS", []),
        # (zip 734, the owner 13:46: "Combin reading menu options Speed, Text
        # Size, Reading Mode into a new menu option called Reading (no
        # Back)")
        ("READING", []),
        ("HIGHLIGHTING", []),
        # (zip 728, the owner 2026-12-07 13:23: "make Android TV like Steam
        # to start" - a TV's Back is the library (3c) and its library's
        # This book downloads, as Steam's: both a phone's / tablet's only)
        ("LIBRARY", ["finger"]),
        ("DOWNLOAD", ["finger"]),
        ("SETTINGS", []),
        ("ABOUT", []),
        ("EXIT", ["not_ios"]),
    ],
    "library": [
        ("OPEN_BOOK", ["book", "omit_off"]),
        ("THIS_BOOK", ["book"]),
        ("LINK", []),
        ("SETTINGS", []),
        ("ABOUT", []),
        ("EXIT", ["not_ios"]),
    ],
}
# The submenus: the row that opens it -> its rows, in the order shown.
# A FIRST CUT (zip 587) - move rows between these and MENUS freely.
SUBMENUS = {
    "THIS_BOOK": [
        ("DOWNLOAD", ["omit_off"]),
        ("REMOVE", ["omit_off"]),
        ("MOVE", ["omit_off"]),
        ("COVER", ["omit_off"]),
        # (zip 887: in place of 882's Clear part selection)
        ("RESET", ["omit_off"]),
        ("BOOK_DETAILS", []),
        ("DETAILS", []),
        # (no BACK since zip 734 - the owner 13:46: "Remove Back from
        # Storage, Select Library, This Book, Highlighting")
    ],
    "HIGHLIGHTING": [
        ("HIGHLIGHT", []),
        ("HIGH_TYPE", []),
        ("HIGH_WORD", []),
        # (no BACK since zip 734)
    ],
    "SETTINGS": [
        # (zip 730, the owner 13:32: "New submenu Settings -> Look & Feel")
        ("LOOK", []),
        ("FONT", ["page"]),
        ("STORE", ["library"]),
        ("BACKGROUND", ["touch"]),
        ("SIGN_OUT", ["omit_off"]),
        ("CONTROLS", []),
        # (zip 731, the owner 13:37: "Move Book Folders into Settings,
        # replacing Back (no longer needed)" - out of the library's menu;
        # the library's only, as it was; Settings has no Back row: Back, B,
        # Esc, Menu and a tap beside the box close it - zip 729)
        ("OPEN", ["folders", "library"]),
        # (zip 764, the owner 2026-12-09 16:56: "a debug-only menu item to
        # settings that enables Battery Logging" - a developer's row, last;
        # left out where the battery cannot be read)
        ("BATTERY_LOG", ["debug", "omit_off"]),
        # (zip 820: last, where no press lands on it by the way)
        ("FORGET", ["debug", "library"]),
    ],
    # (zip 734) - in the owner's order; no BACK
    "READING": [
        # (zip 882: a play only)
        ("PARTS", ["omit_off"]),
        ("SPEED", []),
        ("SIZE", []),
        ("LEARN", []),
        # (zip 766: whole pages or the glide)
        ("FOLLOW", []),
        # (zip 772, the owner 19:12: "No Wifi while Reading from Reader
        # itself" - here, not Settings: Settings would pass the aim of 8)
        ("NET_READING", []),
    ],
    # (zip 730) - in the owner's order; in a book only the theme's rows
    "LOOK": [
        ("SORT", ["library"]),
        ("COLUMNS", ["library"]),
        ("BIG_BOOK", ["library"]),
        ("UNAVAILABLE", ["library"]),
        ("THEME", []),
        ("THEME_EDIT", []),
        # (zip 715, the owner 2026-12-07 11:50: "I can't connect to the
        # shield over USB to set debug. Just default to on for now" - shown
        # without "debug" until he says; put "debug" back then. Zip 716,
        # 11:56: "The preview should be available on library too" - not
        # "page" either. Zip 717: "debug" again - About's build pressed 7
        # times turns it on, as an Android phone's Build number)
        ("PREVIEW", ["debug"]),
        # (zip 732, the owner 13:38: "Remove back from Look&Feel submenu")
    ],
}
# A submenu held by another submenu -> that submenu (zip 730)
HOLDER = {name: parent for parent, rows in SUBMENUS.items() for name, _ in rows if name in SUBMENUS}

# What each menu is, for the unit's comments and the note
MENU_DOCS = {
    "page": "In a book (state 3).",
    "library": "In the library (states 1 and 2: the rows with mcBookSelected only when a book is selected).",
}
# The most rows a menu should have, so that it never scrolls - THE AIM
# (the owner: state 3 "has too many options so some need to go into
# submenus"). A menu over it is said, not refused, until the menus have
# been laid out anew.
ROWS_AIM = 8


def check_tables():
    """The rules. Returns the warnings; exits on a fault."""
    names = [i[0] for i in ITEMS]
    conds = [c[0] for c in CONDS]
    book = {i[0] for i in ITEMS if i[2]}
    assert len(names) == len(set(names)), "ITEMS: a name twice"
    used = set()
    for menu, rows in MENUS.items():
        assert menu in MENU_DOCS, f"{menu}: no MENU_DOCS entry"
        seen = [r[0] for r in rows]
        assert len(seen) == len(set(seen)), f"{menu}: a row twice"
        for name, cs in rows:
            assert name in names, f"{menu}: no row {name} in ITEMS"
            for c in cs:
                assert c in conds, f"{menu}.{name}: no condition {c} in CONDS"
            used.add(name)
    assert SUBMENUS, "SUBMENUS: none (the unit's table cannot be empty)"
    for parent in SUBMENUS:
        if parent in HOLDER:
            assert HOLDER[parent] not in HOLDER, f"submenu {parent}: in {HOLDER[parent]}, itself in a submenu - one level of submenu in a submenu at most"
    for parent, rows in SUBMENUS.items():
        assert parent in names, f"submenu {parent}: no such row in ITEMS"
        assert parent in used or parent in HOLDER, f"submenu {parent}: its row is in no menu"
        seen = [r[0] for r in rows]
        assert len(seen) == len(set(seen)), f"submenu {parent}: a row twice"
        # BACK, where a submenu has it, is its last row (zip 731: Settings has
        # none - the owner: "no longer needed")
        assert seen and ("BACK" not in seen or seen[-1] == "BACK"), f"submenu {parent}: BACK must be its last row"
        for name, cs in rows:
            assert name in names, f"submenu {parent}: no row {name} in ITEMS"
            for c in cs:
                assert c in conds, f"submenu {parent}.{name}: no condition {c} in CONDS"
            # not in a menu's own list as well as in a submenu of that menu
            for menu, top in MENUS.items():
                tops = [r[0] for r in top]
                assert not (parent in tops and name in tops), f"{name}: in {menu} and in its submenu {parent}"
            # nor in a submenu and in the submenu it holds
            if parent in HOLDER and name != "BACK":
                assert name not in [r[0] for r in SUBMENUS[HOLDER[parent]]], f"{name}: in {HOLDER[parent]} and in its submenu {parent}"
            used.add(name)
    for menu, rows in MENUS.items():
        assert "BACK" not in [r[0] for r in rows], f"{menu}: BACK is a submenu's row"
    for name in names:
        # (BACK: no submenu has one since zip 734 - kept for a submenu that
        # wants one again)
        assert name in used or name == "BACK", f"{name}: in no menu"
    # state 1 has nothing of a book: in the library every book row is
    # state 2's
    for name, cs in MENUS["library"]:
        if name in book:
            assert "book" in cs, f"library.{name}: a book's row without the condition \"book\" - it would show in state 1"
        else:
            assert "book" not in cs, f"library.{name}: not a book's row (ITEMS), yet only shown with a book selected"
    warnings = []
    for menu, rows in MENUS.items():
        if menu == "library":
            n1 = len([r for r in rows if "book" not in r[1]])
            for state, n in (("state 1", n1), ("state 2", len(rows))):
                if n > ROWS_AIM:
                    warnings.append(f"library, {state}: {n} rows at most (the aim is {ROWS_AIM})")
        elif len(rows) > ROWS_AIM:
            warnings.append(f"{menu}: {len(rows)} rows at most (the aim is {ROWS_AIM})")
    for parent, rows in SUBMENUS.items():
        if len(rows) > ROWS_AIM:
            warnings.append(f"submenu {parent}: {len(rows)} rows at most (the aim is {ROWS_AIM})")
    return warnings


def pas_string(s):
    return "'" + s.replace("'", "''") + "'"


def unit_text():
    L = []
    a = L.append
    a("(* @abstract(EpubReader's menus: the rows' numbers and words, and the")
    a("  rows of each menu.) GENERATED by tools/gen_reader_menu.py - never edit")
    a("  by hand: change the tables there and run it again. Menu revision")
    a(f"  {MENU_REVISION}.")
    a("")
    a("  A menu is opened in the library with no book selected (state 1), in")
    a("  the library with a book selected (state 2) or in a book (state 3).")
    a("  State 1 is state 2 without the book's rows: the library has one list")
    a("  and its book rows carry mcBookSelected. What a row DOES is uMain's,")
    a("  by its MENU_ number. *)")
    a("unit uReaderMenu;")
    a("")
    a("interface")
    a("")
    a("type")
    a("  { When a row of a menu is shown. }")
    a("  TReaderMenuCond = (")
    for k, (_, pas, doc) in enumerate(CONDS):
        a(f"    {{ {doc[0].upper() + doc[1:]}. }}")
        a(f"    {pas}" + ("," if k < len(CONDS) - 1 else ");"))
    a("  { The conditions of a row: all of them must hold. }")
    a("  TReaderMenuConds = set of TReaderMenuCond;")
    a("  { A row of a menu. }")
    a("  TReaderMenuRow = record")
    a("    { The row: a MENU_ number. }")
    a("    Id: Integer;")
    a("    { When it is shown. }")
    a("    Conds: TReaderMenuConds;")
    a("  end;")
    a("  { A row of a submenu. }")
    a("  TReaderSubRow = record")
    a("    { The row that opens the submenu: a MENU_ number. }")
    a("    Parent: Integer;")
    a("    { The row: a MENU_ number. }")
    a("    Id: Integer;")
    a("    { When it is shown. }")
    a("    Conds: TReaderMenuConds;")
    a("  end;")
    a("")
    a("const")
    a("  { The tables' revision (tools/gen_reader_menu.py's MENU_REVISION). }")
    a(f"  READER_MENU_REVISION = {MENU_REVISION};")
    for n, (name, words, book, doc) in enumerate(ITEMS):
        note = " A book's row: never in the library with no book selected." if book else ""
        a(f"  {{ \"{words}\": {doc}{note} }}")
        a(f"  MENU_{name} = {n};")
    a("  { The last MENU_ number. }")
    a(f"  MENU_LAST = {len(ITEMS) - 1};")
    a("  { The rows' words, by MENU_ number. }")
    a("  READER_MENU_TEXTS: array[0..MENU_LAST] of string = (")
    for n, (name, words, _, _) in enumerate(ITEMS):
        a(f"    {pas_string(words)}" + ("," if n < len(ITEMS) - 1 else ");"))
    pas_of = {c[0]: c[1] for c in CONDS}
    for menu, rows in MENUS.items():
        a(f"  {{ {MENU_DOCS[menu]} }}")
        a(f"  READER_MENU_{menu.upper()}: array[0..{len(rows) - 1}] of TReaderMenuRow = (")
        for n, (name, cs) in enumerate(rows):
            conds = ", ".join(pas_of[c] for c in cs)
            a(f"    (Id: MENU_{name}; Conds: [{conds}])" + ("," if n < len(rows) - 1 else ");"))
    flat = [(parent, name, cs) for parent, rows in SUBMENUS.items() for name, cs in rows]
    a("  { The submenus' rows in the order shown: a row that is a Parent here opens its list (the last: MENU_BACK). }")
    a(f"  READER_MENU_SUB: array[0..{len(flat) - 1}] of TReaderSubRow = (")
    for n, (parent, name, cs) in enumerate(flat):
        conds = ", ".join(pas_of[c] for c in cs)
        a(f"    (Parent: MENU_{parent}; Id: MENU_{name}; Conds: [{conds}])" + ("," if n < len(flat) - 1 else ");"))
    a("")
    a("implementation")
    a("")
    a("end.")
    text = "\n".join(L) + "\n"
    # a closing brace inside a brace comment ends it (the standing rule)
    for line in text.split("\n"):
        s = line.strip()
        if s.startswith("{"):
            assert s.count("}") == 1 and s.endswith("}"), "a '}' inside a comment: " + line
    text.encode("ascii")
    return text


def note_text(warnings):
    cond_doc = {c[0]: c[2] for c in CONDS}
    words = {i[0]: i[1] for i in ITEMS}
    L = []
    a = L.append
    a("# The reader's menus")
    a("")
    a("GENERATED by `tools/gen_reader_menu.py` (menu revision "
      f"{MENU_REVISION}) - do not edit: change the tables in that script and run it.")
    a("`notes/ui-design.md` section 6 says what is decided about the menus;")
    a("this file is what the Delphi reader is built with. `reader-menu.json`")
    a("is the same for the other readers.")
    a("")
    a("A menu is opened in one of three states: 1 - the library, no book")
    a("selected; 2 - the library, a book selected; 3 - in a book. State 1 is")
    a("state 2 without the book's rows.")
    a("")
    a("## Which row is where")
    a("")
    a("| Row | 1: library | 2: library, a book selected | 3: in a book | A book's row |")
    a("|---|---|---|---|---|")
    lib = {r[0]: r[1] for r in MENUS["library"]}
    page = {r[0]: r[1] for r in MENUS["page"]}

    def cell(cs, state1):
        if cs is None or (state1 and "book" in cs):
            return ""
        extra = [c for c in cs if c != "book"]
        return "yes" + (" (" + ", ".join(extra) + ")" if extra else "")

    def where(name, menu, state1):
        # in the menu's own list, else in a submenu of it ("in Settings")
        direct = cell(menu.get(name), state1)
        if direct:
            return direct
        for parent, rows in SUBMENUS.items():
            # the submenu's way from the menu: "Settings" or "Settings > Look and Feel"
            if parent in menu:
                path = words[parent]
            elif parent in HOLDER and HOLDER[parent] in menu:
                path = words[HOLDER[parent]] + " > " + words[parent]
            else:
                continue
            for sub, cs in rows:
                if sub == name and not (menu is page and "library" in cs):
                    extra = [c for c in cs if c != "library"]
                    return "in " + path + (" (" + ", ".join(extra) + ")" if extra else "")
        return ""

    for name, w, book, _ in ITEMS:
        a(f"| {w} | {where(name, lib, True)} | {where(name, lib, False)} | {where(name, page, False)} | "
          f"{'yes' if book else ''} |")
    a("")
    a("The conditions: " + "; ".join(f"**{c}** - {cond_doc[c]}" for c in cond_doc) + ".")
    a("")
    for menu, rows in MENUS.items():
        a(f"## {menu.capitalize()} - in order")
        a("")
        a(MENU_DOCS[menu])
        a("")
        for n, (name, cs) in enumerate(rows, 1):
            a(f"{n}. {words[name]}" + (f" ({', '.join(cs)})" if cs else ""))
        a("")
    for parent, rows in SUBMENUS.items():
        a(f"## Submenu: {words[parent]} - in order")
        a("")
        if parent in HOLDER:
            a(f"Opened by its row in the submenu {words[HOLDER[parent]]}.")
        else:
            a("Opened by its row in: " + ", ".join(m for m, top in MENUS.items() if parent in [r[0] for r in top]) + ".")
        a("")
        for n, (name, cs) in enumerate(rows, 1):
            a(f"{n}. {words[name]}" + (f" ({', '.join(cs)})" if cs else ""))
        a("")
    a("## What each row is")
    a("")
    for name, w, book, doc in ITEMS:
        a(f"- **{w}** (`MENU_{name}`): {doc}")
    a("")
    if warnings:
        a("## Over the aim")
        a("")
        a(f"A menu should have at most {ROWS_AIM} rows, so that it never scrolls:")
        a("")
        for w in warnings:
            a(f"- {w}")
        a("")
    text = "\n".join(L)
    text.encode("ascii")
    return text


def json_text():
    doc = {
        "revision": MENU_REVISION,
        "states": {"1": "library, no book selected", "2": "library, a book selected", "3": "in a book"},
        "rows": [{"id": name, "text": w, "book": book, "about": doc} for name, w, book, doc in ITEMS],
        "conditions": {c[0]: c[2] for c in CONDS},
        "menus": {menu: [{"row": name, "when": cs} for name, cs in rows] for menu, rows in MENUS.items()},
        "submenus": {parent: [{"row": name, "when": cs} for name, cs in rows] for parent, rows in SUBMENUS.items()},
    }
    return json.dumps(doc, indent=2) + "\n"


def put(path, text, check):
    old = None
    if os.path.isfile(path):
        with open(path, "rb") as f:
            old = f.read().replace(b"\r\n", b"\n").decode("ascii")
    rel = os.path.relpath(path, ROOT)
    if old == text:
        print("unchanged", rel)
        return True
    if check:
        print("NOT AS THE TABLES GIVE IT:", rel)
        return False
    with open(path, "wb") as f:
        f.write(text.encode("ascii"))
    print("wrote", rel)
    return True


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--check", action="store_true", help="write nothing; fail when a file is not as the tables give it")
    args = ap.parse_args()
    warnings = check_tables()
    ok = True
    for path, text in ((UNIT, unit_text()), (NOTE, note_text(warnings)), (JSON, json_text())):
        ok = put(path, text, args.check) and ok
    for w in warnings:
        print("over the aim -", w)
    if not ok:
        sys.exit(1)


if __name__ == "__main__":
    main()
