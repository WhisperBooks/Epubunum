# Styles of books

Begun in zip 875 (2027-01-02). The code: `demos/EpubBuilder/src/uBookStyle.pas`,
each style a row of switches in BOOK_STYLES.

## The owner's words, 2027-01-02

- 11:40: "styles for books. The normal one is what we have now. ... "picture
  book" one as well as one for things like the Dr Who audiobooks from Big
  Finish. Maybe another for "Plays" etc. Each would have its own set of rules.
  Reader would need to know how to apply these as well eventually."
- 12:28, of rules for plays switched on by what a book looks like: "This
  sounds like rule sets need defining or other books may be affected". So a
  style is CHOSEN, never guessed; the builder may only say that a book looks
  like a play.

## The styles

| | Book | Play | Picture book | Audio drama |
|---|---|---|---|---|
| Words not heard between heard ones | lit, sharing the time | lit in speeches only | as Book | not lit |
| Speakers' names | no rule | lit when read | as Book | never lit |
| Stage directions | no rule | lit when read | as Book | never lit |
| Pictures | as now | as now | on the page with their words | as now |
| State | 874's, unchanged | BUILT in 875 | to design, with Creator | a guess: needs a real one |

## Measured (Play; his transcripts, large-v3-turbo; Gutenberg's EPUBs)

| | The Swan Song | The Proposal | Earnest |
|---|---|---|---|
| Names in what was read | 37 | 197 | 879 |
| not read | 31 | 196 | 877 |
| that had taken the same name said beside them | 0 | 4 | 8 |
| Directions | 37 | 70 | 322 |
| not read | 10 | 21 | 90 |
| Timed words matched, as Book | 96.3 % | 92.0 % | 93.0 % |
| as Play | 98.1 % | 98.8 % | 98.8 % |

No word heard was lost in any of them. Names are found in all 23 texts of
Plays.json (five ways of printing them); none of 20 novels looks like a play,
Ulysses (a chapter of it is one) and Moby-Dick among them.

## All of Plays.json (the owner's runs of 874 and 876, 2027-01-02 12:58 and 13:06)

"Guessed" = timed without being heard (interpolated, not heard).

| Play | as Book | as Play | guessed, Book | guessed, Play |
|---|---|---|---|---|
| The Swan Song | 96.5 % | 98.3 % | 92 | 43 |
| Miss Civilization | 93.4 % | 99.2 % | 388 | 46 |
| Trifles | 94.4 % | 98.8 % | 294 | 58 |
| The Proposal | 92.0 % | 98.8 % | 337 | 48 |
| The Importance of Being Earnest | 93.0 % | 98.8 % | 1437 | 226 |
| Candida | 92.8 % | 98.9 % | 1464 | 215 |
| Arms and the Man | 97.2 % | 99.2 % | 640 | 186 |
| Pygmalion | 93.0 % | 98.4 % | 2134 | 455 |
| Androcles and the Lion | 95.1 % | 99.0 % | 692 | 134 |
| A Doll's House | 92.7 % | 98.4 % | 1947 | 411 |
| Ghosts | 92.1 % | 98.7 % | 1700 | 249 |
| Uncle Vanya | 94.3 % | 98.6 % | 942 | 217 |
| The Admirable Crichton | 92.5 % | 98.9 % | 1866 | 247 |
| She Stoops to Conquer | 93.4 % | 98.5 % | 1494 | 324 |
| The School for Scandal | 89.9 % | 96.5 % | 2715 | 873 |
| Twelfth Night | 92.8 % | 98.2 % | 1540 | 359 |
| Much Ado About Nothing | 93.4 % | 98.6 % | 1467 | 301 |
| A Midsummer Night's Dream | 93.7 % | 96.8 % | 1095 | 535 |
| The Comedy of Errors | 93.5 % | 96.4 % | 957 | 512 |
| Doctor Faustus | 94.5 % | 98.4 % | 685 | 192 |
| Tartuffe | 94.5 % | 98.3 % | 964 | 280 |
| The Imaginary Invalid | 93.0 % | 99.0 % | 1227 | 170 |
| Cyrano de Bergerac | 90.2 % | 97.9 % | 3383 | 660 |

- All 23 built again from their saved transcripts in 19 seconds.
- SEEN by him in EpubReader, Earnest: "Stage directions read out loud and highlighted. Part names - skipped - no
  highlight".
- THE SCHOOL FOR SCANDAL was read from another text, or cut: some 1300 words inside the play were not read (247 in one
  place at 1:51:58), 182 differences. Not one for a library as it is.

## Open

- "Lots of preamble introducing the players" (he, 13:14): a cast recording opens with who reads whom, a minute or
  more that is not in the book. Whether a reader offers to start at the play, and shows the cast another way: open.

- The readers: they do nothing with a style yet (TEpubBook.Style gives it), nor with who speaks
  (TEpubBook.Speeches, zip 879: notes/drama-and-lines.md).
- A speaker's name unlit still stands on the page: whether a reader shows who
  speaks some other way.
- Creator: the same switches shown, and changed for one book.
