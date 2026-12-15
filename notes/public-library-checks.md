# Checking the public library's books - what went wrong, and the checks offered

Written in EpubUnum zip 806 (2026-12-15) from the session of 2026-12-14:
the 51 books uploaded (zips 796 - 800), the owner's Shield showing War and
Peace starting at Chapter 2, and every build report read after it. The
checks below are OFFERED, NOT BUILT, NOT ANSWERED.

## What was wrong, and what was done

- WAR AND PEACE STARTED AT CHAPTER 2 (the owner 2026-12-14 13:3x: "War &
  Peace starts on Chater 2 :("; "Listening to the m4b Builder screwed up
  as chapter 1 is read"). THE RECORDING READS BOOK 1 CHAPTER 1 TWICE -
  parts 1 and 29, both 871 s and 2079 words. Its token trigrams were then
  heard twice, so none was unique, so the chapter had no anchors; the gap
  before the first anchor was about 3100 x 2200 cells, over the aligner's
  4 M limit, so nothing in it was timed. FIXED IN TWHISPER-35
  (lib/Whisper.Align.pas: a trigram heard up to three times is a
  candidate, and the longest-increasing-subsequence step takes at most
  one per book trigram - its CLAUDE.md section has the tests). War and
  Peace and Pride and Prejudice were aligned again from their saved
  transcripts (a queue into E:\Gut\output-fixed, useSavedTranscript, the
  transcript copied beside the output) and uploaded under the same
  names; the owner cleared the Shield's cache. Now: War and Peace 943
  book words and 45 heard before the first match (were 2971 / 2111), the
  spare copy of Chapter 1 shown as 1940 words heard and not in the text.
- PRIDE AND PREJUDICE: passages heard twice (2247, 2409, 1637 words, now
  clean blocks) and Chapter 60 recorded twice (Annie Coleman's reading).
  Plays right since TWhisper-35.
- BLEAK HOUSE: A CHAPTER IS NOT IN THE RECORDING ("The Smallweed Family",
  6897 words of text not heard). NEEDS ANOTHER RECORDING - waiting for
  the owner's run of PublicRead WITHOUT --popular (every candidate, not
  the winners only):
      C:\src\epubunum\demos\PublicRead\Win64\Debug\PublicRead.exe C:\src\epubunum\notes\TheLittleRead.json --out C:\video\PublicRead-all.json
  The results file he sent was the --popular run (winners only), with no
  alternatives in it.
- The other 47 reports: nothing large - contents lists, the letter in Les
  Miserables, small skips.

## The recording's length against LibriVox's (offered)

LibriVox gives each recording's length and sections; set against the
.m4b files downloaded (from the PublicRead results and the queue report):

- MORE THAN 5 MIN APART (10 books): Bleak House -54 min, Vanity Fair
  +44, Pride and Prejudice +39, Great Expectations -20, Tess -20,
  Pickwick +19, Jane Eyre -16, War and Peace +15, Treasure Island -8,
  Three Men in a Boat -7.
- SECTIONS NOT MATCHING: Bleak House 67 / 66, Pride and Prejudice 37 / 61,
  War and Peace 365 / 366, Monte Cristo 128 / 119, Frankenstein 22 / 25.
- BOTH TOGETHER flag exactly the three books with a real fault: Bleak
  House, Pride and Prejudice, War and Peace.

## The checks offered (2026-12-14, none answered)

1. EPUBBUILDER'S VERDICT "check" in the queue report, when one of: more
   than 300 words heard before the first match; any stretch of more than
   1000 words; more than 2000 words not spoken outside the front and back
   matter. On the 51 reports it flags exactly War and Peace, Pride and
   Prejudice, Bleak House and Les Miserables (the letter - benign).
2. PUBLICREAD --reject FILE: titles / recordings refused by hand (Bleak
   House's), so a run with --only picks the next candidate.
3. A LENGTH CHECK BEFORE DOWNLOADING: the recording's length and section
   count against LibriVox's record and the parts' sum, before 26 GB is
   fetched.
4. THE READER: a 60-second skip over untimed audio (a duplicated chapter
   plays through otherwise).

The owner on choosing recordings (14:xx): "PublicRead chose based on
sometimes many recordings so in situations like this we probably have a
way to fix".
