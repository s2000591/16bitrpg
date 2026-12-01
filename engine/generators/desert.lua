-- Aavikko: dyynit, hiekkakivimesat malmisuonineen, kuivunut joenuoma,
-- suolatasangot ja keidas. Reunalla labyrintin suu (STORY.md: "A labyrinth
-- mouth at the edge of the desert is known, but nobody goes in").
--
--   * dyynit: kohinan ääriviivat (dune_ridge) tuulen suuntaan venytettyinä
--   * mesat: korkein kohina -> hiekkakivi, jonka sisällä malmisuonia
--   * joenuoma: mutkitteleva halkeillut maa (cracked_earth)
--   * suola: matalin kohina kuivuneiden järvien pohjilla
--   * keidas: vettä, ruohoa ja puita (tai kangastus)
local Grid = require("engine.grid")

local M = {
    description = "Aavikko: dyynit, hiekkakivimesat malmisuonineen, joenuoma, suola, keidas, labyrintin suu",
    params = {
        { "scale", 14, "maaston mittakaava" },
        { "mesas", 0.78, "kohinan raja, jonka yläpuolella on hiekkakiveä (pienempi = enemmän)" },
        { "ore", 0.12, "malmisuonien osuus mesojen reunoilla" },
        { "salt", 0.18, "kohinan raja, jonka alapuolella on suolaa" },
        { "wind", 1.6, "tuulen venytys (dyynit pitkittyvät vaakasuunnassa)" },
        { "riverbed", true, "kuivunut joenuoma" },
        { "oasis", true, "keidas" },
        { "labyrinthMouth", true, "labyrintin suu reunalla (teleportti labyrinttiin)" },
        { "wall", "sandstone", "reunat ja mesat" },
        { "floor", "dune", "hiekka" },
        { "width", 90, "leveys" },
        { "height", 56, "korkeus" },
    },
    presets = {
        { name = "dunes" },
        { name = "badlands", mesas = 0.62, ore = 0.2, salt = 0.1 },
        { name = "salt_flats", salt = 0.4, mesas = 0.88, oasis = false },
    },
}

function M.generate(map, opts, rng, reserved)
    local w, h = map.width, map.height
    local g = Grid.new(w, h, "dune")
    local sx, sy = rng:random() * 1000, rng:random() * 1000
    local height = Grid.new(w, h, 0)
    local lo, hi = math.huge, -math.huge
    for y = 0, h - 1 do
        for x = 0, w - 1 do
            -- tuuli venyttää kohinaa vaakasuunnassa
            local v = Grid.fractalNoise(x / opts.wind, y, sx, sy, opts.scale, 4, 0.5)
            height:set(x, y, v)
            lo, hi = math.min(lo, v), math.max(hi, v)
        end
    end
    height:each(function(x, y, v) height:set(x, y, (v - lo) / (hi - lo)) end)

    height:each(function(x, y, v)
        if v > opts.mesas then
            g:set(x, y, "sandstone")
        elseif v < opts.salt then
            g:set(x, y, "salt")
        else
            -- dyynien harjat: kohinan "korkeuskäyrät"
            local band = (v * 14) % 1
            if band < 0.12 then g:set(x, y, "dune_ridge") end
        end
    end)
    -- malmisuonet mesojen reunoille
    g:each(function(x, y, v)
        if v == "sandstone" and g:neighbors(x, y, "sandstone", Grid.DIRS4, "sandstone") < 4 and rng:random() < opts.ore then
            g:set(x, y, "ore_vein")
        end
    end)

    -- Joenuoma: mutkitteleva kävely ylhäältä alas
    if opts.riverbed then
        local x, a = w * (0.25 + rng:random() * 0.5), math.pi / 2
        local y = 0
        while y < h do
            a = math.pi / 2 + math.max(-0.9, math.min(0.9, (a - math.pi / 2) + (rng:random() - 0.5) * 0.5))
            x, y = x + math.cos(a), y + math.sin(a)
            for dx = -1, 1 do
                local v = g:get(math.floor(x) + dx, math.floor(y))
                if v and v ~= "sandstone" and v ~= "ore_vein" then g:set(math.floor(x) + dx, math.floor(y), "cracked_earth") end
            end
        end
    end

    local ts = map.tileSize
    local objects = {}
    -- Keidas
    if opts.oasis then
        local ox, oy = rng:random(math.floor(w * 0.55), w - 12), rng:random(8, h - 9)
        g:ellipse(ox, oy, 6, 4.5, "grass")
        g:ellipse(ox, oy, 3, 2, "water")
        for _ = 1, 6 do
            local a = rng:random() * 6.28
            g:set(math.floor(ox + math.cos(a) * 5), math.floor(oy + math.sin(a) * 3.5), "tree")
        end
        table.insert(objects, { type = "ghost", x = (ox + 4) * ts, y = (oy + 3) * ts, props = {
            displayName = "Oasis sign", lines = { "WELCOME TO OASIS REST STOP 3.", "COLD DRINKS AVAILABLE.", "THIS SIGN IS A HOLOGRAM." },
            robotLabel = "ADVERTISING SYSTEM (ONLINE)" } })
    end

    -- Labyrintin suu vasempaan reunaan
    local my = math.floor(h / 2)
    if opts.labyrinthMouth then
        g:rect(1, my - 4, 7, 9, "sandstone")
        g:rect(2, my - 1, 5, 3, "floor")
        g:rect(5, my - 1, 4, 3, "floor")
        table.insert(objects, { type = "teleporter", x = 3.5 * ts, y = (my + 0.5) * ts, props = {
            interact = { level = "labyrinth_test", prompt = "Enter the labyrinth mouth" } } })
        table.insert(objects, { type = "sign", x = 7.5 * ts, y = (my - 1 + 0.5) * ts, props = {
            interact = { text = "OLD MINE ACCESS 7. MINING BULLS INSIDE. DO NOT ENTER WITHOUT A WHISTLE.", prompt = "Read" } } })
    end
    table.insert(objects, { type = "player_start", x = 12 * ts, y = (my + 0.5) * ts })

    g:border("sandstone")
    g:paint(map, reserved, function(v) return v end)
    return objects
end

return M
