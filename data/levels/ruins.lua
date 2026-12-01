-- Rauniokaupunki metsän keskellä: hologrammit, roskienkerääjä, velho ja
-- jossain kaiutinosa (kaiutintehtävä).
return {
    name = "Ruined city",
    title = "THE RUINED CITY",
    map = { generator = "composite", wall = "tree", floor = "path", width = 90, height = 56, parts = {
        { generator = "forest", river = false, density = 0.5 },
        { generator = "ruins", rect = { 10, 6, 70, 44 }, overgrowth = 0.5 },
    } },
    collectorFloor = "ruin_floor",
    spawns = {
        { prefab = "ghost", count = 4, minDistance = 8, on = { "ruin_floor" },
          props = { lines = { "WELCOME TO NEW HOPE CITY. POPULATION: GROWING.", "THE TRAM ARRIVES IN 3 MINUTES.",
                              "PLEASE ENJOY THE MORNING ANTHEM AT 06:00.", "LOST CHILDREN WILL BE RETURNED TO THE INFORMATION DESK." } } },
        { prefab = "garbage_collector", count = 1, minDistance = 15 },
        { prefab = "wizard", count = 1, minDistance = 12 },
        { prefab = "rat", count = 12, minDistance = 8 },
        { prefab = "part", count = 1, minDistance = 25, on = { "ruin_floor" } },
        { prefab = "weapon_nailgun", count = 1, minDistance = 20, on = { "ruin_floor" } },
        { prefab = "speaker", count = 3, minDistance = 10, on = { "ruin_floor" } },
    },
}
