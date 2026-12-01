"""Tekee paikkamerkkigrafiikan (tileset ja spritet) Pythonilla.

Ajo: python tools/make_placeholder_art.py   (tarvitsee Pillow-kirjaston)
Kuvat korvataan myöhemmin oikealla grafiikalla, joten tämä on vain väliaikainen.
"""
import random
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
T = 16
rnd = random.Random(7)


def put(img, x, y, c):
    if 0 <= x < img.width and 0 <= y < img.height:
        img.putpixel((x, y), c)


def rect(img, x, y, w, h, c):
    for yy in range(y, y + h):
        for xx in range(x, x + w):
            put(img, xx, yy, c)


def noise_tile(base, spots, amount):
    tile = Image.new("RGBA", (T, T), base)
    for _ in range(amount):
        put(tile, rnd.randrange(T), rnd.randrange(T), rnd.choice(spots))
    return tile


def tileset():
    tiles = []
    # 0 floor: hiekkainen kivilattia
    tiles.append(noise_tile((118, 98, 72, 255), [(104, 86, 62, 255), (130, 110, 82, 255)], 40))
    # 1 floor_alt: halkeillut lattia
    t = noise_tile((118, 98, 72, 255), [(104, 86, 62, 255)], 30)
    for i in range(9):
        put(t, 3 + i, 4 + (i * 7) % 5 + i // 3, (86, 70, 50, 255))
    tiles.append(t)
    # 2 wall: tiiliseinä, yläreuna vaaleampi
    t = Image.new("RGBA", (T, T), (92, 70, 58, 255))
    rect(t, 0, 0, T, 4, (150, 122, 96, 255))
    for row, y in enumerate(range(4, T, 4)):
        rect(t, 0, y, T, 1, (64, 48, 40, 255))
        off = 0 if row % 2 == 0 else 4
        for x in range(off, T, 8):
            rect(t, x, y, 1, 4, (64, 48, 40, 255))
    tiles.append(t)
    # 3 rubble: kaivettu, kivenmurikoita
    t = noise_tile((104, 88, 66, 255), [(90, 74, 56, 255)], 30)
    for _ in range(6):
        x, y = rnd.randrange(1, T - 3), rnd.randrange(1, T - 3)
        rect(t, x, y, 2, 2, (140, 116, 92, 255))
        put(t, x + 1, y + 1, (80, 64, 50, 255))
    tiles.append(t)
    # 4 metal_floor: vanhan kaivosaseman lattia
    t = Image.new("RGBA", (T, T), (70, 78, 86, 255))
    rect(t, 0, 0, T, 1, (90, 98, 106, 255))
    rect(t, 0, 0, 1, T, (90, 98, 106, 255))
    for p in [(3, 3), (12, 3), (3, 12), (12, 12)]:
        put(t, *p, (110, 118, 126, 255))
    tiles.append(t)
    # 5 metal_wall
    t = Image.new("RGBA", (T, T), (52, 58, 66, 255))
    rect(t, 0, 0, T, 4, (100, 110, 120, 255))
    rect(t, 2, 7, 12, 1, (38, 42, 48, 255))
    rect(t, 2, 11, 12, 1, (38, 42, 48, 255))
    tiles.append(t)
    # 6 hazard_floor: keltamustat raidat
    t = Image.new("RGBA", (T, T), (70, 78, 86, 255))
    for y in range(T):
        for x in range(T):
            if ((x + y) // 4) % 2 == 0 and (y < 3 or y > 12):
                put(t, x, y, (200, 170, 40, 255))
    tiles.append(t)
    # 7 console: ohjauslaite (kiinteä, ei estä näkyvyyttä)
    t = tiles[4].copy()
    rect(t, 2, 3, 12, 11, (40, 46, 54, 255))
    rect(t, 3, 4, 10, 4, (30, 90, 70, 255))
    for i, c in enumerate([(220, 60, 60, 255), (220, 200, 60, 255), (60, 200, 90, 255)]):
        rect(t, 4 + i * 3, 10, 2, 2, c)
    tiles.append(t)

    img = Image.new("RGBA", (T * len(tiles), T))
    for i, t in enumerate(tiles):
        img.paste(t, (i * T, 0))
    out = ROOT / "assets/tiles/tileset.png"
    out.parent.mkdir(parents=True, exist_ok=True)
    img.save(out)


def robot():
    # 2 saraketta (kävely), 4 riviä: alas, vasen, oikea, ylös
    img = Image.new("RGBA", (T * 2, T * 4))
    body, dark, light = (150, 160, 170, 255), (60, 64, 72, 255), (200, 210, 220, 255)
    lamp, lens = (250, 220, 90, 255), (90, 220, 250, 255)
    for row, facing in enumerate(["down", "left", "right", "up"]):
        for f in range(2):
            ox, oy = f * T, row * T
            rect(img, ox + 3, oy + 6, 10, 7, body)       # runko
            rect(img, ox + 3, oy + 6, 10, 1, light)
            rect(img, ox + 2, oy + 12, 12, 3, dark)      # telat
            for x in range(2 + f, 14, 2):
                put(img, ox + x, oy + 13, (100, 104, 112, 255))
            rect(img, ox + 7, oy + 3, 2, 3, dark)        # lampun jalka
            rect(img, ox + 6, oy + 1, 4, 2, lamp)        # lamppu
            if facing == "down":
                rect(img, ox + 6, oy + 8, 4, 2, lens)
            elif facing == "left":
                rect(img, ox + 3, oy + 8, 2, 2, lens)
                rect(img, ox + 0, oy + 9, 3, 1, light)    # liian pitkä tarttujakäsi
            elif facing == "right":
                rect(img, ox + 11, oy + 8, 2, 2, lens)
                rect(img, ox + 13, oy + 9, 3, 1, light)
            else:
                rect(img, ox + 5, oy + 8, 6, 1, dark)
    img.save(ROOT / "assets/sprites/robot.png")


def small_animal(path, fur, belly, snout_len, tail):
    # 12x8 ruudut, 2 saraketta, rivit: vasen, oikea
    w, h = 12, 8
    img = Image.new("RGBA", (w * 2, h * 2))
    for f in range(2):
        frame = Image.new("RGBA", (w, h))
        rect(frame, 3, 2, 6, 4, fur)
        rect(frame, 4, 5, 4, 1, belly)
        rect(frame, 3 - snout_len, 3, snout_len, 2, fur)   # kuono vasemmalle
        put(frame, 3, 2, (20, 20, 20, 255))                  # silmä
        put(frame, 2 - snout_len + 1, 3, (230, 140, 150, 255))
        for i in range(tail):                                # häntä
            put(frame, 9 + i, 3 + (i + f) % 2, (200, 150, 150, 255))
        legs = [(4, 6), (7, 6)] if f == 0 else [(5, 6), (8, 6)]
        for lx, ly in legs:
            rect(frame, lx, ly, 1, 2, belly)
        img.paste(frame, (f * w, 0))
        img.paste(frame.transpose(Image.FLIP_LEFT_RIGHT), (f * w, h))
    img.save(ROOT / path)


def minotaur():
    # 24x24 ruudut, sarakkeet: kävely 1-2, valmistautuminen 3, tainnoksissa 4
    # rivit: vasen, oikea
    s = 24
    img = Image.new("RGBA", (s * 4, s * 2))
    fur, dark, horn = (110, 64, 40, 255), (70, 40, 26, 255), (230, 220, 190, 255)
    for col in range(4):
        frame = Image.new("RGBA", (s, s))
        lean = 2 if col == 2 else 0
        rect(frame, 6 - lean, 9, 14, 9, fur)                 # vartalo
        rect(frame, 2 - lean, 6, 7, 7, fur)                   # pää vasemmalla
        rect(frame, 1 - lean, 10, 3, 3, dark)                 # turpa
        rect(frame, 2 - lean, 3, 1, 3, horn)                  # sarvet
        rect(frame, 7 - lean, 3, 1, 3, horn)
        rect(frame, 1 - lean, 3, 2, 1, horn)
        rect(frame, 7 - lean, 3, 2, 1, horn)
        put(frame, 4 - lean, 8, (250, 60, 40, 255) if col == 2 else (20, 10, 10, 255))
        legx = [7, 17] if col in (0, 2, 3) else [9, 15]
        for lx in legx:
            rect(frame, lx, 18, 3, 5, dark)
        if col == 3:                                          # tähdet pään ympärillä
            for p in [(3, 1), (9, 2), (12, 5)]:
                put(frame, *p, (255, 240, 120, 255))
        img.paste(frame, (col * s, 0))
        img.paste(frame.transpose(Image.FLIP_LEFT_RIGHT), (col * s, s))
    img.save(ROOT / "assets/sprites/minotaur.png")


if __name__ == "__main__":
    (ROOT / "assets/sprites").mkdir(parents=True, exist_ok=True)
    tileset()
    robot()
    small_animal("assets/sprites/rat.png", (120, 116, 112, 255), (170, 160, 150, 255), 2, 3)
    small_animal("assets/sprites/shrew.png", (74, 56, 46, 255), (110, 90, 76, 255), 3, 1)
    minotaur()
    print("ok")
