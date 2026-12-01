-- Karttojen rakentaminen kenttämäärittelyn perusteella.
--
-- Rakennus etenee vaiheittain:
--   1. tyhjä kartta täytetään (oletuksena seinällä)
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

-- Täydellinen labyrintti syvyyshaulla (kuten dungeon-prototyypissä).
-- Solut ovat parittomissa koordinaateissa, seinät parillisissa.
-- opts.braid (0..1): osuus umpikujista, joihin puhkaistaan lisäreitti
function mapgen.generators.maze(map, opts, rng, reserved)
    local w, h = map.width, map.height
    local visited = {}
    local function key(x, y) return y * w + x end
    local function isCell(x, y)
        return x > 0 and y > 0 and x < w - 1 and y < h - 1 and x % 2 == 1 and y % 2 == 1
            and not isReserved(reserved, x, y)
    end

    -- aloitus vasemmasta yläkulmasta lähimmästä vapaasta solusta
    local sx, sy = 1, 1
    while not isCell(sx, sy) do
        sx = sx + 2
        if sx >= w - 1 then sx, sy = 1, sy + 2 end
    end

    local stack = { { sx, sy } }
    visited[key(sx, sy)] = true
    map:set(sx, sy, "floor")
    local dirs = { { 2, 0 }, { -2, 0 }, { 0, 2 }, { 0, -2 } }
    while #stack > 0 do
        local cx, cy = stack[#stack][1], stack[#stack][2]
        local options = {}
        for _, d in ipairs(dirs) do
            local nx, ny = cx + d[1], cy + d[2]
            if isCell(nx, ny) and not visited[key(nx, ny)] then
                table.insert(options, { nx, ny })
            end
        end
        if #options == 0 then
            table.remove(stack)
        else
            local n = options[rng:random(#options)]
            visited[key(n[1], n[2])] = true
            map:set((cx + n[1]) / 2, (cy + n[2]) / 2, "floor")
            map:set(n[1], n[2], "floor")
            table.insert(stack, n)
        end
    end

    -- Umpikujien puhkaisu tekee labyrintista silmukallisen
    local braid = opts.braid or 0
    if braid > 0 then
        for y = 1, h - 2, 2 do
            for x = 1, w - 2, 2 do
                if isCell(x, y) and rng:random() < braid then
                    local walls = {}
                    for _, d in ipairs(dirs) do
                        local wx, wy = x + d[1] / 2, y + d[2] / 2
                        if map:isSolid(wx, wy) then table.insert(walls, { wx, wy, x + d[1], y + d[2] }) end
                    end
                    if #walls == 3 then -- umpikuja
                        local c = walls[rng:random(#walls)]
                        if isCell(c[3], c[4]) then map:set(c[1], c[2], "floor") end
                    end
                end
            end
        end
    end
end

-- Luola soluautomaatilla (rotLove: ROT.Map.Cellular)
-- opts.fill: alkutäyttö (0..1), opts.iterations: kierrokset
function mapgen.generators.cave(map, opts, rng, reserved)
    local cell = ROT.Map.Cellular:new(map.width, map.height)
    cell:randomize(opts.fill or 0.45)
    for _ = 1, (opts.iterations or 4) do cell:create() end
    cell:create(function(x, y, value)
        local tx, ty = x - 1, y - 1 -- rotLove käyttää 1-pohjaisia koordinaatteja
        if not isReserved(reserved, tx, ty) then
            map:set(tx, ty, value == 1 and "wall" or "floor")
        end
    end)
end

-- Huoneita ja käytäviä (rotLove: ROT.Map.Digger)
function mapgen.generators.rooms(map, opts, rng, reserved)
    local digger = ROT.Map.Digger:new(map.width, map.height, opts)
    digger:create(function(x, y, value)
        local tx, ty = x - 1, y - 1
        if not isReserved(reserved, tx, ty) then
            map:set(tx, ty, value == 1 and "wall" or "floor")
        end
    end)
end

-- Ei generoi mitään: kartta on pelkkä täyttö ja palat
function mapgen.generators.none() end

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

-- Yhdistää kaikki alueet aloitusruudun alueeseen kaivamalla lyhimmän reitin
-- seinien läpi. Varattuja alueita (Tiled-paloja) ja reunoja ei kaiveta.
function mapgen.connect(map, startX, startY, reserved)
    for _ = 1, 1000 do
        local region, count = mapgen.regions(map)
        local main = region[map:index(startX, startY)]
        if not main or count <= 1 then return end

        -- Monilähteinen leveyshaku pääalueelta lähimpään muuhun lattiaan
        local prev, queue, head = {}, {}, 1
        for ty = 0, map.height - 1 do
            for tx = 0, map.width - 1 do
                local i = map:index(tx, ty)
                if region[i] == main then
                    prev[i] = false
                    table.insert(queue, { tx, ty })
                end
            end
        end
        local found
        while head <= #queue and not found do
            local x, y = queue[head][1], queue[head][2]
            head = head + 1
            for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
                local nx, ny = x + d[1], y + d[2]
                if nx > 0 and ny > 0 and nx < map.width - 1 and ny < map.height - 1 then
                    local ni = map:index(nx, ny)
                    if prev[ni] == nil then
                        local r = region[ni]
                        if r and r ~= main then
                            prev[ni] = { x, y }
                            found = { nx, ny }
                            break
                        elseif not r and not isReserved(reserved, nx, ny) then
                            prev[ni] = { x, y }
                            table.insert(queue, { nx, ny })
                        end
                    end
                end
            end
        end
        if not found then return end -- ei voi yhdistää (esim. varattu alue tiellä)
        -- Kaivetaan reitti takaisin pääalueelle
        local p = prev[map:index(found[1], found[2])]
        while p do
            if map:isSolid(p[1], p[2]) then map:set(p[1], p[2], "floor") end
            p = prev[map:index(p[1], p[2])]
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

    map = TileMap.new(def.width, def.height, tileset)
    local fill = tileset:gid(def.fill or "wall")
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

    local gen = mapgen.generators[def.generator or "none"]
    assert(gen, "Unknown map generator: " .. tostring(def.generator))
    gen(map, def, rng, reserved)

    for _, p in ipairs(placed) do
        for _, o in ipairs(tiled.stamp(map, p.piece, p.x, p.y)) do table.insert(objects, o) end
    end

    -- Satunnaiset lattiavariaatiot (pelkkää koristetta)
    if def.floorVariants then
        for ty = 0, map.height - 1 do
            for tx = 0, map.width - 1 do
                if map:is(tx, ty, "floor") and not isReserved(reserved, tx, ty) then
                    for name, chance in pairs(def.floorVariants) do
                        if rng:random() < chance then map:set(tx, ty, name) break end
                    end
                end
            end
        end
    end

    if def.connect ~= false then
        local floors = map:floorTiles()
        if #floors > 0 then
            mapgen.connect(map, floors[1][1], floors[1][2], reserved)
        end
    end

    return map, objects, seed
end

return mapgen
