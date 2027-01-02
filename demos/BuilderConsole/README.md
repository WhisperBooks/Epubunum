# BuilderConsole

EpubBuilder without a window: read-along EPUBs built from a queue file, on
a machine without a screen - a rented Linux one with a fast graphics card,
over SSH. (Owner, 2026-12-31: "I'd just need builder as a headless linux";
"the point of a headless builder would be to create our epubs".)

The build is EpubBuilder's own (`uBuildThread`, `uBuildBase`): the same
books, transcripts and reports.

## Usage

```
BuilderConsole --check
BuilderConsole --queue PublicRead-queue.json --list
BuilderConsole --queue PublicRead-queue.json
BuilderConsole --queue PublicRead-queue.json --parts 6
BuilderConsole --book Book.epub --audio Book.m4b --output Out.epub
```

| Option | |
|---|---|
| `--check` | the libraries and the devices of this machine; builds nothing |
| `--queue FILE` | every book of a queue saved by EpubBuilder or made by PublicRead that is not built yet |
| `--list` | with `--queue`: what is built, to build and missing; builds nothing |
| `--parts N` | N parts (chapters) of the book at once; without it one after another |
| `--device NAME` | `CUDA0`, `Vulkan0` ... as `--check` names them (else whisper.cpp's choice) |
| `--models DIR` | the models' folder (else `models` beside the program, else the program's folder) |
| `--model NAME` | any model of that folder for every book, `medium.en`, `large-v3` ... (else the queue's, else `ggml-large-v3-turbo.bin`) |
| `--out DIR` | where the books go (else where the queue says) |
| `--debug FILE` | every line of whisper.cpp and of the build |

Exit code: 0 = no book failed, 1 = some did or were left out, 2 = stopped.

A queue's files are looked for as it names them, then by their names
beside the queue file: the folder PublicRead fills can be copied to
another machine as it is. Books a queue saved on Windows sends to a drive
go to `output/` beside the queue on Linux.

## Stopping and going on

- A book whose output exists is passed over: run the same line again to go
  on.
- Ctrl+C (Linux, macOS; `pkill -INT BuilderConsole` for copies in the
  background) keeps the parts transcribed; the next run goes on from them.
  On Windows Ctrl+C ends the program at once; the parts done are kept.
- Each book has its `.log` beside it, as EpubBuilder's.

## Which model, which device

Build one book with each and compare the `BUILT` lines: the audio's length,
the time to transcribe it, "x real time", the card's power, the words
matched. `--out` gives each its own folder (a book that is there is passed
over):

```
./BuilderConsole --queue test-queue.json --model medium.en --out medium.en --device Vulkan0
./BuilderConsole --queue test-queue.json --model large-v3 --out large-v3 --device Vulkan0
```

## Plays

`--style play` builds every book of the run as a play: speakers' names and
stage directions nobody read are not lit (EpubBuilder's README, Style).
Without it each book has the style its queue names (`"style": "play"`), and
a queue that names none gives the usual one, `book`.

## Several parts of a book at once

One part after another leaves a fast card waiting much of the time. With
`--parts 6` six parts of the same book are transcribed at once, and joined
in their order; the books of a queue still come one after another. Each
part has the model loaded for itself: large-v3-turbo took about 2 GB each
time. No more are loaded than fit, and the log says so. More than the
processor has threads, or than the book has parts, brings nothing.

Stopped, it keeps the parts up to the first one that is not done. A book
that does not say its language goes one part after another.

## Several copies at once

Another way to fill a card, when there are many books: `--parts` is for one
book after another. Not both.

Start it several times on the same queue: each copy takes the next book
nobody has. One book does not fill a big card, so this is where such a
card pays. A copy marks its book with a folder `<output>.building` and
writes in it every 15 seconds; one not written for 3 minutes was left by a
copy that ended, and another copy takes the book. A copy that finds only
held books waits for them.

All copies must see the same folder, and their machines' clocks must agree.

## On a rented Linux machine

It needs glibc 2.35 or newer (Ubuntu 22.04 on) and, for CUDA, NVIDIA's
driver 580 or newer.

1. In Delphi: BuilderConsole, Linux64, Release, Build (no PAServer and no
   Deploy).
2. On Windows, in the repository: `python tools\builder_pack.py`. It packs
   the program, `redistributable_bin\Linux64` without ROCm and the licences
   into
   `demos\BuilderConsole\Linux64\BuilderConsole-Linux64.tar.gz`, and says
   when CUDA is missing.
   (On Linux `tools/redist.sh deploy Linux64 FOLDER` puts the libraries
   beside a program that is there already.)
3. Copy that file and the queue's folder to the machine.
4. There, the lines `builder_pack.py` printed: unpack, fetch the model
   (another one by its name in that line), `--check`.
5. `./BuilderConsole --check` must list the card. A container often has
   CUDA only, and WSL always: then no Vulkan device is listed. Name the
   device: without `--device` whisper.cpp takes CUDA. Under Linux that was
   the faster one on an L40S (88x real time against 65x) and, with
   large-v3, on an RTX 5090 laptop (63x against 51x; large-v3-turbo 175x
   on both); Vulkan was on a GTX 1650 (57.5 s against 83.2 s) and, under
   Windows, on that laptop. `--parts 6` fills that laptop's card with
   large-v3-turbo (14 GB), `--parts 4` with large-v3 (20 GB): 8 parts of
   turbo were no faster than 6. The names differ: with an Intel processor's graphics
   `Vulkan0` can be those and the card `Vulkan1`.
6. Four copies, which go on when the connection drops:

```
for i in 1 2 3 4; do setsid ./BuilderConsole --queue ~/books/PublicRead-queue.json --device CUDA0 > copy$i.txt 2>&1 & done
```

`setsid`, not `nohup`: the program answers a lost terminal (SIGHUP) by
stopping, whatever `nohup` set. `tail -f copy1.txt` follows a copy,
`nvidia-smi` shows the card's load and memory.

7. Copy `output/` back before the machine is given up: books, transcripts,
   logs.

## Building it

As EpubBuilder: the packages `EpubUnum`, `FFmpegAPI` and `WhisperAPI`
first. On Windows `BuilderConsole.exe` runs from EpubBuilder's own output
folder, where the libraries are.
