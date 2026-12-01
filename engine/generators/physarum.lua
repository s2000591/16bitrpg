-- Limasieniverkosto (Physarum polycephalum, Jeff Jonesin agenttimalli).
--
-- Tarinassa limasieniverkosto on järjestelmän reititysalgoritmi. Oikea
-- limasieni ratkaisee labyrintteja ja rakentaa ruoanlähteiden välille
-- tehokkaan verkon (kuuluisa koe, jossa se toisti Tokion raideverkon).
--
-- Malli: tuhannet pienet agentit liikkuvat, jättävät jälkeensä hajua ja
-- kääntyvät kohti voimakkainta hajua kolmella "tuntosarvella". Haju leviää ja
-- haihtuu. Ruoanlähteet erittävät hajua koko ajan. Lopuksi voimakkaimmat
-- hajureitit muuttuvat käytäviksi ja ruoanlähteet kammioiksi.
local Grid = require("engine.grid")

local M = {
    description = "Limasieniverkosto (Physarum-agenttisimulaatio), ruoanlähteet kammioina",
    params = {
        { "resolution", 3, "simulaation tarkkuus: montako simulaatiopikseliä per ruutu" },
        { "agents", 0.1, "agenttien määrä suhteessa simulaatiopikseleihin" },
        { "steps", 220, "simulaatioaskeleet" },
        { "sensorAngle", 0.785, "tuntosarvien kulma (radiaaneina, 0.785 = 45°)" },
        { "sensorDistance", 2.5, "tuntosarvien pituus (ruutuina)" },
        { "turn", 0.785, "kääntymiskulma askeleella (radiaaneina)" },
        { "speed", 1, "agentin nopeus (simulaatiopikseliä per askel)" },
        { "decay", 0.8, "hajun säilyminen askeleella (0..1, pienempi = ohuemmat suonet)" },
        { "food", 7, "ruoanlähteiden määrä" },
        { "foodStrength", 8, "ruoanlähteen hajun voimakkuus" },
        { "openRatio", 0.2, "osuus ruuduista, joista tulee käytävää (voimakkain haju)" },
        { "wall", "fungus_wall", "seinä" },
        { "floor", "slime", "käytävä" },
        { "chamberFloor", "moss", "ruoanlähteen kammio" },
        { "width", 80, "leveys" },
        { "height", 50, "korkeus" },
    },
    presets = {
        { name = "network" },
        { name = "fine_veins", decay = 0.7, openRatio = 0.16, food = 10 },
        { name = "wide_channels", sensorDistance = 4, decay = 0.88, openRatio = 0.3, food = 5 },
        { name = "no_food", food = 0, openRatio = 0.22, steps = 300 },
    },
}

function M.generate(map, opts, rng, reserved)
    local mw, mh = map.width, map.height
    local k = opts.resolution
    local w, h = mw * k, mh * k -- simulaatio tarkemmalla resoluutiolla
    local trail, tmp = {}, {}
    for i = 1, w * h do trail[i] = 0; tmp[i] = 0 end
    local function at(x, y)
        x, y = math.floor(x), math.floor(y)
        if x < k or y < k or x >= w - k or y >= h - k then return -1 end
        return trail[y * w + x + 1]
    end

    -- Ruoanlähteet Poisson-levityksellä, jotta ne ovat erillään
    local food = {}
    local spots = Grid.poisson(mw - 8, mh - 8, math.min(mw, mh) / 3.2, rng)
    for _ = 1, math.min(opts.food, #spots) do
        local s = table.remove(spots, rng:random(#spots))
        table.insert(food, { s[1] + 4, s[2] + 4 })
    end

    local agents = {}
    for _ = 1, math.floor(w * h * opts.agents) do
        table.insert(agents, {
            x = k + rng:random() * (w - 2 * k), y = k + rng:random() * (h - 2 * k),
            a = rng:random() * math.pi * 2,
        })
    end

    local sa, sd, ra = opts.sensorAngle, opts.sensorDistance * k, opts.turn
    local cos, sin = math.cos, math.sin
    for _ = 1, opts.steps do
        for _, ag in ipairs(agents) do
            local a = ag.a
            local f = at(ag.x + cos(a) * sd, ag.y + sin(a) * sd)
            local l = at(ag.x + cos(a - sa) * sd, ag.y + sin(a - sa) * sd)
            local r = at(ag.x + cos(a + sa) * sd, ag.y + sin(a + sa) * sd)
            if f >= l and f >= r then
                -- jatka suoraan
            elseif f < l and f < r then a = a + (rng:random() < 0.5 and -ra or ra)
            elseif l > r then a = a - ra
            else a = a + ra end
            local nx, ny = ag.x + cos(a) * opts.speed, ag.y + sin(a) * opts.speed
            if nx < k or ny < k or nx >= w - k or ny >= h - k then
                a = rng:random() * math.pi * 2 -- reunasta uusi suunta
            else
                ag.x, ag.y = nx, ny
                local i = math.floor(ny) * w + math.floor(nx) + 1
                trail[i] = trail[i] + 1
            end
            ag.a = a
        end
        for _, fd in ipairs(food) do
            local fx, fy = math.floor(fd[1] * k), math.floor(fd[2] * k)
            for oy = -k, k do
                for ox = -k, k do
                    local i = (fy + oy) * w + fx + ox + 1
                    trail[i] = trail[i] + opts.foodStrength
                end
            end
        end
        -- Leviäminen (3x3 keskiarvo) ja haihtuminen
        local decay = opts.decay
        for y = 1, h - 2 do
            local row = y * w
            for x = 1, w - 2 do
                local i = row + x + 1
                local sum = trail[i - w - 1] + trail[i - w] + trail[i - w + 1]
                    + trail[i - 1] + trail[i] + trail[i + 1]
                    + trail[i + w - 1] + trail[i + w] + trail[i + w + 1]
                tmp[i] = sum / 9 * decay
            end
        end
        trail, tmp = tmp, trail
    end

    -- Takaisin kartan resoluutioon: ruudun arvo on alueensa suurin haju
    local field = {}
    for y = 0, mh - 1 do
        for x = 0, mw - 1 do
            local m = 0
            for oy = 0, k - 1 do
                for ox = 0, k - 1 do
                    local v = trail[(y * k + oy) * w + x * k + ox + 1]
                    if v > m then m = v end
                end
            end
            field[y * mw + x + 1] = m
        end
    end
    local sorted = {}
    for i = 1, mw * mh do sorted[i] = field[i] end
    table.sort(sorted, function(a, b) return a > b end)
    local threshold = sorted[math.max(1, math.floor(mw * mh * opts.openRatio))]
    local g = Grid.new(mw, mh, true)
    for y = 1, mh - 2 do
        for x = 1, mw - 2 do
            if field[y * mw + x + 1] >= threshold then g:set(x, y, false) end
        end
    end
    g:border(true)
    g:removeSmall(function(v) return v == false end, 4, true)

    local chamber = Grid.new(mw, mh, false)
    for _, fd in ipairs(food) do
        local r = 1.6 + rng:random() * 1.2
        g:ellipse(fd[1], fd[2], r + 0.5, r * 0.8 + 0.5, false)
        chamber:ellipse(fd[1], fd[2], r + 0.5, r * 0.8 + 0.5, true)
    end
    g:paint(map, reserved, function(wall, x, y)
        if wall then return opts.wall end
        if chamber:get(x, y) then return opts.chamberFloor end
        return opts.floor
    end)
end

return M
