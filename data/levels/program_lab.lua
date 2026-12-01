-- Ohjelmointilaboratorio: apurobotit tekevät, mitä niille kirjoittaa.
-- Esim. WHEN SEE ORE -> COLLECT ORE, WHEN ALWAYS -> BRING ORE TO ME.
-- Tai: WHEN SEE RUBBLE -> REPAIR WALL. Tai: WHEN FACING SOFT WALL -> DIG.
local Grid = require("engine.grid")

return {
    name = "Programming lab",
    title = "THE PROGRAMMING LAB",
    music = { bpm = 116, scale = "dorian", root = 110 },
    map = {
        generator = "custom", wall = "metal_wall", floor = "metal_floor", width = 44, height = 28,
        build = function(map, opts, rng)
            local g = Grid.new(map.width, map.height, "metal_floor")
            g:border("metal_wall")
            -- pehmeitä seiniä (kaivettavia) ja soraa korjattavaksi
            for _ = 1, 10 do
                local x, y = rng:random(8, map.width - 6), rng:random(3, map.height - 4)
                local horizontal = rng:random() < 0.5
                for i = 0, rng:random(3, 7) do
                    local tx, ty = horizontal and x + i or x, horizontal and y or y + i
                    if tx < map.width - 2 and ty < map.height - 2 then g:set(tx, ty, rng:random() < 0.3 and "rubble" or "wall") end
                end
            end
            g:rect(1, 1, 7, map.height - 2, "metal_floor")
            g:paint(map, {}, function(v) return v end)
            local ts = map.tileSize
            local objects = {}
            local function obj(t, tx, ty, props) table.insert(objects, { type = t, x = (tx + 0.5) * ts, y = (ty + 0.5) * ts, props = props or {} }) end
            obj("player_start", 3, 14)
            obj("program_terminal", 4, 10)
            obj("sign", 2, 10, { interact = { text = "HELPER BOTS DO WHAT YOU WRITE. THREE RULES, FIRST MATCH WINS. TRY: SEE ORE -> COLLECT, ALWAYS -> BRING ORE TO ME.", prompt = "Read" } })
            for i = 1, 3 do obj("helperbot", 5, 13 + i) end
            for _ = 1, 10 do obj("ore", rng:random(10, map.width - 3), rng:random(2, map.height - 3)) end
            return objects
        end,
    },
    spawns = { { prefab = "rat", count = 8, minDistance = 10 } },
}
