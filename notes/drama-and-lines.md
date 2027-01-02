# Plays recorded by drama groups, and learning lines - an idea, parked

Written in EpubUnum zip 806 (2026-12-15) from the session of 2026-12-14.
THE OWNER'S IDEA; NOTHING DECIDED FOR CREATOR OR THE READERS. What was
built for it is in TWhisper (35 - 38, desktop only).

## The idea (the owner, 2026-12-14 afternoon)

- "Acting Schools and similar companies as well as local drama groups
  could record a production that could then be transcribed."
- "I'd start by trying to get a local group to do a recording of a
  right-free play as an experiment ... There would be the oppetrunity
  then to allow any group of remote peaople to make their own version
  and if they were missing a few players those could be filled in by the
  original recordings. One thing this would allow is, for example, a
  dozen people in Australia who are hundreds of miles apart to
  collaberate on their own version of a play (they don't even have to
  know each other)."
- "The line learning angle is also great. There could be some inpetus to
  joing here by making the library free/low cost to any group who had
  made a recording to share. Then when someone else wanted it they could
  download it, chose the part they wanted to learn then play the other
  parts leaving them to fill in their own bit. This could be done with or
  witout recording."
- "Whisper with one of the small models would even work on a phone" -
  answered: yes for checking a line (tiny / base); an optional download,
  as THE READER NEEDS NO TWHISPER. Then: "The short clip is something
  that would have many uses anyway and doesn't need phone versions - may
  as well do it now."

## For a first group

A Claude doc made in the session, "Plays for a first recording"
(the owner's claude.ai artifacts): what we ask, short plays (Trifles,
Riders to the Sea), full length (The Importance of Being Earnest, Arms
and the Man, Pygmalion, She Stoops to Conquer, A Doll's House),
Shakespeare (Twelfth Night, A Midsummer Night's Dream, Much Ado), the
rights test (author and translator died before 1956; published before
1931; a Gutenberg text), what to avoid (Peter Pan, adaptations, modern
translations, musicals), recording, what happens next. LibriVox has
Shakespeare's plays as dramatic readings already.

## Built in TWhisper (delivered, NOT YET PUSHED at 2026-12-15 08:49)

- TWhisper-36: WhisperTranscribeClip (Whisper.Core: up to 30 s, greedy,
  one window; silence not run, under 1.2 s padded; the prompt is never
  the line being checked) and WhisperCheckLine (Whisper.Align: exact /
  similar / missing per word, extra words, a score).
- TWhisper-37: the microphone - native/whispercapture (miniaudio 0.11.26,
  public domain or MIT-0, a flat C API, CMake) and Whisper.Capture
  (utterances cut at pauses, TWhisperListener). RUN ON THE OWNER'S
  MACHINE 2026-12-14 17:13: WASAPI, medium.en on CUDA, word for word.
- TWhisper-38: TWhisperScript (Gutenberg plays, typed scripts) and
  TWhisperScriptFollower (where the reader is; lines skipped, said again,
  jumped to; each speech scored; NextWords for prompting); OnDropped and
  OnQuiet on the listener; WhisperConsole --listen --follow SCRIPT
  --part NAME: the other parts as cues, yours scored, a prompt after 3 s.

## Open

- Where line learning lives: Creator, a reader mode, a program of its
  own. The reader needs no TWhisper - a phone build would make it an
  optional download.
- The other parts PLAYED from a group's recording: needs the recording
  aligned to the script per speech (the aligner does it; the cues are
  speeches).
- Remote casts: one group's recording with some parts replaced by other
  people's - recording, timing, mixing: nothing designed.
- The incentive (a group that shares a recording gets the library free
  or cheap): nothing designed; the rights of a group's recording (theirs
  to give).

## Videos: "you play Romeo" (2027-01-02)

Written in zip 876. NOTHING BUILT.

- THE OWNER 12:39: "It strikes me that plays may work well on YouTube. You could
  release e.g. Romeo and Juliet (You play Romeo) and Romeo and Juliet (You play
  Juliet)". 12:43: "Not bothered about ad income - don't imagine they'll go
  mainstream - niche project to advertise epubunum".
- What it is: the other parts heard and lit, yours silent and lit in another
  colour at the actor's own pace, with a cue a second or two before. A version
  with every part heard, to learn it first.
- Proposed: scenes, not whole plays; about six videos, one scene of two or three
  plays, one for each part: Earnest (Lady Bracknell questions Jack), The
  Proposal (the Oxen Meadows), Romeo and Juliet (the balcony; no recording
  chosen). Each ends on a card for epubunum.com, its description links the book.
- "CHOOSE YOUR PART" IN THE READER comes first or with them: who comes from a
  video wants to do what it showed. With it, the videos can be the reader's own
  window recorded; no program to make videos is needed for a few.
- THE SHAPE, the owner 13:33: "This works really well to advertise the app. Intro
  is 'If you enjoy this sample at the end we'll tell you how you can read ANY part
  FOR FREE' - Play - Ad for Reader with public library". So: the promise, the
  scene, the ad. It needs the plays in the Public library and Take a part in a
  released Reader first, or the ad promises what nobody can do yet.
- What is there: since zip 875 the builder knows the speakers' names in a play
  (uBookStyle, MarkScript) and every word's time. WHAT IS MISSING: who speaks
  each line, written into the book.
- To see: a beginner may want longer gaps than the actor took; two actors over
  each other (rare in LibriVox's casts, recorded one by one) cannot be parted.
- The order proposed: the speakers into the book (DONE, zip 879, below); the
  part chosen in the reader; the videos.

## Your part in the reader (the owner, 2027-01-02)

- 13:19: "if the user is reading a part that part needs highlighting so they
  know they have to say it - also highlighting the name makes sense so e.g.
  ALGERNON stands out when you're reading it".
- 13:20: "Play speed could control how the part you're playing is timed, not the
  rest - that would allow for a range of timing for your bit".
- So: the others heard at their own speed, lit as now. Yours SILENT, its words
  lit in a colour of their own; the name before it lit first, as the cue, and
  kept lit while it is yours to speak. Silent, it can run at any speed with no
  loss of sound: a speed for your part alone.
- BUILT in zip 880 (the Delphi reader, not run): ui-design-3.md, "Parts".
- OFFERED, not answered: "wait for me" - at the end of your speech the play goes
  on when a key is pressed.

### What the book says (zip 879)

`epubunum-script.xml`, manifest id `eu-script`, beside the package: one line for
each stretch a speaker says, in the play's order.

    <speech n="2" speaker="ALGERNON" audio="audio/x.m4b" begin="0:01:25.960" end="0:01:27.820"
      text="act1.xhtml" name="eu-w45"/>

- `n`: the speech's number; a direction read out in the middle of a speech
  leaves two lines of one number. What two say together is there once for each.
- `text`, `name`: the document and the ids of the name's words (a space between
  two). THEY HAVE NO CLIP: nobody reads them, a reader lights them itself.
- Delphi: TEpubBook.Speeches, Speakers (who, how many speeches, how long) and
  SpeechName. Any other reader can read the file as it is.
- NOT RIGHT EVERYWHERE: a speaker printed in two ways is two speakers (The
  Comedy of Errors' "Ant.", "Anti.", "S.Ant."); a closing direction printed like
  speech ("They go out together") is the last speaker's. For Creator to mend.
- Since zip 880, before the speeches: `<start audio="audio/x.m4b" begin="0:01:04.470"/>`,
  where the play begins after the recording's own opening. Found by the last word
  of an opening ("read by", "LibriVox", "recording", "played by" ...) heard before
  the first speech and not in the book; none heard, none written. Delphi:
  PlayStartAudio, PlayStart.

### Parts put right in the Editor (the owner, 2027-01-02 14:25)

"And the correct answer is to proof-read in Editor and clarify any parts". Asked
about the 23 plays' parts: one person under two names (Man / Bluntschli, The
Flower Girl / Liza, The Note Taker / Higgins, The Duke / De Guiche, Ant / Anti),
short names (Arg, Toi). SO THE BUILDER DOES NOT GUESS: names are as printed, no
merging by likeness (Higgins and Mrs. Higgins are two people).

PROPOSED for the Editor's parts page, NOTHING BUILT:
- The list of parts with speeches and minutes: two made one, one renamed (Arg ->
  Argan), a speech given to another.
- Where the play begins, set by hand (She Stoops to Conquer's is marked after the
  Prologue, which is spoken on the stage).
- Who reads each part, for the details page.
- Only the script file changes, not the text or the sound. What was put right is
  kept beside the book, so that building it again does not lose it.

### German plays, for a tester (the owner, 2027-01-02 15:54)

Read by casts in German at LibriVox (found on the web, none built):
- Der Baer (Chekhov), 35 minutes, four readers: archive.org/details/baer_1208_librivox;
  the text Project Gutenberg 22494 (names as "Frau Popow.", directions in round
  brackets). That the recording is of this translation is NOT CHECKED. The first
  to try.
- Leonce und Lena (Buechner), 1 h 07: archive.org/details/leonce_und_lena_librivox;
  Gutenberg 21145 is the sound only, a text is to be found.
- Faust I (Goethe), 4 h 52, a large cast: archive.org/details/faust1teil_1412_librivox.
Since zip 884 the style knows German headings (Akt, Aufzug, Auftritt, Szene) and an
opening's words (gelesen, Aufnahme ...). The reader's own words are English.
