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
