# The game pads' pictures - rendering and deploying them

The reader's Controls page (Settings > Controls with a pad in hand) shows
the pad, with the selected row's button pressed and lit in the readers'
amber. The pictures are rendered ahead of time in Blender from the
owner's models; the reader shows them as PNGs and draws no 3D itself.
This note covers the whole round trip: the models, a render, checking it,
getting the pictures into every build, and changing the logo or a model.
The models' own details (bones, animations, licence) are in
`art/pads/README.md`.

## What is where

| What | Where | Tracked |
|---|---|---|
| The models | `art/pads/xbox.glb`, `ps5.glb`, `steamcontroller.glb` | yes |
| The render script (run BY Blender) | `tools/render_pad.py` | yes |
| The logo swapper (plain Python) | `tools/pad_logo.py` | yes |
| The pictures | `art/pads/render/<prefix>-<button>.png` | NO (git-ignored) |
| Windows: copied at each build | `pads\` beside EpubReader.exe (`tools\postbuild.bat`) | - |
| Linux / macOS: Deploy entries | `pads/` beside the program; the Mac bundle's `Contents/Resources/pads` (`tools/deploy_redist.py --media-only`) | the .dproj |

The pictures are made once on the Windows machine (C:\src\epubunum); the
Linux and Mac builds deploy them from there through PAServer, so Blender
is needed only on Windows.

Which model the reader shows (`TSteamPad.PadModel`, uSteamPad):

| Pad in hand (Steam Input's type) | Model | Prefix |
|---|---|---|
| any PlayStation (PS3, PS4, PS5) | PS5 DualSense | `ps5` |
| Steam Controller, Steam Deck | Steam Controller | `steam` |
| Xbox and everything else (Switch, generic ...) | Xbox Series | `xbox` |

## 1. Render

In PowerShell, from the repository (Blender 4.5 at its usual place; a
newer 4.x works the same - change the folder):

    cd C:\src\epubunum
    & 'C:\Program Files\Blender Foundation\Blender 4.5\blender.exe' --% --background --factory-startup --python tools/render_pad.py -- --model art/pads/xbox.glb --out art/pads/render --prefix xbox
    & 'C:\Program Files\Blender Foundation\Blender 4.5\blender.exe' --% --background --factory-startup --python tools/render_pad.py -- --model art/pads/ps5.glb --out art/pads/render --prefix ps5
    & 'C:\Program Files\Blender Foundation\Blender 4.5\blender.exe' --% --background --factory-startup --python tools/render_pad.py -- --model art/pads/steamcontroller.glb --out art/pads/render --prefix steam

What those parts are for (each has caught us once):
- `&` runs a quoted program path in PowerShell;
- `--%` stops PowerShell reading the rest - without it the `--` is
  swallowed and Blender gets the script's options as its own;
- `--background` renders without opening Blender's window;
- `cd C:\src\epubunum` first - the paths are the repository's
  ("Python file ... could not be opened" = run from another folder).

Each run takes a minute or two and writes, into `art/pads/render`:
`<prefix>-idle.png` (nothing pressed) and one picture per button the
model has - `a b x y`, `up down left right`, `lt rt lb rb`, `menu view`,
`ls rs`, `guide` (no `guide` on the PS5) - 18 for the Xbox and the Steam
Controller, 17 for the PS5. Old pictures of the same names are
overwritten; nothing else is deleted.

Options after the `--` (all optional but the three above): `--width PX`
(default 1600; the height follows the pad), `--tilt DEG` (the view from
above, default 28), `--blend FILE` (also save the scene, to open in
Blender and look at the camera, lights and lit faces).

### The log lines worth reading

- `render_pad: up squared to the world axis (...) (n degrees off)` and the
  same for `right` - the pad is turned square to the view. "kept as the
  buttons give it" means the model is more than 20 degrees off every
  axis: the picture may come out turned (SNAP_DEGREES in the script).
- `render_pad: the frame cut to the pad - ...` - the picture cut to the
  pad with the same margin on all four sides (MARGIN, 4 % of its width).
- `render_pad: the D-pad of <mesh> cut along its diagonals - n faces,
  now m` - the D-pad's quarters made; each direction lights its quarter.
- `render_pad: <button> left out (...)` - the model has no bone or no
  animation for it; that row of the page shows the pad at rest.
- `render_pad: <button> - no faces carried by bone ...: drawn pressed,
  not lit` - the button moves but nothing lights: its faces are weighted
  to another bone in the model.

## 2. Check the pictures

Open a few in any viewer: `xbox-idle`, `steam-idle`, `ps5-idle`, then for
each pad `a`, `lt`, `up`, `right`. Right is:
- the pad square to the view - its top edge level, the two halves mirror
  images, seen a little from above;
- the same clear margin on all four sides, nothing cut off;
- the pressed button moved in and the whole of it amber - the readers'
  amber, (255, 190, 40), $FFBE28; a pale yellow (255, 224, 110) means
  the colour went in as sRGB where Blender wants linear (zip 630);
- on the D-pad only the arm pressed, its edges straight, the middle not
  lit (zip 631; the log's "the D-pad - reach ..., lit from ..." says
  where the arm was taken to begin).

The real test is the reader itself (section 4): the pictures at the size
the page shows them, switching pads.

## 3. Deploy

### Windows (the desktop and the Steam Windows depot)

Nothing to do but build EpubReader: `tools\postbuild.bat` mirrors
`art\pads\render\*.png` into `pads\` beside the program at every build,
every configuration ("postbuild: pads ... copied"; "warning - no pictures
in ...\art\pads\render" when nothing has been rendered). Mirrored: a
picture no longer rendered goes from `pads\` too. The Steam Windows depot
takes the program's folder as before - `pads\` with it.

A build COPIED by hand to where Steam runs it (the owner's Windows test
in Big Picture, from the build output to
`E:\SteamLibrary\steamapps\common\EPubUnum Reader\`): `pads\` goes
with the exe, as `steaminput\` does (2026-12-04 00:27: missed once - the
log said "no pads' pictures (no "pads" folder beside the program)"). On
its own:

    robocopy "C:\src\epubunum\art\pads\render" "E:\SteamLibrary\steamapps\common\EPubUnum Reader\pads" *.png /mir

### Linux and macOS (PAServer deploys)

After the FIRST render, and again whenever the set of files changes (a
model with more or fewer buttons; the same names re-rendered need nothing):

    cd C:\src\epubunum
    python tools\deploy_redist.py --media-only

It writes the reader's Deploy entries for every picture in
`art\pads\render` - Linux64 `pads/` beside the program, OSXARM64 the
bundle's `Contents/Resources/pads/` - and nothing else of the .dproj.
Then REOPEN the project in the IDE (it does not notice the .dproj
changing under it), build and deploy as usual; the Steam Linux and Mac
depots take what PAServer deployed - check `pads/` is there in each.

### A build run from the repository

A debug build run where it was built finds `art/pads/render` itself (up
to six folders above the program) - no copy needed.

## 4. See them in the reader

Settings > Controls with a pad in hand. The debug log says where the
pictures came from and which pad:

    controls: the pads' pictures from <folder>
    controls: the pad page with its picture (<model>, W x H px)

or `controls: no pads' pictures (no "pads" folder beside the program ...)`
- then section 3 was missed for that platform. Moving through the rows
lights each row's button; a row with two buttons shows them in turn. To see another model, connect that pad and
use it (the page follows the pad in use - the last control used).

## 5. The logo on the centre button

The centre (Guide / PS) button shows a picture embedded in each model,
named `Logo` (the PS5's `Logo.png`). Since zip 627 it is THE READER'S
OWN - the icon's art (the open book, the amber word, the play badge) on
its navy, `art/pads/logo.png` (512 x 512), made by
`tools/make_ios_icons.py --pad-logo` from the same drawing as the iPhone
/ iPad / Apple TV icons, and already swapped into the three models (the
models' maker's logo was there before).

The round button shows only a circle of the picture - the PS5's least
(u 0.115 - 0.914, v 0.081 - 0.916) - so the art is centred and kept
within 0.36 of the side from the middle (PAD_LOGO_RADIUS); the navy runs
to the edges.

To change it (the icon redrawn, or another picture):

1. Make the picture - the reader's art again after the icon changes:

       cd C:\src\epubunum
       python tools\make_ios_icons.py --pad-logo

   or any SQUARE PNG (512 x 512 as now) saved as `art\pads\logo.png`,
   its art inside the middle circle as above.
2. Swap it into the three models (plain Python - no Blender; only the
   picture changes, meshes, armature and animations stay byte for byte):

       python tools\pad_logo.py --png art\pads\logo.png art\pads\xbox.glb art\pads\ps5.glb art\pads\steamcontroller.glb

   `python tools\pad_logo.py --check art\pads\xbox.glb art\pads\ps5.glb art\pads\steamcontroller.glb`
   says which picture each holds (size, bytes) and changes nothing.
3. Render again (section 1) - all three; the same names, so no
   `deploy_redist.py` run is needed.
4. The three .glb files and logo.png are the repository's changes.

## 6. Change or add a model

A replacement GLB keeps the same names and the script needs no change:
ONE armature, a bone per button (`A B X Y DPad Stick_Left Stick_Right
Shoulder_Left Shoulder_Right Trigger_Left Trigger_Right Menu View
Guide`), a press animation per button (`A_Press ... DPad_Up ...
Trigger_Left_Press_Full ...`; the PlayStation's face buttons
`X_Press Circle_Press Square_Press Triangle_Press`), every press deepest
0.233 s in (PRESS_TIME). The full lists: `art/pads/README.md`.

A NEW pad (the Steam Deck's own, the Switch Pro - planned) needs: its GLB
in `art/pads/`, a prefix; `PadModel` in `demos/common/uSteamPad.pas`
returning that prefix for its Steam Input types; its row in both tables
above; then render it (section 1) and run `deploy_redist.py
--media-only` (new files).

## 7. When something looks wrong

- Blender's window opens and nothing renders: `--background` or `--%`
  missing (section 1).
- The pad turned: the log's "squared" lines (section 1); a model built
  off-axis needs SNAP_DEGREES raised or its axes fixed in Blender.
- A pressed button not lit, or lit in the wrong place: the "no faces
  carried" line; `--blend` and look at the bone's vertex group.
- Faint lines across the dark D-pad: the cut along its diagonals
  showing in the shading - say so, it can be smoothed.
- The page shows no pad: the log's `controls:` lines (section 4).
