# Sentence ends - "I.F." is not one

Written 2026-12-14 from ReaderWebOS's session (its zip 26); DONE in
Epubunum's zip 803 (below: "Done in zip 803"). Every reader splits
sentences by this rule.

## What the owner saw

- 15:03: "There is a small issue with sentence split. The text ...
  throughout his transfer to I.F. to American government .... This does
  a sentence split at I.F. which is a made-up acronym" (on the TV).
- 15:08, the same line in the Android reader: "Same problem".

A sentence's end matters wherever the reader steps or shades by
sentence: the pad's / remote's sentence step, Highlight Sentence, the
unit of a step (UNIT_SENTENCE), and the TV's Keep the screen on (it
pauses at a sentence's end).

## The rule as it was - lib/Epub.Layout.pas EpubEndsSentence

Called from one place: demos/EpubReader/src/uMain.pas
TfrmMain.IsUnitStartOf - `EpubEndsSentence(B.Words[AWord - 1].Text)`
(not for UNIT_PARAGRAPH). It:

1. passes over closing quotes and brackets after the stop ( " ' ) ] } *
   and U+2019, U+201D, U+00BB);
2. ends a sentence at ".", "!" or "?" -
3. but not when the word, lower-cased and an opening quote or bracket
   before it passed over, is one of 14 abbreviations: mr. mrs. ms. dr.
   st. jr. sr. mt. vs. prof. rev. capt. col. gen.
4. nor when it is an initial: one letter and a full stop ("J.").

"I.F." is neither (4 characters), so it ends a sentence. So do "U.S.",
"e.g.", "i.e.", "etc." in mid-sentence.

## The change

ONE MORE CASE: A FULL STOP WITH A LOWER-CASE WORD AFTER IT ENDS NO
SENTENCE. "to I.F. to American" goes on ("to" is lower case); "worked
for I.F. The next day" still ends at "I.F." ("The").

- Only for ".": a "!" or "?" before a lower-case word ("'Help!' he
  cried") keeps ending a sentence, as now - a narrower change.
- The next word's opening quotes and brackets are passed over first
  ("I.F. (to ..." looks at "to").
- "Lower case" = a letter that is not its own upper case (Unicode:
  `LowerCase(C) = C` and `UpperCase(C) <> C`). A digit is not lower case:
  "in 1990. 2 days later" still ends.
- What it leaves: an abbreviation at a real sentence's end before a
  capital ("moved to the U.S.A. Then ...") ends there - right; one
  before a capital mid-sentence ("I.F. Smith") still splits - rare.

IN CODE: EpubEndsSentence takes the next word as well - say
`EpubEndsSentence(const AWord: string; const ANext: string = ''): Boolean`
(an empty ANext: as now) - and IsUnitStartOf passes
`B.Words[AWord].Text` (the word after; same Document - it already
returns True before when the Documents differ).

## ReaderWebOS has it (zip 26)

src/Sentence.ts endsSentence(word, next) is EpubEndsSentence to the
letter (2 - 4 above) plus this case; one rule for its sentence step,
Highlight Sentence and Keep the screen on. Its cases, all right there -
the same answers are wanted here:

| Word | Next | Ends? |
|---|---|---|
| I.F. | to | no |
| I.F. | The | yes |
| alarm. | He | yes |
| alarm. | (curly quote)He | yes |
| Mr. | Dursley | no |
| (curly quote)Mr. | Weasley | no |
| J. | K. | no |
| dog.(curly quote) | Then | yes |
| school?(curly quote) | he | yes |
| now! | she | yes |
| etc. | and | no |
| word | Next | no |
| 1990. | 2 | yes |
| end.) | The | yes |
| U.S.A. | then | no |

Its words are the clip's text AND what follows it up to the next clip:
Creator writes a full stop AFTER the word's tag ("alarm</span>." - 211
of 3731 words in an HP chapter, 12 inside), so a reader that takes the
tag's text alone misses it. Epubunum's B.Words[].Text holds it: the
layout walker ends a word at white space, not at a tag, so
`<span>alarm</span>.` is one word "alarm." (checked in zip 803).

## Done in zip 803

1. EpubEndsSentence(AWord; ANext = ''): the case above (a new private
   StartsLowerCase). Also a curly opening quote before an abbreviation
   is passed over as a straight one was: the table's (curly quote)Mr.
   ended a sentence before.
2. uMain.pas IsUnitStartOf passes B.Words[AWord].Text - the only caller.
3. Tested with Free Pascal in a test program outside the repository:
   the table's 15 cases as above, plus "I.F." before "(to" and before a
   curly-quoted "'twas" (no), "e.g." before "the" (no), no next word
   (yes, as before), "Paris." before "ete" with an e acute (no) and
   before "Emile" with an E acute (yes), "end." before "..." (yes).
4. TO SEE on Android and the desktop: "throughout his transfer to I.F.
   to American government" - one sentence (the sentence step passes it,
   Highlight Sentence shades it whole).

Still splitting: an abbreviation before a capital mid-sentence ("I.F.
Smith") - rare. The other readers (ReaderVega's Sentence.ts, ReaderTVOS)
take the same rule from this note.
