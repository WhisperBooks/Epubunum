#!/usr/bin/env python3
"""EpubReader's themes: every colour the reader uses, by its role, and how
the lit word and sentence are marked - one row a theme.

    python3 tools/gen_reader_themes.py [--check]

ONE definition (the owner, 2026-12-07 10:33: "a table-driven "Themes"
settings option ... alter the defined default light + dark themes as well
as include more variants and some e-ink options"; notes/ui-design.md 3b2):
the table below. The script writes

* demos/EpubReader/src/uReaderThemes.pas - the table, which uMain applies;
* notes/reader-themes.md - the same as a table, to read;
* notes/reader-themes.json - the same for the readers that are not Delphi
  (ReaderTVOS, ReaderVega), to follow.

Never edit those three by hand: change the table here and run the script
again. Raise THEME_REVISION whenever the table changes. --check writes
nothing and fails when a file is not what the table gives.

"System" is not a row: the reader shows Light or Dark as the device's own
setting says (3b2). User-Defined and a built-in theme's changes are the
user's, kept in the settings file - not here.

Revisions:
   1 - 2026-12-07 (zip 714): the first table - Light and Dark as they were
       in uMain (0.0.713), Sepia, Black, High contrast, E-ink light, E-ink
       dark.
   2 - 2026-12-07 (zip 719): Colour e-ink (the owner 12:14: "Add a Colour
       e-Ink theme what would show the highlights better") - colours strong
       enough to stay colours on Kaleido 3, the word a frame too; checked
       by the Screen preview's Kaleido sums (3 levels or more from the page)
       as well as the 16 greys.
   3 - 2026-12-07 (zip 720): the roles' and the marks' words, the roles by
       number (THEME_ROLE_NAMES / TITLES, ThemeRoleColor, SetThemeRoleColor)
       - the Theme colours page and the user's changes (3b2 part 2).
   4 - 2026-12-07 (zip 721): Colour e-ink dark (the owner 12:20: "Do a dark
       colour e-ink theme as well") - an amber word with a white frame, a
       blue sentence, on black; white text 9 - 10 Kaleido levels from every
       fill.
   5 - 2026-12-11 (zip 768): "eInk", a column (the owner 10:49, the Boox:
       "menus would be better with a border") - True for the four e-ink
       rows: the menus framed in the text's colour, no fade.
"""
import json
import os
import sys

THEME_REVISION = 5

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PAS = os.path.join(ROOT, "demos", "EpubReader", "src", "uReaderThemes.pas")
MD = os.path.join(ROOT, "notes", "reader-themes.md")
JSON = os.path.join(ROOT, "notes", "reader-themes.json")

# The roles: (name, its words in the Theme colours page, what it is). Each is an RRGGBB colour in a theme,
# opaque.
ROLES = [
    ("page", "Page", "The page and the library behind the covers."),
    ("text", "Text", "The book's text, the library's words, the menus' words."),
    ("wordLit", "Word read", "Behind the word being read."),
    ("wordLitLearning", "Word read, Learning", "Behind the word being read in Learning (Learn to read)."),
    ("sentenceLit", "Sentence read", "Behind the phrase or sentence being read, under the word."),
    ("note", "Notes", "Behind footnotes, endnotes and asides."),
    ("link", "Links", "Links in the text."),
    ("panel", "Panel (dark themes)", "A dark theme's window behind a desktop's tool bar and contents (a light theme keeps the system's)."),
    ("panelText", "Panel text (dark themes)", "A dark theme's words on that panel (the status line, the speed, the contents)."),
    ("menu", "Menu", "The menu's and the boxes' background."),
    ("menuChosen", "Menu's chosen row", "The menu's chosen row."),
    ("accent", "Bars and box links", "A box's bar and links (the progress boxes)."),
    ("learnBar", "Learning band", "The band behind the tool bar in Learning."),
    ("coverFrame", "Chosen cover's frame", "The frame round the chosen cover in the library."),
]

# (No role is named as a Pascal type: "word" would be a field Word.)
# How the lit word and the sentence are marked (e-ink wants marks, not
# tints - 3b2). The box and the line are drawn in the text's colour.
WORD_MARKS = [("fill", "ewmFill", "its colour behind it", "Colour"),
              ("box", "ewmBox", "a frame round it", "Frame"),
              ("fillBox", "ewmFillBox", "its colour behind it and a frame round it", "Colour and frame")]
UNIT_MARKS = [("fill", "eumFill", "its colour behind it", "Colour"),
              ("underline", "eumUnderline", "a line under it", "Line under"),
              ("none", "eumNone", "not marked", "None")]

# The themes, in the order the menu steps through them. dark: a dark
# theme (the desktops' panels dark, a pad's glyphs for a dark background,
# and what "System" picks when the device is dark). eInk: made for an e-ink
# screen (the menus framed in the text's colour, no fade - zip 768).
THEMES = [
    {"id": "LIGHT", "name": "Light", "dark": False, "eInk": False,
     "about": "Warm paper (the reader's light look before themes).",
     "page": "FBF7EF", "text": "222222", "wordLit": "FFE08A", "wordLitLearning": "8FDC9E", "sentenceLit": "DCE8F7",
     "note": "EDE6D6", "link": "1A5FB4", "panel": "FBF7EF", "panelText": "222222", "menu": "FBFAF7",
     "menuChosen": "D9E5F6", "accent": "1A5FB4", "learnBar": "BFE8C6", "coverFrame": "FFD400",
     "wordMark": "fill", "sentenceMark": "fill"},
    {"id": "DARK", "name": "Dark", "dark": True, "eInk": False,
     "about": "The reader's dark look before themes; the first start's theme.",
     "page": "1E1E1E", "text": "D8D8D8", "wordLit": "6B5310", "wordLitLearning": "2F6E3C", "sentenceLit": "2A3850",
     "note": "2C2C34", "link": "7AB8FF", "panel": "2B2B2B", "panelText": "E0E0E0", "menu": "23262E",
     "menuChosen": "34405A", "accent": "62A0EA", "learnBar": "1E5A2C", "coverFrame": "FFD400",
     "wordMark": "fill", "sentenceMark": "fill"},
    {"id": "SEPIA", "name": "Sepia", "dark": False, "eInk": False,
     "about": "A warmer, darker paper; brown text.",
     "page": "F4ECD8", "text": "5B4636", "wordLit": "E8C872", "wordLitLearning": "A8D5A0", "sentenceLit": "E9DFC4",
     "note": "E8DCC0", "link": "7A4E1D", "panel": "F4ECD8", "panelText": "5B4636", "menu": "F7F0E0",
     "menuChosen": "E6D6B4", "accent": "7A4E1D", "learnBar": "CFE3C0", "coverFrame": "D9A21B",
     "wordMark": "fill", "sentenceMark": "fill"},
    {"id": "BLACK", "name": "Black", "dark": True, "eInk": False,
     "about": "A true black page (phones' OLED screens), grey-white text.",
     "page": "000000", "text": "C8C8C8", "wordLit": "6B5310", "wordLitLearning": "2F6E3C", "sentenceLit": "1C2638",
     "note": "161616", "link": "7AB8FF", "panel": "000000", "panelText": "D0D0D0", "menu": "101010",
     "menuChosen": "2A3448", "accent": "62A0EA", "learnBar": "1E5A2C", "coverFrame": "FFD400",
     "wordMark": "fill", "sentenceMark": "fill"},
    {"id": "HIGH_CONTRAST", "name": "High contrast", "dark": False, "eInk": False,
     "about": "White page, black text, a strong yellow word.",
     "page": "FFFFFF", "text": "000000", "wordLit": "FFD400", "wordLitLearning": "5CD65C", "sentenceLit": "C8DCFF",
     "note": "E0E0E0", "link": "0000CC", "panel": "FFFFFF", "panelText": "000000", "menu": "FFFFFF",
     "menuChosen": "BFD4FF", "accent": "0000CC", "learnBar": "9EE09E", "coverFrame": "FF8C00",
     "wordMark": "fill", "sentenceMark": "fill"},
    {"id": "EINK_LIGHT", "name": "E-ink light", "dark": False, "eInk": True,
     "about": "For e-ink: white and black, greys at least 2 of 16 apart, the word a grey with a frame, "
              "the sentence underlined.",
     "page": "FFFFFF", "text": "000000", "wordLit": "A0A0A0", "wordLitLearning": "A0A0A0", "sentenceLit": "D0D0D0",
     "note": "D0D0D0", "link": "000000", "panel": "FFFFFF", "panelText": "000000", "menu": "FFFFFF",
     "menuChosen": "C0C0C0", "accent": "000000", "learnBar": "C0C0C0", "coverFrame": "000000",
     "wordMark": "fillBox", "sentenceMark": "underline"},
    {"id": "EINK_DARK", "name": "E-ink dark", "dark": True, "eInk": True,
     "about": "For e-ink: black and white, the word a grey with a frame, the sentence underlined.",
     "page": "000000", "text": "FFFFFF", "wordLit": "606060", "wordLitLearning": "606060", "sentenceLit": "303030",
     "note": "404040", "link": "FFFFFF", "panel": "000000", "panelText": "FFFFFF", "menu": "000000",
     "menuChosen": "505050", "accent": "FFFFFF", "learnBar": "404040", "coverFrame": "FFFFFF",
     "wordMark": "fillBox", "sentenceMark": "underline"},
    {"id": "COLOUR_EINK", "name": "Colour e-ink", "dark": False, "eInk": True,
     "about": "For colour e-ink (Kaleido): strong colours that stay colours there - an amber word with a frame, "
              "a sky-blue sentence; every mark 2 or more of 16 greys from the page on a monochrome screen too.",
     "page": "FFFFFF", "text": "000000", "wordLit": "FFC800", "wordLitLearning": "70E070", "sentenceLit": "9CCFFF",
     "note": "FFD9A0", "link": "0044CC", "panel": "FFFFFF", "panelText": "000000", "menu": "FFFFFF",
     "menuChosen": "9CCFFF", "accent": "0044CC", "learnBar": "A0E0A0", "coverFrame": "FF6A00",
     "wordMark": "fillBox", "sentenceMark": "fill"},
    {"id": "COLOUR_EINK_DARK", "name": "Colour e-ink dark", "dark": True, "eInk": True,
     "about": "For colour e-ink (Kaleido), dark: black page, white text, an amber word with a white frame, "
              "a blue sentence - strong enough to stay colours on black; every mark 2 or more of 16 greys "
              "from the page on a monochrome screen too.",
     "page": "000000", "text": "FFFFFF", "wordLit": "B07800", "wordLitLearning": "2F7A3C", "sentenceLit": "245C96",
     "note": "5A3E1C", "link": "7AB8FF", "panel": "000000", "panelText": "FFFFFF", "menu": "000000",
     "menuChosen": "245C96", "accent": "7AB8FF", "learnBar": "2F7A3C", "coverFrame": "FFB000",
     "wordMark": "fillBox", "sentenceMark": "fill"},
]


def check_table():
    """The rules: every role an RRGGBB, the marks known, the ids and
    names once each. Exits on a fault."""
    roles = [r[0] for r in ROLES]
    ids = [t["id"] for t in THEMES]
    names = [t["name"] for t in THEMES]
    assert len(ids) == len(set(ids)), "THEMES: an id twice"
    assert len(names) == len(set(n.lower() for n in names)), "THEMES: a name twice"
    assert "system" not in [n.lower() for n in names], "THEMES: System is not a row"
    assert "user-defined" not in [n.lower() for n in names], "THEMES: User-Defined is not a row"
    for t in THEMES:
        for r in roles:
            v = t.get(r)
            assert isinstance(v, str) and len(v) == 6 and all(c in "0123456789ABCDEF" for c in v), \
                f"{t['id']}.{r}: not RRGGBB (upper case): {v!r}"
        assert t["wordMark"] in [m[0] for m in WORD_MARKS], f"{t['id']}: word mark {t['wordMark']}"
        assert t["sentenceMark"] in [m[0] for m in UNIT_MARKS], f"{t['id']}: sentence mark {t['sentenceMark']}"
        assert isinstance(t["dark"], bool), f"{t['id']}: dark is not a bool"
        assert isinstance(t["eInk"], bool), f"{t['id']}: eInk is not a bool"
        for k in t:
            assert k in roles + ["id", "name", "dark", "eInk", "about", "wordMark", "sentenceMark"], f"{t['id']}: {k}?"
        assert all(32 <= ord(c) < 127 for c in t["name"] + t["about"]), f"{t['id']}: not ASCII"
    # a light theme's sentence is not its word (they would be one); THE
    # E-INK ROWS: every mark 2 or more of 16 greys from the page
    for t in THEMES:
        if "EINK" in t["id"]:
            page = grey(t["page"])
            for r in ("wordLit", "sentenceLit", "note"):
                assert abs(grey(t[r]) - page) >= 2, f"{t['id']}.{r}: under 2 greys from the page"
        # the colour e-ink row: its marks 3 or more levels from the page as
        # Kaleido shows them (the Screen preview's sums)
        if t["id"].startswith("COLOUR_EINK"):
            page = kaleido(t["page"])
            for r in ("wordLit", "sentenceLit", "note"):
                d = max(abs(a - b) for a, b in zip(kaleido(t[r]), page)) // 17
                assert d >= 3, f"{t['id']}.{r}: {d} Kaleido levels from the page (3 or more)"


def grey(rrggbb):
    """The colour as one of an e-ink screen's 16 greys (Rec. 601)."""
    r, g, b = int(rrggbb[0:2], 16), int(rrggbb[2:4], 16), int(rrggbb[4:6], 16)
    return round((0.299 * r + 0.587 * g + 0.114 * b) / 255 * 15)


def kaleido(rrggbb):
    """The colour as the Screen preview's Colour e-ink shows it (Skia's
    saturation weights at 0.45, white at 0.88, 16 levels a channel -
    Epub.FMX.View's EpubPreviewColor)."""
    r, g, b = int(rrggbb[0:2], 16), int(rrggbb[2:4], 16), int(rrggbb[4:6], 16)
    lum = 0.213 * r + 0.715 * g + 0.072 * b
    out = []
    for c in (r, g, b):
        v = max(0.0, min(255.0, (lum + 0.45 * (c - lum)) * 0.88))
        out.append(round(v * 15 / 255) * 17)
    return out


def pas_str(text):
    """Text as the inside of a Pascal string (a quote doubled)."""
    return text.replace("'", "''")


def pas_field(role):
    """A role's field name in Pascal (its JSON name, capitalised)."""
    return role[0].upper() + role[1:]


def make_pas():
    a = []
    a.append("(* @abstract(EpubReader's themes: every colour the reader uses, by its")
    a.append("  role, and how the lit word and sentence are marked.) GENERATED by")
    a.append("  tools/gen_reader_themes.py - never edit by hand: change the table there")
    a.append(f"  and run it again. Theme revision {THEME_REVISION}.")
    a.append("")
    a.append("  The design: notes/ui-design.md 3b2 (the owner 2026-12-07). System is not")
    a.append("  a row (Light or Dark as the device says); User-Defined and a built-in")
    a.append("  theme's changes are kept in the settings file. *)")
    a.append("unit uReaderThemes;")
    a.append("")
    a.append("interface")
    a.append("")
    a.append("uses")
    a.append("  System.UITypes, Epub.FMX.View;")
    a.append("")
    a.append("type")
    a.append("  { A theme: its name, whether it is dark, its colours by role, its marks. }")
    a.append("  TReaderTheme = record")
    a.append("    { Its name as the menu shows it. }")
    a.append("    Name: string;")
    a.append("    { A dark theme: a desktop's panels dark, a pad's glyphs for a dark")
    a.append("      background; what System picks on a dark device. }")
    a.append("    Dark: Boolean;")
    a.append("    { Made for an e-ink screen: the menus framed in the text's colour, no")
    a.append("      fade (zip 768). }")
    a.append("    EInk: Boolean;")
    for role, _, doc in ROLES:
        a.append(f"    {{ {doc} }}")
        a.append(f"    {pas_field(role)}: TAlphaColor;")
    a.append("    { How the word being read is marked. }")
    a.append("    WordMark: TEpubWordMark;")
    a.append("    { How the phrase or sentence being read is marked. }")
    a.append("    SentenceMark: TEpubUnitMark;")
    a.append("  end;")
    a.append("")
    a.append("const")
    a.append("  { The table's revision (tools/gen_reader_themes.py's THEME_REVISION). }")
    a.append(f"  READER_THEME_REVISION = {THEME_REVISION};")
    for k, t in enumerate(THEMES):
        a.append(f"  {{ \"{t['name']}\": {t['about']} }}")
        a.append(f"  THEME_{t['id']} = {k};")
    a.append("  { The last THEME_ number. }")
    a.append(f"  THEME_LAST = {len(THEMES) - 1};")
    a.append("  { The themes, in the order the menu steps through them. }")
    a.append("  READER_THEMES: array[0..THEME_LAST] of TReaderTheme = (")
    wm = {m[0]: m[1] for m in WORD_MARKS}
    um = {m[0]: m[1] for m in UNIT_MARKS}
    for k, t in enumerate(THEMES):
        a.append(f"    (Name: '{pas_str(t['name'])}'; Dark: {'True' if t['dark'] else 'False'}; "
                 f"EInk: {'True' if t['eInk'] else 'False'};")
        parts = [f"{pas_field(r)}: ${'FF' + t[r]}" for r, _, _ in ROLES]
        line = "     "
        for p in parts:
            if len(line) + len(p) + 2 > 110:
                a.append(line.rstrip())
                line = "     "
            line += p + "; "
        a.append(line.rstrip())
        end = ")" + ("," if k < len(THEMES) - 1 else ");")
        a.append(f"     WordMark: {wm[t['wordMark']]}; SentenceMark: {um[t['sentenceMark']]}{end}")
    # the roles by number (zip 720: the Theme colours page, the user's
    # changes kept by name)
    a.append("  { The last role number (ThemeRoleColor). }")
    a.append(f"  THEME_ROLE_LAST = {len(ROLES) - 1};")
    a.append("  { The roles' names - the settings file's (\"themeColours\") and reader-themes.json's. }")
    a.append("  THEME_ROLE_NAMES: array[0..THEME_ROLE_LAST] of string = (")
    a.extend(f"    '{r}'" + ("," if k < len(ROLES) - 1 else ");") for k, (r, _, _) in enumerate(ROLES))
    a.append("  { The roles' words on the Theme colours page. }")
    a.append("  THEME_ROLE_TITLES: array[0..THEME_ROLE_LAST] of string = (")
    a.extend(f"    '{pas_str(ti)}'" + ("," if k < len(ROLES) - 1 else ");") for k, (_, ti, _) in enumerate(ROLES))
    a.append("  { The word's marks' names (the settings file's). }")
    a.append("  WORD_MARK_NAMES: array[TEpubWordMark] of string = (" + ", ".join(f"'{m[0]}'" for m in WORD_MARKS) + ");")
    a.append("  { The word's marks' words. }")
    a.append("  WORD_MARK_TITLES: array[TEpubWordMark] of string = (" + ", ".join(f"'{m[3]}'" for m in WORD_MARKS) + ");")
    a.append("  { The sentence's marks' names (the settings file's). }")
    a.append("  UNIT_MARK_NAMES: array[TEpubUnitMark] of string = (" + ", ".join(f"'{m[0]}'" for m in UNIT_MARKS) + ");")
    a.append("  { The sentence's marks' words. }")
    a.append("  UNIT_MARK_TITLES: array[TEpubUnitMark] of string = (" + ", ".join(f"'{m[3]}'" for m in UNIT_MARKS) + ");")
    a.append("")
    a.append("{ A theme's colour of role ARole (0 .. THEME_ROLE_LAST).")
    a.append("  @param(ATheme  the theme)")
    a.append("  @param(ARole  the role)")
    a.append("  @returns(the colour; the page's for a number out of range) }")
    a.append("function ThemeRoleColor(const ATheme: TReaderTheme; ARole: Integer): TAlphaColor;")
    a.append("")
    a.append("{ Sets a theme's colour of role ARole (out of range: nothing).")
    a.append("  @param(ATheme  the theme)")
    a.append("  @param(ARole  the role)")
    a.append("  @param(AColor  the colour) }")
    a.append("procedure SetThemeRoleColor(var ATheme: TReaderTheme; ARole: Integer; AColor: TAlphaColor);")
    a.append("")
    a.append("implementation")
    a.append("")
    a.append("function ThemeRoleColor(const ATheme: TReaderTheme; ARole: Integer): TAlphaColor;")
    a.append("begin")
    a.append("  case ARole of")
    for k, (r, _, _) in enumerate(ROLES):
        a.append(f"    {k}: Result := ATheme.{pas_field(r)};")
    a.append("  else")
    a.append("    Result := ATheme.Page;")
    a.append("  end;")
    a.append("end;")
    a.append("")
    a.append("procedure SetThemeRoleColor(var ATheme: TReaderTheme; ARole: Integer; AColor: TAlphaColor);")
    a.append("begin")
    a.append("  case ARole of")
    for k, (r, _, _) in enumerate(ROLES):
        a.append(f"    {k}: ATheme.{pas_field(r)} := AColor;")
    a.append("  end;")
    a.append("end;")
    a.append("")
    a.append("end.")
    return "\n".join(a) + "\n"


def make_md():
    a = []
    a.append("# The reader's themes")
    a.append("")
    a.append(f"GENERATED by `tools/gen_reader_themes.py` (theme revision {THEME_REVISION}) - never edit by hand.")
    a.append("The design: `notes/ui-design.md` 3b2. System (Light or Dark as the device says) and")
    a.append("User-Defined are not rows here. Grey: the colour as one of an e-ink screen's 16 greys")
    a.append("(0 black, 15 white).")
    a.append("")
    a.append("| Role | " + " | ".join(t["name"] for t in THEMES) + " |")
    a.append("|---|" + "---|" * len(THEMES))
    a.append("| Dark | " + " | ".join("yes" if t["dark"] else "no" for t in THEMES) + " |")
    a.append("| E-ink | " + " | ".join("yes" if t["eInk"] else "no" for t in THEMES) + " |")
    for role, _, _ in ROLES:
        a.append(f"| {role} | " + " | ".join(f"{t[role]} ({grey(t[role])})" for t in THEMES) + " |")
    a.append("| word mark | " + " | ".join(t["wordMark"] for t in THEMES) + " |")
    a.append("| sentence mark | " + " | ".join(t["sentenceMark"] for t in THEMES) + " |")
    a.append("")
    a.append("## The roles")
    a.append("")
    for role, title, doc in ROLES:
        a.append(f"- `{role}` (\"{title}\") - {doc}")
    a.append("")
    a.append("## The marks")
    a.append("")
    a.append("Word: " + "; ".join(f"`{m[0]}` - {m[2]}" for m in WORD_MARKS) + ". Sentence: " +
             "; ".join(f"`{m[0]}` - {m[2]}" for m in UNIT_MARKS) +
             ". A frame or a line is drawn in the text's colour.")
    a.append("")
    a.append("## The themes")
    a.append("")
    for t in THEMES:
        a.append(f"- **{t['name']}** - {t['about']}")
    return "\n".join(a) + "\n"


def make_json():
    out = {
        "generated": "by tools/gen_reader_themes.py - never edit by hand",
        "revision": THEME_REVISION,
        "roles": {r: {"title": ti, "about": d} for r, ti, d in ROLES},
        "wordMarks": {m[0]: m[2] for m in WORD_MARKS},
        "sentenceMarks": {m[0]: m[2] for m in UNIT_MARKS},
        "notRows": {"System": "Light or Dark as the device's own setting says",
                    "User-Defined": "the user's own, kept in the settings file; starts as Light"},
        "themes": THEMES,
    }
    return json.dumps(out, indent=2) + "\n"


def main():
    check_table()
    check = "--check" in sys.argv[1:]
    bad = False
    for path, text in ((PAS, make_pas()), (MD, make_md()), (JSON, make_json())):
        rel = os.path.relpath(path, ROOT).replace(os.sep, "/")
        old = None
        if os.path.exists(path):
            with open(path, encoding="ascii", newline="") as f:
                old = f.read()
        if old == text:
            print(f"unchanged {rel}")
        elif check:
            print(f"DIFFERS {rel} - run tools/gen_reader_themes.py")
            bad = True
        else:
            with open(path, "w", encoding="ascii", newline="\n") as f:
                f.write(text)
            print(f"wrote {rel}")
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
