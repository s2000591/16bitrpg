-- Aavikko: dyynimadot (älä liiku niiden lähellä), skarabeet malmipalloineen,
-- hiekkakivimesojen malmisuonet (pora!), keidas ja labyrintin suu.
return {
    name = "Desert",
    title = "THE DESERT EDGE",
    map = { generator = "desert" },
    music = { bpm = 92, scale = "phrygian", root = 98 },
    spawns = {
        { prefab = "dune_worm", count = 3, minDistance = 20 },
        { prefab = "scarab", count = 5, minDistance = 10 },
        { prefab = "ore_ball", count = 4, minDistance = 10 },
        { prefab = "rat", count = 4, minDistance = 10, on = { "grass", "cracked_earth" } },
    },
}
