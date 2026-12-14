# Broken lines - a newline in the source is a space, not a line break

Written 2026-12-14 in ReaderWebOS's session (its zips 26 - 27) as a plan
for EpubBuilder; REWRITTEN in Epubunum's zip 805 once the book was
opened: the book holds no such breaks. THE FIX IS READERWEBOS'S (below).
Nothing in Epubunum changes: its readers already do it right, and
EpubBuilder needs nothing.

## What the owner saw

A retail book (a calibre conversion, read for research only - never
quoted here), on the TV, two screenshots (15:39, 15:46): its paragraphs
broken every few words, lines ending where nothing in the text asks for
it, and once the TV reader justified paragraphs (its zip 27) still "Not
justified..." - only a line that ran on to the edge was stretched.

## What the book really holds

Opened in zip 805 (the EPUB the owner gave, kept out of the repository):

- 4225 paragraphs; only 78 hold a `<br/>` - an e-mail's header lines,
  a chapter heading's number, the title page. NONE in the prose.
- Its source is WRAPPED: the converter wrote each paragraph's text over
  several source lines of about 70 characters, ending each with a plain
  newline character. The shape (made-up words):

      <p class="calibre7">"Wait for me by
      the gate," she said. "I will not be long."</p>

- In HTML that newline is white space like any other: a browser, and
  every reader that follows CSS's `white-space: normal`, joins the lines
  and lays the paragraph out whole. The breaks on the TV fell exactly
  where the source lines end.

## Why Epubunum's readers are right

lib/Epub.Layout.pas TWalker turns a run of white space (SpaceAt: space,
tab, CR, LF, the Unicode spaces) into ONE space in the block's text,
except inside `<pre>` or under `white-space: pre*` (lib/Epub.Css.pas sets
Pre for any value starting "pre": pre, pre-wrap, pre-line). Only
`<br/>` (TWalker.LineBreak) puts a #10 in a block's text. Checked in zip
805 with Free Pascal: the chapter the screenshot came from lays out as
184 blocks with exactly 3 line breaks - its 3 `<br/>`s - and none in its
prose. So Android, the desktop, the Steam Deck and the iPad show the
book's paragraphs whole and justified (the owner to confirm on one).

## The fix - ReaderWebOS (src/Epub.ts, src/Page.ts)

The TV reader keeps the source's newlines in a block's text, and uses
"\n" for a line break (a `<br>`) - so every wrapped source line became a
forced break, and a forced break is never justified (CSS, as Skia).

1. When a text node's text goes into a block, outside `<pre>` and
   outside `white-space: pre / pre-wrap / pre-line / break-spaces`:
   every run of white space - space, tab, CR, LF, and the Unicode
   spaces EpubPlainSpaces lists - becomes ONE space, as TWalker does; a
   space at the start of a block, after a "\n", or after another space
   is dropped; trailing space at a block's end is trimmed.
2. Only a `<br>` makes a "\n" (and a `<pre>`'s own newlines).
3. The words are unchanged (white space already ended a word), so the
   clips and the words' numbers stay as they are - nothing to rebuild.
4. If the page puts block text into the DOM with `white-space: pre-line`
   or `pre-wrap` to show "\n", that stays right once (1) is done: no
   stray newline is left to show.
5. TO SEE on the TV: the same book's paragraphs whole and justified; a
   poem (Gutenberg's Sonnets, 1041) still line by line - its lines are
   real `<br/>`s; a `<pre>` (a letter set out by line) as written.

## What was planned before, and why it is dropped

The first version of this note had EpubBuilder join a paragraph's lines
in a "line-broken" book (most paragraphs holding `<br/>`s, most of them
mid-sentence), with a setting and an EpubConsole option. A book whose
prose really is broken by `<br/>`s may turn up one day; until one does,
there is nothing to join - and a reader that collapses white space
needs no help from the book.
