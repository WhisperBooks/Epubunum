# whisper.cpp bugs the programs have met

Begun in zip 776 (2026-12-12). Faults in whisper.cpp / ggml themselves -
not in TWhisper, whisper-dev or the programs - that a build has run
into: what was seen, the cause as read in the source, what is verified
and what is only inferred, and what the programs do until upstream has
a fix. One numbered section per bug, its state in the heading (OPEN /
PATCHED HERE / REPORTED / FIXED IN n.n.n); a section stays when the bug
is fixed.

THE OWNER WRITES THE UPSTREAM REPORT AND THE FIX HIMSELF (2026-12-12
18:53: "I'll look at it and do a fix by hand for submission as they
don't like AI bug reports"). This file is his working note: nothing in
it is text for upstream. A fault that cannot wait for upstream is
mended on our side by a patch in whisper-dev (its patches/ folder,
applied to the submodule at its configure step - whisper-dev zip 30);
that patch is ours, not for upstream either. Line numbers are
src/whisper.cpp at the commit named in the section.

## 1. DTW word times: the process aborts on a window that advanced 2 frames - OPEN upstream, PATCHED HERE (whisper-dev zip 30)

Not reported upstream (2026-12-13). whisper.cpp v1.9.6 = 96ec4d9, the
submodule of whisper-dev's branch 1.9.6. Patched in our builds by
whisper-dev zip 30 ("Patched here", below) - THE WINDOWS BUILD WITH IT
IS NOT YET SEEN.

### Seen

2026-12-12 18:35:14, EpubBuilder 0.0.775 (82add28), Windows 11 x64,
whisper.cpp 1.9.6, ggml-large-v3-turbo.bin on Vulkan0 (GeForce RTX 5090
Laptop), DTW word timings (alignment heads large-v3-turbo), flash
attention off, English, each 30 s window on its own, a punctuated
prompt. The queue's job 1 of 11, Hogfather: one audio file, 114 parts,
going on from part 112 (parts 1 - 111 kept from a build stopped part
way).

Part 112 ("109", from 10:11:50.790 of 10:18:06.450) went through its
first pass (fallbacks 0 p / 0 h, 3285 ms). The log's last three lines:

    18:35:14.302 whisper.cpp: whisper_print_timings:    total time =  3285.09 ms
    18:35:14.309 status: Part 112 of 114: second pass over stretches left without words ...
    18:35:14.750 whisper.cpp: WHISPER_ASSERT: C:\src\whisper-dev\whisper.cpp\src\whisper.cpp:9163: ggml_n_dims(a) == 3

The program was gone without a message, 0.44 s into the second pass
(TWhisperRun.FillGaps). FastMM5 (a Debug build) left no report.

### Why nothing is shown

WHISPER_ASSERT (lines 116 - 122) logs the line above and calls abort().
That ends the process from whisper.dll's C runtime: no Delphi exception
to catch, no unit finalization - so no FastMM5 report either; it was
not a memory fault. The debug log has the line because whisper.cpp's
log callback writes it before abort() is called. Windows' own record of
it (Event Viewer, Application) was not looked at.

### The cause, as read in the source

1. whisper_full, after a window's segments are made (7921 - 7926): with
   DTW on and at least one new segment,
   `n_frames = min(3000, seek_delta, seek_end - seek)` and
   whisper_exp_compute_token_level_timestamps_dtw is called with it.
2. seek_delta is the window's advance: 2 * (time stamp token -
   token_beg), set at every time stamp token the best decoder took
   (7550 - 7559) - so the LAST one counts. `<|0.02|>` gives 2.
   Nothing else makes n_frames small: seek_end - seek is over 10 (the
   loop's guard, 7216), a decoder starts at 3000 (7280), and
   `<|0.00|>` is not above token_beg. seek_delta is even and at
   least 2.
3. In the DTW function `n_audio_tokens = n_frames/2` (9251) = 1. The
   attention weights are copied to a tensor n_tokens x 1 x n_heads
   (9263), then permuted to n_heads x n_tokens x 1 (9284).
4. median_filter (9148): its lines 9153 - 9160 narrow the filter for a
   window with fewer audio tokens than the filter is wide ("1: none"),
   and 9161 lets a width of 1 through. Then 9163 asserts
   `ggml_n_dims(a) == 3`. ggml_n_dims (ggml/src/ggml.c 1423) counts up
   to the last dimension LARGER THAN 1: a tensor whose third dimension
   is 1 has 2. The assert fails; abort().
5. Were 9163 passed, dtw_and_backtrace asserts `ggml_n_dims(x) == 2`
   (9059) on the n_tokens x 1 matrix, which has 1: the same abort one
   step later. BOTH asserts stand in the way of one audio token.

So: a window whose best decode ends in the time stamp `<|0.02|>` and
holds at least one segment (text, then its closing time stamp 20 ms
into the window) ends the process whenever DTW is on. It is not the
second pass's own fault - any window of a first pass can do it - but
FillGaps runs short stretches, and runs a stretch that gave nothing
once more without the prompt at temperature 0.2, where such a decode is
more likely. Which of those two runs it was, the log does not say.

The device plays no part: the DTW tensor work runs on ggml's CPU
backend (9307) whatever the model runs on.

### Verified, and not

VERIFIED (2026-12-12, Linux x64, gcc, CPU only, the source at 96ec4d9
compiled into a test program): made-up attention weights, 12 tokens x N
audio tokens x 6 heads, put through the function's own steps (ggml_norm,
the two permutes, median_filter with width 7, mean, scale, reshape,
view, dtw_and_backtrace):

| N (audio tokens) | result |
|---|---|
| 1 | `WHISPER_ASSERT: ...:9163: ggml_n_dims(a) == 3` - the log's line |
| 1, with 9163's test let through | `WHISPER_ASSERT: ...:9059: ggml_n_dims(x) == 2` |
| 2, 3, 6, 7, 8, 40 | aligned |

NOT VERIFIED:
- that the decoder gave `<|0.02|>` on this audio: INFERRED - it is the
  only way to one audio token found in the source (2 above);
- anything with a model, this audio, Windows or Vulkan;
- which stretch of part 112 it was. FillGaps takes the stretches of 3 s
  or more without words; the log does not name them (TWhisper: nothing
  is logged per stretch). The part's end fades out - "What I meant
  was," at 10:16:26, "And then there was only the snow" at 10:16:36 -
  a candidate, no more than that.

### To see it again with real audio

The only audio known to do it is the Hogfather file of that build, part
112, with ggml-large-v3-turbo.bin and DTW. THE OWNER REPLACED THE AUDIO
(2026-12-12 18:51) to get the book built, and the book then built
(18:55: "New audio went fine"): the old file, if it is kept, is the
reproducer - and, with the patched library, the patch's test. A
whisper.cpp built with WHISPER_DEBUG logs every
token a decoder takes with its time stamp (7566 - 7570): the lines
before the assert would show the `<|0.02|>`.

### What a fix has to cover (the owner's to write)

- one audio token: both asserts (9163 and 9059), not only the first;
- nothing can be aligned to a single 20 ms column: every text token of
  the window is at the window's start (seek);
- for our side either answer works: a token left without a DTW time
  (t_dtw < 0) is taken by TWhisper too - Whisper.Words uses the token's
  T1, then its segment's T1.

### Patched here (whisper-dev zip 30, 2026-12-13)

The owner 2026-12-13 00:16: "Changed my mind, we're going to have to fix
the whisper bug after all".

- whisper-dev's `patches/0001-dtw-one-audio-token.patch`, applied to the
  submodule's sources at every configure (`cmake/apply_patches.cmake`;
  whisper-dev's README, "Patches to whisper.cpp"). The submodule stays at
  96ec4d9.
- What it does: whisper_exp_compute_token_level_timestamps_dtw returns
  before any tensor work when the window has fewer than two audio tokens
  (n_frames / 2 < 2); each text token of the window gets the window's
  start (seek) as its t_dtw. Nothing else is touched: a window with two
  audio tokens or more is aligned as before.
- TESTED (Linux x64, CPU): the patched function, compiled into a test
  program - a 2-frame and a 3-frame window return, the text tokens timed
  at seek, the time stamp tokens left alone; libwhisper built from the
  patched tree. NOT TESTED: Windows, a GPU build, a model, audio.
- WHICH LIBRARY HAS IT: `BUILD-INFO.txt` beside the libraries (whisper-dev's
  dlls/) says `Patches: 0001-dtw-one-audio-token`. The library's version
  text does not change, so EpubBuilder's log cannot tell.
- TO GET IT INTO THE PROGRAMS: whisper-dev built again on every platform
  (Windows `build.bat`, the Linux container, the Mac), then
  `tools\redist.bat collect` / `tools/redist.sh collect` and the
  programs built (Building-distributions.md 4 and 5).
- THE REAL TEST is the old Hogfather audio with the patched library
  (below): part 112 built through, where it ended the program.
- WHEN UPSTREAM HAS A FIX and the submodule is moved to it: whisper-dev's
  configure stops at the patch ("does not apply") - the patch is deleted
  there, and this section's heading becomes FIXED IN n.n.n.

### Without the patch (a library built before whisper-dev zip 30)

- The programs cannot catch it (above). What is kept: the parts
  transcribed before, in `<book>.transcript-partial.json` beside the
  output.
- THE QUEUE STICKS: the job that died is first again at the next Run
  queue, goes on from the same part and - the decode being the same -
  most likely dies there again; the jobs after it never start. (This
  log's run was itself a "GOING ON FROM PART 112".)
- Ways round, one book at a time:
  - other audio for the book (Hogfather, 18:51 - built, 18:55). A file
    with the SAME
    name, part count and part starts (within 0.01 s) passes
    ReadPartial's check, and the parts kept keep the OLD file's word
    times: delete the .transcript-partial.json first when the audio is
    another rip or encode (whether Hogfather's new build went on from
    part 112 or began at part 1 is in its log: "GOING ON FROM PART" or
    "made from other audio");
  - `--no-dtw` / EPUBUNUM_NO_DTW: the model is loaded without DTW, so
    the function is never called. Word times then come from token time
    stamps (less accurate), and a diagnostic build starts from part 1
    (it does not read the partial transcript).
- OFFERED, NOT TAKEN UP (2026-12-12; whisper-dev carrying a patch was
  among them - "a whisper fix is beyond scope", 18:50 - and is done
  since: "Patched here"):
  - EpubBuilder: a job that was being built when the program died goes
    to the back of the queue (or is marked), so one book cannot hold up
    the rest - not answered;
  - the second pass's stretches named in the log, so a death inside
    whisper.cpp names its audio (each stretch BEFORE it is run needs
    TWhisper; EpubBuilder alone can only log them after) - not
    answered.

### Also in this log (whisper-dev's, not whisper.cpp's)

The assert's text holds the build machine's source path
(`C:\src\whisper-dev\whisper.cpp\src\whisper.cpp`): the Windows
libraries carry it. whisper-dev maps source paths to `whisper.cpp/`
with -ffile-prefix-map on Linux and macOS only (its CMakeLists.txt,
`if (NOT WIN32)`); its rule is no path of the build machine in a built
library. Not looked into further.
