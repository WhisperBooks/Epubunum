"""The iPhone / iPad icons of EpubReader, in the Apple TV's design.

The owner (2026-11-29 19:54, before the first iOS upload to App Store
Connect beside the Apple TV app): "It needs icons from TVOS". The design
is ReaderTVOS's tools/make_tvos_icons.py (itself EpubReader's icon from
tools/make_icons.py): a navy ground a little lighter at the top, an open
book in cream with lines of text, one word highlighted amber, and an
amber badge with a play sign cut out by a navy ring. On the Apple TV it
is three parallax layers; here the layers are one square picture, the art
in the middle 80 % (iOS rounds the corners itself - the picture is a full
square, and opaque: App Store Connect refuses a 1024 icon with alpha).

Run from the repository root (Pillow):
  python3 tools/make_ios_icons.py
It writes demos/EpubReader/ios/<class>.png for every icon class
EpubReader.dproj names (the App Store's 1024, the iPhone's 120 / 180, the
iPad's 152 / 167, Spotlight 80 / 120, Settings 58 / 87, Notification
40 / 60) - a file each, named as the class (the deployment keeps one class
a file).

Drawn 4x larger and scaled down.

  python3 tools/make_ios_icons.py --pad-logo
writes instead art/pads/logo.png (zip 627): the same art for the game
pads' round centre button (tools/pad_logo.py puts it in the models) -
512 x 512, the navy ground to the edges, the book and badge centred and
shrunk to fit inside PAD_LOGO_RADIUS of the middle (the PS5's button
shows the least of the picture: u 0.115 - 0.914, v 0.081 - 0.916).
"""
import os
import sys
from PIL import Image, ImageDraw

NAVY = (28, 52, 84, 255)
NAVY_TOP = (40, 70, 110, 255)
DARK = (12, 42, 87, 255)
CREAM = (251, 247, 239, 255)
CREAM2 = (236, 230, 218, 255)
GREY = (151, 151, 151, 255)
AMBER = (255, 190, 40, 255)

SS = 4  # supersampling
# the art: a square this share of the icon's side, centred (the Apple TV's)
ART = 0.80
OUT = os.path.join('demos', 'EpubReader', 'ios')
# the dproj's icon classes and their sizes
CLASSES = [('iOS_AppStore1024', 1024), ('iPhone_AppIcon120', 120), ('iPhone_AppIcon180', 180),
           ('iPhone_Spotlight80', 80), ('iPhone_Spotlight120', 120), ('iPhone_Setting58', 58),
           ('iPhone_Setting87', 87), ('iPhone_Notification40', 40), ('iPhone_Notification60', 60),
           ('iPad_AppIcon152', 152), ('iPad_AppIcon167', 167), ('iPad_SpotLight80', 80),
           ('iPad_Setting58', 58), ('iPad_Notification40', 40)]


class Pen:
    """Draws in fractions of a square placed on a larger picture."""

    def __init__(self, im, left, top, side):
        self.d = ImageDraw.Draw(im)
        self.left = left
        self.top = top
        self.side = side

    def x(self, v):
        return round(self.left + v * self.side)

    def y(self, v):
        return round(self.top + v * self.side)

    def f(self, v):
        return round(v * self.side)

    def box(self, x0, y0, x1, y1):
        return [self.x(x0), self.y(y0), self.x(x1), self.y(y1)]

    def pts(self, pts):
        return [(self.x(a), self.y(b)) for a, b in pts]


def book(p):
    """The open book (the Apple TV's): the left page's lines, the right
    page's with one word amber."""
    top, bottom = 0.16, 0.70
    p.d.polygon(p.pts([(0.12, top), (0.48, top + 0.03), (0.48, bottom + 0.03), (0.12, bottom)]), fill=CREAM)
    p.d.polygon(p.pts([(0.52, top + 0.03), (0.88, top), (0.88, bottom), (0.52, bottom + 0.03)]), fill=CREAM)
    p.d.polygon(p.pts([(0.48, top + 0.03), (0.52, top + 0.03), (0.52, bottom + 0.03), (0.48, bottom + 0.03)]),
                fill=CREAM2)
    for i in range(4):
        y = top + 0.08 + i * 0.10
        p.d.rectangle(p.box(0.18, y, 0.42, y + 0.035), fill=GREY)
    x0, x1 = 0.58, 0.82
    for i in range(3):
        y = top + 0.03 + 0.06 + i * 0.10
        if i == 1:
            p.d.rectangle(p.box(x0, y, x0 + 0.06, y + 0.035), fill=GREY)
            p.d.rounded_rectangle(p.box(x0 + 0.08, y - 0.01, x1, y + 0.045), radius=p.f(0.015), fill=AMBER)
        else:
            p.d.rectangle(p.box(x0, y, x1, y + 0.035), fill=GREY)


def badge(p):
    """The amber disc, its navy ring and the play sign (the Apple TV's)."""
    cx, cy, r, ring = 0.72, 0.70, 0.20, 0.03
    p.d.ellipse(p.box(cx - r - ring, cy - r - ring, cx + r + ring, cy + r + ring), fill=NAVY)
    p.d.ellipse(p.box(cx - r, cy - r, cx + r, cy + r), fill=AMBER)
    t = r * 0.55
    p.d.polygon(p.pts([(cx - t * 0.55, cy - t), (cx - t * 0.55, cy + t), (cx + t * 0.95, cy)]), fill=DARK)


def ground(w, h):
    """The navy ground, a little lighter at the top."""
    im = Image.new('RGBA', (w, h), NAVY)
    d = ImageDraw.Draw(im)
    for row in range(h):
        k = row / max(h - 1, 1)
        c = tuple(round(NAVY_TOP[i] + (NAVY[i] - NAVY_TOP[i]) * k) for i in range(3)) + (255,)
        d.line([(0, row), (w, row)], fill=c)
    return im


def icon(size):
    """The square icon, size x size, opaque."""
    S = size * SS
    im = ground(S, S)
    side = S * ART
    p = Pen(im, (S - side) / 2, (S - side) / 2, side)
    book(p)
    badge(p)
    return im.resize((size, size), Image.LANCZOS).convert('RGB')


# the pads' logo: its size, and how far from the middle the art may reach
# (a share of the side; the round button shows a circle of about 0.4)
PAD_LOGO = os.path.join('art', 'pads', 'logo.png')
PAD_LOGO_SIZE = 512
PAD_LOGO_RADIUS = 0.36


def art_only(size):
    """The book and badge alone on a clear square of size, drawn as the
    icon's art fills it."""
    im = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    p = Pen(im, 0, 0, size)
    book(p)
    badge(p)
    return im


def pad_logo():
    """The pads' centre-button picture: the art, centred by its outline and
    shrunk so no part of it is further than PAD_LOGO_RADIUS from the
    middle, on the navy ground."""
    S = PAD_LOGO_SIZE * SS
    art = art_only(S)
    box = art.getbbox()
    cx, cy = (box[0] + box[2]) / 2, (box[1] + box[3]) / 2
    alpha = art.getchannel('A').load()
    far = 0.0
    step = 4
    for y in range(box[1], box[3], step):
        for x in range(box[0], box[2], step):
            if alpha[x, y]:
                far = max(far, ((x - cx) ** 2 + (y - cy) ** 2) ** 0.5)
    far += step
    scale = PAD_LOGO_RADIUS * S / far
    small = art.resize((round(S * scale), round(S * scale)), Image.LANCZOS)
    im = ground(S, S)
    im.alpha_composite(small, (round(S / 2 - cx * scale), round(S / 2 - cy * scale)))
    im = im.resize((PAD_LOGO_SIZE, PAD_LOGO_SIZE), Image.LANCZOS).convert('RGB')
    os.makedirs(os.path.dirname(PAD_LOGO), exist_ok=True)
    im.save(PAD_LOGO)
    print('wrote', PAD_LOGO, PAD_LOGO_SIZE, '(the art scaled %.2f, centred)' % scale)


def main():
    if '--pad-logo' in sys.argv[1:]:
        pad_logo()
        return
    os.makedirs(OUT, exist_ok=True)
    for cls, size in CLASSES:
        name = os.path.join(OUT, cls + '.png')
        icon(size).save(name)
        print('wrote', name, size)


if __name__ == '__main__':
    main()
