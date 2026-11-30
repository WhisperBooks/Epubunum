# TV remotes

3D models of the TV remotes, for the readers' control display: one
picture per button, rendered on demand in Blender by `tools/render_remote.py`,
so every reader (Android TV, Fire TV, the Apple TV's) shows the same
pictures without drawing 3D.

The models were commissioned by the project's owner and are released by
him under CC0 1.0 (public domain dedication,
https://creativecommons.org/publicdomain/zero/1.0/). The remotes' makers'
names and trademarks are not part of that: the pictures show a remote
the way a user holds it, nothing more.

## firetv-remote.fbx

An Amazon Fire TV voice remote, one mesh in three materials: the body
(Black), the buttons (Grey) and the symbols printed on them (Logos).
Every button is a loose part, so it can be moved on its own. In the
model's own coordinates (+Z out of the face, +Y to the top, units as
exported):

- body: x -1.57 .. 1.57, y -4.64 .. 4.55
- voice button: centre (0, 3.47)
- D-pad ring: centre (0, 2.127), radii 0.70 - 1.00 - the model has NO
  OK (Select) button inside it; the script adds a disc there
- Back / Home / Menu: y -0.22 .. 0.22, x -0.76 / 0 / 0.76
- Rewind / Play-Pause / Fast-forward: y -1.07 .. -0.63, the same x

## Rendering

Blender 4.x, from the repository's root (in PowerShell the program's
path needs `&` before it and `--%` after it: `& "<Blender folder>\blender.exe"
--% --background ...`):

    blender --background --factory-startup --python tools/render_remote.py -- --model art/remotes/firetv-remote.fbx --out art/remotes/render/firetv

It writes `firetv-idle.png` (nothing pressed) and one
`firetv-<button>.png` per button - voice, ok, back, home, menu, rewind,
playpause, fastforward, and the D-pad's up, down, left, right (the ring
tilted that way, its quarter lit) - RGBA on a transparent background,
the pressed button pushed in and lit in the readers' amber. `--height`
sets the size (default 1200 px), `--tilt` the view (default 20 degrees
from straight on), `--blend FILE` saves the scene to look at in Blender.

The reader's Android build deploys `render/firetv/*.png` (zip 507:
EpubReader.dproj, `assets\internal\remote`) - render them before building
for Android, or the deployment cannot find them.

Only the models are kept in the repository: `art/remotes/render/`,
`*.blend` and Blender's backups (`*.blend1` ...) are git-ignored. Render
again after changing a model or the script.
