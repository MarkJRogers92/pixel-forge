"""Side-by-side review sheet: each sprite at 1x, 2x and 4x on the dark mall floor.

usage: compare.py OUT.png SPRITE.png [SPRITE.png ...]

Columns are the sprites in the order given; rows are the scales. Scaling is
nearest-neighbour, and nothing is written next to the inputs.
"""
from __future__ import annotations

import sys
from pathlib import Path

from PIL import Image, ImageDraw

FLOOR = (20, 20, 28, 255)      # DEAD MALL dark floor (#14141c)
SEAM = (41, 45, 70, 255)       # faint tile seam so silhouettes read against a floor
SCALES = (1, 2, 4)
PAD = 12


def floor(width: int, height: int) -> Image.Image:
    img = Image.new("RGBA", (width, height), FLOOR)
    draw = ImageDraw.Draw(img)
    for x in range(0, width, 32):
        draw.line([(x, 0), (x, height)], fill=SEAM)
    for y in range(0, height, 32):
        draw.line([(0, y), (width, y)], fill=SEAM)
    return img


def main(argv: list[str]) -> int:
    if len(argv) < 2:
        print(__doc__.strip(), file=sys.stderr)
        return 2
    out, paths = Path(argv[0]), [Path(p) for p in argv[1:]]
    sprites = [Image.open(p).convert("RGBA") for p in paths]
    cell_w = max(s.width for s in sprites) * max(SCALES) + PAD
    row_h = [max(s.height for s in sprites) * k + PAD for k in SCALES]
    sheet = floor(PAD + cell_w * len(sprites), PAD + sum(row_h) + 14)
    draw = ImageDraw.Draw(sheet)
    for col, (path, sprite) in enumerate(zip(paths, sprites, strict=True)):
        x0 = PAD + col * cell_w
        draw.text((x0, 2), path.stem[:24], fill=(200, 200, 210, 255))
        y = PAD + 14
        for k, h in zip(SCALES, row_h, strict=True):
            scaled = sprite.resize((sprite.width * k, sprite.height * k), Image.NEAREST)
            sheet.alpha_composite(scaled, (x0, y + (h - PAD - scaled.height)))  # stand on the row's floor
            y += h
    out.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(out)
    print(out)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
