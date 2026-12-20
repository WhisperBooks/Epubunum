# PicoPanel - what its session found in the reader

PicoPanel (WhisperBooks/PicoPanel) is a small board (RP2350) with a card
of books and link 2's server in its firmware: to a reader it is one more
BookManager ("PicoPanel-f204"). Its session cannot change this
repository; what it saw of the Delphi reader is here, taken over in zip
809 from its notes/handoff-epubunum.md with the same section numbers
(sections 0 - 9), and in zip 821 its sections 10 - 14 as they stood on
2026-12-19 22:47 (PicoPanel at c. its build 77).
NOTHING HERE IS DECIDED OR BUILT but what its State says (zip 810: 9's 1
and 2; zip 821: 12, 13 and the reader's part of 14). "SEEN" is from the
logs or the owner; "to look at there" means here, in epubunum.

## What is open, the worst first

| Section | What | State |
|---|---|---|
| 13 | A house with a PicoPanel alone cannot pair the reader: with nothing paired the link site's box was the only way on | Read in the code and seen by the owner. BUILT IN ZIP 821 (the libraries' list always; a library heard is paired by the code IT shows, Link-protocol 6a), not compiled, not run |
| 12 | Nothing forgets a pairing; two rows of one name; "pairing through your account" said of a panel that takes no tickets | Seen. BUILT IN ZIP 821 (Forget it on a row not on the network; the id's end after a name two have; a library whose /info says no tickets is "not paired"), not run |
| 14 | Pairing thought through again: one screen of libraries, the code always the library's, the link site an extra | A PROPOSAL with the owner's "Yeah" to its direction. THE READER'S PART BUILT IN ZIP 821; what is left is under 14 below |
| 11 | An audiobook's facts read three times, its index taken twice (21 s to the sound) | Seen in the ResTouch's log. Open |
| 10 | The player kept open after a book is closed; 28.5 s to the first sound of a 29-hour .m4b | 10.4 DONE (zip 819, seen). 10.2 likely the same mend; 10.3 open |
| 9 | Android: a streamed book's sound is opened in the window's thread - the reader freezes on a slow network and Android closes it | PROVED by Android's own record, 2026-12-19. BUILT IN ZIPS 810 - 811, not run yet (seen again 11:14 on 0.0.809, without them) |
| 9 | The cache's copy starts 10 s after the sound is ASKED for, not after it plays | Read in the code and seen. BUILT IN ZIP 810 (10 s after it is heard), not run yet |
| 9 | Another book's copy is dropped before the new one is in | Seen. Open |
| 4 | A Cancel of a download takes 60 s to end; no Download in the menu meanwhile | Seen. Open |
| 1 | A whole-book fetch that the screen does not show | Seen; 4 may explain a part. Open |
| 2 | A 503 from a busy BookManager is taken as a failure, no second try | Seen. Open (PicoPanel holds such a call 5 s since its build 36) |
| 5 | The same book asked again from 0 while its first send runs | Seen. Open; its three 401s are likely explained (8) |
| 6 | Books moved from one server to another hidden in the reader | The owner's report. Not looked at |
| 8 | A 503 to /books ("no card") must leave the reader's books as they are; two servers of one name | To check |
| 7 | A download that keeps nothing, for timing a TV without room | The owner's idea. Not decided. Its last paragraph is out of date: PicoPanel has /slice since its build 62 |
| 3 | No block reads while PicoPanel sends a whole book | A limit of PicoPanel's when written (build 32) |

## 0. The owner's direction (2026-12-17 13:36)

"Download/Upload is not the main focus of the PicoPanel - streaming
is. To get media on the thing the recommended method will be to copy
them to the SD. File transfer is a fallback method." What matters most
between the reader and PicoPanel is streaming: block reads, and the
reader's background preparation alongside its reading.

## 1. A download the reader does not show

After a Cancel and the book asked again, the reader was fetching the
whole book (PicoPanel's log: "sending ... from 0, 836614532 bytes",
11:03:08) while its screen showed no Download for that book and no
progress - the book was in its downloading list (uStreamBook.pas,
StreamDownloadBook: "it is being downloaded already"). Earlier
(10:42:18), a few seconds after a Cancel and some block reads, a send
FROM 68549920 to the book's end began that nobody had asked for on the
screen - likely a fetch of the reader's own (a resumed download, or its
stream cache) - and the owner's next Download was refused by PicoPanel
(below). The owner: "the reader appears to think I've already got it or
something as there's no download option. This also happened before".

To look at there: what the reader fetches after a Cancel and after its
block reads, and whether a download in progress is always shown with
its progress and its Cancel.

## 2. Asked again at once after a Cancel

PicoPanel sends one book at a time (its card has one stream). After a
Cancel it lets go when the reader's connection closes (its log:
"stopped by the reader"); a Download pressed again before that close
comes, or while a fetch of the reader's own runs, gets 503 "another
book is being sent - try again". The owner saw that message. Asked again
11 s after a Cancel, it was taken.

To look at there: Download held back until the cancelled fetch has
really ended; a 503 from a BookManager answered with a wait and a retry
(or "busy, try again"), not a failure.

Seen again 11:37:21 (the SHIELD's log): the reader's background
preparation ("prep: preparing Harry_Potter_and_the_Half-Blood_Prince.
epub" - 512 KB block reads from PicoPanel) began 0.1 s before the
owner's Download of another book; PicoPanel was mid-block and answered
503; the reader said "Not downloaded" and did not try again. PicoPanel
now (its delivery 36) holds such a request up to 5 s for its stream,
so this one would go; a retry on the reader's side still helps every
BookManager that is briefly busy.

## 3. Block reads during a download

While a book is being sent, PicoPanel answers 503 to every book
request - a block read of another book (streamed reading) included. The
Zero's bookmanagerd may not have this limit. Either side may change:
noted, not decided.

## 4. A Cancel takes a minute to end

2026-12-17 (the SHIELD's debug log, reader 0.0.808): "Cancel pressed"
at 11:47:12.807, "cancel asked for at 172 of 797 MB" - and "not
downloaded - cancelled (the fetching stopped 60.1 s after Cancel)" at
11:48:12.882. PicoPanel's log has the reader's close about a second
after the Cancel and PicoPanel then abort the connection (a reset), so
the fetching thread was not waiting on PicoPanel for that minute - 60 s
looks like a read timeout that the Cancel does not cut short. Until it
ends the book stays in the downloading list: no Download in its menu
(the owner's photo, 11:48:11: "Cover of this book" alone) - what the
owner took for "it thinks I've already got it". To look at there: a
Cancel that ends the fetch at once, or the menu offering Download (or
"cancelling...") meanwhile.

## 5. /slice refused, then the book asked four times (2026-12-17 18:39)

PicoPanel's /log (build 47 on the Plus 2 W / ResTouch, link 2; its
notes/spike.md 20). The reader read Order of the Phoenix (798 MB) by
block reads, all taken; then, at 18:39:30, three GET /slice refused 401
"not paired" - from the same reader, seconds after its block reads
were accepted. PicoPanel has no /slice yet (it would have answered 404
"no such call" to a call that passed its check), so those calls failed
the pairing check itself: signed with an id PicoPanel has no pairing
for, a nonce or proof it did not accept, or not signed at all.
PicoPanel's build 47 did not log which; its delivery 49 does ("link:
refused 401 (not paired - <why>)").

Ten seconds later (18:39:40) the whole book was asked for, and then
again from byte 0 at 18:40:12, 18:40:47 and 18:41:28 while that first
send was still going at about 1.5 MB/s (bytes acknowledged
milliseconds before each) - each held 5 s, then 503. Whether that was
the reader retrying by itself or the owner's Download pressed with the
first send not shown (1, above) - the reader's log would say.

To look at there: how /slice calls are signed (against /book's, which
pass); what the reader does after a 401 "not paired" on /slice (falls
back to downloading the book?); and asking for a book from 0 while its
own download of it is still arriving.

## 6. A book moved between servers can be hidden (the owner 2026-12-17 23:31)

The owner's Windows reader (MONSTER, Win64) would not pair with
PicoPanel until its old reader config was moved aside. His reading:
"removing books from one server and adding them to another can hide
them from reader - needs investigation". What PicoPanel sends, for
comparing with what the reader keeps: /books gives each book as path,
name, folder ("Books"), size, modified - no book id (the catalogue's row
id stays in the panel); the same file on two servers is the same entry
but for the server's id. And server ids moved too: until 17:55
2026-12-17 the ResTouch's card carried the Presto's id (two panels, one
id, two addresses), then its own (b304f604-...). To look at there: what
the reader stores per book and per server, and what hides a book that
another server now lists - the old config the owner moved aside is the
evidence.

## 7. A download that keeps nothing - for timing where a book cannot be kept (the owner 2026-12-18 00:49 - 00:52)

The owner: the Ember32 (the Amazon Ember 32" TV, Fire OS 8 - the Delphi
reader's Android 32-bit build) "is basically a FireTV Stick with a TV
built around it. Quite likely this will not be able to download an
antire 800M book ... It may be a good idea to simulate a download -
i.e. do everything but store it." And (00:52): "this apploes to other
builds as well such as WebOS, Vega and possibly TVOS which are their own
repos".

WHY PICOPANEL WANTS IT: a panel will sit beside such a TV in a room far
from the router - both ends on a weak signal (the owner 00:42: "exactly
the kind of placement" of home use; PicoPanel's CLAUDE.md, MEASURING).
PicoPanel can time its own sending to a PC there, but the reader's
radio, its fetching and its link code are only in the test when the
reader itself asks for the book - and it cannot, where there is no room
to keep it.

WHAT THE READER DOES TODAY (read in epubunum at 3d47395, 2026-12-18 -
Link-protocol.md 7, demos/EpubReader/src/uStreamBook.pas; not run):
- 1 GiB is always left free (STREAM_KEEP_FREE). Download book is
  refused when the book would leave less: Order of the Phoenix
  (836614532 bytes, 798 MB) wants about 1.8 GiB free.
- The copy in the cache is made only when the book fits in half of what
  is free beyond that 1 GiB (the copies kept counted in): about 2.6 GiB
  free for the same book with no other copy there.
- Every whole-book fetch (Download book, the cache's copy, an offer
  taken) goes through FetchWhole, which logs each tenth of the book and
  takes a rate cap.
- The Ember32's own free space is not known here - its log's "no room:
  N MB free, ..." line says it.
- notes/OtherPlatforms.md: "All the "other" readers STREAM ... None
  keeps copies until it can read the free space" - the Apple TV's
  (ReaderTVOS), the Vega sticks' (ReaderVega), a web reader for webOS
  and Tizen (proposed).

ASKED, for epubunum to decide how:
1. THE DELPHI READER: a fetch of a whole book that keeps nothing - the
   same calls, the same pacing as a real download (GET /book?path=P&
   offset=N to the book's end), every byte counted and thrown away, no
   room asked for; its log the same lines as a download's ("download:"
   each tenth) and at the end the bytes, the seconds, the MB/s and what
   failed on the way. Reached from somewhere a tester can find on a TV
   with a remote. Nothing changes on the wire: to PicoPanel (and
   bookmanagerd) it is a download.
2. THE OTHER READERS, EACH IN ITS OWN REPOSITORY (ReaderTVOS,
   ReaderVega, the web reader when there is one): the same test, by the
   same calls - they stream only, so it is the one way to time a whole
   book to them at all. Their sessions take it from epubunum's notes;
   PicoPanel's session cannot reach them.
3. A SECOND MEASURE THAT NEEDS NO CODE, for whoever tests first: open
   the book on the device and read it - PicoPanel's /log times every
   512 KiB block ("link: ... bytes in ... s"). That is the streaming a
   TV really does; the fetch above is the sustained load beside it.

WHAT THIS SHOWS UP IN PICOPANEL (its own to do, said here because it
decides what such a reader can do at all): PICOPANEL HAS NO /slice YET
(5, above). A reader that keeps no copy plays a book's audio only
through the server's /slice (Link-protocol.md 7, PLAYING ITS AUDIO) -
so a streaming-only reader (the Ember32 without room, and every "other"
reader) can read a PicoPanel's book but, as read there, not play its
sound. Read in the protocol and the reader's code, not tried on a
device: what the reader does when /slice answers 404 is epubunum's to
say (5 asks the same of a 401).

## 8. PicoPanel's name, nick and "no card" since its build 56 (2026-12-18)

What a reader now sees of a PicoPanel - done in PicoPanel at the
owner's word (09:06 "go ahead"), for epubunum's notes to take or put
right:

- ITS NAME IS ITS OWN: "PicoPanel-" and the last four digits of its id
  ("PicoPanel-f204"), where every panel was "PicoPanel". Why: Link-
  protocol.md 6 has the reader find its token by the NAME - two panels
  of one name were one to it. A pairing made with a panel before its
  build 56 is under the old name. To look at there: whether the Delphi
  reader's linkIds (zip 649) carries such a pairing over by the id, and
  what two BookManagers of ONE name do to it at all (bookmanagerd on
  two machines of one name would be the same case).
- ITS NICK: "nick" in its announcements and /info when its owner gave
  one (port 8000's /nick/TEXT) - as Link-protocol.md 2 has it. Up to 32
  bytes of UTF-8, no control character, quote or backslash.
- NO CARD IS NOT "NO BOOKS": /books and /book answer 503 {"ok":false,
  "error":"no card in the panel now - its books are not gone"} while
  the panel has no card (or cannot read it). Until build 56 /books
  answered 200 with an empty list. The owner 08:57: "every ejection/
  insertion cycle causes the reader to re-fetch the books even if none
  have changed". To look at there: that a 503 to /books leaves the
  reader's books as they are (7: "a failed list does not undo that"),
  how they are shown meanwhile, and WHAT IS READ AGAIN when books come
  back that the reader has seen before - their details are known by
  server id, path and size, and nothing of those changed.
- SINCE BUILD 59 a second 503, with the card in: "the card's books cannot
  be read just now - they are not gone" - a read failed, or a damaged
  catalogue is being made again; ask again, it mends itself within
  seconds when the card is sound. A /books list may also be CUT short
  (the connection closed before its Content-Length) when a read fails
  halfway: a list that failed, not a short list.
- SINCE BUILD 60 a reader that cannot listen pairs itself (Link-protocol.md
  6a): POST /pair and /pair/confirm, the code on the panel's screen, the
  token kept under id= (or client= when that is the id). Run on a PC
  with ReaderWebOS's own Link.ts (c658932) against the panel's link.c:
  paired, proved, the books listed, blocks read. Not seen on a TV. Its
  sound needs /slice: since build 62, below.
- SINCE BUILD 62 /slice: signed in its address (12b) or by the headers, by
  Range relative to it, 206 / 200 / 416 as bookmanagerd, HEAD too. Three
  sounds at a time for a panel: the same reader's fourth ends its own that
  has moved least, another reader's is answered 503 "others are listening
  already - try again". A paused player keeps its connection 30 minutes.
  SECTION 5's THREE 401s ARE LIKELY EXPLAINED: until 62 the panel did not
  know a proof in the address - "not signed at all", for any /slice so
  signed (read in the code, the SHIELD's own calls not seen).
- SINCE BUILD 60 a panel may be DOWN for its tests: "bye" twice, then no
  announcement and every connection refused, until it announces again.
- NOT CHANGED: /books' entries - path, name, folder, size, modified; no
  book id, no hash. The owner 09:04, on the reader's library store: "it
  should be possible to find out which server(s) had a book as there
  may be multiple copies". If the reader wants more from a server to
  know one book on two of them (a hash of the file, the EPUB's own
  identifier), PicoPanel can give it - a hash costs it some six minutes
  of card reading for an 800 MB book, once, kept in its catalogue.

## 9. The Android reader frozen, then closed, while a streamed book's sound is opened (2026-12-19 01:29)

SEEN: the SHIELD's reader 0.0.808 (its log says "140a591": built with zip
808 in before that was committed - the code is 3d47395's), Order of the
Phoenix (798 MB) streamed from a PicoPanel (build 68) at a weak signal
(-71 dBm, some 0.3 MB/s). Play pressed: the window dead, then the reader gone.

ANDROID'S OWN RECORD (adb shell dumpsys dropbox --print data_app_anr, 01:29:55):
"Input dispatching timed out ... is not responding. Waited 5000ms for
KeyEvent". The main thread, at 01:29:51:

    android::MediaPlayer::prepare()
    android.media.MediaPlayer.prepare
    com.embarcadero.rtl.ProxyInterface.dispatchToNative

THE CAUSE, read in the source: TfrmMain.OpenClipAudio (uMain.pas) calls
FPlayer.OpenUrl in the window's thread; TAndroidReaderPlayer.Open
(uPlayerAndroid.pas) calls setDataSource and then prepare, which returns only
when the player has read enough of the audio OVER THE NETWORK. The reader's
log: "clip 0: opening its audio" at 01:29:27.729, nothing more from that
thread after .28.405. Any slow server does this, not PicoPanel alone; with the
book on the device (OpenPart) prepare reads a file and is quick. Zip 321 met
the same close by Android for a copy made in that thread.

TO DO THERE (1 AND 2 BUILT IN ZIP 810 - CLAUDE.md's section; 3 open):
1. prepareAsync with its listener (or the open in a thread), the window
   saying "opening the sound ..." with a way to cancel; getDuration, the seek
   and start only once it is prepared; an error or too long a wait said.
   The iOS player does it so already (uPlayerIOS.pas: StartAt keeps the
   place in FPendingFrom until Ready, Watch starts it) - read in the code.
2. THE COPY (StreamCacheBook) begins 10 s after the sound is asked for, not
   after it plays: here it took the network while prepare was still waiting.
   Begun when the sound has started, it is "the sound first" as meant.
3. That copy had first dropped another book's copy (1000 MB) to make room,
   and then failed after 4 MB: room made when the new one is in, or nearly?
4. Its "Read timed out" came 13.5 s after it began, with a 60 s timeout set
   (TLinkClient) and bytes still being acknowledged each second on PicoPanel's
   side - and one second after Android's dump of all threads. LIKELY, NOT
   PROVED: the dump's signals broke the select, and Indy took that for a
   timeout. If so it is a result of the freeze, not a cause.

## 10. With 9 mended: a book closed and opened again at once (2026-12-19 11:42)

SEEN, the SHIELD's 0.0.812 ("Opening the sound" shown, the window alive - 9.1
is done) and PicoPanel's build 69 in a poor place: Order of the Phoenix played
(ready after 28.5 s), stopped after 4 s, the library, the same book opened:
"Not opened ... BookManager did not give the book's bytes at 5767168: HTTP/1.1
503 Service Unavailable". (812's source was not on GitHub; what follows is from
the two logs.)

1. THE READER'S OWN COPY HELD THE SERVER: StreamCacheBook's fetch of the whole
   book went on after the book was closed, and began again at 34228476 just as
   the reader opened the book - the panel had one stream, the copy's. PICOPANEL
   MENDS ITS SIDE in its delivery 70: a block is sent beside a copy. An older
   panel refuses still: a 503 to a block asked again a few times over some
   seconds, the copy stopped meanwhile, would open the book there too (2, the
   same).
2. THE PLAYER LOOKS TO BE KEPT OPEN after the book is closed (LIKELY, NOT
   PROVED): the panel never saw the sound let go of - no "over" line in 13
   minutes -, and the copy was held back for a player that still took its sound
   for some 40 s after the stop. If so: reset or release it when a book is
   closed; on a slow network the next book opens slower for a sound nobody
   hears.
3. 28.5 s TO THE FIRST SOUND: 5.2 MB had gone to the player after 15 s and it
   was not ready. Likely the .m4b's index (one file of 29 hours, its "moov" at
   the end), which the player must have whole. Beside it the reader asked four
   blocks of 512 KB, at twice the sound's share until PicoPanel's 70.

4. THE COPY GOES ON AFTER THE BOOK IS CLOSED: seen again 14:50, 105 of 568 MB of
   a book left for the library. The owner 14:56: "Getting reader to stop after
   you return to library" - in that session. DONE, seen 15:12 and 15:18: the copy
   and the player both gone with the return.

## 11. Audiobooks from a panel: ui-audio-only.md's slice 3 (2026-12-19 14:29)

The owner put an .m4b on a panel's card and asked why it was not listed. SINCE
PICOPANEL'S 73 - 74 IT IS: every .m4b, .m4a and .mp3, beside the .epub files.
bookmanagerd lists .epub alone still. What was read in 0.0.815: such a book
comes into the library; opened, OpenAudioBook hands its bookmanager:// name to
TAudioBook.Create, which looks for a file on this device: "the file is not
there" (uAudioBook.pas) - not seen yet, read.

WHAT THE PANEL GIVES, all of it the link's calls as they are:
- /books: an entry like any other - "path" from the card's top ("/Dune/Dune
  01.mp3"), "name", "size", "modified", "folder" always "Books". NO KIND: the
  name's end says it.
- /book?offset=&length=: blocks of it, for its facts. Seen for an .epub of the
  same size: 512 KB in 0.4 - 1 s at a fair signal, 2 - 3 at a poor one - so
  only the parts needed, not the whole index (29 hours' is some 12 MB).
- /slice?offset=0&length=<its size>: the sound, by Range, 12b's signed address;
  without type= the answer is audio/mp4 or audio/mpeg.
- A FOLDER OF .mp3 FILES is one entry a file; the paths say which lie together.
- cover.jpg / folder.jpg beside it: NOT to be had - no call gives a file that is
  no book. If wanted, the link says how first.

TO DO THERE, as it looks from here: TAudioBook over a stream (its readers take a
TStream already; only its opening is a file's), in the thread it has; the player
given the /slice address whole; one name for a folder of .mp3 files (its section
9's fault too); covers not looked for as in an .epub - read in the code, not
seen: nothing keeps the cover maker from a streamed .m4b; Link-protocol.md 5:
"404 unless the path is an .epub" and what /books lists; bookmanagerd the same.
Readers that do not know them (webOS, Vega) are given them by a panel already.

SEEN SINCE (2026-12-19 15:10 - 15:21): the owner's reader opens an .m4b from
both panels and plays it. Two things in the ResTouch's log, not the Presto's
(another device):
- ITS FACTS WERE READ THREE TIMES (15:10:09, :11, :15): the same four blocks,
  1.6 MB, each time - 8 s from the first to the sound's asking.
- THE PLAYER TOOK THE INDEX TWICE as it looks: "asked from 505.3" at 15:10:17
  and again 15:10:27, 12.1 MB taken for an index of 6.0. 21 s to the sound where
  once would be some 10. Is it opened twice (asked again while it prepares)?

## 12. A panel that was reset: two of one name (2026-12-19 17:02)

THE OWNER, with the SHIELD's "Private library" (0.0.819): "So which one is
Presto?" After /factory-reset (PicoPanel 77) a panel is a new BookManager: a new
id, its nick given again. The list had "Presto - not paired" (heard: the new
one), "Presto - paired - not on the network" (the old id), and two "PicoPanel -
paired - not on the network" (ids from before its build 56).
- NOTHING THERE FORGETS A PAIRING, as read in 815's uMain.pas: choosing a paired
  row asks again whether it is heard; "Take it off" (Books folders) removes the
  books, not the token. Wanted: "Forget it" on a row not heard.
- TWO ROWS OF ONE NAME: something to tell them by - "(old)", when one is heard
  and the other is not, or the end of its id.
- "pairing through your account" is said of a panel that takes no tickets, whose
  own answer says so: it never will. Better its other way: the code.

## 13. A HOUSE WITH A PANEL ALONE CANNOT PAIR THE READER (2026-12-19 17:36)

THE OWNER, after "forget everything" (0.0.820) and with every installation taken
off the link site ON PURPOSE (17:38): "I removed everything on link so I could
only pair with panel" - "Should be able to pair". He could not. It is the first
thing the buyer of a panel will do.

WHY, read in 5e1086a's uMain.pas: with nothing paired StartPairing goes to the
link site's box alone. Not in an account: a code for a site the panel is not on.
In an account: Close, nothing else. The 6-digit way (SITE_ROW_SIX, StartLink) is
offered only when the site cannot be reached or its code has run out. Until
StartLink the reader's link does not run, so a panel cannot ask it either
(its /readers does not list it).

WANTED, in this order:
1. A BOOKMANAGER HEARD THAT TAKES NO TICKETS ("ticket" false in its /info) is
   listed at once by its nick, whatever the link site says, and pairs by 6a, as
   webOS and Vega do it: the reader asks (POST /pair), the code is on the PANEL'S
   screen, typed on the reader (POST /pair/confirm). PicoPanel has it since 60.
   No PC, no account, no internet.
2. Until then: "Pair with a code instead" (SITE_ROW_SIX as it is) in the box
   whenever a BookManager heard is refused or takes no tickets.
The link site first is right where BookManagers are in an account; for a panel
it is the wrong door.
Small: the note names the last one refused only, and ends in two full stops.

## 14. Pairing thought through again - a proposal (2026-12-19 18:18)

THE OWNER, the pi5 paired at last: "that worked but was a bit weird ... reader
needs changing and some thought". A PROPOSAL; its direction - the library shows
the code, it is typed on the reader - had his "Yeah" (18:21), and: "people may not
want to use link site anyway - probably a premium option".
SO, IF IT IS ONE: all of this has to work with no account, and the reader asks the
site nothing until "Sign in" is chosen (0.0.820 registered itself there as soon as
the box was opened: its log, 17:31:43). fpcBookManager's panel shows "Link site -
join" first while it is in no account: that goes to the end of its list too.

WHAT WAS WEIRD: the method came before the library (a box about the link site,
then which one); the boxes say what to do on another machine and offer Back; the
code's direction depends on who began; with nothing paired and in an account
there was no way on (13); old pairings cannot be taken away (12).

ONE SCREEN, "Libraries": every BookManager heard and every one paired, by nick.
| It is | Its row says | Chosen |
|---|---|---|
| paired, heard | its books | opens it |
| heard, same account | "pairing..." | nothing to do: the ticket |
| heard, anything else | "not paired" | pairs, below |
| paired, not heard | "away" | Look again / Forget it |
Under them: "Sign in to pair them all" (the link site) - an extra, never a gate.
Nothing heard: what to look at (is it on; the same network).

PAIRING IS ALWAYS THE SAME: choose the library on the reader, type there the code
THE LIBRARY SHOWS (Link-protocol 6a, the reader asks). Shown by a PicoPanel and by
fpcBookManager's panel on their screens, by BookManager in its window, by a server
with no screen in its admin program - which the reader says. A ticket refused, or
not taken, goes on to this by itself: no error first.
6, the code shown by the reader, stays for who begins at the other end.

TO BE CHECKED THERE: that each BookManager answers 6a and shows its code; one
with the code turned off ("--code-pairing off") is to say so on its row; six
digits by a TV's remote, as webOS has it.

## What zip 821 built of 12 - 14, and what it left

Written in epubunum's session (2026-12-19, late evening, on 4df68b1 = 0.0.820), NOT COMPILED BY DELPHI,
NOT RUN on a device. The words are ui-design 5's last entry; the calls
Link-protocol 6a.

- 13.1 and 14's "PAIRING IS ALWAYS THE SAME": DONE AS ASKED. Select library
  > BookManager opens the libraries' list whatever is paired and whatever
  the link site says; a library heard and not paired is paired from its
  row: the reader POSTs /pair (client = its name, id = its id, as
  BookManager asks a reader and as webOS asks), the code is on the
  library's screen, its six digits are set on the reader - in 821 a row a
  digit, since 822 six cells across (below) - and Pair sends
  /pair/confirm. No PC, no account, no internet. 13.2 is not needed then.
- 14's "the reader asks the site nothing until Sign in is chosen": DONE.
  "Sign in to pair them all" is the list's row before Done, shown while
  the reader is in no account; nothing registers before it is chosen.
- 14's "a ticket refused, or not taken, goes on to this by itself": DONE
  for a library chosen in the list (its box waits for the ticket, then
  asks for the code); the tickets tried by themselves in the background
  go on as before and say nothing.
- 12 "Forget it" on a row not heard: DONE - its box has Look again, Forget
  it, Back. Forgetting takes the token(s), the name, the last address and
  the link site's line out of the settings and the library's books folder
  off the library. What the PANEL keeps of this reader stays: its to end.
- 12 two rows of one name: the end of the id after the name of each
  ("Presto (f204)", as a PicoPanel's own name ends) - not "(old)".
- 12 "pairing through your account" of a panel that takes no tickets: its
  row says "not paired" once its /info has said so (the first ticket try
  of the run finds it out).
- 13's "Small: the note names the last one refused only, and ends in two
  full stops": NOT LOOKED AT - the note is the link site's panel's
  (FTicketNote), which the list no longer leads to.

LEFT OF 14, for the owner to say or for another zip:
- THE TABLE'S WORDS: the rows keep 675's ("paired - 27 books", "paired -
  not on the network", "not paired"); 14 has "its books", "away", and a
  paired row chosen "opens it" - here it is asked again, as before.
- "heard, same account - pairing... - nothing to do": the row says "not
  paired - pairing through your account"; chosen, its box tries the ticket
  and offers the code.
- THE TITLE STAYS "Private library" (675), not 14's "Libraries": DECIDED,
  the owner 2026-12-19 23:17.
- "one with the code turned off (--code-pairing off) is to say so on its
  row": the reader learns it only when it asks - the box then gives the
  server's own words (bookmanagerd's 403: "has no screen and pairs through
  link.epubunum.com only") and the other end's way. /info saying it would
  let the row say it: not in the protocol.
- "six digits by a TV's remote, as webOS has it": 821 had six rows, one a
  digit; 822 six cells across (below). webOS's own box was not read in
  these sessions.
- EACH BOOKMANAGER ANSWERS 6a AND SHOWS ITS CODE - READ IN THE CODE of
  all three (client=NAME&id=ID taken, the same refusals' words), TO BE
  SEEN BY RUNNING: BookManager (its window's box, zip 539), bookmanagerd
  (its admin program; fpcBookManager 1ec56fc), a PicoPanel (its screen,
  build 60 on), fpcBookManager's panel.
- The other readers (ReaderTVOS; webOS and Vega pair this way already)
  and fpcBookManager's panel ("Link site - join" to the end of its list):
  their own sessions.

## Zip 821 seen, and zip 822: the code's cells across (2026-12-20)

- SEEN (the owner's screenshot, the Shield 13:45): 0.0.821 compiles and
  runs. Select library > BookManager > Private library > ResTouch (the Pi's
  panel, not paired) > "Pair with ResTouch", its code asked for, the
  digits' rows shown. Whether the pairing itself went through is not in
  the picture.
- THE OWNER 13:55, of that box - title, three lines of text, Digit 1 - 4
  on the screen, Digit 5, 6, Pair and Back under its edge: "the pair
  layout is bad - it would work horizontally and the up/down/left/right
  keys could enter the code". ZIP 822 (BUILT, not compiled, not run): six
  cells in one line in the box's picture area; Left / Right the cell, Up /
  Down its number, OK Pair, Back back; a keyboard's digits typed; a finger
  on a cell's upper or lower half. ui-design 5 has the words.
- THE HANDOFF'S SECTION 15, named by the owner in the same message, WAS
  NOT ON GITHUB when this was written (PicoPanel's head 35a8fa3, "Pair
  again", 13:53: its notes/handoff-epubunum.md ends at 14). NOT READ, not
  taken over: the next zip's, once it is pushed.
