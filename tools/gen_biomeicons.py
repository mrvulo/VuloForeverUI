#!/usr/bin/env python3
"""Draw the round biome symbols (Modules/Minimap/Biome.lua).

    python3 tools/gen_biomeicons.py          (needs: pip install pillow)

Media/Masks/biomes32.tga   the ten symbols, 32 texels each
Media/Masks/biomes64.tga   the same at 64 texels, for large text and large screens

Each symbol is a little painted landscape in a golden ring. Both sheets are
four by four cells, filled in the order of ORDER, row by row: the same order as
BiomeData.ORDER, which is how Biome.lua finds a cell. Two sizes, because the
client only blends neighbouring texels: a symbol shrunk to less than half its
size gets ragged edges.

Every shape is drawn here from scratch, on a field of 256 by 256. What lies
outside of the ring (98 around the middle) is cut off.
"""
import math, os, struct, sys
from PIL import Image, ImageChops, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ORDER = ["forest", "marsh", "wasteland", "snowy", "mountain", "desert", "haunted", "volcanic", "cavern", "city"]
S = 4                    # drawn this many times larger
N = 256 * S
OUTER = 122              # the rest of the 128 is air, so cells never bleed
VIEW = {32: 104, 64: 100}    # the landscape: a thinner ring where every texel counts

rgb = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


class Pen:
    """Shapes on a field of 256 by 256, y down; `cut` takes them away again."""
    def __init__(self):
        self.im = Image.new("L", (N, N), 0)
        self.d = ImageDraw.Draw(self.im)

    def poly(self, *pts, cut=False):
        self.d.polygon([(x * S, y * S) for x, y in pts], fill=0 if cut else 255)
        return self

    def dot(self, x, y, rx, ry=None, cut=False):
        ry = ry or rx
        self.d.ellipse([(x - rx) * S, (y - ry) * S, (x + rx) * S, (y + ry) * S], fill=0 if cut else 255)
        return self

    def box(self, x0, y0, x1, y1, r=0):
        self.d.rounded_rectangle([x0 * S, y0 * S, x1 * S, y1 * S], r * S, fill=255)
        return self

    def line(self, pts, w, w2=None):
        """A stroke with round ends, tapering from w to w2."""
        w2, steps, total = w if w2 is None else w2, 40, len(pts) - 1
        for i in range(total):
            (x0, y0), (x1, y1) = pts[i], pts[i + 1]
            for k in range(steps + 1):
                t = k / steps
                self.dot(x0 + (x1 - x0) * t, y0 + (y1 - y0) * t, (w + (w2 - w) * (i + t) / total) / 2)
        return self

    def pine(self, x, top, h, w):
        for a, b, s in ((0, .42, .6), (.2, .68, .82), (.44, .94, 1)):
            self.poly((x, top + a * h), (x + s * w, top + b * h), (x - s * w, top + b * h))
        return self.box(x - w * .17, top + h * .9, x + w * .17, top + h * 1.13)


def curve(p0, p1, p2, n=12):
    return [tuple((1 - t) ** 2 * a + 2 * t * (1 - t) * b + t * t * c for a, b, c in zip(p0, p1, p2))
            for t in (i / n for i in range(n + 1))]


# Each returns the sky (top, bottom) and the layers from back to front, a layer
# being (pen, colour at its top, colour at its bottom).
def forest():
    return ("8fd8e8", "e9f7c0"), [
        (Pen().dot(172, 74, 26), "fffde0", "fff0a0"),
        (Pen().dot(60, 214, 130, 90).dot(210, 220, 110, 76), "7fbf78", "4f9a55"),
        (Pen().pine(64, 84, 96, 38).pine(194, 88, 92, 38), "3f8f48", "1f5e33"),
        (Pen().dot(128, 268, 180, 76), "5fae3e", "2a6a28"),
        (Pen().pine(128, 38, 152, 62), "49a83c", "125024")]


def marsh():
    glints, stems, heads = Pen(), Pen(), Pen()
    for y, a, b in ((180, 34, 84), (198, 146, 216), (216, 78, 150)):
        glints.line([(a, y), (b, y)], 8)
    for foot, x, y in ((106, 90, 42), (152, 172, 74)):
        stems.line(curve((foot, 210), ((foot + x) / 2 + 4, 130), (x, y)), 14)
        heads.line([(x, y + 16), (x + (foot - x) * .3, y + 64)], 40)
    stems.line(curve((96, 210), (80, 150), (34, 116)), 24, 5)
    stems.line(curve((162, 210), (188, 162), (226, 140)), 24, 5)
    return ("eef3b8", "b9cf7c"), [
        (Pen().dot(70, 158, 90, 30).dot(200, 154, 80, 28), "8fae5c", "6d8a4e"),
        (Pen().box(0, 160, 256, 256), "55a898", "1c4a42"),
        (glints, "c4f0dc", "8fcdb8"), (stems, "4f7f20", "1f3a0c"), (heads, "8a4a1c", "3f200a")]


def wasteland():
    cracks, tree = Pen(), Pen()
    for pts in (((40, 200), (80, 212), (98, 238)), ((214, 194), (182, 210), (160, 236)), ((80, 212), (60, 232))):
        cracks.line(pts, 7)
    tree.line(curve((132, 212), (118, 160), (130, 112)), 42, 27)
    tree.line(curve((130, 128), (128, 90), (154, 36)), 26, 8)
    tree.line(curve((128, 140), (90, 118), (78, 54)), 24, 8)
    tree.line(curve((90, 100), (66, 96), (44, 100)), 15, 7)
    tree.line(curve((130, 154), (180, 140), (198, 82)), 22, 8)
    return ("f2b45e", "f7dba0"), [
        (Pen().dot(178, 92, 30), "fff4cc", "ffdf98"),
        (Pen().poly((0, 176), (40, 140), (86, 142), (100, 176)).poly((150, 180), (176, 150), (256, 146), (256, 180)),
         "c98a4e", "a86a38"),
        (Pen().box(0, 172, 256, 256), "c08848", "7a4a22"), (cracks, "5f3616", "4a2810"), (tree, "6b4426", "2c180c")]


def snowy():
    snow, flakes = Pen(), Pen()
    snow.poly((116, 36), (142, 78), (116, 70), (90, 78)).poly((74, 124), (116, 90), (158, 124), (116, 112))
    snow.poly((58, 172), (116, 132), (174, 172), (116, 156))
    for x, y, r in ((52, 70, 9), (180, 50, 9), (208, 108, 8), (166, 98, 7), (62, 118, 7)):
        flakes.dot(x, y, r)
    return ("2f74bc", "a5dcf8"), [
        (Pen().poly((190, 74), (270, 190), (110, 190)).poly((50, 96), (120, 190), (-20, 190)), "9fcbe8", "6fa6d0"),
        (Pen().dot(60, 252, 150, 84).dot(214, 262, 120, 84), "ffffff", "a9d4ef"),
        (Pen().pine(116, 36, 160, 70), "3f8f9a", "164a62"), (snow, "ffffff", "dff3ff"), (flakes, "ffffff", "ffffff")]


def mountain():
    return ("5fa4dc", "d5ecf8"), [
        (Pen().dot(196, 62, 26, 13).dot(214, 54, 20, 14), "ffffff", "e3f1fa"),
        (Pen().poly((182, 70), (262, 206), (104, 206)), "8fa0ba", "5f6f8a"),
        (Pen().poly((102, 34), (202, 206), (2, 206)), "c4cede", "8290a8"),
        (Pen().poly((102, 34), (202, 206), (118, 206), (96, 150), (112, 110)), "7f8ca4", "4f5b72"),
        (Pen().poly((102, 34), (143, 105), (124, 124), (108, 104), (90, 130), (74, 108), (59, 108)), "ffffff", "e6f3ff"),
        (Pen().dot(128, 278, 190, 84), "6a9a52", "2f5a30")]


def desert():
    cactus = Pen().line([(104, 204), (104, 60)], 40)
    cactus.line([(104, 158), (50, 158), (50, 106)], 25).line([(104, 138), (158, 138), (158, 100)], 25)
    return ("f79a3c", "ffe3a0"), [
        (Pen().dot(184, 80, 32), "fffce8", "ffeb9c"),
        (Pen().poly((150, 190), (196, 126), (244, 190)), "d98a3c", "b9682a"),
        (Pen().dot(196, 266, 130, 84), "f5b65a", "c97a2c"), (Pen().dot(66, 282, 150, 84), "e59a42", "a3561e"),
        (cactus, "4f9a48", "1a4a2a")]


def haunted():
    ghost, face, tree = Pen(), Pen(), Pen()
    ghost.dot(122, 116, 54).box(68, 116, 176, 184)
    for x in (86, 122, 158):
        ghost.dot(x, 184, 18)
    for x in (104, 140):
        ghost.poly((x - 13, 206), (x, 174), (x + 13, 206), cut=True)
    for x in (102, 142):
        face.dot(x, 116, 13, 18)
    face.dot(122, 154, 10, 13)
    tree.line(curve((212, 214), (204, 160), (216, 96)), 22, 7)
    tree.line(curve((210, 160), (196, 144), (188, 122)), 12, 5).line([(212, 138), (238, 112)], 10, 5)
    return ("2c1458", "8a55c4"), [
        (Pen().dot(178, 74, 34), "fffbe6", "e8d8b8"), (tree, "24103f", "12081f"),
        (Pen().dot(128, 276, 190, 84), "4a2a78", "1c0c36"), (ghost, "ffffff", "b99af0"), (face, "2a1048", "1c0a34")]


def volcanic():
    smoke = Pen().dot(128, 54, 24).dot(164, 40, 24).dot(94, 38, 20)
    lava = Pen().poly((94, 90), (162, 90), (180, 124), (168, 150), (152, 124), (141, 200), (122, 132), (102, 172), (78, 120))
    lava.line([(128, 92), (128, 58)], 24, 11)
    return ("4a1016", "ff8a34"), [
        (smoke, "9a5a54", "6a3434"), (Pen().poly((94, 90), (162, 90), (236, 216), (20, 216)), "5a2c2a", "1e0a0c"),
        (lava, "fff8c0", "ff9a2c"), (Pen().dot(128, 252, 170, 46), "ffd05a", "e8581c")]


def cavern():
    """Out of the dark mouth of a cave: teeth above, bright crystals below."""
    rock = Pen().dot(128, 128, 200).dot(128, 150, 88, 100, cut=True)
    for x, w, y in ((76, 20, 112), (110, 21, 92), (150, 24, 124), (186, 18, 98)):
        rock.poly((x - w, 30), (x + w, 30), (x, y))
    side = Pen().poly((136, 222), (146, 176), (176, 142), (192, 184), (180, 222))
    side.poly((54, 222), (52, 186), (72, 154), (94, 190), (94, 222))
    return ("0a2a34", "1c7c84"), [
        (Pen().dot(122, 176, 74, 62), "2fb4b4", "2fb4b4"), (rock, "6f8a88", "2c4446"),
        (Pen().dot(128, 268, 160, 66), "4a6a68", "1a2e30"), (side, "8ff4ee", "1f98a4"),
        (Pen().poly((94, 224), (84, 156), (114, 98), (142, 154), (134, 224)), "ffffff", "4fdcd8"),
        (Pen().poly((114, 98), (142, 154), (134, 224), (116, 224), (118, 158)), "b4fbf4", "28a8b0")]


def city():
    sides, keep, windows, door = Pen(), Pen(), Pen(), Pen()
    for x in (58, 198):
        sides.box(x - 30, 104, x + 30, 208)
        windows.box(x - 9, 132, x + 9, 162, 7)
        for k in (-1, 0, 1):
            sides.box(x + k * 22 - 8, 84, x + k * 22 + 8, 108)
    keep.box(86, 80, 170, 210)
    for k in (-1, 0, 1):
        keep.box(128 + k * 32 - 11, 56, 128 + k * 32 + 11, 84)
    door.dot(128, 160, 21).box(107, 160, 149, 210).box(119, 98, 137, 126, 8)
    return ("4a86cc", "ffd890"), [
        (sides, "b09a7c", "6a5642"), (windows, "ffe88a", "ffb83a"), (keep, "fff6de", "b89c70"),
        (Pen().line([(128, 62), (128, 34)], 8).poly((130, 30), (170, 43), (130, 56)), "e0483a", "b02a24"),
        (door, "6a3a18", "3a1c08"), (Pen().dot(128, 282, 190, 84), "7faa4a", "3a6428")]


def disc(r):
    return Pen().dot(128, 128, r).im


def grad(top, bottom, y0=0, y1=256):
    """Two colours, blended between the heights y0 and y1."""
    y0, y1 = max(0, int(y0 * S)), min(N, int(y1 * S))
    m = Image.new("L", (N, N), 0)
    m.paste(Image.linear_gradient("L").resize((N, max(1, y1 - y0))), (0, y0))
    m.paste(255, (0, y1, N, N))
    return Image.composite(Image.new("RGB", (N, N), rgb(bottom)), Image.new("RGB", (N, N), rgb(top)), m)


def blur(im, r, strength=1):
    return im.filter(ImageFilter.GaussianBlur(r * S)).point(lambda v: int(v * strength))


def landscape(key):
    sky, layers = globals()[key]()
    ground = grad(*sky)
    for pen, top, bottom in layers:
        ground.paste((8, 6, 10), (0, 0), blur(ImageChops.offset(pen.im, 0, 4 * S), 4, .45))
        _, y0, _, y1 = pen.im.getbbox()
        ground.paste(grad(top, bottom, y0 / S, y1 / S), (0, 0), pen.im)
    return ground


def symbol(ground, side):
    """The landscape in its ring, `side` texels large."""
    view, out = VIEW[side], Image.new("RGB", (N, N), (14, 9, 5))
    ground = ground.copy()
    ground.paste((10, 6, 8), (0, 0), blur(ImageChops.subtract(disc(view + 8), blur(disc(view - 5), 6)), 0, .5))
    out.paste(grad("fff0b0", "8a5618"), (0, 0), disc(OUTER - 4))
    out.paste(grad("e8b650", "b0781f"), (0, 0), disc(OUTER - 7))
    out.paste(grad("6a3f10", "f0c868"), (0, 0), disc(view + 6))
    out.paste((20, 12, 8), (0, 0), disc(view + 3))
    out.paste(ground, (0, 0), disc(view))
    # colour and coverage are shrunk apart, so no dark fringe creeps in
    out = out.resize((side, side), Image.LANCZOS)
    if side <= 32:
        out = out.filter(ImageFilter.UnsharpMask(.8, 70, 0))
    return Image.merge("RGBA", (*out.split(), disc(OUTER).resize((side, side), Image.BOX)))


def write(path, im):
    w, h = im.size
    r, g, b, a = im.split()
    with open(path, "wb") as f:
        f.write(struct.pack("<BBBHHBHHHHBB", 0, 0, 2, 0, 0, 0, 0, 0, w, h, 32, 0x28)
                + Image.merge("RGBA", (b, g, r, a)).tobytes())


def main(out):
    grounds = [landscape(key) for key in ORDER]
    for cell in (32, 64):
        sheet = Image.new("RGBA", (cell * 4, cell * 4))
        for i, ground in enumerate(grounds):
            sheet.paste(symbol(ground, cell), (i % 4 * cell, i // 4 * cell))
        write(os.path.join(out, f"biomes{cell}.tga"), sheet)
    print("biomes32.tga, biomes64.tga written")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "Media", "Masks"))
