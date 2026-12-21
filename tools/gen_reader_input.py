#!/usr/bin/env python3
"""EpubReader's Steam Input files: the action manifest, one default layout
per controller type, and demos/EpubReader/src/uReaderInput.pas, which
carries them all inside the program.

    python3 tools/gen_reader_input.py [--tsteamapi PATH_TO_TSTEAMAPI]

Without --tsteamapi: the TSTEAMAPI environment variable, else a folder
beside this repository named TSteamAPI or steamworks (the repository's
name before 2026-11) - the first that has tools/gen_input_mapping.py.

The VDF writing is TSteamAPI's (tools/gen_input_mapping.py, imported from
the TSteamAPI checkout given): the same writer, the same controller list
and the same rules as its demos. Only the tables below are EpubReader's.

Output:
* demos/EpubReader/steaminput/epubreader_controllers.vdf and
  demos/EpubReader/steaminput/controllers/reader_controller_<type>.vdf -
  to read, and for the Steamworks partner site if the layouts are ever
  published there;
* demos/EpubReader/src/uReaderInput.pas - the same files as Pascal
  constants. EpubReader writes them beside its settings at start-up and
  gives Steam that manifest (SetInputActionManifestFilePath), so nothing
  has to be deployed.

The KEYS: Steam Input binds controllers to actions; a keyboard, a mouse
and a touch screen are not Steam Input devices, and an action manifest has
no place for a key. So that every button AND key mapping still has ONE
definition (owner's standing rule, 2026-11-22), the keys and the pointer
are tabled here beside the actions (MENU_KEYS, MENU_POINTER) and generated
into the same unit: the programs ask it which ACTION a key means and act
on the action as for a pad - no key is named in their own code.

The CONTROLS PAGE (Settings > Controls) is tabled here too (CONTROLS,
KEYBOARD - zip 621): what every control does for the pad, the keyboard
and the mouse, and the drawn keyboard the keyboard page lights - one
table for both pages, generated into the same unit. It changes no
layout: no LAYOUT_REVISION for it.

Never edit the generated files by hand: change the tables here and run
the script again. Raise LAYOUT_REVISION whenever a layout or a key table
changes, and LAYOUT_MAJOR with it when an interaction is added or taken
away (Steam reports both back; the debug log shows which copy Steam
loaded).
"""
import argparse
import importlib.util
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT_DIR = os.path.join(ROOT, "demos", "EpubReader", "steaminput")
UNIT = os.path.join(ROOT, "demos", "EpubReader", "src", "uReaderInput.pas")

MANIFEST_NAME = "epubreader_controllers.vdf"
TITLE = "EpubReader default layout"
DESCRIPTION = "Default bindings of EpubReader: reading, listening and its menu."
SUMMARY = "EpubReader: reading, listening and its menu."
# RAISE BY ONE WHENEVER A LAYOUT'S CONTENT OR A KEY TABLE CHANGES
#   1 - 2026-11-18: first version
#   2 - 2026-11-22: the menu's keys and pointer tabled (MENU_KEYS,
#       MENU_POINTER); the layouts' bindings as in 1
#   3 - 2026-11-22: Menu on F2 and Queue ("Library") on F3, no longer
#       Space and Q (owner: they did not open the builder's menus on the
#       desktop - "Let's change them to F2 + F3 for now")
#   4 - 2026-11-22: H for "Again" (EpubBuilder: show / hide the benchmark
#       results - pad X, which "Again" already was; owner: "Add a "X"
#       button / H key binding that Hides/Shows the results")
#   5 - 2026-11-23: Menu on F5 and Queue ("Library") on F6 (owner: "we
#       should change F2 -> F5 and F3 -> F6 to avoid potential Reader
#       issues" - the reader's F3 is find next)
#   6 - 2026-12-03: the shoulders unbound (owner: "Unbind the shoulder
#       button actions - I'd forgotten them"; the D-pad's Left / Right
#       step by sentence since zip 570). The ACTIONS SentencePrev /
#       SentenceNext stay in the manifest - a player can bind them in
#       Steam, and the reader still acts on them - so no interaction is
#       taken away: LAYOUT_MAJOR as it was
#   7 - 2026-12-03: the right stick unbound (owner: "Also the stick
#       scroll - turn that off. When paused the DPad can do the
#       scrolling"). The analog ACTION Scroll stays in the manifest, as
#       the sentence actions do
LAYOUT_REVISION = 7
# RAISE WHEN AN INTERACTION IS ADDED OR TAKEN AWAY (owner, 2026-11-22: "raise
# the major revision code as well as defining new interactions"); written
# into every layout in place of TSteamAPI's "major_revision" "0"
#   1 - 2026-11-22: the keyboard, the mouse and touch drive the menu
#   2 - 2026-11-22: EpubBuilder's results shown / hidden (Again: X, H)
LAYOUT_MAJOR = 2

# ONE set: the page, the library and the menu read the same actions; the
# program decides what each means where it is
SETS = [
    ("Reader", "#Set_Reader", [
        ("stick", "Scroll", "#Action_Scroll", "joystick_move"),
        ("button", "Up", "#Action_Up", None),
        ("button", "Down", "#Action_Down", None),
        ("button", "Left", "#Action_Left", None),
        ("button", "Right", "#Action_Right", None),
        ("button", "Play", "#Action_Play", None),
        ("button", "Back", "#Action_Back", None),
        ("button", "Again", "#Action_Again", None),
        ("button", "Dark", "#Action_Dark", None),
        ("button", "SentencePrev", "#Action_SentencePrev", None),
        ("button", "SentenceNext", "#Action_SentenceNext", None),
        ("button", "ChapterPrev", "#Action_ChapterPrev", None),
        ("button", "ChapterNext", "#Action_ChapterNext", None),
        ("button", "Menu", "#Action_Menu", None),
        ("button", "Library", "#Action_Library", None),
    ]),
]
LOCALIZATION = {"english": [
    ("Set_Reader", "Reading"),
    ("Action_Scroll", "Scroll the page"),
    ("Action_Up", "Up (menu, library) / scroll up"),
    ("Action_Down", "Down (menu, library) / scroll down"),
    ("Action_Left", "Left / previous page"),
    ("Action_Right", "Right / next page"),
    ("Action_Play", "Play / pause; choose (menu, library)"),
    ("Action_Back", "Back (close the menu or the library)"),
    ("Action_Again", "Say it again (Learn to read)"),
    ("Action_Dark", "Dark mode"),
    ("Action_SentencePrev", "Previous sentence"),
    ("Action_SentenceNext", "Next sentence"),
    ("Action_ChapterPrev", "Previous chapter"),
    ("Action_ChapterNext", "Next chapter"),
    ("Action_Menu", "Menu"),
    ("Action_Library", "Library"),
]}
BINDINGS = {
    "Reader": [
        # (the right stick: unbound since revision 7 - Scroll has no
        # stick of its own now)
        ("dpad", "dpad_north", "Up"),
        ("dpad", "dpad_south", "Down"),
        ("dpad", "dpad_west", "Left"),
        ("dpad", "dpad_east", "Right"),
        # the left stick as a second d-pad (group mode "dpad", MODES)
        ("joystick", "dpad_north", "Up"),
        ("joystick", "dpad_south", "Down"),
        ("joystick", "dpad_west", "Left"),
        ("joystick", "dpad_east", "Right"),
        ("button_diamond", "button_a", "Play"),
        ("button_diamond", "button_b", "Back"),
        ("button_diamond", "button_x", "Again"),
        ("button_diamond", "button_y", "Dark"),
        # (the shoulders: unbound since revision 6 - SentencePrev /
        # SentenceNext have no button of their own now)
        # a full pull ("click") of a trigger as a button
        ("left_trigger", "click", "ChapterPrev"),
        ("right_trigger", "click", "ChapterNext"),
        ("switch", "button_escape", "Menu"),
        ("switch", "button_menu", "Library"),
    ],
}
# the left stick moves in steps, like the d-pad
MODES = {"joystick": "dpad"}
# Actions of the manifest that NO default layout binds (revisions 6 - 7):
# a player may bind them in Steam. TSteamAPI's writer refuses an action
# that is neither bound nor in its profile's "optional" ("... not bound")
UNBOUND = {"Scroll", "SentencePrev", "SentenceNext"}

# THE MENU'S KEYS (the pad's menu of either program): action, kind, value,
# what Controls calls it. kind "vk": a virtual key code (System.UITypes'
# vk...: vkReturn 13, vkEscape 27, vkLeft 37, vkUp 38, vkRight 39, vkDown
# 40); kind "char": a character, upper case (the space bar is " ").
# The first key of an action is the one the menu's foot names.
MENU_KEYS = [
    ("Up", "vk", 38, "Up"),
    ("Up", "char", "W", "W"),
    ("Down", "vk", 40, "Down"),
    ("Down", "char", "S", "S"),
    ("Left", "vk", 37, "Left"),
    ("Left", "char", "A", "A"),
    ("Right", "vk", 39, "Right"),
    ("Right", "char", "D", "D"),
    ("Play", "vk", 13, "Enter"),
    # (zip 602, the owner: "make <Enter> = [A] and <BackSpace> = [B]" -
    # Backspace first: it is the key the menu's foot names. Esc is the
    # reader's "this menu" outside a menu; in one it still goes back.)
    ("Back", "vk", 8, "Backspace"),
    ("Back", "vk", 27, "Esc"),
    ("Menu", "vk", 116, "F5"),
    ("Library", "vk", 117, "F6"),
    # EpubBuilder: show / hide the benchmark results (pad X)
    ("Again", "char", "H", "H"),
]
# THE MENU'S POINTER (mouse and finger): action, what was done - the names
# uPadMenu reports (PADMENU_...) and Controls shows.
MENU_POINTER = [
    ("Play", "left click"),
    ("Play", "tap"),
    ("Back", "right click"),
    ("Up", "wheel up"),
    ("Down", "wheel down"),
]

# THE CONTROLS PAGE (Settings > Controls; zip 621): what every control does,
# ONE row per use, for every way of holding it - the pad's page lists the
# rows with pad actions (their buttons as Steam draws them), the keyboard
# and mouse's page the rows with keys, and lights the row's parts in the
# drawn keyboard (KEYBOARD's ids, the mouse's "mouse-left" / "mouse-right"
# / "mouse-wheel"). Fields: what it does; the pad's actions (0 - 2, of
# SETS); the keys and the mouse as the keyboard page names them ("" = not
# on that page); the parts lit; the pad's names when Steam gives none.
# The page's keys are FormKeyDown's and TEpubView's own (the open rule of
# zip 217): A KEY CHANGED THERE IS CHANGED HERE, in the same delivery.
CONTROLS = [
    ("Play / pause; choose", ["Play"], "Enter", "enter", "A"),
    ("Back: the library; close the menu", ["Back"], "Backspace", "backspace", "B"),
    ("This menu", ["Menu"], "Esc", "esc", "Start"),
    # ("Select library" until zip 827 - the menu's row's words, the owner
    # 2026-12-21: "change the text for "Select library" to "Library"")
    ("Library", ["Library"], "Tab", "tab", "Select"),
    ("Paragraph back / on (the page follows)", ["Up", "Down"], "Up / Down", "up down", "D-pad up / down"),
    ("Sentence back / on", ["Left", "Right"], "Left / Right", "left right", "D-pad left / right"),
    ("Chapter back / on", ["ChapterPrev", "ChapterNext"], "Page Up / Page Down", "pgup pgdn", "LT / RT"),
    ("The start of the book", [], "Home", "home", ""),
    ("Contents (the chapters)", [], "End", "end", ""),
    ("Say it again (Learn to read)", ["Again"], "", "", "X"),
    ("Dark mode", ["Dark"], "", "", "Y"),
    ("Library: choose a cover; open", [], "the arrows; Enter, click", "up down left right enter mouse-left", ""),
    ("In a menu: choose", [], "Enter, left click", "enter mouse-left", ""),
    ("In a menu: back", [], "Backspace, Esc, right click", "backspace esc mouse-right", ""),
    ("In a menu: up / down", [], "Up / Down, wheel", "up down mouse-wheel", ""),
    ("In a menu: change a value", [], "Left / Right", "left right", ""),
    ("Move the page by hand (paused)", [], "wheel", "mouse-wheel", ""),
]

# THE PAD PAGE'S PICTURES (zip 622): the button a binding's source names ->
# the picture of that button pressed (tools/render_pad.py's names:
# <model>-<name>.png in the pads folder). READER_PAD_PICS (action ->
# picture) is made from BINDINGS with these, so the pictures follow the
# default layouts - the dpad's before the left stick's.
PAD_SOURCE_PICS = {
    ("button_diamond", "button_a"): "a",
    ("button_diamond", "button_b"): "b",
    ("button_diamond", "button_x"): "x",
    ("button_diamond", "button_y"): "y",
    ("dpad", "dpad_north"): "up",
    ("dpad", "dpad_south"): "down",
    ("dpad", "dpad_west"): "left",
    ("dpad", "dpad_east"): "right",
    ("left_trigger", "click"): "lt",
    ("right_trigger", "click"): "rt",
    ("switch", "button_escape"): "menu",
    ("switch", "button_menu"): "view",
    ("switch", "left_bumper"): "lb",
    ("switch", "right_bumper"): "rb",
}


def pad_pics():
    """[(action, picture)]: each bound action's first source that has a
    picture, in SETS' order."""
    out = []
    for _, _, acts in SETS:
        for _, name, _, _ in acts:
            for group, source, action in BINDINGS["Reader"]:
                if action == name and (group, source) in PAD_SOURCE_PICS:
                    out.append((name, PAD_SOURCE_PICS[(group, source)]))
                    break
    return out


# THE KEYBOARD PAGE'S PICTURE: a keyboard (a full-size one's main block and
# the keys beside it, in key widths) and a mouse, drawn by the reader -
# id ("" = a key the reader does not use: drawn faint, no name), its name
# on the key, x, y, width, height. The keys CONTROLS lights have ids.
KEYBOARD = []


def _keys(y, x, keys):
    """One row of KEYBOARD from x on: (id, name, width) each."""
    for kid, name, w in keys:
        KEYBOARD.append((kid, name, x, y, w, 1.0))
        x += w


_keys(0.0, 0.0, [("esc", "Esc", 1.0)])
for _x in (2.0, 6.5, 11.0):
    _keys(0.0, _x, [("", "", 1.0)] * 4)
_keys(1.25, 0.0, [("", "", 1.0)] * 13 + [("backspace", "Backspace", 2.0)])
_keys(2.25, 0.0, [("tab", "Tab", 1.5)] + [("", "", 1.0)] * 12 + [("", "", 1.5)])
_keys(3.25, 0.0, [("", "", 1.75)] + [("", "", 1.0)] * 11 + [("enter", "Enter", 2.25)])
_keys(4.25, 0.0, [("", "", 2.25)] + [("", "", 1.0)] * 10 + [("", "", 2.75)])
_keys(5.25, 0.0, [("", "", 1.25)] * 3 + [("", "", 6.25)] + [("", "", 1.25)] * 4)
_keys(1.25, 15.25, [("", "", 1.0), ("home", "Home", 1.0), ("pgup", "PgUp", 1.0)])
_keys(2.25, 15.25, [("", "", 1.0), ("end", "End", 1.0), ("pgdn", "PgDn", 1.0)])
_keys(4.25, 16.25, [("up", "Up", 1.0)])
_keys(5.25, 15.25, [("left", "Left", 1.0), ("down", "Down", 1.0), ("right", "Right", 1.0)])
# the mouse: its body first (drawn under the rest), the buttons, the wheel
KEYBOARD += [
    ("mouse", "", 19.0, 1.25, 2.5, 5.0),
    ("mouse-left", "", 19.0, 1.25, 1.25, 2.0),
    ("mouse-right", "", 20.25, 1.25, 1.25, 2.0),
    ("mouse-wheel", "", 20.0, 1.6, 0.5, 1.0),
]


# folders beside this repository that may hold TSteamAPI
GUESSES = ["TSteamAPI", "steamworks", "tsteamapi"]


def find_tsteamapi(given):
    """The TSteamAPI checkout: given, else $TSTEAMAPI, else a guess."""
    if given:
        tries = [given]
    elif os.environ.get("TSTEAMAPI"):
        tries = [os.environ["TSTEAMAPI"]]
    else:
        tries = [os.path.join(os.path.dirname(ROOT), g) for g in GUESSES]
    for t in tries:
        if os.path.isfile(os.path.join(t, "tools", "gen_input_mapping.py")):
            return os.path.abspath(t)
    sys.exit("TSteamAPI's tools/gen_input_mapping.py not found in: " + ", ".join(os.path.abspath(t) for t in tries)
             + "\nGive the folder with --tsteamapi or the TSTEAMAPI environment variable.")


def load_generator(path):
    gen = os.path.join(path, "tools", "gen_input_mapping.py")
    # no __pycache__ left in the TSteamAPI checkout
    sys.dont_write_bytecode = True
    spec = importlib.util.spec_from_file_location("gen_input_mapping", gen)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def pascal_lines(text):
    """The lines of a VDF file as Pascal string literals (tabs as #9)."""
    out = []
    for line in text.split("\r\n")[:-1]:
        parts = line.split("\t")
        lit = ""
        for i, p in enumerate(parts):
            if i:
                lit += "#9"
            if p:
                lit += "'" + p.replace("'", "''") + "'"
        out.append(lit if lit else "''")
    return out


def unit_text(files):
    """uReaderInput.pas: every file as a constant array of lines."""
    L = []
    L.append("{ @abstract(EpubReader's Steam Input action manifest and its default")
    L.append("  layouts, inside the program.)")
    L.append("")
    L.append("  GENERATED by tools/gen_reader_input.py (with TSteamAPI's")
    L.append("  tools/gen_input_mapping.py) - never edit by hand: change the tables")
    L.append(f"  there and run it again. Layout revision {LAYOUT_MAJOR}.{LAYOUT_REVISION}.")
    L.append("")
    L.append("  ReaderInputWrite writes them into a folder (the manifest at the top,")
    L.append("  the layouts in controllers/), whose manifest is then given to Steam.")
    L.append("")
    L.append("  The menu's keys and pointer are tabled here too (READER_MENU_KEYS,")
    L.append("  READER_MENU_POINTER): Steam Input has no keyboard or mouse device, so")
    L.append("  the one definition of every button and key is the generator's tables.")
    L.append("  A program asks ReaderMenuKeyAction / ReaderMenuPointerAction which")
    L.append("  ACTION of the manifest a key or a click means, and acts on the action")
    L.append("  as it does for a pad. Settings > Controls is READER_CONTROLS and")
    L.append("  READER_KEYBOARD (the drawn keyboard and mouse of the keyboard page). }")
    L.append("unit uReaderInput;")
    L.append("")
    L.append("interface")
    L.append("")
    L.append("type")
    L.append("  { One key of the menu and the action it means. }")
    L.append("  TReaderInputKey = record")
    L.append("    { The action's name in the manifest ('Up'). }")
    L.append("    Action: string;")
    L.append("    { The virtual key (vkUp = 38 ...); 0 when it is a character. }")
    L.append("    Key: Word;")
    L.append("    { The character, upper case; #0 when it is a virtual key. }")
    L.append("    KeyChar: WideChar;")
    L.append("    { What a list of the controls calls it ('Up', 'W', 'Space'). }")
    L.append("    Title: string;")
    L.append("  end;")
    L.append("")
    L.append("  { One use of the mouse or a finger on the menu and the action it means. }")
    L.append("  TReaderInputPointer = record")
    L.append("    { The action's name in the manifest ('Back'). }")
    L.append("    Action: string;")
    L.append("    { What was done, as uPadMenu reports it ('right click'). }")
    L.append("    Gesture: string;")
    L.append("  end;")
    L.append("")
    L.append("  { One row of Settings > Controls (tools/gen_reader_input.py's CONTROLS). }")
    L.append("  TReaderControl = record")
    L.append("    { What it does. }")
    L.append("    Text: string;")
    L.append("    { The pad's action for it ('' = not on the pad's page). }")
    L.append("    PadA: string;")
    L.append("    { A second pad action ('' = none). }")
    L.append("    PadB: string;")
    L.append("    { The keys and the mouse, as the keyboard page names them ('' = not")
    L.append("      on that page). }")
    L.append("    Keys: string;")
    L.append("    { The ids of READER_KEYBOARD lit for it, separated by spaces. }")
    L.append("    Lit: string;")
    L.append("    { The pad's buttons' names when Steam gives none. }")
    L.append("    Fallback: string;")
    L.append("  end;")
    L.append("")
    L.append("  { One action's picture on the pad page. }")
    L.append("  TReaderPadPic = record")
    L.append("    { The action's name in the manifest ('Play'). }")
    L.append("    Action: string;")
    L.append("    { Its button's picture's name ('a'). }")
    L.append("    Pic: string;")
    L.append("  end;")
    L.append("")
    L.append("  { One key or part of the mouse in the keyboard page's picture, in key")
    L.append("    widths from its top left. }")
    L.append("  TReaderKeyCap = record")
    L.append("    { The id READER_CONTROLS' Lit names ('' = a key not used: faint). }")
    L.append("    Id: string;")
    L.append("    { The name written on it ('' = none). }")
    L.append("    Caption: string;")
    L.append("    { Left. }")
    L.append("    X: Single;")
    L.append("    { Top. }")
    L.append("    Y: Single;")
    L.append("    { Width. }")
    L.append("    W: Single;")
    L.append("    { Height. }")
    L.append("    H: Single;")
    L.append("    { Some row lights it (drawn as a key in use). }")
    L.append("    Used: Boolean;")
    L.append("  end;")
    L.append("")
    L.append("const")
    L.append("  { The manifest's file name. }")
    L.append(f"  READER_INPUT_MANIFEST = '{MANIFEST_NAME}';")
    L.append("  { The layouts' revision (Steam reports it back when it loads one). }")
    L.append(f"  READER_INPUT_REVISION = {LAYOUT_REVISION};")
    L.append("  { The layouts' major revision: raised when an interaction is added or")
    L.append("    taken away. }")
    L.append(f"  READER_INPUT_MAJOR = {LAYOUT_MAJOR};")
    L.append("  { The menu's keys; an action's first key is the one a hint names. }")
    L.append(f"  READER_MENU_KEYS: array[0..{len(MENU_KEYS) - 1}] of TReaderInputKey = (")
    for i, (action, kind, value, title) in enumerate(MENU_KEYS):
        if kind == "vk":
            key, ch = str(value), "#0"
        else:
            key, ch = "0", "'" + value + "'"
        L.append(f"    (Action: '{action}'; Key: {key}; KeyChar: {ch}; Title: '{title}')"
                 + ("," if i < len(MENU_KEYS) - 1 else ");"))
    L.append("  { The menu's pointer: the mouse and a finger. }")
    L.append(f"  READER_MENU_POINTER: array[0..{len(MENU_POINTER) - 1}] of TReaderInputPointer = (")
    for i, (action, gesture) in enumerate(MENU_POINTER):
        L.append(f"    (Action: '{action}'; Gesture: '{gesture}')" + ("," if i < len(MENU_POINTER) - 1 else ");"))
    L.append("  { Settings > Controls, one row per use: the pad's page lists the rows")
    L.append("    with PadA, the keyboard and mouse's page the rows with Keys. }")
    L.append(f"  READER_CONTROLS: array[0..{len(CONTROLS) - 1}] of TReaderControl = (")
    for i, (text, pad, keys, lit, fallback) in enumerate(CONTROLS):
        a = pad[0] if len(pad) > 0 else ""
        b = pad[1] if len(pad) > 1 else ""
        L.append(f"    (Text: '{pas(text)}'; PadA: '{a}'; PadB: '{b}'; Keys: '{pas(keys)}'; Lit: '{lit}';")
        L.append(f"      Fallback: '{pas(fallback)}')" + ("," if i < len(CONTROLS) - 1 else ");"))
    pics = pad_pics()
    L.append("  { The pad page's pictures: an action -> the picture of its button")
    L.append("    pressed (<model>-<Pic>.png - tools/render_pad.py), by the default")
    L.append("    layouts' bindings. }")
    L.append(f"  READER_PAD_PICS: array[0..{len(pics) - 1}] of TReaderPadPic = (")
    for i, (action, pic) in enumerate(pics):
        L.append(f"    (Action: '{action}'; Pic: '{pic}')" + ("," if i < len(pics) - 1 else ");"))
    used = {p for row in CONTROLS for p in row[3].split()}
    width = max(x + w for _, _, x, _, w, _ in KEYBOARD)
    height = max(y + h for _, _, _, y, _, h in KEYBOARD)
    L.append("  { The keyboard page's picture: its width, in key widths. }")
    L.append(f"  READER_KEYBOARD_WIDTH = {width:g};")
    L.append("  { ... its height, in key widths. }")
    L.append(f"  READER_KEYBOARD_HEIGHT = {height:g};")
    L.append("  { The keyboard page's picture: the keys and the mouse's parts, in")
    L.append("    the order they are drawn. }")
    L.append(f"  READER_KEYBOARD: array[0..{len(KEYBOARD) - 1}] of TReaderKeyCap = (")
    for i, (kid, name, x, y, w, h) in enumerate(KEYBOARD):
        L.append(f"    (Id: '{kid}'; Caption: '{name}'; X: {x:g}; Y: {y:g}; W: {w:g}; H: {h:g}; "
                 f"Used: {'True' if kid in used else 'False'})" + ("," if i < len(KEYBOARD) - 1 else ");"))
    L.append("")
    L.append("{ The action a key of the menu means.")
    L.append("  @param(AKey  the virtual key of a key event (0 = none))")
    L.append("  @param(AKeyChar  its character (#0 = none))")
    L.append("  @returns(the action's name in the manifest, '' when the key means none) }")
    L.append("function ReaderMenuKeyAction(AKey: Word; AKeyChar: WideChar): string;")
    L.append("")
    L.append("{ The action a use of the mouse or a finger on the menu means.")
    L.append("  @param(AGesture  what was done ('right click', 'wheel up' ...))")
    L.append("  @returns(the action's name in the manifest, '' when it means none) }")
    L.append("function ReaderMenuPointerAction(const AGesture: string): string;")
    L.append("")
    L.append("{ The keys of action AAction, for a list of the controls: 'Up, W'.")
    L.append("  @param(AAction  the action's name in the manifest)")
    L.append("  @param(AWithPointer  the mouse and the finger after them: ', wheel up')")
    L.append("  @returns(the names, '' when the action has no key) }")
    L.append("function ReaderMenuKeyNames(const AAction: string; AWithPointer: Boolean): string;")
    L.append("")
    L.append("{ The first key of action AAction, for a hint: 'Enter'.")
    L.append("  @param(AAction  the action's name in the manifest)")
    L.append("  @returns(its name, '' when the action has no key) }")
    L.append("function ReaderMenuFirstKey(const AAction: string): string;")
    L.append("")
    L.append("{ Writes the manifest and the layouts into AFolder (made if needed);")
    L.append("  a file already as it should be is left alone.")
    L.append("  @param(AFolder  the folder)")
    L.append("  @returns(the manifest's full path) }")
    L.append("function ReaderInputWrite(const AFolder: string): string;")
    L.append("")
    L.append("implementation")
    L.append("")
    L.append("uses")
    L.append("  System.SysUtils, System.IOUtils;")
    L.append("")
    L.append("const")
    for n, (name, text) in enumerate(files):
        lines = pascal_lines(text)
        L.append(f"  {{ {name} }}")
        L.append(f"  FILE{n}: array[0..{len(lines) - 1}] of string = (")
        for i, lit in enumerate(lines):
            L.append("    " + lit + ("," if i < len(lines) - 1 else ");"))
    L.append("")
    L.append("{ AText into AFile (CR LF lines), unless it holds that already. }")
    L.append("procedure Put(const AFile: string; const ALines: array of string);")
    L.append("var")
    L.append("  S: string;")
    L.append("  I: Integer;")
    L.append("begin")
    L.append("  S := '';")
    L.append("  for I := 0 to High(ALines) do")
    L.append("    S := S + ALines[I] + #13#10;")
    L.append("  if TFile.Exists(AFile) and (TFile.ReadAllText(AFile, TEncoding.ASCII) = S) then")
    L.append("    Exit;")
    L.append("  TDirectory.CreateDirectory(ExtractFileDir(AFile));")
    L.append("  TFile.WriteAllText(AFile, S, TEncoding.ASCII);")
    L.append("end;")
    L.append("")
    L.append("function ReaderMenuKeyAction(AKey: Word; AKeyChar: WideChar): string;")
    L.append("var")
    L.append("  I: Integer;")
    L.append("  C: WideChar;")
    L.append("begin")
    L.append("  Result := '';")
    L.append("  C := UpCase(AKeyChar);")
    L.append("  // a letter or the space bar comes as a character on most systems, as")
    L.append("  // the virtual key alone on some")
    L.append("  if (C = #0) and (((AKey >= Ord('A')) and (AKey <= Ord('Z'))) or (AKey = 32)) then")
    L.append("    C := WideChar(AKey);")
    L.append("  for I := 0 to Length(READER_MENU_KEYS) - 1 do")
    L.append("    if ((READER_MENU_KEYS[I].Key <> 0) and (READER_MENU_KEYS[I].Key = AKey)) or")
    L.append("      ((READER_MENU_KEYS[I].KeyChar <> #0) and (READER_MENU_KEYS[I].KeyChar = C)) then")
    L.append("      Exit(READER_MENU_KEYS[I].Action);")
    L.append("end;")
    L.append("")
    L.append("function ReaderMenuPointerAction(const AGesture: string): string;")
    L.append("var")
    L.append("  I: Integer;")
    L.append("begin")
    L.append("  Result := '';")
    L.append("  for I := 0 to Length(READER_MENU_POINTER) - 1 do")
    L.append("    if SameText(READER_MENU_POINTER[I].Gesture, AGesture) then")
    L.append("      Exit(READER_MENU_POINTER[I].Action);")
    L.append("end;")
    L.append("")
    L.append("function ReaderMenuKeyNames(const AAction: string; AWithPointer: Boolean): string;")
    L.append("var")
    L.append("  I: Integer;")
    L.append("begin")
    L.append("  Result := '';")
    L.append("  for I := 0 to Length(READER_MENU_KEYS) - 1 do")
    L.append("    if SameText(READER_MENU_KEYS[I].Action, AAction) then")
    L.append("    begin")
    L.append("      if Result <> '' then")
    L.append("        Result := Result + ', ';")
    L.append("      Result := Result + READER_MENU_KEYS[I].Title;")
    L.append("    end;")
    L.append("  if not AWithPointer then")
    L.append("    Exit;")
    L.append("  for I := 0 to Length(READER_MENU_POINTER) - 1 do")
    L.append("    if SameText(READER_MENU_POINTER[I].Action, AAction) then")
    L.append("    begin")
    L.append("      if Result <> '' then")
    L.append("        Result := Result + ', ';")
    L.append("      Result := Result + READER_MENU_POINTER[I].Gesture;")
    L.append("    end;")
    L.append("end;")
    L.append("")
    L.append("function ReaderMenuFirstKey(const AAction: string): string;")
    L.append("var")
    L.append("  I: Integer;")
    L.append("begin")
    L.append("  Result := '';")
    L.append("  for I := 0 to Length(READER_MENU_KEYS) - 1 do")
    L.append("    if SameText(READER_MENU_KEYS[I].Action, AAction) then")
    L.append("      Exit(READER_MENU_KEYS[I].Title);")
    L.append("end;")
    L.append("")
    L.append("function ReaderInputWrite(const AFolder: string): string;")
    L.append("begin")
    for n, (name, _) in enumerate(files):
        parts = name.split("/")
        path = " + PathDelim + ".join("'" + p + "'" for p in parts)
        L.append(f"  Put(IncludeTrailingPathDelimiter(AFolder) + {path}, FILE{n});")
    L.append(f"  Result := IncludeTrailingPathDelimiter(AFolder) + READER_INPUT_MANIFEST;")
    L.append("end;")
    L.append("")
    L.append("end.")
    return "\r\n".join(L) + "\r\n"


def pas(text):
    """Text as inside a Pascal string literal (quotes doubled)."""
    return text.replace("'", "''")


def put(path, data):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    old = open(path, "rb").read() if os.path.exists(path) else None
    if old != data:
        open(path, "wb").write(data)
        print("wrote", os.path.relpath(path, ROOT))
    else:
        print("unchanged", os.path.relpath(path, ROOT))


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--tsteamapi", help="the TSteamAPI checkout (has tools/gen_input_mapping.py)")
    args = ap.parse_args()
    path = find_tsteamapi(args.tsteamapi)
    print("TSteamAPI:", path)
    g = load_generator(path)
    pr = g.Profile([OUT_DIR], MANIFEST_NAME, "reader_controller_", TITLE, DESCRIPTION, "EpubReader",
                   SETS, LOCALIZATION, BINDINGS, {}, MODES, LAYOUT_REVISION, True, SUMMARY,
                   bound_sources_only=True)
    # the actions left without a button on purpose (UNBOUND): into the
    # writer's own table of them - a DICT, action -> what it needs (the
    # writer reads `pr.optional.get(a)`; zip 573 gave it a set). None: the
    # action needs nothing - it is simply not bound
    optional = dict(getattr(pr, "optional", None) or {})
    for name in sorted(UNBOUND):
        optional.setdefault(name, None)
    if hasattr(pr, "_replace"):
        pr = pr._replace(optional=optional)
    else:
        try:
            pr.optional = optional
        except Exception:
            object.__setattr__(pr, "optional", optional)
    for name in UNBOUND:
        assert not any(b[-1] == name for rows in BINDINGS.values() for b in rows), f"{name}: bound, yet in UNBOUND"
    # every key and every use of the pointer means an action of the manifest
    actions = {a[1] for _, _, acts in SETS for a in acts}
    for row in MENU_KEYS + MENU_POINTER:
        assert row[0] in actions, f"{row}: no action {row[0]} in SETS"
    assert len({(k, v) for _, k, v, _ in MENU_KEYS}) == len(MENU_KEYS), "MENU_KEYS: one key twice"
    assert len({g_ for _, g_ in MENU_POINTER}) == len(MENU_POINTER), "MENU_POINTER: one gesture twice"
    # the Controls page: every row on a page; its actions of the manifest;
    # what it lights drawn in the picture
    ids = {k[0] for k in KEYBOARD if k[0]}
    assert len(ids) == len([k for k in KEYBOARD if k[0]]), "KEYBOARD: one id twice"
    for text, pad, keys, lit, fallback in CONTROLS:
        assert pad or keys, f"CONTROLS {text}: on no page"
        assert len(pad) <= 2, f"CONTROLS {text}: more than two pad actions"
        for a in pad:
            assert a in actions, f"CONTROLS {text}: no action {a} in SETS"
        for p in lit.split():
            assert p in ids, f"CONTROLS {text}: {p} is not in KEYBOARD"
        assert not lit or keys, f"CONTROLS {text}: lights keys the keyboard page does not list"
        assert all(32 <= ord(c) < 127 for c in text + keys + fallback), f"CONTROLS {text}: not ASCII"
    # every pad action the Controls page shows has its button's picture
    pictured = {a for a, _ in pad_pics()}
    for text, pad, _, _, _ in CONTROLS:
        for a in pad:
            assert a in pictured, f"CONTROLS {text}: {a} has no picture (PAD_SOURCE_PICS)"
    files = [(MANIFEST_NAME, g.manifest(pr))]
    for ctype in g.CONTROLLERS:
        text = g.layout(pr, ctype)
        # TSteamAPI's writer has "major_revision" "0": ours is LAYOUT_MAJOR
        old = '"major_revision"\t\t"0"'
        assert text.count(old) == 1, f"{ctype}: major_revision not found once"
        text = text.replace(old, f'"major_revision"\t\t"{LAYOUT_MAJOR}"')
        files.append((g.LAYOUT_DIR + "/" + g.layout_file(pr, ctype), text))
    for name, text in files:
        put(os.path.join(OUT_DIR, *name.split("/")), text.encode("ascii"))
    # the unit with LF line ends like the other sources here
    put(UNIT, unit_text(files).replace("\r\n", "\n").encode("ascii"))


if __name__ == "__main__":
    main()
