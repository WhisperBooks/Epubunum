# PublicRead

Which books of a reading list can be had free both as a recording and as
the text it was read from. A console program (begun in zip 778,
2026-12-13): for every book of the list it asks

1. **LibriVox** for the recordings of the book,
2. the **Internet Archive** for how often each recording was downloaded,
3. **Project Gutenberg** for the text each finished recording was read
   from,
4. **Open Library** for the book's record in an open registry (the work,
   its editions, its ISBNs).

**The aim is matches** (owner 2026-12-13: "The aim here is to find
matches so 0 = invalid for match"). A match is a finished recording
together with the Project Gutenberg text it was read from. A text that no
recording names is not a match and is not looked for. A book with no
match at all is reported: `NO MATCH` under the book and in the last
lines, `"matched": false` and the `unmatched` list in the results.

Only matches are listed (since zip 782), marked, most downloaded first.
A recording that is not a match is invalid and left out - it is only
counted, on the book's "left out" line and in `notFinished` / `noText`.
Among the matches nothing is chosen yet: that is for a person, or a
later version.

It needs none of epubunum's packages - only Delphi's own HTTPS
(`System.Net.HttpClient`) and JSON. The lookups are
`src/uPublicRead.pas`, with no console or window code in it, so a window
can be put on top later.

## The list

`TheLittleRead.json` (and the same as a table, `TheLittleRead.md`): the
58 titles of the BBC's Big Read top 200 that are in the public domain in
the US, the UK or both, with the year each entered (or will enter) the
public domain in the US, UK, EU, Australia, Canada, India and China.
Those years are worked out from each country's general rule and from
publication and death dates given from memory: not checked one by one,
not legal advice.

PublicRead reads only `Title`, `Author`, `Language` (the original
language, a two-letter code) and `Year` of each entry of the file's
`books` array. Any list with those four names works. An entry may also have
a `Style` for EpubBuilder ("Play": its README, Style), which goes into the
queue.

`Plays.json` is such a list: 23 plays read by casts for LibriVox, about 46
hours, to try the Play style on. Its `LibriVox`, `Gutenberg`, `Readers` and
`Length` say which recording was meant; `--popular` takes those.

## Usage

```
PublicRead <list.json> [--winner | --popular] [--download DIR]
           [--parallel N] [--model NAME] [--out FILE] [--cache DIR]
           [--only TEXT] [--delay MS] [--refresh] [--verbose]
```

- `--winner` - hold the popularity contest (below): for each book only
  the winning text and the recordings read from it, the winner first.
- `--popular` - no vote: THE MOST DOWNLOADED MATCH, alone - one
  recording and its text for each book (a set of parts where it is the
  most downloaded way to have the whole work).

- `--out FILE` - the results file; default `PublicRead-results.json`
  beside the list.
- `--cache DIR` - where the sites' answers are kept; default
  `PublicRead-cache` beside the results.
- `--only TEXT` - only the books whose title has TEXT in it (one book to
  try: `--only persuasion`).
- `--delay MS` - milliseconds waited before each request; default 400.
- `--refresh` - ask the sites again, whatever the cache has.
- `--verbose` - a line for every request: its address, the HTTP status,
  the size of the answer.

The exit code is 0 when every book was looked up, 1 for a wrong command
line or a list that cannot be read, 2 when a source could not be asked
for some book (the book's `errors` say which).

The first run of the whole list makes about 250 requests and takes some
five minutes (LibriVox answers slowly, and each request waits first). The
answers are kept, a file per address, so a second run takes seconds and
asks nothing. Both `PublicRead-cache/` and `PublicRead-results.json` are
git-ignored.

## How a book is matched

- **LibriVox** files a title without its article ("Pickwick Papers",
  "Miserables, Volume 1") and its own title search then finds nothing for
  "The Pickwick Papers". So PublicRead asks for all the AUTHOR's projects
  (one request, by the last word of the author's name) and matches the
  titles itself: accents off, lower case, apostrophes out, a leading
  article dropped, version marks and brackets set aside.
- A title is `exact` (the book's own), `extended` (it begins with the
  book's: a subtitle, a volume, an edition - "Frankenstein, or The Modern
  Prometheus", "War and Peace, Book 01: 1805") or `contains` (the book's
  title is inside it - "Man of Property (Forsyte Saga Vol. 1)").
- **The text** of a recording is the Project Gutenberg number in the
  source LibriVox gives for it (`url_text_source`), looked up in
  Gutenberg's catalogue. Each text's `recordings` says how many finished
  recordings were read from it - always 1 or more. Gutenberg's own search
  is not asked (since zip 781): the editions it finds that no recording
  names are not matches.
- **A recording is left out** when LibriVox has not finished it (a
  project still being recorded: no length, nothing to download), when its
  source is not a Project Gutenberg text (another site's scan, or an
  address with no number in it), or when Gutenberg has no such text. The
  book's line "left out: 1 not finished, 1 with no Gutenberg text" counts
  them.
- **The registry** record is the Open Library work whose title fits and
  that has the most editions; `gutenbergConfirmed` says the registry
  itself names one of the Gutenberg texts found.

## The winner (`--winner`)

Owner 2026-12-13: "Many recordings have multiple texts but most
recordings use one specific one. We shall deem that as winning the
popularity contest and report that text and its recordings."

- **The winning text** is the one most of the book's matches were read
  from (its votes: "the text of 12 of the 15 match(es)"). Only it and its
  recordings are listed; the others are counted on the "left out" line.
- **Only a complete recording can stand for a text**: a recording of the
  whole work, or - for a work recorded in parts ("Vol. 1", "Book 02",
  "tome 3", "Tomo IV") - a set that has every part. One reader's own
  complete set comes first ("If the one recording artist does all three
  books then that is the winner"); else the set is the most downloaded
  recording of each part. Such a set's text is its parts' texts together
  (The Forsyte Saga: recordings 1022 + 1140 + 1295, texts 2559 + 2594 +
  2596). How many parts a work has is the highest number any recording
  names.
- **Where it is hard to choose** (two texts with the same votes, or
  several recordings of the winning text): a solo reader, then several
  readers, then a dramatic reading; then the more downloaded.
- The winner's recordings are marked `WINNER`; the other recordings of
  the winning text follow in the same order (solo, readers, dramatic).
- A book whose matches are only parts of no complete set has
  `NO WINNER`.

On the 58 books (2026-12-13): all 52 matched books have a winner - 45 a
solo recording, War and Peace a solo reader's four volumes (over the
17-book collaborative set of the same text), Les Miserables, Anna
Karenina and The Forsyte Saga a set of several readers' parts, three
(Little Women, Lorna Doone, Ulysses) one recording by several readers.
Les Miserables is a tie, 5 votes each: the English volumes (one text)
won over the French tomes (five texts) on downloads.

## The most downloaded match (`--popular`)

Owner 2026-12-13: "for now we're cutting the numbers down so add a
--popular switch and we should be able to get a single text and
recording - the recording may not be the best but we can work that out
later"; "winner may not be popular ... popular should be the most
downloaded match."

No vote here: of the book's complete recordings (as `--winner` knows
them - a recording of the whole work, or a set with every part) the MOST
DOWNLOADED is kept, with the text it names, whoever reads it and
whatever its text or language. A set of parts counts as its least
downloaded part (so many took all of it). Every other match is counted
on the "left out" line; the kept recording is marked `POPULAR`, and its
line says the downloads and how many matches share its text.

On the 58 books (2026-12-13): 49 of the 52 matched books have one
recording and one text; Les Miserables (5 recordings, text 135), War and
Peace (one reader's 4 volumes, text 2600) and The Forsyte Saga (3
recordings, 3 texts) keep a set. It differs from `--winner` for 19
books: 16 the same text read by several readers in place of a solo,
three another text - Heidi (text 1448), The Picture of Dorian Gray (text
4078) and Anna Karenina, whose most downloaded complete recording is the
DUTCH one (text 13214; the English is in eight parts).

## Fetching the files (`--download DIR`)

Owner 2026-12-13: "a --download <Pathspec> option which takes the list
of books and downloads the m4b + epub of each winner/popular into that
path ... and additionally creates a queue file for Builder to process
them in the same directory. This should give us a library of candidate
recordings to make a good public library out of (subject to vetting +
laws)."

Given with `--winner` or `--popular` (alone it is refused), for each
book's chosen match, ALL IN THE ONE FOLDER (owner 18:30: "as the queue
and files will all be in the same folder don't include the path
anywhere. This will make transferring everything to the Mac easy for
processing"):

- `<title> (Gutenberg N).epub` - the text's EPUB 3 with images, from
  Project Gutenberg (`ebooks/N.epub3.images`); what comes is checked to
  begin as a ZIP does;
- `<the archive's name>.m4b` - the recording's .m4b files from its
  Internet Archive item (`archive.org/metadata/<id>` lists them with
  their sizes; `archive.org/download/<id>/<file>`), in their names' order
  ("Part2" before "Part10"). Where an item has the same audio at two bit
  rates (The Count of Monte Cristo: four files at 32 kb, five at 48 kb)
  only the rate with the most files is taken, the higher when even. A
  name that is not plain (letters, digits, `. - _`, space) is not taken;
- `PublicRead-queue.json` - EpubBuilder's queue file (Load in its job
  queue): one job per text - the EPUB, the .m4b files of the chosen
  recording(s) read from it in order, the output `output/<the book's own
  file name>` (owner 18:38: "the same name but in a subfolder called
  output"; the folder is made), chapters on, no cover or language named, the default device. EVERY FILE IS
  NAMED WITHOUT A WHOLE PATH: EpubBuilder (since zip 789) takes such a
  name from the queue file's own folder, so the folder can be copied to
  another machine as it is. A work whose parts are separate texts gives
  a job each ("The Forsyte Saga (1 of 3)", each text's own name); a work in several recordings of one text (War and Peace) one
  job with all their files.
  Each job uses the transcript kept beside its output when there is one of
  this audio and model (since zip 875), so a folder built before is built
  again in seconds.
- `--model NAME` names the Whisper model in every job, written as given
  (`ggml-large-v3-turbo.bin`). Without it the jobs name none, and
  EpubBuilder (since zip 788) gives them the model chosen in its window.

THE FILES ARE FETCHED SEVERAL AT ONCE, after the last book is looked up
(owner 2026-12-13 19:23: "getting the m4bs is super slow"): `--parallel
N` files at a time, 4 when not given, 1 to 8. Measured that evening:
the archive's servers differ from 0.4 to 18 MB/s by the item, so one
file after another waits behind every slow one; four at once came at 36
MB/s together. One file on a slow server is not made faster by this.
Each file has a line when it is there or has failed, with its place in
the count and its speed ("fetched m4b 207 MB ... (2 of 3, 2.0 MB/s)").

STOPPING AND GOING ON (owner 2026-12-13 19:35: "what about partial
reads - no way to stop it?"): Ctrl+C stops it at any moment. A file is
written as `<name>.part` and renamed when whole; one there already with
the size the archive gives (an EPUB: any size) is KEPT, and a `.part`
shorter than its file is GONE ON WITH - a ranged request for the rest
(HTTP 206), not the file again. So a run broken off, by Ctrl+C or a lost
connection, is simply run again and loses nothing; a connection that
breaks inside a run is tried three times, each from where the last
stopped. Every 20 seconds a line says how far the files coming are
("... 12 of 180 done; coming: X.m4b 45%, Y.m4b 8%"). A job with a file missing is not
queued and is said ("NOT QUEUED"), and the program ends with 2. A file's own line is written when it is done.

The 52 books' popular matches are 100 .m4b files, about 26 GB
(2026-12-13). Whether a recording or a text may be used where the
library is offered is NOT checked here: LibriVox's recordings are
dedicated to the public domain, but a text's (and a translation's)
rights differ by country - see TheLittleRead.md's columns.

## The marks

Every match is kept (owner: "Keep all, just mark them"):

| Mark | Meaning |
|---|---|
| `match` | `exact`, `extended` or `contains` - see above |
| `language`, `originalLanguage` | the language read; whether it is the book's own |
| `translators` | named by LibriVox: a translation |
| `solo`, `readers` | one reader for all of it, or how many |
| `dramatic` | a dramatic reading (a cast) |
| `part`, `partNumber` | the title names a numbered volume, book or part: not the whole work; which one |
| `reader` | LibriVox's number of the one reader of a solo recording |
| `winner` | true for the winner's recording(s), with `--winner` |
| `version` | the "version N" of the title; 1 when none |
| `downloads` | the Internet Archive's count, the recording's whole life; -1 when not known |

The download counts are not the same kind: a recording's is its whole
life at the Internet Archive (an old recording has had longer to gather
it); a text's `downloads30` is Project Gutenberg's count of the last 30
days.

## The results file

`PublicRead-results.json`: `program`, `version`, `made` (UTC), `list`,
`winnersOnly` (run with `--winner` or `--popular`), `popularOnly` (run
with `--popular`),
`unmatched` (the titles with no match) and `books` - for each book
`title`, `author`, `language`, `year`, `matched`, `notFinished` and
`noText` (the recordings left out, counted), `notWinning` and `winner`
(with `--winner`: `voice` - solo / readers / dramatic, `recordings`,
`texts`, `votes`, `matches`, `downloads` - what `--popular` chose by;
else null) and

- `recordings`: `id` (LibriVox's project), `title`, `url`, the marks
  above, `sections`, `seconds`, `textSource`, `gutenbergId`, `archiveId`;
- `texts`: `id` (Project Gutenberg's number), `title`, `url`, `epub`
  (the EPUB 3 file), `match`, `languages`, `originalLanguage`,
  `translated`, `authors`, `rights`, `issued`, `downloads30`,
  `recordings`;
- `registry` (or null): `source`, `work`, `url`, `title`, `match`,
  `authors`, `firstPublishYear`, `editions`, `isbnCount`, `isbn` (the
  first 10), `gutenbergIds`, `gutenbergConfirmed`, `librivoxCount`;
- `errors`: a line for each source that could not be asked.

## What the 58 books gave (2026-12-13)

- 52 books are matched: 241 matches among 294 recordings, read from 80
  texts. All 58 have a registry record.
- NO MATCH for 6. Not at LibriVox at all: Sunset Song, Gone with the
  Wind, The Little Prince, Animal Farm, Nineteen Eighty-Four - not in the
  public domain in the US, where LibriVox is. Swallows and Amazons has
  one recording, read from a text that is not Project Gutenberg's.
- 53 recordings are left out: 9 not finished, 44 whose source is not a
  Project Gutenberg text (The Woman in White's most downloaded recording
  is one; Persuasion version 7 gives Gutenberg's address with no number).
- Only in parts or under a longer title: Moby-Dick, Les Miserables, War
  and Peace, Lorna Doone, The Forsyte Saga.

## Known limits

- **The registry is weak evidence.** Open Library is edited by anyone:
  its first year of publication is wrong for 25 of the 58 (Persuasion
  1789, The Pickwick Papers 1800), and the work with the most editions is
  not always the right one (The Count of Monte Cristo, whose main record
  has a French title). These books are older than ISBNs: every ISBN
  listed is a modern edition's, none is "the" ISBN of the book.
- A translated title is not found by the original's ("Le Comte de
  Monte-Cristo" for The Count of Monte Cristo) unless it begins the same.
- Authors are matched by the last word of the name only (all three
  Brontes are asked for; the title then sorts them).
- A LibriVox collection that only contains the book is not found.
- Project Gutenberg asks programs not to crawl its site. PublicRead asks
  it one search feed per book and one small catalogue record per text,
  waits before each, and keeps every answer; for a much longer list the
  right way is Gutenberg's offline catalogue (its weekly feeds), not more
  requests.
- On a Windows console accented letters may print wrongly; the results
  file is UTF-8 and right.
