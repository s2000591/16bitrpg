-- Kylä: aukio ja kaivo keskellä, talot sen ympärillä, pellot, kanatarha,
-- polut taloista aukiolle ja metsä reunoilla. Palauttaa olennot: asukkaat
-- talojensa oville, kanat tarhaan ja lehmät laitumelle.
--
-- Asukkaat annetaan kentän määrittelyssä:
--   residents = { { name = "Old Aino", dialogue = "aino", sprite = 2 }, ... }
-- Tarinassa kyläläiset ovat maaseudun "koalitio", joka elää yksinkertaista
-- elämää eikä tiedä, mitä maan alla tapahtuu.
local Grid = require("engine.grid")

local M = {
    description = "Kylä: aukio, kaivo, talot, pellot, kanatarha, polut ja metsäreuna; asukkaat",
    params = {
        { "houses", 7, "talojen määrä (yritetään)" },
        { "fields", 3, "peltojen määrä" },
        { "pen", true, "kanatarha" },
        { "chickens", 8, "kanoja tarhaan" },
        { "cows", 3, "lehmiä laitumelle" },
        { "forestDepth", 4, "reunametsän paksuus" },
        { "residents", {}, "asukkaat: { name, dialogue, sprite (1-5) }" },
        { "wall", "tree", "reunan ruutu" },
        { "floor", "grass", "maa" },
        { "carve", "path", "yhdistämisen ruutu" },
        { "width", 72, "leveys" },
        { "height", 48, "korkeus" },
    },
    presets = {
        { name = "village" },
        { name = "hamlet", houses = 4, fields = 2, width = 56, height = 40 },
    },
}

local function overlaps(rects, x, y, w, h, margin)
    for _, r in ipairs(rects) do
        if x - margin < r[1] + r[3] and x + w + margin > r[1] and y - margin < r[2] + r[4] and y + h + margin > r[2] then
            return true
        end
    end
    return false
end

function M.generate(map, opts, rng, reserved)
    local w, h = map.width, map.height
    local g = Grid.new(w, h, "grass")
    local ts = map.tileSize
    local objects = {}
    local function obj(t, tx, ty, props)
        table.insert(objects, { type = t, x = (tx + 0.5) * ts, y = (ty + 0.5) * ts, props = props or {} })
    end

    -- Reunametsä (kohinalla rosoinen)
    local n = Grid.noise(w, h, rng, 6, 2, 0.5)
    g:each(function(x, y)
        local edge = math.min(x, y, w - 1 - x, h - 1 - y)
        if edge < opts.forestDepth + n:get(x, y) * 3 - 1 then
            g:set(x, y, rng:random() < 0.75 and "tree" or "bush")
        end
    end)

    -- Aukio ja kaivo
    local cx, cy = math.floor(w / 2), math.floor(h / 2)
    g:ellipse(cx, cy, 5.5, 4, "sand")
    g:set(cx, cy, "well")
    local taken = { { cx - 6, cy - 5, 13, 11 } }

    -- Talot aukion ympärillä
    local houses = {}
    for _ = 1, opts.houses * 30 do
        if #houses >= opts.houses then break end
        local hw, hh = rng:random(6, 9), rng:random(5, 7)
        local a = rng:random() * math.pi * 2
        local dist = 11 + rng:random() * (math.min(w, h) / 2 - 16)
        local hx = math.floor(cx + math.cos(a) * dist * 1.3 - hw / 2)
        local hy = math.floor(cy + math.sin(a) * dist * 0.9 - hh / 2)
        if hx > opts.forestDepth + 2 and hy > opts.forestDepth + 2 and hx + hw < w - opts.forestDepth - 3
            and hy + hh < h - opts.forestDepth - 3 and not overlaps(taken, hx, hy, hw, hh, 2) then
            table.insert(taken, { hx, hy, hw, hh })
            for y = hy, hy + hh - 1 do
                for x = hx, hx + hw - 1 do
                    local edge = x == hx or y == hy or x == hx + hw - 1 or y == hy + hh - 1
                    g:set(x, y, edge and "house_wall" or "wood_floor")
                end
            end
            -- ovi aukion puolelle
            local dx, dy = cx - (hx + hw / 2), cy - (hy + hh / 2)
            local doorX, doorY
            if math.abs(dx) > math.abs(dy) then
                doorX = dx > 0 and hx + hw - 1 or hx
                doorY = hy + math.floor(hh / 2)
            else
                doorX = hx + math.floor(hw / 2)
                doorY = dy > 0 and hy + hh - 1 or hy
            end
            g:set(doorX, doorY, "wood_floor")
            local ox, oy = doorX + (doorX == hx and -1 or doorX == hx + hw - 1 and 1 or 0),
                doorY + (doorY == hy and -1 or doorY == hy + hh - 1 and 1 or 0)
            table.insert(houses, { door = { ox, oy }, inside = { hx + 2, hy + 2 } })
        end
    end

    -- Pellot ja laidun
    local fieldRects = {}
    for _ = 1, opts.fields * 30 do
        if #fieldRects >= opts.fields then break end
        local fw, fh = rng:random(7, 12), rng:random(5, 8)
        local fx = rng:random(opts.forestDepth + 3, w - fw - opts.forestDepth - 3)
        local fy = rng:random(opts.forestDepth + 3, h - fh - opts.forestDepth - 3)
        if not overlaps(taken, fx, fy, fw, fh, 2) then
            table.insert(taken, { fx, fy, fw, fh })
            table.insert(fieldRects, { fx, fy, fw, fh })
            g:rect(fx, fy, fw, fh, "crops")
        end
    end

    -- Kanatarha (aita ja portti)
    local pen
    if opts.pen then
        for _ = 1, 60 do
            local pw, ph = rng:random(8, 11), rng:random(6, 8)
            local px = rng:random(opts.forestDepth + 3, w - pw - opts.forestDepth - 3)
            local py = rng:random(opts.forestDepth + 3, h - ph - opts.forestDepth - 3)
            if not overlaps(taken, px, py, pw, ph, 2) then
                table.insert(taken, { px, py, pw, ph })
                for y = py, py + ph - 1 do
                    for x = px, px + pw - 1 do
                        local edge = x == px or y == py or x == px + pw - 1 or y == py + ph - 1
                        g:set(x, y, edge and "fence" or "grass")
                    end
                end
                g:set(px + math.floor(pw / 2), py + ph - 1, "path") -- portti
                pen = { px, py, pw, ph }
                break
            end
        end
    end

    -- Polut ovilta aukiolle (painotettu reitinhaku, polut yhdistyvät)
    local wig = Grid.noise(w, h, rng, 4, 2, 0.5)
    local function cost(x, y)
        local v = g:get(x, y)
        if v == "house_wall" or v == "well" or v == "fence" or v == "wood_floor" then return nil end
        if v == "path" or v == "sand" then return 0.3 end
        if v == "tree" then return 30 end
        if v == "crops" then return 8 end
        return 1 + wig:get(x, y) * 3
    end
    local targets = {}
    for _, hs in ipairs(houses) do table.insert(targets, hs.door) end
    if pen then table.insert(targets, { pen[1] + math.floor(pen[3] / 2), pen[2] + pen[4] }) end
    table.insert(targets, { cx, h - 2 }) -- tie etelään (kylän sisäänkäynti)
    for _, t in ipairs(targets) do
        local route = Grid.cheapestPath(w, h, t[1], t[2], cx, cy + 4, cost)
        for _, p in ipairs(route or {}) do
            local v = g:get(p[1], p[2])
            if v ~= "sand" and v ~= "well" then g:set(p[1], p[2], "path") end
        end
    end

    g:paint(map, reserved, function(v) return v end)

    -- Olennot
    obj("player_start", cx, h - opts.forestDepth - 3)
    for i, hs in ipairs(houses) do
        local r = opts.residents[i]
        if r then
            obj("villager", hs.door[1], hs.door[2], {
                displayName = r.name,
                interact = { dialogue = r.dialogue or "villager", prompt = "Talk to " .. r.name },
                sprite = { image = "assets/sprites/villager" .. (r.sprite or ((i - 1) % 5 + 1)) .. ".png" },
            })
        end
    end
    if pen then
        for _ = 1, opts.chickens do
            obj("chicken", pen[1] + rng:random(1, pen[3] - 2), pen[2] + rng:random(1, pen[4] - 2))
        end
    end
    for i = 1, opts.cows do
        local f = fieldRects[(i - 1) % math.max(1, #fieldRects) + 1]
        if f then obj("cow", f[1] - 1, f[2] + rng:random(0, f[4] - 1)) end
    end
    obj("speaker", cx + 3, cy - 3)
    return objects
end

return M
