"""Kokoaa esikatselukuvat yhdeksi koostekuvaksi otsikoineen.

Ajo: python tools/montage.py <kuvakansio> <tulos.png> [sarakkeita] [suodatin]
"""
import sys
from pathlib import Path
from PIL import Image, ImageDraw

src = Path(sys.argv[1])
out = Path(sys.argv[2])
cols = int(sys.argv[3]) if len(sys.argv) > 3 else 3
flt = sys.argv[4] if len(sys.argv) > 4 else ""
files = sorted(p for p in src.glob("*.png") if flt in p.name)
thumb_w = 480
label_h = 18
thumbs = []
for f in files:
    im = Image.open(f).convert("RGB")
    h = int(im.height * thumb_w / im.width)
    thumbs.append((f.stem.replace("__", " / "), im.resize((thumb_w, h), Image.NEAREST)))
rows = (len(thumbs) + cols - 1) // cols
# jokaisen rivin korkeus sen korkeimman kuvan mukaan
row_h = [max(t[1].height for t in thumbs[r * cols:(r + 1) * cols]) + label_h for r in range(rows)]
sheet = Image.new("RGB", (cols * (thumb_w + 8) + 8, sum(row_h) + 8 * rows + 8), (20, 20, 24))
d = ImageDraw.Draw(sheet)
for i, (name, im) in enumerate(thumbs):
    r = i // cols
    x = 8 + (i % cols) * (thumb_w + 8)
    y = 8 + sum(row_h[:r]) + 8 * r
    d.text((x + 2, y + 2), name, fill=(230, 230, 180))
    sheet.paste(im, (x, y + label_h))
sheet.save(out)
print(out, sheet.size)
