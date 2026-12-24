# The link: how BookManager and a reader talk

Written in zip 458 (2026-11-28) for the tvOS reader (Swift, a repository
of its own), from the Delphi code as it is at zip 457:
demos/common/uLink.pas (TLinkServer, TLinkClient, TLinkFinder,
TLinkWatcher), demos/common/uBonjour.pas, demos/EpubReader/src/
uStreamBook.pas, uReaderStreams.pas, uReaderLink.pas and
demos/BookManager/src/uManager.pas. When those units change, this note
changes with them. Where this note and the code differ, the code is right
and this note is to be fixed.

"Reader" below is any reader of the link: the Delphi EpubReader (desktops,
Steam, Android phone / tablet / TV, iPhone / iPad), ReaderTVOS (the Apple
TV) and ReaderVega (Vega OS). "BookManager" is any server of the link: the
Delphi BookManager (Windows, macOS, Linux - demos/BookManager) or
bookmanagerd, the headless one in Free Pascal (the repository
fpcBookManager). The link itself is on the home network, plain HTTP, no
TLS. The one outside service is OPTIONAL: the link site
(https://link.epubunum.com, section 6b), only to pair by an account; the
web libraries (section 10) are not the link.

A CHANGE TO THE LINK IS COMING (section 12, DECIDED 2026-12-05, not
built): a pairing's token stops travelling; the server proves it holds the
pairing before a reader sends it anything, and calls carry proofs. A reader
written now writes section 12's calls, not the token's.

LINK 3 (zip 854, 2026-12-24): A SERVER AND THE LIBRARIES IN IT ARE TWO THINGS -
notes/Link-libraries.md, which goes before this note wherever they differ: the
library file, /libraries, `library=` in /books, /book and /slice, paths from
the library's root, "changes", "link":3. Pairing (6), the proof and the
signed calls (12a - 12c) are as they are here. The reader sends nothing to a
server below link 3 - the Delphi BookManager among them, which is to go (the
owner 16:02).

## 1. The pieces

| What | Where | Who |
| --- | --- | --- |
| Announcements | UDP port 47820, one line of JSON every 2 s | BookManager always; a reader only while its link panel is open |
| HTTP server | TCP 47821, else the next free of 47822 - 47830 | BookManager always (its books, to paired readers); a reader only while its link panel is open (pairing, books sent to it) |
| Bonjour service | `_epubunum._tcp` in `local.` | BookManager advertises; iPhone / iPad (and Apple TV) browse |
| Pairing | a 6-digit code shown on one side, typed on the other (6, 6a); or a ticket of the link site (6b) | once per reader and BookManager; kept by both |

One token per pairing, made by the READER, works BOTH ways: BookManager
calls the reader's server with it, and the reader calls BookManager's
server with it.

Constants (uLink.pas unless said):

| Name | Value | Meaning |
| --- | --- | --- |
| LINK_DISCOVERY_PORT | 47820 | UDP announcements |
| LINK_HTTP_PORT | 47821 | first HTTP port tried; up to +9 |
| LINK_VERSION | 2 | "link" in /info and announcements (2 since zip 690: section 12) |
| LINK_GONE_SECONDS | 10 | a peer not heard this long is gone |
| LINK_PAIR_MINUTES | 5 | a pairing code's life |
| LINK_RANGE_MAX | 16 MiB | most bytes one /book call with a length gives |
| LINK_PAIR_TRIES | 5 | wrong codes that end a code |
| LINK_PAIR_WAIT / _MAX | 30 s / 1 hour | the wait after a code ended by wrong codes, doubled each time up to the most (forgotten an hour after the last wait ended - zip 659) |
| LINK_PAIR_SHOW_MS | 10 s | a code still good is shown again on the server at most this often (zip 659) |
| LINK_TICKET_TRIES / _ALL | 5 / 30 | tickets the site refused in a minute from one address / from all before 429 (zip 659; counted before the site is asked - zip 746) |
| LINK_BOOKS_MS | 15 s | /books' "books" kept this long (zip 659) |
| LINK_BOOKS_DEPTH | 32 | folder levels /books walks (zip 659) |
| LINK_BODY_MAX | 64 KiB | most of a body that is no upload kept by the Delphi server (zip 659) |
| LINK_CONNECTIONS | 100 | connections at a time, the Delphi server (zip 659) |
| LINK_READ_MS | 2 min | a caller silent this long is hung up on, the Delphi server (zip 659) |
| LINK_QUEUE_MOST | 200 | OnRequest lines waiting at most, the Delphi server (zip 659) |
| LINK_CLIENT_EVERY_MS | 5 s | OnClient tells of each token at most this often (zip 660) |
| LINK_ANSWER_MAX | 32 MiB | most bytes of a JSON answer a client reads (zip 660) |
| LINK_INFO_MAX | 64 KiB | most bytes of an /info answer a client reads (zip 660) |
| STREAM_BLOCK (uStreamBook) | 512 KiB | the reader's block size for a streamed book |
| STREAM_BLOCKS_KEPT (uStreamBook) | 32 | blocks ONE STREAM of a streamed book keeps in memory (16 MB) |
| STREAM_SHARED_BLOCKS (uStreamBlocks) | 64 | blocks kept for EVERY stream of the same book (32 MB; zip 823) |
| STREAM_SHARED_MS (uStreamBlocks) | 10 min | ... none given out longer after it was fetched |
| STREAM_KEEP_FREE (uStreamBook) | 1 GiB | never taken from the device's free space |
| STREAM_LOOK_MS (uReaderStreams) | 20 s | the reader asks a paired BookManager for /books this often |
| STREAM_GONE_CHECK_MS (uReaderStreams) | 2 s | the reader checks who has gone this often |
| STREAMING_MS (uManager) | 30 s | BookManager counts a reader as "streaming" this long after its last call |
| WATCH_EVERY_MS / _CONNECT_MS / _READ_MS | 2 s / 1.5 s / 3 s | a watched address's /info |
| BONJOUR_AGAIN_MS (uBonjour) | 10 s | browse started again while nothing has an address |

## 2. Names and ids

- A program's ID: a GUID, lower case, no braces or hyphens, made once and
  kept (BookManager's [Manager] Id; the reader's `linkId` in
  EpubReader.json). It stays when the address changes; everything is
  keyed by it except the reader's tokens (below).
- A program's NAME: BookManager is "BookManager on <machine>" (plain
  "BookManager" when the machine's name is not known). A reader is the
  device's name (`PhoneName`: "iPad", "SHIELD Android TV" ...).
- A program's NICK (zip 650; DECIDED 2026-12-04 22:07, the owner: "This
  is only the displayed name, it's nickname which need have no internal
  relation to anything ... The server should just advertise itself as AKA
  e.g. "Bedroom server". This nickname can default to the current default
  but be changed by the user"): `"nick"` in its announcements and /info,
  only when its owner gave one. A reader SHOWS a program by its nick,
  else its name (uLink's LinkPeerShown); nothing finds a program by it -
  the id and the name stay as above. BookManager: Library > "Shown to
  readers as" ([Link] Nick), at once. bookmanagerd: its admin program's
  "Shown to readers as" and `--nick` (its deliveries 21 - 22).
- App names: `BookManager`, `EpubReader`, `EpubBuilder`.

## 3. Announcements (UDP 47820)

The port is SHARED: a reader and a BookManager on one machine both listen
on 47820, each binding it with SO_REUSEADDR - and on macOS / iOS with
SO_REUSEPORT too, which BSD asks of every program on the port (zip 738:
the Mac's Steam reader beside BookManager could not bind it - "Could not
bind socket" - and heard nobody; Windows and Linux were fine). Another
program that listens on 47820 must do the same.

One UTF-8 JSON object a datagram, every 2 s:

    {"link":2,"app":"BookManager","name":"BookManager on MONSTER","nick":"Bedroom server","id":"<id>","port":47821}

(`"link":1` from a program before zip 690 and from bookmanagerd until its
link 2 delivery.)

- `nick` only when the owner gave one (section 2).

- `port` is the sender's HTTP port; 0 = no server (BookManager's
  TLinkBeacon, sent only when its server could not start - a reader can
  do nothing with it).
- WHAT A LISTENER DOES WITH ONE (TLinkFinder since zip 660; bookmanagerd's
  readers list since its delivery 24): `id`, `app`, `name` and `nick` are
  made one line of at most 80 characters (and `=` in id and name `_`);
  the same `id` from ANOTHER address is not taken while the first is
  still heard (10 s) - one that moved is heard again when the old address
  has gone silent; a goodbye counts only from the address the id is heard
  at. AN ANNOUNCEMENT PROVES NOTHING: anybody on the network can send
  one with any id and name. A reader that calls the address heard with
  its token gives the token to whoever is there - open, section 11 and
  `notes/book-server.md` 5.
- Sent to 255.255.255.255, to each network's own x.y.z.255 (the local
  IPv4 addresses, 127.* and 169.254.* left out, re-read every 30 s), and
  unicast to the addresses in SetDirect.
- Goodbye: the same object with `"port":0,"bye":true`, sent twice, when a
  program closes (LinkSayBye). The listener drops that id at once.
- The listener (TLinkFinder) takes the sender's address from the
  datagram, not from the JSON. A peer not heard for LINK_GONE_SECONDS is
  gone.
- LATE ANNOUNCEMENTS (zip 842): an iPad got them 13 - 40 s late (438), a
  Fire TV went on getting a PicoPanel's 34 - 41 s after it stopped
  answering (2026-12-22, four times of four). So an address that is WATCHED
  (below) and cannot be reached three times running (WATCH_SILENT) is gone
  at once, and its announcements are not believed until it answers. A
  refused port, an HTTP error, a connection made and not answered in time
  are a machine that is there: not counted.

A READER's announcement (only while its link panel is open):
`"app":"EpubReader"`, its name, its linkId, its server's port. On iOS
there is NO broadcast (no multicast entitlement - Apple refused it, "use
Bonjour"); only unicast copies to each BookManager heard (SetDirect),
which iOS allows. BookManager must hear this to pair with the device or
to send it books through its panel.

iOS takes NO UDP in (zip 438): what reaches an iPad on 47820 arrives 13 -
40 s late (a stale "bye" ended a running link). The iPad finds
BookManager by Bonjour and by a typed address, both through /info
(below). The Apple TV should do the same from the start.

## 4. Finding BookManager without UDP (iOS, and the Apple TV)

1. Bonjour: browse `_epubunum._tcp` in `local.`; resolve each instance to
   host + port; ask the host's IPv4 addresses ON EVERY INTERFACE, not only
   the one the service was heard on (169.254.* left out; zip 757: an iPad
   cabled to the Mac heard its BookManager on the cable's link-local
   network first and got no address it could use). Every
   change reported as the whole list of 'address:port'. iOS's own browse
   backs off (a BookManager started after the reader was found 68 s late):
   while no name has an address, the browse is started again every 10 s
   and names without an address resolved again. A name iOS remembers from
   a closed BookManager can resolve to nothing for a while: try again.
   - The instance name is BookManager's name with dots made hyphens (a
     dot ends a DNS label). TXT: `app=BookManager`, `id=<its id>`,
     `v=<its version, 0.0.N>`.
   - Info.plist: `NSBonjourServices` = (`_epubunum._tcp`) - else
     NoAuth (-65555); `NSLocalNetworkUsageDescription`; the Local
     Network question answered Allow - else PolicyDenied (-65570), and
     until it is answered connections fail with "No route to host".
2. A typed address (kept as `managerHost`): 'host' or 'host:port'.
   BookManager's Send to device tab shows its address. (Nothing types one
   since zip 673 - point 5 below; one typed before is still asked.)
   CHECKED BEFORE IT IS TAKEN (zip 691 - the owner 2026-12-06 15:04: "I
   shouldn't be able to type an invalid IP address and have it
   continue"; uLink.LinkAddressOk - EVERY READER'S BOX, ReaderVega's
   address panel too): a port after one ':' is 1 - 65535 (no IPv6); a
   host of numbers and dots only is an IPv4 address - four numbers 0 -
   255 - and not 0.x.x.x, multicast or broadcast (224 and up); any other
   host a name - labels of 1 - 63 letters, digits and '-', not starting
   or ending with '-', at most 253 in all, the first label not numbers
   alone ("192.1668.1.164" and "192.168.1.164x" are refused). Refused
   when typed (the box says why and stays open); one kept in the
   settings that fails is forgotten at the start (logged); the watcher
   never asks one (TLinkFinder.Watch drops it, its note says why).
3. Watching (TLinkWatcher): every 2 s, GET http://host:port/info for each
   address (typed + found). With no port given, the port that answered
   last is tried first, then 47821 - 47830; a refused port or an HTTP
   error goes on to the next port; a timeout or "no route" ends that
   address's round. An answer with `"app":"BookManager"` and an id counts
   as hearing it (the same as an announcement); it is gone
   LINK_GONE_SECONDS after the last answer - so a closed BookManager's
   books go faint in 10 - 12 s.
   Bonjour's own "removed" is no help: it reached the iPad 40 s late.

Get books from BookManager on iOS never asks for the address first: the
panel opens and waits; "Address..." is a row on it.

EVERY READER SINCE ZIP 671 (the Delphi reader; ReaderTVOS and ReaderVega
OWED): announcements are lost on some networks too - the owner's Windows
PC (MONSTER, wired) heard the Pi's and NEVER the Mac's BookManager by UDP,
while the Mac's /books answered it by TCP (2026-12-05: Test-NetConnection
192.168.1.164 -Port 47821 succeeded; the Steam Deck heard the same Mac's
announcements). So:

4. Each paired BookManager's address is kept where it was last reached,
   `linkHosts` (id=host:port a line, 16 at most), and watched as in 3 -
   all the time, whether its announcements come or not. A BookManager
   that moves is learnt again at its new address (heard, or typed).
5. **Look on this network** (zip 673; zips 671 - 672 had put 2's typed
   Address... - the system's own dialog - on every reader, and the owner:
   "This dialog goes directly against all UI-design rules"; he chose this,
   on EVERY reader, the iPhone / iPad too): a row of the link panel; the
   reader asks every address of each of its IPv4 networks (a.b.c.1 - 254,
   not 127.* or 169.254.*) for GET /info on 47821, 32 at a time (0.7 s to
   connect, 1.5 s to answer), no token; each that answers
   `"app":"BookManager"` is asked from then on as in 3, and a paired one
   kept by 4. Its progress and what it found are said in the panel; Stop
   looking ends it. A BookManager on another port than 47821 is not found
   so (it is when it runs first on its computer).
   Nothing is TYPED any more (an iPhone / iPad's `managerHost` typed before
   zip 673 is still asked until BookManager answers elsewhere).
   The watch and the look ask /info with no token (link 2 adds its nonce -
   section 12).

## 5. HTTP (both servers)

- One request a connection (Indy, KeepAlive off: the server closes).
  EVERY ANSWER MUST SAY SO: `Connection: close` (zip 567). An HTTP/1.1
  answer without it promises a connection that stays, and FFmpeg 8.1
  takes the promise: to seek in /slice it reads the REST of the answer -
  a book's whole audio - to ask again on the same connection, finds it
  closed and gives up ("Invalid data found when processing input").
  Indy's servers send the header by themselves; bookmanagerd (FPC's
  fphttpserver) did not until its delivery 20. A server of the link
  written anew: send it, or really keep the connection.
- Every answer is JSON `application/json; charset=utf-8`, UTF-8 whatever
  the header says, except /book and /slice. Errors:
  `{"ok":false,"error":"<text>"}` with 401 (not paired), 403 (pairing:
  wrong code, refused, none offered), 404 (no such book / call; no
  tickets), 416 (/slice out of the book), 429 (tickets; /pair after wrong codes), 507 (an upload
  refused: no room, wrong kind), 500 (anything else: the exception's
  text). A client shows "error" as it is.
- Query values are URL-encoded; paths are BookManager's own (Windows:
  `C:\Users\...\Book.epub`) and only ever sent back as they came.
- Request headers:
  - `X-Link-Token: <token>` - every call but /info and the pairing ones
    (link 1). A link 2 caller sends instead X-Link-Id, X-Link-Session,
    X-Link-Nonce and X-Link-Proof (section 12b; the Delphi reader since
    zip 692) - never the token.
    A player that sets no headers puts it in the query: `&token=`.
  - `X-Link-Client: <URL-encoded name>` - who calls (the reader's device
    name); BookManager's Reader tab names a streaming reader by it.
- WHAT A CALLER SAYS IS MADE SAFE BEFORE IT IS KEPT OR SHOWN (zip 659;
  bookmanagerd from its first delivery): `client` and `X-Link-Client`
  are one line of at most 80 characters - a control character becomes a
  blank, the rest is cut - and in `client` an `=` becomes `_`. Send an id
  or a name that needs none of it (a reader's id is a UUID).
- A call that is not /upload needs NO BODY: everything is in the address.
  THE DELPHI SERVER (zip 659) keeps at most 64 KiB of one and drops the
  rest, takes at most 100 connections at a time and hangs up on a caller
  that sends nothing for 2 minutes. bookmanagerd refuses a body over
  1 MB unread (its delivery 28; a multipart form of any size, 29) and
  hangs up on a request that sends nothing for 30 s, but takes any
  number of connections (`notes/book-server.md` 3 and 4.12): a client
  must not count on either behaviour.

### Calls

| Call | Token | Answer |
| --- | --- | --- |
| GET /info | no | `{"link":2,"app":..,"name":..,"nick":<when given>,"id":..,"paired":..,"ticket":<takes link-site tickets>}`; with `?client=ID&nonce=N` (link 2, section 12a) "paired" is whether it holds a pairing with ID, and then `"proof"` proves it, with `"session"` and `"lasts"` (12b, zip 692); without them (link 1) "paired" is whether the X-Link-Token sent is good. A link 2 client sends NO token here |
| POST /pair?client=NAME&id=ID | no | `id` (zip 697; bookmanagerd sends it already, and its own /pair reads it since its delivery 30): the caller's id - the token is kept under it (a UUID; anything else is taken as no id, and the token is kept under NAME as before). The server shows a code (OnPairCode); `{"ok":true,"message":"Type the code ... shows"}`. While a code is still good the SAME code stays (its wrong codes kept; shown again on the server at most every 10 s - zip 659); 429 for 30 s after a code was ended by wrong codes, doubled each time up to an hour, until a pairing works or an hour has passed since the last wait ended (zip 659) |
| POST /pair/confirm?client=NAME&id=ID&code=NNNNNN | no | `{"ok":true,"token":"<32 hex>"}` - kept as token=ID when /pair gave the id (zip 697), else token=NAME; 403 wrong code (5 wrong = the code ends: "ask again"), none offered / run out, "the connection was refused on <app>" |
| POST /pair/ticket?client=ID&ticket=T[&nonce=N] | no | pairing by the link site (with `nonce`, link 2 - 12c, zip 695: answered `{"ok":true,"proof":..}`, no token; 403 "the link site gave no secret" from a site of before): EpubBuilder (BookManager its client), BookManager since zip 636 (a reader its client - 6b); 404 when the server is in no account; 403 at once, and not counted, for a ticket that is not 64 characters; 429 after 5 tickets the site refused in a minute from ONE address or 30 from all (zip 659; bookmanagerd 24 - before: 5 from all, anything counted) |
| GET /space | yes | `{"books":{"folder":..,"free":<bytes>},"audio":{..},"reserve":<bytes>}` |
| GET /books | yes | `{"books":[{"path","name","folder","size","modified","downloadable","streamable"}],"offers":[{"path","name","size"}]}`. "books" is up to 15 s old (zip 659; bookmanagerd always): a book put into a folder shows at the latest one call after that. A folder or a file the server cannot read is left out - the others are still listed. "offers" is never kept |
| GET /book?path=P&offset=N | yes | the book from byte N to its end, `application/epub+zip`, headers `X-Link-Size` (the whole size), `X-Link-Offset` (N; 0 when N was not within the book - then the answer is the whole book). BEFORE ZIP 659 the Delphi servers very probably answered N > 0 with the book's FIRST size - N bytes (section 5a): a client that takes a download up again from such a server must not trust the result |
| GET /book?path=P&offset=N&length=L | yes | exactly min(L, 16 MiB, size - N) bytes, `application/octet-stream`, same headers |
| GET /slice?path=P&offset=N&length=L[&type=T][&token=K] | yes | bytes N .. N+L-1 of the book as a file of its own, `Accept-Ranges: bytes`, type T (default `audio/mp4` - also when T has anything but letters, digits and `/ + - . _ ; =` and blanks, zip 659); 416 unless 0 <= N, 0 < L and N + L <= the size; a `Range:` header (one range; `a-b`, `a-`, `-n`) is RELATIVE TO THE SLICE: 206 + `Content-Range: bytes a-b/L`; none: 200, L bytes |
| POST /taken?path=P[&error=E] | yes | an offer taken (E empty) or refused (E = why); `{"ok":<it was offered>}` |
| POST /bye | yes | the caller is closing (OnBye); `{"ok":true}` |
| POST /upload/check, POST /upload | yes | a file into the server's Books / Audio / Covers (below) |
| GET /status, GET /log?from=N | yes | EpubBuilder's progress and log |

### 5a. A server written anew: three things the two servers got wrong

- A STREAM IS SENT FROM ITS FIRST BYTE. Indy (and FPC's fphttpserver)
  send a response stream whole, whatever its position: "the book from
  byte N" needs a stream that BEGINS at N (TLinkWindowStream; bookmanagerd's
  TWindowStream). The Delphi /book without a length set the position
  only (until zip 659).
- TWO NUMBERS OF A CALLER ARE NEVER ADDED BEFORE THEY ARE CHECKED:
  `L <= size - N`, not `N + L <= size` (the Delphi /slice until zip 659).
- WHAT NEEDS NO TOKEN IS LIMITED FOR EVERYBODY: /pair, /pair/confirm,
  /pair/ticket, and anything a call makes the program DO - a box opened,
  a line logged, a folder walked, a body kept.
`notes/book-server.md` has both servers' review, what was changed and
what is still open.

### 5b. A client written anew: what the Delphi reader got wrong (zip 660)

- NEVER MORE BYTES THAN THE SIZE KNOWN are written or kept: a book's
  size is its list's (an offer's `size` - an offer without one is not
  taken), a block's is what was asked for, a JSON answer has a limit
  (32 MiB; /info 64 KiB). The device's free space was checked for THAT
  size.
- A DOWNLOAD TAKEN UP AGAIN: only from a .part that is this book's - the
  same path and size, kept beside it - and not longer than the book; the
  answer's `X-Link-Offset` must be the offset asked (a server answers
  from 0 when it did not take the offset); a book put together from two
  tries must end as a ZIP does. Else the .part goes and the next try
  begins anew.
- A NAME OR A TOKEN OF THE OTHER END is one line before it is kept.

/book and /slice answer 404 "no such book" unless the path is an .epub
that exists and is in one of the server's listed folders (BookManager:
its fetch folder, all sub folders) or offered to the caller. NOT A BOOK
(zip 744; bookmanagerd 28 - 29), neither listed by /books nor served: a
name that begins with a dot, a file's or a folder's below a listed
folder (a Mac's `._Title.epub`); a file that is itself a link (the
Delphi server, Windows since zip 750; bookmanagerd: any link below a
book folder). The file opened is the path the server checked, made whole -
never the text the caller sent (book-server.md 1a).

## 6. Pairing

The reader's link panel ("Get books from BookManager") starts the
reader's server (app EpubReader) and its announcements (unicast to the
BookManagers heard, on iOS). Then:

1. BookManager hears the device announcing. The device chosen on its
   Reader tab (the one of last time, else the only one heard), heard and
   not paired, is asked at once: BookManager POSTs
   `/pair?client=BookManager%20on%20MONSTER&id=<its id>` to the reader
   (the id since zip 697 - bookmanagerd sent it before).
2. The reader shows a 6-digit code (5 minutes). Refuse on the reader =
   RefusePair: the next confirm gets 403 "refused".
3. The user types the code into BookManager; BookManager POSTs
   `/pair/confirm?client=...&id=...&code=...`.
4. The reader makes the token (a GUID's 32 hex digits), keeps
   `token=<BookManager's id>` (its `linkTokens`, a line a pairing; zip
   697 - token=NAME before, which a name made anybody's: book-server.md
   6.1) and the name to show apart ("linkNames", id=name), and answers
   the token. A BookManager that gave no id is kept under its name, and
   nothing streams by such a line: it pairs again once updated.
5. BookManager keeps `readerId=token` ([Paired]) and the reader's name,
   and its own server takes that token from then on.

So the reader finds the token for a BookManager BY ITS NAME
(TReaderStreams.TokenFor: the last line whose value is the name heard in
/info or an announcement), and BookManager finds the token for a reader
by its id. A BookManager renamed (another machine name) is not paired any
more - EXCEPT in the Delphi reader since zip 649: it also keeps
`linkIds` (id=token, learnt when a BookManager is heard by its name, and
at once for a pairing by ticket) and finds a BookManager heard under a
new name by its id, its `linkTokens` line given the new name
(TfrmMain.StreamTokenOf) - for a machine renamed, or bookmanagerd's admin
Rename. The name a user GIVES a BookManager is its nick (section 2), not
its name: no pairing depends on it (zip 650 took 649's BookManager
Rename back). ReaderTVOS and ReaderVega still lose the pairing when the
NAME changes (OWED).

A reader that only streams (a TV, the iPad; an Android phone since zip
480) closes the panel by itself 1.5 s after a pairing (zip 432) - after
the confirm's answer has gone (the server is never freed inside its own
event). Before zip 480 an Android phone kept it open: books were sent
through it (they still are while it is open - section 8).

BookManager closing: POST /bye to the device chosen (if linking) and the
UDP goodbye; the reader's panel closes.

### 6a. A reader without a server pairs itself (zip 539 - the Vega reader)

A React Native for Vega app cannot listen, so BookManager cannot ask it.
The reader asks BookManager instead, on BookManager's own server (found
by a typed address and GET /info, section 4):

1. The reader POSTs `/pair?client=<its reader id>` (header
   `X-Link-Client: <its name>`). `client` MUST be the reader's id: it is
   what BookManager keeps the token under.
2. BookManager shows a box with a 6-digit code (5 minutes) and its status
   line says so; Cancel in the box = RefusePair (the next confirm gets
   403 "the connection was refused on BookManager").
3. The user types the code ON THE DEVICE; the reader POSTs
   `/pair/confirm?client=<its reader id>&code=NNNNNN` and gets
   `{"ok":true,"token":"<32 hex>"}` (403s as in section 5).
4. BookManager keeps `readerId=token` ([Paired]) exactly as for a pairing
   made from its side; the reader's name is learnt from X-Link-Client on
   its calls (ServerClient). The reader keeps the token for BookManager's
   NAME (from /info), as every reader does.

A code asked for again replaces the one before. Any device on the network
can make the box appear; only the code typed on the device pairs it.

THE DELPHI READER PAIRS THIS WAY TOO (zip 821, 2026-12-19 - PicoPanel's
handoff 13: a house with a PicoPanel alone could not pair it; BUILT, not
compiled, not run). It has a server, so 6 still works for who begins at
BookManager's end - but from the reader's own list of libraries a library
heard and not paired is paired by 6a, and that is the ordinary way: the
code is always the LIBRARY'S, typed on the reader. What it sends, with
TLinkClient as BookManager uses it in 6:

1. `POST /pair?client=<its name>&id=<its reader id>`, header
   `X-Link-Client: <its name>` - the NAME in `client`, the id in `id`, as
   BookManager asks a reader (6, step 1) and as the webOS reader asks.
   EVERY SERVER MUST TAKE BOTH FORMS: the id from `id` when that is an id,
   else from `client` when that is one (the Vega reader's form, above);
   the name to show from X-Link-Client, else from `client` when that is no
   id. READ IN THEIR CODE 2026-12-19, not run: TLinkServer (zip 697),
   bookmanagerd (fpcBookManager 1ec56fc, uServer.DoPair - its delivery
   30) and PicoPanel (its link.c, pair_caller / pair_name) do.
2. The library shows its code - BookManager in its box, a PicoPanel on its
   screen, a server with no window in its admin program.
3. `POST /pair/confirm?client=<its name>&id=<its reader id>&code=NNNNNN`
   -> the token. 403 "wrong code" leaves the code good (five tries): the
   reader keeps the digits set and says so; any other refusal ("no code is
   offered now: ask again", "wrong code five times: ask again", 429, the
   box cancelled) is shown in the server's own words with Try again, which
   is step 1 anew.
4. The reader keeps `token=<the library's id>` (linkTokens) and its name
   (linkNames) exactly as for a pairing made from the other end - an older
   line of the same id goes - and proves the pairing by link 2 (12a)
   before it sends anything more.

A reader in an account (6b) tries the ticket first and goes on to 6a by
itself when the ticket is refused or the library takes none (`"ticket"`
false in its /info) - no error first. NOT IN THE PROTOCOL: a way for a
server to say in /info that its code pairing is turned off; the reader
learns it by asking (bookmanagerd with `--code-pairing off` answers /pair
403 "this bookmanagerd has no screen and pairs through link.epubunum.com
only" - the reader shows those words).

### 6b. A reader paired through the link site - code-only (zip 636 on)

DECIDED (the owner, 2026-12-04 01:07 - 01:15; the proposal is
fpcBookManager's notes/code-only.md): a reader joins the owner's account
at https://link.epubunum.com by ONE code, and is then paired with every
BookManager of that account it hears, with nothing typed anywhere else.
The site's calls are web/link's README ("The endpoints").

- THE IDS: a BookManager is known to the site by the id it announces
  (`id` in its announcement, its Bonjour TXT and /info) - lower case, no
  braces (uLinkSite's LinkSiteId). The Delphi BookManager since zip 636
  (a BookManager made known before under another id is made known again,
  Account... once more); fpcBookManager's bookmanagerd always. A reader
  is known by its reader id (the one `client` carries in 6a).
- JOINING (once): the reader registers (`register.php`, its reader id,
  `app` = its program: `EpubReader`, `ReaderTVOS`, `ReaderVega`), keeps
  the key (a secret: never in a log), asks `code.php` and SHOWS the code
  (`ABCD-EFGH`) with the site's address (and a QR code of `url` where it
  can); it asks `status.php` every `interval` s until `claimed`.
- PAIRING (whenever an unpaired BookManager is heard): `status.php`
  gives the account's installations; for a heard BookManager whose id is
  among them and whose /info says `"ticket":true`: `ticket.php`
  (`server` = its id), then `POST /pair/ticket?client=<reader id>&ticket=<T>`
  on that BookManager -> `{"ok":true,"token":"<32 hex>"}`. BookManager
  keeps `readerId=token` as for a code; the reader keeps the token for
  BookManager's NAME as for a code. Then neither needs the site. LINK 2
  (12c, zip 695): ticket.php gives a `secret` too, the call carries
  `&nonce=N`, and the answer is a PROOF - no token crosses the network;
  both ends make the token from the secret.
- FIRST WAY IN - CHANGED 2026-12-19 (zip 821; the owner 17:38 of a
  reader that could not pair with a PicoPanel in a house with nothing
  else, "Should be able to pair", and 18:21: "people may not want to use
  link site anyway - probably a premium option"): THE LIBRARY'S OWN CODE
  (6a) IS THE WAY IN, the link site an extra the reader offers under its
  list of libraries ("Sign in to pair them all") and ASKS NOTHING OF
  until that is chosen - not register.php either. Everything must work
  with no account and no internet. (DECIDED 2026-12-04, and so built in
  zips 638 - 820: with no BookManager paired the reader offered the link
  site's code first, the 6-digit code only when the site could not be
  reached.)
- SIGN OUT (DECIDED): the reader's "Sign out of the link site" calls
  `release.php` and FORGETS ITS OWN TOKENS of BookManagers paired by
  ticket. A reader removed on the site keeps working until it signs out;
  BookManager ending such pairings by itself is not built.
- 404 from /pair/ticket: that BookManager takes no tickets (in no
  account, or older) - the 6-digit code then. 403: the ticket is not
  good (another account, too late). 429: too many refused in a minute.
- BUILT, the Delphi reader: joining and Sign out (zip 638 - uMain's
  StartPairing / AskSite / SiteSignOut; the settings `siteKey` (secret),
  `siteClaimed`, `siteTokens` - the tokens got by ticket, a line each,
  what Sign out forgets); the pairing by ticket zip 639 (FStreams'
  OnUnpaired at every look -> StreamUnpaired -> PairByTicket: /info
  "ticket", ticket.php, /pair/ticket with client=<reader id>; once per
  BookManager per 5 minutes when it does not work). It goes straight to
  ticket.php - the site's 403 says "not of this account" - rather than
  asking status.php for the account's list first.
- THE SITE (zip 639): a program's "Open in browser" (`?code=` in the
  address) shows the program at once to a signed-in browser - ONE press,
  "Yes, add it"; the "Add it" step that only showed it went.

## 7. Streaming (a TV, the iPad, an Android phone since zip 480, the desktop reader since zip 487 - and the Apple TV)

The reader keeps every BookManager it hears; one is "up" when it is
heard (announcement or /info), the reader has a token for its name, and
its server's port is known.

- Its books are asked for when it comes up and every 20 s after
  (`GET /books` with the token and X-Link-Client). Keep doing so: a
  reader with no call for 30 s is not "streaming" on BookManager's
  Reader tab, and books sent to it are not offered.
- Its books are reachable only once it has ANSWERED a list (zip 431); a
  failed list does not undo that, BookManager lost (10 s unheard) or heard
  at another address / port does. While not reachable they show faint
  ("Unavailable").
- A streamed book is named `bookmanager://<BookManager id>/<URL-encoded
  path>` in the library and in the settings.
- WHAT A READER MAY DO WITH A BOOK (zip 473, owner 2026-11-29 19:04 -
  the same two fields in /books and library.json, section 10):
  `"downloadable"`: `"always"` or `"never"` (more values may come when
  restrictions are met; a reader takes one it does not know as never) -
  the book may be kept whole on the device: Download book (zip 474) and
  the copy in the cache below; `"streamable"`: true / false - false: the
  reader does not show the book at all (owner 2026-11-29 19:07: "if
  streamable is false hide the book"). DOWNLOAD BOOK (the Delphi reader,
  zip 474): the room checked first (1 GiB always left free - refused
  otherwise), then the whole book into the reader's Books folder - from
  its copy in the cache when there is one, else `GET /book?path=P&offset=..`
  (BookManager) or HTTPS ranges (a web library) - as a .part renamed when
  whole; the library reads it from that file from then on (as a book taken
  from an offer); the cache's copy is then deleted (zip 497 - not the open
  book's). Its progress (zip 514) is the bytes the download has written,
  counted as it writes them (zip 512's .part size stayed 0 on a USB drive
  until the file was closed) against the book's size from /books - a
  dialog with a bar and Cancel (the .part deleted - and the book, should
  the fetching end whole after Cancel; the dialog goes at once, not when
  the fetching has stopped - zip 515), Back = on in the background with a
  bar at the foot. The file is written as the bytes come and NEVER SIZED
  AHEAD (zip 516: Indy set the .part to the whole size first, which a FAT
  card or USB drive on Android fills with zeros - 95 s before the first
  byte of 523 MB on the Shield, then every byte written twice). A reader of its own (the Apple TV's,
  when it downloads) counts its own bytes the same way. Not given: `"always"` and true (a
  BookManager before zip 473). BookManager gives always / true for every
  book (the owner's own).
- READING A BOOK: random access by `GET /book?path=P&offset=N&length=L`,
  blocks of 512 KiB, the last 32 kept. The size comes from /books (else
  from `X-Link-Size` of a first 1-byte call). An EPUB is a ZIP: the
  central directory at the end first, then the entries asked for.
  KEEP THE BLOCKS FOR THE BOOK, NOT FOR ONE OPENING OF IT (zip 823 - a
  panel's log, PicoPanel's handoff 16: the directory and the first files
  asked for three and four times in a minute). A reader opens one book
  many times - its first page, the whole of it, a page's pictures, where
  its sound begins, its cover - and the Delphi reader's every opening was
  a stream with nothing kept. Its blocks are kept now by the server's id,
  the path and the size, for ten minutes, 64 of them, whoever fetched
  them. A READER MUST NOT read other books for later (their covers, their
  indexes) while its player waits for a sound from the same server: on a
  small server the two share one radio (zip 823: the Delphi reader's
  background preparation waits until the sound is heard).
- PLAYING ITS AUDIO: the audio stored in the EPUB uncompressed (STORED -
  EpubBuilder's books always): find the entry's data in the file (the
  local header at the entry's offset: 30 bytes + name length + extra
  length; AudioInBook), then give the player
  `http://host:port/slice?path=P&offset=<data offset>&length=<size>&type=audio/mp4&token=<token>`.
  A PLAYER IS NEVER WAITED FOR IN THE WINDOW'S THREAD (zip 810): it is
  ready only when enough of the sound has come, which a slow network
  makes tens of seconds (Android: prepareAsync, never prepare; FFmpeg:
  opened, sought and closed in a thread, zip 811). Nor is what comes
  before it: the entry's local header (a /book block) and the session the
  address is signed with (zip 811). Nor a page's pictures and text (zip
  812: a second reader of the same /book, in a thread, beside the book's
  own).
  AVPlayer played that on the iPad (plain http to an address; no ATS key
  was needed - set NSAllowsLocalNetworking if a .local name is ever
  used). A compressed audio entry cannot be sliced: it must be copied
  out.
- COPIES IN THE CACHE (zip 443; only of a book that is downloadable -
  zip 473 drops a copy whose book no longer is): the first time a streamed book is
  played, a whole copy is fetched in the background
  (`GET /book?path=P&offset=<bytes of the .part already there>` into
  `<cache>/EpubUnum/Books/<MD5 of the lower-cased address>.epub.part`,
  renamed when its size is X-Link-Size), when it fits in half of the free
  space beyond 1 GiB, counting the copies kept, the least used deleted to
  make room. A copy is opened before the stream, kept as "used" by its
  file time, dropped when its size is no longer BookManager's listed size;
  a book with a copy is readable with BookManager away. The system may
  empty the cache: nothing depends on a copy staying - a book with a copy
  stays in its library, not labelled "Downloaded" (zip 483; zip 481 had
  labelled it).
- THE LIBRARY ASKS FOR NO BOOK'S DATA (zip 819; the owner 2026-12-19 14:55;
  ui-design-2.md 3a.7): when a streamed book is closed the reader closes its
  /slice connection and ends the cache's `GET /book` by closing that too -
  a server sees both cut short, and that is no failure. The .part is kept
  and gone on from with `offset=`; one unfinished copy at a time (the others
  are deleted when a new one begins). /books goes on as before. A reader of
  its own (ReaderTVOS, ReaderVega) should do the same.
- AUDIOBOOKS (zip 817; the owner 2026-12-19 14:42: "These should be
  streamed exactly the same way audio is"): a server may list .m4b, .m4a
  and .mp3 files in /books beside the .epub ones - the Delphi reader knows
  one by its path's extension (since 0.0.816; a reader before it shows them
  as books it cannot read). Its chapters, tags and picture are read by
  `GET /book` blocks, as an EPUB's package is. The sound is the same
  `/slice` as a sound inside a book, with `offset=0` and `length=` the
  file's size; `type=audio/mpeg` for an .mp3, else `audio/mp4` (it is not
  in the proof). Its copy in the cache is kept by the same rule and under
  the same kind of name (`<MD5>.epub`, whatever is in it); it is whole when
  its size is the list's - not looked at as a ZIP - and one cut short is
  gone on from (its .part is named by the audio's own extension; zip 819). The .mp3 files of one folder are put together by the reader
  (ui-audio-only.md 6). Not downloaded and not offered yet. uLink's own
  /books (BookManager's) lists .epub files only.
- OFFERS (zips 441 - 442): Send on BookManager's Reader tab to a reader
  that only streams puts the book in that reader's "offers" (/books).
  The reader takes each offer once (not while an earlier list's thread
  takes it): its file name (BookManager's, no folders), " (2)" ... when
  another of that name and a different size is there, taken at once when
  one of the same name and size is; refused "not an EPUB book" (another
  extension) or "no room" when it would leave less than 1 GiB; else `GET /book?path=P&offset=..` as above into the
  reader's Books folder; then `POST /taken?path=P` (with `&error=<why>`
  when not taken) EITHER WAY - BookManager shows "on <device>" or
  "refused by <device>". Send all new to a streaming reader offers every
  book (it cannot be asked what the reader has).
  A book taken is read from the device's copy from then on (its
  library entry moves to the file, `"stream"` keeps the old name).
- ONE WHOLE-BOOK FETCH (the Delphi reader, zip 529): Download book, a
  copy in the cache and an offer taken all go through uStreamBook's
  FetchWhole - the cache's copy when there is one (an offer too, since
  529), else HTTPS ranges (a web library) or `GET /book?path=P&offset=..`
  (BookManager), into a .part never sized ahead, renamed when whole; each
  logged every tenth of the book ("download:", "cache:", "stream:"). No
  change on the wire.
  THE CACHE'S COPY WHILE A BOOK PLAYS (zip 702): begun 10 s after the
  sound is HEARD (zip 810 - until then 10 s after it was asked for: at
  0.3 MB/s the copy took the network while the player still waited for
  its first sound, the Shield 2026-12-19), and read at most 20 MB/s - the player's /slice keeps its share
  (the Shield, 2026-12-06 19:03: a 654 MB copy at 50 - 77 MB/s stopped
  Ender's Game's voice for 13 s). A reader of its own (ReaderTVOS,
  ReaderVega) that keeps copies should do the same.
- A BOOKMANAGER JUST HEARD (the Delphi reader, zip 537): its /books is
  asked for at once, and the library is drawn when that answer comes -
  not also at the announcement (its books could not be read before the
  answer anyway). No change on the wire.

## 8. Books sent to a linking reader (Android phones)

While the reader's panel is open BookManager calls it: `/books` +
`/space` every 20 s, and for each book `POST /upload/check` then
`POST /upload` with the body = the file and headers
`X-Link-Upload: 1`, `X-Link-Kind: book`, `X-Link-Name` (URL-encoded),
`X-Link-Dir`, `X-Link-Size`, `X-Link-Batch` ('2/3'). The reader writes
`<name>.part`, puts it in place when whole, never leaves less than its
reserve free, and answers 507 with why when it will not. The body is
never written past `X-Link-Size` (zip 660: more bytes than it said end
the call), and a .part whose call did not end whole is deleted (it was
left for ever when the connection broke). A reader with no
Books folder of its own answers 507 "<app> takes no book files" - the Apple
TV can do that, and take books through offers only.

## 9. What the Apple TV needs (the same as the iPad's streaming)

- Bonjour browse + resolve, watching /info every 2 s (no UDP listening).
- The link panel: an HTTP server on 47821 - 47830 for /info, /pair,
  /pair/confirm, /bye (and /books, /space, /upload - or 507 for
  uploads), the unicast announcement to each BookManager heard every 2 s,
  the code shown, Refuse, the panel closing itself after a pairing.
- Kept between runs (tvOS keeps ~500 KB that is not purgeable): linkId,
  linkTokens (token=id lines; the Delphi reader since zip 697 - and its
  linkNames, id=name, only to show one away), managerHost, the library (addresses,
  places). Books and covers only in the cache (purgeable) - streamed, the
  copies and the books taken from offers there.
- /books every 20 s per paired BookManager up; faint when not reachable;
  /book blocks; /slice for the audio; whole copies in the cache; offers
  taken (into the cache) and /taken.
- The token in every call (header, or `&token=` for the player) and
  X-Link-Client = the TV's name - UNTIL SECTION 12: then no token is sent,
  /info is asked with a nonce and its proof checked before anything else
  goes to that address, and calls carry proofs.
- Added since this list was first written - every one OWED to ReaderTVOS
  and ReaderVega (`notes/ui-design.md` 7 says which):
  - code-only linking (6b): the site's code first, the 6-digit code only
    when the site cannot be reached; Sign out forgets the tokens got by
    ticket. With section 12 the ticket pairing sends no token back: both
    ends make it from the site's secret (12c);
  - the nick (section 2): a BookManager shown by `nick`, else `name`;
  - a pairing kept by the BookManager's ID, not only its name (section 6's
    `linkIds`) - a renamed machine stays paired;
  - what a client checks (5b): never more bytes than the size known, a
    download taken up again only from its own .part, a name or token of
    the other end one line;
  - an id's first address kept while it is heard, a goodbye only from it
    (section 3).

## 10. Web libraries (Public) - beside BookManager

MOVED in zip 753 to notes/Web-libraries.md, whole and with its number
(this note had reached 60 KB): library.json, HTTPS byte ranges, the
reader's own /slice on 127.0.0.1 and its key K, web/public-slice.

## 11. Open, not in the protocol yet

- The version: a change that breaks a reader raises LINK_VERSION, and
  both sides should then say "update BookManager" / "update EpubReader".
  Since link 2 (zip 690) the Delphi reader does: a BookManager below
  LINK_PROOF_VERSION is "<name> needs updating" (12d).
- Nothing is encrypted and the token is sent in the clear on the home
  network (and in /slice's address).
- THE TOKEN IS A BEARER'S AND AN ANNOUNCEMENT PROVES NOTHING (the review
  of 2026-12-05, `notes/book-server.md` 5 and 6): a reader gives its
  token - and, signed in to the link site, a fresh TICKET for the real
  BookManager - to whatever address announced that BookManager's id or
  name (today even /info carries X-Link-Token). DECIDED: section 12. Until
  it is built: an id's first address is kept (section 3), and what is in
  book-server.md 6.
- A lending library (CLAUDE.md, "design for it now"): /books would carry
  a title id, rights, copies free and a loan's due date; a loan taken and
  returned through the link.

## 12. Proof in place of the token (link 2) - DECIDED 2026-12-05; BUILT AND SEEN: the Delphi programs (zips 690, 692, 695), web/link (695), bookmanagerd (fpcBookManager 26)

The owner, 2026-12-05 10:26, of the cure offered for `notes/book-server.md`
6.1 (a reader's token goes to whoever announces its BookManager): "nonce
sounds good". The design below is the writer's, from that answer: CHANGE
IT HERE BEFORE ANY CODE IS WRITTEN FROM IT. Three steps, each useful
alone, in this order: (a) the server proves it holds the pairing before it
is sent anything; (b) calls carry proofs, the token is never sent; (c) a
pairing by ticket sends no token either. Step (c) is what the nonce alone
cannot do (before a ticket pairing nothing is shared to prove with), so it
uses the other cure offered: a secret the link site gives both ends.

Terms: HMAC = HMAC-SHA256 written as 64 lower-case hex digits, the key the
ASCII bytes of the hex text it is made from. K = the pairing's token (32
hex). A nonce = 32 hex digits from the system's secure random source, never
used twice. Ids lower case, as in section 2. Strings joined by ONE blank.
Proofs are compared in constant time (as SameSecret).

THE VERSION: `"link":2` in announcements and /info from a server that
proves pairings (12a). A server of link 2 still takes link 1's token
during the change-over (12d). (Zip 690 took out the `"proof":true` this
section first had beside it: one name for a flag and for the proof's
hex; "link" is the flag.) While 12b and 12c are being built the Delphi
programs say link 2 after 12a alone - they are built from one tree and go
out together; bookmanagerd says link 2 when it does all of 12a - 12c.

WHAT IS BUILT (zip 690, NOT COMPILED - the owner builds): 12a in uLink
(the server's /info; TLinkClient.Prove; LinkHmac, LinkNonce,
LinkServerProof), the Delphi reader asking each paired BookManager when it
is heard (uReaderStreams: one question per BookManager in a thread, the
books faint until proved; asked again when it is heard anew, after 10 s
when it did not prove the pairing or answer, after 60 s when it speaks
link 1) and refusing link 1 (12d) - its ticket
pairing included. SEEN 2026-12-06 14:55 (the Mac's BookManager proved,
the Pi refused). ZIP 692: 12b - every Delphi server
gives a session with its proof and takes signed calls and /slice
addresses (link 1's token still taken); the Delphi reader's calls to
BookManager (uStreamBook: its client, its block reads, the player's
/slice address) are signed - THE TOKEN IS NO LONGER SENT; SEEN
2026-12-06 15:43. ZIP 695 (NOT COMPILED): 12c - the link site gives a
ticket's secret to both ends, /pair/ticket answers a proof and the token
is made at both ends (the reader -> BookManager, BookManager -> Creator).
SEEN 2026-12-06 16:24 (the Steam reader signed out of the link
site, its code claimed, the Mac's BookManager paired by ticket in 0.16 s
and proved). BOOKMANAGERD (fpcBookManager delivery 26): 12a - 12c with
its own SHA-256 / HMAC (common/uSha256.pas, a self-test against the test
vectors above at each start) - SEEN WORKING 2026-12-06 16:54 on the Pi
("Everything works": the reader paired again by ticket, the Pi's books
read). ZIP 697 (NOT COMPILED), THE FIRST HALF OF BOOKMANAGER'S CALLS TO A
READER: the Delphi BookManager gives its id when it pairs by code (to a
reader and to EpubBuilder - bookmanagerd did already), every Delphi server
keeps such a token under the id, and the Delphi reader keeps its pairings
as token=id only - a token=name line of before changed over at the start
by the old linkIds, or forgotten when its id was never learnt (the owner
17:00: "Devices can start from scratch when we update them"). So the
reader's /info can prove a pairing to BookManager - SEEN 2026-12-06
17:12 (MONSTER's reader 697 proved, then listed, against the Mac's
BookManager 697). ZIP 698 (NOT COMPILED): BOOKMANAGER'S CALLS TO A READER
AND TO EPUBBUILDER prove the pairing first and are signed - the token is
never sent by any Delphi program now. A device that holds no pairing with
it answers no proof: BookManager says "not paired - ..." and pairs again,
as after link 1's 401; one that does not prove it otherwise (another id
at the address, a wrong proof, link 1) gets nothing. A pairing EpubBuilder
kept under BookManager's NAME (made before 697) proves nothing: paired
again once. NOT YET: ReaderTVOS, ReaderVega.

### 12a. The server proves itself first (cures book-server.md 6.1)

- `GET /info?client=<the caller's id>&nonce=<N>` - with NO X-Link-Token
  (link 1 sends it even here: that alone gives the token to whatever
  answers). The answer is /info as today, and, when the server holds a
  pairing with that caller:

      "proof": HMAC(K, "link2 server " + <server id> + " " + <caller id> + " " + N + " " + <A>)

  where A is the address and port THE CONNECTION CAME IN ON as the server's
  own socket has it ("192.168.1.20:47821" - Indy's binding, fphttpserver's
  local address; never the Host header, which a relay rewrites). No
  pairing: no "proof", `"paired":false`. K is the LAST pairing's token
  kept under that caller's id (as /pair/confirm and /pair/ticket keep
  them). A nonce that is not 32 hex digits: no proof.
- TEST VECTOR (an implementation checks its HMAC with it):
  K = `0123456789abcdef0123456789abcdef`, server id
  `6f1d2c3b-aaaa-4bbb-8ccc-0123456789ab`, caller id
  `9e8d7c6b-1111-4222-8333-444455556666`, N =
  `00112233445566778899aabbccddeeff`, A = `192.168.1.20:47821` - the text
  signed is those five after "link2 server", one blank between each, and
  the proof is
  `7915ec905401e944dcb83a1d635d4e8951dd68c0920099a72f935adbe37e1099`.
- The caller makes the same HMAC with the address and port IT CONNECTED TO
  (a typed name resolved first and the address called; IPv4 as today) and
  compares. Only then is that address the pairing's: from then on (12b)
  calls go to it. Not proved - no "proof", a wrong one, or an address
  that differs - nothing more goes there: the log says "<id> at <address>
  did not prove our pairing", the books stay faint ("Unavailable").
- WHY THE ADDRESS IS IN IT: a stranger who announces the BookManager's id
  could otherwise pass the reader's nonce on to the real BookManager's
  /info and hand its proof back (a relay). The real one signs the address
  it was reached at, which is not the stranger's.
- WHEN: every time a BookManager comes up (heard anew, at a new address or
  port) - not on every look. bookmanagerd and BookManager ask a reader's
  server the same way before they call it with anything (section 8, a
  phone's link panel): the reader's /info gives the same proof with the
  roles turned round ("link2 server " + the reader's id + ...).
- Cheap for the server (one HMAC), and /info needs no token: limited for
  everybody as the other calls without a token are (5a).

### 12b. Calls carry proofs, the token is never sent (the half of book-server.md 4.2 that can be done without TLS)

- The /info answer of 12a gives, with the proof, `"session": S` (a
  nonce of the server's for this caller) and `"lasts": <seconds>` (600).
  S stays good while it is used: each call that uses it gives it
  another `lasts`; one unused that long is forgotten. A server keeps at
  most a few S per caller - the newest 4 in use, and 4 no call has used
  yet, counted apart (zip 745, bookmanagerd 28: /info is anybody's to
  ask) - and at most 100000 nonces per S (then "session gone"). S is the caller's, not an address's: it is good
  at any of the server's addresses. A caller keeps ONE S per server and
  this program run (the newest), whatever asked for it (uLink
  LinkSessionFor / LinkKeepSession - the Delphi reader's proof of 12a,
  its calls, its player's addresses), so its list calls every 20 s keep
  the S its player uses alive.
- Every call that needed X-Link-Token sends instead:

      X-Link-Id: <the caller's id>
      X-Link-Session: S
      X-Link-Nonce: <a new nonce>
      X-Link-Proof: HMAC(K, "link2 call " + S + " " + <nonce> + " " + <METHOD> + " " + <path and query exactly as sent>)

  The server finds K by the caller's id (never by a name), checks the
  proof and that this nonce has not been used with S (it keeps the
  nonces of S until S is forgotten). Refused: 401 with `"error"` "not
  paired", "session gone" (the caller asks /info again and repeats the
  call once) or "used again". A wrong proof uses no nonce up.
- A PAIRING ENDED AT THE SERVER (zip 828; PicoPanel's "End it", its
  build 100) is not told to the caller: its calls get 401 "not paired" -
  the same 401 as a wrong proof. So a caller takes "not paired" as a
  question, not an answer: it drops S and proves the pairing again (12a).
  Only /info's `"paired":false` (no proof) forgets the pairing - the
  caller never asks again with the old token. The Delphi reader since
  0.0.828 (its row: "not paired - it ended our pairing"); BookManager's
  calls since 698. NOT YET: ReaderTVOS, ReaderVega, the webOS reader.
- THE TARGET SIGNED (zip 692 - the design said "exactly as sent"; an
  HTTP library may write %-escapes differently from what it was given,
  so both ends sign it un-escaped): the request line's target (path and
  query) with each %XX made its byte, the bytes read as UTF-8; '+' LEFT
  AS IT IS (not a space). uLink.LinkUnescape; Swift's
  removingPercentEncoding and PHP's rawurldecode do the same. The method
  in capitals.
- AN UPLOAD (/upload): its body is taken to a .part file before the call
  is complete, so its headers' session is looked at first (no proof yet)
  and the proof checked when the call has come - an upload refused then
  is not kept.
- THE PLAYER'S /slice (a player sets no headers and asks the same address
  for every range): `&id=<caller id>&session=S&proof=HMAC(K, "link2 slice "
  + S + " " + path + " " + offset + " " + length)` in place of `&token=` -
  path as the server reads it from the address (un-escaped, as the book's
  path is), offset and length as written there (decimal).
  Good for that slice only, while S lasts - and a playing book keeps S
  in use. (The reader's own /slice on 127.0.0.1 keeps its run's key.)
- WHAT THIS DOES NOT DO: nothing is encrypted. Whoever is on the network
  still sees the book list and the books, and one who can put itself AT
  the BookManager's address (ARP spoofing) can still pass calls on
  unchanged and read the answers. It can no longer take the token and use
  it later, from anywhere, for anything.
- THE 6-DIGIT CODE (6, 6a) still answers the token in /pair/confirm: seen
  by whoever watches the network at that moment. Left so - the code is
  typed by a person in the same room; noted, not cured.

### 12c. A pairing by ticket sends no token (cures book-server.md 6.2 and 4.1) - BUILT (Delphi + web/link, zip 695)

- THE SITE (web/link): `ticket.php` answers, beside `ticket`, `secret`:
  HMAC(<a key in the site's settings file>, ticket) - nothing new kept,
  the same value made again from the ticket. `check.php` answers the same
  `secret` to the server that shows the ticket. Both over HTTPS, each to
  the installation that is meant to have it. A program of before ignores
  the field. BUILT (zip 695): the key is the settings' `salt` (set once,
  never changed - nothing new to set): secret = ln_hash('ticket secret',
  ticket) = HMAC-SHA256 of "ticket secret|<ticket>" with the salt, 64
  lower-case hex; another kind than the ticket's stored hash, so the
  database holds neither (tools/test_link.py checks it).
- `POST /pair/ticket?client=<id>&ticket=T&nonce=N`: the server asks
  check.php, KEEPS THE PAIRING UNDER THE INSTALL ID THE SITE NAMES (never
  `client` - book-server.md 4.1's cure; bookmanagerd does so already) and
  makes

      K = the first 32 hex digits of HMAC(secret, "link2 token " + <server id> + " " + <reader id>)

  and answers `{"ok":true,"proof":HMAC(K, "link2 paired " + N)}` - NO
  token. The reader makes K the same way from the secret ticket.php gave
  it, checks the proof, and keeps K as a code's token is kept.
- AS BUILT (zip 695): the ids in K lower case - the server's as it
  announces it, the client's install id without braces (the site's form);
  a caller with `nonce` and a site that gave no secret: 403 "the link
  site gave no secret for the ticket - it needs updating" (a token is
  never sent to a link 2 caller); without `nonce` (link 1 - ReaderTVOS,
  ReaderVega) the token is answered as before. The Delphi client
  (TLinkClient.PairTicket) asks nothing without a secret, and refuses an
  answer that carries a token instead of a proof ("it needs updating").
  Both the reader -> BookManager and BookManager -> Creator pairings.
- TEST VECTOR: secret = `00112233445566778899aabbccddeeff00112233445566778899aabbccddeeff`,
  server id `6f1d2c3b-aaaa-4bbb-8ccc-0123456789ab`, client id
  `9e8d7c6b-1111-4222-8333-444455556666` -> K =
  `d84d1dbd54a5a108ed1afd1f24a88a6e`; with N =
  `00112233445566778899aabbccddeeff` the proof is
  `7a3591828e83e390705c261ccb03383deac9cbced6f1044789b8ab12915b8ccf`.
- So whoever relays the ticket learns no token, and a ticket used by a
  stranger pairs the reader's own id only (its pairing then useless to
  the stranger). Asking before pairing by ticket (book-server.md 6.2's
  stop-gap) is NOT needed: code-only linking stays one step.

### 12d. The change-over

- A server of link 2 takes link 2's proofs AND link 1's X-Link-Token
  until the owner turns link 1 off (a setting; later a release that
  drops it), so ReaderTVOS and ReaderVega keep working until each is
  updated.
- A READER OF LINK 2 REFUSES A SERVER OF LINK 1 (DECIDED 2026-12-05
  10:32, the owner chose (1) of: refuse it, or go on sending it the token
  at its pairing's address for a while): /info without `"proof"` (or
  `"link"` below 2) = NOTHING is sent to it - no token, no ticket, no
  /pair/ticket; the reader says "<name> needs updating" (its nick, else
  its name - ui-design.md 5) and its books stay faint. Logged once per
  BookManager per run: "<id> at <address> speaks link 1 - needs
  updating". So THE SERVERS ARE UPDATED FIRST: a Delphi reader of link 2
  sees the Pi's bookmanagerd only once bookmanagerd speaks link 2 - build
  and put both out together (the order below).
- THE ORDER OF THE WORK (each in its own repository): uLink (both halves)
  + BookManager + the Delphi reader, with web/link's `secret`; then
  bookmanagerd (fpcBookManager); then ReaderTVOS and ReaderVega - BEFORE
  their code-only linking (the OWED list), so that is written once.
- TO CHECK BEFORE THE CODE: HMAC-SHA256 on each side - Delphi:
  System.Hash's THashSHA2.GetHMACAsBytes (zip 690 - its TBytes overload,
  the hex written by uLink's own LinkHex: to be seen to give 12a's test
  vector); FPC 3.2.2: no SHA-256
  in its RTL as far as remembered - OpenSSL is loaded on Unix since
  delivery 24, Windows has BCrypt, or a small SHA-256 unit of the
  project's own; Swift: CryptoKit's HMAC<SHA256>; Vega (React Native,
  Hermes): no Web Crypto assumed - a small SHA-256 in TypeScript; PHP:
  hash_hmac. The secure random source: /dev/urandom, and on Windows
  BCryptGenRandom - bookmanagerd (its 24, 29) and the Delphi programs'
  tokens, codes and nonces (uLink.LinkRandom, zip 748; a GUID's digits
  only where the system gives none).
