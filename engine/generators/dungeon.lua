-- Huoneet ja labyrintti (Bob Nystromin "Rooms and Mazes"):
--   1. huoneita satunnaisiin paikkoihin, ei päällekkäin
--   2. välit täytetään labyrintilla
--   3. alueet yhdistetään liitoskohdista (ovet), välillä ylimääräisiäkin
--   4. umpikujat karsitaan pois
-- Tuloksena on luolasto, jossa huoneita yhdistävät mutkittelevat käytävät.
local mapgen = require("engine.mapgen")

local M = {
    description = "Huoneet + labyrintti + ovet (Rooms and Mazes), umpikujat karsittu",
    params = {
        { "roomTries", 120, "huoneyrityksiä" },
        { "roomMin", 2, "huoneen minimikoko (solua, 1 solu = 2 ruutua)" },
        { "roomMax", 5, "huoneen maksimikoko (solua)" },
        { "windiness", 0.6, "käytävien mutkaisuus (0..1)" },
        { "extraDoors", 0.04, "ylimääräisten ovien todennäköisyys (silmukat)" },
        { "removeDeadEnds", true, "karsitaanko umpikujat" },
        { "wall", "wall", "seinä" },
        { "floor", "floor", "käytävän lattia" },
        { "roomFloor", "floor_alt", "huoneen lattia" },
        { "door", "rubble", "ovikohdan ruutu" },
        { "width", 81, "leveys (pariton)" },
        { "height", 51, "korkeus (pariton)" },
    },
    presets = {
        { name = "classic" },
        { name = "many_rooms", roomTries = 400, roomMin = 1, roomMax = 3, extraDoors = 0.08 },
        { name = "big_halls", roomTries = 60, roomMin = 3, roomMax = 8, windiness = 0.2 },
        { name = "ruined_station", wall = "metal_wall", floor = "metal_floor", roomFloor = "hazard_floor", door = "metal_floor", extraDoors = 0.15 },
    },
}

local DIRS = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }

function M.generate(map, opts, rng, reserved)
    local w, h = map.width, map.height
    local region = {}          -- ruudun alueen numero, nil = seinä
    local regionCount = 0
    local isRoom = {}
    local function key(x, y) return y * w + x end
    local function carve(x, y, room)
        region[key(x, y)] = regionCount
        if room then isRoom[key(x, y)] = true end
    end
    local function free(x, y)
        return x > 0 and y > 0 and x < w - 1 and y < h - 1 and not region[key(x, y)]
            and not mapgen.isReserved(reserved, x, y)
    end

    -- 1. Huoneet (parittomat koot ja paikat, jotta ne istuvat labyrinttiin)
    local rooms = {}
    for _ = 1, opts.roomTries do
        local rw = rng:random(opts.roomMin, opts.roomMax) * 2 + 1
        local rh = rng:random(opts.roomMin, opts.roomMax) * 2 + 1
        local rx = rng:random(0, math.floor((w - rw - 1) / 2)) * 2 + 1
        local ry = rng:random(0, math.floor((h - rh - 1) / 2)) * 2 + 1
        local ok = rx + rw < w and ry + rh < h
        if ok then
            for _, r in ipairs(rooms) do
                if rx < r[1] + r[3] + 1 and rx + rw + 1 > r[1] and ry < r[2] + r[4] + 1 and ry + rh + 1 > r[2] then
                    ok = false break
                end
            end
        end
        if ok then
            for y = ry, ry + rh - 1 do
                for x = rx, rx + rw - 1 do
                    if mapgen.isReserved(reserved, x, y) then ok = false end
                end
            end
        end
        if ok then
            table.insert(rooms, { rx, ry, rw, rh })
            regionCount = regionCount + 1
            for y = ry, ry + rh - 1 do
                for x = rx, rx + rw - 1 do carve(x, y, true) end
            end
        end
    end

    -- 2. Labyrintti tyhjiin kohtiin (kasvava puu)
    for sy = 1, h - 2, 2 do
        for sx = 1, w - 2, 2 do
            if free(sx, sy) then
                regionCount = regionCount + 1
                carve(sx, sy)
                local cells = { { sx, sy } }
                local lastDir
                while #cells > 0 do
                    local c = cells[#cells]
                    local options = {}
                    for _, d in ipairs(DIRS) do
                        if free(c[1] + d[1] * 2, c[2] + d[2] * 2) then table.insert(options, d) end
                    end
                    if #options == 0 then
                        table.remove(cells)
                        lastDir = nil
                    else
                        local d
                        local canKeep = false
                        if lastDir then
                            for _, o in ipairs(options) do if o == lastDir then canKeep = true end end
                        end
                        if canKeep and rng:random() > opts.windiness then d = lastDir
                        else d = options[rng:random(#options)] end
                        carve(c[1] + d[1], c[2] + d[2])
                        carve(c[1] + d[1] * 2, c[2] + d[2] * 2)
                        table.insert(cells, { c[1] + d[1] * 2, c[2] + d[2] * 2 })
                        lastDir = d
                    end
                end
            end
        end
    end

    -- 3. Liitoskohdat: seinät, joiden vieressä on kaksi eri aluetta
    local connectors = {}
    for y = 1, h - 2 do
        for x = 1, w - 2 do
            if not region[key(x, y)] and not mapgen.isReserved(reserved, x, y) then
                local set, list = {}, {}
                for _, d in ipairs(DIRS) do
                    local r = region[key(x + d[1], y + d[2])]
                    if r and not set[r] then set[r] = true; table.insert(list, r) end
                end
                if #list >= 2 then table.insert(connectors, { x, y, list }) end
            end
        end
    end
    -- Yhdistetään alueet yksi kerrallaan päälohkoon (union-find)
    local merged = {}
    for r = 1, regionCount do merged[r] = r end
    local function find(r) while merged[r] ~= r do r = merged[r] end return r end
    local doors = {}
    for i = #connectors, 2, -1 do
        local k = rng:random(i)
        connectors[i], connectors[k] = connectors[k], connectors[i]
    end
    for _, c in ipairs(connectors) do
        local a, b = find(c[3][1]), find(c[3][2])
        if a ~= b then
            merged[a] = b
            doors[key(c[1], c[2])] = true
        elseif rng:random() < opts.extraDoors then
            doors[key(c[1], c[2])] = true
        end
    end
    for k in pairs(doors) do region[k] = 0 end

    -- 4. Umpikujien karsinta
    if opts.removeDeadEnds then
        local changed = true
        while changed do
            changed = false
            for y = 1, h - 2 do
                for x = 1, w - 2 do
                    local k = key(x, y)
                    if region[k] and not isRoom[k] then
                        local exits = 0
                        for _, d in ipairs(DIRS) do
                            if region[key(x + d[1], y + d[2])] then exits = exits + 1 end
                        end
                        if exits <= 1 then
                            region[k] = nil
                            doors[k] = nil
                            changed = true
                        end
                    end
                end
            end
        end
    end

    for y = 0, h - 1 do
        for x = 0, w - 1 do
            if not mapgen.isReserved(reserved, x, y) then
                local k = key(x, y)
                local tile = opts.wall
                if doors[k] then tile = opts.door
                elseif isRoom[k] then tile = opts.roomFloor
                elseif region[k] then tile = opts.floor end
                map:set(x, y, tile)
            end
        end
    end
end

return M
