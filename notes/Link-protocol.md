# The link: how BookManager and a reader talk

Written in zip 458 (2026-11-28) for the tvOS reader (Swift, a repository
of its own), from the Delphi code as it is at zip 457:
demos/common/uLink.pas (TLinkServer, TLinkClient, TLinkFinder,
TLinkWatcher), demos/common/uBonjour.pas, demos/EpubReader/src/
uStreamBook.pas, uReaderStreams.pas, uReaderLink.pas and
demos/BookManager/src/uManager.pas. When those units change, this note
changes with them. Where this note and the code differ, the code is right
and this note is to be fixed.

"Reader" below is any EpubReader (Android phone / TV, iPhone / iPad, the
coming Apple TV); "BookManager" is the Windows program on the user's
computer. Everything is on the home network: plain HTTP, no TLS, no
outside service.

## 1. The pieces

| What | Where | Who |
| --- | --- | --- |
| Announcements | UDP port 47820, one line of JSON every 2 s | BookManager always; a reader only while its link panel is open |
| HTTP server | TCP 47821, else the next free of 47822 - 47830 | BookManager always (its books, to paired readers); a reader only while its link panel is open (pairing, books sent to it) |
| Bonjour service | `_epubunum._tcp` in `local.` | BookManager advertises; iPhone / iPad (and Apple TV) browse |
| Pairing | a 6-digit code shown on the reader, typed into BookManager | once per reader and BookManager; kept by both |

One token per pairing, made by the READER, works BOTH ways: BookManager
calls the reader's server with it, and the reader calls BookManager's
server with it.

Constants (uLink.pas unless said):

| Name | Value | Meaning |
| --- | --- | --- |
| LINK_DISCOVERY_PORT | 47820 | UDP announcements |
| LINK_HTTP_PORT | 47821 | first HTTP port tried; up to +9 |
| LINK_VERSION | 1 | "link" in /info and announcements |
| LINK_GONE_SECONDS | 10 | a peer not heard this long is gone |
| LINK_PAIR_MINUTES | 5 | a pairing code's life |
| LINK_RANGE_MAX | 16 MiB | most bytes one /book call with a length gives |
| STREAM_BLOCK (uStreamBook) | 512 KiB | the reader's block size for a streamed book |
| STREAM_BLOCKS_KEPT (uStreamBook) | 32 | blocks a streamed book keeps in memory (16 MB) |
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
  readers as" ([Link] Nick), at once. bookmanagerd: OWED (its admin's
  Rename changes the NAME today).
- App names: `BookManager`, `EpubReader`, `EpubBuilder`.

## 3. Announcements (UDP 47820)

One UTF-8 JSON object a datagram, every 2 s:

    {"link":1,"app":"BookManager","name":"BookManager on MONSTER","nick":"Bedroom server","id":"<id>","port":47821}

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
   host + port; ask the host's IPv4 addresses (169.254.* left out). Every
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
   BookManager's Send to device tab shows its address.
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
  - `X-Link-Token: <token>` - every call but /info and the pairing ones.
    A player that sets no headers puts it in the query: `&token=`.
  - `X-Link-Client: <URL-encoded name>` - who calls (the reader's device
    name); BookManager's Reader tab names a streaming reader by it.
- WHAT A CALLER SAYS IS MADE SAFE BEFORE IT IS KEPT OR SHOWN (zip 659;
  bookmanagerd from its first delivery): `client` and `X-Link-Client`
  are one line of at most 80 characters - a control character becomes a
  blank, the rest is cut - and in `client` an `=` becomes `_`. Send an id
  or a name that needs none of it (a reader's id is a UUID).
- A call that is not /upload needs NO BODY: everything is in the address.
  A server keeps at most 64 KiB of one and drops the rest (zip 659). At
  most 100 connections at a time; a caller that sends nothing for 2
  minutes is hung up on.

### Calls

| Call | Token | Answer |
| --- | --- | --- |
| GET /info | no | `{"link":1,"app":..,"name":..,"nick":<when given>,"id":..,"paired":<the token sent is good>,"ticket":<takes link-site tickets>}` |
| POST /pair?client=NAME | no | the server shows a code (OnPairCode); `{"ok":true,"message":"Type the code ... shows"}`. While a code is still good the SAME code stays (its wrong codes kept; shown again on the server at most every 10 s - zip 659); 429 for 30 s after a code was ended by wrong codes, doubled each time up to an hour, until a pairing works or an hour has passed since the last wait ended (zip 659) |
| POST /pair/confirm?client=NAME&code=NNNNNN | no | `{"ok":true,"token":"<32 hex>"}`; 403 wrong code (5 wrong = the code ends: "ask again"), none offered / run out, "the connection was refused on <app>" |
| POST /pair/ticket?client=ID&ticket=T | no | pairing by the link site: EpubBuilder (BookManager its client), BookManager since zip 636 (a reader its client - 6b); 404 when the server is in no account; 403 at once, and not counted, for a ticket that is not 64 characters; 429 after 5 tickets the site refused in a minute from ONE address or 30 from all (zip 659; bookmanagerd 24 - before: 5 from all, anything counted) |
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
its fetch folder, all sub folders) or offered to the caller.

## 6. Pairing

The reader's link panel ("Get books from BookManager") starts the
reader's server (app EpubReader) and its announcements (unicast to the
BookManagers heard, on iOS). Then:

1. BookManager hears the device announcing. The device chosen on its
   Reader tab (the one of last time, else the only one heard), heard and
   not paired, is asked at once: BookManager POSTs
   `/pair?client=BookManager%20on%20MONSTER` to the reader.
2. The reader shows a 6-digit code (5 minutes). Refuse on the reader =
   RefusePair: the next confirm gets 403 "refused".
3. The user types the code into BookManager; BookManager POSTs
   `/pair/confirm?client=...&code=...`.
4. The reader makes the token (a GUID's 32 hex digits), keeps
   `token=client` (its `linkTokens`: token=BookManager's NAME, a line a
   pairing) and answers it.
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
  BookManager's NAME as for a code. Then neither needs the site.
- FIRST WAY IN (DECIDED): with no BookManager paired, the reader offers
  the link site's code first; the 6-digit code (6, 6a) stays the second
  way - no account, no internet, a guest's device.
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
- PLAYING ITS AUDIO: the audio stored in the EPUB uncompressed (STORED -
  EpubBuilder's books always): find the entry's data in the file (the
  local header at the entry's offset: 30 bytes + name length + extra
  length; AudioInBook), then give the player
  `http://host:port/slice?path=P&offset=<data offset>&length=<size>&type=audio/mp4&token=<token>`.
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
  linkTokens (token=name lines), managerHost, the library (addresses,
  places). Books and covers only in the cache (purgeable) - streamed, the
  copies and the books taken from offers there.
- /books every 20 s per paired BookManager up; faint when not reachable;
  /book blocks; /slice for the audio; whole copies in the cache; offers
  taken (into the cache) and /taken.
- The token in every call (header, or `&token=` for the player) and
  X-Link-Client = the TV's name.

## 10. Web libraries (Public) - beside BookManager

Not BookManager's link: a library of read-along books on the web, read
by HTTPS byte ranges with nothing set up - no pairing, no token, no
account. The Apple TV reads it since ReaderTVOS zip 37 (Libraries,
LibraryChooser, StreamLibrary, RemoteFile, RangeAudio there); the Delphi
reader on an iPhone / iPad since zip 471 (uStreamBook: WEB_LIBRARIES,
library:// names, the list, the blocks, the copy kept; uMain: Select
library, the library shown - the device's own books always shown beside
it), its audio through its own /slice since zip 472; Android phones,
tablets and TVs since zip 480 (the same code - only uMain's gates
opened); the desktop reader since zip 484 (Public and Downloaded; its
audio through the same /slice, opened by FFmpeg); BookManager there too
since zip 487 (the link, pairing and streaming; its name the computer's,
COMPUTERNAME / HOSTNAME). Select library's rows (zip 499, owner 2026-11-30: the paragraph
above them left no room on a TV): BookManager "Your own books", Public
"Free older books", Downloaded "Books you've copied here" - the Apple TV's
chooser may use the same words.

- THE DIRECTORY: the libraries a reader offers. Built in today, one
  entry - Public: id `public`, a name, a description, its list's
  address. Later read from the web (publishers' own libraries, some
  asking for protection - the lending library's open policy question).
- SELECT LIBRARY replaces "Get books from BookManager": BookManager, a
  web library, or (the Delphi reader, zip 483 - owner 2026-11-30 05:13)
  DOWNLOADED: the device's own books, every one read from a file there
  (downloaded, taken from an offer, sent by the link panel, its own
  folders), and only there - BookManager and the web libraries then show
  only their streamed books (id `downloaded`); the choice kept. None chosen yet: BookManager when the
  reader is paired with one, else Public (a new install - and App
  Review - sees Public's books at once). BookManager chosen with no
  paired BookManager on the network opens the link panel.
- THE LIST, `library.json` (testing: https://public.libunum.com/library.json
  in the R2 bucket librivox-library; for real it will come from
  library.epubunum.com - owner 2026-11-29 13:54):
  `{"library":1,"name":"Public","books":[{"path":"a-scandal-in-bohemia.epub","downloadable":"always","streamable":true},...]}`.
  `path` is a name beside the list or an https address of its own;
  `downloadable` / `streamable` as in section 7 (every LibriVox book:
  always / true - owner 2026-11-29 19:04);
  `size` (bytes) is optional - a book without one is asked
  `Range: bytes=0-0` once and its size read from `Content-Range`
  (`bytes 0-0/27390464`). Title, author and cover come from the book
  itself, as for BookManager's. A web library is asked for its list only
  while it is the library shown (nothing goes to the web for a user who
  never chooses it), again every minute until it answers; the list is
  kept between runs, its books faint until it has answered this run.
- A BOOK's name: `library://public/PATH` (PATH URL-encoded), beside
  BookManager's `bookmanager://ID/PATH`.
- THE CHOICE kept: the Apple TV's ReaderSettings.library, the Delphi
  reader's "library" in EpubReader.json (`bookmanager`, `public`; none =
  the default above).
- READING: the same 512 KiB blocks as /book, as `GET` with
  `Range: bytes=a-b` - 206 and exactly those bytes (R2 serves them;
  Cloudflare does not cache .epub by default - every read is an R2
  read, 10 M a month free).
- THE AUDIO: there is no /slice; the player is given an address of the
  app's own and a loader answers its byte requests with ranges of the
  book shifted by the stored audio entry's offset (on the Apple TV an
  AVAssetResourceLoaderDelegate, 512 KiB pieces - one R2 read each). The
  Delphi reader (zip 472) serves a /slice of its own on 127.0.0.1
  (47840 - 47849): `http://127.0.0.1:PORT/slice?book=<library:// name,
  URL-encoded>&offset=N&length=L&type=audio/mp4&key=K` (K made each run),
  BookManager's /slice's answers (206 + Content-Range, Accept-Ranges),
  its bytes fetched as 512 KiB Range blocks while the player takes them -
  every player takes an http address (AVPlayer, Android's MediaPlayer,
  FFmpeg). Since zip 486 a call is answered from the whole copy in the
  cache when it is there (the web's blocks took 11 s to the first sound
  on a desktop with the copy already in); each call logged ("slice:
  <book> bytes A-B (N) of the audio - from the copy here / the web").
- THE WEB'S OWN /slice (EpubUnum zip 544): a Cloudflare Worker beside the
  bucket (web/public-slice) answers `GET /slice?path=P&offset=N&length=L
  [&type=T]` as BookManager's /slice (section 5): P is the book's path in
  the list (its key in the bucket), a Range RELATIVE TO THE SLICE (206 +
  Content-Range), none = 200 and L bytes; no token; CORS allowed. Its
  address: https://epubunum-public-slice.libunum.workers.dev/slice
  (deployed 2026-12-01), and https://public.libunum.com/slice once its
  route is made (zip 545). For readers whose player cannot be
  given an address of the app's own: ReaderVega on Vega (no server in a
  React Native app without native code), a web reader on LG / Samsung
  TVs (notes/OtherPlatforms.md 6a). The Apple TV and the Delphi readers
  keep their own ways.
- A BOOK'S IDENTITY is its package's dc:identifier (ReaderTVOS zip 41):
  the reading place and the Recent time are kept under "id:" + it, so
  the same book in BookManager's library and Public's is one book. The
  Delphi readers still key by file name (RecentIndexOf, the index's and
  covers' MD5 of the name).
- HTTPS only (Apple's ATS allows plain http on the local network only).

## 11. Open, not in the protocol yet

- No version check beyond `"link":1`: a change that breaks a reader raises
  LINK_VERSION, and both sides should then say "update BookManager" /
  "update EpubReader".
- Nothing is encrypted and the token is sent in the clear on the home
  network (and in /slice's address).
- THE TOKEN IS A BEARER'S AND AN ANNOUNCEMENT PROVES NOTHING (the review
  of 2026-12-05, `notes/book-server.md` 5 and 6): a reader gives its
  token - and, signed in to the link site, a fresh TICKET for the real
  BookManager - to whatever address announced that BookManager's id or
  name. The cure is the link's to make: the server proves it knows the
  token before it is sent anything (a nonce and a hash of token + nonce
  in /info), and calls carry such a proof instead of the token itself;
  for a ticket, a secret the site gives both ends. Until then: an id's
  first address is kept (section 3), and what is in book-server.md 6.
- A lending library (CLAUDE.md, "design for it now"): /books would carry
  a title id, rights, copies free and a loan's due date; a loan taken and
  returned through the link.
