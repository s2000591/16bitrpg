-- Pensaslabyrintti: pyöreä labyrintti metsän keskellä. Keskellä lehmä.
return {
    name = "Hedge maze",
    title = "THE HEDGE MAZE",
    map = { generator = "composite", preset = "maze_in_forest", wall = "tree", floor = "path", parts = {
        { generator = "forest", density = 0.7, river = false },
        { generator = "circular", rect = { 22, 7, 37, 37 }, rings = 6, wall = "tree", floor = "grass", centerFloor = "sand", braid = 0.05 },
    }, width = 80, height = 50 },
    playerStart = nil,
    onLoad = function(level)
        local x, y = level.map:tileCenter(40, 25)
        level:spawn("cow", x, y)
        level:spawn("sign", x + 20, y, { interact = { text = "THE COW AT THE CENTRE OF THE MAZE. NOBODY KNOWS HOW IT GOT THERE.", prompt = "Read" } })
    end,
    spawns = { { prefab = "flying_squirrel", count = 4 }, { prefab = "snake", count = 2, minDistance = 12 } },
}
