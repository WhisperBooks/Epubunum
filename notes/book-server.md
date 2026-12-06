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

## 3. Where the two servers differ now

| | BookManager (zip 659) | bookmanagerd (delivery 25) |
|---|---|---|
| A pairing by a ticket is kept under | what the caller says (`client`) | the install id the SITE names |
| Roles | none: a pairing may call everything | reader / admin |
| "books" kept for | 15 s | 15 s |
| A link to a folder | followed (32 deep) | not followed (24 deep) |
| A body that is no upload | 64 KiB kept | all of it (fphttpserver) |
| Connections, a silent caller | 100, 2 minutes | no limit |
| The owner's way out of a code wait | none (it ends by itself) | codePairing off and on |
| The link site's certificate | checked by the platform | checked since delivery 24 |
| The settings file | TMemIniFile, 0600 on POSIX | one rename, 0600 from its making |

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
12. fphttpserver reads a body whole into memory, takes any number of
    connections and waits for ever (its README's "Not yet known").
13. Activation: the site's 409 on Register makes a NEW ID and drops
    every pairing without a question (uActivate) - it should ask, or be
    an option of its own.
14. The command line sends its token to whatever answers /info with the
    server's id on 127.0.0.1 (uControl.RunningPort): another user of the
    same computer who holds a port of the ten gets it.
15. Two listeners on UDP 47820 of one computer (the admin program's
    Find beside the server): a reader's unicast announcement reaches one
    of them only.
16. The admin program calls from its window's thread (4 s a call).
17. No tests: UrlDecode, QueryValue, ParseByteRange, CleanId, JInt,
    SplitSite and MayGet are small and guard what callers send - fpcunit.
18. The certificate check: never run. TO SEE: Activate and "Pair through
    my account" as before on Windows and the Pi; with "siteUrl" a host
    whose certificate is its own or another's (badssl.com has both) the
    call says "the link site was not trusted: ...". macOS not tried; a
    test site named by its address in digits is refused (a name is
    checked).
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
    1, 4 and 6 of section 1.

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
