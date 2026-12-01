-- Karttojen rakentaminen kenttämäärittelyn perusteella.
--
-- Rakennus etenee vaiheittain:
--   1. tyhjä kartta täytetään (background, oletuksena generaattorin seinä)
--   2. käsin tehdyille Tiled-paloille (stamps) varataan paikat
--   3. generaattori tekee loput (palojen alueet jätetään rauhaan)
--   4. palat leimataan paikoilleen
--   5. varmistetaan, että kaikkialle pääsee (connect)
--
-- Uuden generaattorin saa lisäämällä funktion mapgen.generators-tauluun.
-- Generaattori saa (map, opts, rng, reserved) ja kirjoittaa karttaan ruutuja.
local TileMap = require("engine.tilemap")
local tiled = require("engine.tiled")
local ROT = require("lib.rot")

local mapgen = { generators = {} }

-- Onko ruutu jonkin varatun alueen sisällä
local function isReserved(reserved, tx, ty)
    for _, r in ipairs(reserved) do
        if tx >= r.x and ty >= r.y and tx < r.x + r.w and ty < r.y + r.h then return true end
    end
    return false
end
mapgen.isReserved = isReserved

---------------------------------------------------------------------------
-- Generaattorit
---------------------------------------------------------------------------

-- Generaattorit ovat tiedostoja engine/generators/<nimi>.lua, ja ne ladataan
-- tarvittaessa. Generaattorimoduulin muoto:
--   return {
--       description = "Lyhyt kuvaus",
--       params = { { "braid", 0.15, "selitys" }, ... },  -- säädöt ja oletusarvot
--       generate = function(map, opts, rng, reserved) ... end,
--   }
-- opts sisältää oletusarvot, joiden päälle kentän määrittely on yhdistetty.
setmetatable(mapgen.generators, {
    __index = function(t, name)
        local ok, mod = pcall(require, "engine.generators." .. name)
        if not ok then
            if love.filesystem.getInfo("engine/generators/" .. name .. ".lua") then error(mod, 2) end
            return nil
        end
        t[name] = mod
        return mod
    end,
})

-- Kaikkien generaattoreiden nimet aakkosjärjestyksessä
function mapgen.list()
    local names = {}
    for _, f in ipairs(love.filesystem.getDirectoryItems("engine/generators")) do
        local n = f:match("^(.+)%.lua$")
        if n then table.insert(names, n) end
    end
    table.sort(names)
    return names
end

-- Generaattorin oletusarvot + kentän määrittely
function mapgen.options(gen, def)
    local opts = {}
    for _, p in ipairs(gen.params or {}) do opts[p[1]] = p[2] end
    for k, v in pairs(def) do opts[k] = v end
    return opts
end

---------------------------------------------------------------------------
-- Yhtenäisyys
---------------------------------------------------------------------------

-- Palauttaa alueen tunnisteen jokaiselle kulkukelpoiselle ruudulle ja
-- alueiden määrän. Naapurit ovat neljässä suunnassa.
function mapgen.regions(map)
    local region, count = {}, 0
    for ty = 0, map.height - 1 do
        for tx = 0, map.width - 1 do
            local i = map:index(tx, ty)
            if not region[i] and not map:isSolid(tx, ty) then
                count = count + 1
                local queue = { { tx, ty } }
                region[i] = count
                local head = 1
                while head <= #queue do
                    local x, y = queue[head][1], queue[head][2]
                    head = head + 1
                    for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
                        local nx, ny = x + d[1], y + d[2]
                        if map:inBounds(nx, ny) and not map:isSolid(nx, ny) then
                            local ni = map:index(nx, ny)
                            if not region[ni] then
                                region[ni] = count
                                table.insert(queue, { nx, ny })
                            end
                        end
                    end
                end
            end
        end
    end
    return region, count
end

-- Yhdistää kaikki alueet suurimpaan alueeseen kaivamalla reitit seinien
-- läpi. Leveyshaku kasvaa pääalueesta ulospäin; kun se osuu uuteen alueeseen,
-- reitti kaivetaan ja alue liitetään pääalueeseen. Varattuja alueita
-- (Tiled-paloja) ja kartan reunoja ei kaiveta.
-- carve: ruutu, jolla kaivetaan (oletus "floor").
-- carveOver: { water = "bridge" } eli mitä tietyn ruudun kohdalle tulee.
function mapgen.connect(map, reserved, carve, carveOver)
    carve = carve or "floor"
    local region, count = mapgen.regions(map)
    if count <= 1 then return end
    local tilesOf, sizes = {}, {}
    for ty = 0, map.height - 1 do
        for tx = 0, map.width - 1 do
            local r = region[map:index(tx, ty)]
            if r then
                tilesOf[r] = tilesOf[r] or {}
                table.insert(tilesOf[r], { tx, ty })
            end
        end
    end
    local main, best = 1, 0
    for r, list in pairs(tilesOf) do if #list > best then main, best = r, #list end end

    local inMain, prev, queue, head = { [main] = true }, {}, {}, 1
    local function addRegion(r)
        inMain[r] = true
        for _, t in ipairs(tilesOf[r]) do
            prev[map:index(t[1], t[2])] = false
            table.insert(queue, t)
        end
    end
    addRegion(main)
    local dirs = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }
    while head <= #queue do
        local x, y = queue[head][1], queue[head][2]
        head = head + 1
        for _, d in ipairs(dirs) do
            local nx, ny = x + d[1], y + d[2]
            if nx > 0 and ny > 0 and nx < map.width - 1 and ny < map.height - 1 then
                local ni = map:index(nx, ny)
                if prev[ni] == nil then
                    local r = region[ni]
                    if r and not inMain[r] then
                        -- uusi alue: kaivetaan reitti takaisin pääalueeseen
                        local p = { x, y }
                        while p do
                            if map:isSolid(p[1], p[2]) then
                                local over
                                if carveOver then
                                    local gid = map:get(p[1], p[2])
                                    over = carveOver[map.tileset:prop(gid, "name") or ""]
                                end
                                map:set(p[1], p[2], over or carve)
                            end
                            p = prev[map:index(p[1], p[2])]
                        end
                        addRegion(r)
                    elseif not r and not isReserved(reserved, nx, ny) then
                        prev[ni] = { x, y }
                        table.insert(queue, { nx, ny })
                    end
                end
            end
        end
    end
end

---------------------------------------------------------------------------
-- Rakennus
---------------------------------------------------------------------------

-- Laskee palan sijainnin. at = "center" | {x, y} (ruutuina)
-- align = true pitää palan labyrintin ruudukossa (parillinen kulma)
local function placePiece(map, piece, stamp, rng)
    local x, y
    if stamp.at == "center" or stamp.at == nil then
        x = math.floor((map.width - piece.width) / 2)
        y = math.floor((map.height - piece.height) / 2)
    elseif stamp.at == "random" then
        x = rng:random(1, map.width - piece.width - 1)
        y = rng:random(1, map.height - piece.height - 1)
    else
        x, y = stamp.at[1], stamp.at[2]
    end
    if stamp.align ~= false then
        x = x - x % 2
        y = y - y % 2
    end
    return x, y
end

-- def = kenttämäärittelyn map-osa (ks. data/levels/*.lua)
-- Palauttaa TileMapin ja listan objekteja (Tiled-paloista)
function mapgen.build(def, tileset, seed)
    seed = seed or os.time()
    local rng = love.math.newRandomGenerator(seed)
    ROT.RNG:setSeed(seed)

    local map, objects, reserved = nil, {}, {}

    if def.tiled then
        -- Koko kartta Tiledistä
        local piece = tiled.load(def.tiled)
        map = TileMap.new(piece.width, piece.height, tileset)
        objects = tiled.stamp(map, piece, 0, 0)
        return map, objects, seed
    end

    local gen = mapgen.generators[def.generator or "none"]
    assert(gen, "Unknown map generator: " .. tostring(def.generator))
    local defaults = mapgen.options(gen, {})
    map = TileMap.new(def.width or defaults.width or 61, def.height or defaults.height or 41, tileset)
    -- Täyttö: kentän background, muuten generaattorin seinäruutu
    local fill = tileset:gid(def.background or def.wall or defaults.wall or "wall")
    for ty = 0, map.height - 1 do
        for tx = 0, map.width - 1 do map:set(tx, ty, fill) end
    end

    local placed = {}
    for _, stamp in ipairs(def.stamps or {}) do
        local piece = tiled.load(stamp.tiled)
        local x, y = placePiece(map, piece, stamp, rng)
        table.insert(placed, { piece = piece, x = x, y = y })
        table.insert(reserved, { x = x, y = y, w = piece.width, h = piece.height })
    end

    -- Generaattori voi palauttaa objekteja (olentoja, aloituspisteen) samassa
    -- muodossa kuin Tiled-objektit: { type = "rat", x = px, y = py }
    local opts = mapgen.options(gen, def)
    local genObjects = gen.generate(map, opts, rng, reserved)
    for _, o in ipairs(genObjects or {}) do
        o.width, o.height, o.props = o.width or 0, o.height or 0, o.props or {}
        table.insert(objects, o)
    end

    for _, p in ipairs(placed) do
        for _, o in ipairs(tiled.stamp(map, p.piece, p.x, p.y)) do table.insert(objects, o) end
    end

    -- Satunnaiset lattiavariaatiot (pelkkää koristetta)
    local variants = def.floorVariants or defaults.floorVariants
    if variants then
        for ty = 0, map.height - 1 do
            for tx = 0, map.width - 1 do
                if map:is(tx, ty, "floor") and not isReserved(reserved, tx, ty) then
                    for name, chance in pairs(variants) do
                        if rng:random() < chance then map:set(tx, ty, name) break end
                    end
                end
            end
        end
    end

    -- Kartan reuna on aina kiinteä (ettei pelaaja kävele kartalta ulos)
    for tx = 0, map.width - 1 do
        for _, ty in ipairs({ 0, map.height - 1 }) do
            if not map:isSolid(tx, ty) then map:set(tx, ty, opts.wall or "wall") end
        end
    end
    for ty = 0, map.height - 1 do
        for _, tx in ipairs({ 0, map.width - 1 }) do
            if not map:isSolid(tx, ty) then map:set(tx, ty, opts.wall or "wall") end
        end
    end

    local connect = opts.connect
    if connect ~= false then
        -- kaivetaan oletuksena generaattorin omalla lattialla
        mapgen.connect(map, reserved, opts.carve or opts.floor, opts.carveOver)
    end

    return map, objects, seed
end

return mapgen
