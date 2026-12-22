#!/usr/bin/env python3
"""Draw the art of the small rounded icons (Modules/Minimap/BiomeBar.lua).

    python3 tools/gen_iconring.py

Media/Masks/iconring.tga   one ring per icon size, 12 to 48 screen pixels, side
                           by side: shown one texel per pixel nothing is scaled,
                           so the edge is equally thick on all four sides and
                           the corners stay smooth.
Media/Masks/iconmask.tga   the shape that rounds the icon under the ring.

The places on the sheet follow from walking the sizes in order; ringCoords in
BiomeBar.lua walks them the same way.
"""
import math, os, struct

OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "Media", "Masks")
SHEET, FIRST, LAST = 256, 12, 48
RADIUS = 0.18       # of the side


def distance(x, y, half, r):
    """Signed distance to a rounded square around 0, 0; negative inside."""
    qx, qy = abs(x) - half + r, abs(y) - half + r
    return math.hypot(max(qx, 0), max(qy, 0)) + min(max(qx, qy), 0) - r


def coverage(px, py, side, inner, sub=8):
    """How much of a pixel lies between the outline and `inner` inside it."""
    hit, c = 0, side / 2
    for i in range(sub):
        for j in range(sub):
            d = distance(px + (i + .5) / sub - c, py + (j + .5) / sub - c, c, max(2.5, RADIUS * side))
            hit += -inner <= d <= 0
    return hit / (sub * sub)


def thickness(side):
    return 1.25 if side < 40 else 2


def places():
    x = y = 0
    for n in range(FIRST, LAST + 1):
        if x + n + 2 > SHEET:
            x, y = 0, y + n + 1
        yield n, x + 1, y + 1
        x += n + 2


def write(name, alpha):
    h, w = len(alpha), len(alpha[0])
    body = bytearray()
    for row in alpha:
        for a in row:
            body += bytes((255, 255, 255, round(255 * a)))
    with open(os.path.join(OUT, name), "wb") as f:
        f.write(struct.pack("<BBBHHBHHHHBB", 0, 0, 2, 0, 0, 0, 0, 0, w, h, 32, 0x28) + body)


def main():
    sheet = [[0.0] * SHEET for _ in range(SHEET)]
    for n, x, y in places():
        assert y + n + 1 <= SHEET, n
        for j in range(n):
            for i in range(n):
                sheet[y + j][x + i] = coverage(i, j, n, thickness(n))
    write("iconring.tga", sheet)
    # edge softened over two texels, so it shrinks to the icon without steps
    side = 60
    write("iconmask.tga", [[min(1, max(0, .5 - distance(i + .5 - 32, j + .5 - 32, side / 2, RADIUS * side) / 2))
                            for i in range(64)] for j in range(64)])
    print("iconring.tga, iconmask.tga written")


if __name__ == "__main__":
    main()
