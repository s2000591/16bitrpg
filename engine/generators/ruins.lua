-- Rauniokaupunki: korttelit binääriavaruuden jaolla (BSP), rakennukset
-- kortteleihin, sitten aika tekee tehtävänsä.
--
--   1. Kartta jaetaan rekursiivisesti kortteleiksi, väliin jäävät kadut.
--   2. Korttelissa on rakennus (seinät, ovi) tai aukio.
--   3. Rappeutuminen: seiniä sortuu satunnaisesti, ja sortunut seinä on
--      soraa. Osa rakennuksista on romahtanut kokonaan.
--   4. Kasvillisuus valtaa kohinan mukaan: sammal, ruoho, pensaat ja puut.
--
-- Tarinassa kaupunki on suurelta osin raunioina, ja ihmiset asuvat saarekkeina
-- toimivan infrastruktuurin ympärillä.
local Grid = require("engine.grid")

local M = {
    description = "Rauniokaupunki: BSP-korttelit, rakennukset, rappeutuminen ja kasvillisuus",
    params = {
        { "minBlock", 7, "korttelin minimikoko" },
        { "street", 2, "kadun leveys" },
        { "plazas", 0.12, "aukioiden osuus kortteleista" },
        { "decay", 0.15, "seinien sortumisen todennäköisyys" },
        { "collapsed", 0.12, "kokonaan romahtaneiden rakennusten osuus" },
        { "overgrowth", 0.45, "kasvillisuuden määrä (0..1)" },
        { "wall", "ruin_wall", "seinä" },
        { "floor", "ruin_floor", "katu ja lattia" },
        { "width", 80, "leveys" },
        { "height", 50, "korkeus" },
    },
    presets = {
        { name = "overgrown" },
        { name = "fresh_ruins", decay = 0.04, collapsed = 0.03, overgrowth = 0.15 },
        { name = "reclaimed", decay = 0.3, collapsed = 0.3, overgrowth = 0.8 },
        { name = "dense_district", minBlock = 5, street = 1, plazas = 0.05 },
    },
}

local function split(rect, minSize, rng, out)
    local x, y, w, h = rect[1], rect[2], rect[3], rect[4]
    local canH, canV = h >= minSize * 2 + 1, w >= minSize * 2 + 1
    if not canH and not canV then table.insert(out, rect) return end
    local vertical = canV and (not canH or (w > h and rng:random() < 0.8) or rng:random() < 0.5)
    if vertical then
        local cut = rng:random(minSize, w - minSize)
        split({ x, y, cut, h }, minSize, rng, out)
        split({ x + cut, y, w - cut, h }, minSize, rng, out)
    else
        local cut = rng:random(minSize, h - minSize)
        split({ x, y, w, cut }, minSize, rng, out)
        split({ x, y + cut, w, h - cut }, minSize, rng, out)
    end
end

function M.generate(map, opts, rng, reserved)
    local w, h = map.width, map.height
    local g = Grid.new(w, h, "street")
    local blocks = {}
    split({ 1, 1, w - 2, h - 2 }, opts.minBlock, rng, blocks)

    local s = opts.street
    for _, b in ipairs(blocks) do
        -- korttelin reunaan katu (puolet kummallekin puolelle)
        local bx, by = b[1] + math.ceil(s / 2), b[2] + math.ceil(s / 2)
        local bw, bh = b[3] - s, b[4] - s
        if bw >= 3 and bh >= 3 and rng:random() >= opts.plazas then
            local collapsed = rng:random() < opts.collapsed
            for y = by, by + bh - 1 do
                for x = bx, bx + bw - 1 do
                    local edge = x == bx or y == by or x == bx + bw - 1 or y == by + bh - 1
                    if edge then
                        if collapsed then
                            g:set(x, y, rng:random() < 0.5 and "rubble" or "wall")
                        else
                            g:set(x, y, rng:random() < opts.decay and "rubble" or "wall")
                        end
                    else
                        g:set(x, y, collapsed and (rng:random() < 0.4 and "rubble" or "inside") or "inside")
                    end
                end
            end
            -- ovi jollekin sivulle
            local side = rng:random(4)
            if side == 1 then g:set(bx + rng:random(1, bw - 2), by, "door")
            elseif side == 2 then g:set(bx + rng:random(1, bw - 2), by + bh - 1, "door")
            elseif side == 3 then g:set(bx, by + rng:random(1, bh - 2), "door")
            else g:set(bx + bw - 1, by + rng:random(1, bh - 2), "door") end
            -- isossa rakennuksessa väliseinä
            if bw >= 9 and not collapsed then
                local cx = bx + math.floor(bw / 2)
                for y = by, by + bh - 1 do
                    if g:get(cx, y) == "inside" then g:set(cx, y, "wall") end
                end
                g:set(cx, by + math.floor(bh / 2), "door")
            end
        elseif bw >= 1 and bh >= 1 then
            for y = by, by + bh - 1 do
                for x = bx, bx + bw - 1 do g:set(x, y, "plaza") end
            end
        end
    end

    -- Kasvillisuus kohinan mukaan
    local green = Grid.noise(w, h, rng, 9, 3, 0.5)
    local t = 1 - opts.overgrowth
    g:each(function(x, y, v)
        local n = green:get(x, y)
        if n > t then
            local k = (n - t) / math.max(0.01, 1 - t)
            if v == "street" or v == "plaza" or v == "inside" or v == "rubble" then
                local r = rng:random()
                if k > 0.6 and r < 0.12 then g:set(x, y, "tree")
                elseif k > 0.4 and r < 0.15 then g:set(x, y, "bush")
                elseif r < 0.5 + k * 0.4 then g:set(x, y, k > 0.5 and "grass" or "moss") end
            elseif v == "wall" and rng:random() < k * 0.25 then
                g:set(x, y, "rubble")
            end
        end
    end)

    local tiles = {
        street = opts.floor, plaza = "sand", inside = opts.floor, wall = opts.wall, rubble = "rubble",
        door = "floor", tree = "tree", bush = "bush", grass = "grass", moss = "moss",
    }
    g:border("wall")
    g:paint(map, reserved, function(v) return tiles[v] end)
end

return M
