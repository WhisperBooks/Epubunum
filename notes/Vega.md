# Vega OS - the Fire TV Sticks' new system (notes, 2026-11-30)

What we know about Amazon's Vega OS, why it matters to epubunum, what is
set up, and what has to be read before a Vega reader is written. Kept in
step with CLAUDE.md (its "VEGA OS" item under Next). Nothing here is
assumed from memory: each fact came from Amazon's developer pages or the
press (sources at the end) or from the owner's own machines.

## 1. What Vega is

- Amazon's Linux-based operating system for Fire TV, announced
  2025-09-30 with the Fire TV Stick 4K Select, the first Vega device.
- NOT ANDROID: no .apk, no sideloading, no Fire OS app runs on it.
  Apps are made for Vega and come from the Amazon Appstore only (a
  developer's own builds run on a stick in Developer Mode).
- Apps are React Native for Vega (TypeScript; the React Native version
  depends on the SDK) or web apps; native code only as C++ Turbo
  Modules. App packages are .vpkg.
- USB drives mount, but are not usable for media (so far): a Vega
  reader STREAMS (BookManager, the Public library), as the Apple TV's
  does.

## 2. Which devices

- VEGA: every Fire TV Stick from the 4K Select (2025) on - the Fire TV
  Stick 4K Select (AFTCA002, Vega OS 1.1), the Fire TV Stick HD (2026,
  AFTCL001, Vega OS 1.1), the Fire TV Stick 4K 3rd gen (2026, AFTCR001,
  Vega OS 2.0). Amazon: "Starting with Fire TV Stick 4K Select, all
  future Fire TV Sticks will run on Vega." The 4K 3rd gen replaced the
  4K Select and the 4K Plus.
- FIRE OS (= Android; the Delphi reader runs there, 32-bit build):
  Fire TV Stick 4K Max (2nd gen - the last Android stick sold), Fire TV
  Cube, the older sticks (4K Plus, 4K, HD 1st gen, Lite), and the TVs
  with Fire TV built in (Ember, 2 / 4 Series, Omni; Hisense, TCL ...:
  Fire OS 8 = Android 11 or Fire OS 14 = Android 14).
- WHICH ONE IS IT: Settings > My Fire TV > About - an OS version that
  starts with 1 or 2 is Vega; the build model is there too (AFTxxx).
  Amazon's product pages do not say which system a stick runs, and the
  Stick HD (2026, Vega) has the same name as the Stick HD (Fire OS).

## 3. The owner's devices

| Device | System | Use |
|---|---|---|
| Fire TV Stick 4K (3rd gen, 2026) | Vega OS 2.0 | THE VEGA TEST DEVICE (bought as a Fire OS stick - kept for Vega) |
| Amazon Ember 32" 2-Series TV | Fire OS 8 (Android 11, 32-bit) | Fire OS test - the Delphi reader's Android 32-bit build |
| An older Fire TV Stick (to be found) | Fire OS (likely 32-bit) | a second Fire OS test |
| NVIDIA Shield (P2897) | Android 11 (64-bit) | the Android TV test |

The Vega stick: 192.168.1.225, connected by TCP/IP (port 5555).

## 4. The decision (owner, 2026-11-30)

- 20:44 "Aargh - FireTV Stick is a Vega OS" (the stick ordered for Fire
  OS testing came with Vega).
- 21:04 "This means after Android it'll be Vega" - the plan's order is
  now: Android finished -> A VEGA READER -> a headless BookManager ->
  Fire OS TVs -> Kindle Fire 8.
- 21:07 "there are limited Vega apps so a smaller pond to play in".
- 21:34 "We've got Android to finish first."
- A VEGA READER IS A NEW APP in its own repository,
  WhisperBooks/ReaderVega (to be made by the owner) - as ReaderTVOS is
  for the Apple TV: written from notes/Link-protocol.md (BookManager's
  link as the readers speak it, the Public library in its section 10),
  streaming only. Nothing of the Delphi reader runs there. (lib/ built
  by FPC as an aarch64 library behind a C++ Turbo Module is possible in
  principle, but would save only the EPUB parsing - the view, the
  player and the menus are new either way. Not planned.)

## 5. The SDK on the Mac mini (2026-11-30 21:20)

Installed by Amazon's installer script (the owner ran it from his src
folder):

    curl -fsSL https://sdk-installer.vega.labcollab.net/get_vvm.sh | bash && source ~/vega/env

- Vega CLI 1.4.9 (in ~/vega/bin; `kepler` is a link to `vega` for old
  scripts); the SDK's components on the SN770 volume (vega/sdk - chosen
  at the installer's prompt; the setting is ~/vega/config.json).
- SDK 2.0.15159 (channel main, the active one), with the Vega Virtual
  Device (VVD - a Vega emulator on the Mac).
- Vega Studio (the VS Code extension) NOT installed - VS Code is not on
  the Mac; the CLI does everything. From the VS Code Marketplace if
  wanted: amazon-devices.kepler-studio.
- Amazon Devices BuilderTools (AI context for a project) declined.
- The SDK and its tools send TELEMETRY by default (the installer says
  so; how to opt out: Amazon's telemetry page,
  developer.amazon.com/docs/vega/latest/telemetry.html).
- Useful:

      vega --version              # CLI 1.4.9, active SDK 2.0.15159
      vega sdk list-installed     # (vega sdk ls)
      vega sdk list-remote
      vega update

  The CLI's logs: vega-sdk/main/<version>/logs under the components'
  folder.

## 6. Developer Mode on the stick (done 2026-11-30)

From Amazon's Vega 2.0 "Developer Mode" page:

1. On the stick: Settings > My Fire TV > About, select the device's
   name, press the remote's centre button seven times ("You are now a
   developer"); Back; Developer options > Developer Mode > Continue - a
   6-character code is shown.
2. On the Mac: `vega devmode login` (a browser opens - sign in with the
   Amazon Developer account, Allow), then
   `vega devmode enable-device --code <code>` (a vendor chosen if the
   account has more than one). The stick reboots.
3. On the stick: Developer Options > Developer Mode shows Enabled.

Developer Mode is turned off from the same row (a reboot); the
Developer Options menu stays. A factory reset deregisters the stick.

## 7. Connecting from the Mac (done 2026-11-30 21:32)

USB did not show the stick (`vega device list`: "No devices found").
By the network instead (Amazon's "Configure VDA over TCP/IP" page):

1. On the stick: Settings > My Fire TV > Developer Options > Connection
   Mode > TCP/IP > Use standard port 5555 > Continue (a reboot). A port
   of our own (above 1024): Developer Options > Change port.
2. On the Mac:

       vega exec vda connect 192.168.1.225:5555
       vega exec vda devices        # 192.168.1.225:5555   device
       vega device list             # "Found the following device"
       vega device shell            # the Developer Mode shell: sh(com.amazon.dev.shell):/$

- The stick's address: Settings > My Fire TV > About > Network.
- The Mac and the stick on the same network, port 5555 open.
- An adb server on the host can take the device / port: `adb
  kill-server` first (the Mac has no adb - not an issue there).
- Back to USB: `vega exec vda usb` with the cable in, or Connection Mode
  > USB.
- A device by its address: `vega exec vda -s 192.168.1.225:5555 shell`,
  or VEGA_SERIAL=192.168.1.225:5555.
- An app (once there is one):

      vega device install-app --packagePath <the .vpkg>
      vega device launch-app --appName <component id>

- OFF, ASLEEP, RESTARTED (owner's question 2026-11-30 22:43; as on Fire
  OS, not yet checked on Amazon's Vega pages): a stick has no off - hold
  Home ~3 s > Sleep (or Settings > Sleep); OFF = its power unplugged;
  Settings > My Fire TV > Restart (or Select + Play / Pause held ~5 s).
  Developer Mode should stay on; after a restart or an unplug run
  `vega exec vda connect 192.168.1.225:5555` again (its address from
  About > Network if the router gave it another).

## 8. What a Vega reader needs - TO READ in Amazon's docs before its first zip

The Apple TV reader (ReaderTVOS) is the model: what it does, a Vega
reader does. For each, the Vega way is to be found in Amazon's Vega 2.0
documentation (developer.amazon.com/docs/vega/2.0/...) - NOT assumed:

1. Making an app: `vega` CLI project creation, the manifest
   (manifest.toml - the app's id, its name, its permissions), the build
   (.vpkg), running on the stick and on the Virtual Device; the React
   Native version this SDK uses; which npm packages work on Vega.
2. THE NETWORK: plain HTTP to a LAN address (BookManager is
   http://<ip>:47821+, no TLS) - is cleartext allowed, is a permission
   needed (as Android's usesCleartextTraffic / iOS's ATS)? HTTPS for the
   Public library (library.json and byte ranges). fetch() with a Range
   header and a binary answer (ArrayBuffer).
3. FINDING BOOKMANAGER: UDP broadcast (port 47820) or Bonjour / mDNS
   (_epubunum._tcp) - is either open to an app? If not: a typed address,
   as the iPad's "Address..." (GET /info). Pairing: POST /pair with the
   6-digit code (notes/Link-protocol.md).
4. THE BOOK: an EPUB is a ZIP read by HTTP ranges (/book?path&offset&
   length, 512 KiB blocks): a ZIP reader in TypeScript over ranges
   (central directory at the end), inflate (raw deflate) for the
   compressed entries - a library that works on Vega, or our own;
   XHTML / OPF / SMIL parsing (an XML parser that works there).
5. THE AUDIO: the book's audio is STORED in the EPUB; it plays from
   BookManager's /slice by URL (HTTP ranges) - Vega's media player
   (Amazon's W3C-media player for Vega, or what the docs name): playing
   an http:// URL, seeking, the position read often (for the word
   highlight), the rate (speed), playing with the screen saver kept off.
6. THE PAGE: text laid out in pages or a scrolling column, a font size,
   the word / phrase / sentence lit as it is read (the timing from the
   book's SMIL), dark and light. What Vega's React Native gives for text
   (Text spans, measuring) and how fast it is on a stick.
7. THE REMOTE: the D-pad, OK, Back, Play / Pause, Menu, fast-forward /
   rewind - which key events an app gets, and Back's rule (the system
   takes it? an app may keep it for its own pages); focus movement in
   lists (the library's covers).
8. STORAGE: what an app may keep (settings, the pairing token, the
   reading places, a book's index, the covers), and how much - the
   stick's storage is small; the reader's rule "never the last space"
   (1 GiB left) applies.
9. THE STORE: the Amazon Appstore's rules for Vega apps (content,
   network use, a privacy policy - www.epubunum.com), and the cost
   Amazon has announced for cloud apps (does a LAN / HTTPS reader
   count?).

The plan for ReaderVega's first zips is written after this reading, in
ReaderVega's own CLAUDE.md, and given to the owner before any code.

## 9. Sources

- Amazon Developer, Vega 2.0: "Developer Mode"
  (developer.amazon.com/docs/vega/2.0/developer-mode), "Run your apps"
  (/docs/vega/2.0/run-apps.html), "Configure VDA over TCP/IP"
  (/docs/vega/2.0/vda-over-tcpip.html), "VDA issues"
  (/docs/vega/2.0/vda-issues.html); "Fire OS overview" - the device /
  build model / OS table (/docs/fire-tv/fire-os-overview.html).
- AFTVnews: which Fire TVs run Vega and do not sideload; the 3rd-gen
  Fire TV Stick 4K (Vega) replacing the 4K Select and 4K Plus; Amazon's
  "all future Fire TV Sticks will run on Vega".
- Android Authority (2026-08): future sticks Vega, other Fire TV
  hardware stays on Fire OS.
