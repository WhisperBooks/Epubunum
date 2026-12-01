# Other platforms - where the Delphi reader cannot go (notes, 2026-12-01)

The Delphi reader (demos/EpubReader) runs on Windows, macOS, Linux,
Android (phones, tablets, Android TV, Fire OS TVs) and iOS / iPadOS.
Every other screen needs a reader of its own, in its own repository,
written from notes/Link-protocol.md with the Apple TV reader's behaviour
as the model. This note keeps them in one place: what each platform is,
what is known, what is not, and the order. Nothing here is from memory:
each fact comes from the platform's own developer pages (Sources at the
end), from a third party (said so), or from the owner's own devices.
Kept in step with CLAUDE.md's Next. Written in ReaderVega's session 3,
at the owner's question (17:32: "would a version for LG smart TVs
work?"; 17:43: "add notes/OtherPlatforms.md and detail this - I guess
Vega is an Other actually").

## 1. The map

| Platform | Reader | Language | State (2026-12-01) |
|---|---|---|---|
| Windows, macOS, Linux | demos/EpubReader | Delphi (FMX) | done |
| Android (phones, TVs, Fire OS) | demos/EpubReader | Delphi (FMX) | being finished |
| iPhone / iPad | demos/EpubReader | Delphi (FMX) | done |
| Apple TV (tvOS) | WhisperBooks/ReaderTVOS | Swift | streaming, the model for the others |
| Fire TV Sticks on Vega OS | WhisperBooks/ReaderVega | TypeScript, React Native for Vega | streaming, playing, the page's menu (build 0.0.31) |
| LG TVs (webOS) | - (proposed: a web reader) | TypeScript, HTML / CSS | section 3 |
| Samsung TVs (Tizen) | - (the same web reader) | TypeScript, HTML / CSS | section 4 |

All the "other" readers STREAM: BookManager on the home network and the
Public library by HTTPS ranges. None keeps copies until it can read the
free space (the 1 GiB rule).

## 2. Vega (Fire TV Sticks from 2025) - ReaderVega

Detail: notes/Vega.md (the devices, the SDK, Developer Mode, the
connection) and ReaderVega's own CLAUDE.md (Amazon's pages read, every
zip's run). In short, what ReaderVega's probes and runs found (zips 02 -
31, 2026-11-30 - 12-01) - to go into notes/Vega.md section 8 in the
EpubUnum zip at the end of the Vega work:

- React Native 0.83 for Vega, built with the vega CLI on the Mac mini,
  run on the Fire TV Stick 4K 3rd gen (Vega OS 2.0) by TCP/IP.
- Plain http to BookManager: XHR works; THE PLAYER refuses http until
  manifest.toml has `[network-traffic-policy.cleartext] allowed-domains
  = ["*"]` - then BookManager's /slice plays.
- Seeking and SPEED work (1.25 measured, the voice natural), against
  Amazon's README; timeupdate every 250 ms.
- Text: a nested Text span's background is not drawn - every word is a
  Text of its own to be lit.
- The remote's Play/Pause arrives as "play", and Vega's media session
  acts on the player at the same press (ReaderVega zip 25 shares it).
- No home-screen row for a book app; the screen saver ~3:45 after the
  last key while paused.
- THE PUBLIC LIBRARY'S SOUND is not done on Vega: the Public library has
  no /slice, and a /slice of the app's own needs native code there (a
  C++ Turbo Module). Section 6 has a way that needs none.

## 3. LG TVs - webOS

WHAT IT IS (LG's developer pages):
- Apps are WEB APPS - HTML, CSS and JavaScript - with access to some of
  the TV's own features (Luna services, webOSTV.js). Not React Native:
  ReaderVega's screens do not run there; its plain TypeScript does
  (section 5).
- Tools: webOS CLI (ares-*), webOS Studio (a VS Code extension), the
  Simulator. A package is an .ipk (`ares-package`), installed with
  `ares-install`, devices set up with `ares-setup-device`; the Mac does
  it all.
- THE ENGINE IS CHROMIUM, fixed for the TV's life (no browser updates):
  webOS TV 26 (2026) Chromium 132, 25 (2025) 120, 24 (2024) 108, 23
  (2023) 94, 22 (2022) 87, 6.x (2021) 79, 5.x (2020) 68, 4.x (2018 -
  2019) 53, 3.x (2016 - 2017) 38. The OLDEST TV supported decides what
  the bundle may contain (a third party, webosbrew: up to webOS 3.9
  ES5 only). The owner's TV's version: Settings > General > About This
  TV > TV Information - TO ASK.
- DEVELOPER MODE: the Developer Mode app from LG's store, signed in with
  the LG developer account (the owner has one); Dev Mode Status on, Key
  Server for the SSH key; port 9922, user `prisoner`. A SESSION IS FOR A
  LIMITED TIME (the remaining time shown in the app; EXTEND while it has
  not run out). It is turned off - and THE APPS INSTALLED WITH IT
  REMOVED - if the session runs out and the TV reboots, or after ten
  reboots off the network. Expect to press EXTEND during the work.
- THE REMOTE: keydown events; Back is key code 461 (webOS's own). By
  default the platform handles Back through the page's history; an app
  keeps it with appinfo.json's disableBackHistoryAPI and its own
  handler (third parties report 2022 models where 461 did not arrive -
  to try). The Magic Remote also has a POINTER mode (it works like a
  mouse) besides the 5-way keys - the reader must work with both.
- ONE MEDIA ELEMENT AT A TIME (LG's FAQ: two `<audio>` / `<video>` at
  once are not supported). The reader needs one.
- CORS: "webOS TV follows the CORS standard" and access is controlled
  ONLY BY THE SERVER (LG's FAQ). A packaged app's origin is file:// (a
  third party's log shows `from origin 'file://'` blocked). So
  BookManager and the Public library must answer CORS (section 6) - THE
  REAL WORK of a webOS reader outside the reader itself. (A third party
  saw an undocumented appinfo.json CORS whitelist - not relied on.)

THE OWNER'S DEVICES: an LG TV (model and webOS version to be read) and
an LG developer account (2026-12-01 17:39).

## 4. Samsung TVs - Tizen

WHAT IT IS (Samsung's and Tizen's developer pages):
- Also WEB APPS (Tizen web apps, config.xml), built and signed with
  Tizen Studio and a SAMSUNG CERTIFICATE PROFILE.
- THE ENGINE: 2026 Tizen 10.0 Chromium M130, 2025 Tizen 9.0 M120, 2024
  Tizen 8.0 M108, 2023 Tizen 7.0 M94, 2022 Tizen 6.5 M85, 2021 Tizen 6.0
  M76, 2020 Tizen 5.5 M69. (The same years as LG's - one bundle can
  serve both.)
- DEVELOPER MODE: on the TV, Apps, type 12345, Developer mode On, the
  Mac's IP address, reboot; then Tizen Studio > Device Manager.
- NETWORK: external resources are blocked unless config.xml lists them
  (`<access origin="..." subdomains="true">` and the internet
  privilege); CORS is enforced as on LG (Tizen's guide: the server must
  allow the origin). Third parties report `Origin: file://` on POSTs.
- THE REMOTE: Up / Down / Left / Right, Enter and Back (10009) arrive
  without registering; every other key (MediaPlayPause 10252, MediaPlay
  415, MediaPause 19, MediaRewind 412, MediaFastForward 417 ...) only
  after tizen.tvinputdevice.registerKey (the tv.inputdevice privilege);
  registering a key also blocks its default action.

A TEST SET (the owner, 2026-12-01 17:39 - 17:43): none owned; a cheap
one will do - the Samsung 32" F6000 (2025, UE32F6000FKXXU, Tizen,
Full HD, Wi-Fi 5), ~GBP 160 (Samsung's own page showed a wrong price and
"Out of Stock" on 2026-12-01 - buy elsewhere). Owners' reviews call it
SLOW (remote lag, apps slow to load) - a good worst case: what runs
well there runs on any Samsung. Its engine: Tizen 9.0, Chromium M120.
Buy it when the webOS reader works (section 7).

## 5. One web reader for both (proposed)

LG and Samsung are both Chromium running a packaged web app: ONE
repository, one TypeScript code base, two packagings (an .ipk with
appinfo.json; a .wgt with config.xml) and a small per-platform layer
(keys, Back, exit, the screen saver, device info). Its name is the
owner's (WhisperBooks/ReaderWeb? ReaderSmartTV?).

FROM READERVEGA, unchanged or nearly (plain TypeScript, no Vega import -
about 3,000 of its ~5,000 lines): Zip.ts (the ZIP over ranges),
Inflate.ts, Xml.ts, Epub.ts (OPF, NCX / nav, SMIL, the XHTML blocks),
Http.ts (XMLHttpRequest - already the web's), Link.ts and LinkWatcher.ts
(pairing, /info, /books), Book.ts (the reading: cursor, clips, places,
autoplay - over a Sound interface), Settings.ts, Log.ts, Version.ts.

NEW: the screens in HTML / CSS (library, page, menus - lighting a word
is a span's class; the browser draws a nested span's background, Vega
did not); Sound over one `<audio>` element (currentTime, playbackRate,
timeupdate - the web's own); Storage over localStorage; the keys.
Whether ReaderVega and the web reader then SHARE the common files (a
package both use) or keep copies is the owner's choice - copies first,
as ReaderTVOS and ReaderVega do.

THE OLDEST TV: the bundle is compiled down to the oldest engine wanted
(Chromium 68 = 2020 TVs is a guess to agree; older means ES5). To be
decided with the owner's TV's version in hand.

## 6. What the servers must do for a web reader

BOOKMANAGER (uLink's TLinkServer - an EpubUnum zip, and
notes/Link-protocol.md in the same zip):
- Every answer: `Access-Control-Allow-Origin: *` (a packaged app sends
  `Origin: file://` or `null`), `Access-Control-Expose-Headers:
  X-Link-Size, X-Link-Offset, Content-Range, Accept-Ranges`.
- `OPTIONS` (the preflight) on every path: 204 with
  `Access-Control-Allow-Methods: GET, POST, OPTIONS` and
  `Access-Control-Allow-Headers: X-Link-Token, X-Link-Client, Range,
  Content-Type`, no token asked.
- /slice for `<audio>`: a media element's request is not a CORS request
  unless the app asks for one, so /slice plays as on Vega (with
  `&token=`) - TO PROBE.
- WHAT IT OPENS: any web page in a browser on the LAN could then call
  /info and start a pairing; the books still need the token, and a
  pairing still needs the 6-digit code shown by BookManager. To weigh
  before the zip (a header only for `file://` / `null` origins is an
  alternative).

THE PUBLIC LIBRARY (the R2 bucket librivox-library behind
public.libunum.com; later library.epubunum.com):
- A CORS POLICY on the bucket (Cloudflare's dashboard or `wrangler r2
  bucket cors set`): origins `*`, methods GET and HEAD, allowed headers
  `range`, exposed headers `Content-Range`, `Content-Length`. A custom
  domain then returns the CORS headers itself.
- ITS SOUND: there is no /slice. The Apple TV feeds its player from a
  resource loader, the Delphi reader from a /slice of its own on
  127.0.0.1 - a web app can do neither. Ways, to be chosen:
  a. A /slice ON THE WEB: a small Cloudflare Worker beside the bucket
     answering `/slice?path=P&offset=N&length=L` with the bucket's
     bytes (206 to Range, as BookManager's /slice). The simplest for
     the player - and it would give ReaderVega the Public library's
     sound WITHOUT native code (section 2). Costs: Worker requests.
  b. MSE (MediaSource): the app feeds the bytes to the player - needs
     FRAGMENTED MP4; the books' .m4a are not, so a remux in JavaScript.
     Much more code, no server.
  c. The whole audio file into a Blob, then played - memory on a TV;
     no.
  (a) is the proposal.

## 7. The order (proposed 2026-12-01, not yet agreed)

1. ReaderVega's milestones first (its CLAUDE.md's Next) - one
   repository's zips at a time.
2. An EpubUnum zip: BookManager's CORS (section 6) +
   notes/Link-protocol.md. The R2 bucket's CORS policy (the owner, in
   Cloudflare's dashboard).
3. The web reader's repository (the owner makes it); its first zip a
   PROBE on the LG TV, as ReaderVega's zip 02: the keys (461, Play /
   Pause, the pointer), GET /info from a typed address, a Range read
   from the Public library, `<audio>` on BookManager's http /slice
   (plays? seeks? playbackRate? timeupdate how often?), the screen
   saver.
4. From the probe: the link, the book, the page, the sound - copied
   from ReaderVega, the screens new.
5. The Public library's sound (6a) - for the web reader and ReaderVega.
6. The Samsung test set bought; the Tizen packaging and keys.
7. The stores: LG Content Store, Samsung's - their rules TO READ.

OPEN, for the owner: the LG TV's model and webOS version; the web
reader's repository name; the oldest TV to support; CORS for every
origin or only file:// / null; a Worker for the Public library's sound.

## 8. Sources

- LG webOS TV developer site (webostv.developer.lge.com): Developer
  Workflow; Build Your First App; CLI Developer Guide; App Testing with
  Developer Mode App; webOS Studio Developer Guide; Web API and Web
  Engine (the engine table); Back Button; Magic Remote; FAQ (CORS; one
  media element at a time).
- Samsung Smart TV developer site (developer.samsung.com/smarttv): Web
  Engine Specifications (the engine table); TV device (Developer Mode);
  Remote Control and TVInputDevice API (the key codes); Networking FAQ
  and Hosted Applications FAQ (config.xml access).
- Tizen docs (docs.tizen.org): Cross-Origin Resource Sharing;
  XMLHttpRequest; TVInputDevice API.
- Samsung UK product page: 32" Full HD F6000 Smart TV (2025),
  UE32F6000FKXXU (Tizen, Wi-Fi 5); owners' reviews (Best Buy) on its
  speed.
- Cloudflare R2: Configure CORS (developers.cloudflare.com/r2/buckets/cors).
- Third parties (NOT the makers - to be confirmed by the probe):
  webosbrew.org (the engines and ES5 up to webOS 3.9); LG's developer
  forum (file:// origin blocked by CORS; Back 461 missing on some 2022
  models); a gist on webOS debugging (an undocumented appinfo.json CORS
  whitelist); Samsung's developer forum (Origin: file:// on POSTs).
- ReaderVega's CLAUDE.md and archive/CLAUDE.001 (the Vega findings in
  section 2).
