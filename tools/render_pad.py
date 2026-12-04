"""Renders a game pad's pictures for the readers' Controls page.

Run by Blender, not by Python on its own (it needs bpy). In PowerShell the
program's path needs "&" before it and "--%" after it (or PowerShell takes
the arguments for its own):

    & "<Blender folder>\\blender.exe" --% --background ...

    blender --background --factory-startup --python tools/render_pad.py --
        --model art/pads/xbox.glb --out art/pads/render --prefix xbox

The models (the owner's, commissioned, CC0 - art/pads/README.md) are GLBs
with ONE armature: a bone per button (A B X Y, DPad, Stick_Left /
Stick_Right, Shoulder_Left / Right, Trigger_Left / Right, Menu, View,
Guide ...) skinning the meshes, and a press animation per button
(A_Press, DPad_Up, Trigger_Left_Press_Full ...; a PlayStation pad's face
buttons are X_Press - the cross, on bone A - Circle_Press, Square_Press,
Triangle_Press). Every press is deepest 0.233 s into its animation (read
from the three models, zip 622).

One picture per button: the pad posed at that button's press, the faces
the button's bone carries lit in the readers' amber (the D-pad's: only the
arm pressed). Plus "idle" - nothing pressed. Each picture:
<prefix>-<button>.png, RGBA on a transparent background, the pad facing
the viewer, seen a little from above so the shoulders and triggers show.
The buttons' names are the reader's (uReaderInput's READER_PAD_PICS, made
from tools/gen_reader_input.py's bindings): a b x y (the face buttons by
place - bottom, right, left, top), up down left right, lt rt lb rb, menu
(Start / Options), view (Select / Create), ls rs (the sticks pressed),
guide. A button the model has no bone or animation for is left out.

Options (after the "--"):
  --model FILE     the pad's GLB
  --out FOLDER     where the PNGs go (made when missing)
  --prefix NAME    the file names' start (xbox, ps5, steam)
  --width PX       the pictures' width (default 1600; height follows)
  --tilt DEG       the view from above, degrees from straight on (default 28)
  --blend FILE     also save the scene as it was set up (to look at it)

Written for Blender 4.x; not run where it was written (no Blender there).
"""

import argparse
import math
import os
import sys

import bpy
from mathutils import Matrix, Vector

# Every press animation of the three models is deepest here, seconds.
PRESS_TIME = 0.2333
# The readers' highlight amber (ReaderTVOS BlockText.amber, uMain's
# $FFFFBE28) as the screen shows it, sRGB ...
AMBER = (1.0, 0.745, 0.157, 1.0)


def linear(c):
    """sRGB colour c (0 - 1 each, alpha last) as Blender's colour inputs
    take it: LINEAR (zip 630 - 629's buttons came out pale yellow,
    (255, 224, 110), the sRGB numbers read as linear and brightened)."""
    def one(v):
        return v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4
    return (one(c[0]), one(c[1]), one(c[2]), c[3])
# The lit faces' glow (their own colour is kept near black, so the lights
# cannot bleach the amber).
GLOW = 1.0
# A face is a button's when its corners carry at least this much of the
# button's bone, on average.
WEIGHT = 0.5
# The D-pad's arm pressed: the D-pad's faces are CUT along its two
# diagonals (through its middle, seen from the face) before its pictures,
# so every piece lies in one quarter; an arm is the pieces of its quarter -
# a clean wedge to the middle. (623 chose faces by their centres, 624 by
# their corners: both left teeth where the Xbox disc's and the Steam
# Controller's triangles meet at the middle.) The D-pad is drawn AT REST
# for its four pictures - the models' presses tilt it so far that the
# Steam Controller's arm sank out of sight (623's "up").
DPAD_BONE = 'DPad'
# Zip 631 (the owner: "arm only"): the middle of the D-pad is not lit -
# the faces are cut too where each arm begins (a square round the middle),
# and an arm is its quarter BEYOND that cut. Where the arm begins: the
# arms' half width, measured on the model (a cross: where its arms meet);
# never more than this share of the D-pad's reach (a disc, the Xbox's: no
# arms to measure - a ring of the wedge is lit).
ARM_INNER_MAX = 0.35
# The pad's axes from its buttons are squared to the world's axes when
# this near them (zip 625).
SNAP_DEGREES = 20.0
# The margin round the pad, the same on every side: this share of its width.
MARGIN = 0.04
# The lights: sun lights, so the model's size does not matter (as
# render_remote.py). Raise or lower them if the pictures come out dark or
# burnt.
SUN_KEY = 3.0
SUN_FILL = 1.0
SUN_RIM = 2.0
AMBIENT = 0.35

# button -> (its bone, its press animation; a PlayStation pad's own name
# for it, or None)
BUTTONS = {
    'a': ('A', 'A_Press', 'X_Press'),
    'b': ('B', 'B_Press', 'Circle_Press'),
    'x': ('X', 'X_Press', 'Square_Press'),
    'y': ('Y', 'Y_Press', 'Triangle_Press'),
    'up': ('DPad', 'DPad_Up', None),
    'down': ('DPad', 'DPad_Down', None),
    'left': ('DPad', 'DPad_Left', None),
    'right': ('DPad', 'DPad_Right', None),
    'lt': ('Trigger_Left', 'Trigger_Left_Press_Full', None),
    'rt': ('Trigger_Right', 'Trigger_Right_Press_Full', None),
    'lb': ('Shoulder_Left', 'Shoulder_Left_Press', None),
    'rb': ('Shoulder_Right', 'Shoulder_Right_Press', None),
    'menu': ('Menu', 'Menu_Press', None),
    'view': ('View', 'View_Press', None),
    'ls': ('Stick_Left', 'Stick_Left_Press', None),
    'rs': ('Stick_Right', 'Stick_Right_Press', None),
    'guide': ('Guide', 'Guide_Press', None),
}


def args():
    """The options after Blender's "--"."""
    argv = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
    p = argparse.ArgumentParser(description='Renders a game pad, one picture per button pressed.')
    p.add_argument('--model', required=True)
    p.add_argument('--out', required=True)
    p.add_argument('--prefix', required=True)
    p.add_argument('--width', type=int, default=1600)
    p.add_argument('--tilt', type=float, default=28.0)
    p.add_argument('--blend', default='')
    return p.parse_args(argv)


def clear_scene():
    """An empty scene (factory startup has a cube, a camera and a light)."""
    for ob in list(bpy.data.objects):
        bpy.data.objects.remove(ob, do_unlink=True)
    for block in (bpy.data.meshes, bpy.data.materials, bpy.data.cameras, bpy.data.lights, bpy.data.actions):
        for item in list(block):
            if item.users == 0:
                block.remove(item)


def lit_material():
    """The lit button's material: the readers' amber and nothing else - an
    emission alone, so no light's highlight whitens it (zip 623: the first
    renders' lit buttons came out pale)."""
    m = bpy.data.materials.new('pad-lit')
    m.use_nodes = True
    nodes = m.node_tree.nodes
    nodes.clear()
    glow = nodes.new('ShaderNodeEmission')
    glow.inputs['Color'].default_value = linear(AMBER)
    glow.inputs['Strength'].default_value = GLOW
    out = nodes.new('ShaderNodeOutputMaterial')
    m.node_tree.links.new(glow.outputs['Emission'], out.inputs['Surface'])
    if hasattr(m, 'blend_method'):
        m.blend_method = 'OPAQUE'
    return m


def snap(v, what):
    """v made the world axis nearest it when within SNAP_DEGREES (the models
    are made square to the world's axes; the buttons' bones are not quite
    in line - zip 625: 624's pictures came out a little rotated)."""
    axes = [Vector(a) for a in ((1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1))]
    best = max(axes, key=lambda a: a.dot(v))
    angle = math.degrees(math.acos(max(-1.0, min(1.0, best.dot(v)))))
    if angle <= SNAP_DEGREES:
        print('render_pad: %s squared to the world axis %s (%.1f degrees off)' % (what, tuple(best), angle))
        return best
    print('render_pad: %s kept as the buttons give it (%.1f degrees from any world axis)' % (what, angle))
    return v


def find_action(name):
    """The imported action of animation name (the importer may add the
    object's name to it), or None."""
    acts = bpy.data.actions
    if name in acts:
        return acts[name]
    found = [a for a in acts if a.name.startswith(name + '_') or a.name.startswith(name + '.')]
    found.sort(key=lambda a: len(a.name))
    return found[0] if found else None


def main():
    o = args()
    clear_scene()
    bpy.ops.import_scene.gltf(filepath=os.path.abspath(o.model))
    scene = bpy.context.scene
    arm = next((ob for ob in scene.objects if ob.type == 'ARMATURE'), None)
    if arm is None:
        sys.exit('render_pad: no armature in ' + o.model)
    # the pad's own meshes: what is rendered (the importer adds a hidden
    # "Icosphere" to draw the bones with - zip 623: it widened the frame)
    meshes = [ob for ob in scene.objects if ob.type == 'MESH' and not ob.hide_render and ob.visible_get()
              and not any(c.name.startswith('glTF_not_exported') for c in ob.users_collection)]
    print('render_pad: meshes %s' % [ob.name for ob in meshes])
    bones = arm.data.bones
    print('render_pad: %s - bones %s; actions %s' % (o.model, [b.name for b in bones],
                                                     sorted(a.name for a in bpy.data.actions)))
    if arm.animation_data is None:
        arm.animation_data_create()
    # the importer may lay the animations out as NLA strips: muted, only
    # the action set below plays
    for track in arm.animation_data.nla_tracks:
        track.mute = True
    playstation = find_action('Circle_Press') is not None

    def head(name, fallback):
        """Bone name's place in the world, at rest (fallback when missing)."""
        if name not in bones:
            return fallback
        return arm.matrix_world @ bones[name].head_local

    # the pad's own axes from its buttons: up = from the bottom face button
    # to the top one, right = from the left one to the right one, the face
    # towards the viewer = right x up
    up = snap((head('Y', Vector((0, 0, 1))) - head('A', Vector((0, 0, 0)))).normalized(), 'up')
    right = (head('B', Vector((1, 0, 0))) - head('X', Vector((0, 0, 0))))
    right = snap((right - up * right.dot(up)).normalized(), 'right')
    right = (right - up * right.dot(up)).normalized()
    normal = right.cross(up).normalized()
    print('render_pad: the pad\'s axes - up %s, right %s, face %s' % (tuple(round(c, 3) for c in up),
          tuple(round(c, 3) for c in right), tuple(round(c, 3) for c in normal)))

    def rest_pose():
        """No action, every bone at rest."""
        arm.animation_data.action = None
        for pb in arm.pose.bones:
            pb.location = (0, 0, 0)
            pb.rotation_quaternion = (1, 0, 0, 0)
            pb.rotation_euler = (0, 0, 0)
            pb.scale = (1, 1, 1)
        bpy.context.view_layer.update()

    rest_pose()

    # the pad's outline at rest, for the camera
    depsgraph = bpy.context.evaluated_depsgraph_get()
    points = []
    for ob in meshes:
        ev = ob.evaluated_get(depsgraph)
        me = ev.to_mesh()
        points += [ev.matrix_world @ v.co for v in me.vertices]
        ev.to_mesh_clear()
    if not points:
        sys.exit('render_pad: no mesh in ' + o.model)
    centre = sum(points, Vector((0, 0, 0))) / len(points)

    # the camera: orthographic, at the face, tilted to look from above the
    # top edge (the shoulders and triggers show)
    tilt = math.radians(o.tilt)
    view = (normal * math.cos(tilt) + up * math.sin(tilt)).normalized()
    z_axis = view
    y_axis = (up - z_axis * up.dot(z_axis)).normalized()
    x_axis = y_axis.cross(z_axis).normalized()
    xs = [(p - centre).dot(x_axis) for p in points]
    ys = [(p - centre).dot(y_axis) for p in points]
    ext_x = (max(xs) - min(xs)) * 1.06
    ext_y = (max(ys) - min(ys)) * 1.06
    mid = centre + x_axis * (max(xs) + min(xs)) / 2 + y_axis * (max(ys) + min(ys)) / 2
    reach = max(ext_x, ext_y)
    cam_data = bpy.data.cameras.new('camera')
    cam_data.type = 'ORTHO'
    cam_data.sensor_fit = 'HORIZONTAL'
    cam_data.ortho_scale = ext_x
    cam_data.clip_end = reach * 20
    cam = bpy.data.objects.new('camera', cam_data)
    scene.collection.objects.link(cam)
    loc = mid + view * reach * 5
    cam.matrix_world = Matrix((
        (x_axis.x, y_axis.x, z_axis.x, loc.x),
        (x_axis.y, y_axis.y, z_axis.y, loc.y),
        (x_axis.z, y_axis.z, z_axis.z, loc.z),
        (0, 0, 0, 1)))
    scene.camera = cam

    # the lights: each from where the face cannot mirror it at the camera
    for name, towards, strength in (('key', normal + up * 0.8 - right * 0.9, SUN_KEY),
                                    ('fill', normal * 0.6 + right, SUN_FILL),
                                    ('rim', -normal * 0.5 + up + right * 0.3, SUN_RIM)):
        light = bpy.data.lights.new(name, 'SUN')
        light.energy = strength
        light.angle = math.radians(8)
        lo = bpy.data.objects.new(name, light)
        scene.collection.objects.link(lo)
        lo.location = mid + towards.normalized() * reach * 2
        lo.rotation_euler = (-towards).to_track_quat('-Z', 'Y').to_euler()

    engines = [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties['engine'].enum_items]
    for engine in ('BLENDER_EEVEE_NEXT', 'BLENDER_EEVEE', 'CYCLES'):
        if engine in engines:
            scene.render.engine = engine
            break
    scene.render.film_transparent = True
    # colours as given (Blender's default AgX bleaches a bright amber white)
    scene.view_settings.view_transform = 'Standard'
    scene.view_settings.look = 'None'
    scene.render.resolution_x = o.width // 2 * 2
    scene.render.resolution_y = max(2, int(o.width * ext_y / ext_x) // 2 * 2)
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = 'PNG'
    scene.render.image_settings.color_mode = 'RGBA'
    if scene.world is None:
        scene.world = bpy.data.worlds.new('world')
    scene.world.use_nodes = True
    wnodes = scene.world.node_tree.nodes
    background = next((n for n in wnodes if n.type == 'BACKGROUND'), None)
    if background is None:
        background = wnodes.new('ShaderNodeBackground')
        out = next((n for n in wnodes if n.type == 'OUTPUT_WORLD'), None) or wnodes.new('ShaderNodeOutputWorld')
        scene.world.node_tree.links.new(background.outputs['Background'], out.inputs['Surface'])
    background.inputs['Color'].default_value = (1.0, 1.0, 1.0, 1.0)
    background.inputs['Strength'].default_value = AMBIENT

    # the lit material in every mesh's slots (its index there)
    lit = lit_material()
    lit_slot = {}
    for ob in meshes:
        ob.data.materials.append(lit)
        lit_slot[ob.name] = len(ob.data.materials) - 1

    def faces_of(bone):
        """{mesh name: [(polygon index, its centre in the world)]} of the
        faces bone carries."""
        found = {}
        for ob in meshes:
            group = ob.vertex_groups.get(bone)
            if group is None:
                continue
            weight = {}
            for v in ob.data.vertices:
                for g in v.groups:
                    if g.group == group.index:
                        weight[v.index] = g.weight
            mine = []
            for poly in ob.data.polygons:
                w = sum(weight.get(i, 0.0) for i in poly.vertices) / max(1, len(poly.vertices))
                if w >= WEIGHT:
                    mine.append((poly.index, ob.matrix_world @ poly.center))
            if mine:
                found[ob.name] = mine
        return found

    def light_faces(found, on):
        """The faces found lit (on) or given their own materials back."""
        for ob in meshes:
            if ob.name not in found:
                continue
            polys = ob.data.polygons
            if on:
                kept[ob.name] = {i: polys[i].material_index for i, _ in found[ob.name]}
                for i, _ in found[ob.name]:
                    polys[i].material_index = lit_slot[ob.name]
            else:
                for i, m in kept.pop(ob.name, {}).items():
                    polys[i].material_index = m
            ob.data.update()

    kept = {}
    if o.blend:
        bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(o.blend))
    os.makedirs(o.out, exist_ok=True)
    fps = scene.render.fps / scene.render.fps_base

    def render(name):
        scene.render.filepath = os.path.join(os.path.abspath(o.out), '%s-%s.png' % (o.prefix, name))
        bpy.ops.render.render(write_still=True)
        print('render_pad: ' + scene.render.filepath)

    def crop():
        """The frame cut to the pad as rendered: idle is rendered once, its
        pixels that are not clear give the pad's outline, and the camera
        and the picture's height are set to it (zip 623 - whatever else
        the file holds, the pictures are the pad with a small margin)."""
        try:
            import numpy as np
        except ImportError:
            print('render_pad: no numpy - the frame is not cut to the pad')
            return
        probe = os.path.join(os.path.abspath(o.out), '%s-frame.png' % o.prefix)
        scene.render.filepath = probe
        bpy.ops.render.render(write_still=True)
        img = bpy.data.images.load(probe)
        w, h = img.size
        px = np.empty(w * h * 4, dtype=np.float32)
        img.pixels.foreach_get(px)
        bpy.data.images.remove(img)
        os.remove(probe)
        alpha = px[3::4].reshape(h, w)
        ys, xs = np.nonzero(alpha > 0.02)
        if len(xs) == 0:
            print('render_pad: the pad is not in the picture - the frame is left as it is')
            return
        # pixels: x from the left, y from the BOTTOM (Blender's order)
        x0, x1 = int(xs.min()), int(xs.max()) + 1
        y0, y1 = int(ys.min()), int(ys.max()) + 1
        size = cam_data.ortho_scale / w
        cut_w = (x1 - x0) * size
        cut_h = (y1 - y0) * size
        shift = x_axis * ((x0 + x1) / 2 - w / 2) * size + y_axis * ((y0 + y1) / 2 - h / 2) * size
        cam.matrix_world.translation = cam.matrix_world.translation + shift
        # the same margin on all four sides (zip 625 - 624's was a share of
        # each side, so less above and below than at the sides)
        margin = cut_w * MARGIN
        cam_data.ortho_scale = cut_w + 2 * margin
        scene.render.resolution_y = max(2, int(round(o.width * (cut_h + 2 * margin) / (cut_w + 2 * margin))) // 2 * 2)
        print('render_pad: the frame cut to the pad - %d x %d of %d x %d pixels; now %d x %d'
              % (x1 - x0, y1 - y0, w, h, scene.render.resolution_x, scene.render.resolution_y))

    def pad_middle():
        """The D-pad's middle in the world (the middle of its outline, seen
        from the face), or None when the model has no D-pad."""
        pts = []
        for ob in meshes:
            group = ob.vertex_groups.get(DPAD_BONE)
            if group is None:
                continue
            for v in ob.data.vertices:
                if any(g.group == group.index and g.weight >= WEIGHT for g in v.groups):
                    pts.append(ob.matrix_world @ v.co)
        if not pts:
            return None, 0.0
        rs = [p.dot(right) for p in pts]
        us = [p.dot(up) for p in pts]
        ns = [p.dot(normal) for p in pts]
        middle = (right * (min(rs) + max(rs)) / 2 + up * (min(us) + max(us)) / 2
                  + normal * (min(ns) + max(ns)) / 2)
        # where the arms begin: the half width of the up / down arms (the
        # points far along up) and of the left / right ones, the smaller
        flat = [((p - middle).dot(right), (p - middle).dot(up)) for p in pts]
        reach = max(max(abs(x), abs(y)) for x, y in flat) or 1.0
        half_v = max((abs(x) for x, y in flat if abs(y) > 0.6 * reach), default=reach)
        half_h = max((abs(y) for x, y in flat if abs(x) > 0.6 * reach), default=reach)
        inner = min(half_v, half_h, ARM_INNER_MAX * reach)
        print('render_pad: the D-pad - reach %.4f, arms %.4f / %.4f wide each side; lit from %.4f (%.0f %% of the reach)'
              % (reach, half_v, half_h, inner, 100 * inner / reach))
        return middle, inner

    def cut_dpad(middle, inner):
        """The D-pad's faces cut along its two diagonals through middle, and
        across each arm inner from middle (the new corners take their
        weights from the edges they cut, so the bone still carries them)."""
        import bmesh
        for ob in meshes:
            group = ob.vertex_groups.get(DPAD_BONE)
            if group is None:
                continue
            inv = ob.matrix_world.inverted()
            to_local_normal = ob.matrix_world.to_3x3().transposed()
            bm = bmesh.new()
            bm.from_mesh(ob.data)
            deform = bm.verts.layers.deform.active
            if deform is None:
                bm.free()
                continue
            before = len(bm.faces)

            def dpad_faces():
                return [f for f in bm.faces
                        if sum(v[deform].get(group.index, 0.0) for v in f.verts) / len(f.verts) >= WEIGHT]

            # (a point on the plane, its normal) in the world: the two
            # diagonals, then the four cuts where the arms begin
            planes = [(middle, normal.cross(diagonal))
                      for diagonal in ((up + right).normalized(), (up - right).normalized())]
            if inner > 0:
                planes += [(middle + d * inner, d) for d in (up, -up, right, -right)]
            for point, towards in planes:
                faces = dpad_faces()
                if not faces:
                    break
                edges = {e for f in faces for e in f.edges}
                verts = {v for f in faces for v in f.verts}
                plane_no = (to_local_normal @ towards).normalized()
                bmesh.ops.bisect_plane(bm, geom=list(verts) + list(edges) + faces,
                                       dist=1e-6, plane_co=inv @ point, plane_no=plane_no)
            bm.to_mesh(ob.data)
            bm.free()
            ob.data.update()
            print('render_pad: the D-pad of %s cut along its diagonals and where its arms begin - %d faces, now %d'
                  % (ob.name, before, len(ob.data.polygons)))

    crop()
    render('idle')
    directions = {'up': up, 'down': -up, 'left': -right, 'right': right}
    dpad_middle, dpad_inner = pad_middle()
    if dpad_middle is not None:
        cut_dpad(dpad_middle, dpad_inner)
    for name, (bone, anim, ps_anim) in BUTTONS.items():
        if playstation and ps_anim:
            anim = ps_anim
        act = find_action(anim)
        if bone not in bones or act is None:
            print('render_pad: %s left out (bone %s %s, animation %s %s)' % (
                name, bone, 'there' if bone in bones else 'missing', anim,
                'there' if act is not None else 'missing'))
            continue
        found = faces_of(bone)
        if name in directions and dpad_middle is not None:
            # the D-pad: only the arm pressed - the pieces in its quarter,
            # beyond where the arms begin (zip 631)
            d = directions[name]
            others = [v for k, v in directions.items() if k != name]

            def mine(c):
                """Face centre c (world) in direction d's quarter, beyond the
                arm's start."""
                v = c - dpad_middle
                v = v - normal * v.dot(normal)
                if v.length < 1e-9 or v.dot(d) <= dpad_inner:
                    return False
                return all(v.dot(d) > v.dot(e) for e in others)

            found = {k: [(i, c) for i, c in v if mine(c)] for k, v in found.items()}
        if not any(found.values()):
            print('render_pad: %s - no faces carried by bone %s: drawn pressed, not lit' % (name, bone))
        # posed at the press: the action at its deepest moment (the D-pad's
        # four at rest - DPAD_BONE's note)
        rest_pose()
        if name not in directions:
            arm.animation_data.action = act
            if hasattr(arm.animation_data, 'action_slot') and getattr(act, 'slots', None):
                arm.animation_data.action_slot = act.slots[0]
            frame = act.frame_range[0] + PRESS_TIME * fps
            scene.frame_set(int(frame), subframe=frame - int(frame))
        light_faces(found, True)
        render(name)
        light_faces(found, False)
    rest_pose()


if __name__ == '__main__':
    main()
