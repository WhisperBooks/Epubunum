# BuilderConsole

EpubBuilder without a window: read-along EPUBs built from a queue file, on
a machine without a screen - a rented Linux one with a fast graphics card,
over SSH. (Owner, 2026-12-31: "I'd just need builder as a headless linux";
"the point of a headless builder would be to create our epubs".)

The build is EpubBuilder's own (`uBuildThread`, `uBuildBase`): the same
books, transcripts, reports and benchmark scores.

## Usage

```
BuilderConsole --check
BuilderConsole --queue PublicRead-queue.json --list
BuilderConsole --queue PublicRead-queue.json
BuilderConsole --book Book.epub --audio Book.m4b --output Out.epub
BuilderConsole --benchmark all --device CUDA0
```

| Option | |
|---|---|
| `--check` | the libraries and the devices of this machine; builds nothing |
| `--queue FILE` | every book of a queue saved by EpubBuilder or made by PublicRead that is not built yet |
| `--list` | with `--queue`: what is built, to build and missing; builds nothing |
| `--benchmark 1` ... `4`, `all` | EpubBuilder's benchmarks, scored as on the leaderboard (nothing is sent) |
| `--device NAME` | `CUDA0`, `Vulkan0` ... as `--check` names them (else whisper.cpp's choice) |
| `--models DIR` | the models' folder (else `models` beside the program, else the program's folder) |
| `--model NAME` | one model for every book (else the queue's, else `ggml-large-v3-turbo.bin`) |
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

## Several copies at once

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
   the program, `redistributable_bin\Linux64` without ROCm, the licences
   and `media\` into
   `demos\BuilderConsole\Linux64\BuilderConsole-Linux64.tar.gz`, and says
   when CUDA or the benchmarks' files are missing.
   (On Linux `tools/redist.sh deploy Linux64 FOLDER` puts the libraries
   beside a program that is there already.)
3. Copy that file and the queue's folder to the machine.
4. There, the lines `builder_pack.py` printed: unpack, fetch the models
   (`ggml-large-v3-turbo.bin`; `ggml-base.bin` for the two Fast
   benchmarks), `--check`.
5. `./BuilderConsole --check` must list the card. A container often has
   CUDA only, and WSL always: then no `Vulkan0` is listed.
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
