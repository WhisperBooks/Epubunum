# Code review and fixes (2026-12-02, against df0c6a5) - zip 557

A review of the code that takes input from outside - `lib/` (ZIP, XML,
MOBI), the link server (`demos/common/uLink.pas`), the two PHP sites
(`web/leaderboard`, `web/link`) and the Worker (`web/public-slice`) - with
fixes for the eight findings rated highest (1 - 4 first, 5 - 8 after:
"5-8 next"). The three large programs
(EpubReader, EpubBuilder, BookManager) were only skimmed; the reader's
repeated logic is the subject of `notes/Code-audit.md` and is not
repeated here.

**Not built, not run.** The review was by reading. The Pascal changes
have not been compiled (no Delphi or Free Pascal where they were made);
the PHP changes passed `php -l` only; `tools/test_leaderboard.py` and
`tools/test_link.py` were not run - and `test_link.py` was itself changed
(5 below), so its new checks have never run either. See "To check before merging".

## What was changed

All of it is ZIP 557 (on top of 556; VERSION_BUILD 557): the files
below, `lib/Epub.Book.pas` (the two cache versions, 7),
`demos/common/uVersion.pas` and `CLAUDE.md`.

- 1 - 4: `demos/common/uLink.pas`, `lib/Epub.Zip.pas`,
  `lib/Epub.Mobi.pas`, `web/leaderboard/api/register.php`,
  `web/leaderboard/api/submit.php`, `web/leaderboard/README.md`,
  `notes/Link-protocol.md`.
- 5 - 8: `web/link/index.php`, `web/link/lib.php`,
  `web/link/config.sample.php`, `web/link/README.md`,
  `web/leaderboard/lib.php`, `web/leaderboard/config.sample.php`,
  `lib/Epub.Xml.pas`, `tools/test_link.py`.

To upload: leaderboard - `lib.php`, `api/register.php`,
`api/submit.php`; link - `index.php`, `lib.php`. (The two
`config.sample.php` and the READMEs are for reading; the live settings
files need no change unless the site is behind a proxy - 8.) To build:
the `EpubUnum` package (`Epub.Zip`, `Epub.Mobi`, `Epub.Xml`,
`Epub.Book`), then `EpubUnumFMX`, `dclEpubUnumFMX` and the programs.

### 1. Pairing: the code could be guessed by asking again

Files: `demos/common/uLink.pas` (`/pair`, `/pair/confirm`),
`notes/Link-protocol.md` (the calls table, the list of error statuses).

Was: `/pair` needs no token, and every call made a new code and set the
wrong-code count back to 0. The "five wrong codes end the code" rule was
so a rule per code, not per caller: any machine on the network could loop
"`/pair`, five guesses" against the 6-digit code until one was right - no
wait, no limit - and BookManager's server is always up. A token reads the
output folders and uploads into Books / Audio / Covers. The code itself
came from `Random(1000000)`, a small generator seeded with the time.

Now:
- A call to `/pair` while a code is still good keeps THAT code, its
  client name and its wrong codes; OnPairCode is called again with the
  same code (the box is shown again, nothing else changes for a client -
  it never sees the code).
- When a code is ended by `LINK_PAIR_TRIES` (5) wrong codes, no new code
  is offered for `LINK_PAIR_WAIT` (30 s), doubled each time it happens
  again up to `LINK_PAIR_WAIT_MAX` (an hour); `/pair` answers 429 "too
  many wrong codes: ask again in N s" meanwhile. A pairing that works
  sets the wait back.
- The code is made by `NewPairCode` from a GUID's random bits, as the
  tokens already are.
- New fields `FPairBurnt`, `FPairBlockedUntil`; new constants as named.

What it costs: someone on the network can now hold pairing off by
burning codes (up to an hour at a time). They could already spoil a
pairing by calling `/pair` over and over, which replaced the code the
user was reading.

Left as it was: a guesser can still make 4 guesses and wait for the code
to run out (5 minutes) without a wait being set - about a thousand
guesses a day against a million codes. If that is too many, count wrong
codes across codes and not per code.

### 2. Leaderboard: a Steam id was believed

Files: `web/leaderboard/api/register.php`, `web/leaderboard/api/submit.php`,
`web/leaderboard/README.md`.

Was: `steam_id` is what the program says (a SteamID64 is public; no
ticket is checked - README, "Not yet"). Registering with someone else's
id made the new machine one of THEIR person's and overwrote their
`display_name`; `submit.php` let it rename them again with every score.
`banned` is the person's, so banning the impostor banned the victim.

Now:
- `register.php` always makes a new `players` row. The first machine to
  name a Steam id keeps the id on its row (`uq_players_steam`); a later
  one naming the same id is kept with `steam_id` NULL (`source` still
  `steam`). No existing person is joined or renamed.
- `submit.php` renames a person only when that person has exactly one
  machine. People already made of several machines by the old code are
  not renamed by any one of them.

What it costs: a real second machine of one Steam account is a person of
its own until tickets are checked, and people already merged cannot
change their name by sending a score. No table changes. Rows already
merged are left as they are: if an impostor is suspected among them,
that is a look at `machines.player_id` by hand.

When Steam tickets are checked (`runs.verified`), machines of one PROVEN
account can be made one person's again, and this rule relaxed for them.

### 3. MOBI: lengths from the file were added before they were checked

File: `lib/Epub.Mobi.pas` (`MobiToEpub`, `DecodeBytes`).

Was (range and overflow checks are off in the builds):
- the full name: `P + K <= Length(R0)`, and EXTH: `P + ExthLen >
  Length(R0)` - 32-bit values from the file held in `Integer`; two large
  ones wrap to a negative sum, the check passes, and `DecodeBytes` moves
  from far past the record (a read outside the buffer; in practice a
  crash);
- `SetLength(Text, TextLen + 4096)` - up to 4 GB on the file's word;
- `for I := Integer(FirstPic) to High(Off) - 1` - a `FirstPic` of
  $80000000 or more is negative, and the loop ran two thousand million
  times.

Now:
- both checks are written without a sum (`K <= Length(R0) - P`,
  `ExthLen > Length(R0) - P`);
- `DecodeBytes` itself never reads past the bytes it was given, whatever
  its caller worked out (start outside = '', count cut to what is there);
- a `TextLen` over 8 times the file's size (PalmDOC cannot unpack to
  more) or near `MaxInt` is taken as not known: the text grows as it is
  unpacked, as it already did;
- a `FirstPic` past the records means no pictures.

No change for a book that is as it should be.

### 4. ZIP: `ReadBytes` allocated what the directory said

File: `lib/Epub.Zip.pas` (`TEpubZipReader.ReadBytes`).

Was: `SetLength(Result, E.Size)` (up to 2 GB) before anything was read -
a few bytes of archive could take the memory. For a stored entry the
two sizes were not compared (`ReadTo` does), so a wrong one raised
the RTL's `EReadError`, not `EEpubError`, past callers that
catch only the library's own error.

Now, before anything is allocated:
- a stored entry whose compressed and uncompressed sizes differ is
  "damaged (sizes)", as in `ReadTo`;
- a deflated entry that says it is more than `MAX_DEFLATE_RATIO` (1032 -
  deflate's limit) times its compressed size is "damaged (its size
  cannot be true)".

`ReadTo` / `Extract` were not changed (they read in pieces of 1 MB and
never allocate by the entry's size).

### 5. Link site: signing in, and adding a program, could be steered

Files: `web/link/index.php`, `web/link/README.md`, `tools/test_link.py`.

**5a. The sign-in button.** Was: `confirm` took any good sign-in token.
A page of another site could post a form with the token of a link mailed
to the ATTACKER; the visitor's browser was then signed in to the
attacker's account, and a program the visitor added there was the
attacker's.

Now: the page that shows the Sign in button sets a cookie
(`link_confirm`, a random value, for the browser's session) and the
button carries a mark made from it (`confirm_mark`). `confirm` without
this browser's own mark signs nobody in, uses nothing up, and shows the
button again ("That page was too old. Please press the button again.").
The cookie goes when the sign-in is done. No table changes.

The link may still be opened in another browser than the one that asked
for it (asked on the computer, mail read on the phone): the mark is of
the browser that SHOWS the button, not of the one that asked. What this
does not stop: a visitor who opens an attacker's link themselves and
presses Sign in. The page cannot say whose account it is (the address
is not kept).

**5b. A code.** Was: a code typed - or carried by the address, `?code=`,
filled in already - was claimed by one press of "Add it". A link with
the code of the attacker's program added it to the visitor's account,
where it may ask tickets for the visitor's other programs.

Now: `code` only looks the code up and shows "Add this program?" with
the program's label, app and system, and a warning to add it only if
the code is on a screen in front of you; the new action `claim` (the
button "Yes, add it", with the session's mark as every signed-in form)
does what `code` did. Wrong codes are counted at both steps as before.

`tools/test_link.py`: `Browser.mark` / `Browser.confirm` (open the
link, press its button); new checks - a `confirm` with no mark, or with
another browser's, signs nobody in and uses nothing up; a code shows the
program and claims nothing; `claim` without the session's mark does
nothing; `claim` claims. The programs are not touched: they only ask
`/api/status.php` until `claimed` is true.

### 6. XML: every comment copied the rest of the document

File: `lib/Epub.Xml.pas` (`TEpubXmlDoc.Create`).

Was: `Pos('-->', Copy(AText, I + 4, MaxInt))`, and the same for CDATA's
`]]>` - the rest of the document copied for each one (10,000 comments in
5 MB: 50 GB moved).

Now: `Pos('-->', AText, I + 4)` - searched in place. The same nodes,
texts and source positions as before (an unended CDATA still takes all
that is left; an unended comment still ends the parse).

Needs `Pos` with a start index: Delphi XE3 on, Free Pascal 3.2 on.

### 7. XML: unclosed tags nested without end

File: `lib/Epub.Xml.pas` (`TEpubXmlDoc.Create`, `ClosesItsKind`,
`XML_MAX_DEPTH`).

Was: an element whose end tag was left out (`<p>` after `<p>`, EPUB 2's
HTML habits) became the parent of everything after it - a chapter of
3,000 such paragraphs was 3,000 levels deep - and `Destroy`, `Collect`,
`InnerText` and the layout's walker go down by calling themselves.

Now, two things:
- In HTML mode, a `p`, `li`, `dt`, `dd`, `tr`, `td`, `th` or `option`
  that starts STRAIGHT inside an open one of its own kind ends that one
  (its `SrcEnd` is where the new tag starts; counted in `Repaired`).
  Only "straight inside": `<li><ul><li>` and `<td><table><tr><td>` are
  as they were. A document that closes its tags is read exactly as
  before - none of these may hold its own kind directly.
- No element is entered below `XML_MAX_DEPTH` (256) levels: a deeper one
  is kept as a leaf and what follows stands beside it (counted in
  `Repaired`). Real documents are a few tens deep. In such a document an
  end tag can then close a like-named element higher up; it was not
  going to lay out well either way.

**This changes what badly written books look like** - for the better
(paragraphs beside each other, not inside each other), but it is a
change: an element id on an unclosed `<p>` used to cover everything to
the chapter's end and now covers its own paragraph. A saved index
(`SaveIndex` / `CreateIndexed`) or `LayoutCache` of such a book was made
with the old tree, and `IndexStamp` is of the ZIP's entries, so it does
not notice. So `INDEX_VERSION` is now 4 and `LAYOUT_CACHE_VERSION` 2
(`lib/Epub.Book.pas`; owner 11:13: "I'll rebuild all books - makes for
a good test"): no older index or layout is read, and every book is
indexed and laid out again the first time it is opened - slow once.

Not done: `<p><i>text<p>` (an unclosed INLINE element between) still
nests; the depth limit is what holds that.

### 8. The sites count "from one place" by REMOTE_ADDR

Files: `web/link/lib.php`, `web/leaderboard/lib.php`, the two
`config.sample.php`, `web/link/README.md`.

Was: behind a proxy or CDN every visitor has the proxy's address, and
the limits (sign-in mails, registrations, wrong keys, scores) counted
them all as one. And `ln_https()` believed `X-Forwarded-Proto: https`
from anyone.

Now:
- A new, optional setting `trusted_proxies` (a list of addresses).
  `ln_client()` / `lb_client()`: when REMOTE_ADDR is one of them, the
  last address in `X-Forwarded-For` that is not one of them; else
  REMOTE_ADDR as before. **Without the setting nothing changes** - no
  header a visitor sends is believed.
- `ln_https()`: true when the settings' `site` is an `https://` address
  (so the cookies are HTTPS-only whatever the request looked like), or
  the request came by HTTPS, or a TRUSTED proxy says so.

To decide on the server: is REMOTE_ADDR the visitor's address there?
(Plesk's nginx in front of Apache normally puts the real address in.) If
it is, leave the setting out. Adding it changes who "one place" is, so
the hour's and the day's counts start again for everyone.

## To check before merging

1. Build `lib/` with Delphi AND Free Pascal (`Epub.Zip`, `Epub.Mobi`,
   `Epub.Xml`),
   and the three programs that use `uLink` (EpubReader, EpubBuilder,
   BookManager). Points a compiler may have a word about:
   - `uLink.pas`: `IncSecond(Now, Min(Int64(...) shl (FPairBurnt - 1),
     Int64(...)))` (System.DateUtils and System.Math are in the unit's
     uses already); `Integer(TGUID.NewGuid.D1 mod 1000000)`; `/pair`
     uses `CommandGet`'s existing `I` and `Ended`.
   - `Epub.Mobi.pas`: the comparisons of `Cardinal` with `Integer`
     (`FirstPic < Cardinal(High(Off))`, the `Int64` casts of `TextLen`).
   - `Epub.Xml.pas`: `Pos` with three arguments (Free Pascal before 3.2
     has none: `PosEx` of StrUtils there); the end tag's loop uses `K`
     for the levels closed, the start tag sets `K` again after.
2. `python3 tools/test_leaderboard.py` and `python3 tools/test_link.py`.
   Neither tests the Steam joining that was removed; a test for it is
   worth adding (two registrations with one `steam_id` = two people, the
   first not renamed). `test_link.py`'s new checks (5) send one more
   sign-in mail to alice@example.org: three in all, which is the limit
   (`LN_MAILS_PER_ADDRESS`) - a fourth added later will be refused.
3. On the devices: pair a reader and BookManager as usual; ask twice
   before typing (the same code must still work); five wrong codes, then
   Get books again at once (429 and its text shown), then after 30 s.
   The Vega reader's own pairing (Link-protocol 6a) goes through the
   same two calls.
4. A MOBI and an EPUB that opened before still open (EpubConsole).
5. The link site in a browser: ask for a link, open it, Sign in; open a
   link in a second browser than the one that asked (must work); a TV's
   QR code (`?code=`) signed out and signed in - "Add this program?"
   names the TV, "Yes, add it" adds it, the TV's panel sees `claimed`.
6. Books: the same words, pages and highlighting for a few well-made
   books (EpubConsole's counts before and after must be equal - only
   `Repaired` may differ, and only for books with unclosed tags); one
   old EPUB 2 with unclosed `<p>` looked at in the reader. Every book
   indexes again on its first opening (7): the log's "FromIndex" is
   False once, then True.
7. `python3 tools/project_check.py` and `python3 tools/pasdoc_check.py`
   were run for 557: pasdoc 0 problems; project_check 1 - FastMM5's
   submodule, not fetched where the zip was made (nothing of 557's).

## Found and NOT changed

In the order they were rated.

Left over from 5 - 8 (each said in its section above): a visitor who
presses Sign in on an attacker's link themselves (5a); an unclosed
inline element between two `<p>` (7); pairing's 4 guesses per code's
life (1).

Low:
- `/slice`'s `type` is the caller's: the Worker serves a book's bytes as
  `text/html` if asked (no `nosniff`); `uLink` puts it in the header
  unchecked. To become: audio / video / image types only.
- `uLink` uploads: the body is not stopped at `X-Link-Size` (the free
  space check is passed with a small number; the size is only compared
  at the end); two uploads of one name write one `.part`.
- Both `register.php`: SELECT then INSERT - two at once give a 500 from
  the unique key, not a 409.
- `TEpubBook.ExtractAll`: any name with `..` in it is left out without a
  word (`a..b.xhtml` too); no limit on the whole.
- `TEpubZipWriter.Destroy` calls `Finish` after a failed `Add`: a
  directory for a broken archive, and it can raise in a destructor.

The code as a whole:
- `uBuilder.pas` (14,019 lines) has no audit or split plan as `uMain.pas`
  has.
- `FmxWineCanvas.pas` and `FmxLinuxGtkGlobal.pas` are in two programs
  byte for byte: `demos/common`.
- `lib/` has no tests of its own. A small set of damaged ZIP / XML /
  MOBI files run through an FPC console program would have found 3, 4,
  6 and 7 above.
- Nothing builds or tests by itself on a push (the two Python tests and
  an FPC build of `lib/` would be enough to start).
