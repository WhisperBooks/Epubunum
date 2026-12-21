# Web libraries (Public) - beside BookManager

Section 10 of notes/Link-protocol.md until zip 753 (2026-12-08), moved
here whole when that note reached 60 KB: what is written "Link-protocol
10" or "section 10" anywhere - in the code's comments too - is this
note. It is not the link (no pairing, no token) and changes when
uStreamBook's web libraries or web/public-slice change. A section
number below without a file's name is notes/Link-protocol.md's.

## 10. Web libraries (Public)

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
COMPUTERNAME / HOSTNAME). The rows of Library ("Select library" until 0.0.827; zip 499, owner 2026-11-30: the paragraph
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
  THE FIRST REAL BOOKS (EpubUnum zip 796, 2026-12-14): tools/r2_upload.py
  puts EpubBuilder's books for PublicRead's list into the bucket with
  rclone, each named by its title's slug (`war-and-peace.epub`; a title
  of several books `-1`, `-2` ... - `the-forsyte-saga-1.epub`), and
  writes `library.json` from the list already there, every book with
  its `size`, uploaded after the last book.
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
- THE WEB'S OWN /slice (EpubUnum zip 544; since zip 800 the Worker also
  serves library.json and the books, the library's only way in - the cap,
  "Costs, a cap and caching" below): a Cloudflare Worker beside the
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

## Costs, a cap and caching (EpubUnum zip 798, 2026-12-14)

Read from Cloudflare's pages and the owner's dashboard 2026-12-14 12:00 -
12:23, with the first real books going up (zips 796 - 797). Nothing here
is set up but the budget alerts.

- WHAT IT COSTS NOW: storage about 24 GB (51 books) - 10 GB-months free,
  the rest $0.015 a GB-month: about $0.21 a month. The dashboard's banner
  (the R2 page): $0.0185 for NEW pay-as-you-go subscriptions from 1
  January 2027; existing ones (his) keep $0.015 until 15 March 2027.
  Reads: one 512 KiB block = one Class B read; 10 M a month free (about
  5 TB streamed - War and Peace read through is about 3,600), then $0.36
  a million. Egress free. The owner (10:33): "Anything under 10GBP is
  nothing to worry about".
- NO HARD CAP ON R2: Cloudflare's spending limits (Billing > Spend limits,
  beta) cover only Workers and Durable Objects; a BUDGET ALERT only
  e-mails. SET: Billing > Billable usage > Budget alerts - one there
  already (Cloudflare's default, $10 = about GBP 8, the owner's line);
  a second at $5 offered. Workers stays on the FREE plan: its 100,000
  requests a day is a free cap on /slice ("leave Workers on Free").
- THE KILL SWITCH (the owner's menu, 2026-12-14 12:34): R2 > the bucket
  librivox-library > Settings > Custom Domains > the "..." at the end of
  public.libunum.com's row > DISABLE DOMAIN (the menu: Manage Cloudflare
  DNS, Configure options, Disable domain, Remove domain). Public is off
  at once - every book and library.json refused, no read made - and
  turned on again from the same menu, the domain, its DNS record and
  minimum TLS 1.2 untouched. NOT "Remove domain": that deletes the
  domain and its DNS record (connected again: Add, wait for Active - the
  page reloaded before Continue turns blue - TLS 1.2 set again; zip 467).
  It does NOT stop the Worker (it reads the bucket by its binding, at its
  workers.dev address and - since zip 800 - the route public.libunum.com/*,
  WHICH MAY WELL STILL ANSWER with the custom domain disabled: try it):
  for everything off, also Workers & Pages > epubunum-public-slice >
  Settings > Domains & Routes - workers.dev off, the route removed (the
  Free plan's 100,000 requests a day cap it meanwhile; no reader under
  test uses it). Also the way to take everything down while a takedown
  is looked at.
- THE CAP (zip 800 - the owner 12:39 "we have a worker - that can cap?",
  12:42 "y"): the Worker's route is the whole of public.libunum.com/*
  and it serves library.json and the books as well as /slice - the SAME
  ADDRESS, no reader changed (zip 798 had thought a new address and a
  release each were needed). The Workers Free plan's 100,000 requests a
  day caps the R2 reads (about 3 M a month at most, inside the free 10 M):
  storage is then the whole bill. THE ROUTE MUST BE FAIL CLOSED (fail
  open = past the limit straight to the bucket, uncapped). Past the limit
  Public answers error 1027 until midnight UTC; about 50 GB a day.
  web/public-slice/README.md has the deploy and the check that the
  Worker, not the bucket, answers. DEPLOYED AND CHECKED (the owner,
  2026-12-14 afternoon, zip 800 applied on the Mac first - the first
  deploy carried the old /slice* route): wrangler lists the route
  public.libunum.com/*; the dashboard's Edit route shows it FAIL CLOSED
  (the default; Cancel, never Save, on a stale page); workers.dev off;
  curl -I shows "access-control-expose-headers: ... ETag" (only the
  Worker sends it) and a range read of a book gives 504b 0304 (a ZIP's
  first bytes).
- CACHING - NOT NOW (nothing to save inside the free 10 M reads), and
  limited: .epub is not among Cloudflare's default cached extensions and
  JSON is never cached by default, so every read is an R2 read today;
  the Free plan caches a file only up to 512 MB - 17 of the 51 books are
  bigger (War and Peace 1.8 GB, Les Miserables 1.9 GB). Origin Range
  Requests (a Cache Rule setting, all plans, new in 2026) fetches large
  files from the origin in ranges; whether it gets past the 512 MB limit
  is NOT said on its pages - try it before counting on it.
  WHEN THERE ARE USERS: one Cache Rule on public.libunum.com - *.epub
  eligible for cache, a long edge TTL, Origin Range Requests on;
  library.json NOT cached. Names are titles only (zip 796, "Slug
  only"), so A BOOK BUILT AGAIN UNDER ITS OLD NAME (Winnie-the-Pooh in
  January, a-christmas-carol.epub already) NEEDS ITS ADDRESS PURGED from
  the cache after the upload, or readers get the old bytes - and a
  reader's own kept copy of the old book must be removed too.
- STORYTELLER (asked 11:58): its apps read EPUB files ON THE DEVICE or
  from a Storyteller server - not an address or a bucket. A book can be
  tried in it by downloading it (https://public.libunum.com/<name>) and
  opening it from Files. Its author has said its player finds the
  narrated place by Storyteller's own markup, not only the Media Overlays
  rules - our word-level overlays (eu-wN spans) may play with the
  highlight wrong: NOT TRIED.
