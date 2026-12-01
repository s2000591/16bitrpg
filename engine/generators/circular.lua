-- Pyöreä labyrintti (theta maze): renkaita keskuksen ympärillä, ja
-- ulommissa renkaissa enemmän soluja. Keskellä on avoin sali (minotaurin
-- pesä?). Labyrintti on virittävä puu (syvyyshaku), joten keskelle on
-- tasan yksi reitti, ellei braid-asetus lisää silmukoita.
local M = {
    description = "Pyöreä labyrintti renkaineen ja keskussaleineen",
    params = {
        { "rings", 9, "renkaiden määrä (kartan koko rajoittaa)" },
        { "corridor", 2, "käytävän leveys ruutuina" },
        { "centerRadius", 3.5, "keskussalin säde ruutuina" },
        { "cellArc", 6, "tavoiteltu solun kaaren pituus ruutuina (pienempi = enemmän soluja)" },
        { "braid", 0.1, "lisäaukkojen osuus" },
        { "wallThickness", 1.5, "seinän paksuus (alle 1.4 vuotaa vinoissa kohdissa)" },
        { "wall", "wall", "seinäruutu" },
        { "floor", "floor", "lattiaruutu" },
        { "centerFloor", "metal_floor", "keskussalin lattia" },
        { "width", 61, "leveys" },
        { "height", 61, "korkeus" },
    },
    presets = {
        { name = "classic" },
        { name = "tight", corridor = 1, rings = 14, cellArc = 4, braid = 0 },
        { name = "wide_open", corridor = 3, rings = 6, braid = 0.35, cellArc = 8 },
    },
}

function M.generate(map, opts, rng, reserved)
    local w, h = map.width, map.height
    local cx, cy = (w - 1) / 2, (h - 1) / 2
    local T = opts.wallThickness
    local R = opts.corridor + T                          -- renkaan paksuus (käytävä + seinä)
    local rings = math.min(opts.rings, math.floor((math.min(w, h) / 2 - opts.centerRadius - 1) / R))
    local isReserved = require("engine.mapgen").isReserved

    -- Solujen määrä renkaittain: tuplataan, kun kaari kasvaa liian pitkäksi
    local counts = {}
    local n = math.max(4, math.floor(2 * math.pi * (opts.centerRadius + R / 2) / opts.cellArc))
    for i = 1, rings do
        local radius = opts.centerRadius + (i - 0.5) * R
        if 2 * math.pi * radius / n > opts.cellArc * 2 then n = n * 2 end
        counts[i] = n
    end

    -- Linkit: out[i][j] = solu avautuu sisäänpäin, cw[i][j] = avautuu seuraavaan soluun
    local inward, cw, visited = {}, {}, {}
    for i = 1, rings do inward[i], cw[i], visited[i] = {}, {}, {} end
    local function parentOf(i, j) return math.floor(j * counts[i - 1] / counts[i]) end

    -- Syvyyshaku renkaiden verkossa (keskus on rengas 0, yksi solmu)
    local stack = { { rings, rng:random(0, counts[rings] - 1) } }
    visited[rings][stack[1][2]] = true
    local centerDone = false
    while #stack > 0 do
        local c = stack[#stack]
        local i, j = c[1], c[2]
        local options = {}
        local cn = counts[i]
        local function try(ni, nj, kind)
            if ni >= 1 and ni <= rings and not visited[ni][nj] then table.insert(options, { ni, nj, kind }) end
        end
        try(i, (j + 1) % cn, "cw")
        try(i, (j - 1) % cn, "ccw")
        if i > 1 then try(i - 1, parentOf(i, j), "in") end
        if i < rings then
            for k = 0, counts[i + 1] - 1 do
                if parentOf(i + 1, k) == j then try(i + 1, k, "out") end
            end
        end
        if i == 1 and not centerDone then table.insert(options, { 0, 0, "center" }) end
        if #options == 0 then
            table.remove(stack)
        else
            local o = options[rng:random(#options)]
            if o[3] == "center" then
                centerDone = true
                inward[1][j] = true
            else
                if o[3] == "cw" then cw[i][j] = true
                elseif o[3] == "ccw" then cw[i][o[2]] = true
                elseif o[3] == "in" then inward[i][j] = true
                elseif o[3] == "out" then inward[o[1]][o[2]] = true end
                visited[o[1]][o[2]] = true
                table.insert(stack, { o[1], o[2] })
            end
        end
    end
    -- Silmukat
    for i = 1, rings do
        for j = 0, counts[i] - 1 do
            if rng:random() < opts.braid then
                if rng:random() < 0.5 then cw[i][j] = true elseif i > 1 then inward[i][j] = true end
            end
        end
    end

    -- Rasterointi: jokaiselle ruudulle rengas, solu ja sijainti solun sisällä
    local ring0 = opts.centerRadius
    for ty = 0, h - 1 do
        for tx = 0, w - 1 do
            if not isReserved(reserved, tx, ty) then
                local dx, dy = tx - cx, ty - cy
                local r = math.sqrt(dx * dx + dy * dy)
                local tile = opts.wall
                if r <= ring0 then
                    tile = opts.centerFloor
                else
                    local i = math.floor((r - ring0) / R) + 1
                    if i <= rings then
                        local radial = (r - ring0) - (i - 1) * R      -- 0..R, seinä alussa
                        local a = (math.atan2(dy, dx) + math.pi * 2) % (math.pi * 2)
                        local cn = counts[i]
                        local j = math.floor(a / (2 * math.pi) * cn) % cn
                        local arcPos = (a - j * 2 * math.pi / cn) * r -- kaaren pituus solun alusta
                        local arcLen = 2 * math.pi / cn * r
                        local open = true
                        if radial < T then
                            -- sisäseinä: aukko keskellä solua, jos linkki sisäänpäin
                            local mid = math.abs(arcPos - arcLen / 2)
                            open = inward[i][j] and mid < opts.corridor / 2 + 0.3
                        elseif arcPos < T then
                            -- seinä edellisen solun kanssa
                            open = cw[i][(j - 1) % cn] == true
                        end
                        if open then tile = opts.floor end
                    end
                end
                map:set(tx, ty, tile)
            end
        end
    end
end

return M
