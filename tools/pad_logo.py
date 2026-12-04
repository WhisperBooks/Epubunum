"""Puts another picture on the game pads' centre button (the "logo").

The pad models (art/pads/*.glb) carry one embedded picture named "Logo"
(the PS5's "Logo.png") that the centre (Guide / PS) button shows - today
the models' maker's own, 512 x 512 PNG, the same file in all three. This
swaps it for ours in every model given, WITHOUT Blender: the GLB's JSON
and binary chunk are rewritten with the new picture's bytes; nothing else
in the file changes (meshes, armature, animations as they were).

    python3 tools/pad_logo.py --png art/pads/logo.png art/pads/xbox.glb art/pads/ps5.glb art/pads/steamcontroller.glb

The picture: a PNG, square (512 x 512 as the old one - the button shows it
through the same UVs, so a round logo centred and filling the square looks
as the old one did). Then render the pads again (notes/pad-renders.md).
--check only says which picture each model has and writes nothing.
"""

import argparse
import json
import struct
import sys

GLB_MAGIC = 0x46546C67
CHUNK_JSON = 0x4E4F534A
CHUNK_BIN = 0x004E4942
LOGO_NAMES = ('Logo', 'Logo.png')
PNG_SIGNATURE = b'\x89PNG\r\n\x1a\n'


def read_glb(path):
    """(the JSON as a dict, the binary chunk's bytes) of the GLB at path."""
    with open(path, 'rb') as f:
        data = f.read()
    if len(data) < 20:
        sys.exit('pad_logo: %s is too short for a GLB' % path)
    magic, version, length = struct.unpack('<III', data[:12])
    if magic != GLB_MAGIC or version != 2 or length > len(data):
        sys.exit('pad_logo: %s is not a GLB (version 2)' % path)
    pos = 12
    js = None
    binary = b''
    while length - pos >= 8:
        size, kind = struct.unpack('<II', data[pos:pos + 8])
        pos += 8
        if size > length - pos:
            sys.exit('pad_logo: %s - a chunk runs past the end' % path)
        chunk = data[pos:pos + size]
        pos += size
        if kind == CHUNK_JSON and js is None:
            js = json.loads(chunk.decode('utf-8'))
        elif kind == CHUNK_BIN and not binary:
            binary = chunk
    if js is None:
        sys.exit('pad_logo: %s has no JSON chunk' % path)
    return js, binary


def pad4(b, fill):
    """b padded to a multiple of 4 bytes with fill."""
    return b + fill * ((4 - len(b) % 4) % 4)


def write_glb(path, js, binary):
    """The GLB at path written from js and binary."""
    text = pad4(json.dumps(js, separators=(',', ':')).encode('utf-8'), b' ')
    binary = pad4(binary, b'\0')
    total = 12 + 8 + len(text) + 8 + len(binary)
    with open(path, 'wb') as f:
        f.write(struct.pack('<III', GLB_MAGIC, 2, total))
        f.write(struct.pack('<II', len(text), CHUNK_JSON))
        f.write(text)
        f.write(struct.pack('<II', len(binary), CHUNK_BIN))
        f.write(binary)


def png_size(png):
    """(width, height) of a PNG's bytes."""
    if png[:8] != PNG_SIGNATURE or len(png) < 24:
        return None
    return struct.unpack('>II', png[16:24])


def logo_index(js):
    """The index of the logo among js's images, or None."""
    for i, im in enumerate(js.get('images', [])):
        if im.get('name') in LOGO_NAMES and 'bufferView' in im:
            return i
    return None


def swap(path, png, check):
    js, binary = read_glb(path)
    i = logo_index(js)
    if i is None:
        print('pad_logo: %s - no picture named %s: left as it is' % (path, ' / '.join(LOGO_NAMES)))
        return
    views = js['bufferViews']
    target = js['images'][i]['bufferView']
    old = views[target]
    start = old.get('byteOffset', 0)
    if old['byteLength'] > len(binary) - start:
        sys.exit('pad_logo: %s - the logo runs past the binary chunk' % path)
    print('pad_logo: %s - the logo is %s, %d bytes' % (
        path, '%d x %d' % png_size(binary[start:start + old['byteLength']])
        if png_size(binary[start:start + old['byteLength']]) else 'not a PNG', old['byteLength']))
    if check:
        return
    # every view of buffer 0 again, in the order of their places, the logo's
    # bytes swapped; each view starts on 4 bytes (glTF's rule)
    order = sorted((k for k, v in enumerate(views) if v.get('buffer', 0) == 0),
                   key=lambda k: views[k].get('byteOffset', 0))
    out = bytearray()
    for k in order:
        v = views[k]
        s = v.get('byteOffset', 0)
        if v['byteLength'] > len(binary) - s:
            sys.exit('pad_logo: %s - view %d runs past the binary chunk' % (path, k))
        part = png if k == target else binary[s:s + v['byteLength']]
        while len(out) % 4:
            out.append(0)
        v['byteOffset'] = len(out)
        v['byteLength'] = len(part)
        out += part
    js['buffers'][0]['byteLength'] = len(out)
    js['images'][i]['mimeType'] = 'image/png'
    write_glb(path, js, bytes(out))
    print('pad_logo: %s - the logo swapped (%d bytes)' % (path, len(png)))


def main():
    p = argparse.ArgumentParser(description='Puts another picture on the pads\' centre button.')
    p.add_argument('--png', help='the new picture (a square PNG, 512 x 512 as the old)')
    p.add_argument('--check', action='store_true', help='only say what each model has')
    p.add_argument('models', nargs='+')
    o = p.parse_args()
    png = b''
    if not o.check:
        if not o.png:
            sys.exit('pad_logo: --png is needed (or --check)')
        with open(o.png, 'rb') as f:
            png = f.read()
        size = png_size(png)
        if size is None:
            sys.exit('pad_logo: %s is not a PNG' % o.png)
        if size[0] != size[1]:
            sys.exit('pad_logo: %s is %d x %d - the button needs a square picture' % (o.png, size[0], size[1]))
        if size != (512, 512):
            print('pad_logo: %s is %d x %d (the old one 512 x 512) - fine, only its detail differs' % (
                o.png, size[0], size[1]))
    for m in o.models:
        swap(m, png, o.check)


if __name__ == '__main__':
    main()
