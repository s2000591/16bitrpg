-- Wave Function Collapse (Maxim Guminin "overlapping model").
--
-- Generaattori oppii käsin piirretystä esimerkistä: esimerkistä poimitaan
-- kaikki N×N-kokoiset palat (myös käännettyinä ja peilattuina), ja lopputulos
-- kootaan niin, että jokainen sen N×N-pala esiintyy esimerkissä. Ruutu
-- kerrallaan valitaan se kohta, jossa on vähiten vaihtoehtoja, arvotaan pala
-- ja rajoitukset leviävät naapureihin (kuin sudokussa). Ristiriidan sattuessa
-- aloitetaan alusta.
--
-- Esimerkit ovat tekstiä: merkki = ruutu (legend). Oman esimerkin voi antaa
-- kentässä: sample = { "#####", "#...#", ... }, legend = { ["#"] = "wall", ... }
local Grid = require("engine.grid")

local SAMPLES = {
    rooms = {
        legend = { ["#"] = "metal_wall", ["."] = "metal_floor", ["+"] = "hazard_floor" },
        rows = {
            "################",
            "#......#.......#",
            "#......#.......#",
            "#......+.......#",
            "#......#.......#",
            "###+######+#####",
            "#......#.......#",
            "#......#.......#",
            "#......+.......#",
            "#......#.......#",
            "################",
        },
    },
    caves = {
        legend = { ["#"] = "rock", ["."] = "floor", ["~"] = "water", [","] = "moss" },
        rows = {
            "################",
            "###....###...###",
            "##......#.....##",
            "#....~~........#",
            "#...~~~~..,,...#",
            "##...~~..,,,..##",
            "###......,,..###",
            "####...#.....###",
            "###...###....###",
            "##.....#......##",
            "#..............#",
            "################",
        },
    },
    village = {
        legend = { ["#"] = "house_wall", ["."] = "wood_floor", [","] = "grass", ["="] = "path", ["T"] = "tree", ["c"] = "crops" },
        rows = {
            ",,,,,,,,,,,,,,,,",
            ",#####,,,,T,,,,,",
            ",#...#,,,,,,cccc",
            ",#...#,,T,,,cccc",
            ",##.##,,,,,,cccc",
            ",,,=,,,,,,,,,,,,",
            "===============,",
            ",,,,,,,=,,,,,,,,",
            ",T,,,,#####,,T,,",
            ",,,,,,#...#,,,,,",
            ",,T,,,##.##,,,,,",
            ",,,,,,,,=,,,,,T,",
        },
    },
    pipes = {
        legend = { ["#"] = "pipe", ["."] = "metal_floor", ["x"] = "metal_wall" },
        rows = {
            "xxxxxxxxxxxxxx",
            "x............x",
            "x.####...###.x",
            "x.#..#...#...x",
            "x.#..#####...x",
            "x.#......#...x",
            "x.####...#.x.x",
            "x......xxx...x",
            "xxxxxxxxxxxxxx",
        },
    },
}

local M = {
    description = "Wave Function Collapse: oppii rakenteen käsin piirretystä esimerkistä",
    params = {
        { "sample", "rooms", "esimerkki: rooms | caves | village | pipes, tai oma taulukko rivejä" },
        { "legend", nil, "omalle esimerkille: merkki -> ruutu" },
        { "N", 3, "palan koko (2-4); isompi = uskollisempi esimerkille, hitaampi" },
        { "symmetry", 8, "1 = vain alkuperäinen, 2 = + peilaus, 8 = kaikki käännöt ja peilaukset" },
        { "tries", 10, "uudelleenyrityksiä ristiriidan sattuessa" },
        { "wall", "rock", "reunan ja epäonnistumisen täyte" },
        { "floor", "floor", "yhdistämisen ruutu" },
        { "width", 48, "leveys" },
        { "height", 32, "korkeus" },
    },
    presets = {
        { name = "rooms", sample = "rooms", floor = "metal_floor", wall = "metal_wall" },
        { name = "caves", sample = "caves" },
        { name = "village", sample = "village", floor = "path", wall = "tree", symmetry = 2 },
        { name = "pipes", sample = "pipes", floor = "metal_floor", wall = "metal_wall" },
    },
}

-- Palojen poiminta esimerkistä ---------------------------------------------

local function patternsFrom(rows, N, symmetry)
    local sh, sw = #rows, #rows[1]
    for _, r in ipairs(rows) do assert(#r == sw, "WFC sample rows must have equal length") end
    local function at(x, y) return rows[(y % sh) + 1]:sub((x % sw) + 1, (x % sw) + 1) end
    local patterns, index, weights = {}, {}, {}
    local function add(p)
        local key = table.concat(p)
        if index[key] then
            weights[index[key]] = weights[index[key]] + 1
        else
            table.insert(patterns, p)
            index[key] = #patterns
            weights[#patterns] = 1
        end
    end
    local function rotate(p)
        local r = {}
        for y = 0, N - 1 do for x = 0, N - 1 do r[y * N + x + 1] = p[(N - 1 - x) * N + y + 1] end end
        return r
    end
    local function reflect(p)
        local r = {}
        for y = 0, N - 1 do for x = 0, N - 1 do r[y * N + x + 1] = p[y * N + (N - 1 - x) + 1] end end
        return r
    end
    -- Esimerkki käsitellään jatkuvana (reunat jatkuvat vastakkaiselta puolelta),
    -- jolloin jokaiselle palalle löytyy jatko eikä ristiriitoja synny helposti
    for y = 0, sh - 1 do
        for x = 0, sw - 1 do
            local p = {}
            for dy = 0, N - 1 do for dx = 0, N - 1 do p[dy * N + dx + 1] = at(x + dx, y + dy) end end
            local variants = { p, reflect(p) }
            for _ = 1, 3 do
                local last = variants[#variants - 1]
                local r = rotate(last)
                table.insert(variants, r)
                table.insert(variants, reflect(r))
            end
            for i = 1, math.min(symmetry, 8) do add(variants[i]) end
        end
    end
    return patterns, weights
end

-- Sopivatko palat a ja b päällekkäin, kun b on siirretty (dx, dy)
local function agrees(a, b, dx, dy, N)
    local xmin, xmax = math.max(0, dx), math.min(N, N + dx)
    local ymin, ymax = math.max(0, dy), math.min(N, N + dy)
    for y = ymin, ymax - 1 do
        for x = xmin, xmax - 1 do
            if a[y * N + x + 1] ~= b[(y - dy) * N + (x - dx) + 1] then return false end
        end
    end
    return true
end

local DX = { -1, 0, 1, 0 }
local DY = { 0, 1, 0, -1 }
local OPP = { 3, 4, 1, 2 }

-- Yksi ajo. Palauttaa palan numeron jokaiselle aaltoruudulle tai nil.
local function run(W, H, patterns, weights, propagator, rng)
    local T = #patterns
    local wave, compatible, count, sumW = {}, {}, {}, {}
    local logW = {}
    for t = 1, T do logW[t] = weights[t] * math.log(weights[t]) end
    local totalW, totalLog = 0, 0
    for t = 1, T do totalW = totalW + weights[t]; totalLog = totalLog + logW[t] end
    for i = 1, W * H do
        local wv, cp = {}, {}
        for t = 1, T do
            wv[t] = true
            cp[t] = { #propagator[OPP[1]][t], #propagator[OPP[2]][t], #propagator[OPP[3]][t], #propagator[OPP[4]][t] }
        end
        wave[i], compatible[i], count[i], sumW[i] = wv, cp, T, totalW
    end
    local stack = {}
    local function ban(i, t)
        wave[i][t] = false
        compatible[i][t] = { 0, 0, 0, 0 }
        count[i] = count[i] - 1
        sumW[i] = sumW[i] - weights[t]
        table.insert(stack, { i, t })
    end

    while true do
        -- vähiten vaihtoehtoja (pieni satunnaisuus tasatilanteisiin)
        local best, bi = math.huge, nil
        for i = 1, W * H do
            local c = count[i]
            if c == 0 then return nil end
            if c > 1 then
                local e = c + rng:random() * 0.5
                if e < best then best, bi = e, i end
            end
        end
        if not bi then break end
        -- painotettu arvonta
        local r = rng:random() * sumW[bi]
        local chosen
        for t = 1, T do
            if wave[bi][t] then
                r = r - weights[t]
                if r <= 0 then chosen = t break end
            end
        end
        chosen = chosen or (function() for t = T, 1, -1 do if wave[bi][t] then return t end end end)()
        for t = 1, T do
            if wave[bi][t] and t ~= chosen then ban(bi, t) end
        end
        -- leviäminen
        while #stack > 0 do
            local item = table.remove(stack)
            local i, t = item[1], item[2]
            local x, y = (i - 1) % W, math.floor((i - 1) / W)
            for d = 1, 4 do
                local nx, ny = x + DX[d], y + DY[d]
                if nx >= 0 and ny >= 0 and nx < W and ny < H then
                    local ni = ny * W + nx + 1
                    local comp = compatible[ni]
                    for _, t2 in ipairs(propagator[d][t]) do
                        local c = comp[t2]
                        c[d] = c[d] - 1
                        if c[d] == 0 and wave[ni][t2] then
                            ban(ni, t2)
                            if count[ni] == 0 then return nil end
                        end
                    end
                end
            end
        end
    end
    local result = {}
    for i = 1, W * H do
        for t = 1, T do if wave[i][t] then result[i] = t break end end
    end
    return result
end

function M.generate(map, opts, rng, reserved)
    local sample = opts.sample
    local legend = opts.legend
    local rows
    if type(sample) == "string" then
        assert(SAMPLES[sample], "Unknown WFC sample: " .. sample)
        rows, legend = SAMPLES[sample].rows, legend or SAMPLES[sample].legend
    else
        rows = sample
    end
    local N = opts.N
    local patterns, weights = patternsFrom(rows, N, opts.symmetry)
    -- propagator[d][t] = palat, jotka sopivat palan t viereen suunnassa d
    local propagator = {}
    for d = 1, 4 do
        propagator[d] = {}
        for t = 1, #patterns do
            local list = {}
            for t2 = 1, #patterns do
                if agrees(patterns[t], patterns[t2], DX[d], DY[d], N) then table.insert(list, t2) end
            end
            propagator[d][t] = list
        end
    end

    local W, H = map.width - N + 1, map.height - N + 1
    local result
    for _ = 1, opts.tries do
        result = run(W, H, patterns, weights, propagator, rng)
        if result then break end
    end
    if not result then return end -- jää täytteeksi; yhdistäminen tekee loput

    local g = Grid.new(map.width, map.height, nil)
    for y = 0, H - 1 do
        for x = 0, W - 1 do
            local p = patterns[result[y * W + x + 1]]
            -- palan vasen yläkulma; reunoilla koko pala
            local maxDy = (y == H - 1) and N - 1 or 0
            local maxDx = (x == W - 1) and N - 1 or 0
            for dy = 0, maxDy do
                for dx = 0, maxDx do
                    g:set(x + dx, y + dy, legend[p[dy * N + dx + 1]])
                end
            end
        end
    end
    g:border(opts.wall)
    g:paint(map, reserved, function(v) return v end)
end

M.SAMPLES = SAMPLES
return M
