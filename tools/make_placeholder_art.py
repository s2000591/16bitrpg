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

    tiles += extra_tiles()
    cols = 8
    rows = (len(tiles) + cols - 1) // cols
    img = Image.new("RGBA", (T * cols, T * rows))
    for i, t in enumerate(tiles):
        img.paste(t, ((i % cols) * T, (i // cols) * T))
    out = ROOT / "assets/tiles/tileset.png"
    out.parent.mkdir(parents=True, exist_ok=True)
    img.save(out)
    write_tsj(len(tiles), cols, rows)


# Ruutujen nimet ja ominaisuudet samassa järjestyksessä kuin kuvassa
TILE_DEFS = [
    ("floor", {}), ("floor_alt", {}), ("wall", {"solid": True, "diggable": True}), ("rubble", {}),
    ("metal_floor", {}), ("metal_wall", {"solid": True}), ("hazard_floor", {}),
    ("console", {"solid": True, "opaque": False}),
    ("grass", {}), ("grass_alt", {}), ("tree", {"solid": True}), ("bush", {"opaque": True}),
    ("water", {"solid": True, "opaque": False}), ("deep_water", {"solid": True, "opaque": False}),
    ("sand", {}), ("path", {}),
    ("earth_wall", {"solid": True, "diggable": True}), ("earth_floor", {}),
    ("crystal", {"solid": True, "opaque": False}), ("slime", {}),
    ("fungus_wall", {"solid": True, "diggable": True}), ("wax_wall", {"solid": True}),
    ("honey", {}), ("rail", {}),
    ("ruin_floor", {}), ("ruin_wall", {"solid": True, "diggable": True}), ("bridge", {}),
    ("ice", {}), ("rock", {"solid": True}), ("moss", {}), ("mushroom", {}),
    ("chasm", {"solid": True, "opaque": False}),
    ("web", {"slow": True}), ("mold", {"slow": True}),
    ("cheese_wall", {"solid": True, "diggable": True, "breakable": True}),
    ("piston", {"solid": True}), ("piston_slot", {}), ("fence", {"solid": True, "opaque": False}),
    ("crops", {}), ("wood_floor", {}), ("house_wall", {"solid": True}),
    ("well", {"solid": True, "opaque": False}), ("carpet", {}), ("pad", {}),
    ("glass", {"solid": True, "opaque": False}), ("snow", {}),
    ("frozen", {"solid": True, "opaque": False}), ("pipe", {"solid": True}),
    ("dune", {}), ("dune_ridge", {}), ("salt", {}), ("cracked_earth", {}),
    ("sandstone", {"solid": True, "diggable": True}),
    ("conveyor_n", {"conveyor": "n"}), ("conveyor_e", {"conveyor": "e"}),
    ("conveyor_s", {"conveyor": "s"}), ("conveyor_w", {"conveyor": "w"}),
    ("hopper", {}), ("smelter", {"solid": True}), ("slag", {"hot": True}),
    ("lava", {"solid": True, "opaque": False, "hot": True}),
    ("code_wall", {"solid": True, "diggable": True}), ("code_floor", {}),
    ("workbench", {"solid": True, "opaque": False}), ("grate", {}), ("ore_vein", {"solid": True, "diggable": True}),
]

# Lisäominaisuuksia olemassa oleville ruuduille
EXTRA_PROPS = {
    "bush": {"breakable": True}, "fungus_wall": {"breakable": True}, "wax_wall": {"breakable": True},
    "honey": {"slow": True}, "ice": {"slippery": True}, "snow": {"slow": True}, "mold": {"breakable": True},
}


def write_tsj(count, cols, rows):
    import json
    tiles = []
    for i, (name, props) in enumerate(TILE_DEFS[:count]):
        p = [{"name": "name", "type": "string", "value": name}]
        for k, v in list(props.items()) + list(EXTRA_PROPS.get(name, {}).items()):
            p.append({"name": k, "type": "bool" if isinstance(v, bool) else "string", "value": v})
        tiles.append({"id": i, "properties": p})
    tsj = {"columns": cols, "image": "tileset.png", "imageheight": rows * T, "imagewidth": cols * T,
           "margin": 0, "name": "tileset", "spacing": 0, "tilecount": count, "tiledversion": "1.10.2",
           "tileheight": T, "tilewidth": T, "type": "tileset", "version": "1.10", "tiles": tiles}
    with open(ROOT / "assets/tiles/tileset.tsj", "w") as f:
        json.dump(tsj, f, indent=1)


def blob(tile, cx, cy, r, c):
    for y in range(T):
        for x in range(T):
            if (x - cx) ** 2 + (y - cy) ** 2 <= r * r:
                put(tile, x, y, c)


def bricks(base, mortar, top, irregular=False):
    t = Image.new("RGBA", (T, T), base)
    rect(t, 0, 0, T, 4, top)
    for row, y in enumerate(range(4, T, 4)):
        rect(t, 0, y, T, 1, mortar)
        off = (row * 3 if irregular else (0 if row % 2 == 0 else 4)) % 8
        for x in range(off, T, 8):
            rect(t, x, y, 1, 4, mortar)
    return t


def extra_tiles():
    out = []
    grass = (70, 120, 56, 255)
    g_spots = [(58, 104, 46, 255), (86, 138, 66, 255)]
    out.append(noise_tile(grass, g_spots, 50))                                   # grass
    t = noise_tile(grass, g_spots, 40)                                           # grass_alt (kukkia)
    for _ in range(4):
        put(t, rnd.randrange(T), rnd.randrange(T), rnd.choice([(230, 220, 90, 255), (220, 120, 160, 255), (240, 240, 240, 255)]))
    out.append(t)
    t = noise_tile(grass, g_spots, 30)                                           # tree
    rect(t, 7, 11, 2, 5, (90, 60, 36, 255))
    blob(t, 8, 7, 6, (34, 82, 40, 255)); blob(t, 6, 6, 3, (48, 104, 52, 255)); blob(t, 10, 8, 2, (28, 70, 34, 255))
    out.append(t)
    t = noise_tile(grass, g_spots, 30)                                           # bush
    blob(t, 5, 10, 4, (50, 100, 44, 255)); blob(t, 11, 9, 4, (44, 92, 40, 255)); blob(t, 8, 7, 4, (60, 116, 52, 255))
    out.append(t)
    t = noise_tile((48, 96, 150, 255), [(60, 110, 170, 255)], 20)                # water
    for i in range(3):
        rect(t, 2 + i * 5, 4 + i * 4, 4, 1, (140, 190, 230, 255))
    out.append(t)
    out.append(noise_tile((28, 56, 110, 255), [(34, 66, 124, 255)], 30))         # deep_water
    out.append(noise_tile((206, 186, 130, 255), [(190, 170, 116, 255), (220, 200, 146, 255)], 40))  # sand
    out.append(noise_tile((140, 112, 74, 255), [(126, 100, 64, 255), (152, 124, 84, 255)], 40))     # path
    out.append(bricks((96, 72, 48, 255), (76, 56, 36, 255), (120, 92, 62, 255), True))              # earth_wall
    t = noise_tile((86, 66, 46, 255), [(76, 58, 40, 255), (96, 74, 52, 255)], 40)                   # earth_floor
    out.append(t)
    t = Image.new("RGBA", (T, T), (40, 30, 56, 255))                             # crystal
    for (x, y, h) in [(4, 4, 10), (8, 1, 13), (12, 6, 8)]:
        for i in range(h):
            w = max(1, min(3, (h - i) // 3 + 1))
            rect(t, x - w // 2, y + i, w, 1, (150, 120, 240, 255) if i % 3 else (220, 200, 255, 255))
    out.append(t)
    t = noise_tile((52, 60, 40, 255), [(140, 200, 60, 255), (110, 170, 50, 255)], 25)               # slime
    out.append(t)
    t = noise_tile((80, 60, 70, 255), [(110, 84, 96, 255), (64, 46, 56, 255)], 70)                  # fungus_wall
    rect(t, 0, 0, T, 3, (140, 110, 120, 255))
    out.append(t)
    t = Image.new("RGBA", (T, T), (160, 110, 30, 255))                           # wax_wall
    rect(t, 0, 0, T, 3, (220, 170, 70, 255))
    for x, y in [(0, 6), (8, 10), (4, 13)]:
        rect(t, x, y, 8, 1, (120, 80, 20, 255))
    out.append(t)
    out.append(noise_tile((230, 170, 50, 255), [(250, 200, 80, 255), (210, 150, 40, 255)], 30))     # honey
    t = noise_tile((104, 88, 66, 255), [(90, 74, 56, 255)], 20)                  # rail
    for y in range(1, T, 4):
        rect(t, 2, y, 12, 2, (110, 76, 46, 255))
    rect(t, 4, 0, 1, T, (170, 170, 180, 255)); rect(t, 11, 0, 1, T, (170, 170, 180, 255))
    out.append(t)
    t = Image.new("RGBA", (T, T), (128, 124, 116, 255))                          # ruin_floor
    rect(t, 0, 0, T, 1, (100, 96, 90, 255)); rect(t, 0, 0, 1, T, (100, 96, 90, 255))
    rect(t, 8, 0, 1, T, (100, 96, 90, 255)); rect(t, 0, 8, T, 1, (100, 96, 90, 255))
    for i in range(6):
        put(t, 3 + i, 10 + (i % 3), (80, 76, 70, 255))
    out.append(t)
    out.append(bricks((110, 106, 100, 255), (80, 76, 72, 255), (160, 156, 148, 255)))               # ruin_wall
    t = noise_tile((48, 96, 150, 255), [(60, 110, 170, 255)], 10)                # bridge
    for y in range(0, T, 3):
        rect(t, 1, y, 14, 2, (140, 100, 60, 255))
    rect(t, 0, 0, 1, T, (90, 60, 36, 255)); rect(t, 15, 0, 1, T, (90, 60, 36, 255))
    out.append(t)
    t = noise_tile((190, 220, 236, 255), [(220, 240, 250, 255), (170, 204, 224, 255)], 30)          # ice
    out.append(t)
    out.append(noise_tile((60, 60, 64, 255), [(48, 48, 52, 255), (76, 76, 80, 255)], 60))           # rock
    out.append(noise_tile((62, 88, 58, 255), [(76, 108, 66, 255), (52, 74, 50, 255)], 50))          # moss
    t = noise_tile((62, 88, 58, 255), [(76, 108, 66, 255)], 30)                  # mushroom
    for (x, y) in [(4, 6), (10, 10)]:
        rect(t, x, y + 2, 1, 3, (230, 220, 200, 255))
        rect(t, x - 2, y, 5, 2, (200, 60, 50, 255))
        put(t, x - 1, y, (250, 250, 250, 255))
    out.append(t)
    t = Image.new("RGBA", (T, T), (8, 8, 12, 255))                               # chasm
    rect(t, 0, 0, T, 2, (40, 36, 34, 255))
    out.append(t)
    return out + more_tiles()


def more_tiles():
    out = []
    t = noise_tile((104, 88, 66, 255), [(90, 74, 56, 255)], 20)                  # web
    for i in range(T):
        put(t, i, i, (230, 230, 230, 255)); put(t, T - 1 - i, i, (230, 230, 230, 255))
        put(t, 8, i, (200, 200, 200, 255)); put(t, i, 8, (200, 200, 200, 255))
    out.append(t)
    out.append(noise_tile((96, 110, 70, 255), [(140, 160, 90, 255), (200, 210, 160, 255)], 60))   # mold
    t = Image.new("RGBA", (T, T), (220, 180, 60, 255))                           # cheese_wall
    rect(t, 0, 0, T, 3, (250, 220, 110, 255))
    for (x, y, r) in [(4, 7, 2), (11, 11, 2), (12, 5, 1), (5, 13, 1)]:
        blob(t, x, y, r, (180, 140, 40, 255))
    out.append(t)
    t = Image.new("RGBA", (T, T), (90, 96, 104, 255))                            # piston
    rect(t, 1, 1, 14, 14, (130, 136, 146, 255)); rect(t, 3, 3, 10, 10, (90, 96, 104, 255))
    rect(t, 7, 0, 2, T, (200, 170, 40, 255))
    out.append(t)
    t = Image.new("RGBA", (T, T), (70, 78, 86, 255))                             # piston_slot
    rect(t, 1, 1, 14, 1, (40, 44, 50, 255)); rect(t, 1, 14, 14, 1, (40, 44, 50, 255))
    rect(t, 1, 1, 1, 14, (40, 44, 50, 255)); rect(t, 14, 1, 1, 14, (40, 44, 50, 255))
    out.append(t)
    t = noise_tile((70, 120, 56, 255), [(58, 104, 46, 255)], 30)                  # fence
    rect(t, 0, 6, T, 2, (150, 110, 70, 255)); rect(t, 0, 11, T, 2, (150, 110, 70, 255))
    for x in (2, 13):
        rect(t, x, 3, 2, 12, (120, 86, 52, 255))
    out.append(t)
    t = Image.new("RGBA", (T, T), (110, 80, 50, 255))                            # crops
    for x in range(1, T, 4):
        rect(t, x, 0, 2, T, (150, 170, 60, 255))
        for y in range(1, T, 3):
            put(t, x, y, (220, 200, 80, 255))
    out.append(t)
    t = Image.new("RGBA", (T, T), (150, 104, 62, 255))                           # wood_floor
    for y in range(0, T, 4):
        rect(t, 0, y, T, 1, (120, 82, 48, 255))
        rect(t, (y * 3) % T, y, 1, 4, (120, 82, 48, 255))
    out.append(t)
    out.append(bricks((180, 160, 130, 255), (140, 120, 96, 255), (120, 70, 50, 255)))               # house_wall
    t = noise_tile((70, 120, 56, 255), [(58, 104, 46, 255)], 20)                  # well
    blob(t, 8, 8, 7, (130, 130, 136, 255)); blob(t, 8, 8, 5, (30, 60, 110, 255)); blob(t, 7, 7, 1, (120, 170, 220, 255))
    out.append(t)
    t = Image.new("RGBA", (T, T), (110, 30, 40, 255))                            # carpet
    rect(t, 0, 0, T, 1, (200, 160, 60, 255)); rect(t, 0, 15, T, 1, (200, 160, 60, 255))
    for i in range(0, T, 4):
        put(t, i + 2, 8, (200, 160, 60, 255))
    out.append(t)
    t = Image.new("RGBA", (T, T), (40, 44, 60, 255))                             # pad
    blob(t, 8, 8, 7, (60, 120, 160, 255)); blob(t, 8, 8, 5, (40, 44, 60, 255)); blob(t, 8, 8, 2, (120, 220, 255, 255))
    out.append(t)
    t = Image.new("RGBA", (T, T), (150, 200, 220, 255))                          # glass
    rect(t, 0, 0, T, 1, (220, 240, 250, 255)); rect(t, 3, 3, 1, 6, (230, 245, 255, 255)); rect(t, 5, 3, 1, 3, (230, 245, 255, 255))
    out.append(t)
    out.append(noise_tile((230, 236, 244, 255), [(210, 220, 232, 255), (250, 250, 255, 255)], 40))  # snow
    t = noise_tile((170, 210, 230, 255), [(200, 230, 245, 255)], 30)             # frozen
    rect(t, 5, 4, 6, 7, (140, 100, 90, 255)); rect(t, 6, 3, 2, 2, (140, 100, 90, 255))
    rect(t, 1, 1, 14, 1, (235, 250, 255, 255))
    out.append(t)
    t = Image.new("RGBA", (T, T), (60, 66, 72, 255))                             # pipe
    rect(t, 0, 4, T, 8, (120, 130, 140, 255)); rect(t, 0, 5, T, 2, (170, 180, 190, 255))
    rect(t, 6, 3, 4, 10, (90, 96, 104, 255))
    out.append(t)
    return out + desert_factory_tiles()


def conveyor(direction):
    t = Image.new("RGBA", (T, T), (50, 52, 58, 255))
    rect(t, 1, 0, 14, T, (80, 82, 90, 255))
    for i in range(0, T, 4):
        rect(t, 2, i, 12, 1, (110, 112, 120, 255))
    # nuoli
    for k in range(4):
        rect(t, 8 - k, 5 + k, 1 + 2 * k, 1, (230, 190, 60, 255))
    if direction == "e":
        t = t.rotate(-90)
    elif direction == "s":
        t = t.rotate(180)
    elif direction == "w":
        t = t.rotate(90)
    return t


def desert_factory_tiles():
    out = []
    t = noise_tile((214, 180, 120, 255), [(200, 166, 108, 255), (226, 194, 134, 255)], 40)   # dune
    out.append(t)
    t = noise_tile((214, 180, 120, 255), [(200, 166, 108, 255)], 20)                         # dune_ridge
    for x in range(T):
        put(t, x, 6 + (x // 4) % 2, (186, 150, 96, 255)); put(t, x, 12 - (x // 5) % 2, (186, 150, 96, 255))
    out.append(t)
    out.append(noise_tile((236, 232, 222, 255), [(220, 216, 206, 255), (248, 246, 240, 255)], 40))   # salt
    t = Image.new("RGBA", (T, T), (176, 132, 90, 255))                                      # cracked_earth
    for (x, y, dx, dy, n) in [(0, 5, 1, 0, 7), (6, 5, 1, 1, 6), (3, 0, 0, 1, 5), (10, 2, 1, 0, 6), (2, 12, 1, 0, 9)]:
        for i in range(n):
            put(t, x + dx * i, y + dy * i, (120, 86, 56, 255))
    out.append(t)
    out.append(bricks((196, 150, 96, 255), (160, 118, 72, 255), (226, 184, 126, 255), True))         # sandstone
    for d in "nesw":
        out.append(conveyor(d))
    t = Image.new("RGBA", (T, T), (70, 72, 80, 255))                                        # hopper
    rect(t, 1, 1, 14, 14, (40, 40, 46, 255)); rect(t, 4, 4, 8, 8, (20, 20, 24, 255))
    rect(t, 1, 1, 14, 1, (230, 190, 60, 255))
    out.append(t)
    t = Image.new("RGBA", (T, T), (80, 60, 56, 255))                                        # smelter
    rect(t, 1, 3, 14, 12, (110, 80, 70, 255)); rect(t, 4, 7, 8, 5, (255, 140, 40, 255)); rect(t, 6, 8, 4, 3, (255, 220, 120, 255))
    out.append(t)
    out.append(noise_tile((70, 50, 44, 255), [(200, 80, 30, 255), (120, 60, 40, 255)], 30))   # slag
    t = noise_tile((220, 80, 20, 255), [(255, 160, 40, 255), (180, 40, 10, 255)], 60)         # lava
    out.append(t)
    t = Image.new("RGBA", (T, T), (24, 30, 36, 255))                                        # code_wall
    rect(t, 0, 0, T, 1, (50, 70, 60, 255))
    out.append(t)
    out.append(noise_tile((14, 18, 22, 255), [(20, 26, 30, 255)], 20))                     # code_floor
    t = Image.new("RGBA", (T, T), (60, 66, 72, 255))                                        # workbench
    rect(t, 0, 4, T, 8, (140, 100, 60, 255)); rect(t, 0, 4, T, 2, (170, 124, 76, 255))
    rect(t, 3, 1, 3, 3, (160, 160, 170, 255)); rect(t, 10, 2, 4, 2, (200, 120, 60, 255))
    out.append(t)
    t = Image.new("RGBA", (T, T), (40, 42, 48, 255))                                        # grate
    for i in range(0, T, 3):
        rect(t, i, 0, 1, T, (90, 92, 100, 255))
    out.append(t)
    t = bricks((70, 64, 70, 255), (50, 46, 50, 255), (100, 92, 100, 255), True)              # ore_vein
    for p in [(3, 6), (9, 9), (12, 5), (5, 12)]:
        rect(t, p[0], p[1], 2, 2, (180, 140, 255, 255))
    out.append(t)
    return out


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
