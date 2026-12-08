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
