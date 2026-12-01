-- Huoneet ja käytävät rotLove-kirjaston generaattoreilla.
--   digger  huoneita ja käytäviä, jotka "kaivetaan" toisistaan
--   uniform huoneet tasaisesti, käytävät niiden välissä
--   rogue   klassinen Rogue: ruudukko huoneita
--   brogue  Broguen tyyliset ristin- ja pyöreät huoneet
local ROT = require("lib.rot")

local M = {
    description = "Huoneet ja käytävät (rotLove: Digger, Uniform, Rogue, Brogue)",
    params = {
        { "algorithm", "digger", "digger | uniform | rogue | brogue" },
        { "dugPercentage", 0.25, "digger/uniform: kaivettava osuus" },
        { "wall", "wall", "seinä" },
        { "floor", "floor", "lattia" },
        { "width", 80, "leveys" },
        { "height", 50, "korkeus" },
    },
    presets = {
        { name = "digger" },
        { name = "uniform", algorithm = "uniform", dugPercentage = 0.3 },
        { name = "rogue", algorithm = "rogue" },
        { name = "brogue", algorithm = "brogue", wall = "ruin_wall", floor = "ruin_floor" },
    },
}

local classes = { digger = "Digger", uniform = "Uniform", rogue = "Rogue", brogue = "Brogue" }

function M.generate(map, opts, rng, reserved)
    local isReserved = require("engine.mapgen").isReserved
    local Class = ROT.Map[classes[opts.algorithm]]
    assert(Class, "Unknown rooms algorithm: " .. tostring(opts.algorithm))
    local gen = Class:new(map.width, map.height, { dugPercentage = opts.dugPercentage })
    gen:create(function(x, y, value)
        local tx, ty = x - 1, y - 1 -- rotLove käyttää 1-pohjaisia koordinaatteja
        if not isReserved(reserved, tx, ty) and map:inBounds(tx, ty) then
            map:set(tx, ty, value == 1 and opts.wall or opts.floor)
        end
    end)
end

return M
