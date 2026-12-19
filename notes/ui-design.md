# The readers' UI: what is decided, and why

THE READERS' NOTE ONLY (the owner 2026-12-05 11:31: "This is only for
Reader though, Creator will have it's own design later"): Creator
(EpubBuilder) gets a design note of its own when its design is begun -
its UI is not written here. BookManager's own window (section 9) is here
by the owner's word of 2026-12-04 ("All UI changes belong in
notes/ui-design.md") - a reader's other end.

For whoever writes or changes a reader: the Delphi reader here (Windows,
macOS, Linux, Steam Big Picture and the Steam Deck, Android, iOS),
WhisperBooks/ReaderTVOS (Apple TV, Swift) and WhisperBooks/ReaderVega
(Fire TV on Vega OS, React Native). The aim (the owner, 2026-12-03): every
reader has the same UI and the same functions. The Apple TV's and Vega's
layouts are the closest to what is wanted - a starting point, not the
specification: rows may be grouped, changed, added or removed as the
work goes on.

ReaderTVOS AND READERVEGA TAKE ON AS MUCH OF THIS NOTE AS IS PRACTICABLE
(the owner 2026-12-05 11:39: "TVOS + Vega are coming soon and they will
take on as much of the main ui-design as practicable"): section 7's
OWED rows are their list; what cannot apply to a reader that keeps no
files or has no touch screen is said there. Their code-only pairing is
written for link 2 (`Link-protocol.md` 12), once.

How the data moves is in `Link-protocol.md`; this note says what a reader
shows, where it gets it and what it must check first. Keep it in step: a
change to a rule changes its part in the same delivery.

ITS SIZE (the owner 2026-12-05 10:26: "ui-design.md can grow a little
more if needed but warn urgently if it gets to 128k - it's an important
document"; 2026-12-07 10:49: "At 128k split ui-design into 64k or smaller
blocks"): SPLIT 2026-12-08 (zip 760, at 131 KB) by its sections into the
four parts below, each 64 KB or less; this file only says which part
holds which section, and the marks. A part that would pass 64 KB is split
again (a new part, its row added here). `tools/project_check.py` fails a
part past 64 KB, and this file past 128 KB.

Each rule carries one of:

- **DECIDED** - the owner asked for it or accepted it.
- **BUILT** - in the Delphi reader, with the version it came in. "Seen"
  means the owner ran it; otherwise it has only been written.
- **PROPOSED** - put to the owner, not answered. Do not build from it.
- **OPEN** - nobody has decided.

## The parts

| Part | Sections |
|---|---|
| `notes/ui-design-1.md` | 1. The libraries; 2. What a reader checks before it shows a book; 3. The library screen; 3b. The look is the user's to choose |
| `notes/ui-design-2.md` | 3b2. Themes - a table of them, in Settings; 3a. Opening a book; 3c0. The page's foot; 3c. The page with a pad or a remote; 3d. The control method; 3e. What a reader remembers between runs; 3f. An audiobook's screen; 4. An empty library says why |
| `notes/ui-design-3.md` | 5. Pairing with BookManager; 6. The menus; 6b. Reading modes - Normal, Learning, Bedtime, Recall |
| `notes/ui-design-4.md` | 7. Where each reader stands; 8. Not decided; 9. BookManager's own window (the Delphi program) |
| `notes/ui-audio-only.md` | Audiobooks (.m4b, .m4a, .mp3): everything that is theirs only and not our own books' |
