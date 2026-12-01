-- Metsä: liito-oravat (metsitysohjelma), käärmeet, päästäiset ja rotat.
return {
    name = "Forest",
    title = "THE FOREST",
    map = { generator = "forest", density = 0.6, paths = 5 },
    spawns = {
        { prefab = "flying_squirrel", count = 6, minDistance = 6 },
        { prefab = "snake", count = 3, minDistance = 12 },
        { prefab = "shrew", count = 6, minDistance = 8 },
        { prefab = "rat", count = 5, minDistance = 8 },
        { prefab = "cow", count = 2, minDistance = 14, on = { "grass" } },
    },
}
