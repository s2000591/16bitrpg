-- Muurahaispesä poikkileikkauksena: pinta ylhäällä, kammiot syvyydessä.
--
-- Oikeiden muurahaispesien valukset (kuuluisat alumiinivalut) näyttävät
-- tältä: pystysuoria kuiluja ja niiden varrella litteitä, vaakasuoria
-- kammioita. Kammiot sijoitetaan Poisson-levityksellä, kukin yhdistetään
-- lähimpään yläpuolella olevaan kammioon mutkittelevalla tunnelilla
-- (painotettu reitinhaku), ja pinnalle on suuaukot.
--
-- Erikoiskammiot: syvimmällä kuningattaren kammio, sienitarhat ja
-- ruokavarastot. Tarinassa muurahaispesä on järjestelmän tietokone.
local Grid = require("engine.grid")

local M = {
    description = "Muurahaispesä poikkileikkauksena: kuilut, litteät kammiot, kuningattaren kammio",
    params = {
        { "surface", 5, "pinnan korkeus ruutuina" },
        { "chamberSpacing", 9, "kammioiden välimatka" },
        { "chamberWidth", 4, "kammion puolileveys" },
        { "chamberHeight", 1.6, "kammion puolikorkeus" },
        { "entrances", 3, "suuaukkoja pinnalle" },
        { "extraTunnels", 0.25, "ylimääräisten tunneleiden osuus (silmukat)" },
        { "gardens", 0.25, "sienitarhakammioiden osuus" },
        { "stores", 0.15, "ruokavarastojen osuus" },
        { "ants", 0, "muurahaisia pesän suulle (olentoina)" },
        { "wall", "earth_wall", "maa" },
        { "floor", "earth_floor", "tunneli" },
        { "surfaceTile", "grass", "pinta" },
        { "width", 80, "leveys" },
        { "height", 50, "korkeus" },
    },
    presets = {
        { name = "colony" },
        { name = "deep", chamberSpacing = 7, entrances = 2, chamberWidth = 3, extraTunnels = 0.4 },
        { name = "sprawling", chamberSpacing = 12, chamberWidth = 6, chamberHeight = 2.2 },
    },
}

function M.generate(map, opts, rng, reserved)
    local w, h = map.width, map.height
    local g = Grid.new(w, h, "wall")
    for y = 0, opts.surface - 1 do
        for x = 0, w - 1 do g:set(x, y, "surface") end
    end

    -- Kammiot
    local top = opts.surface + 4
    local pts = Grid.poisson(w - 12, h - top - 4, opts.chamberSpacing, rng)
    local chambers = {}
    for _, p in ipairs(pts) do
        table.insert(chambers, { x = p[1] + 6, y = p[2] + top, kind = "plain" })
    end
    table.sort(chambers, function(a, b) return a.y < b.y end)
    if #chambers == 0 then return end
    chambers[#chambers].kind = "queen"
    for i = 1, #chambers - 1 do
        local r = rng:random()
        if r < opts.gardens then chambers[i].kind = "garden"
        elseif r < opts.gardens + opts.stores then chambers[i].kind = "store" end
    end

    -- Tunnelien hinta: kohina tekee mutkia, ja pystysuunta on halvempaa
    local wiggle = Grid.noise(w, h, rng, 5, 2, 0.5)
    local lastY
    local function cost(x, y)
        if y < opts.surface then return nil end
        local c = 1 + wiggle:get(x, y) * 5
        if g:get(x, y) ~= "wall" then c = 0.4 end
        return c
    end
    local function tunnel(a, b)
        local route = Grid.cheapestPath(w, h, math.floor(a.x), math.floor(a.y), math.floor(b.x), math.floor(b.y), cost)
        for _, p in ipairs(route or {}) do
            if g:get(p[1], p[2]) == "wall" then g:set(p[1], p[2], "tunnel") end
        end
    end

    -- Suuaukot: pinnalta ylimpiin kammioihin
    local entrances = {}
    for i = 1, math.min(opts.entrances, #chambers) do
        local c = chambers[i]
        local ex = math.max(2, math.min(w - 3, c.x + rng:random(-6, 6)))
        table.insert(entrances, ex)
        tunnel({ x = ex, y = opts.surface - 1 }, c)
    end
    -- Jokainen kammio lähimpään yläpuolella olevaan
    for i = 2, #chambers do
        local c, best, bd = chambers[i], nil, math.huge
        for j = 1, i - 1 do
            local o = chambers[j]
            local d = (o.x - c.x) ^ 2 + (o.y - c.y) ^ 2
            if o.y < c.y and d < bd then best, bd = o, d end
        end
        tunnel(c, best or chambers[1])
        if rng:random() < opts.extraTunnels and i > 2 then
            tunnel(c, chambers[rng:random(1, i - 1)])
        end
    end

    -- Kammiot litteinä ellipseinä (kuningattaren isompi)
    for _, c in ipairs(chambers) do
        local rw, rh = opts.chamberWidth, opts.chamberHeight
        if c.kind == "queen" then rw, rh = rw * 1.6, rh * 1.6 end
        rw = rw * (0.8 + rng:random() * 0.5)
        g:ellipse(c.x, c.y, rw, rh, c.kind)
    end

    local tiles = {
        wall = opts.wall, tunnel = opts.floor, plain = opts.floor, surface = opts.surfaceTile,
        garden = "mushroom", store = "honey", queen = "moss",
    }
    g:paint(map, reserved, function(v) return tiles[v] end)
    for x = 0, w - 1 do map:set(x, h - 1, opts.wall) end
    for y = 0, h - 1 do map:set(0, y, opts.wall); map:set(w - 1, y, opts.wall) end
    for x = 0, w - 1 do map:set(x, 0, "tree") end

    -- Olennot: pesän suu ensimmäiselle suuaukolle, ruoka varastokammioihin
    -- ja pinnalle, muurahaiset pesän suulle, pelaaja pinnalle
    local ts = map.tileSize
    local objects = {}
    local function obj(t, x, y) table.insert(objects, { type = t, x = (x + 0.5) * ts, y = (y + 0.5) * ts }) end
    local hillX = entrances[1] or math.floor(w / 2)
    obj("ant_hill", hillX, opts.surface - 1)
    obj("player_start", math.floor(w / 2), 2)
    for _, c in ipairs(chambers) do
        if c.kind == "store" then obj("food_source", c.x, c.y) end
    end
    for _ = 1, 3 do obj("food_source", rng:random(3, w - 4), rng:random(1, opts.surface - 2)) end
    for _ = 1, opts.ants or 0 do obj("ant", hillX + rng:random(-2, 2), opts.surface - 2) end
    return objects
end

return M
