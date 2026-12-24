# Panels and libraries (link 3)

The owner's design, 2026-12-24 (15:20 - 16:02), written here in epubunum's zip
854. The reference for every server and reader; Link-protocol.md holds the
rest of the link.

WHERE IT STANDS

| Program | Delivery | State |
| --- | --- | --- |
| Delphi reader | EpubUnum zip 854, 855 - 858 | SEEN on Windows 2026-12-24: two panels paired, their cards swapped and swapped back while running, no pairing asked, the books following, one book played on from its place on either panel (855). A server lost while playing (856 - 858): to see |
| PicoPanel | its 117 | SEEN on the Presto and the ResTouch 2026-12-24: ids and pairings kept over a restart, the libraries' ids on the cards, the cards swapped while running (the panels' own logs of it lost) |
| bookmanagerd | fpcBookManager 82 | Built and run on Linux |
| bookpanel | - | To do: it takes the Delphi BookManager's place (section 10) |
| Readers for webOS, Vega and tvOS | - | To do |
| Delphi BookManager | - | Not rebuilt: bookpanel replaces it (the owner 16:02, 16:30) |

A CLEAN BREAK: every reader and every server is rebuilt to
this. No link 1 or link 2 call is kept for older programs. A PicoPanel's
pairings are made again; bookmanagerd's hold.

## 1. Why

Until now a PicoPanel's id, nick and pairings were in a file on its SD card
(`/picopanel-link.txt`). Swapping two panels' cards therefore swapped the
panels. In the reader, books are filed under the server's id, so a server and
the books in it were one thing.

They are two things:

- A SERVER is trusted and called. It has an id, a nick and pairings.
- A LIBRARY is a set of books. It has an id and perhaps a name.

A reader pairs with servers, never with libraries. Any reader paired with a
server can read every library that is in it. A library moved to a server the
reader is not paired with cannot be read until the two are paired.

## 2. Words

| Word | Meaning |
| --- | --- |
| Server | A PicoPanel or bookmanagerd (an fpcPanel included) |
| Library | An SD card's books, or a folder's, with a library file in its root |
| Source | One library in one server: the pair (server id, library id) |
| Here / away | A server has the library now / it does not |

A PicoPanel has one library or none. Other servers have any number.

## 3. Where things are kept

| | Server | Library |
| --- | --- | --- |
| Id | PicoPanel: the board's flash. Others: their settings file | The library file |
| Name shown | Nick, else name | Name; blank until its owner gives one |
| Also | Pairings | The books |

No library file holds a server's id, a pairing or a token.

## 4. The library file

`.epubunum-library` in the library's root: the card's root, or the root of the
folder added to the server.

    {"format":1,"id":"3f2a90c4-5d1e-4b7a-9c36-0a1b2c3d4e5f","name":""}

- `id`: a random version 4 UUID, lower case, with hyphens. Made once. It does
  not change when books are added, changed or deleted.
- `name`: up to 32 bytes of UTF-8, whole characters. No control characters,
  quotes or backslashes, as for a nick. Default `""`.
- Fields a program does not know are kept when it writes the file.
- Written whole to `.epubunum-library.new`, then renamed. A `.new` found with
  no library file beside it is a write cut short: it is taken if it is whole.

### Reading it

"Not there" and "could not be read" MUST be told apart. A failed read never
leads to a write.

| Found | PicoPanel | Other servers |
| --- | --- | --- |
| A good file | Library served | Library served |
| Certainly no file | Make one | Make one only in a folder whose library was never known here, and that has a book in it |
| A read error | Try again; no library until it is read | The same |
| A file with no valid id | Not served. Say so, and offer to make a new one | Not served. Say so (the file deleted, the folder taken off and added again: a new one) |
| None, and it cannot be written | Not served: "The card can't be written" | See below |

### Folders on other servers

- The server remembers in its settings which library id each folder has. If a
  folder later has no library file, or another id, its known library is AWAY.
  (A drive that is not mounted can leave an empty folder behind. An id made
  there would be a new, empty library on the wrong disk.)
- A different, good library file found in a known folder is served as the
  library it says it is.
- A folder with no book in it is not a library yet. It becomes one when it has.
- A folder that cannot be written has its id kept in the server's settings.
  That library's id does not travel with the folder.
- Not served, and the server says why: a folder inside another library here,
  and a library whose id this server already serves from another folder.

### Cards and drives plugged into a Pi

- One with a library file in its root is served by itself, and is away when it
  is taken out. Its owner does nothing. Looked for where the system mounts
  them: /media, /run/media, a Mac's /Volumes. (Raspberry Pi OS Lite mounts
  nothing by itself: that has to be set up. Windows: not looked for.)
- One without waits until its owner adds it. No library file is made on it
  before that.
- If its library id is already served there from another place, it is not
  served, and the server says why.

### Copies, formatting, resets

- Copied libraries are not looked for. Two servers with the same library id
  are two sources (section 8), each with its own list, so it does no harm if
  the copies drift apart.
- Formatting a card makes a new library.
- A server's factory reset leaves the library file alone.

## 5. Book paths

Relative to the library's root, so that a library lists the same in every
server:

    Harry Potter/Order of the Phoenix.epub

- `/` between folders on every system. No `/` at the start.
- UTF-8, spelled as the file system gives it.
- A server refuses, with 404, a path that is empty, starts with `/`, or has a
  backslash, a NUL, an empty part, or a part that starts with a dot (`.` and
  `..` with it).
- bookmanagerd's present checks stay, after the root is put before the path:
  inside the root, nothing hidden, no links.

## 6. Announcements and /info

`"link":3` in both. Both gain `changes`:

    {"link":3,"app":"BookManager","name":"PicoPanel-08ea","nick":"Kitchen","id":"<server id>","port":47821,"changes":"5c1e07"}

- `changes`: 1 - 16 letters or digits. It differs whenever the answer to
  /libraries would differ, and after a restart. A reader only compares it with
  the last one from the same server.
- Library ids, names and counts are NOT in announcements or /info: anyone on
  the network can read those. Only paired programs are told (/libraries).
- An announcement proves nothing, as before. `changes` only makes a reader ask
  sooner.
- A server below link 3 is shown as "needs updating" and sent nothing.

## 7. Calls

All are signed as in 12b. The signed target includes the query, so `library` is
covered. The texts "link2 server" and "link2 call" stay, and so do their test
vectors.

| Call | Answer |
| --- | --- |
| GET /libraries | The libraries here now (below) |
| GET /books?library=L | That library's books (below) |
| GET /book?library=L&path=P&offset=N[&length=M] | As now |
| GET /slice?library=L&path=P&offset=N&length=M[&type=T] | As now |

### /libraries

    {"libraries":[{"id":"3f2a...","name":"","revision":"b81f22","books":42,"ready":true}]}

- NO LIBRARY is an empty list: `{"libraries":[]}`. No id is ever made up to
  mean "none".
- With an empty list a server may add `"note"`, one line for a person:
  "no card", "exFAT - not read".
- `revision`: 1 - 32 letters or digits, different whenever that library's
  /books would differ. This must hold for changes made while the card was in a
  PC and the server was off, so it cannot be only a counter in memory. A hash
  of the list (path, size, modified) does it. A reader compares it only within
  one source.
- `ready` false: the server is still reading the library. /books then answers
  503.
- A server that cannot say answers 503, never an empty list.

### /books

    {"library":"3f2a...","revision":"b81f22","books":[{"path","name","size","modified","downloadable","streamable"}]}

`folder` is gone: the path says it. A list is complete, or the call fails.

/books has no "offers". Only the Delphi BookManager ever made any. Should a
server offer files again, they get calls of their own, each file named by a
random id and never by a path (the owner agreed to that at 15:59).

### /slice's signature

It must name the library, since a player's address is signed by its own text:

    proof = HMAC(K, "link3 slice " + S + " " + L + " " + path + " " + offset + " " + length)

Test vector: K = `0123456789abcdef0123456789abcdef`, S =
`00112233445566778899aabbccddeeff`, L = `3f2a90c4-5d1e-4b7a-9c36-0a1b2c3d4e5f`,
path `Harry Potter/Book 1.epub`, offset `4096`, length `1000000`:
`a3760e77e88466e8910a6354e446d290abd9d4469d661a872055e77689d45d25`

### Errors

| Status | "error" | The reader then |
| --- | --- | --- |
| 400 | no library given | Is at fault |
| 404 | no such book | Asks for the list again |
| 409 | library not here | Asks /libraries; uses another source if there is one |
| 503 | not ready | Asks again later; changes nothing |

- The library is checked on EVERY call. A swapped card must never answer for
  the one before it.
- A card taken out while a book is being sent: the connection is closed at
  once. Nothing from the new card may follow on it.

## 8. What a reader does

### Asking

1. When a server is proved (12a), ask /libraries.
2. Ask again at once when `changes` differs, and every 20 s in any case.
3. Ask /books only for a library that is new in that server, or whose
   `revision` differs.

### Remembering

- A book's address names its source: `bookmanager://<library id>@<server
  id>/<path>`. The library's id comes first, so that a library that has moved is
  the same address but for its server.
- Each source has its own list of books. Its "books folder" is the address with
  no path.
- A whole copy kept in the cache belongs to the library, not the source: it is
  good wherever the card is, while the book's size is the same.
- None of this depends on how a reader keeps its library. The Delphi reader's is
  JSON today and will be SQLite (the owner 16:01): there a place is a source,
  with the library's id and the server's in columns of their own.

| What happens | What the reader does |
| --- | --- |
| Server P goes offline | P's sources are away. Nothing is taken off |
| P says it does not have L | Source (P, L) is dropped if L has another source that can be read, and its books become that one's, their places kept. If it was the last, its list is kept and L is away |
| L appears in Q | Source (Q, L) is made. A last source kept as away is dropped once Q's list is complete |
| A book is missing from a source's new complete list | That copy goes. The book goes only when no source has it |
| 409, 503, a timeout | Nothing is taken off |

P offline and L now in Q: (P, L) stays away until P is heard again and says it
does not have L.

### Two sources

The same books in two servers are two libraries to the reader, whether or not
the ids are the same:

- Each is shown on its own row.
- A book in both is one book with two copies, matched by BookKey as now.
- It is read from the source used last, while that is there. If that goes, from
  the other.
- Cached blocks belong to one source and are not mixed with another's.
- NEVER CHANGED WHILE IT PLAYS (the owner 17:27: a server taken away in the
  middle "it'd your fault if something goes wrong"). The sound stops, its place
  is kept and the reader says that the server has gone; Play then opens the book
  from another copy that can be read, at its place. A connection closed early is
  not the end of the file. The Delphi reader: zips 856 - 858 (a box: Carry on, Close).

### Words shown

| Library | Its row |
| --- | --- |
| Named, here | Kids' Books - in Kitchen |
| Blank name, here | Kitchen |
| Blank name, one of several there | Kitchen - 3f2a |
| Named, away | Kids' Books - last in Kitchen |
| Blank name, away | Library last in Kitchen |

## 9. PicoPanel

1. The id, nick and pairings go into two flash sectors of their own, written in
   turn with a checksum, as store.c does. Not into store.c's own record: that is
   nearly full, and older firmware erases the whole sector when it saves.
2. A new random id at the first start. NOT the chip's own id, so that a factory
   reset makes a new panel.
3. Written when a pairing or the nick changes, never for "last seen". The
   screen goes dark for the write.
4. A card's `/picopanel-link.txt` is written over and deleted when seen. It is
   not read. It holds tokens in plain text.
5. The link starts with no card in, and answers `{"libraries":[]}`.
6. A factory reset clears the new sectors too, and no longer needs a card.
7. link_card_changed no longer touches the id, the pairings or the sessions.
8. The card's format stays FAT32.
9. A library is named by `/library/TEXT` on port 8000, as the nick by `/nick/TEXT`.
   `/library-new` gives a card whose library file is damaged a new id.

## 10. bookpanel in the Delphi BookManager's place

The owner 2026-12-24 16:30: "Delphi BookManager will be replaced by bookPanel
which can talk to bookManagerD".

- bookpanel manages bookmanagerd by its admin calls. /admin/status has
  "libraries" (path, id, name, whether here, why not, books), and
  `POST /admin/library` names one (fpcBookManager 82). bookpanel shows none of
  it yet.
- READ FROM THAT, not said by him: EpubBuilder needs no libraries of its own.
  Its output folder is added to bookmanagerd, which serves it as any other.
  Its link server had one caller, the Delphi BookManager, and stays as it is
  until that goes.

## 11. Tried before it is done

| Test | Expected |
| --- | --- |
| Swap two panels' cards, running | Ids, nicks and pairings stay. Libraries change places. No pairing asked |
| The same, powered off | The same |
| Swap while a book is being read | Reading goes on through the other panel, or stops with a message. Never another book's bytes |
| Both cards have a different book at the same path | Each opens as itself |
| Card out | "No library". Books faint, none taken off |
| Blank card in | A new library. The panel's pairings stay |
| Card's library file fails to read once | Not written over |
| Books added and deleted in a PC | Same library id, new revision, list right |
| Card moved from a PicoPanel to a Pi | The same library, the same paths, places kept |
| A Pi's drive not mounted at the start | Library away. No new id made |
| The same card content in both panels, one switched off | Read from the other |
| A card with a library file put into a Pi | Served by itself |
| A card without one put into a Pi | Not served, nothing written to it |
| Factory reset | A new panel id. The library id as it was |

## 12. Closed

Who names a library, and who takes EpubBuilder's books: both answered by
section 10 (the owner 16:30).

Not in link 3: uploading into a library. bookmanagerd refuses /upload already
and goes on doing so. Books sent to a phone's own link panel stay as they are.
