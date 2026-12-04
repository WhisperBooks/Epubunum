# Game pads

3D models of the game pads, for the reader's Controls page (Settings >
Controls with a pad): one picture per button, rendered on demand in
Blender by `tools/render_pad.py`, so the reader shows the pad in hand
with the chosen row's button pressed and lit, without drawing 3D.

The models were commissioned by the project's owner and are released by
him under CC0 1.0 (public domain dedication,
https://creativecommons.org/publicdomain/zero/1.0/). The pads' makers'
names and trademarks are not part of that: the pictures show a pad the
way a player holds it, nothing more. The picture on the centre button
(the embedded "Logo") is the reader's own since zip 627 - `logo.png`
here, the icon's art (`tools/make_ios_icons.py --pad-logo`), put in the
models by `tools/pad_logo.py` (notes/pad-renders.md, part 5).

THE WHOLE ROUND TRIP - render, check, deploy, the logo, a new model:
`notes/pad-renders.md`.

## The models

| File | The pad | Shown for (the owner, 2026-12-03) |
|---|---|---|
| `logo.png` | - | the centre button's picture, in all three (zip 627) |
| `xbox.glb` | Xbox Series controller | Xbox pads and every pad not named below (Switch, generic ...) |
| `ps5.glb` | PlayStation 5 DualSense | every PlayStation pad |
| `steamcontroller.glb` | Steam Controller | the Steam Controller and the Steam Deck |

The reader picks the model by Steam Input's type of the pad in hand
(`TSteamPad.PadModel`: `xbox`, `ps5`, `steam`).

Each GLB has ONE armature (`Armature` > `Root` > `Body` > a bone per
button) skinning its meshes, and a press animation per button. The
bones: `A` `B` `X` `Y` (the face buttons by place - bottom, right, left,
top; on the PS5 cross, circle, square, triangle), `DPad`, `Stick_Left`,
`Stick_Right`, `Shoulder_Left`, `Shoulder_Right`, `Trigger_Left`,
`Trigger_Right`, `Menu`, `View`, `Profile`, `Guide` (not on the PS5);
the Steam Controller's back grips `BackGrip4.L` ... The animations:
`A_Press` `B_Press` `X_Press` `Y_Press` (the PS5: `X_Press` = cross on
bone A, `Circle_Press`, `Square_Press`, `Triangle_Press`),
`DPad_Up / Down / Left / Right`, `Stick_*_Up / Down / Left / Right /
Press / Spin_CW / Spin_CC`, `Shoulder_*_Press`, `Trigger_*_Press_Full /
Soft`, `Menu_Press`, `View_Press`, `Guide_Press`, `Profile_Press`,
`L4 / L5 / R4 / R5_Press` (back grips), `EmptyAction`. Every press is
deepest 0.233 s in (read from the files, zip 622).

## Rendering

Blender 4.x, from the repository's root, once per model (in PowerShell
the program's path needs `&` before it and `--%` after it: `& "<Blender
folder>\blender.exe" --% --background ...`):

    blender --background --factory-startup --python tools/render_pad.py -- --model art/pads/xbox.glb --out art/pads/render --prefix xbox
    blender --background --factory-startup --python tools/render_pad.py -- --model art/pads/ps5.glb --out art/pads/render --prefix ps5
    blender --background --factory-startup --python tools/render_pad.py -- --model art/pads/steamcontroller.glb --out art/pads/render --prefix steam

Each writes `<prefix>-idle.png` (nothing pressed) and `<prefix>-<button>.png`
for a b x y, up down left right, lt rt, lb rb, menu, view, ls rs, guide
(the ones the model has) - RGBA on a transparent background, the pad
facing you, seen a little from above. The D-pad's four are drawn with the
pad at rest and only the arm's wedge lit (the models' D-pad presses tilt
the whole pad far enough to hide an arm - zip 624). `--width` sets the size (default
1600 px), `--tilt` the view from above (default 28 degrees), `--blend
FILE` saves the scene to look at in Blender.

Then the pictures reach the programs:

- Windows: `tools\postbuild.bat` copies `art\pads\render` to `pads\` beside
  EpubReader at every build;
- Linux and macOS: `python tools/deploy_redist.py --media-only` writes their
  Deploy entries (`pads/` beside the program; `Contents/Resources/pads` in
  the Mac bundle) - run it again after rendering again;
- a build run from the repository finds `art/pads/render` itself.

Only the models are kept in the repository: `art/pads/render/`, `*.blend`
and Blender's backups are git-ignored. Render again after changing a
model or the script.
