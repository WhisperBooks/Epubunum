# Broken lines - a book with a line break every few words

Written 2026-12-14 from ReaderWebOS's session (its zips 26 - 27).
NOTHING IS CHANGED HERE YET: this note says what EpubBuilder could do
about books whose paragraphs are broken into short lines.

## What the owner saw

"Ender in Exile" (Orson Scott Card), on the TV, two screenshots (15:39,
15:46): paragraphs broken every few words -

    "Theresa, be
    reasonable," said John Paul. "I want Ender home as much as you do."

    "No you don't," said
    Theresa fiercely. "You don't ache with the need for him every day." Even as she said it
    she knew she was being unfair to him, and she
    covered her eyes and shook her head.

15:39: "This should be fully justified"; 15:46, with the TV reader's
paragraphs justified (its zip 27): "Not justified...". Only the one line
that runs on was stretched to both edges; every other line ends at a
break THE BOOK HOLDS.

## Why every reader shows it so

- The book's paragraphs hold `<br/>`s where its source's lines ended (a
  scan, or a conversion that kept the printed page's lines).
- EpubBuilder keeps them: lib/Epub.Writer.pas wraps each timed word in
  `<span id="eu-wN">` IN the source document and leaves its markup as
  it is.
- Every reader honours a `<br/>`: lib/Epub.Layout.pas TWalker.LineBreak
  (a #10 in the block's text), ReaderWebOS Epub.ts / Page.ts (a "\n", a
  `<br>`) - rightly: poems, songs, letters and addresses need theirs.
- A line ended by a forced break is never justified - Skia (the Delphi
  readers' Justify, fmx/Epub.FMX.View.pas), CSS (the TV reader's, zip
  27), every browser. So justifying cannot mend it.

## What Builder could do - join a prose paragraph's lines

When it writes the book, a `<br/>` inside an ordinary paragraph of a
book whose paragraphs are broken so becomes a space. The reader then
lays the paragraph out whole, and justifies it.

### Telling such a book from one with real line breaks

A book, not a paragraph, is "line-broken" when most of its paragraphs
are - a poem or a letter here and there has breaks, a broken book has
them everywhere. A test to try (on this book and on a book of poems):

- count, over the book's `<p>`s with text, those holding a `<br/>`;
- and over those breaks, how many come in mid-sentence: the text
  before the break does not end in . ! ? : ; or a closing quote after
  one, OR the word after it starts with a lower-case letter
  ("reasonable," said / "she knew");
- line-broken when, say, more than a third of the paragraphs hold breaks
  and most breaks (three quarters) are mid-sentence. The numbers are to
  be set by trying.

### Joining

In a line-broken book:

- a `<br/>` directly in a `<p>` (or in a span in it) becomes one space
  (no space doubled; none before a closing quote or punctuation);
- NOT in what is plainly verse or set out by line: `<pre>`, `<code>`,
  a `<p>` or `<div>` whose class or the book's CSS says poem / verse /
  stanza / line / address / letter / signature, a `<blockquote>` whose
  lines are short and mostly start with a capital, a table cell;
- two `<br/>`s together (a blank line) stay one paragraph break - the
  paragraph split there, or the pair kept.

### Where

- EpubBuilder: a setting "Join broken lines" - Auto (the test above;
  the default), On, Off - in Settings, kept like the others; the log /
  output says when a book was found line-broken and how many breaks were
  joined.
- In the writer (lib/Epub.Writer.pas), where it already walks each
  document wrapping words - the same walk can drop a `<br/>` for a
  space; EpubConsole --overlay gets the same option.
- The words' timing does not change: a break is no word.

## The readers stay as they are

Every reader keeps honouring `<br/>` - only a book Builder made line-
broken changes. A book made before this keeps its breaks until it is
built again.

## To do (one zip)

1. The test (line-broken or not), tried on "Ender in Exile" and on a
   book of poems (Gutenberg has many) - its numbers set.
2. The joining in the writer, its exceptions.
3. EpubBuilder's setting, EpubConsole's option; the output's line.
4. "Ender in Exile" built again: on Android, the desktop and the TV, its
   paragraphs whole and justified.
