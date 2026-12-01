-- Voronoi-luolat: satunnaiset pisteet, ja jokainen ruutu kuuluu lähimpään
-- pisteeseen. Solujen rajoista tulee seiniä, ja solujen välille avataan
-- käytävät virittävän puun mukaan (kaikkialle pääsee) sekä muutama
-- ylimääräinen. Lloyd-relaksaatio tasoittaa solujen kokoja.
--
-- Osa soluista saa erikoislattian (vesi, kuilu, sammal), joten syntyy
-- vaihtelevia "huoneita", jotka eivät ole suorakulmioita.
local Grid = require("engine.grid")

local M = {
    description = "Voronoi-solut huoneina, Lloyd-relaksaatio, erikoissolut (vesi, kuilu, sammal)",
    params = {
        { "cells", 40, "solujen määrä" },
        { "relax", 2, "Lloyd-relaksaatiokierrokset (tasaisempi koko)" },
        { "wallWidth", 1.7, "seinän paksuus solujen välissä" },
        { "doorWidth", 1.0, "käytävän puolileveys" },
        { "extraDoors", 0.2, "ylimääräiset yhteydet" },
        { "special", { water = 0.08, chasm = 0.05, moss = 0.12 }, "erikoissolujen todennäköisyydet" },
        { "wall", "rock", "seinä" },
        { "floor", "floor", "lattia" },
        { "width", 80, "leveys" },
        { "height", 50, "korkeus" },
    },
    presets = {
        { name = "caverns" },
        { name = "many_small", cells = 90, relax = 1, doorWidth = 0.6 },
        { name = "few_big", cells = 14, relax = 3, extraDoors = 0.4, wallWidth = 2.4 },
        { name = "raw", cells = 45, relax = 0 },
    },
}

local function nearest(points, x, y)
    local best, second, bi = math.huge, math.huge, 1
    for i, p in ipairs(points) do
        local d = (p[1] - x) ^ 2 + (p[2] - y) ^ 2
        if d < best then second, best, bi = best, d, i
        elseif d < second then second = d end
    end
    return bi, math.sqrt(best), math.sqrt(second)
end

function M.generate(map, opts, rng, reserved)
    local w, h = map.width, map.height
    local points = {}
    for _ = 1, opts.cells do
        table.insert(points, { 2 + rng:random() * (w - 4), 2 + rng:random() * (h - 4) })
    end
    -- Lloyd: siirretään piste solunsa painopisteeseen
    for _ = 1, opts.relax do
        local sx, sy, n = {}, {}, {}
        for y = 0, h - 1 do
            for x = 0, w - 1 do
                local i = nearest(points, x, y)
                sx[i] = (sx[i] or 0) + x; sy[i] = (sy[i] or 0) + y; n[i] = (n[i] or 0) + 1
            end
        end
        for i, p in ipairs(points) do
            if n[i] then p[1], p[2] = sx[i] / n[i], sy[i] / n[i] end
        end
    end

    local owner, edge = Grid.new(w, h, 0), Grid.new(w, h, false)
    for y = 0, h - 1 do
        for x = 0, w - 1 do
            local i, d1, d2 = nearest(points, x, y)
            owner:set(x, y, i)
            edge:set(x, y, d2 - d1 < opts.wallWidth)
        end
    end

    -- Naapurit ja virittävä puu (satunnainen Prim)
    local nb = {}
    owner:each(function(x, y, a)
        for _, d in ipairs(Grid.DIRS4) do
            local b = owner:get(x + d[1], y + d[2])
            if b and b ~= a then nb[a] = nb[a] or {}; nb[a][b] = true end
        end
    end)
    local inTree, links, frontier = { [1] = true }, {}, {}
    local function addFrontier(a)
        for b in pairs(nb[a] or {}) do table.insert(frontier, { a, b }) end
    end
    addFrontier(1)
    while #frontier > 0 do
        local e = table.remove(frontier, rng:random(#frontier))
        if not inTree[e[2]] then
            inTree[e[2]] = true
            table.insert(links, e)
            addFrontier(e[2])
        elseif rng:random() < opts.extraDoors / 4 then
            table.insert(links, e)
        end
    end

    -- Erikoissolut (ei yhteyksien vuoksi kiinteitä: vesi ja kuilu ovat esteitä)
    local kind = {}
    for i = 1, #points do
        local r = rng:random()
        local acc = 0
        for name, p in pairs(opts.special) do
            acc = acc + p
            if r < acc then kind[i] = name break end
        end
    end

    local g = Grid.new(w, h, "wall")
    owner:each(function(x, y, a)
        if not edge:get(x, y) then g:set(x, y, kind[a] or "floor") end
    end)
    for _, e in ipairs(links) do
        local pa, pb = points[e[1]], points[e[2]]
        g:brushLine(pa[1], pa[2], pb[1], pb[2], opts.doorWidth > 0.8 and 1 or 0, "door")
    end
    -- Ovikäytävä vain seinien kohdalle; solujen sisällä alkuperäinen lattia säilyy
    g:each(function(x, y, v)
        if v == "door" and not edge:get(x, y) then
            g:set(x, y, kind[owner:get(x, y)] == "water" and "bridge"
                or kind[owner:get(x, y)] == "chasm" and "bridge" or (kind[owner:get(x, y)] or "floor"))
        end
    end)
    g:border("wall")
    local tiles = { wall = opts.wall, floor = opts.floor, door = opts.floor }
    g:paint(map, reserved, function(v) return tiles[v] or v end)
end

return M
