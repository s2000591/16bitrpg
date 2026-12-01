-- Kristalliluola: soluautomaattiluolan seiniin kasvaa kristalleja
-- diffuusiorajoitteisella kasautumisella (DLA).
--
-- DLA: hiukkaset vaeltavat satunnaisesti, kunnes osuvat kristalliin, ja
-- tarttuvat siihen. Kärjet ottavat vastaan eniten hiukkasia, joten syntyy
-- haarautuvia, lumihiutalemaisia muotoja kuten oikeissa mineraaleissa
-- (dendriitit). Kristallit ovat läpinäkyviä mutta kiinteitä: niiden läpi
-- näkee muttei kulje.
--
-- Tarinassa mineraaleja keräävät eliöt kasvattavat resonoivia kristalleja.
local Grid = require("engine.grid")
local cave = require("engine.generators.cave")

local M = {
    description = "Kristalliluola: luolan seinistä kasvaa haarautuvia kristalleja (DLA)",
    params = {
        { "fill", 0.43, "luolan alkutäyttö" },
        { "iterations", 5, "luolan soluautomaattikierrokset" },
        { "rule", "B5678/S45678", "luolan sääntö" },
        { "seeds", 10, "kristallien siemenet seinissä" },
        { "particles", 450, "hiukkasten määrä (kristallin koko)" },
        { "stickiness", 0.5, "tarttumisen todennäköisyys" },
        { "branching", 0.15, "todennäköisyys tarttua myös vinosti (isompi = tuuheampi)" },
        { "launchRadius", 10, "hiukkaset lähtevät tämän säteen päästä kristallista" },
        { "glowChance", 0.2, "todennäköisyys hehkulattialle kristallin vieressä" },
        { "wall", "rock", "luolan seinä" },
        { "floor", "floor", "lattia" },
        { "crystal", "crystal", "kristalli" },
        { "glow", "ice", "kristallien ympärillä oleva lattia" },
        { "width", 80, "leveys" },
        { "height", 50, "korkeus" },
    },
    presets = {
        { name = "geode" },
        { name = "dendrites", stickiness = 0.3, branching = 0.05, particles = 700, seeds = 6 },
        { name = "crystal_forest", seeds = 28, particles = 1000, branching = 0.3, fill = 0.4 },
    },
}

function M.generate(map, opts, rng, reserved)
    local w, h = map.width, map.height
    local walls = cave.carve(w, h, rng, {
        fill = opts.fill, rule = opts.rule, iterations = opts.iterations, smooth = 1,
        minWallSize = 8, minFloorSize = 30,
    })
    local crystal = Grid.new(w, h, false)
    local list = {}

    -- Siemenet seinien vieressä oleville lattiaruuduille
    local edge = {}
    walls:each(function(x, y, wall)
        if not wall and walls:neighbors(x, y, true, Grid.DIRS4, true) > 0 then table.insert(edge, { x, y }) end
    end)
    local clusters = {}
    for _ = 1, math.min(opts.seeds, #edge) do
        local e = table.remove(edge, rng:random(#edge))
        crystal:set(e[1], e[2], true)
        table.insert(clusters, { e })
    end

    -- Tarttuminen: suoraan viereen aina, vinosti vain joskus. Ohuet oksat syntyvät,
    -- kun tarttuminen sivuttain on harvinaista.
    local function touchesCrystal(x, y, diagonalOk)
        for _, d in ipairs(Grid.DIRS4) do
            if crystal:get(x + d[1], y + d[2]) then return true end
        end
        if diagonalOk then
            for _, d in ipairs({ { 1, 1 }, { -1, 1 }, { 1, -1 }, { -1, -1 } }) do
                if crystal:get(x + d[1], y + d[2]) then return true end
            end
        end
        return false
    end
    local function crystalNeighbors(x, y)
        return crystal:neighbors(x, y, true, Grid.MOORE, false)
    end

    -- Siemenet kasvavat vuorotellen, jotta kaikki kristallit saavat yhtä paljon
    local stuck = 0
    for n = 1, opts.particles * 3 do
        if stuck >= opts.particles or #clusters == 0 then break end
        local list = clusters[(n - 1) % #clusters + 1]
        -- lähtöpiste kristallin läheltä
        local c = list[rng:random(#list)]
        local a = rng:random() * math.pi * 2
        local x = math.floor(c[1] + math.cos(a) * opts.launchRadius)
        local y = math.floor(c[2] + math.sin(a) * opts.launchRadius)
        if walls:get(x, y, true) == false and not crystal:get(x, y) then
            for _ = 1, 400 do
                local d = Grid.DIRS4[rng:random(4)]
                local nx, ny = x + d[1], y + d[2]
                if walls:get(nx, ny, true) == false and not crystal:get(nx, ny) then x, y = nx, ny end
                -- ei tartuta kohtaan, jossa on jo monta kristallinaapuria (pitää oksat ohuina)
                if touchesCrystal(x, y, rng:random() < opts.branching) and crystalNeighbors(x, y) <= 2
                    and rng:random() < opts.stickiness then
                    crystal:set(x, y, true)
                    table.insert(list, { x, y })
                    stuck = stuck + 1
                    break
                end
            end
        end
    end

    walls:paint(map, reserved, function(wall, x, y)
        if wall then return opts.wall end
        if crystal:get(x, y) then return opts.crystal end
        if touchesCrystal(x, y, true) and rng:random() < opts.glowChance then return opts.glow end
        return opts.floor
    end)
end

return M
