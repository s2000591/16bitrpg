"""Tekee käsin suunnitellut Tiled-kartat (.tmj) tekstikuvista.

Ajo: python tools/make_maps.py
Kartat voi tämän jälkeen avata ja muokata Tiledissä. Huom: ajo kirjoittaa
kartat uudelleen, joten Tiledissä tehdyt muutokset kannattaa tehdä tähän
skriptiin tai lopettaa skriptin käyttö kyseiselle kartalle.
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TS = json.load(open(ROOT / "assets/tiles/tileset.tsj"))
GID = {}
for t in TS["tiles"]:
    for p in t["properties"]:
        if p["name"] == "name":
            GID[p["value"]] = t["id"] + 1


def prop(name, value):
    kind = "bool" if isinstance(value, bool) else "int" if isinstance(value, int) else "string"
    return {"name": name, "type": kind, "value": value}


def write_map(path, rows, legend, objects, props=None):
    h, w = len(rows), len(rows[0])
    for r in rows:
        assert len(r) == w, (path, r, len(r), w)
    data = [GID[legend[c]] for r in rows for c in r]
    objs = []
    for i, o in enumerate(objects, 1):
        x, y = o["at"]
        objs.append({
            "id": i, "name": o.get("name", ""), "type": o["type"], "point": True,
            "x": (x + 0.5) * 16, "y": (y + 0.5) * 16, "width": 0, "height": 0, "rotation": 0, "visible": True,
            "properties": [prop(k, v) for k, v in o.get("props", {}).items()],
        })
    tmj = {
        "compressionlevel": -1, "height": h, "width": w, "infinite": False, "orientation": "orthogonal",
        "renderorder": "right-down", "tiledversion": "1.10.2", "tileheight": 16, "tilewidth": 16,
        "type": "map", "version": "1.10", "nextlayerid": 3, "nextobjectid": len(objs) + 1,
        "properties": [prop(k, v) for k, v in (props or {}).items()],
        "tilesets": [{"firstgid": 1, "source": "../../assets/tiles/tileset.tsj"}],
        "layers": [
            {"id": 1, "name": "ground", "type": "tilelayer", "width": w, "height": h, "x": 0, "y": 0,
             "opacity": 1, "visible": True, "data": data},
            {"id": 2, "name": "objects", "type": "objectgroup", "draworder": "topdown", "opacity": 1,
             "visible": True, "x": 0, "y": 0, "objects": objs},
        ],
    }
    out = ROOT / path
    out.parent.mkdir(parents=True, exist_ok=True)
    with open(out, "w") as f:
        json.dump(tmj, f)
    print("wrote", path, w, "x", h, len(objs), "objects")


# --- Teleporttihuone --------------------------------------------------------

HUB_DESTINATIONS = [
    ("village", "Village"), ("labyrinth_test", "Minotaur labyrinth"), ("living_labyrinth", "Living labyrinth"),
    ("forest", "Forest"), ("chicken_farm", "Chicken farm"), ("hedge_maze", "Hedge maze"),
    ("ruins", "Ruined city"), ("pumping_station", "Pumping station (rhythm)"),
    ("crystal_cave", "Crystal cave (dark)"), ("slime_cave", "Slime mould network (dark)"),
    ("ant_nest", "Ant nest"), ("hive", "Hive"), ("cheese_cave", "Cheese cave"),
    ("gene_bank", "Gene bank (ice)"), ("dark_mine", "Old mine (dark)"), ("derelict_station", "Derelict station (WFC)"),
    ("puzzle_lab", "Puzzle lab"), ("generator_zoo", "Generator zoo"),
    ("desert", "Desert edge"), ("ore_plant", "Ore processing plant"), ("code_archaeology", "Code archaeology"),
    ("food_web", "Food web meadow"), ("program_lab", "Programming lab"), ("audio_canyon", "Audio canyon (map = song)"),
]


def hub():
    W, H = 41, 25
    rows = []
    for y in range(H):
        r = ""
        for x in range(W):
            if x in (0, W - 1) or y in (0, H - 1):
                r += "#"
            elif 18 <= x <= 22 or 11 <= y <= 13:
                r += "c"   # matto keskelle
            else:
                r += "."
        rows.append(r)
    objects = []
    # kaksi riviä teleportteja ylä- ja alaosaan
    top = HUB_DESTINATIONS[:12]
    bottom = HUB_DESTINATIONS[12:]
    for row, (y, dests) in enumerate([(4, top), (20, bottom)]):
        for i, (level, title) in enumerate(dests):
            x = 3 + i * 3
            x = min(W - 3, x)
            rows[y] = rows[y][:x] + "o" + rows[y][x + 1:]
            objects.append({"type": "teleporter", "at": (x, y),
                            "props": {"interact.level": level, "interact.prompt": "Teleport: " + title}})
            sy = y + (2 if row == 0 else -2)
            objects.append({"type": "sign", "at": (x, sy),
                            "props": {"interact.text": "DESTINATION: " + title.upper(), "interact.prompt": "Read: " + title}})
    # opas, harjoituspääte ja -konsoli
    objects.append({"type": "ghost", "at": (20, 9), "props": {"interact.dialogue": "hub_guide", "displayName": "Station guide"}})
    objects.append({"type": "terminal", "at": (14, 12), "props": {"interact.puzzle": "blinker", "interact.channel": "hub_terminal"}})
    objects.append({"type": "console", "at": (26, 12), "props": {"interact.code": "1,2,3", "interact.channel": "hub_console"}})
    objects.append({"type": "sign", "at": (14, 14), "props": {"interact.text": "AUTOMATON TERMINAL. SET THE SEED CELLS, PRESS SPACE TO RUN THE RULE. MAKE THE YELLOW CELLS LIVE.", "interact.prompt": "Read"}})
    objects.append({"type": "sign", "at": (26, 14), "props": {"interact.text": "CONTROL CONSOLE TEST. CODE: 1-2-3. USE NOTES 1-5 (OR ARROWS + E), SPACE TO SEND. YOUR BUZZER: KEY M.", "interact.prompt": "Read"}})
    objects.append({"type": "player_start", "at": (20, 16)})
    write_map("data/maps/hub.tmj", rows, {"#": "metal_wall", ".": "metal_floor", "c": "carpet", "o": "pad"}, objects,
              {"description": "Teleport hub"})


# --- Puzzle-laboratorio -----------------------------------------------------

def puzzle_lab():
    rows = [
        "###################################################",
        "#.......#.......#.......#.......#.......#.........#",
        "#.......#.......#.......#.......#.......#.........#",
        "#.......#.......#.......#.......#.......#.........#",
        "#.......D.......D.......D.......D.......D.........#",
        "#.......#.......#.......#.......#.......#.........#",
        "#.......#.......#.......#.......#.......#.........#",
        "#.......#.......#.......#.......#.......#.........#",
        "###################################################",
    ]
    rows = [r.replace("D", ".") for r in rows]  # ovikohdissa lattia, ovi on olento
    objects = [
        {"type": "player_start", "at": (2, 4)},
        # Huone 1: laatikko painelaatalle
        {"type": "sign", "at": (2, 2), "props": {"interact.text": "ROOM 1: WEIGHT OPENS THE DOOR. CRATES ARE HEAVY. ROBOTS ARE TOO, BUT THEY CANNOT BE IN TWO PLACES.", "interact.prompt": "Read"}},
        {"type": "crate", "at": (4, 3)},
        {"type": "plate", "at": (5, 6), "props": {"plate.channel": "r1"}},
        {"type": "door", "at": (8, 4), "props": {"door.requires": "r1"}},
        # Huone 2: kaksi vipua (molemmat)
        {"type": "sign", "at": (10, 2), "props": {"interact.text": "ROOM 2: BOTH LEVERS. LOGIC: AND.", "interact.prompt": "Read"}},
        {"type": "lever", "at": (11, 6), "props": {"lever.channel": "r2a"}},
        {"type": "lever", "at": (14, 2), "props": {"lever.channel": "r2b"}},
        {"type": "door", "at": (16, 4), "props": {"door.requires": "r2a,r2b"}},
        # Huone 3: melodiakonsoli
        {"type": "sign", "at": (18, 2), "props": {"interact.text": "ROOM 3: THE DOOR LISTENS. CODE ON FILE: 2-1-3.", "interact.prompt": "Read"}},
        {"type": "console", "at": (21, 6), "props": {"interact.code": "2,1,3", "interact.channel": "r3"}},
        {"type": "door", "at": (24, 4), "props": {"door.requires": "r3"}},
        # Huone 4: soluautomaatti
        {"type": "sign", "at": (26, 2), "props": {"interact.text": "ROOM 4: GROW THE PATTERN. RULE B3/S23 (LIFE). A GLIDER WALKS.", "interact.prompt": "Read"}},
        {"type": "terminal", "at": (29, 6), "props": {"interact.puzzle": "glider", "interact.channel": "r4"}},
        {"type": "door", "at": (32, 4), "props": {"door.requires": "r4"}},
        # Huone 5: kaksi laatikkoa ja vipu, joka sulkee (invert)
        {"type": "sign", "at": (34, 2), "props": {"interact.text": "ROOM 5: TWO PLATES AND A LEVER THAT IS ALREADY ON. DO NOT TOUCH WHAT WORKS.", "interact.prompt": "Read"}},
        {"type": "crate", "at": (35, 4)},
        {"type": "crate", "at": (37, 5)},
        {"type": "plate", "at": (34, 6), "props": {"plate.channel": "r5a"}},
        {"type": "plate", "at": (38, 2), "props": {"plate.channel": "r5b"}},
        {"type": "lever", "at": (38, 6), "props": {"lever.channel": "r5lock", "lever.on": True}},
        {"type": "door", "at": (40, 4), "props": {"door.requires": "r5a,r5b,r5lock", "door.mode": "all"}},
        # Palkinto
        {"type": "sign", "at": (44, 2), "props": {"interact.text": "LAB COMPLETE. YOUR LOGIC CIRCUITS ARE ADEQUATE.", "interact.prompt": "Read"}},
        {"type": "nut", "at": (46, 4)}, {"type": "nut", "at": (47, 5)}, {"type": "egg", "at": (45, 6)},
    ]
    write_map("data/maps/puzzle_lab.tmj", rows, {"#": "metal_wall", ".": "metal_floor"}, objects,
              {"description": "Puzzle lab: plates, levers, console, automaton terminal, NOT logic"})


if __name__ == "__main__":
    hub()
    puzzle_lab()
