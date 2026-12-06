# BookManager

EpubBuilder's companion, on another computer of the same network (or on
the same one). It finds EpubBuilder by itself, pairs with it once, and
then:

- **sends it books, audio and pictures** - drop them on the window (or
  **Add files...** / **Add folder...**), each goes to its place;
- **fetches the books it made** into a folder here (EpubReader's
  Transcribed folder at first, so the reader lists them);
- shows its **progress** and its **log** as it works.

Not a Steam program. It needs none of epubunum's packages, TWhisper or
FFmpeg: the link (`demos/common/uLink.pas`) is Indy, which comes with
Delphi. Nothing to put beside the program.

## Before the first build

Nothing else to build first. `tools\buildstamp.bat` runs before every
build (the project's pre-build step) and writes
`demos\common\BuildStamp.inc`, which the debug log reads; it is not
tracked.

## Connecting

EpubBuilder says where it is every two seconds (UDP broadcast, port
47820); BookManager lists every EpubBuilder it hears at the top of the
Creator tab, as
"computer (address)". With one heard, it is chosen; the one chosen last
time is chosen again when it is heard. Nothing is typed.

**Pairing, once per EpubBuilder:** **Pair...** asks it; EpubBuilder shows a
6-digit code (in a box, in Big Picture too) that works for 5 minutes; type
it in the row that opens under the list, **Pair** (or Enter); EpubBuilder's
bar closes by itself. If someone there presses **Refuse connection**,
BookManager says so and the row closes (**Pair...** asks again). The
pairing is kept on both sides. If EpubBuilder forgets it (its settings were
reset), BookManager says so and asks to pair again.

**Without a code (optional):** programs that are in the same account at
https://link.epubunum.com pair with each other without the code.
**Account...** shows a code and that address: sign in there (a link is
mailed to you; there is no password) and type the code - BookManager says
when the account has it. **Open in browser** in that row opens the page
in your own browser with the code filled in already. From then on **Pair...** first asks the site for
a ticket and hands it to EpubBuilder; if that EpubBuilder is not in the
account (or the site is not reached) BookManager says why and the 6-digit
code is asked for as before. Nothing of this is needed: with **Account...**
never pressed, no outside site is ever asked.

A firewall must let the link through: Windows asks the first time
BookManager runs (allow it on private networks). EpubBuilder's HTTP port
is 47821, or the next free one up to 47830.

When EpubBuilder is closed, or its computer sleeps, it is not heard: the
list says "Connection inactive" and BookManager stops asking it for its
progress (a builder that does not answer is asked less and less often
first: 2, 4, 8, 16, then every 30 seconds). Transfers started then fail
with "no answer": drop the same files again when it is back - those that
arrived are not sent twice, and a fetch goes on from where it stopped. It
is asked at once when it is heard again.

In Delphi's debugger these tries show as first-chance Indy exceptions
(Connection refused, Connect timed out) - handled; Tools > Options >
Debugger > Embarcadero Debuggers > Language Exceptions can ignore
EIdSocketError, EIdConnectTimeout, EIdClosedSocket,
EIdConnClosedGracefully and ELinkError.

## Dark mode

**Dark mode**, the check box at the bottom right (beside the status
line; zip 422 - it was on the builder row), is on at first (as in
EpubBuilder) and kept in the settings (`BookManager.ini`, `[View]
Dark`). Dark: the window, the tabs' pages, the lists and the log are
dark with light text, and the tabs' names are drawn as a row of boxes
at the top (the one that shows is filled). Buttons, the list
of builders, the code box and the progress bars keep the system's
colours. Unticked, the window is as the system's style draws it.

## The tabs

Creator, Books Made, Reader, Progress, Log (zip 422; they were Send to
EpubBuilder, Books made, Send to phone, Progress, Log). The EpubBuilder
row - the builders heard, the link's state, Pair..., Account... - and
the code and account rows that open under it are at the top of the
Creator tab: they mean nothing to the reader or the books.

## Creator (sending to EpubBuilder)

Drop on the dashed box (or on the list below it):

- a **book** (EPUB, MOBI, PRC, AZW, AZW3) goes to EpubBuilder's books
  folder;
- **audio** (m4b, m4a, aax, mp3, wav, flac, ogg, opus, aac) to its audio
  folder;
- a **picture** (jpg, png, webp, gif) to its Covers folder - name it as
  the book it is for (EpubBuilder gives a book the picture of its name);
- a **folder**: each file to its place, keeping the folders it was in from
  the dropped folder's name down - an audiobook's folder of parts stays
  one folder (EpubBuilder's audio list offers a folder of files as one
  book), a folder of several books stays as it was.

Left out, and said so in the status line (all of them in the debug log):
other files (text, playlists, ...), hidden files and folders, `.part`
files, and pictures beside audio files (`folder.jpg`, `cover.jpg`: not
named as a book; EpubBuilder already takes an audiobook's own picture).

The files go one at a time, books first, then pictures, then audio. A file
EpubBuilder already has (the same name and size) is not sent again ("It
has it"); another of that name gets a number. Each arrives as `.part` and
is named when whole, so EpubBuilder never takes half a file.

**Space:** EpubBuilder refuses a file that would leave less than 2 GB free
on its drive - building needs the room - before any of it is sent. The
line beside the buttons says how much room it has; when the files dropped
need more, BookManager asks before sending.

**Cancel** stops the transfer chosen in the list (one waiting is dropped),
**Cancel all** every one, **Clear finished** takes the finished ones off
the list.

## Books Made

The EPUBs in EpubBuilder's output folders, newest first, each "new" or
"here" (a file of that name and size is in the folder here). The list is
asked for every 20 seconds; **Refresh** asks now.

- **Fetch checked** - the books ticked (none ticked: the one chosen);
- **Fetch all new** - every book not here;
- **Folder...** - where they go (kept between runs). At first
  `Documents/EpubUnum/Transcribed`, the folder EpubReader lists.

A book here of the same name but another size (built again) is
replaced. An interrupted fetch goes on
from where it stopped the next time (its `.part` file is kept, with a
`.part.from` note of the build it is of: when the book was built again
in between, the fetch starts afresh rather than mix the two). Nothing
is fetched that would leave less than 1 GB free here.

## Streaming to a TV (zip 391 - BookManager's half)

While it runs, BookManager serves the books here (the folder Books Made
fetches to, its sub-folders too) to the readers paired with it - a TV
streams them instead of storing them. Read only: nothing can be sent to
BookManager this way, and only the programs paired with it (the tokens
they gave it, the Reader tab's pairing) are answered. Since zip 690
(link 2) its `/info` also PROVES a pairing to a reader that asks with
its id and a nonce (notes/Link-protocol.md 12a): a reader of link 2 sends
this BookManager nothing until it has - and sends nothing at all to one
of link 1 ("needs updating"). Since zip 692 the proof
comes with a session, and a reader of link 2 signs every call with it
(X-Link-Id / -Session / -Nonce / -Proof; a player's /slice address the
same) - its token is never sent; a token is still taken from the readers
of before (the Apple TV, Vega). Its UDP
announcement now says the port of that server (EpubBuilder on the same
computer has 47821: BookManager takes the next free one, 47822); when no
port is free it says where it is as before, without serving.

What a reader asks it: `/books` (the list), `/book?path=..&offset=..&length=..`
(a block of a book, at most 16 MB) and `/slice?path=..&offset=..&length=..`
(the audio stored in a book, as a file of its own, with HTTP ranges - the
TV's player streams it; the token may be in the address there,
`&token=..`). The debug log has a "serve:" line for every call but the
blocks. Since zip 473 every book in `/books` says what a reader may do
with it: `"downloadable": "always"` (kept whole on the device - the
reader's Download book) and `"streamable": true` (read from here by
blocks; false would hide the book in the readers) - always both for BookManager's books (notes/Link-protocol.md
section 7).

The reader's half is zip 392: a TV paired with BookManager has all these
books in its library while BookManager runs (EpubReader's README, "BookManager's
books, streamed to a TV").

## Library (zip 640)

The folders whose books the paired readers read: first the folder Books
Made fetches to (changed there, with Folder...), then any added here -
another drive, or a folder another computer shares (a Mac's shared
folder, a NAS), for more space and more books. Each folder's books are
counted when the tab is shown (or **Count again**); one that cannot be
read now (the other computer off) says so, and its books are simply
not listed until it is back.

- **Add folder...** - a folder whose books (and its folders' books) are
  served too; one already in the library, or inside a folder of it, is
  not added twice.
- **Remove** - the folder selected leaves the library; its files stay
  where they are. The fetch folder stays (Folder... on Books Made).

A reader lists the books at its next look (every 20 s). Each book is
read from where it is (the server's list gives each one's whole path).
Sending to a phone (the Reader tab) still offers the fetch folder's
books only. Kept in BookManager.ini, `[Library]` (Count, Folder1 ...).

## Reader (sending to EpubReader)

On the phone, **Get books from BookManager** (EpubReader's Menu > Books
folders) starts its link: while its panel is open the phone says where
it is on the same network (the same Wi-Fi), and the **Reader** tab
lists it (the one chosen last time, else the only one, is chosen; when
the one chosen is not linking and one other device is, that one is
chosen - a reader installed again comes back under a new id, and the
device whose panel is open is the one in your hand, zip 459).
BookManager says where it is too (a UDP announcement every two seconds),
so the phone answers it directly - the computer learns the phone's
address that way, and its first connection is not lost. A phone not
paired yet is asked at once: it shows a 6-digit code - type it in the row
that opens (**Pair** or Enter); once per phone, kept on both sides.
**Pair...** asks again by hand. Up to 30 seconds is waited for a phone's
answer. A phone whose link is off (Done or Cancel on the phone, the
reader left, the phone asleep) is "not linking now": books are not sent
to it, and BookManager says to start Get books from BookManager on the
phone. When the phone's link goes off while books are being sent (Done
or Cancel on the phone), the book cut off and the phone's books after it
are held - "waiting for the device to link" in the list - and go on by
themselves, in their order, once the phone links again; the one cut off
starts afresh. Cancel / Cancel all drop held books as any other.
Closing BookManager tells the phone (directly when it is paired and
linking, and with a goodbye on the network): its link panel closes by
itself.

**Paired with** (the line under the Device row; zip 423) names the
phones, tablets and TVs paired with this BookManager, each "here now"
(heard on the network) or "not heard now". The names are kept with the
pairings (`BookManager.ini`, `[PairedNames]`, id=name beside `[Paired]`'s
tokens); a device paired before zip 423 is named there once it is next
heard. A device streaming BookManager's books (a TV, the iPad) says
nothing on the network, but its calls carry its pairing: it is
"streaming now" while it called in the last 30 s, and EpubReader from
zip 424 sends its name with them (X-Link-Client - its book blocks, and
from zip 436 its list call every 20 s too, so a reader that opens books
from its own index is named as well), so it is named then too. With nothing heard the device list says "Looking for unpaired
devices - a phone, tablet or TV with EpubReader open...".

- **Drop** books or folders on the dashed box (or on the list): their
  EPUBs go to the phone; other files are left out (the reader reads
  EPUBs). **Add books...** chooses them in a dialog.
- The list is the books here - the folder Books Made fetches to - newest
  first, each "on device" (a book of that name and size is on the phone)
  or "new" - and while it is being sent, its transfer: "waiting",
  "held" (the phone's link went off), "sending 22 % 11.0 MB/s", "sent
  10.7 MB/s". **Send checked** sends the ticked ones (none ticked: the one
  chosen), **Send all new** every one the phone does not have.
- On the phone they go to EpubReader's own Books folder
  (`Android/data/com.epubunum.reader/files/EpubUnum/Books`) and into its
  library. Uninstalling EpubReader deletes that folder, and the books in
  it.
- The phone keeps 500 MB free: a book that would leave less is refused
  before it is sent (BookManager asks first when the books dropped need
  more than it has). The line beside the buttons says how many books
  the phone has and its room.

**An iPhone or iPad** (zip 409) cannot hear BookManager's announcement
(iOS refuses broadcasts to apps without Apple's multicast entitlement):
the line under the Phone row says this computer's address - "On an iPhone
or iPad, type this computer's address in EpubReader's Get books from
BookManager: 192.168.1.91" (its mouse hint lists every address the
computer has; the one shown is the one its network route uses). Typed
there, the iPad asks it every two seconds, and its own announcement comes
to this computer directly: from then on it is a phone here like any other
(listed, paired with its code, sent books, streamed to). **Refresh** reads
the address again (another Wi-Fi, a cable). Windows' firewall must let
BookManager take connections on the private network (it asks the first
time BookManager runs).

**A device that streams** (an iPad, a TV; zip 441) has its own link off -
it calls BookManager, BookManager cannot call it. Chosen in the Device
row it shows as "iPad - streaming" (not "Connection inactive"), and
the line beside it says books sent are offered. Dropping books on the
Reader tab (or Send / Send all new / Add...) then OFFERS them: BookManager's
server lists them for that device only (/books' "offers"; /book reads
them wherever they are), the device takes them at its next look - within
20 s - into its own Books folder, and says so (POST /taken): the list
shows "offered to iPad", then "on iPad" (or "refused by iPad" with the
reason in the status line). The log: "offer: <file> to iPad (<id>)".
Offers are not kept when BookManager closes.
Such a device is never heard on the network, so it is listed by its calls
(zip 446): every paired reader that called in the last 30 s is a line of
the Device row ("iPad - streaming"), and when no device is chosen the
first one to call is chosen ("phone: iPad streams from here - chosen" in
the log). Before zip 446 only a device heard announcing itself could be
chosen, so an iPad that only streamed got "No phone heard yet".
(Since zip 449 every text of BookManager's says "device" - a phone, a
tablet or a TV - where it said "phone"; the log's "phone:" lines are
unchanged.)
**Send all new** to such a device offers every book here (it cannot be
asked which it has); it takes only those it lacks.

**Bonjour** (zip 433): BookManager is also a Bonjour service,
`_epubunum._tcp` on its server's port, named as on the network ("BookManager
on PC"; TXT app, id, v) - through Windows' own DNS-SD
(DnsServiceRegister, Windows 10 1809 and later; nothing to install, and
Windows' own service answers on the network, so no firewall question). The
log says "bonjour: advertised as ..." and "... is on the network"; closing
takes it off ("taken off the network"). The iPhone / iPad reader finds it by
that (zip 434), the typed address still asked as well. To see it from a Mac
on the same network: `dns-sd -B _epubunum._tcp local.` (the list), then
`dns-sd -L "BookManager on PC" _epubunum._tcp local.` (its host and
port; Ctrl+C ends each).

The transfers are in the Creator tab's list too ("To device"), one at
a time with the others; the bar under the buttons shows the one running.
Each row shows its speed - while it runs ("45 % 14.8 MB/s", after two
seconds) and when it is done ("Sent 14.6 MB/s"); the debug log has the
size, time and speed of each.
The phone is asked for its books every 20 seconds and after each book
sent; **Refresh** asks now.

## Progress and Log

**Progress** shows what EpubBuilder's progress panel shows: the book, the
job and the queue, the percentage, the time, what it does now and its
speed. **Log** is BookManager's own log as its debug log file has it
(since zip 694: the lines since the start, then each second's - what it
serves, who is paired and calls, the link), and EpubBuilder's log while
one is connected, each of its lines with "Creator: " before it (its last
5000 lines when BookManager connects). The tab keeps the last 5000 lines.
The window's caption says the version (zip 693).

## Remembered between runs

`BookManager.ini` in the shared epubunum settings folder (Windows
`%APPDATA%\EpubUnum`, macOS `~/Library/Application Support/EpubUnum`,
Linux `~/.config/EpubUnum`): the pairings ([Paired], one line per
EpubBuilder or phone), the EpubBuilder chosen last ([Builder]), the phone
chosen last ([Phone]), the fetch folder and the
folder Add files... opens. After **Account...**: [Link] - this
installation's random id and key at the link site, and whether an account
has it. No name of the computer is sent there.

## Icon

`BookManager_Icon.ico` (Windows; set in the project), one of the
epubunum set (EpubReader, EpubBuilder, BookManager: the same navy tile,
cream books and amber badge): books on a shelf, the badge's arrows up
(sent) and down (fetched). Drawn by `tools/make_icons.py` (Pillow), with
the other two - run it again to change them.

## Debug log

`BookManager-debug.log` beside the settings (the run before as `.old`):
the machine, the status lines, every transfer and the files left out.

## Notes

- Linux: dropping files from a file manager depends on FMX's support
  there; **Add files...** and **Add folder...** always work.
- EpubBuilder and BookManager on one computer work too: the books made
  are then already in the Transcribed folder, and "here".
