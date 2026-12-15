#!/usr/bin/env python3
"""Puts EpubBuilder's read-along books into the public library on R2.

    py tools\\r2_upload.py E:\\Gut\\output                 (looks, uploads nothing)
    py tools\\r2_upload.py E:\\Gut\\output --upload        (uploads)
    py tools\\r2_upload.py E:\\Gut\\output --upload --only christmas

The folder is PublicRead --download's output folder: the books EpubBuilder
built from PublicRead-queue.json, each "<title> (Gutenberg N).epub". For
each book this

1. checks it: a whole ZIP (its central directory read), the `mimetype`
   entry first and saying application/epub+zip, a package (.opf) and media
   overlays (.smil) in it - a book still being built is a .tmp and not
   seen at all;
2. names it in the bucket by its title only (owner 2026-12-14 10:56:
   "Slug only"): lower case, accents off, apostrophes out, every other run
   of non-letters a '-' - "Alice's Adventures in Wonderland" is
   alices-adventures-in-wonderland.epub. A title that names several books
   (The Forsyte Saga: three texts, three books, "forsyte has 3 parts")
   gets -1, -2, -3 in the order of their Gutenberg numbers (2559 The Man
   of Property, 2594 In Chancery, 2596 To Let). The parts are counted
   among the TEXTS PublicRead downloaded (--texts, default the folder
   above: E:\\Gut for E:\\Gut\\output) as well as the books built, so a
   part is named the same before and after the others are built (zip
   797: with only 2559 built, zip 796 named it the-forsyte-saga.epub);
3. leaves out the books the owner has held back (LEFT_OUT below);
4. with --upload, copies it with rclone to <remote>:<bucket>/<name>
   (Content-Type application/epub+zip). rclone skips a file already there
   with the same size and time, so a second run uploads only what is new
   or what failed - run it again after the last books are built.

THEN, ONLY WHEN EVERY UPLOAD WORKED, library.json: the list on the web
(https://public.libunum.com/library.json, or --list FILE) with each book
added or brought up to date by its path, its size in bytes given;
the books already listed and not in the folder (a-scandal-in-bohemia)
stay. It is written beside this run as library.json in the folder and,
with --upload, uploaded last - so no reader is ever shown a book that is
not there yet.

Needs Python 3 (nothing but its own library) and rclone with a remote for
R2 (`rclone config create r2 s3 provider=Cloudflare ...`: the owner's
handover in CLAUDE.md has the whole command).
Exit code 0 when all went, 1 for a wrong command line or a list that
cannot be read, 2 when a book was refused or an upload failed.
"""
import argparse
import json
import os
import re
import shutil
import subprocess
import sys
import unicodedata
import urllib.request
import zipfile

LIST_URL = "https://public.libunum.com/library.json"
BUCKET = "librivox-library"
REMOTE = "r2"

# Gutenberg numbers held back (CLAUDE.md, "PublicRead - where it stands"):
LEFT_OUT = {
    67098: "Winnie-the-Pooh - free in the UK / EU from 1 January 2027, built again then",
    13214: "Anna Karenina - the Dutch recording (owner 2026-12-14 10:16)",
    75011: "All Quiet on the Western Front - protected in the UK / EU (owner 10:24)",
    # zip 807: their .m4b carries a picture track ('vide': chapter pictures)
    # that LG's TV player never loads (ReaderWebOS notes/webOS.md 9ae) -
    # out of the list (2026-12-15) until built again with the sound only
    11: "Alice's Adventures in Wonderland - a picture track (PNG) in its sound",
    1400: "Great Expectations - a picture track (PNG) in its sound",
    219: "Heart of Darkness - a picture track (PNG) in its sound",
    1448: "Heidi - a picture track (PNG) in its sound",
    2701: "Moby Dick - a picture track (PNG) in its sound",
    105: "Persuasion - a picture track (PNG) in its sound",
    143: "The Mayor of Casterbridge - a picture track (PNG) in its sound",
    2554: "Crime and Punishment - a picture track (JPEG) in its sound",
}

NAME = re.compile(r"^(?P<title>.+) \(Gutenberg (?P<id>\d+)\)\.epub$", re.IGNORECASE)


def slug(title):
    """The bucket's name for a title, without .epub."""
    text = unicodedata.normalize("NFKD", title)
    text = "".join(c for c in text if not unicodedata.combining(c))
    text = text.lower().replace("'", "").replace("\u2019", "")
    text = re.sub(r"[^a-z0-9]+", "-", text).strip("-")
    return text


def check_book(path):
    """Returns '' when the file is a read-along EPUB, else why not."""
    try:
        with zipfile.ZipFile(path) as z:
            infos = z.infolist()
            if not infos or infos[0].filename != "mimetype":
                return "the first entry is not mimetype"
            if z.read("mimetype").strip() != b"application/epub+zip":
                return "mimetype does not say application/epub+zip"
            names = [i.filename.lower() for i in infos]
            if not any(n.endswith(".opf") for n in names):
                return "no package (.opf)"
            if not any(n.endswith(".smil") for n in names):
                return "no media overlays (.smil) - not a read-along book"
    except (zipfile.BadZipFile, OSError) as e:
        return "not a whole ZIP (%s)" % e
    return ""


def texts_of(folder):
    """Gutenberg numbers by slug of every "<title> (Gutenberg N).epub" in a folder."""
    ids = {}
    if folder and os.path.isdir(folder):
        for name in os.listdir(folder):
            m = NAME.match(name)
            if m:
                ids.setdefault(slug(m.group("title")), set()).add(int(m.group("id")))
    return ids


def find_books(folder, only, texts_folder):
    """The books of the folder: (key, path, size, title, id), and the files refused."""
    found, refused, held = [], [], []
    for name in sorted(os.listdir(folder)):
        path = os.path.join(folder, name)
        if not os.path.isfile(path) or not name.lower().endswith(".epub"):
            continue
        m = NAME.match(name)
        if not m:
            refused.append((name, "not named \"<title> (Gutenberg N).epub\""))
            continue
        title, gid = m.group("title"), int(m.group("id"))
        if only and only.lower() not in title.lower():
            continue
        if gid in LEFT_OUT:
            held.append((name, LEFT_OUT[gid]))
            continue
        why = check_book(path)
        if why:
            refused.append((name, why))
            continue
        found.append({"title": title, "id": gid, "path": path, "size": os.path.getsize(path),
                      "slug": slug(title)})
    # a title that names several books: -1, -2 ... by Gutenberg number, counted
    # among the texts downloaded and the books built (not only those built yet)
    parts = texts_of(texts_folder)
    for s, ids in texts_of(folder).items():
        parts.setdefault(s, set()).update(ids)
    for b in found:
        ids = sorted(parts.get(b["slug"], set()) | {b["id"]})
        n = ids.index(b["id"]) + 1
        b["key"] = b["slug"] + ("-%d" % n if len(ids) > 1 else "") + ".epub"
    found.sort(key=lambda b: b["key"])
    return found, refused, held


def read_list(source):
    """The library's list as it is now, from a file or the web."""
    if re.match(r"^https?://", source):
        req = urllib.request.Request(source, headers={"Cache-Control": "no-cache",
                                                      "User-Agent": "epubunum-r2_upload"})
        with urllib.request.urlopen(req, timeout=30) as r:
            data = json.loads(r.read().decode("utf-8"))
    else:
        with open(source, encoding="utf-8") as f:
            data = json.load(f)
    if not isinstance(data, dict) or not isinstance(data.get("books"), list):
        raise ValueError("no \"books\" list in it")
    return data


def merge_list(data, books):
    """The list with the books added or brought up to date; the others kept."""
    entries = [e for e in data["books"] if isinstance(e, dict) and e.get("path")]
    at = {e["path"]: i for i, e in enumerate(entries)}
    for b in books:
        entry = {"path": b["key"], "downloadable": "always", "streamable": True, "size": b["size"]}
        if b["key"] in at:
            entries[at[b["key"]]] = entry
        else:
            at[b["key"]] = len(entries)
            entries.append(entry)
    out = dict(data)
    out.setdefault("library", 1)
    out.setdefault("name", "Public")
    out["books"] = entries
    return out


def write_list(data, path):
    """library.json written one book a line (as the list on the web is)."""
    head = {k: v for k, v in data.items() if k != "books"}
    lines = ["{"]
    for k, v in head.items():
        lines.append("  %s: %s," % (json.dumps(k), json.dumps(v, ensure_ascii=False)))
    lines.append("  \"books\": [")
    rows = [json.dumps(e, ensure_ascii=False) for e in data["books"]]
    lines.append(",\n".join("    " + r for r in rows))
    lines.append("  ]")
    lines.append("}")
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines) + "\n")


def rclone(rclone_exe, args):
    """Runs rclone, its output straight to the console; True when it worked."""
    cmd = [rclone_exe] + args
    print("    > " + " ".join('"%s"' % a if " " in a else a for a in cmd), flush=True)
    return subprocess.call(cmd) == 0


def main():
    ap = argparse.ArgumentParser(description="Puts EpubBuilder's books into the public library on R2.")
    ap.add_argument("folder", help="the books' folder (PublicRead's download folder's output)")
    ap.add_argument("--upload", action="store_true", help="upload (without it: only look and say)")
    ap.add_argument("--only", default="", help="only the books whose title has this in it")
    ap.add_argument("--texts", default=None,
                    help="PublicRead's download folder, its texts (default: the folder above)")
    ap.add_argument("--list", default=LIST_URL, help="the list as it is now (default: the web's)")
    ap.add_argument("--remote", default=REMOTE, help="rclone's remote for R2 (default r2)")
    ap.add_argument("--bucket", default=BUCKET, help="the bucket (default librivox-library)")
    ap.add_argument("--rclone", default="rclone", help="rclone's program (default: on the path)")
    ap.add_argument("--concurrency", type=int, default=8, help="parts of one book sent at once (default 8)")
    a = ap.parse_args()

    if not os.path.isdir(a.folder):
        print("No such folder: %s" % a.folder)
        return 1
    texts = a.texts or os.path.dirname(os.path.abspath(a.folder.rstrip("\\/")))
    books, refused, held = find_books(a.folder, a.only, texts)
    total = sum(b["size"] for b in books)
    print("%d book(s), %.1f GB, in %s" % (len(books), total / 1e9, a.folder))
    for b in books:
        print("  %-48s %8.1f MB  <- %s" % (b["key"], b["size"] / 1e6, os.path.basename(b["path"])))
    for name, why in held:
        print("  HELD BACK  %s: %s" % (name, why))
    for name, why in refused:
        print("  REFUSED    %s: %s" % (name, why))

    try:
        current = read_list(a.list)
    except Exception as e:  # the list must be read: never drop what it has
        print("The list cannot be read from %s: %s" % (a.list, e))
        return 1
    merged = merge_list(current, books)
    list_path = os.path.join(a.folder, "library.json")
    write_list(merged, list_path)
    print("library.json: %d book(s) (%d before) - written to %s"
          % (len(merged["books"]), len(current["books"]), list_path))

    if not a.upload:
        print("Nothing uploaded (no --upload).")
        return 2 if refused else 0
    if not shutil.which(a.rclone):
        print("rclone not found (%s) - install it or give --rclone with its whole path." % a.rclone)
        return 1

    failed = []
    for n, b in enumerate(books, 1):
        print("[%d of %d] %s (%.1f MB)" % (n, len(books), b["key"], b["size"] / 1e6), flush=True)
        ok = rclone(a.rclone, ["copyto", b["path"], "%s:%s/%s" % (a.remote, a.bucket, b["key"]),
                               "--header-upload", "Content-Type: application/epub+zip",
                               "--s3-upload-concurrency", str(a.concurrency),
                               "--s3-chunk-size", "32M", "--stats-one-line", "-P"])
        if not ok:
            failed.append(b["key"])
    if failed:
        print("FAILED: %s - library.json NOT uploaded; run the same command again." % ", ".join(failed))
        return 2
    print("Every book is there; library.json last:", flush=True)
    if not rclone(a.rclone, ["copyto", list_path, "%s:%s/library.json" % (a.remote, a.bucket),
                             "--header-upload", "Content-Type: application/json",
                             "--header-upload", "Cache-Control: no-cache"]):
        print("FAILED: library.json - run the same command again.")
        return 2
    print("Done: %d book(s) uploaded or already there; the list has %d."
          % (len(books), len(merged["books"])))
    return 2 if refused else 0


if __name__ == "__main__":
    sys.exit(main())
