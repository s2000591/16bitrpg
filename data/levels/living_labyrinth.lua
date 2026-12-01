-- Elävä labyrintti: Maze-sääntö (B3/S12345) pyörii pelin aikana. Rakentajat
-- ovat menettäneet rytminsä, ja seinät kasvavat ja sortuvat silmien edessä.
-- Sieniseinät voi lyödä rikki.
return {
    name = "Living labyrinth",
    title = "THE LIVING LABYRINTH",
    map = { generator = "life", rule = "B3/S12345", seedArea = 1, fill = 0.35, generations = 40,
            wall = "fungus_wall", floor = "slime", width = 60, height = 40 },
    simulations = {
        { type = "living_maze", rule = "B3/S12345", period = 1.4, wall = "fungus_wall", floor = "slime", changeChance = 0.35 },
    },
    fov = { radius = 10 },
    spawns = {
        { prefab = "rat", count = 10, minDistance = 6 },
        { prefab = "builder", count = 4, minDistance = 8 },
    },
    builderWall = "fungus_wall",
}
