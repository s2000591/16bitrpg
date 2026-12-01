-- Labyrintit. Labyrintti tehdään ensin solujen verkkona (mitkä solut ovat
-- yhteydessä toisiinsa) ja maalataan sitten karttaan halutulla käytävän
-- leveydellä. Algoritmi määrää labyrintin luonteen:
--
--   backtracker  syvyyshaku: pitkiä mutkittelevia käytäviä, vähän umpikujia
--   prim         paljon lyhyitä umpikujia, "pörröinen"
--   growing_tree backtrackerin ja primin välimuoto (newest = 0..1)
--   kruskal      satunnaiset seinät auki: tasainen, paljon lyhyitä haaroja
--   wilson       tasajakautunut: jokainen mahdollinen labyrintti yhtä todennäköinen
--   binary_tree  vinouma koilliseen: pohjois- ja itäreunalla suorat käytävät
--   sidewinder   vaakasuuntaisia juoksuja, pohjoisreuna suora
local mapgen = require("engine.mapgen")
local bit = require("bit")

local N, E, S, W = 1, 2, 4, 8
local DX = { [N] = 0, [E] = 1, [S] = 0, [W] = -1 }
local DY = { [N] = -1, [E] = 0, [S] = 1, [W] = 0 }
local OPP = { [N] = S, [E] = W, [S] = N, [W] = E }
local DIRS = { N, E, S, W }

local M = {
    description = "Labyrintit seitsemällä algoritmilla, säädettävä käytävän leveys ja silmukat",
    params = {
        { "algorithm", "backtracker", "backtracker | prim | growing_tree | kruskal | wilson | binary_tree | sidewinder" },
        { "newest", 0.75, "growing_tree: todennäköisyys jatkaa uusimmasta solusta (1 = backtracker, 0 = prim)" },
        { "corridor", 1, "käytävän leveys ruutuina" },
        { "braid", 0, "osuus umpikujista, joihin puhkaistaan lisäyhteys (0..1, silmukat)" },
        { "sparse", 0, "montako kertaa umpikujat karsitaan pois (harvempi labyrintti)" },
        { "wall", "wall", "seinäruutu" },
        { "floor", "floor", "lattiaruutu" },
        { "width", 61, "leveys ruutuina" },
        { "height", 41, "korkeus ruutuina" },
    },
}

-- Solujen verkko ------------------------------------------------------------

local function newMaze(cw, ch, blocked)
    return { cw = cw, ch = ch, open = {}, blocked = blocked }
end

local function idx(m, i, j) return j * m.cw + i end

local function valid(m, i, j)
    return i >= 0 and j >= 0 and i < m.cw and j < m.ch and not m.blocked[idx(m, i, j)]
end

local function link(m, i, j, d)
    local a, b = idx(m, i, j), idx(m, i + DX[d], j + DY[d])
    m.open[a] = bit.bor(m.open[a] or 0, d)
    m.open[b] = bit.bor(m.open[b] or 0, OPP[d])
end

local function unlink(m, i, j, d)
    local a, b = idx(m, i, j), idx(m, i + DX[d], j + DY[d])
    m.open[a] = bit.band(m.open[a] or 0, bit.bnot(d))
    m.open[b] = bit.band(m.open[b] or 0, bit.bnot(OPP[d]))
end

local function linked(m, i, j, d) return bit.band(m.open[idx(m, i, j)] or 0, d) ~= 0 end

local function degree(m, i, j)
    local n = 0
    for _, d in ipairs(DIRS) do if linked(m, i, j, d) then n = n + 1 end end
    return n
end

local function shuffled(rng, list)
    local t = { unpack(list) }
    for i = #t, 2, -1 do
        local k = rng:random(i)
        t[i], t[k] = t[k], t[i]
    end
    return t
end

local function cells(m)
    local list = {}
    for j = 0, m.ch - 1 do
        for i = 0, m.cw - 1 do
            if valid(m, i, j) then table.insert(list, { i, j }) end
        end
    end
    return list
end

-- Algoritmit ----------------------------------------------------------------

local algorithms = {}

-- Kasvava puu: valitaan aktiivinen solu listalta (uusin tai satunnainen)
function algorithms.growing_tree(m, rng, newest)
    local all = cells(m)
    if #all == 0 then return end
    local visited = {}
    local start = all[rng:random(#all)]
    local active = { start }
    visited[idx(m, start[1], start[2])] = true
    while #active > 0 do
        local k = (rng:random() < newest) and #active or rng:random(#active)
        local c = active[k]
        local moved = false
        for _, d in ipairs(shuffled(rng, DIRS)) do
            local ni, nj = c[1] + DX[d], c[2] + DY[d]
            if valid(m, ni, nj) and not visited[idx(m, ni, nj)] then
                link(m, c[1], c[2], d)
                visited[idx(m, ni, nj)] = true
                table.insert(active, { ni, nj })
                moved = true
                break
            end
        end
        if not moved then table.remove(active, k) end
    end
end

function algorithms.backtracker(m, rng) algorithms.growing_tree(m, rng, 1) end
function algorithms.prim(m, rng) algorithms.growing_tree(m, rng, 0) end

-- Kruskal: kaikki seinät satunnaisessa järjestyksessä, avataan jos yhdistää
-- kaksi eri joukkoa (union-find)
function algorithms.kruskal(m, rng)
    local parent = {}
    local function find(a)
        while parent[a] and parent[a] ~= a do a = parent[a] end
        return a
    end
    local edges = {}
    for _, c in ipairs(cells(m)) do
        parent[idx(m, c[1], c[2])] = idx(m, c[1], c[2])
        for _, d in ipairs({ E, S }) do
            if valid(m, c[1] + DX[d], c[2] + DY[d]) then table.insert(edges, { c[1], c[2], d }) end
        end
    end
    edges = shuffled(rng, edges)
    for _, e in ipairs(edges) do
        local a = find(idx(m, e[1], e[2]))
        local b = find(idx(m, e[1] + DX[e[3]], e[2] + DY[e[3]]))
        if a ~= b then
            parent[a] = b
            link(m, e[1], e[2], e[3])
        end
    end
end

-- Wilson: silmukat poistavat satunnaiskävelyt kohti jo valmista puuta
function algorithms.wilson(m, rng)
    local all = cells(m)
    if #all == 0 then return end
    local inTree = {}
    local first = all[rng:random(#all)]
    inTree[idx(m, first[1], first[2])] = true
    local remaining = {}
    for _, c in ipairs(all) do if not inTree[idx(m, c[1], c[2])] then table.insert(remaining, c) end end
    remaining = shuffled(rng, remaining)
    for _, start in ipairs(remaining) do
        if not inTree[idx(m, start[1], start[2])] then
            local dirOf = {}
            local ci, cj = start[1], start[2]
            while not inTree[idx(m, ci, cj)] do
                local options = {}
                for _, d in ipairs(DIRS) do
                    if valid(m, ci + DX[d], cj + DY[d]) then table.insert(options, d) end
                end
                local d = options[rng:random(#options)]
                dirOf[idx(m, ci, cj)] = d -- uusin suunta korvaa vanhan = silmukka poistuu
                ci, cj = ci + DX[d], cj + DY[d]
            end
            ci, cj = start[1], start[2]
            while not inTree[idx(m, ci, cj)] do
                local d = dirOf[idx(m, ci, cj)]
                link(m, ci, cj, d)
                inTree[idx(m, ci, cj)] = true
                ci, cj = ci + DX[d], cj + DY[d]
            end
        end
    end
end

-- Binääripuu: jokainen solu avaa joko pohjoiseen tai itään
function algorithms.binary_tree(m, rng)
    for _, c in ipairs(cells(m)) do
        local options = {}
        for _, d in ipairs({ N, E }) do
            if valid(m, c[1] + DX[d], c[2] + DY[d]) then table.insert(options, d) end
        end
        if #options > 0 then link(m, c[1], c[2], options[rng:random(#options)]) end
    end
end

-- Sidewinder: rivi kerrallaan, juoksuja itään ja välillä yksi aukko pohjoiseen
function algorithms.sidewinder(m, rng)
    for j = 0, m.ch - 1 do
        local run = {}
        for i = 0, m.cw - 1 do
            if valid(m, i, j) then
                table.insert(run, i)
                local canEast = valid(m, i + 1, j)
                local canNorth = j > 0
                if canEast and (not canNorth or rng:random() < 0.5) then
                    link(m, i, j, E)
                else
                    if canNorth then
                        local options = {}
                        for _, ri in ipairs(run) do
                            if valid(m, ri, j - 1) then table.insert(options, ri) end
                        end
                        if #options > 0 then link(m, options[rng:random(#options)], j, N) end
                    end
                    run = {}
                end
            else
                run = {}
            end
        end
    end
end

-- Jälkikäsittely ------------------------------------------------------------

-- Puhkaisee osan umpikujista: syntyy silmukoita ja vaihtoehtoisia reittejä
local function braid(m, rng, amount)
    for _, c in ipairs(shuffled(rng, cells(m))) do
        if degree(m, c[1], c[2]) == 1 and rng:random() < amount then
            local options, best = {}, {}
            for _, d in ipairs(DIRS) do
                local ni, nj = c[1] + DX[d], c[2] + DY[d]
                if valid(m, ni, nj) and not linked(m, c[1], c[2], d) then
                    table.insert(options, d)
                    if degree(m, ni, nj) == 1 then table.insert(best, d) end -- kaksi umpikujaa kerralla
                end
            end
            local pick = #best > 0 and best or options
            if #pick > 0 then link(m, c[1], c[2], pick[rng:random(#pick)]) end
        end
    end
end

-- Karsii umpikujat: umpikujasolu suljetaan kokonaan
local function sparsify(m, times)
    for _ = 1, times do
        local ends = {}
        for _, c in ipairs(cells(m)) do
            if degree(m, c[1], c[2]) == 1 then table.insert(ends, c) end
        end
        for _, c in ipairs(ends) do
            for _, d in ipairs(DIRS) do
                if linked(m, c[1], c[2], d) then unlink(m, c[1], c[2], d) end
            end
            m.blocked[idx(m, c[1], c[2])] = true
        end
    end
end

-- Generointi ----------------------------------------------------------------

function M.generate(map, opts, rng, reserved)
    local k = math.max(1, opts.corridor)
    local step = k + 1
    local cw = math.floor((map.width - 1) / step)
    local ch = math.floor((map.height - 1) / step)

    -- Solu on estetty, jos sen alue osuu varattuun alueeseen
    local blocked = {}
    for j = 0, ch - 1 do
        for i = 0, cw - 1 do
            local x0, y0 = i * step + 1, j * step + 1
            for y = y0, y0 + k - 1 do
                for x = x0, x0 + k - 1 do
                    if mapgen.isReserved(reserved, x, y) then blocked[j * cw + i] = true end
                end
            end
        end
    end

    local m = newMaze(cw, ch, blocked)
    local algo = algorithms[opts.algorithm]
    assert(algo, "Unknown maze algorithm: " .. tostring(opts.algorithm))
    algo(m, rng, opts.newest)
    if opts.braid > 0 then braid(m, rng, opts.braid) end
    if opts.sparse > 0 then sparsify(m, opts.sparse) end

    -- Maalaus: solut k×k, aukot k×1 solujen välissä
    for j = 0, ch - 1 do
        for i = 0, cw - 1 do
            if valid(m, i, j) and (m.open[idx(m, i, j)] or 0) ~= 0 then
                local x0, y0 = i * step + 1, j * step + 1
                for y = y0, y0 + k - 1 do
                    for x = x0, x0 + k - 1 do map:set(x, y, opts.floor) end
                end
                if linked(m, i, j, E) then
                    for y = y0, y0 + k - 1 do map:set(x0 + k, y, opts.floor) end
                end
                if linked(m, i, j, S) then
                    for x = x0, x0 + k - 1 do map:set(x, y0 + k, opts.floor) end
                end
            end
        end
    end
end

-- Valmiit esimerkit (esikatselu ja dokumentaatio)
M.presets = {
    { name = "backtracker", algorithm = "backtracker" },
    { name = "prim", algorithm = "prim" },
    { name = "growing_tree", algorithm = "growing_tree", newest = 0.5 },
    { name = "kruskal", algorithm = "kruskal" },
    { name = "wilson", algorithm = "wilson" },
    { name = "binary_tree", algorithm = "binary_tree" },
    { name = "sidewinder", algorithm = "sidewinder" },
    { name = "wide_braided", algorithm = "backtracker", corridor = 2, braid = 0.6 },
    { name = "sparse", algorithm = "prim", sparse = 6, braid = 0.3 },
}

M.algorithms = algorithms
return M
