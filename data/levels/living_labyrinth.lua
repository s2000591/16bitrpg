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
    onLoad = function(level)
        local p = level.player
        local map = level.map
        local tx, ty = map:toTile(p.pos.x, p.pos.y)
        for r = 2, 6 do
            for _, d in ipairs({ { r, 0 }, { 0, r }, { -r, 0 }, { 0, -r } }) do
                if not map:isSolid(tx + d[1], ty + d[2]) then
                    local x, y = map:tileCenter(tx + d[1], ty + d[2])
                    level:spawn("rule_terminal", x, y)
                    return
                end
            end
        end
    end,
}
