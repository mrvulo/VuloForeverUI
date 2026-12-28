#!/usr/bin/env python3
"""Draw the round biome symbols (Modules/Minimap/Biome.lua).

    python3 tools/gen_biomeicons.py          (needs: pip install pillow)

Media/Masks/biomes32.tga   the ten symbols, 32 texels each
Media/Masks/biomes64.tga   the same at 64 texels, for large text and large screens

Both sheets are four by four cells, filled in the order of ORDER, row by row:
the same order as BiomeData.ORDER, which is how Biome.lua finds a cell. Two
sizes, because the client only blends neighbouring texels: a symbol shrunk to
less than half its size gets ragged edges.

Every shape is drawn here from scratch, on a field of 256 by 256.
"""
import math, os, struct, sys
from PIL import Image, ImageChops, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ORDER = ["forest", "marsh", "wasteland", "snowy", "mountain", "desert", "haunted", "volcanic", "cavern", "city"]
S = 4                    # drawn this many times larger
N = 256 * S
R = 120                  # the badge; the rest of the 128 is air, so cells never bleed

# top and bottom of the badge, the rim, the symbol itself
LOOK = {
    "forest":    ("3f9a3c", "10351a", "8fe07a", "e4ffd6"),
    "marsh":     ("7d8f35", "26300f", "c3d877", "f4fbd0"),
    "wasteland": ("a8743c", "3a2110", "e3b67c", "ffeed6"),
    "snowy":     ("5fb4e6", "174a7c", "d2f1ff", "ffffff"),
    "mountain":  ("7d8798", "272d39", "c6cedb", "ffffff"),
    "desert":    ("f0a640", "9a4a1a", "ffe09a", "fff6d8"),
    "haunted":   ("8450d0", "26103f", "cda6ff", "f6ecff"),
    "volcanic":  ("6e1a12", "1e0708", "ff8a4a", "ffd98a"),
    "cavern":    ("4f8a86", "10282b", "a4d8d2", "e4fffb"),
    "city":      ("d39a1e", "5a3208", "ffe28a", "fff8dc"),
}
rgb = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


class Pen:
    """Shapes on a field of 256 by 256, y down; `cut` takes them away again."""
    def __init__(self):
        self.im = Image.new("L", (N, N), 0)
        self.d = ImageDraw.Draw(self.im)

    def poly(self, *pts, cut=False):
        self.d.polygon([(x * S, y * S) for x, y in pts], fill=0 if cut else 255)

    def dot(self, x, y, rx, ry=None, cut=False):
        ry = ry or rx
        self.d.ellipse([(x - rx) * S, (y - ry) * S, (x + rx) * S, (y + ry) * S], fill=0 if cut else 255)

    def box(self, x0, y0, x1, y1, r=0, cut=False):
        self.d.rounded_rectangle([x0 * S, y0 * S, x1 * S, y1 * S], r * S, fill=0 if cut else 255)

    def line(self, pts, w, w2=None, cut=False):
        """A stroke with round ends, tapering from w to w2."""
        w2, steps = w if w2 is None else w2, 40
        total = len(pts) - 1
        for i in range(total):
            (x0, y0), (x1, y1) = pts[i], pts[i + 1]
            for k in range(steps + 1):
                t = k / steps
                at = (i + t) / total
                self.dot(x0 + (x1 - x0) * t, y0 + (y1 - y0) * t, (w + (w2 - w) * at) / 2, cut=cut)


def curve(p0, p1, p2, n=12):
    return [tuple((1 - t) ** 2 * a + 2 * t * (1 - t) * b + t * t * c for a, b, c in zip(p0, p1, p2))
            for t in (i / n for i in range(n + 1))]


# Each returns (layer, colour or None for the symbol's own) from back to front.
def forest():
    def pine(p, x, top, h, w):
        for i, (a, b, s) in enumerate(((0, .42, .58), (.22, .68, .8), (.46, .94, 1))):
            p.poly((x, top + a * h), (x + s * w, top + b * h), (x - s * w, top + b * h))
        p.box(x - w * .16, top + h * .9, x + w * .16, top + h * 1.13)
    back, front = Pen(), Pen()
    pine(back, 172, 74, 104, 40)
    pine(front, 104, 38, 146, 56)
    return [(back, "7cc968"), (front, None)]


def marsh():
    water, reeds = Pen(), Pen()
    for y, x0, x1 in ((186, 52, 204), (210, 82, 174)):
        pts = [(x, y + 5 * math.sin((x - x0) / 12.5)) for x in range(x0, x1 + 1, 4)]
        water.line(pts, 11)
    for foot, bend, x, y in ((118, 116, 108, 52), (146, 154, 166, 82)):
        reeds.line(curve((foot, 178), (bend, 130), (x, y)), 9)
        reeds.line([(x, y + 12), (x + (foot - x) * .28, y + 56)], 27)
    reeds.line(curve((104, 178), (92, 138), (58, 112)), 15, 3)
    reeds.line(curve((158, 178), (178, 148), (204, 138)), 14, 3)
    return [(water, "8fd0c0"), (reeds, None)]


def wasteland():
    ground, tree = Pen(), Pen()
    ground.dot(128, 262, 150, 66)
    tree.line(curve((132, 206), (122, 160), (130, 118)), 30, 19)
    tree.line(curve((130, 128), (128, 92), (148, 44)), 18, 5)
    tree.line(curve((128, 134), (96, 116), (84, 60)), 16, 5)
    tree.line(curve((94, 98), (70, 92), (54, 96)), 10, 4)
    tree.line(curve((130, 148), (170, 134), (188, 84)), 15, 5)
    tree.line(curve((178, 112), (194, 110), (208, 116)), 10, 4)
    tree.line(curve((138, 80), (120, 62), (118, 42)), 9, 4)
    return [(ground, "6b4020"), (tree, None)]


def snowy():
    p = Pen()
    for k in range(6):
        a = math.radians(60 * k - 90)
        at = lambda r, off=0: (128 + r * math.cos(a + off), 128 + r * math.sin(a + off))
        p.line([(128, 128), at(90)], 17)
        for off in (-.42, .42):
            p.line([at(46), at(80, off)], 14)
    return [(p, None)]


def mountain():
    back, front, snow = Pen(), Pen(), Pen()
    back.poly((176, 76), (244, 196), (108, 196))
    front.poly((104, 46), (192, 196), (16, 196))
    snow.poly((104, 46), (139, 106), (122, 122), (108, 104), (92, 126), (76, 106), (69, 106))
    return [(back, "8d97a9"), (front, "c3cbd8"), (snow, None)]


def desert():
    sun, far, near, plant = Pen(), Pen(), Pen(), Pen()
    sun.dot(178, 84, 29)
    far.dot(186, 262, 130, 88)
    near.dot(70, 280, 150, 88)
    plant.line([(102, 196), (102, 70)], 31)
    plant.line([(102, 152), (56, 152), (56, 108)], 20)
    plant.line([(102, 134), (148, 134), (148, 98)], 20)
    return [(sun, "fff2b0"), (far, "d9822c"), (near, "b9601f"), (plant, "2f6b3a")]


def haunted():
    p = Pen()
    p.dot(128, 112, 62)
    p.box(66, 112, 190, 190)
    for x in (86.7, 128, 169.3):
        p.dot(x, 190, 20.7)
    for x in (107.3, 148.7):
        p.poly((x - 15, 214), (x, 180), (x + 15, 214), cut=True)
    for x in (106, 150):
        p.dot(x, 112, 13, 19, cut=True)
    p.dot(128, 154, 11, 14, cut=True)
    return [(p, None)]


def volcanic():
    smoke, hill, lava = Pen(), Pen(), Pen()
    for x, y, r in ((126, 58, 23), (156, 44, 20), (100, 40, 17)):
        smoke.dot(x, y, r)
    hill.poly((96, 92), (160, 92), (226, 208), (30, 208))
    lava.poly((96, 92), (160, 92), (178, 124), (166, 150), (152, 126), (142, 196), (124, 134), (106, 170), (80, 120))
    lava.line([(128, 92), (128, 64)], 20, 9)
    return [(smoke, "c4614a"), (hill, "a5472f"), (lava, "ffc24a")]


def cavern():
    rock, hole, floor = Pen(), Pen(), Pen()
    rock.poly((22, 204), (40, 138), (70, 104), (92, 62), (134, 44), (176, 68), (194, 110), (220, 146), (236, 204))
    hole.dot(128, 150, 54, 60)
    hole.box(74, 150, 182, 204)
    for x, w, h in ((101, 13, 50), (130, 16, 74), (157, 12, 44)):
        hole.poly((x - w, 82), (x + w, 82), (x, 88 + h), cut=True)
    floor.poly((92, 204), (106, 168), (120, 204))
    floor.poly((136, 204), (153, 156), (170, 204))
    return [(rock, None), (hole, "0d2224"), (floor, "a9dcd6")]


def city():
    back, front = Pen(), Pen()
    for x in (68, 188):
        back.box(x - 25, 102, x + 25, 200)
        for k in (-1, 0, 1):
            back.box(x + k * 19 - 6.5, 86, x + k * 19 + 6.5, 106)
    front.box(92, 82, 164, 204)
    for k in (-1, 0, 1):
        front.box(128 + k * 28 - 9.5, 62, 128 + k * 28 + 9.5, 86)
    front.box(112, 156, 144, 206, 0, cut=True)
    front.dot(128, 157, 16, cut=True)
    front.box(121, 104, 135, 132, 6, cut=True)
    front.line([(128, 66), (128, 32)], 6)
    front.poly((130, 30), (164, 41), (130, 53))
    return [(back, "f2cc6a"), (front, None)]


def badge(key):
    top, bottom, rim, ink = (rgb(c) for c in LOOK[key])
    disc = Pen(); disc.dot(128, 128, R)
    inner = Pen(); inner.dot(128, 128, R - 13)
    edge = Pen(); edge.dot(128, 128, R - 5)
    # light from above, darker towards the ground
    ramp = Image.linear_gradient("L").resize((N, N))
    ground = Image.composite(Image.new("RGB", (N, N), bottom), Image.new("RGB", (N, N), top), ramp)
    glow = Image.radial_gradient("L").resize((N, N)).point(lambda v: max(0, 105 - v))
    glow = ImageChops.offset(glow, 0, -34 * S)
    ground = Image.composite(Image.new("RGB", (N, N), rim), ground, glow)
    for pen, colour in globals()[key]():
        shape = ImageChops.multiply(pen.im, inner.im)
        shadow = ImageChops.offset(shape, 0, 5 * S).filter(ImageFilter.GaussianBlur(5 * S)).point(lambda v: v * 6 // 10)
        ground.paste((8, 6, 10), (0, 0), shadow)
        ground.paste(rgb(colour) if colour else ink, (0, 0), shape)
    # the ring: a dark outline outside, the biome's own light inside
    out = Image.new("RGB", (N, N), (10, 9, 12))
    ring = Image.composite(Image.new("RGB", (N, N), tuple(c * 6 // 10 for c in rim)), Image.new("RGB", (N, N), rim), ramp)
    out.paste(ring, (0, 0), edge.im)
    out.paste(ground, (0, 0), inner.im)
    return out, disc.im


def small(art, side):
    """Shrink colour and coverage apart, so no dark fringe creeps in."""
    out, alpha = art
    done = out.resize((side, side), Image.LANCZOS).convert("RGB")
    if side <= 32:
        done = done.filter(ImageFilter.UnsharpMask(.8, 60, 0))
    return Image.merge("RGBA", (*done.split(), alpha.resize((side, side), Image.BOX)))


def write(path, im):
    w, h = im.size
    r, g, b, a = im.split()
    with open(path, "wb") as f:
        f.write(struct.pack("<BBBHHBHHHHBB", 0, 0, 2, 0, 0, 0, 0, 0, w, h, 32, 0x28)
                + Image.merge("RGBA", (b, g, r, a)).tobytes())


def main(out):
    art = [badge(key) for key in ORDER]
    for cell in (32, 64):
        sheet = Image.new("RGBA", (cell * 4, cell * 4))
        for i, a in enumerate(art):
            sheet.paste(small(a, cell), (i % 4 * cell, i // 4 * cell))
        write(os.path.join(out, f"biomes{cell}.tga"), sheet)
    print("biomes32.tga, biomes64.tga written")
    return art


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "Media", "Masks"))
