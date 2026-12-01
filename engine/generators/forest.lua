-- Metsä: puut kohinan mukaan, aukiot, joki ja polut.
--
--   1. Tiheyskenttä fraktaalikohinasta: siellä missä kohina on korkea, on
--      tiheää metsää, matalissa kohdissa aukioita.
--   2. Puut Poisson-levityksellä: tasainen mutta luonnollinen hajonta, ei
--      ruudukkoa. Tiheys säätää puiden välimatkaa.
--   3. Pensaat (estävät näkyvyyden, mutta läpi pääsee) ja kukat.
--   4. Joki: mutkitteleva satunnaiskävely reunasta reunaan, rannoilla hiekkaa.
--   5. Polut aukioiden välillä A*-haulla puiden välistä.
--   6. Lopuksi yhdistäminen: joen yli tulee silta.
local Grid = require("engine.grid")

local M = {
    description = "Metsä: puut kohinan ja Poisson-levityksen mukaan, aukiot, joki ja polut",
    params = {
        { "scale", 14, "kohinan mittakaava: isompi = isommat metsiköt ja aukiot" },
        { "density", 0.55, "puuston yleistiheys (0..1)" },
        { "clearing", 0.35, "kohinan raja, jonka alapuolella on aukiota (ytimen raja = 1 - density * 0.45)" },
        { "treeSpacing", 1.3, "puiden minimiväli tiheimmässä kohdassa (ruutuina)" },
        { "bushes", 0.06, "pensaiden määrä" },
        { "flowers", 0.05, "kukkien määrä aukioilla" },
        { "river", true, "tehdäänkö joki" },
        { "riverWidth", 1.5, "joen leveys (säde)" },
        { "riverWander", 0.35, "joen mutkaisuus" },
        { "paths", 4, "polkujen määrä aukioiden välillä" },
        { "carve", "path", "yhdistämisessä kaivettava ruutu" },
        { "carveOver", { water = "bridge", deep_water = "bridge" }, "mitä tulee veden kohdalle" },
        { "wall", "tree", "reunojen ruutu" },
        { "floor", "grass", "maa" },
        { "width", 80, "leveys" },
        { "height", 50, "korkeus" },
    },
    presets = {
        { name = "mixed" },
        { name = "dense", density = 0.8, clearing = 0.25, treeSpacing = 1.2, paths = 6 },
        { name = "glades", density = 0.4, clearing = 0.5, scale = 10, river = false },
        { name = "riverlands", riverWidth = 2.5, riverWander = 0.5, density = 0.45 },
    },
}

local function makeRiver(g, rng, opts, w, h)
    -- kulkee vasemmalta oikealle tai ylhäältä alas
    local horizontal = rng:random() < 0.5
    local x, y, a
    if horizontal then x, y, a = 0, h * (0.3 + rng:random() * 0.4), 0
    else x, y, a = w * (0.3 + rng:random() * 0.4), 0, math.pi / 2 end
    local base = a
    for _ = 1, (w + h) * 4 do
        a = a + (rng:random() - 0.5) * opts.riverWander
        a = base + math.max(-1.0, math.min(1.0, a - base)) -- ei käänny takaisin
        x, y = x + math.cos(a) * 0.5, y + math.sin(a) * 0.5
        local r = opts.riverWidth
        for yy = math.floor(y - r - 2), math.ceil(y + r + 2) do
            for xx = math.floor(x - r - 2), math.ceil(x + r + 2) do
                local d = math.sqrt((xx - x) ^ 2 + (yy - y) ^ 2)
                if d <= r * 0.5 then g:set(xx, yy, "deep_water")
                elseif d <= r then
                    if g:get(xx, yy) ~= "deep_water" then g:set(xx, yy, "water") end
                elseif d <= r + 1.2 then
                    local v = g:get(xx, yy)
                    if v ~= "water" and v ~= "deep_water" then g:set(xx, yy, "sand") end
                end
            end
        end
        if x < -3 or y < -3 or x > w + 3 or y > h + 3 then break end
    end
end

function M.generate(map, opts, rng, reserved)
    local w, h = map.width, map.height
    local noise = Grid.noise(w, h, rng, opts.scale, 4, 0.5)
    local g = Grid.new(w, h, opts.floor)

    -- Puut Poisson-levityksellä; hyväksytään paikan tiheyden mukaan
    local points = Grid.poisson(w, h, opts.treeSpacing, rng, function(x, y)
        local n = noise:get(math.floor(x), math.floor(y))
        if n < opts.clearing then return false end
        local t = (n - opts.clearing) / (1 - opts.clearing)
        return rng:random() < math.min(1, opts.density * (0.35 + 1.6 * t))
    end)
    for _, p in ipairs(points) do g:set(math.floor(p[1]), math.floor(p[2]), "tree") end

    -- Tiheän metsän ydin: korkeimman kohinan kohdat lähes umpeen
    local core = 1 - opts.density * 0.45
    g:each(function(x, y)
        if noise:get(x, y) > core and rng:random() < 0.8 then g:set(x, y, "tree") end
    end)

    -- Pensaat ja kukat
    g:each(function(x, y, v)
        if v == opts.floor then
            local n = noise:get(x, y)
            if n > opts.clearing and rng:random() < opts.bushes then g:set(x, y, "bush")
            elseif n <= opts.clearing and rng:random() < opts.flowers then g:set(x, y, "grass_alt") end
        end
    end)

    if opts.river then makeRiver(g, rng, opts, w, h) end

    -- Polut aukioiden välillä: valitaan aukioiden keskipisteitä ja kuljetaan A*:lla
    local clearings = {}
    for _, r in ipairs(noise:regions(function(v) return v < opts.clearing end)) do
        if #r >= 6 then
            local c = r[math.floor(#r / 2) + 1]
            table.insert(clearings, c)
        end
    end
    -- Hinta: puut kalliita, pensaat ja vesi melko kalliita, kohina tekee mutkia
    local wiggle = Grid.noise(w, h, rng, 4, 2, 0.5)
    local function cost(x, y)
        local v = g:get(x, y)
        if v == "deep_water" then return nil end
        local c = 1 + wiggle:get(x, y) * 4
        if v == "tree" then c = c + 25 elseif v == "bush" then c = c + 4
        elseif v == "water" then c = c + 12 elseif v == "path" or v == "bridge" then c = 0.3 end
        return c
    end
    for i = 1, math.min(opts.paths, #clearings - 1) do
        local a, b = clearings[i], clearings[i + 1]
        local route = Grid.cheapestPath(w, h, a[1], a[2], b[1], b[2], cost)
        for _, p in ipairs(route or {}) do
            local v = g:get(p[1], p[2])
            if v == "water" then g:set(p[1], p[2], "bridge")
            elseif v ~= "bridge" then g:set(p[1], p[2], "path") end
        end
    end

    g:border("tree")
    g:paint(map, reserved, function(v) return v end)
end

return M
