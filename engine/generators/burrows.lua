-- Päästäisten tunnelit: satunnaiskävelijät kaivavat maata.
--
-- Jokainen kaivaja jatkaa samaan suuntaan, kääntyy välillä (turn) ja
-- voi haarautua uudeksi kaivajaksi (branch). Välillä se kaivaa pesäkammion
-- (chamber). Kaivaminen loppuu, kun haluttu osuus kartasta on kaivettu.
-- turn = 1 ja branch = 0 on klassinen "juoppo kävelijä", josta tulee
-- möhkälemäisiä luolia.
local Grid = require("engine.grid")

local M = {
    description = "Satunnaiskävelijät kaivavat tunneleita (päästäiset, juoppo kävelijä)",
    params = {
        { "diggers", 3, "aloittavien kaivajien määrä" },
        { "coverage", 0.30, "kaivetaan kunnes tämä osuus kartasta on lattiaa" },
        { "turn", 0.12, "kääntymisen todennäköisyys askeleella" },
        { "branch", 0.01, "haarautumisen todennäköisyys askeleella" },
        { "chamber", 0.004, "pesäkammion todennäköisyys askeleella" },
        { "chamberSize", 2.5, "pesäkammion säde" },
        { "radius", 0, "tunnelin säde (0 = yhden ruudun tunneli)" },
        { "maxDiggers", 40, "kaivajien enimmäismäärä" },
        { "wall", "earth_wall", "seinäruutu" },
        { "floor", "earth_floor", "lattiaruutu" },
        { "chamberFloor", "moss", "pesäkammion lattia" },
        { "width", 80, "leveys" },
        { "height", 50, "korkeus" },
    },
    presets = {
        { name = "shrew_tunnels" },
        { name = "drunkard", diggers = 1, turn = 1, branch = 0, chamber = 0, coverage = 0.4, wall = "rock", floor = "floor" },
        { name = "nests", diggers = 2, turn = 0.2, branch = 0.005, chamber = 0.02, chamberSize = 3.5, coverage = 0.35 },
        { name = "wide_tunnels", radius = 1, turn = 0.05, branch = 0.006, coverage = 0.4 },
    },
}

local DIRS = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }

function M.generate(map, opts, rng, reserved)
    local w, h = map.width, map.height
    local g = Grid.new(w, h, 0) -- 0 kallio, 1 tunneli, 2 kammio
    local target = math.floor(w * h * opts.coverage)
    local dug = 0
    local function dig(x, y, v)
        if x < 1 or y < 1 or x > w - 2 or y > h - 2 then return end
        local old = g:get(x, y)
        if old == 0 then dug = dug + 1 end
        if old < v then g:set(x, y, v) end
    end

    local diggers = {}
    for _ = 1, opts.diggers do
        local d = DIRS[rng:random(4)]
        table.insert(diggers, {
            x = rng:random(math.floor(w * 0.3), math.floor(w * 0.7)),
            y = rng:random(math.floor(h * 0.3), math.floor(h * 0.7)),
            dx = d[1], dy = d[2],
        })
    end

    local guard = 0
    while dug < target and guard < 400000 do
        guard = guard + 1
        local i = rng:random(#diggers)
        local d = diggers[i]
        if rng:random() < opts.turn then
            local nd = DIRS[rng:random(4)]
            d.dx, d.dy = nd[1], nd[2]
        end
        local nx, ny = d.x + d.dx, d.y + d.dy
        if nx < 2 or ny < 2 or nx > w - 3 or ny > h - 3 then
            d.dx, d.dy = -d.dx, -d.dy -- reuna: käänny ympäri
        else
            d.x, d.y = nx, ny
            if opts.radius > 0 then
                for oy = -opts.radius, opts.radius do
                    for ox = -opts.radius, opts.radius do dig(d.x + ox, d.y + oy, 1) end
                end
            else
                dig(d.x, d.y, 1)
            end
            if rng:random() < opts.chamber then
                local r = opts.chamberSize * (0.7 + rng:random() * 0.6)
                for y = math.floor(d.y - r), math.ceil(d.y + r) do
                    for x = math.floor(d.x - r), math.ceil(d.x + r) do
                        if ((x - d.x) / r) ^ 2 + ((y - d.y) / (r * 0.75)) ^ 2 <= 1 then dig(x, y, 2) end
                    end
                end
            end
            if rng:random() < opts.branch and #diggers < opts.maxDiggers then
                local nd = DIRS[rng:random(4)]
                table.insert(diggers, { x = d.x, y = d.y, dx = nd[1], dy = nd[2] })
            end
        end
    end

    g:paint(map, reserved, function(v)
        if v == 0 then return opts.wall end
        if v == 2 then return opts.chamberFloor end
        return opts.floor
    end)
end

return M
