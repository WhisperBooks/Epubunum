"""Renders a TV remote's pictures for the readers' control display.

Run by Blender, not by Python on its own (it needs bpy). In PowerShell the
program's path needs "&" before it and "--%" after it (or PowerShell takes
the arguments for its own):

    & "<Blender folder>\\blender.exe" --% --background ...

    blender --background --factory-startup --python tools/render_remote.py --
        --model art/remotes/firetv-remote.fbx --out art/remotes/render/firetv

The model (the owner's, commissioned, CC0 - art/remotes/README.md) is one
mesh whose buttons are loose parts: the body ("Black"), the buttons
("Grey") and the symbols printed on them ("Logos"). This script separates
the loose parts, puts each symbol with the button it sits on, names the
buttons by where they are, adds the OK (Select) disc the model does not
have inside the D-pad ring, and renders one picture per button: that
button pressed into the remote and lit amber (the readers' highlight),
the D-pad's directions by the ring tilting that way with its quarter lit.
Plus "idle" - nothing pressed. Each picture: <prefix>-<button>.png, RGBA
with a transparent background, the remote upright, seen from a little
below the top so the press shows.

Options (after the "--"):
  --model FILE     the remote's FBX
  --out FOLDER     where the PNGs go (made when missing)
  --prefix NAME    the file names' start (default: firetv)
  --height PX      the pictures' height (default 1200; width follows)
  --tilt DEG       the view's tilt from straight on (default 20)
  --blend FILE     also save the scene as it was set up (to look at it)

Written for Blender 4.x; not run where it was written (no Blender there).
"""

import argparse
import math
import os
import sys

import bpy
from mathutils import Matrix, Vector

# How far a pressed button goes in, in the model's units (the buttons
# stand about 0.07 above the body) - never so far that its top goes under
# the body's face (PRESS_CLEAR above it stays; zip 504's OK vanished).
PRESS = 0.05
PRESS_CLEAR = 0.012
# The D-pad ring's tilt towards a direction pressed, degrees (the ring
# stands only 0.04 above the body: zip 504's 4 degrees sank the quarter
# pressed, and its lit band, into the body).
RING_TILT = 1.5
# The readers' highlight amber (ReaderTVOS BlockText.amber, uMain's).
AMBER = (1.0, 0.745, 0.157, 1.0)
# The D-pad ring's centre in the model (its loose part: radii 0.70 - 1.00
# around this point) and the OK disc made inside it.
RING_CENTRE = (0.0, 2.127)
OK_RADIUS = 0.66
OK_TOP = 0.62
OK_BOTTOM = 0.40
# The lights: sun lights, so the model's size in the world (the FBX's
# units) does not matter - strength 1 lights a white face white. The key
# from the top left in front, the fill from the right, a rim from behind
# the top (outlines a black remote on a dark screen), and an even ambient.
# Raise or lower them if the pictures come out dark or burnt.
SUN_KEY = 3.0
SUN_FILL = 1.0
SUN_RIM = 2.0
AMBIENT = 0.35
# The lit button's glow: it shows the amber by itself (its own colour is
# kept near black, so the lights cannot bleach it).
GLOW = 1.0


def args():
    """The options after Blender's "--"."""
    argv = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
    p = argparse.ArgumentParser(description='Renders a TV remote, one picture per button pressed.')
    p.add_argument('--model', required=True)
    p.add_argument('--out', required=True)
    p.add_argument('--prefix', default='firetv')
    p.add_argument('--height', type=int, default=1200)
    p.add_argument('--tilt', type=float, default=20.0)
    p.add_argument('--blend', default='')
    return p.parse_args(argv)


def clear_scene():
    """An empty scene (factory startup has a cube, a camera and a light)."""
    for ob in list(bpy.data.objects):
        bpy.data.objects.remove(ob, do_unlink=True)
    for block in (bpy.data.meshes, bpy.data.materials, bpy.data.cameras, bpy.data.lights):
        for item in list(block):
            if item.users == 0:
                block.remove(item)


def material(name, colour, emission=0.0):
    """A plain, satin Principled material.
    name: its name; colour: RGBA - with emission the glow's colour, the
    surface itself near black; emission: glow strength (0 = none)."""
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    m.use_nodes = True
    bsdf = next((n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'), None)
    if bsdf is None:
        bsdf = m.node_tree.nodes.new('ShaderNodeBsdfPrincipled')
        out = next((n for n in m.node_tree.nodes if n.type == 'OUTPUT_MATERIAL'), None)
        if out is None:
            out = m.node_tree.nodes.new('ShaderNodeOutputMaterial')
        m.node_tree.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])
    bsdf.inputs['Base Color'].default_value = (0.02, 0.02, 0.02, 1.0) if emission > 0 else colour
    bsdf.inputs['Roughness'].default_value = 0.6
    # a weak gloss (Blender 4: 'Specular IOR Level'; 3.x: 'Specular')
    for key in ('Specular IOR Level', 'Specular'):
        if key in bsdf.inputs:
            bsdf.inputs[key].default_value = 0.2
            break
    # the model's FBX materials say TransparentColor 1,1,1, which Blender's
    # importer reads as Alpha 0 - everything but the lit button vanished
    bsdf.inputs['Alpha'].default_value = 1.0
    if hasattr(m, 'blend_method'):
        m.blend_method = 'OPAQUE'
    if emission > 0:
        # Blender 4: 'Emission Color'; 3.x: 'Emission'
        key = 'Emission Color' if 'Emission Color' in bsdf.inputs else 'Emission'
        bsdf.inputs[key].default_value = colour
        bsdf.inputs['Emission Strength'].default_value = emission
    return m


def part_material(obj):
    """The name of the material on a part's first face ('' when none)."""
    mesh = obj.data
    if not mesh.polygons or not mesh.materials:
        return ''
    m = mesh.materials[mesh.polygons[0].material_index]
    return m.name if m else ''


def local_box(obj):
    """A part's box in the model's own coordinates (the separated parts
    keep the model's transform): (min Vector, max Vector)."""
    xs = [v.co.x for v in obj.data.vertices]
    ys = [v.co.y for v in obj.data.vertices]
    zs = [v.co.z for v in obj.data.vertices]
    return Vector((min(xs), min(ys), min(zs))), Vector((max(xs), max(ys), max(zs)))


def name_button(lo, hi):
    """A button's name from where it is on the remote (the Fire TV remote:
    the voice button at the top, the D-pad ring, Back / Home / Menu, then
    Rewind / Play-Pause / Fast-forward)."""
    cx, cy = (lo.x + hi.x) / 2, (lo.y + hi.y) / 2
    if hi.x - lo.x > 1.5:
        return 'ring'
    if cy > 3.0:
        return 'voice'
    if -0.5 < cy < 0.5:
        return 'back' if cx < -0.3 else ('home' if cx < 0.3 else 'menu')
    if cy <= -0.5:
        return 'rewind' if cx < -0.3 else ('playpause' if cx < 0.3 else 'fastforward')
    return 'extra'


def mesh_object(name, verts, faces, matrix, mat):
    """A new object from vertices in the model's coordinates.
    matrix: the model's transform; mat: its material."""
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(verts, [], faces)
    mesh.update()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    obj.matrix_world = matrix.copy()
    mesh.materials.append(mat)
    return obj


def ok_disc(matrix, mat, segments=48):
    """The OK (Select) button the model lacks: a disc inside the ring."""
    cx, cy = RING_CENTRE
    verts = []
    for z in (OK_BOTTOM, OK_TOP):
        for i in range(segments):
            a = 2 * math.pi * i / segments
            verts.append((cx + OK_RADIUS * math.cos(a), cy + OK_RADIUS * math.sin(a), z))
    faces = [list(range(segments))[::-1], list(range(segments, 2 * segments))]
    for i in range(segments):
        j = (i + 1) % segments
        faces.append([i, j, segments + j, segments + i])
    return mesh_object('ok', verts, faces, matrix, mat)


def ring_quarter(direction, matrix, mat, segments=16):
    """The ring's quarter lit for a direction: a thin band on its top."""
    cx, cy = RING_CENTRE
    middle = {'right': 0, 'up': 90, 'left': 180, 'down': 270}[direction]
    z = 0.612
    verts = []
    for i in range(segments + 1):
        a = math.radians(middle - 40 + 80 * i / segments)
        for r in (0.72, 0.98):
            verts.append((cx + r * math.cos(a), cy + r * math.sin(a), z))
    faces = [[2 * i, 2 * i + 1, 2 * i + 3, 2 * i + 2] for i in range(segments)]
    return mesh_object('ring-' + direction, verts, faces, matrix, mat)


def main():
    o = args()
    clear_scene()
    bpy.ops.import_scene.fbx(filepath=os.path.abspath(o.model))
    meshes = [ob for ob in bpy.context.scene.objects if ob.type == 'MESH']
    if len(meshes) != 1:
        raise SystemExit('expected one mesh in the model, found %d' % len(meshes))
    model = meshes[0]
    model_matrix = model.matrix_world.copy()

    # the plain colours (FBX materials come in with whatever the exporter
    # wrote): the body near black, the buttons dark grey, the symbols white
    for m in model.data.materials:
        if m is None:
            continue
        if m.name.startswith('Black'):
            material(m.name, (0.025, 0.025, 0.028, 1.0))
        elif m.name.startswith('Grey'):
            material(m.name, (0.09, 0.09, 0.095, 1.0))
        elif m.name.startswith('Logos'):
            material(m.name, (0.85, 0.85, 0.85, 1.0))
        else:
            material(m.name, (0.09, 0.09, 0.095, 1.0))
    grey = next((m for m in model.data.materials if m and m.name.startswith('Grey')), None)
    lit = material('Pressed', AMBER, emission=GLOW)

    # the loose parts
    bpy.ops.object.select_all(action='DESELECT')
    model.select_set(True)
    bpy.context.view_layer.objects.active = model
    bpy.ops.object.mode_set(mode='EDIT')
    bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.mesh.separate(type='LOOSE')
    bpy.ops.object.mode_set(mode='OBJECT')
    parts = [ob for ob in bpy.context.scene.objects if ob.type == 'MESH']

    buttons = {}
    logos = []
    body_top = -1e9
    for p in parts:
        lo, hi = local_box(p)
        kind = part_material(p)
        if kind.startswith('Grey'):
            name = name_button(lo, hi)
            if name in buttons:
                name = '%s-%d' % (name, len(buttons))
            p.name = name
            buttons[name] = [p]
        elif kind.startswith('Logos'):
            logos.append((p, lo, hi))
        else:
            p.name = 'body'
            body_top = max(body_top, hi.z)
    # each symbol with the button under it
    for p, lo, hi in logos:
        cx, cy = (lo.x + hi.x) / 2, (lo.y + hi.y) / 2
        for name, group in buttons.items():
            blo, bhi = local_box(group[0])
            if blo.x <= cx <= bhi.x and blo.y <= cy <= bhi.y:
                p.name = name + '-symbol'
                group.append(p)
                break
    buttons['ok'] = [ok_disc(model_matrix, grey)]
    print('render_remote: buttons', ', '.join('%s (%d parts)' % (n, len(g)) for n, g in sorted(buttons.items())))
    print('render_remote: the body\'s face at %.3f' % body_top)
    missing = [n for n in ('voice', 'ring', 'back', 'home', 'menu', 'rewind', 'playpause', 'fastforward')
               if n not in buttons]
    if missing:
        print('render_remote: NOT FOUND in the model: ' + ', '.join(missing))

    # the model's axes in the world: its face's normal (local +Z), its
    # length (local +Y), its width (local +X)
    m3 = model_matrix.to_3x3()
    normal = (m3 @ Vector((0, 0, 1))).normalized()
    along = (m3 @ Vector((0, 1, 0))).normalized()
    across = (m3 @ Vector((1, 0, 0))).normalized()
    scale = (m3 @ Vector((0, 1, 0))).length
    top = model_matrix @ Vector((0, 4.55, 0))
    bottom = model_matrix @ Vector((0, -4.64, 0))
    centre = (top + bottom) / 2
    length = (top - bottom).length

    # the camera: orthographic, straight at the face, tilted so the view
    # comes from a little below the top (a press shows as a step)
    tilt = math.radians(o.tilt)
    view = (normal * math.cos(tilt) - along * math.sin(tilt)).normalized()
    cam_data = bpy.data.cameras.new('camera')
    cam_data.type = 'ORTHO'
    cam_data.ortho_scale = length * 1.08
    cam = bpy.data.objects.new('camera', cam_data)
    bpy.context.collection.objects.link(cam)
    cam.location = centre + view * length * 3
    z_axis = view
    y_axis = (along - z_axis * along.dot(z_axis)).normalized()
    x_axis = y_axis.cross(z_axis).normalized()
    cam.matrix_world = Matrix((
        (x_axis.x, y_axis.x, z_axis.x, cam.location.x),
        (x_axis.y, y_axis.y, z_axis.y, cam.location.y),
        (x_axis.z, y_axis.z, z_axis.z, cam.location.z),
        (0, 0, 0, 1)))
    bpy.context.scene.camera = cam

    # the lights (zip 503's area light sat where the face mirrored it into
    # the camera - a white glare over everything): each from where the
    # face cannot reflect it at the camera
    for name, towards, strength in (('key', normal + along * 0.8 - across * 0.9, SUN_KEY),
                                    ('fill', normal * 0.6 + across, SUN_FILL),
                                    ('rim', -normal * 0.5 + along + across * 0.3, SUN_RIM)):
        light = bpy.data.lights.new(name, 'SUN')
        light.energy = strength
        light.angle = math.radians(8)
        lo = bpy.data.objects.new(name, light)
        bpy.context.collection.objects.link(lo)
        lo.location = centre + towards.normalized() * length * 2
        lo.rotation_euler = (-towards).to_track_quat('-Z', 'Y').to_euler()

    scene = bpy.context.scene
    engines = [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties['engine'].enum_items]
    for engine in ('BLENDER_EEVEE_NEXT', 'BLENDER_EEVEE', 'CYCLES'):
        if engine in engines:
            scene.render.engine = engine
            break
    scene.render.film_transparent = True
    # colours as given (Blender's default AgX bleaches a bright amber white)
    scene.view_settings.view_transform = 'Standard'
    scene.view_settings.look = 'None'
    scene.render.resolution_y = o.height
    scene.render.resolution_x = int(o.height * 0.42) // 2 * 2
    scene.render.image_settings.file_format = 'PNG'
    scene.render.image_settings.color_mode = 'RGBA'
    if scene.world is None:
        scene.world = bpy.data.worlds.new('world')
    scene.world.use_nodes = True
    background = next((n for n in scene.world.node_tree.nodes if n.type == 'BACKGROUND'), None)
    if background is None:
        background = scene.world.node_tree.nodes.new('ShaderNodeBackground')
        out = next((n for n in scene.world.node_tree.nodes if n.type == 'OUTPUT_WORLD'), None)
        if out is None:
            out = scene.world.node_tree.nodes.new('ShaderNodeOutputWorld')
        scene.world.node_tree.links.new(background.outputs['Background'], out.inputs['Surface'])
    background.inputs['Color'].default_value = (1.0, 1.0, 1.0, 1.0)
    background.inputs['Strength'].default_value = AMBIENT

    if o.blend:
        bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(o.blend))
    os.makedirs(o.out, exist_ok=True)

    def render(name):
        scene.render.filepath = os.path.join(os.path.abspath(o.out), '%s-%s.png' % (o.prefix, name))
        bpy.ops.render.render(write_still=True)
        print('render_remote: ' + scene.render.filepath)

    kept_materials = {}

    def press(group, on):
        """Pushes a button (and its symbols) in and lights it, or back."""
        depth = max(0.0, min(PRESS, local_box(group[0])[1].z - body_top - PRESS_CLEAR))
        step = -normal * depth * scale * (1 if on else -1)
        for p in group:
            p.location += step
        button = group[0]
        if on:
            kept_materials[button.name] = list(button.data.materials)
            for i in range(len(button.data.materials)):
                button.data.materials[i] = lit
        else:
            for i, m in enumerate(kept_materials.pop(button.name, [])):
                button.data.materials[i] = m

    render('idle')
    for name in sorted(buttons):
        if name == 'ring':
            continue
        press(buttons[name], True)
        render(name)
        press(buttons[name], False)

    # the D-pad's directions: the ring tilted that way, its quarter lit
    if 'ring' in buttons:
        ring = buttons['ring'][0]
        pivot = model_matrix @ Vector((RING_CENTRE[0], RING_CENTRE[1], 0.5))
        kept = ring.matrix_world.copy()
        for direction, axis, sign in (('up', across, -1), ('down', across, 1),
                                      ('left', along, -1), ('right', along, 1)):
            turn = (Matrix.Translation(pivot) @ Matrix.Rotation(math.radians(RING_TILT * sign), 4, axis) @
                    Matrix.Translation(-pivot))
            ring.matrix_world = turn @ kept
            band = ring_quarter(direction, model_matrix, lit)
            band.matrix_world = turn @ model_matrix
            render(direction)
            bpy.data.objects.remove(band, do_unlink=True)
            ring.matrix_world = kept


if __name__ == '__main__':
    main()
