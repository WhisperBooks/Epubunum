# The Delphi book server: what zips 744 - 752 built

Sections 1a - 1i of notes/book-server.md until zip 753 (2026-12-08),
moved here whole when that note reached 60 KB: "book-server.md 1a" (to
1i) anywhere means this note. Each is one zip that built findings of
book-server.md's section 4 (22 - 30, found by setting BookManager's
server beside bookmanagerd, zip 743): what was found, what was changed,
what was not known until it was built, what to see. ALL NINE ARE BUILT
AND TESTED - the owner 2026-12-08 03:32: "I build and test
incrementally - all up to 753 are tested" (each as it came; he sends
"next" when a zip is right, a message when it is not). "NOT COMPILED",
"NO COMPILE" and "Not known until it is built" below are how each zip
stood WHEN IT WAS WRITTEN and are left as written; on which machines
he tested (the Mac; Windows for 750's, 748's and 747's Windows-only
lines?) he did not say. A number like 4.23 or 2c.10 is
book-server.md's.

### 1a. Zip 744 - what the library lists and serves (4.22 - 4.24)

The owner 2026-12-07 21:33, asked which of 4.22 - 4.30 to build (22 - 24
were offered first): "proceed". uLink.pas only; NOT COMPILED.

| # | Found (section 4's number) | Changed in zip 744 |
|---|---|---|
| 22 | /book and /slice opened the path AS SENT; MayGet had checked ExpandFileName of it. ".." is taken out of the one as text and walked by the system in the other - through a linked folder (4.9: followed on purpose) that led out of the library: `<library>/card/../Other.epub` | MayGet gives back the path it looked at (`AFull`) and asks FileExists of THAT; /book, /slice, their window and the size all use it (`Checked` in CommandGet). A path with a #0 in it is refused - found while this was written: the system reads a name to its first #0, ExtractFileExt the whole text, so `Notes.txt%00.epub` was an .epub to the check and Notes.txt to the file calls (as read; whether Indy lets a %00 through was not tried) |
| 23 | A link named x.epub in a library folder was listed and served as what it led to (BookManager.ini) | `LinkIsFileLink` (lstat): a FILE that is itself a link is not listed (BooksText) and not served (MayGet). A linked FOLDER is gone into as before. macOS, Linux, Android, iOS; WINDOWS NOT - see 4.23 |
| 24 | `._Title.epub` and the books of `.Trash-1000` were listed | A name that begins with a dot is not listed - a file's, and a folder's is not gone into - and not served (`LinkDotBelow`: no part of the path below the library folder). An OFFERED book is served from wherever it is, as before |

Files of zip 744: demos/common/uLink.pas, notes/Link-protocol.md (5),
this note, CLAUDE.md, archive/CLAUDE.025 + INDEX.md,
demos/common/uVersion.pas.

Not known until zip 744 is built and run:
- That it compiles: `lstat`, `_stat`, `S_IFMT` and `S_IFLNK` of
  Posix.SysStat (from memory - the unit is in uLink's uses already, for
  chmod); `Copy(...).Split([PathDelim])`; MayGet's new `out` parameter.
- TO SEE, the Mac's BookManager: its books listed and one played as
  before (a reader sends back the path /books gave - the same text made
  whole); a library on a linked folder still lists and plays; with
  `._x.epub` and `.hidden/y.epub` put into a library folder, neither in a
  reader's list; `ln -s <any file> <library>/z.epub` - not in the list.
- BEHAVIOUR THAT CHANGES: a book kept in a library as a LINK to the file
  (not a linked folder) is no longer listed on a Mac or Linux - copy it,
  or link its folder; books in a folder whose name begins with a dot,
  below a library folder, are no longer listed.

### 1b. Zip 745 - link 2's sessions (4.25)

The owner 2026-12-08 02:54: "next". uLink.pas only; NOT COMPILED. Whether
zip 744 compiled he has not said.

| # | Found (4.25) | Changed in zip 745 |
|---|---|---|
| a | /info with a paired id is anybody's to ask, and each took one of that id's four sessions, the oldest first - the one the reader was using | A session no call has used yet is counted apart (`TLinkSession.Proved`, `LINK_SESSIONS_PENDING` 4): NewSession pushes out only such ones. A session becomes one in use at its first call with a good proof; of those the newest 4 stay, as before |
| b | A call's nonce was looked for under one lock and kept under another: two copies of a call sent at once both passed | `SessionUse`: looked for and kept under the one lock, after the proof was good |
| c | SessionToken was called before the proof was checked and gave the session its time again there: a wrong proof kept a session alive | SessionToken only looks; the time, the nonce and "in use" are SessionUse's - a signed call's, and a /slice's with a good proof |

Nothing a caller sends or gets is changed (Link-protocol 12b says the
two counts). Files of zip 745: demos/common/uLink.pas,
notes/Link-protocol.md (12b), this note, CLAUDE.md, archive/CLAUDE.025 +
INDEX.md, demos/common/uVersion.pas.

TO SEE (any server of the link - BookManager on the Mac): a reader lists
and plays as before, a book playing for more than ten minutes goes on
(its /slice keeps the session in use), an upload from EpubReader still
arrives. And, with tools/test_link.py's means: forty
`/info?client=<the reader's id>&nonce=<32 hex>` while the reader lists -
the reader never sees "session gone".

### 1c. Zip 746 - a ticket counted before the site is asked (4.26), a range's N (4.30)

The owner 2026-12-08 02:59: "next". uLink.pas only; NOT COMPILED - nor
are 744 and 745 said to be.

| # | Found | Changed in zip 746 |
|---|---|---|
| 26 | The limit on tickets (5 a minute an address, 30 for all) was looked at before the site was asked and counted when it had answered: any number sent at once were all under it, and all asked | Counted where the limit is looked at, under the same lock; a GOOD ticket's count is taken back when the site has answered (not when the minute it was counted in is over). The nonce of a link 2 ticket is looked at before the count: what is not sent to the site counts for nothing |
| 30 | ParseByteRange took the N of `Range: bytes=-N` from the length before looking at it (the least Int64 wrapped round) | N first: none or below 1 is no range; the length or more is the whole |

What a caller can see of 26: of more than five tickets sent at one
moment from one address, those past the fifth get 429 at once - before,
all were asked. Files of zip 746: demos/common/uLink.pas,
notes/Link-protocol.md (2's table), this note, CLAUDE.md,
archive/CLAUDE.025 + INDEX.md, demos/common/uVersion.pas.

TO SEE: a reader paired through the account (Pair through my account /
the site's code) as before; a wrong ticket still answers 403 and the
sixth in a minute 429.

### 1d. Zip 747 - BookManager.ini written beside itself (4.28)

The owner 2026-12-08 03:08: "next" - asked which of 4.27 - 4.29, he did
not say; 4.27 puts a question in BookManager's window and waits for his
word, so 4.28. NOT COMPILED - nor are 744 - 746 said to be.

| # | Found (4.28) | Changed in zip 747 |
|---|---|---|
| a | TMemIniFile.UpdateFile wrote BookManager.ini over itself: a power cut in the middle left half a file - the tokens and the link site's key gone with the rest | uManager.SaveSettings writes `BookManager.ini.tmp` (made empty and made the owner's only FIRST, then written) and puts it in the file's place in one step - uLink.LinkReplaceFile: rename on POSIX, MoveFileEx (replace, write through) on Windows. A save that fails deletes the .tmp and says so, as before |

Files of zip 747: demos/BookManager/src/uManager.pas,
demos/common/uLink.pas (LinkReplaceFile), this note, CLAUDE.md,
archive/CLAUDE.025 + INDEX.md, demos/common/uVersion.pas.

Not known until it is built: TMemIniFile.Rename(name, False) then
UpdateFile writing to the new name; MoveFileEx's flags as Winapi.Windows
names them; System.SysUtils.RenameFile on a Mac taking the old file's
place (rename does); perhaps a hint H2443 for RenameFile's inline body
in uLink on POSIX (uDebugLog has Posix.Stdio in its uses for it).

TO SEE: a setting changed in BookManager (a library folder added, a
reader paired) is there after it is started again; no
`BookManager.ini.tmp` is left beside the file; on the Mac
`ls -l` shows the file `-rw-------`.

### 1e. Zip 748 - tokens, codes and nonces from the system's random source (4.29)

The owner 2026-12-08 03:10: "next". uLink.pas only; NOT COMPILED - nor
are 744 - 747 said to be: FIVE ZIPS, NO COMPILE.

| # | Found (4.29) | Changed in zip 748 |
|---|---|---|
| a | A pairing's token (/pair/confirm's, a link 1 ticket's) and the six digits of a pairing code came from TGUID.NewGuid, a nonce on Windows too: 122 random bits from a call that promises unique, not secret | `uLink.LinkRandom`: /dev/urandom on Linux, macOS, Android and iOS, BCryptGenRandom on Windows. LinkNonce, NewPairCode and the two tokens are made from it; a GUID's digits only where the system gives none. A token is 32 lower-case hex digits as before - nothing kept or sent changes its form |

Files of zip 748: demos/common/uLink.pas, notes/Link-protocol.md (12d),
this note, CLAUDE.md, archive/CLAUDE.025 + INDEX.md,
demos/common/uVersion.pas.

Not known until it is built: the declaration of BCryptGenRandom
(`external 'bcrypt.dll'`, from the C header - Windows only: on the Mac it
is not compiled at all); `@Result[0]` for its PByte.

TO SEE: a reader paired by its code and one paired through the account,
as before; the pairings made before still work (their tokens are not
touched).

### 1f. Zip 749 - BookManager's own window lists what the server lists (4.24)

The owner 2026-12-08 03:19: "next". uLink.pas and uManager.pas; NOT
COMPILED - SIX ZIPS NOW, NO COMPILE.

| # | Found (4.24) | Changed in zip 749 |
|---|---|---|
| a | The Library tab's count, the Reader tab's list of books and Send of a dropped folder walked the folders by themselves (TDirectory.GetFiles): `._Title.epub`, the books of `.Trash-1000` and a link named x.epub were counted, shown, sent and offered - an offer the server then refused | `uLink.LinkIsBookFile(top, file)`: an .epub, no dot name on the way from the folder, not itself a link (what /books and MayGet ask). uManager's CountLibrary, FillPhoneBooks and SendToPhone ask it; a dropped file that is none counts with the "other" files |

uRoute's walk of a dropped folder (books and audio for a device's
folders) skipped dot names already (its Hidden); its HasAudio looks at
audio files' extensions only and was left.

Files of zip 749: demos/common/uLink.pas,
demos/BookManager/src/uManager.pas, notes/ui-design.md (BookManager's
Library tab, 2 lines), this note, CLAUDE.md, archive/CLAUDE.025 +
INDEX.md, demos/common/uVersion.pas.

Not known until it is built: nothing new of the RTL's is used - a
second loop variable in FillPhoneBooks (F), and the three calls.

TO SEE: a library folder with `._x.epub` in it - the Library tab's
count is what a reader lists; the Reader tab does not show it.

### 1g. Zip 750 - a file's link on Windows (4.23); 4.27 decided

The owner 2026-12-08 03:23: "4.27 - No / 4.23 - Will build Windows".
uLink.pas only; NOT COMPILED - SEVEN ZIPS, NO COMPILE; this one's code
is Windows' alone (the Mac's build does not compile it).

| # | Found | Changed in zip 750 |
|---|---|---|
| a | 4.23: on Windows `LinkIsFileLink` answered False - a link named x.epub in a library folder was listed and served as what it led to | The file's own entry is read (`FindFirstFile`): a reparse point with a link's tag - A000000C a symbolic link, A0000003 a junction, A000001D WSL's - is no book: not listed, not served, not in the window's lists (`LinkIsBookFile`). OneDrive's files (other tags) stay books. An entry that cannot be read is no book |
| b | 4.27: the link site's 409 at register - nothing offers a new id | DECIDED, NO: BookManager's window asks nothing and takes no new id; AskSite says the site's words as before. (Read as: no question and no new id. If "no" meant "do not ask - take a new id", that is not built: it costs every pairing.) |

Files of zip 750: demos/common/uLink.pas, notes/Link-protocol.md (5),
this note, CLAUDE.md, archive/CLAUDE.025 + INDEX.md,
demos/common/uVersion.pas.

Not known until it is built ON WINDOWS: `TWin32FindData`,
`Winapi.Windows.FindFirstFile(PChar, Data)`, `dwReserved0`,
`FILE_ATTRIBUTE_REPARSE_POINT`, `INVALID_HANDLE_VALUE` - all Winapi.
Windows' as remembered; the nested IFDEF around the function's three
bodies.

TO SEE (Windows): the books listed as before - OneDrive's too, if the
library is there; `mklink x.epub <any file>` (an administrator's
prompt, or Developer Mode) in a library folder: x.epub is not in the
Library tab's count and not in a reader's list.

### 1h. Zip 751 - the settings file synced, a failed save tried again (4.28's rest)

The owner 2026-12-08 03:24: "next 3" - this, 4.29's rest (752), the
notes split (753). uLink.pas and uManager.pas; NOT COMPILED.

| # | Found (4.28) | Changed in zip 751 |
|---|---|---|
| a | A save that failed was said in the status line; the change stayed in the program and was lost at the next start - a reader paired meanwhile with it | Not taken back as bookmanagerd does (every routine that changes a setting would have to): `FUnsaved` - the two-second timer saves again every half minute until it can, the window's closing once more; the status line says so |
| b | The new file was not synced before it was put in place | `LinkReplaceFile` opens it and asks its bytes onto the disk first - fsync (`LinkFsync`, libc's, declared in uLink: Posix.Unistd has a `sleep` that would take Sleep's place there), Windows FlushFileBuffers. On a Mac fsync hands the bytes to the drive and does not wait for it (F_FULLFSYNC does; not asked) |

Not known until it is built: `_PU` and `libc` (Posix.Base, now used on
every POSIX system, not Android alone); `INVALID_HANDLE_VALUE` on POSIX
(System.SysUtils, as remembered); FileOpen's THandle cast to Integer.

TO SEE: a setting changed and kept over a restart, no
BookManager.ini.tmp left. The settings' folder made read-only for a
minute: the status line says "tries again", and once it is writable the
change is in the file.

### 1i. Zip 752 - the reader's own /slice key (4.29's rest)

EpubReader's uStreamBook only; NOT COMPILED. TWebSliceServer's key - K
of `http://127.0.0.1:<port>/slice?...&key=K`, made each run, what keeps
another program of the machine from reading a book through the reader -
was a GUID's digits; it is `LinkNonce` now (the system's random source,
zip 748; 32 hex digits as before). Link-protocol.md 10 says "K made
each run" and nothing of how: not changed. TO SEE: a web library's
audiobook plays in the reader as before.
