-- Musiikista kartta: äänitiedosto analysoidaan, ja kanjoni seuraa biisiä
-- vasemmalta oikealle (x-akseli = aika).
--
--   * kokonaisvoimakkuus (RMS)   -> kanjonin leveys: hiljainen kohta on kapea
--                                   sola, drop leveä halli
--   * basso (alipäästö)          -> kanjonin korkeusasema ja joki pohjalla
--   * iskut (voimakkuuden nousu) -> pilarit ja kivet kanjonissa
--   * diskantti (ylipäästö)      -> kristalleja seinämiin
--   * breakdown (ei bassoa)      -> avoin aukio, sammalta
--
-- Kokeile omalla biisillä: file = "data/music/oma.ogg". Demo on
-- tools/make_demo_track.py:n tekemä goa-pätkä.
local Grid = require("engine.grid")

local M = {
    description = "Musiikista kartta: äänitiedoston voimakkuus, basso, iskut ja diskantti kanjoniksi",
    params = {
        { "file", "data/music/demo_goa.wav", "äänitiedosto (wav/ogg/mp3)" },
        { "widthScale", 1.0, "kanjonin leveyden kerroin" },
        { "pillars", 0.6, "iskujen herkkyys pilareille (0 = ei pilareita)" },
        { "river", true, "basso tekee joen pohjalle" },
        { "wall", "rock", "kanjonin seinät" },
        { "floor", "floor", "kanjonin pohja" },
        { "width", 160, "leveys (aikaa vasemmalta oikealle)" },
        { "height", 48, "korkeus" },
    },
    presets = {
        { name = "demo_goa" },
        { name = "lava_canyon", wall = "sandstone", floor = "cracked_earth", pillars = 1.0 },
    },
}

-- Analyysi: palauttaa sarakkeittain { rms, low, high, onset } (0..1)
function M.analyse(path, columns)
    local ok, sd = pcall(love.sound.newSoundData, path)
    if not ok then return nil, sd end
    local count, ch = sd:getSampleCount(), sd:getChannelCount()
    local per = math.max(1, math.floor(count / columns))
    local cols = {}
    local lp, hpPrev, prevRms = 0, 0, 0
    local a = 0.02 -- alipäästön kerroin (~50 Hz 16 kHz:llä... suuntaa antava)
    for c = 1, columns do
        local sum, low, high = 0, 0, 0
        local start = (c - 1) * per
        local stepN = math.max(1, math.floor(per / 2000)) -- harvennus pitkille biiseille
        local nUsed = 0
        for i = start, math.min(count - 1, start + per - 1), stepN do
            local v = sd:getSample(i * ch) -- vasen kanava
            sum = sum + v * v
            lp = lp + a * (v - lp)
            low = low + lp * lp
            local hp = v - lp
            high = high + (hp - hpPrev) ^ 2
            hpPrev = hp
            nUsed = nUsed + 1
        end
        local rms = math.sqrt(sum / nUsed)
        cols[c] = { rms = rms, low = math.sqrt(low / nUsed), high = math.sqrt(high / nUsed), onset = math.max(0, rms - prevRms) }
        prevRms = rms
    end
    -- normalisointi 0..1
    for _, key in ipairs({ "rms", "low", "high", "onset" }) do
        local mx = 0.0001
        for _, c in ipairs(cols) do mx = math.max(mx, c[key]) end
        for _, c in ipairs(cols) do c[key] = c[key] / mx end
    end
    return cols
end

function M.generate(map, opts, rng, reserved)
    local w, h = map.width, map.height
    local cols = M.analyse(opts.file, w)
    local g = Grid.new(w, h, "wall")
    if not cols then
        -- ei äänitiedostoa: tasainen kanjoni
        g:rect(1, math.floor(h / 2) - 4, w - 2, 8, "floor")
        g:paint(map, reserved, function(v) return v == "wall" and opts.wall or opts.floor end)
        return
    end
    -- pehmennys, ettei kanjoni ole sahalaitainen
    local function smooth(key, k)
        local out = {}
        for i = 1, w do
            local s, n = 0, 0
            for j = math.max(1, i - k), math.min(w, i + k) do s = s + cols[j][key]; n = n + 1 end
            out[i] = s / n
        end
        return out
    end
    local rms, low, high = smooth("rms", 2), smooth("low", 4), smooth("high", 1)
    local mid = h / 2
    for x = 1, w - 2 do
        local c = cols[x + 1]
        local center = mid + (low[x + 1] - 0.5) * h * 0.45
        local half = (2 + rms[x + 1] * h * 0.2) * opts.widthScale
        local breakdown = low[x + 1] < 0.25 and rms[x + 1] > 0.15
        if breakdown then half = half * 1.3 end
        for y = math.floor(center - half), math.ceil(center + half) do
            if y > 0 and y < h - 1 then
                g:set(x, y, breakdown and "moss" or "floor")
            end
        end
        -- joki pohjalla bassoon mukaan
        if opts.river and low[x + 1] > 0.55 then
            local ry = math.floor(center + half - 1)
            if ry > 0 and ry < h - 1 then g:set(x, ry, "water") end
            if low[x + 1] > 0.75 and ry - 1 > 0 then g:set(x, ry - 1, "water") end
        end
        -- isku -> pilari
        if c.onset * opts.pillars > 0.35 then
            local py = math.floor(center + (rng:random() - 0.5) * half)
            g:ellipse(x, py, 1.2, 1.2, "wall")
        end
        -- diskantti -> kristalleja seinämään
        if high[x + 1] > 0.6 and rng:random() < high[x + 1] * 0.5 then
            local edge = rng:random() < 0.5 and math.floor(center - half) or math.ceil(center + half)
            if edge > 0 and edge < h - 1 then g:set(x, edge, "crystal") end
        end
    end
    g:border("wall")
    g:paint(map, reserved, function(v)
        if v == "wall" then return opts.wall elseif v == "floor" then return opts.floor end
        return v
    end)
    local ts = map.tileSize
    -- pelaaja alkuun kanjonin keskelle
    local sy = math.floor(mid + (low[3] - 0.5) * h * 0.45)
    return { { type = "player_start", x = 3.5 * ts, y = (sy + 0.5) * ts } }
end

return M
