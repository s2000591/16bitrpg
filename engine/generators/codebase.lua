-- Koodiarkeologia: kenttä kaivetaan pelin omasta lähdekoodista.
--
-- Tarinan ohjelmoija-arkeologit kaivavat 800 vuoden kerrostunutta koodia.
-- Tässä kentässä kerrokset ovat tämän pelin tiedostoja: ylimpänä uusin
-- (pelin säännöt, kentät), syvemmällä moottori ja pohjalla kirjastot, joita
-- kukaan ei enää ymmärrä. Jokainen merkki on seinää, välilyönnit ja tyhjät
-- rivit ovat käytäviä. Kommentit (suomeksi!) ovat hologrammien repliikkejä.
--
-- Seinissä näkyy itse koodi (kentän drawOverlay piirtää merkit). Koodiseinät
-- ovat kaivettavia, joten poralla voi kaivaa lähdekoodin läpi.
local Grid = require("engine.grid")

local M = {
    description = "Koodiarkeologia: pelin oma lähdekoodi kerroksina, kommentit hologrammeina",
    params = {
        { "strata", { "data/levels", "game", "states", "behaviours", "engine/simulations", "engine/generators", "engine", "lib" },
          "kerrokset ylhäältä alas (kansiot)" },
        { "linesPerFile", 14, "montako riviä kustakin tiedostosta" },
        { "filesPerStratum", 3, "montako tiedostoa kerrosta kohden" },
        { "tunnels", 3, "eroosiotunneleita (madot kaivavat koodin läpi)" },
        { "holograms", 10, "kommenttihologrammeja" },
        { "wall", "code_wall", "koodiseinä" },
        { "floor", "code_floor", "käytävä" },
        { "width", 96, "leveys (merkkejä)" },
        { "height", 110, "korkeus (rivejä)" },
    },
    presets = { { name = "this_game" } },
}

local function luaFiles(dir)
    local list = {}
    for _, f in ipairs(love.filesystem.getDirectoryItems(dir)) do
        if f:match("%.lua$") then table.insert(list, dir .. "/" .. f) end
    end
    table.sort(list)
    return list
end

function M.generate(map, opts, rng, reserved)
    local w, h = map.width, map.height
    local rows, comments = {}, {}
    local function push(text, stratum)
        if #rows >= h - 2 then return end
        text = text:gsub("\t", "    ")
        table.insert(rows, { text = text:sub(1, w - 2), stratum = stratum })
    end
    for si, dir in ipairs(opts.strata) do
        local files = luaFiles(dir)
        for k = 1, math.min(opts.filesPerStratum, #files) do
            local f = files[rng:random(#files)]
            push("", si)
            push("-- ==== " .. f .. " ====", si)
            local n, start = 0, nil
            local all = {}
            for line in love.filesystem.lines(f) do table.insert(all, line) end
            start = rng:random(1, math.max(1, #all - opts.linesPerFile))
            for i = start, math.min(#all, start + opts.linesPerFile - 1) do
                push(all[i], si)
                local c = all[i]:match("%-%-%s*(.+)$")
                if c and #c > 12 and not c:match("^==") then table.insert(comments, { text = c, row = #rows }) end
            end
        end
    end

    local g = Grid.new(w, h, "wall")
    map.codeText = {}
    for y = 1, h - 2 do
        local r = rows[y]
        local text = r and r.text or ""
        map.codeText[y] = text
        for x = 1, w - 2 do
            local ch = text:sub(x, x)
            if ch == "" or ch == " " then
                -- tyhjä rivi tai välilyönti = käytävä; rivin loppu vain osittain
                if ch == " " or #text == 0 or x <= #text + 6 then g:set(x, y, "floor") end
            end
        end
    end
    -- Eroosiotunnelit: madot kaivavat vinottain koodikerrosten läpi
    for _ = 1, opts.tunnels do
        local x, y = rng:random(2, w - 3), 2
        local dx = rng:random() < 0.5 and -1 or 1
        while y < h - 2 do
            g:set(x, y, "floor")
            if rng:random() < 0.3 then x = math.max(2, math.min(w - 3, x + dx)) end
            if rng:random() < 0.1 then dx = -dx end
            y = y + 1
        end
    end
    g:border("wall")
    g:paint(map, reserved, function(v) return v == "wall" and opts.wall or opts.floor end)

    -- Kommenttihologrammit lähelle omaa riviään
    local ts = map.tileSize
    local objects = {}
    for i = 1, math.min(opts.holograms, #comments) do
        local c = table.remove(comments, rng:random(#comments))
        local y = c.row
        for x = 2, w - 3 do
            if g:get(x, y) == "floor" and g:get(x + 1, y) == "floor" then
                table.insert(objects, { type = "ghost", x = (x + 0.5) * ts, y = (y + 0.5) * ts, props = {
                    displayName = "Comment", lines = { c.text:upper() },
                    robotLabel = "DOCUMENTATION FRAGMENT", interact = { dialogue = "comment" } } })
                break
            end
        end
    end
    table.insert(objects, { type = "player_start", x = (w / 2) * ts, y = 1.5 * ts })
    return objects
end

-- Kentän drawOverlay käyttää tätä: piirtää koodimerkit seiniin
function M.drawOverlay(level, x, y, vw, vh)
    local map = level.map
    if not map.codeText then return end
    local ts = map.tileSize
    local font = require("engine.assets").font(8)
    love.graphics.setFont(font)
    local x1, y1 = math.max(1, math.floor(x / ts)), math.max(1, math.floor(y / ts))
    local x2, y2 = math.min(map.width - 2, math.floor((x + vw) / ts)), math.min(map.height - 2, math.floor((y + vh) / ts))
    for ty = y1, y2 do
        local text = map.codeText[ty] or ""
        for tx = x1, x2 do
            local ch = text:sub(tx, tx)
            if ch ~= "" and ch ~= " " and map:is(tx, ty, "code_wall") then
                local light = level:tileLight(tx, ty)
                if light > 0 then
                    local comment = text:find("%-%-") and tx >= text:find("%-%-")
                    if comment then love.graphics.setColor(0.5, 0.8, 0.5, light) else love.graphics.setColor(0.6, 0.85, 1, light) end
                    love.graphics.print(ch, tx * ts + 5, ty * ts + 3)
                end
            end
        end
    end
    love.graphics.setColor(1, 1, 1, 1)
end

return M
