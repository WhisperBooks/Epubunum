# The book servers and the reader: the review of 2026-12-05 - what was changed, what is open

Section 5 is the READER's side (EpubReader - zip 660), section 6 what is
open there. Two programs serve books over the link
(`notes/Link-protocol.md`):

- **BookManager**, the Delphi program: `TLinkServer` in
  `demos/common/uLink.pas` (EpubBuilder and a phone's EpubReader run the
  same class), wired up in `demos/BookManager/src/uManager.pas`.
- **bookmanagerd**, the headless one in Free Pascal: the repository
  fpcBookManager (`server/uServer.pas` and the units beside it).

The owner asked for a code review of each on 2026-12-05 (00:26 the fpc
server, 00:52 the Delphi one) and then for the fixes. This note is the
list: every finding, what was changed for it, and what is still open.
Keep it in step: a finding closed moves from "Open" to its section with
the zip or delivery that closed it. Only its part not closed stays under
"Open", saying that the rest was closed and where. A finding closed and
then found open again is RE-OPENED: it goes back under "Open" marked
"RE-OPENED in <zip>" with WHY - what was seen or read that shows it open
(the owner 2026-12-05 10:26: "anything that was earlier closed but that is
now open again has been re-opened ... a reason would be nice"). A finding
under "Open" with no such mark was never closed.

READ BY EYE, NOTHING RUN: no finding here was reproduced, and no fix was
compiled where it was written. "Seen" is said where the owner's compiler
or a run has shown something.

THE TWO SERVERS SET SIDE BY SIDE AGAIN, 2026-12-07 (zip 743; the owner
21:17, of fpcBookManager's delivery 29: "built - check how this compares
with BookManager ... and update it's notes on this"): bookmanagerd as its
deliveries 26, 28 and 29 left it (2a - 2c), against uLink's TLinkServer
and uManager as they are at zip 742 (commit 8c685a5) - the server half
of uLink.pas read again line by line, uManager's SaveSettings, AskSite
and its token routines; NOT read again: uLink's client half, the rest of
uManager. Section 3 is the table; what bookmanagerd mended in 28 and 29
and the Delphi server still has is 4.22 - 4.30; what the Delphi server
has and bookmanagerd lacks is 4.31 - 4.33. No code in zip 743. ZIP 744
is the first of them built: 4.22 - 4.24 (section 1a); ZIP 745: 4.25 (1b);
ZIP 746: 4.26 and 4.30 (1c); ZIP 747: 4.28 (1d); ZIP 748: 4.29 (1e);
ZIP 749: 4.24 (1f); ZIP 750: 4.23 on Windows, and 4.27 DECIDED - NO
(1g); ZIP 751: 4.28's rest (1h); ZIP 752: 4.29's rest (1i).
ALL OF 744 - 753 BUILT AND TESTED BY THE OWNER (2026-12-08 03:32).
fpcBookManager's delivery 30 (4.31, 4.32) he pushed as delivered the
same night (2d).

## 1. The Delphi server - EpubUnum zip 659

Reviewed at commit eca6598 (zip 658): the server half of uLink.pas, and
uManager's StartServer, ServeSettings, the pairing handlers,
ManagerTicketCheck and SaveSettings. NOT read: uLink's client half, the
rest of uManager, uTransfers, uRoute. Zip 659 is NOT COMPILED.

| # | Found | Changed in zip 659 |
|---|---|---|
| 1 | `/book?offset=N` without a length set the file's position and gave the file to Indy with Content-Length size - N. Indy sends a response stream from its first byte whatever its position (its IOHandler.Write - FROM MEMORY, Indy's source is not in the repository): the caller got the book's FIRST size - N bytes. `TLinkClient.Download` takes a `.part` up again exactly so, and its size check passes | /book from an offset answers with a `TLinkWindowStream` that begins at N, as /slice does. Right whichever way Indy turns out to be |
| 2 | The caller names the id its pairing is kept under (`client`), unchecked: a line break or an `=` in it made lines of its own in the token list (ServeSettings goes through `Lines.Text`) - a second token of the caller's choosing | `SafeClient`: one line, 80 characters, `=` becomes `_`, in /pair, /pair/confirm and /pair/ticket. THAT A CALLER CAN NAME ANOTHER DEVICE'S ID is open (4.1) |
| 3 | `X-Link-Client` is URL-decoded (a `%0D%0A` is a line break) and written to BookManager.ini under PairedNames: a paired reader could write lines into the settings file | `LinkTidy` (new, in uLink's interface): one line, 80 characters. Also on the address in OnRequest's line |
| 4 | Without a token anybody on the network could: open a modal box for every /pair (OnPairCode fired even while a code was good); fill the main thread's queue (OnRequest queues a line for every call); make Indy keep a body of any size in memory (a POST that is no upload got no stream of its own); hold connections without end | OnPairCode for a new code, and for a code still good at most every 10 s (LINK_PAIR_SHOW_MS); BookManager opens one box at a time (FPairBoxOpen). At most 200 OnRequest lines wait (LINK_QUEUE_MOST, a counter of the unit - the queued line touches no server). `TLinkSmallStream` for every body that is no upload: 64 KiB kept, the rest dropped, never sized ahead. MaxConnections 100, ReadTimeout 2 minutes |
| 5 | /books walked every library folder for every call (`TDirectory.GetFiles`, all sub folders): one folder that may not be read, or a file gone meanwhile, and the answer was 500 - no books at all | `TLinkServer.BooksText`: the "books" array kept for 15 s (LINK_BOOKS_MS), one walk at a time, a walk begun before SetFolders not kept; a folder or file that cannot be read is left out; 32 levels deep at most. "offers" is made for each call as before |
| 6 | /slice: `Offset + RangeLen > Size` - two numbers of a caller added before they are checked; a huge offset wrapped round and passed (nothing leaked: reads past the end give nothing) | `(Offset > Size) or (RangeLen > Size - Offset)` |
| 7 | /slice's `type` went into Content-Type as it came (a decoded line break: headers of the caller's own, in its own answer) | `SafeType`: a type's own characters, else audio/mp4 |
| 8 | Pairing could be locked out by anybody: the wait after five wrong codes only ever doubled (FPairBurnt, until a pairing worked); five tickets of anything a minute - an empty one too - refused everybody's | The doubling is forgotten an hour after the last wait ended. A ticket that is not 64 characters is 403 at once and not counted; refused tickets are counted by address (5 a minute) and for all (LINK_TICKET_TRIES_ALL, 30). STILL: five wrong codes make a wait (4.4) |
| 9 | The code compared with `<>`; BookManager.ini (tokens, the link site's key) written with the rights any file gets; the server on every address, plain HTTP | `SameSecret` for the code. `LinkPrivateFile` (new, uLink's interface): 0600 on POSIX after each save. The rest is the link's design (4.2) |

Files of zip 659: demos/common/uLink.pas, demos/BookManager/src/
uManager.pas, notes/Link-protocol.md (section 5, the call table, a new
5a), notes/ui-design.md (9.5: one pairing box), this note, CLAUDE.md,
archive/CLAUDE.022 + INDEX.md, demos/common/uVersion.pas.

What holds, as read: MayGet (only an .epub under an output folder, or one
offered to that caller); uploads off in BookManager (no folders) and
SafeName / SafeDir / the extension check where they are on; uLinkSite's
THTTPClient (the platform checks the certificate); events copied before
they are queued.

### Not known until zip 659 is built and run

- SEEN 2026-12-05 10:40: BookManager COMPILES on Windows (Win64) with 659
  - one hint, H2077 'Good' in /pair/ticket, cleared in zip 663.
- SEEN 2026-12-05 10:45 - 11:18: BookManager 0.0.663 COMPILES AND RUNS on
  the Mac (its log: the Mac's and the Pi's announcements heard at once;
  /books every 20 s); the Steam Deck's reader 0.0.656 (before 659 / 660)
  lists and PLAYS from both servers (the Mac's 663, the Pi's bookmanagerd
  25); then the Deck on 0.0.663 (660's client): "Everything works" -
  both servers, a download (Ender's Shadow; its "Cached" mark was a UI
  fault of its own, ui-design.md 3.6 - zip 664). Not yet seen:
  EpubBuilder built; Linux / Windows readers on 660.
- That it compiles (the rest of this list, until each is seen): `TLinkSmallStream` (as TLinkGrowStream is written),
  the nested procedures of BooksText, `Posix.SysStat` in uLink's uses
  (chmod, S_IRUSR, S_IWUSR), `TInterlocked` on a unit's variable,
  `FHttp.MaxConnections`.
- Finding 1 itself. TO SEE on a build BEFORE 659:
  `curl -H "X-Link-Token: T" "http://HOST:47821/book?path=P&offset=100"`
  against the file from its byte 100 on. If they were the same, Indy
  kept the position and 1 was never a fault - the window is right too.
- That a reader's own POSTs still work with 64 KiB of body kept (every
  call of the protocol has its values in the address; a reader that sent
  them as a form is still read up to that size).
- That 2 minutes without a byte never cuts a real upload (a phone on
  bad Wi-Fi), and 100 connections are enough (a player opens one a seek).
- The 15 s: a book put into a library folder shows up to 15 s later in
  a reader (they ask every 20 s).

### 1a - 1i. Zips 744 - 752: what was built of 4.22 - 4.30

MOVED in zip 753 to notes/book-server-built.md, whole and with their
letters. 1a zip 744 (4.22 - 4.24: what is listed and served), 1b 745
(4.25: sessions), 1c 746 (4.26, 4.30: a ticket counted first; a range's
N), 1d 747 (4.28: the settings file in one step), 1e 748 (4.29: the
system's random source), 1f 749 (4.24: the window's lists), 1g 750 (4.23
on Windows; 4.27 decided, no), 1h 751 (4.28's rest), 1i 752 (4.29's
rest). ALL BUILT AND TESTED - the owner 2026-12-08 03:32: "I build and
test incrementally - all up to 753 are tested".

## 2. The Free Pascal server - fpcBookManager deliveries 24 and 25

Reviewed at its commit 858bafd (delivery 23), all of server/ and common/
line by line, the admin form skimmed. Delivery 24 holds the fixes, 25 the
first compiler error of 24.

| # | Found | Changed (delivery 24) |
|---|---|---|
| 1 | The link site's HTTPS certificate was never checked (FPC 3.2.2's client checks none) - and /pair/ticket takes the role admin from the site's answer: whoever can stand between the server and the site gets an admin token | `uLinkSite.SitePost`. Windows: WinHTTP (declared in the unit) in place of fphttpclient + OpenSSL - no DLLs beside the programs any more. Unix: `TSiteSocket` checks after the handshake and before the request goes - X509_verify_cert with the system's authorities, X509_check_host - looked up in the libraries the openssl unit loaded |
| 2 | The settings were saved by delete-then-rename: a power cut between the two left no file, and the next start made a new server (new id, no pairings, no key) | One rename (Unix rename, Windows MoveFileExW); a `.tmp` beside no file is taken at start |
| 3 | `JInt` took any JSON number with AsInt64: `"port":1e30` in ONE datagram raises a floating point error on x86, and nothing in TReaders' thread caught it - no reader could be paired by its code until a restart | JInt never raises (whole numbers that fit, else the default); the thread's loop has its own try / except; ListenForPeers goes through ParseAnnouncement |
| 4 | A reader heard was replaced by any later announcement of the same id, host and port too: another device saying a reader's id between "Ask it to pair" and "Pair" got the code, and its token was kept | The code goes only to the host and port that were asked, within 5 minutes; an id from another address is not taken while the first is heard; goodbyes only from that address; 64 readers at most; a reader's token of 16 characters at least |
| 5 | /admin/status made the folders be walked whenever the list was 15 s old - and the admin program asks every 2 s, waiting 4 | `TLibrary.Totals` answers at once; a list older than 60 s is made again in a thread. A walk the folders were set under is not kept |
| 6 | The message naming the service's user never came: the program's own variable ServiceUser hid uService's function | `uService.ServiceUser` |
| 7 | Any answer of the site at start but "not reached" set "no account" and kept it - a 500, a 429, a page of some network's own | Only the site's 401 / 403 |
| 8 | The lock-outs of 1.8 above | A ticket not 64 long is not counted; per address 5, for all 30; the doubling forgotten after an hour; a CHANGE of codePairing (the admin program's box, `--code-pairing`) ends the code and the wait - the owner's way out; /pair/confirm refused while it is off |
| 9 | Tokens and codes from CreateGUID: the system's random source on Windows and Linux, but probably Random's on macOS / BSD with FPC 3.2.2 | Unix: /dev/urandom |
| 10 | The settings' temp file was written with the rights any file gets and made 0600 after | Made 0600, synced to the disk, then renamed |
| 11 | Announcement names untidied into the log and the pairings; `token=` in the address taken for /admin/ too; a walk already going when the folders change kept as fresh; a reader's token of any length | Tidy (now uLinkCommon's) on announcements; /admin/ reads X-Link-Token only; the walk's generation; 16 characters. NOT changed: /book with an offset past the end answers from 0 - the link as the Delphi server speaks it (X-Link-Offset says so) |

Delivery 25: `fpFsync` is not in FPC 3.2.2's BaseUnix (the owner's Pi,
00:46: uSettings.pas(405,7)) - the C library's fsync declared in the unit.

SEEN (the Pi, FPC 3.2.2 aarch64, 2026-12-05 00:46): delivery 24's
uVersion, uLinkCommon, uLinkSite and uNet COMPILE - so on Linux the names
the certificate check took from memory exist. Not seen: the rest of 24
and 25 compiled; anything of them run; any of it on Windows (WinHTTP,
MoveFileExW).

### 2a. Delivery 26 - link 2 (2026-12-06)

`notes/Link-protocol.md` 12a - 12c in bookmanagerd: its own SHA-256 and
HMAC (common/uSha256.pas - FPC 3.2.2 has HMAC for MD5 and SHA-1 only),
checked against the note's test vectors at every start ("LINK 2 IS OFF"
and link 1 only when they fail; server/linktest.lpr runs the same
alone); /info's proof bound to the connection's own address, sessions,
signed calls and /slice addresses, a ticket with a nonce answered by a
proof. SEEN WORKING 2026-12-06 16:54 on the Pi (the reader 0.0.695
paired again by ticket and read its books) - and with it finding 1 of
section 2, as the code is read: that pairing asked check.php, and every
call to the site goes through the certificate check - so its good path
ran on Linux (a certificate that must be REFUSED has not been tried -
4.18).

### 2b. Delivery 28 - a second review (2026-12-07)

Reviewed at its delivery 27, by another session; this table is from its
CLAUDE.md, not from that review's own notes.

| # | Found | Changed (delivery 28) |
|---|---|---|
| 1 | THE ADMIN PROGRAM SENT ITS TOKEN - AND A TICKET - TO WHATEVER ANSWERED at the address with the server's id (6.1 and 6.2 of this note, in the admin program); and /pair/ticket WITHOUT a nonce answered a token, so a BookManagerAdmin ticket handed on by a stranger made the stranger an admin | The admin program speaks link 2: the server proves the pairing first (the proof checked against the address called), every /admin/ call is signed, a ticket goes with a nonce, the admin token is PROVED and never sent (`POST /admin/adopt`). The server refuses a BookManagerAdmin ticket without a nonce; a reader's of link 1 still gets its token (12d) |
| 2 | Anybody's /info with a paired id took one of that caller's four sessions: four a second kept the reader out | Sessions no call has used are counted apart (SESSIONS_PENDING 4): they never push out one in use |
| 3 | A call's nonce was looked for and kept in two steps: two copies of a call sent at once both passed | One lock (SessionUse) |
| 4 | Tickets were counted after the site had answered: any number sent at once were all asked | Counted before the site is asked, taken back when the ticket was good |
| 5 | fphttpserver took a body of any Content-Length into memory (it allocates it - up to 2 GB) and waited for a caller for ever (4.12) | A body over 1 MB is refused before it is read; 30 s without a byte ends a request being READ (an answer being written is not timed - a paused player holds it). Any number of connections: still (4.12) |
| 6 | The command line's token went to whatever answered /info with the server's id on 127.0.0.1 (4.14) | `/info?control=N`: an answer only the server can make (HMAC with the command line's token, bound to the port) before the token goes; else nothing is sent, and said |
| 7 | A LINK IN A BOOK FOLDER WAS SERVED AS WHAT IT LED TO: one named x.epub to the settings file gave every token to any paired reader. And FPC's FindFirst on Unix follows a link unless faSymLink is asked for, so "a link to a folder is not followed" never worked there | No part of a path below a book folder may be a link (the folder itself may); the walk asks for links and leaves them out. Windows: a reparse point is a link only by its tag (OneDrive's are not) |
| 8 | A name cut at 80 BYTES could end in half a UTF-8 character: an announcement Swift's JSON refuses whole | Cut at a character |
| 9 | The 500's clean-up freed the answer's stream twice; the settings were renamed into place on Windows before their bytes were on the disk; two activations at once made the second one's register a 409 - and that a new id (4.13); the admin program's .ini readable by anybody on Unix | The setter alone; FlushFileBuffers; one activation at a time; 0600 / 0700 |

### 2c. Delivery 29 - a third review (2026-12-07)

Reviewed at delivery 28 (its commit 63745b6), every line of server/,
common/ and admin/, against FPC 3.2.2's own source (fphttpserver,
httpdefs, fphttpclient, uriparser, the RTL's threads and file search).

| # | Found | Changed (delivery 29) |
|---|---|---|
| 1 | ANYBODY COULD FILL THE TEMP FOLDER: fphttpserver takes a body apart before OnRequest (httpdefs InitPostVars) and writes each file of a multipart form to the temp folder - and nothing in FPC 3.2.2 ever deletes it. A megabyte a call, no token, any path | A `multipart/` body is refused before a byte is read; what such a form left is deleted at each call should one come in another way |
| 2 | A first activation whose answer was lost made the second one's register a 409 - and the 409 made a NEW ID and dropped every pairing, unasked (4.13) | It stops and says so (409 from /admin/site/activate); only `--activate KEY --new-id`, or the admin program's Yes, makes the new id |
| 3 | After `--port` the command line looked for the running server from the NEW first port, did not find it, said "not running" and changed the settings file behind its back | The settings keep the port listened on ("listening"); it is looked at first - the proof of 2b.6 still decides |
| 4 | SIGPIPE was never ignored: fphttpserver asks for no signal on Linux and FreeBSD only, fphttpclient and OpenSSL nowhere. On macOS a player hanging up in a book ended the server; started by hand on Linux a reader or the link site could (systemd ignores it for its services) | Ignored at the program's start |
| 5 | A reader asked to pair - anything that announced itself as one - could answer without end, or a megabyte of "[": fpjson's parser calls itself a level, the thread's stack ended and the program with it. The admin program asks /info of whatever is at an address the same way | Answers are read to a size and no further (64 kB a reader's, 4 MB the others); a JSON text nested deeper than 64 is not parsed |
| 6 | The admin program threw its kept pairing away on "paired":false - the word of whatever answers at the address, before any proof | Kept; a kept token is offered as an admin token once, and only when it is not a pairing's |
| 7 | The admin program gave every call 4 s - less than the server gives a reader (5 s + 5 s) or the link site (15 s + 15 s a call): "not reached" of a server that then did what it was asked (4.16 is the rest) | 12 s for the calls that ask a reader, 60 s for those that ask the site |
| 8 | /book and /slice checked ExpandFileName(path) and opened the path AS SENT - not the same text ("~", a backslash and ".." are taken apart on the way) | The path that was checked is the one opened |
| 9 | A pairing by code could be kept under any id the caller named (/pair/confirm's `client`, a reader's announced id) - an ADMIN's too, whose right to manage was gone with it (4.1 with roles) | Never under an id that is paired as admin, nor the two ids of the tokens that are no pairings |
| 10 | A setting that could not be written (a full disk) stayed changed in memory: gone at the next start | Taken back, and the call fails |
| 11 | `POST /admin/token` without `new=` took the admin token away; `._Title.epub` (a Mac's, on a USB drive) and the books in `.Trash-1000` were listed; two threads started inside their own constructor with FreeOnTerminate; the Bonjour destructor took a late answer of the registration for the deregistration's; "port":1e30 and `Range: bytes=-N` not checked before they were used; /pair, /pair/confirm, /admin/adopt and announcements each logged a line a call - the 1000 lines kept were anybody's to push out; a console that took nothing (text marked in a Windows console window) held every thread that logged; the proof of a signed /admin/ call did not cover its body; tokens and codes from a GUID on Windows; --show / --status made a settings file where there was none | new=1 or new=0, else 400; a name that begins with a dot is neither listed nor served; the threads are started by Free Pascal once they are whole; both answers waited for; checked first; 20 lines a minute for callers without a pairing, /pair once a code; the console written by a thread of its own; `body=<SHA-256>` in the signed address (a server of 29 takes a settings change only from an admin program of 29); BCryptGenRandom; none made |

SEEN 2026-12-07 21:17, the owner: "built" - delivery 29, and 28 under
it, compile; 21:33, asked where: "BookManager was running on Windows but
is now MacARM, fpc is on Pi5". So: bookmanagerd 29 COMPILES ON THE PI 5
(FPC 3.2.2 there). NOT SAID: the admin program (Lazarus), Windows at
all, and what was run after - ASK before anything of 2b or 2c is called
seen. The Delphi BookManager now runs on the Mac (Apple silicon).

### 2d. Delivery 30 - what 4.31 and 4.32 asked (2026-12-08; PUSHED AS DELIVERED - b112a72)

Its /pair and /pair/confirm read `id` (a UUID) and keep the pairing
under it - the first of: /pair/confirm's id=, its client= when that is
an id (a reader's, 6a), the id /pair was given, client=. One step more
than uLink's server, which takes /pair's id only: a code asked for by
one program and typed into another is kept under the one that typed it.
uNet's two sockets on UDP 47820 set SO_REUSEPORT under `darwin` (not
built for macOS). The owner pushed it unchanged at 03:24 (b112a72) and
said at 03:32 that he builds and tests each thing as it comes: TAKEN AS
BUILT ON THE PI - 4.31 closed, Link-protocol.md 5's /pair row put right
(zip 754). What he SAW of it (a Delphi reader paired by the code, kept
under its id) he has not said; 4.32 is in the code and bookmanagerd is
not built for macOS.

## 3. Where the two servers differ now

As read 2026-12-07: BookManager at zip 742 - the rows that zips 744 to
750 changed say so - and bookmanagerd at its delivery 29. "Open" numbers are
section 4's.

| | BookManager (zips 742, 744 - 751) | bookmanagerd (delivery 29) |
|---|---|---|
| What it is | a window (Windows, macOS, Linux): codes and boxes on its own screen | no screen: its admin program on another computer, its command line (which reaches the running server), a systemd service |
| Link 2 (Link-protocol 12a - 12c) | yes (zips 690 - 698); its own calls to a reader and to Creator proved and signed too | yes (26); its own calls to a reader are the two pairing calls, which carry no token; the admin program proves the server and signs (28), a body named in the address (29) |
| Link 1's token | still taken (12d) | still taken; a BookManagerAdmin ticket only with a nonce (28) |
| A pairing by a ticket is kept under | link 2: the install id the SITE names; link 1: what the caller says (`client`) - 4.1 | the install id the site names, always |
| A pairing by the code is kept under | the `id` /pair gave (zip 697), else the `client` name | `client` (a reader's id, Link-protocol 6a); /pair's `id` is NOT READ - 4.31 |
| Roles | none: a pairing may call everything (4.3) | reader / admin; a reader's pairing never takes an admin's id (29) |
| A caller's sessions | 4 in use, and 4 no call has used yet, apart (zip 745) | the same (28) |
| A call's nonce | looked for and kept in one step (zip 745) | one step (28) |
| "books" kept for | 15 s | 15 s; the admin program's count from a list up to 60 s old |
| Sub folders, links | 32 deep; a linked folder followed (4.9); a file that is a link neither listed nor served (zip 744; Windows zip 750) | 24 deep; no link below a book folder, listed or served (28) |
| A name that begins with a dot | neither listed nor served (zip 744), nor in its own window's lists (zip 749) | neither (29) |
| The path opened for /book and /slice | the one that was checked (zip 744) | the one that was checked (29) |
| Offers, /taken, books sent to a device, Creator | yes | none: /taken says ok false, /upload 507 |
| A body | 64 KiB kept, the rest dropped; an upload to its .part | over 1 MB refused unread (28); a multipart form refused unread (29); only /admin/config has one |
| Connections, a silent caller | 100; 2 minutes | no limit (4.12); 30 s while a request is read (28) |
| A ticket is counted | before the site is asked, taken back when good (zip 746) | the same (28) |
| The owner's way out of a code wait | none (it ends by itself - 4.4) | codePairing off and on |
| A code asked for | a box on its screen, again at most every 10 s | in /admin/status, for the admin program to show; logged once a code (29) |
| Lines a caller without a pairing causes | 200 waiting for the window at most | 20 a minute (29); the console written by its own thread |
| The link site's certificate | checked by the platform | checked since delivery 24 (Linux: seen, 2a) |
| The site's 409 at register (it knows the id, the key is lost) | said; nothing changes and nothing offers a way on - the owner's choice (1g) | said; a new id only when asked for (`--new-id`, the admin program's Yes - 29) |
| The settings file | written beside itself, 0600 from its making, put in place in one step (zip 747); synced first, and a save that fails is said and tried again every half minute (zip 751) | written beside itself, 0600 from its making, synced, one rename (24, 28); a change that cannot be written is taken back (29) |
| Tokens and codes come from | /dev/urandom; Windows BCryptGenRandom (zip 748) | the same (24, 29) |
| A token sent (link 1) is compared | TStringList.IndexOfName (4.7) | in constant time, each pairing in turn |
| Announcements go to | 255.255.255.255, every local network's own broadcast, the direct addresses | 255.255.255.255, the main address's network taken as a /24, the direct addresses - 4.33 |
| UDP 47820 beside another listener | SO_REUSEADDR, and SO_REUSEPORT on a Mac (zip 739) | SO_REUSEADDR only: on a Mac it could not listen beside a reader or BookManager - 4.32 |
| Bonjour | Windows (dnsapi.dll) | Windows (uBonjour's TBonjourAdvert ported); Linux by an Avahi file it prints (`--avahi`) |
| Answers it reads from a reader | 32 MiB, /info 64 KiB (zip 660) | 64 kB; JSON nested 64 deep at most (29) |
| /book from an offset past the end | from 0 (X-Link-Offset says so) | the same, on purpose (section 2, row 11) |
| A 500 | the exception's text (4.8) | the same |

The same in both, read again: the pairing code's rules (one code while it
is good, five wrong codes end it, the wait doubled to an hour and
forgotten an hour after), a ticket of 64 characters or 403 uncounted, 5 a
minute an address and 30 for all, /slice's window and its checks,
`Connection: close`, link 2's texts and test vectors, a name made one
line of 80 characters.

## 4. Open - recommendations not done

### The Delphi server

1. A CALLER CAN PAIR UNDER ANOTHER DEVICE'S ID (finding 2's other half):
   ServerPaired does `FTokens.Values[AId] := AToken` with the id the
   caller sent, and BookManager's own tokens for a builder or a phone are
   in the same list - the pairing of that id is replaced. It needs a
   pairing that works (the code from the screen, or a ticket of the same
   account), so it is the owner's own devices that could. THE CURE for a
   ticket: keep the pairing under the install id the site names, as
   bookmanagerd does - BookManager's own site id is its link id
   (`FSiteId := LinkSiteId(FManagerId)`); whether that is so in every
   reader (EpubReader, ReaderTVOS, ReaderVega) has to be read first, and
   it is a change to the link. For the code there is no second word to
   check the id against; a pairing made from BookManager's own side
   could at least not be replaced from outside.
   DECIDED 2026-12-05 for a ticket: `notes/Link-protocol.md` 12c keeps
   the pairing under the id the site names. BUILT IN ZIP 695 for a link 2
   caller (the Delphi reader, BookManager -> Creator); a link 1 caller
   (ReaderTVOS, ReaderVega until updated) is still kept under the
   `client` it names - open until link 1 is turned off. The code's half:
   open, as said.
2. PLAIN HTTP ON EVERY ADDRESS: tokens (the one in a /slice address too),
   tickets and books are readable and replayable by whoever is on the
   network - a shared or public Wi-Fi as much as the home. The link's
   design; a list of networks or addresses BookManager serves on would
   be the small step. DECIDED 2026-12-05, the token's half:
   `notes/Link-protocol.md` 12b - the token is never sent, calls carry
   proofs that cannot be used again. The books themselves stay readable
   (no encryption). BUILT IN ZIP 692 for the Delphi servers and the
   Delphi reader's calls to BookManager (not compiled); still open:
   BookManager's calls to a reader, bookmanagerd, the TV readers, the
   6-digit code's /pair/confirm (12b: left so), the list of networks.
3. NO ROLES: every paired program may call everything of the server it
   paired with - on EpubBuilder and a phone that is /upload, /log and
   /status too. bookmanagerd has reader / admin.
4. FIVE WRONG CODES STILL MAKE A WAIT, by anybody: BookManager has no
   way out of it but waiting (RefusePair ends a code, not a wait). A
   button, or the wait counted by address as the tickets are.
5. EpubBuilder clears no old .part files at its start (the reader does -
   DropPartFiles). The rest of this finding - uploads past `X-Link-Size`,
   the .part a broken connection left - was closed in zip 660 (section 5,
   row 10); this part never was.
6. BOOKS FETCHED WITH A DOWNLOAD TAKEN UP AGAIN before zip 660 may be the
   wrong bytes at the right size (finding 1, if Indy is as remembered):
   from 660 the client checks what two tries made (section 5, row 4).
   Books already on a device are not looked at again - one that will not
   open: delete it and download it anew.
7. Tokens are looked up with TStringList.IndexOfName (no case, the
   system's comparing) and kept as they are in BookManager.ini. A
   dictionary of exact tokens; on Windows nothing guards the file but
   the user's folder.
8. A 500 answers with the exception's text (a path of the server's, now
   and then).
9. BooksText follows links and Windows reparse points as before - on
   purpose (a library in a OneDrive folder, a linked SD card): a loop of
   links lists its books up to 32 times.
10. NOT TRACED: what a line written into BookManager.ini before 659
    (finding 3) does when it is read again; a BookManager.ini that was
    never touched by a stranger has none.

### The Free Pascal server

11. A device that relays BOTH calls (the reader's /pair and
    /pair/confirm) still gets between the server and a reader that shows
    a code: plain HTTP, nothing of the reader's is checked (2 above).
12. fphttpserver takes ANY NUMBER OF CONNECTIONS, a thread each, and a
    header line of any length; an answer being written is never timed
    out. The rest of this finding was closed in delivery 28 (2b.5: a
    body over 1 MB refused unread, 30 s for a request being read) and 29
    (2c.1: a multipart body refused unread).
13. (Closed in delivery 29 - 2c.2: the site's 409 on Register no longer
    makes a new id unasked. Delivery 28 had closed the two activations
    at once that led to it - 2b.9.)
14. (Closed in delivery 28 - 2b.6: the command line sends its token only
    to a server that has proved it is the server.)
15. Two listeners on UDP 47820 of one computer (the admin program's
    Find beside the server): a reader's unicast announcement reaches one
    of them only.
16. The admin program calls from its window's thread: 4 s a call - and
    since delivery 29 (2c.7) 12 s for a call that makes the server ask a
    reader, 60 s for one that makes it ask the link site. The window
    waits that long; a thread for the calls is the cure.
17. No tests: UrlDecode, QueryValue, ParseByteRange, CleanId, JInt,
    SplitSite and MayGet are small and guard what callers send - fpcunit.
    (server/linktest.lpr, delivery 26, checks the hashes only.) And no
    build but the owner's: deliveries 28 and 29 were two reviews' fixes
    on top of each other before either met a compiler - a job that
    builds both programs and runs linktest at every push was offered
    with 29, not answered.
18. The certificate check: its good path ran on Linux (2a, read from the
    code, not said by the owner). NOT SEEN: a certificate REFUSED - with
    "siteUrl" a host whose certificate is its own or another's
    (badssl.com has both) the call says "the link site was not trusted:
    ..."; Windows (WinHTTP) at all; macOS. A test site named by its
    address in digits is refused (a name is checked).
19. READER_TOKEN_LEAST (16) is a guess at what readers send: a reader
    that paired before and now gets "no token ... or one too short"
    says it was wrong.
20. "Pair" without "Ask it to pair" first (or after the server was
    started again in between) is refused now: say so in the admin
    program's own words if the owner trips over it.

### Both

21. One server of the link in two languages has drifted twice in a
    week (Connection: close; the window stream): `tools/test_link.py`
    run against BOTH - /book from an offset, /slice's edges, a body of
    1 MB on /pair, a line break in `client` - would have shown findings
    1, 4 and 6 of section 1. A THIRD AND A FOURTH TIME by 2026-12-07:
    zip 697's `id` in /pair never reached bookmanagerd (31), and what
    its deliveries 28 and 29 mended never reached uLink (22 - 30; zip 744
took 22 - 24 over, zip 745 took 25). To
    the test's list: a path with ".." through a linked folder, a link
    named x.epub, `._x.epub`, two copies of one signed call at once,
    forty /info calls with a paired id while that reader lists,
    /pair?client=NAME&id=ID then /info?client=ID.

### Found by setting the two side by side (2026-12-07, zip 743) - the Delphi server

What bookmanagerd mended in its deliveries 28 and 29 (2b, 2c) and
TLinkServer still has, read in uLink.pas at zip 742. Zip 743 changed
nothing: each is the owner's to choose, and a change to uLink is built
and run on every program that has it. ZIP 744 BUILT 22 - 24 (1a), ZIP
745 BUILT 25 (1b), ZIP 746 BUILT 26 AND 30 (1c), ZIP 747 BUILT 28 (1d),
ZIP 748 BUILT 29 (1e), ZIP 749 BUILT 24 (1f), ZIP 750 BUILT 23 (1g),
ZIP 751 THE REST OF 28 (1h), ZIP 752 THE REST OF 29 (1i); 27 is
decided - no. NOTHING OF 22 - 30 IS LEFT TO BUILD.

22. (Closed in zip 744 - 1a: the path opened is the path checked; a #0
    refused.)
23. (Closed in zips 744 and 750 - 1a, 1g: a file that is itself a
    link, Windows too.)
24. (Closed in zips 744 and 749 - 1a, 1f: a name that begins with a
    dot is not listed, served, counted, shown or sent.)
25. (Closed in zip 745 - 1b: link 2's sessions.)
26. (Closed in zip 746 - 1c: a ticket is counted before the site is
    asked.)
27. (DECIDED 2026-12-08 03:23, the owner: "4.27 - No" - 1g.b. The
    site's 409 at register is said in its words; BookManager offers no
    new id. Not to be asked again.)
28. (Closed in zips 747 and 751 - 1d, 1h: written beside itself, synced,
    put in place in one step; a failed save tried again.)
29. (Closed in zips 748 and 752 - 1e, 1i: tokens, codes, nonces and the
    reader's /slice key from the system's random source.)
30. (Closed in zip 746 - 1c: `Range: bytes=-N`.)

NOT READ - Indy's and System.JSON's source are not in the repository, so
whether these three of bookmanagerd's are BookManager's too is not
known: a hung-up caller's SIGPIPE on the Mac and Linux (2c.4); whether
any part of a body goes anywhere but the stream CreatePostStream gives
(2c.1); how deep System.JSON's parser goes into a nested text (2c.5 -
TLinkFinder parses every datagram, and BookManager a reader's answers up
to 32 MiB).

### Found by setting the two side by side - the Free Pascal server

OWED TO fpcBookManager (its own repository, a delivery of its own):

31. (Closed in fpcBookManager's delivery 30 - 2d: its /pair and
    /pair/confirm read `id`.)
32. UDP 47820 ON A MAC: bookmanagerd sets SO_REUSEPORT under `darwin`
    since its delivery 30 (2d) - NOT SEEN: it is not built for macOS.
33. What BookManager does that bookmanagerd does not, by design so far
    (its README's "Not built yet"): announcements to every local
    network's own broadcast (it takes the main address's as a /24),
    Bonjour from the server itself on Linux and macOS, offers and books
    sent to a device, Creator, covers.

## 5. The reader - EpubUnum zip 660

Reviewed at commit eca6598 (zip 658), the reader's side of the link:
demos/EpubReader/src/uStreamBook.pas, uReaderStreams.pas,
uReaderLink.pas, the finder and the client of demos/common/uLink.pas,
and uMain's ticket and token routines (PairByTicket, TicketPaired,
StreamTokenOf). NOT read: the rest of uMain, the players, the book
parsing (notes/code-audit-20261202.md is that), uBookStore, uBonjour.
Zip 660 is NOT COMPILED.

| # | Found | Changed in zip 660 |
|---|---|---|
| 1 | THE TOKEN GOES TO WHOEVER ANNOUNCES A PAIRED BOOKMANAGER: announcements are anybody's to send, a later one replaced the address of its id (TLinkFinder.Heard), the token is found by the NAME first (uMain.StreamTokenOf - which then keeps the announcer's id for it), and TReaderStreams.Look calls the address heard with X-Link-Token. Whoever has the token reads the whole library, or serves the reader a list and books of its own | ONLY THIS: an id's first address is kept while it is heard (10 s), a goodbye counts from that address only. The rest is OPEN (6.1) |
| 2 | Signed in to the link site, the reader pairs BY TICKET with any unpaired BookManager it hears, by itself: it asks the site for a ticket for the announced id and posts it to the announced address - a ticket the real BookManager takes from anybody who hands it on | Nothing but row 1's first address. OPEN (6.2) |
| 3 | "1 GiB is always left" depended on the other end: offers are taken by themselves into the Books folder with every list; an offer with no size skipped the room check; no download stopped at the size it was checked for | An offer without a size is not taken. `TLinkGrowStream.Limit`: never more bytes than the book's size - `TLinkClient.Download` (new last parameter AExpected, from the list or the offer), WebDownload, a streamed block (what was asked for) |
| 4 | A download taken up again: a .part longer than the book grew by a whole book each try (the server answers from 0 and says so in X-Link-Offset, which was not read); a .part was gone on from whatever book it was of (another build: the right size, the wrong bytes); and section 1's finding 1 from a server before 659 | A .part is this book's only with its mark beside it (`LinkPartIs` / `LinkPartMark`: path or address, and size, in `<file>.part.id`) and when not longer; X-Link-Offset must be the offset asked; an .epub made by two tries must end as a ZIP does (`LinkLooksWhole`). Else the .part goes and the next try begins anew. WebDownload: the mark too |
| 5 | A goodbye from any address took a BookManager's books away | Only from the address its id is heard at |
| 6 | An announcement's name and nick - any length, line breaks kept - went into the log, the panel and "linkTokens" (token=name a line: a line break made a line); so did a token a server answered | `LinkTidy` on id, app, name and nick in TLinkFinder (announcements and /info asked); no `=` in id and name; PairConfirm's and PairTicket's token one line, no `=` |
| 7 | Answers were read into memory at the size the other end said: a block, a JSON answer, /info of any address heard or typed | Limits (TLinkGrowStream, never sized ahead): the block asked for; LINK_ANSWER_MAX 32 MiB; LINK_INFO_MAX 64 KiB |
| 8 | The reader's own /slice (127.0.0.1, the run's key - both right): `Offset + Len > Size`, `type` as it came; StreamAudioUrl added two numbers out of a book | Checked without adding; `LinkSafeType` (uLink's SafeType in its interface) |
| 9 | The link panel said "In touch with BookManager" (and let Done be chosen) after any call that reached the reader, /info of anybody too | The server's OnClient - a call with a good token (uReaderLink.ServerClient) |
| 10 | The reader's own server is TLinkServer: 4.5 above - an upload longer than X-Link-Size went past the reserve, a broken connection left its .part | TLinkPartStream never writes past Size; freed without `Keep` it deletes its .part (every TLinkServer: EpubBuilder's too) |
| 11 | EpubReader.json (tokens, the link site's key) with the rights any file gets | `LinkPrivateFile` on the temporary file before it takes the settings' place (uReaderSettings) |

Files of zip 660: demos/common/uLink.pas, demos/EpubReader/src/
uStreamBook.pas, uReaderLink.pas, uReaderSettings.pas,
notes/Link-protocol.md (3, 5b new, 8, 11), notes/ui-design.md (5), this
note, CLAUDE.md, demos/common/uVersion.pas.

What holds, as read: a server's file name goes through OfferFileName and
a cache copy is named by a hash; web libraries are https only, by the
platform's client, a range must be answered 206; the room is checked
before every fetch and Cancel takes the .part away; the reader's /slice
is this device's only and wants the run's key.

### Not known until zip 660 is built and run

- That it compiles: Download's new parameter (its default in the
  interface only), `TLinkPartStream.Destroy`, uLink in uReaderSettings'
  uses, the property Limit.
- THE FIRST ADDRESS KEPT: a BookManager announcing from two addresses of
  one network (cable and Wi-Fi) is heard at whichever came first - right;
  one whose address CHANGES is not heard for up to 10 s. TO SEE: a reader
  still finds BookManager at once, on every system - and BookManager a
  phone (its own TLinkFinder is the same class).
- A .part of before 660 has no mark: its download begins anew once.
- An upload cut off now leaves no .part on EpubBuilder either - nothing
  there took one up again (the reader deleted them at its start).
- "In touch" comes at most 5 s after BookManager's first call (OnClient
  tells of each token every LINK_CLIENT_EVERY_MS).

## 6. Open - the reader

1. THE TOKEN TO AN ANNOUNCER (5.1). Without a change to the link:
   - DONE IN ZIP 690 (not compiled): the token found BY ID first
     (uMain.StreamTokenOf), by the name only when no other id holds that
     token - a BookManager set up anew, with a new id and its old name,
     pairs again; a pairing by code made after the id's is taken (the
     token BookManager keeps);
   - keep the address a pairing was made at and say so in the log when
     its BookManager is heard somewhere else.
   The cure is the link's. DECIDED 2026-12-05 (the owner 10:26: "nonce
   sounds good"): `notes/Link-protocol.md` 12a - /info asked with a nonce
   and no token, the server's proof bound to the address it was reached
   at, nothing sent to an address that has not proved the pairing; then
   12b, proofs in place of the token. 12a BUILT IN ZIP 690 for the Delphi
   programs (uLink's server and TLinkClient.Prove; the reader asks before
   anything is sent, refuses link 1) - SEEN WORKING 2026-12-06 14:55.
   12b BUILT IN ZIP 692 (not compiled): the Delphi reader no longer sends
   its token to BookManager at all - calls and the player's /slice
   addresses carry proofs. 12c, bookmanagerd and the TV readers to
   come.
   ZIP 697 (not compiled): the token found BY ID ONLY - the Delphi
   reader keeps token=id lines (a pairing by code is kept under the id
   BookManager gives in /pair, as bookmanagerd gave it already); the
   name-or-id logic of 690 above is gone with the name lines. LEFT OPEN,
   as 4.1 is for a code: the id in /pair is the caller's word - a program
   the user pairs by its code can give another BookManager's id (only a
   pairing the user makes, so only the owner's own devices).
2. THE TICKET TO AN ANNOUNCER (5.2): a nonce cannot cure it (nothing is
   shared before a ticket pairing). DECIDED with 12 above:
   `notes/Link-protocol.md` 12c - the site gives both ends a secret with
   the ticket, /pair/ticket answers a proof and NO token, both make the
   token from the secret. The stop-gap offered before (ask before pairing
   by ticket with a BookManager at a new address) is then not needed -
   code-only linking stays one step. BUILT IN ZIP 695 (the link site,
   uLink's /pair/ticket and TLinkClient.PairTicket, the Delphi reader and
   BookManager; not compiled). The reader already sends no ticket to a
   BookManager of link 1 (690).
3. OFFERS ARE TAKEN WITHOUT A QUESTION (5.3): right for the owner's own
   BookManager; with 6.1 open it is how a stranger's book reaches the
   Books folder. A list of what came, or taking them only after the
   reader has been in touch through a pairing made by its code.
4. A web library's list may give a book ANY https address
   (uStreamBook.WebBookUrl): fine while the one list is the project's
   own; a second library's list should be held to its own host.
5. Books put together from two tries BEFORE 660 are not checked again
   (4.6).
6. The reader's settings on Windows: nothing guards the tokens but the
   user's folder (as BookManager's - 4.7).
7. NOT READ in this review: uMain beyond the link's routines, uBonjour's
   browser (an iPhone's and iPad's only way to hear BookManager - the
   same "whoever answers" as 5.1), the Android and iOS players' use of
   the /slice address (the token is in it).
