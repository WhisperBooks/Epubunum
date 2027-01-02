# Collections - a library in folders

Written in zip 876 (2027-01-02). NOTHING BUILT: notes only, as the owner asked
(12:54: "Yes, just notes for now").

## The owner, 2027-01-02 12:52

"When they're right kidbooks and plays could go to Public library. This would
mean altering Public into categories or sub-folders. This would also mean
reader had to show Collections Books, Play, Children (eventually more maybe) -
i.e. the capability for any library to act as a folder structure"

## A collection is a folder of a book's path

No new field. `path` in library.json and in /books may hold folders:

    a-christmas-carol.epub           -> Books
    plays/the-proposal.epub          -> Plays
    children/the-slant-book.epub     -> Children

What is there already (read in the code, 2027-01-02):

- BookManager's /books walks sub-folders (LINK_BOOKS_DEPTH, 32 levels) and its
  `path` has them; `folder` is sent too.
- Public's Worker (web/public-slice, bookKey) takes a path with folders, for a
  book and for /slice. No change, no new deployment.

What is missing: `tools/r2_upload.py` writes every key at the top; every reader
shows one flat list.

Public's books of 2026-12 STAY WHERE THEY ARE, at the top, and "no folder" is
shown as Books: the Delphi readers keep a reading place, and every reader a
downloaded copy, by the book's name or address. Moved, they would be new books.

## In a reader (proposed; the owner has answered only the setting)

- A library with folders, and "Show folders" on, opens on a tile for each: some
  of its covers, its name, how many books. Chosen, it is a shelf as now; Back
  returns to the tiles. Books at the top are the tile Books.
- A library without folders is as it is today.
- Recent and Find go through every folder.
- Folders in folders the same way: children/picture-books.
- SHOW FOLDERS, a library's setting - DECIDED 12:54: ON for Public, OFF for
  private libraries at first (many have a folder for each author).
- A tile's name: the folder's, its first letter a capital, "-" as a space.
  Whether library.json gives names, an order or a picture of its own ("folders":
  [...], left out by older readers): open.

## Before books go up

- OLDER READERS are expected to show such books in their flat list, since a
  path is only a name to them. NOT TESTED: one book in a folder first, looked
  at on each reader (opened, streamed, its cover, its copy kept).
- PICTURE BOOKS: the illustrator's dates count as the author's do (Shepard's
  Winnie-the-Pooh pictures: protected to the end of 2046). Each of the
  kidbooks is to be looked at.
- PLAYS: the translator's dates too.

## The order proposed

1. `tools/r2_upload.py --collection NAME`.
2. EpubReader: the tiles and the setting.
3. The other readers, one repository at a time.
4. The plays and the kidbooks, when they are right.
