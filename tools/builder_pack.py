#!/usr/bin/env python3
"""Packs BuilderConsole for a Linux machine, on Windows (or anywhere): one
.tar.gz with the Linux program, its libraries, the licences and the
benchmarks' texts, that unpacks into a folder BuilderConsole and runs.

    python tools/builder_pack.py [--no-cuda] [--config Release]

Before it: build BuilderConsole for Linux64 in Delphi (Build - no PAServer,
no Deploy). The libraries come from redistributable_bin/Linux64, the folder
Delphi's Deploy takes them from (notes/Building-distributions.md, part 7).

What goes in: whisper.cpp, ggml with its CPU, Vulkan and CUDA backends,
FFmpeg, libgomp, their licences, the repository's media/. Left out: ROCm,
and the FreeType that only Skia needs. The models are not in it (the last
lines it prints fetch one on the other machine).

Written to demos/BuilderConsole/Linux64/BuilderConsole-Linux64.tar.gz
(git-ignored). Windows has no executable bit: the archive sets it. Copies
that sftp made of symbolic links (libX.so, libX.so.N) are links again.
Exit code 0 = packed, 1 = something it needs is not there.
"""
import argparse
import filecmp
import os
import re
import sys
import tarfile
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from deploy_redist import collect      # noqa: E402  (same folder)
from steam_stage import read_parts     # noqa: E402  (same folder)

TOP = "BuilderConsole"
MODEL = "ggml-large-v3-turbo.bin"
MODEL_FAST = "ggml-base.bin"
MODEL_URL = "https://huggingface.co/ggerganov/whisper.cpp/resolve/main/"
# without these no book is built
NEEDED = ("libwhisper.so", "libggml.so", "libggml-base.so", "libavutil.so.60", "libswresample.so.6",
          "libavcodec.so.62", "libavformat.so.62")
# Skia's, for the programs with a window
SKIA_ONLY = re.compile(r"^(lib(freetype|brotli[a-z]*)\.so|licences/(FreeType|brotli)-)")


def in_part(rel, names):
    """rel is one of a part's names, or in one of its folders."""
    return any(rel == n or rel.startswith(n + "/") for n in names)


def link_of(src, rel, present):
    """The name libX.so can be a link to (libX.so.N with the same bytes),
    else None."""
    if not rel.endswith(".so"):
        return None
    for other in sorted(present):
        if re.fullmatch(re.escape(rel) + r"\.[0-9]+", other) and \
                filecmp.cmp(os.path.join(src, rel), os.path.join(src, other), shallow=False):
            return other
    return None


def wsl_path(path):
    """A Windows path as WSL sees it (C:\\x -> /mnt/c/x); others as they are."""
    m = re.match(r"^([A-Za-z]):[\\/](.*)$", path)
    return "/mnt/%s/%s" % (m.group(1).lower(), m.group(2).replace("\\", "/")) if m else path


def main():
    ap = argparse.ArgumentParser(description="Packs BuilderConsole for a Linux machine.")
    ap.add_argument("--no-cuda", action="store_true", help="without CUDA (Vulkan and the processor only)")
    ap.add_argument("--config", default="Release", help="Delphi's configuration (Release)")
    args = ap.parse_args()
    out_dir = os.path.join(ROOT, "demos", "BuilderConsole", "Linux64")
    program = os.path.join(out_dir, args.config, "BuilderConsole")
    src = os.path.join(ROOT, "redistributable_bin", "Linux64")
    if not os.path.isfile(program):
        print("No %s: build BuilderConsole for Linux64, %s, in Delphi first" % (program, args.config))
        return 1
    with open(program, "rb") as f:
        if f.read(4) != b"\x7fELF":
            print("%s is not a Linux program" % program)
            return 1
    if not os.path.isdir(src):
        print("No %s: notes/Building-distributions.md, part 7" % src)
        return 1
    parts = read_parts(src)
    left = parts["rocm"] + (parts["cuda"] if args.no_cuda else [])
    files = [r for r, _ in collect(src) if not in_part(r, left) and not SKIA_ONLY.match(r)]
    missing = [n for n in NEEDED if n not in files]
    if missing:
        print("Not in %s: %s" % (src, ", ".join(missing)))
        return 1
    has_cuda = "libggml-cuda.so" in files
    if has_cuda and not any(f.startswith("libcublas.so") for f in files):
        print("WARNING: libggml-cuda.so is there, NVIDIA's libcublas.so is not: CUDA will not load")
    present = {f for f in files if "/" not in f}
    media = os.path.join(ROOT, "media")
    texts = [r for r, _ in collect(media) if not os.path.basename(r).startswith(".")] if os.path.isdir(media) else []
    out = os.path.join(out_dir, "BuilderConsole-Linux64.tar.gz")

    def add(tar, path, name, mode):
        """One file, owned by nobody in particular, with its mode."""
        info = tar.gettarinfo(path, TOP + "/" + name)
        # gettarinfo makes a link of what is one here: the bytes instead
        info.type, info.linkname = tarfile.REGTYPE, ""
        info.size = os.path.getsize(path)
        info.mode, info.uid, info.gid, info.uname, info.gname = mode, 0, 0, "", ""
        with open(path, "rb") as f:
            tar.addfile(info, f)

    print("Packing %s of %s ..." % (os.path.basename(program),
                                    time.strftime("%Y-%m-%d %H:%M", time.localtime(os.path.getmtime(program)))))
    if has_cuda:
        print("  with CUDA: NVIDIA's libraries are large, this takes a few minutes")
    with tarfile.open(out + ".part", "w:gz", compresslevel=6) as tar:
        add(tar, program, "BuilderConsole", 0o755)
        for rel in files:
            to = link_of(src, rel, present)
            if to is None:
                add(tar, os.path.join(src, rel), rel, 0o755 if ".so" in rel else 0o644)
            else:
                info = tarfile.TarInfo(TOP + "/" + rel)
                info.type, info.linkname, info.mtime = tarfile.SYMTYPE, to, int(time.time())
                tar.addfile(info)
        for rel in texts:
            add(tar, os.path.join(media, rel), "media/" + rel, 0o644)
    os.replace(out + ".part", out)
    print("%s: %d MB, %s CUDA, %d file(s) of the benchmarks" %
          (out, os.path.getsize(out) // 1048576, "with" if has_cuda else "WITHOUT", len(texts)))
    if not has_cuda and not args.no_cuda:
        print("WARNING: no libggml-cuda.so in %s: Vulkan and the processor only" % src)
    if not texts:
        print("WARNING: nothing in %s: --benchmark will not run" % media)
    print()
    print("On the Linux machine, in the folder the file is in (one line each):")
    if wsl_path(out) != out:
        print("  (in WSL it is %s)" % wsl_path(out))
    print("tar xzf BuilderConsole-Linux64.tar.gz && cd BuilderConsole")
    for m in (MODEL, MODEL_FAST):
        print("curl -L --create-dirs -o models/%s %s%s" % (m, MODEL_URL, m))
    print("./BuilderConsole --check")
    return 0


if __name__ == "__main__":
    sys.exit(main())
