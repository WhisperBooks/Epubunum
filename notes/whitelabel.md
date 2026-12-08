# White label - read-along scripts for full-cast audio drama

Written 2026-12-08 after an afternoon's exploration. NOTHING IS BUILT IN
EPUBUNUM YET: a proof of concept was run outside the repository (Python, on
two CPU cores) to see whether the idea holds. This note keeps what it
showed, so a later session can decide and build.

## The idea

Publishers of full-cast audio drama (many actors, music, sound effects)
usually have no book to read along with. Creator needs a book: it aligns a
narration with an EPUB's words. For a drama there are two routes:

1. **The publisher has the script** (many keep the recording scripts, and
   some sell or give them away as extras). Then the script becomes the
   book, and Creator aligns it as it aligns any book. Character names,
   stage directions and the exact words come from the script; speaker
   detection (below) only checks who said each line.
2. **There is no script** (the back catalogue). Then the book is made from
   the audio alone: what is said (transcription), who says it (speaker
   detection, "diarization"), named from the production's **cast list**,
   with a short human check. The result is a script-style EPUB 3 with
   word-level media overlays.

White label: the same engine could be offered to any such publisher under
their own name - their player, their store - with epubunum making the
books.

## What the proof of concept did (route 2)

Input: two tracks of the first part of a full-cast drama (MP3, 44.1 kHz
stereo) and its cast list. Output: a valid EPUB 3 (epubcheck: no errors)
with the audio inside, the text as a script, a media overlay clip per word.

1. **Transcribe** - Whisper turbo (large-v3-turbo, int8, CPU), English, word
   time stamps, NO prompt. 5 min 18 s of audio took 2 min 17 s on two CPU
   cores. Kept: the words with their times, and Whisper's sentences
   ("segments"), which here fell almost exactly on changes of speaker.
2. **Embed each sentence** - a speaker embedding (a voice print) per
   Whisper sentence, from that sentence's audio (at least 1 s: a shorter
   one is widened around its middle). sherpa-onnx's extractor with the
   TitaNet-small model (40 MB).
3. **Cluster** - agglomerative clustering (cosine distance, average
   linkage) into **k = the number of performers in the cast list**.
4. **Scenes** - a pause of more than 4 s between sentences starts a new
   scene.
5. **Name the clusters** - the guidance step (below). Several clusters may
   get the same name (one voice split in two is harmless).
6. **Leftovers** - a cluster of a few seconds of interjections ("Oh.",
   "Hmm.") is not named; each of its sentences goes to the nearest named
   voice AMONG THE CHARACTERS WHO SPEAK IN THE SAME SCENE, and is marked
   uncertain. Without the scene rule a one-word line went to a character
   who is not in the scene.
7. **Write the book** - one XHTML document: a cast table (character,
   performer), a heading per scene, a paragraph per sentence with the
   speaker's name in front and a span per word; one SMIL with a `par` per
   word; `media:narrator` once per performer; a class per character for its
   colour; uncertain speakers marked with "?".

### Results

Track 1 (28 s): music only. Whisper heard no speech - except, with a
prompt given, the PROMPT ITSELF came back as a "transcript". Never prompt
with names on audio that may be music, or check a result against the
prompt. Speaker detection found no speakers there too, which agrees.

Track 2 (5 min 18 s, 6 characters, 4 scenes, 100 sentences, 802 words),
scored against labels made by reading the dialogue (who is addressed, who
answers - not by listening; 85 sentences could be labelled that way):

| Method | Speech time right | Sentences right |
|---|---|---|
| sherpa-onnx diarization, number of speakers not given | - (≈40 "speakers" found: useless) | - |
| sherpa-onnx diarization, k = 6 or 8, WeSpeaker ResNet34 | 80 - 84 % | 60 - 64 / 85 |
| sherpa-onnx diarization, k = 6 or 8, TitaNet-small | 62 - 63 % | 48 - 49 / 85 |
| per sentence, WeSpeaker ResNet34, k = 8 | 94.3 % | 79 / 85 |
| per sentence, TitaNet-small, k = 6 | 96.3 % | 80 / 85 |
| per sentence, TitaNet-small, k = 8 (cast size) | 94.8 % | 81 / 85 |
| the same + naming + the scene rule for leftovers | **99.7 %** | **84 / 85** |

With k = 6 (the characters actually in the track) two male voices who are
never in the same scene fell into one cluster; k = 8 (the cast list's
performers) separated them and split one female voice in two instead -
harmless, both halves get her name. So **k = the cast list's size** is a
rule a program can apply without knowing who is in a track.

The one wrong sentence was a short question in a quick exchange between
two characters. The transcript had one error that matters: a character's
name heard as another character's (similar sounding names). The naming
step is where such errors are seen and fixed.

### What it did not test

- **One performer, several characters** (common: a performer doubling two
  small parts, or voicing a whole group of creatures). A cluster is a
  VOICE, not a character. Splitting it needs the scene (who is present),
  the dialogue (names spoken), or a person.
- **Processed voices** (ring modulation, robot or creature effects) - likely
  a cluster of their own, which helps when the effect belongs to one
  character or group.
- **Overlapping speech, music under dialogue, loud effects** - Track 2 had
  little of these.
- **A whole production** (an hour or more, many tracks): clustering across
  tracks, so a voice keeps one cluster from start to end.

## The guidance step (naming the voices)

The only step done by hand in the proof of concept. Its inputs:

- the **cast list**: performer, then the character or characters they play
  ("Performer (Character A / Character B / Group)");
- each cluster's sentences, in order, with their scene;
- cues in the dialogue: self-introductions ("it's <name>", "call me
  <name>"), answers to a name ("<name>?" - "Yes, that's me"), names
  spoken TO someone (the speaker is NOT that person; the one who answers
  probably is), who is introduced in a scene.

A program would let a language model propose a name per cluster from those
cues and the cast list, and show the proposal for one confirmation per
production - each cluster with a few sample lines to play. Performers who
recur across a series can be ENROLLED once (sherpa-onnx's speaker embedding
manager: add, search, verify voice prints) and named automatically in later
productions.

The same screen fixes the transcript (names above all) and splits a
cluster that holds two characters (by scene, or line by line).

## How it would fit epubunum

- **sherpa-onnx** has a C API and a Pascal API (and Lazarus support): it can
  sit beside whisper.cpp in Creator as TWhisper does, no Python. It needs
  ONNX Runtime. Models used: pyannote segmentation 3.0 (6 MB, for plain
  diarization only), TitaNet-small (40 MB) or WeSpeaker ResNet34 (26 MB).
  The per-sentence method needs only the embedding extractor.
- **Creator** already has the words, times and sentences from whisper.cpp;
  the new parts are the per-sentence embeddings, the clustering, the
  naming screen and a cast list field (pasted text; one performer per
  line).
- **TEpubWriter** today puts overlays into an EXISTING book. Route 2 needs a
  book made first: the script XHTML from the transcript (speaker names,
  scenes, a span per word) - then the writer's overlays as now, since the
  words come from the transcript and match trivially. Route 1 is the
  writer as it is, with the speaker's name in front of each line not
  expected in the audio (as captions and notes are left out today: a role
  for the speaker label).
- **Book details**: `media:narrator` once per performer (see
  notes/book-details.md: TEpubBook.Narrators reads several).

## A subtitle band in the player

Measured on a mockup of a publisher-style audio player (1080 × 2424
screenshot, about 411 dp wide): with the cover moved to the top, the space
between the cover and the controls is one band of **423 px ≈ 160 dp**, the
full width.

- At **18 sp** (≈ 47 px there) with 1.35 line spacing and some padding: a
  small speaker label + **3 lines**, or ≈ 5 lines without a label; about
  **40 characters per line** with normal margins (broadcast subtitles use
  37).
- Track 2's 100 sentences at ~40 characters per line: 61 need 1 line, 29
  need 2, 7 need 3, 3 need 4 - 90 % fit two lines, 97 % three. The median
  sentence is 40 characters, the longest 162.
- Long sentences are no problem: every word has its time, so a sentence
  can be cut into two-line chunks at a sentence end or a comma, each shown
  exactly while it is spoken.

Proposed layout of the band:

- the **speaker's name** in small capitals in the character's colour (the
  text in the same colour, so it works without reading the label);
- the **current line**, at most two lines, centred, the word being spoken
  highlighted;
- the **previous line** dimmed above it, while there is room (helps in
  quick exchanges);
- at large text sizes (24 sp: ≈ 3 lines) the previous line is dropped, the
  text is never made smaller;
- a tap on the band slides the text up over the cover: the **whole script**,
  scrolling with the audio (the EPUB itself, in another view).

## Rights

Only audio the operator has bought, or the publisher has supplied, is
processed; a book made from it stays private until the publisher agrees.
The books carry the purchased audio inside them.

## Open questions (the owner's to decide)

- Route 1, route 2 or both first.
- Where speaker detection lives: Creator, a separate tool, or a
  publisher-side service.
- The naming screen: language model proposals or fully by hand.
- The subtitle band: in which reader first (the publisher's player is
  theirs; ours would be EpubReader's play view).
- Next test: a track with a processed voice and a performer doubling
  parts, and a whole production clustered across tracks.
