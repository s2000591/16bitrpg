"""Paikkamerkkispritet olennoille ja puzzle-osille.

Ajo: python tools/make_creature_art.py   (tarvitsee Pillow-kirjaston)
Kopioi myös dungeon-prototyypin velhon ja liito-oravan, jos repo on vieressä
(../dungeon tai ../s2000591/dungeon).
"""
import random
import shutil
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets/sprites"
rnd = random.Random(11)


def put(img, x, y, c):
    if 0 <= x < img.width and 0 <= y < img.height:
        img.putpixel((x, y), c)


def rect(img, x, y, w, h, c):
    for yy in range(y, y + h):
        for xx in range(x, x + w):
            put(img, xx, yy, c)


def blob(img, cx, cy, rx, ry, c):
    for y in range(img.height):
        for x in range(img.width):
            if ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1:
                put(img, x, y, c)


def sheet_lr(w, h, draw, frames=2):
    """Piirtää vasemmalle katsovat ruudut (rivi 1) ja peilaa ne oikealle (rivi 2)."""
    img = Image.new("RGBA", (w * frames, h * 2))
    for f in range(frames):
        fr = Image.new("RGBA", (w, h))
        draw(fr, f)
        img.paste(fr, (f * w, 0))
        img.paste(fr.transpose(Image.FLIP_LEFT_RIGHT), (f * w, h))
    return img


def frames_row(w, h, draw, frames=2):
    img = Image.new("RGBA", (w * frames, h))
    for f in range(frames):
        fr = Image.new("RGBA", (w, h))
        draw(fr, f)
        img.paste(fr, (f * w, 0))
    return img


WHITE, BLACK = (240, 240, 235, 255), (20, 20, 24, 255)


def chicken(fr, f):
    blob(fr, 6, 7, 4, 3, WHITE)
    blob(fr, 3, 4, 2, 2, WHITE)
    rect(fr, 0, 4, 2, 1, (240, 180, 40, 255))                  # nokka
    rect(fr, 3, 1, 2, 2, (220, 40, 40, 255))                   # heltta
    put(fr, 2, 3, BLACK)
    rect(fr, 9, 4, 2, 2, (220, 220, 215, 255))                 # pyrstö
    legs = [(5, 10), (7, 10)] if f == 0 else [(4, 10), (8, 10)]
    for x, y in legs:
        rect(fr, x, y, 1, 2, (240, 180, 40, 255))


def cow(fr, f):
    blob(fr, 11, 7, 7, 4, WHITE)
    for (x, y, r) in [(9, 6, 2), (14, 8, 2), (12, 5, 1)]:
        blob(fr, x, y, r, r, BLACK)
    blob(fr, 3, 6, 3, 3, WHITE)
    rect(fr, 0, 7, 2, 2, (230, 170, 170, 255))
    put(fr, 2, 5, BLACK)
    rect(fr, 2, 2, 1, 2, (220, 210, 180, 255)); rect(fr, 5, 2, 1, 2, (220, 210, 180, 255))
    legs = [6, 9, 13, 16] if f == 0 else [7, 8, 14, 15]
    for x in legs:
        rect(fr, x, 11, 1, 3, (60, 60, 60, 255))


def snake(fr, f):
    body = (90, 140, 60, 255)
    for i in range(14):
        y = 3 + round(1.4 * __import__("math").sin((i + f * 2) * 0.9))
        rect(fr, i, y, 1, 2, body)
        if i % 3 == 0:
            put(fr, i, y, (160, 190, 70, 255))
    rect(fr, 0, 2, 3, 3, (110, 160, 70, 255))
    put(fr, 0, 3, BLACK)
    put(fr, 0, 5, (220, 50, 50, 255))


def spider(fr, f):
    blob(fr, 7, 5, 3, 3, (40, 30, 34, 255))
    blob(fr, 3, 5, 2, 2, (60, 44, 50, 255))
    put(fr, 2, 4, (220, 40, 40, 255)); put(fr, 2, 6, (220, 40, 40, 255))
    for i, x in enumerate([4, 6, 8, 10]):
        o = (i + f) % 2
        put(fr, x, 1 + o, (30, 24, 28, 255)); put(fr, x, 2 + o, (30, 24, 28, 255))
        put(fr, x, 8 - o, (30, 24, 28, 255)); put(fr, x, 9 - o, (30, 24, 28, 255))


def ant(fr, f):
    c = (60, 30, 24, 255)
    rect(fr, 0, 2, 2, 2, c); rect(fr, 3, 2, 2, 2, c); rect(fr, 6, 1, 2, 3, c)
    for x in (2, 4, 6):
        put(fr, x, 0 + f, c); put(fr, x, 5 - f, c)


def bee(fr, f):
    blob(fr, 4, 5, 3, 2, (240, 190, 40, 255))
    rect(fr, 3, 3, 1, 4, BLACK); rect(fr, 5, 3, 1, 4, BLACK)
    put(fr, 1, 5, BLACK)
    wing = (220, 240, 255, 200)
    if f == 0:
        rect(fr, 3, 0, 3, 3, wing)
    else:
        rect(fr, 3, 1, 4, 2, wing)


def ghost(fr, f):
    c = (120, 230, 255, 150 if f == 0 else 90)
    rect(fr, 3, 2, 6, 12, c)
    blob(fr, 6, 4, 3, 3, c)
    rect(fr, 2, 6, 1, 5, c); rect(fr, 9, 6, 1, 5, c)
    put(fr, 5, 4, (255, 255, 255, 220)); put(fr, 7, 4, (255, 255, 255, 220))
    for y in range(0, 16, 2):                                   # hologrammiraidat
        rect(fr, 0, y + f, 12, 1, (0, 0, 0, 0))


def collector(fr, f):
    rust, dark = (140, 90, 50, 255), (70, 50, 40, 255)
    rect(fr, 3, 5, 18, 11, rust)
    rect(fr, 3, 5, 18, 2, (180, 120, 70, 255))
    rect(fr, 0, 9, 4, 5, dark)                                  # kauha
    rect(fr, 0, 13, 6, 2, (100, 100, 110, 255))
    rect(fr, 2, 16, 20, 3, dark)
    for x in range(3 + f, 22, 3):
        put(fr, x, 17, (110, 110, 120, 255))
    rect(fr, 14, 1, 2, 4, dark); put(fr, 15, 0, (255, 80, 60, 255) if f == 0 else (120, 40, 30, 255))


def builder(fr, f):
    body = (120, 130, 150, 255)
    blob(fr, 6, 6, 4, 3, body)
    rect(fr, 1, 5, 3, 2, (180, 160, 100, 255))                  # muurauskärsä
    put(fr, 4, 4, (255, 200, 80, 255))
    legs = [(4, 9), (6, 9), (8, 9)] if f == 0 else [(3, 9), (6, 9), (9, 9)]
    for x, y in legs:
        rect(fr, x, y, 1, 2, (80, 86, 100, 255))


def firefly(fr, f):
    blob(fr, 3, 3, 2.5 if f == 0 else 2, 2.5 if f == 0 else 2, (220, 255, 120, 160))
    put(fr, 3, 3, (255, 255, 220, 255))


def hare6(fr, f):
    c = (170, 140, 110, 255)
    blob(fr, 8, 6, 5, 3, c)
    blob(fr, 3, 5, 2, 2, c)
    rect(fr, 2, 0, 1, 4, c); rect(fr, 4, 0, 1, 4, c)
    put(fr, 2, 5, BLACK)
    for i, x in enumerate([5, 7, 9, 11, 12, 13]):
        rect(fr, x, 9 - ((i + f) % 2), 1, 2 + ((i + f) % 2), (120, 96, 76, 255))


def villager(colors):
    shirt, hair, skin = colors
    img = Image.new("RGBA", (12 * 2, 16 * 4))
    for row, facing in enumerate(["down", "left", "right", "up"]):
        for f in range(2):
            fr = Image.new("RGBA", (12, 16))
            rect(fr, 3, 7, 6, 6, shirt)
            blob(fr, 6, 4, 3, 3, skin)
            if facing == "up":
                blob(fr, 6, 4, 3, 3, hair)
            else:
                rect(fr, 3, 1, 6, 2, hair)
                if facing == "down":
                    put(fr, 5, 4, BLACK); put(fr, 7, 4, BLACK)
                elif facing == "left":
                    put(fr, 4, 4, BLACK); rect(fr, 7, 1, 2, 4, hair)
                else:
                    put(fr, 8, 4, BLACK); rect(fr, 3, 1, 2, 4, hair)
            legs = [(4, 13), (7, 13)] if f == 0 else [(5, 13), (6, 13)]
            for x, y in legs:
                rect(fr, x, y, 1, 3, (60, 50, 70, 255))
            img.paste(fr, (f * 12, row * 16))
    return img


def worm(fr, f):
    c, d = (180, 120, 90, 255), (140, 90, 70, 255)
    blob(fr, 8, 10, 7, 5, c)
    for i in range(0, 14, 3):
        rect(fr, i + 1, 7 + (i // 3 + f) % 2, 1, 6, d)
    rect(fr, 1, 6, 5, 3, (90, 30, 30, 255))                     # suu
    for x in (1, 3, 5):
        put(fr, x, 6, WHITE)


def scarab(fr, f):
    blob(fr, 6, 5, 5, 4, (40, 90, 110, 255))
    rect(fr, 6, 1, 1, 8, (20, 50, 60, 255))
    blob(fr, 2, 5, 2, 2, (30, 60, 70, 255))
    for i, x in enumerate([3, 6, 9]):
        put(fr, x, 9 - (i + f) % 2, BLACK); put(fr, x, 1 + (i + f) % 2, BLACK)


def bat(fr, f):
    blob(fr, 5, 4, 2, 2, (60, 50, 60, 255))
    wing = (90, 70, 90, 255)
    if f == 0:
        rect(fr, 0, 2, 3, 2, wing); rect(fr, 7, 2, 3, 2, wing)
    else:
        rect(fr, 0, 5, 3, 2, wing); rect(fr, 7, 5, 3, 2, wing)
    put(fr, 4, 3, (255, 80, 80, 255)); put(fr, 6, 3, (255, 80, 80, 255))


def slag(fr, f):
    blob(fr, 7, 7, 6, 4 + f, (90, 50, 40, 255))
    for p in [(4, 6), (8, 5), (10, 8), (6, 9)]:
        put(fr, p[0], p[1] - f, (255, 140, 40, 255))
    put(fr, 3, 5, (255, 220, 120, 255))


def owl(fr, f):
    blob(fr, 7, 8, 5, 6, (130, 100, 70, 255))
    blob(fr, 7, 10, 3, 3, (190, 170, 140, 255))
    blob(fr, 5, 5, 2, 2, (240, 220, 160, 255)); blob(fr, 9, 5, 2, 2, (240, 220, 160, 255))
    put(fr, 5, 5, BLACK); put(fr, 9, 5, BLACK); put(fr, 7, 7, (230, 170, 60, 255))
    if f:
        rect(fr, 0, 6, 3, 5, (110, 84, 60, 255)); rect(fr, 11, 6, 3, 5, (110, 84, 60, 255))


def helperbot(fr, f):
    rect(fr, 2, 4, 8, 6, (200, 170, 80, 255)); rect(fr, 2, 4, 8, 1, (240, 210, 120, 255))
    rect(fr, 3, 6, 2, 2, (40, 40, 40, 255)); rect(fr, 7, 6, 2, 2, (40, 40, 40, 255))
    rect(fr, 5, 1, 1, 3, (100, 100, 110, 255)); put(fr, 5, 0, (255, 80, 80, 255) if f else (120, 40, 40, 255))
    rect(fr, 2, 10, 8, 2, (60, 60, 66, 255))


def prop_images():
    props = {}
    c = Image.new("RGBA", (14, 14))                             # crate
    rect(c, 0, 0, 14, 14, (140, 100, 60, 255)); rect(c, 1, 1, 12, 12, (170, 124, 76, 255))
    for i in range(12):
        put(c, 1 + i, 1 + i, (120, 84, 50, 255)); put(c, 12 - i, 1 + i, (120, 84, 50, 255))
    props["crate"] = c

    def lever(fr, f):
        rect(fr, 2, 8, 8, 4, (90, 90, 100, 255))
        if f == 0:
            rect(fr, 3, 2, 1, 7, (160, 160, 170, 255)); rect(fr, 2, 1, 3, 2, (220, 60, 60, 255))
        else:
            rect(fr, 8, 2, 1, 7, (160, 160, 170, 255)); rect(fr, 7, 1, 3, 2, (60, 220, 90, 255))
    props["lever"] = frames_row(12, 12, lever)

    def plate(fr, f):
        rect(fr, 0, 0, 14, 14, (60, 64, 70, 255))
        rect(fr, 2, 2 + f, 10, 10 - f, (120, 200, 120, 255) if f else (150, 150, 160, 255))
    props["plate"] = frames_row(14, 14, plate)

    def door(fr, f):
        if f == 0:
            rect(fr, 0, 0, 16, 16, (100, 70, 40, 255)); rect(fr, 1, 1, 14, 14, (140, 100, 60, 255))
            rect(fr, 7, 0, 2, 16, (100, 70, 40, 255)); put(fr, 12, 8, (230, 200, 60, 255))
        else:
            rect(fr, 0, 0, 3, 16, (100, 70, 40, 255)); rect(fr, 13, 0, 3, 16, (100, 70, 40, 255))
    props["door"] = frames_row(16, 16, door)

    def teleporter(fr, f):
        blob(fr, 8, 8, 7.5, 7.5, (60, 80, 110, 255))
        blob(fr, 8, 8, 6, 6, (40, 50, 70, 255))
        blob(fr, 8, 8, 3 + f, 3 + f, (120, 220, 255, 255))
        put(fr, 8, 8, (255, 255, 255, 255))
    props["teleporter"] = frames_row(16, 16, teleporter)

    def console(fr, f):
        rect(fr, 1, 2, 12, 11, (60, 66, 76, 255))
        rect(fr, 2, 3, 10, 4, (30, 90, 70, 255) if f == 0 else (60, 200, 120, 255))
        for i in range(5):
            put(fr, 2 + i * 2, 10, [(220, 60, 60, 255), (220, 160, 60, 255), (220, 220, 60, 255), (60, 220, 90, 255), (60, 140, 230, 255)][i])
    props["console"] = frames_row(14, 14, console)

    def terminal(fr, f):
        rect(fr, 1, 1, 12, 12, (50, 54, 64, 255))
        rect(fr, 2, 2, 10, 8, (10, 30, 20, 255))
        for y in range(3, 9, 2):
            for x in range(3, 11, 2):
                if (x * 7 + y * 3 + f) % 3 == 0:
                    put(fr, x, y, (90, 255, 140, 255))
    props["terminal"] = frames_row(14, 14, terminal)

    def resonator(fr, f):
        c = (170, 140, 255, 255) if f == 0 else (240, 230, 255, 255)
        for i in range(12):
            w = max(1, min(4, (12 - i) // 3 + 1))
            rect(fr, 5 - w // 2, 1 + i, w, 1, c)
        if f:
            for p in [(1, 2), (9, 3), (0, 8), (9, 9)]:
                put(fr, *p, (255, 255, 255, 200))
    props["resonator"] = frames_row(10, 14, resonator)

    n = Image.new("RGBA", (6, 6)); blob(n, 3, 3, 2.5, 2.5, (150, 100, 50, 255)); put(n, 2, 2, (200, 150, 90, 255))
    props["nut"] = n
    e = Image.new("RGBA", (6, 7)); blob(e, 3, 3.5, 2.5, 3, (245, 240, 225, 255))
    props["egg"] = e
    p = Image.new("RGBA", (10, 8)); rect(p, 0, 1, 10, 6, (90, 90, 100, 255)); blob(p, 5, 4, 3, 3, (40, 40, 44, 255)); blob(p, 5, 4, 1, 1, (200, 200, 210, 255))
    props["part"] = p
    s = Image.new("RGBA", (12, 12)); rect(s, 1, 1, 10, 7, (170, 130, 80, 255)); rect(s, 5, 8, 2, 4, (120, 86, 52, 255))
    for x in range(2, 10, 2):
        put(s, x, 4, (90, 60, 40, 255))
    props["sign"] = s
    sp = Image.new("RGBA", (14, 14)); rect(sp, 6, 6, 2, 8, (80, 80, 90, 255)); blob(sp, 7, 4, 5, 4, (130, 130, 140, 255)); blob(sp, 7, 4, 3, 2, (40, 40, 44, 255))
    props["speaker"] = sp
    w = Image.new("RGBA", (6, 6)); blob(w, 3, 3, 2.5, 2.5, (240, 240, 240, 220))
    props["webshot"] = w
    o = Image.new("RGBA", (8, 7)); blob(o, 4, 3.5, 3.5, 3, (90, 80, 90, 255)); put(o, 3, 2, (190, 150, 255, 255)); put(o, 5, 4, (190, 150, 255, 255))
    props["ore"] = o
    i = Image.new("RGBA", (10, 6)); rect(i, 1, 1, 8, 4, (200, 200, 210, 255)); rect(i, 1, 1, 8, 1, (250, 250, 255, 255)); rect(i, 0, 4, 10, 2, (150, 150, 160, 255))
    props["ingot"] = i
    n = Image.new("RGBA", (6, 2)); rect(n, 0, 0, 6, 2, (200, 200, 210, 255))
    props["nail"] = n
    def weapon(colors):
        img = Image.new("RGBA", (12, 10))
        rect(img, 0, 3, 9, 4, colors[0]); rect(img, 2, 6, 3, 4, colors[1]); rect(img, 9, 4, 3, 2, colors[2])
        return img
    props["weapon_drill"] = weapon(((200, 160, 60, 255), (90, 90, 100, 255), (220, 220, 230, 255)))
    props["weapon_nailgun"] = weapon(((80, 140, 200, 255), (60, 60, 70, 255), (200, 200, 210, 255)))
    props["weapon_sonic"] = weapon(((180, 80, 200, 255), (60, 60, 70, 255), (255, 200, 255, 255)))
    ball = Image.new("RGBA", (10, 10)); blob(ball, 5, 5, 4.5, 4.5, (150, 120, 90, 255)); put(ball, 3, 3, (190, 150, 255, 255)); put(ball, 6, 6, (190, 150, 255, 255))
    props["ore_ball"] = ball
    return props


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    sheet_lr(12, 12, chicken).save(OUT / "chicken.png")
    sheet_lr(20, 14, cow).save(OUT / "cow.png")
    sheet_lr(14, 7, snake).save(OUT / "snake.png")
    sheet_lr(12, 10, spider).save(OUT / "spider.png")
    sheet_lr(8, 6, ant).save(OUT / "ant.png")
    sheet_lr(8, 8, bee).save(OUT / "bee.png")
    frames_row(12, 16, ghost).save(OUT / "ghost.png")
    sheet_lr(24, 20, collector).save(OUT / "collector.png")
    sheet_lr(12, 12, builder).save(OUT / "builder.png")
    frames_row(6, 6, firefly).save(OUT / "firefly.png")
    sheet_lr(14, 11, hare6).save(OUT / "hare6.png")
    sheet_lr(16, 14, worm).save(OUT / "worm.png")
    sheet_lr(12, 10, scarab).save(OUT / "scarab.png")
    frames_row(10, 8, bat).save(OUT / "bat.png")
    sheet_lr(14, 12, slag).save(OUT / "slag.png")
    frames_row(14, 14, owl).save(OUT / "owl.png")
    sheet_lr(12, 12, helperbot).save(OUT / "helperbot.png")
    palettes = [
        ((180, 60, 60, 255), (90, 60, 40, 255), (230, 190, 160, 255)),
        ((60, 110, 180, 255), (200, 200, 190, 255), (220, 180, 150, 255)),
        ((70, 150, 80, 255), (40, 30, 30, 255), (190, 140, 110, 255)),
        ((200, 160, 60, 255), (150, 80, 40, 255), (240, 200, 170, 255)),
        ((130, 80, 160, 255), (230, 220, 120, 255), (210, 170, 140, 255)),
    ]
    for i, pal in enumerate(palettes):
        villager(pal).save(OUT / f"villager{i + 1}.png")
    for name, img in prop_images().items():
        img.save(OUT / f"{name}.png")

    # Dungeon-prototyypin spritet (32 px, piirretään puolikokoon)
    for base in [ROOT.parent / "dungeon", ROOT.parent / "s2000591/dungeon"]:
        if (base / "Sprites").exists():
            dst = OUT / "dungeon"
            dst.mkdir(exist_ok=True)
            for f in ["wizard.png", "squirrel_32.png", "squirrel_glide_32.png", "nut_32.png"]:
                shutil.copy(base / "Sprites" / f, dst / f)
            # liito-orava: kävely ja liito samaan kuvaan
            a = Image.open(dst / "squirrel_32.png").convert("RGBA")
            b = Image.open(dst / "squirrel_glide_32.png").convert("RGBA")
            sq = Image.new("RGBA", (64, 64))
            sq.paste(a, (0, 0)); sq.paste(b, (32, 0))
            sq.paste(a.transpose(Image.FLIP_LEFT_RIGHT), (0, 32)); sq.paste(b.transpose(Image.FLIP_LEFT_RIGHT), (32, 32))
            sq.save(dst / "squirrel_sheet.png")
            break
    print("ok")


if __name__ == "__main__":
    main()
