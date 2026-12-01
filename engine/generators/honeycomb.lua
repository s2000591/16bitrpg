-- Mehiläiskenno: kuusikulmaiset kennot ja niiden läpi labyrintti.
--
-- Kennojen keskipisteet ovat kuusikulmiohilassa, ja jokainen ruutu kuuluu
-- lähimpään keskipisteeseen. Kennojen väliset rajat ovat vahaseiniä. Kennoista
-- tehdään labyrintti (syvyyshaku kuusikulmionaapureiden kautta), ja
-- yhdistettyjen kennojen väliin avataan aukko. Osa kennoista on hunajaa.
--
-- Tarinan mehiläis-/ampiaispesä: liike kuusikulmioruudukolla.
local Grid = require("engine.grid")

local M = {
    description = "Mehiläiskenno: kuusikulmiokennot, labyrintti kennojen läpi, hunajakennot",
    params = {
        { "cellSize", 4.2, "kennon säde ruutuina" },
        { "braid", 0.15, "ylimääräisten aukkojen osuus" },
        { "honey", 0.15, "hunajalla täytettyjen kennojen osuus" },
        { "wallWidth", 1.8, "vahaseinän paksuus" },
        { "doorWidth", 0.6, "aukon puolileveys kennojen välissä" },
        { "wall", "wax_wall", "vahaseinä" },
        { "floor", "floor", "kennon lattia" },
        { "honeyFloor", "honey", "hunajakenno" },
        { "width", 80, "leveys" },
        { "height", 50, "korkeus" },
    },
    presets = {
        { name = "hive" },
        { name = "small_cells", cellSize = 3.4, braid = 0.05, wallWidth = 1.5 },
        { name = "big_cells", cellSize = 6, braid = 0.3, honey = 0.3 },
    },
}

function M.generate(map, opts, rng, reserved)
    local w, h = map.width, map.height
    local r = opts.cellSize
    local dx, dy = math.sqrt(3) * r, 1.5 * r -- pystykärkinen kuusikulmiohila
    local centers, index = {}, {}
    local row = 0
    for y = 0, h + dy, dy do
        local col = 0
        for x = (row % 2) * dx / 2, w + dx, dx do
            table.insert(centers, { x = x, y = y, row = row, col = col })
            index[row .. ":" .. col] = #centers
            col = col + 1
        end
        row = row + 1
    end

    -- Jokainen ruutu lähimpään keskipisteeseen (ja toiseksi lähimpään rajaa varten)
    local owner = Grid.new(w, h, 0)
    local edge = Grid.new(w, h, false)
    for y = 0, h - 1 do
        for x = 0, w - 1 do
            local best, second, bi = math.huge, math.huge, 0
            local approxRow = math.floor(y / dy + 0.5)
            for rr = approxRow - 1, approxRow + 1 do
                local approxCol = math.floor((x - (rr % 2) * dx / 2) / dx + 0.5)
                for cc = approxCol - 1, approxCol + 1 do
                    local i = index[rr .. ":" .. cc]
                    if i then
                        local c = centers[i]
                        local d = math.sqrt((c.x - x) ^ 2 + (c.y - y) ^ 2)
                        if d < best then second, best, bi = best, d, i
                        elseif d < second then second = d end
                    end
                end
            end
            owner:set(x, y, bi)
            edge:set(x, y, second - best < opts.wallWidth) -- lähellä rajaa = seinä
        end
    end

    -- Naapurikennot ja labyrintti syvyyshaulla
    local neighbors = {}
    owner:each(function(x, y, a)
        for _, d in ipairs(Grid.DIRS4) do
            local b = owner:get(x + d[1], y + d[2])
            if b and b ~= a then
                neighbors[a] = neighbors[a] or {}
                neighbors[a][b] = true
            end
        end
    end)
    local function inside(i)
        local c = centers[i]
        return c.x > r and c.y > r and c.x < w - r and c.y < h - r
    end
    local open = {}
    local function key(a, b) return math.min(a, b) .. ":" .. math.max(a, b) end
    local start
    for i in pairs(neighbors) do if inside(i) then start = i break end end
    local visited, stack = { [start] = true }, { start }
    while #stack > 0 do
        local c = stack[#stack]
        local opts2 = {}
        for n in pairs(neighbors[c] or {}) do
            if inside(n) and not visited[n] then table.insert(opts2, n) end
        end
        table.sort(opts2)
        if #opts2 == 0 then table.remove(stack)
        else
            local n = opts2[rng:random(#opts2)]
            open[key(c, n)] = true
            visited[n] = true
            table.insert(stack, n)
        end
    end
    for a, list in pairs(neighbors) do
        for b in pairs(list) do
            if inside(a) and inside(b) and rng:random() < opts.braid / 3 then open[key(a, b)] = true end
        end
    end
    local honey = {}
    for i in pairs(visited) do if rng:random() < opts.honey then honey[i] = true end end

    -- Aukko: rajaruutu, joka on lähellä kahden avoimesti yhdistetyn kennon välistä janaa
    local g = Grid.new(w, h, "wall")
    owner:each(function(x, y, a)
        if not inside(a) or not visited[a] then return end
        if not edge:get(x, y) then
            g:set(x, y, honey[a] and "honey" or "floor")
        end
    end)
    for k in pairs(open) do
        local a, b = k:match("(%d+):(%d+)")
        local ca, cb = centers[tonumber(a)], centers[tonumber(b)]
        local mx, my = (ca.x + cb.x) / 2, (ca.y + cb.y) / 2
        local ux, uy = (cb.x - ca.x), (cb.y - ca.y)
        local len = math.sqrt(ux * ux + uy * uy)
        ux, uy = ux / len, uy / len
        for t = -opts.wallWidth, opts.wallWidth, 0.5 do
            local px, py = mx + ux * t, my + uy * t
            for s = -opts.doorWidth, opts.doorWidth, 0.5 do
                local qx, qy = math.floor(px - uy * s + 0.5), math.floor(py + ux * s + 0.5)
                if g:get(qx, qy) == "wall" then g:set(qx, qy, "floor") end
            end
        end
    end
    g:border("wall")
    local tiles = { wall = opts.wall, floor = opts.floor, honey = opts.honeyFloor }
    g:paint(map, reserved, function(v) return tiles[v] end)
end

return M
