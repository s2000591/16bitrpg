-- Kaivos: siirtokunnan ensimmäinen rakennelma robottiajalta.
--
-- Vaakasuorat kaivostasot (kiskoineen) eri syvyyksillä, pystykuilut niiden
-- välillä, sivuperät, jotka haarautuvat tasoista, ja malmitaskut perien
-- päissä. Osa käytävistä on sortunut. Tasot mutkittelevat hieman, koska
-- ne seuraavat malmisuonta.
local Grid = require("engine.grid")

local M = {
    description = "Kaivos: kiskotasot, pystykuilut, sivuperät, malmitaskut ja sortumat",
    params = {
        { "levels", 4, "kaivostasojen määrä" },
        { "shafts", 3, "pystykuiluja" },
        { "drifts", 0.08, "sivuperän todennäköisyys tason ruudulla" },
        { "driftLength", 7, "sivuperän keskipituus" },
        { "orePockets", 0.6, "todennäköisyys malmitaskulle perän päässä" },
        { "caveIns", 0.15, "sortumien todennäköisyys käytävän osalla" },
        { "wander", 0.25, "tasojen mutkaisuus" },
        { "wall", "rock", "kallio" },
        { "floor", "floor", "käytävä" },
        { "rail", "rail", "kiskot" },
        { "ore", "crystal", "malmi" },
        { "width", 80, "leveys" },
        { "height", 50, "korkeus" },
    },
    presets = {
        { name = "old_mine" },
        { name = "deep_mine", levels = 6, shafts = 4, drifts = 0.12 },
        { name = "collapsed", caveIns = 0.45, drifts = 0.05 },
    },
}

function M.generate(map, opts, rng, reserved)
    local w, h = map.width, map.height
    local g = Grid.new(w, h, "rock")
    local levelY = {}
    local spacing = (h - 6) / opts.levels
    for i = 1, opts.levels do levelY[i] = math.floor(3 + (i - 0.5) * spacing) end

    -- Tasot: kiskokäytävä vasemmalta oikealle, hieman mutkitellen
    local paths = {}
    for i, y0 in ipairs(levelY) do
        local y = y0
        local x0, x1 = rng:random(2, 8), w - rng:random(3, 9)
        paths[i] = {}
        for x = x0, x1 do
            if rng:random() < opts.wander * 0.2 then
                local ny = y + (rng:random() < 0.5 and -1 or 1)
                if math.abs(ny - y0) <= 2 then
                    g:set(x, ny, "rail")
                    y = ny
                end
            end
            g:set(x, y, "rail")
            g:set(x, y - 1, g:get(x, y - 1) == "rock" and "floor" or g:get(x, y - 1))
            paths[i][x] = y
        end
    end

    -- Pystykuilut tasojen välillä
    for s = 1, opts.shafts do
        local x = math.floor(w * s / (opts.shafts + 1)) + rng:random(-4, 4)
        local top, bottom = rng:random(1, math.max(1, opts.levels - 1)), opts.levels
        if s == 1 then top = 1 end
        local y1, y2 = paths[top][x] or levelY[top], paths[bottom][x] or levelY[bottom]
        for y = y1, y2 do
            g:set(x, y, "shaft"); g:set(x + 1, y, "shaft")
        end
    end

    -- Sivuperät ja malmitaskut
    for i = 1, opts.levels do
        for x, y in pairs(paths[i]) do
            if rng:random() < opts.drifts then
                local dir = rng:random() < 0.5 and -1 or 1
                local len = math.max(2, math.floor(opts.driftLength * (0.5 + rng:random())))
                local cx, cy = x, y
                for _ = 1, len do
                    cy = cy + dir
                    if rng:random() < 0.3 then cx = cx + (rng:random() < 0.5 and -1 or 1) end
                    if cy < 2 or cy > h - 3 or cx < 2 or cx > w - 3 then break end
                    if g:get(cx, cy) == "rock" then g:set(cx, cy, "floor") end
                end
                if rng:random() < opts.orePockets then
                    g:ellipse(cx, cy, 2.2, 1.6, "pocket")
                    for _ = 1, 4 do
                        local ox, oy = cx + rng:random(-2, 2), cy + rng:random(-2, 2)
                        if g:get(ox, oy) == "rock" then g:set(ox, oy, "ore") end
                    end
                end
            end
        end
    end

    -- Sortumat: lyhyitä soraosuuksia käytävissä (kuljettavia mutta hitaita)
    g:each(function(x, y, v)
        if (v == "rail" or v == "floor") and rng:random() < opts.caveIns * 0.05 then
            for k = 0, rng:random(2, 4) do
                if g:get(x + k, y) == "rail" or g:get(x + k, y) == "floor" then g:set(x + k, y, "rubble") end
            end
        end
    end)

    g:border("rock")
    local tiles = {
        rock = opts.wall, floor = opts.floor, rail = opts.rail, shaft = "metal_floor",
        pocket = opts.floor, ore = opts.ore, rubble = "rubble",
    }
    g:paint(map, reserved, function(v) return tiles[v] end)
end

return M
