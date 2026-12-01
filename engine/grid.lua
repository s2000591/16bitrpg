-- Kevyt 2D-ruudukko generaattoreiden työtilaksi, ja sen apufunktiot:
-- soluautomaatit, alueet, kohina, Poisson-levitys, viivat ja ympyrät.
--
-- Generaattorit tekevät työnsä yleensä Gridillä (luvut tai true/false) ja
-- maalaavat lopuksi tuloksen karttaan Grid:paint()-funktiolla.
local Grid = {}
Grid.__index = Grid

function Grid.new(w, h, value)
    local self = setmetatable({ w = w, h = h, data = {} }, Grid)
    for i = 1, w * h do self.data[i] = value end
    return self
end

function Grid:inBounds(x, y) return x >= 0 and y >= 0 and x < self.w and y < self.h end

function Grid:get(x, y, default)
    if not self:inBounds(x, y) then return default end
    return self.data[y * self.w + x + 1]
end

function Grid:set(x, y, v)
    if self:inBounds(x, y) then self.data[y * self.w + x + 1] = v end
end

function Grid:fill(v)
    for i = 1, self.w * self.h do self.data[i] = v end
end

function Grid:copy()
    local g = Grid.new(self.w, self.h)
    for i = 1, self.w * self.h do g.data[i] = self.data[i] end
    return g
end

function Grid:each(fn)
    for y = 0, self.h - 1 do
        for x = 0, self.w - 1 do fn(x, y, self.data[y * self.w + x + 1]) end
    end
end

function Grid:count(value)
    local n = 0
    for i = 1, self.w * self.h do if self.data[i] == value then n = n + 1 end end
    return n
end

-- Maalaa ruudukon karttaan. fn(arvo, x, y) palauttaa ruudun nimen tai nil.
-- Varattuja alueita (Tiled-palat) ei maalata.
function Grid:paint(map, reserved, fn)
    local isReserved = require("engine.mapgen").isReserved
    for y = 0, self.h - 1 do
        for x = 0, self.w - 1 do
            if not isReserved(reserved, x, y) then
                local name = fn(self.data[y * self.w + x + 1], x, y)
                if name then map:set(x, y, name) end
            end
        end
    end
end

---------------------------------------------------------------------------
-- Naapurit ja soluautomaatit
---------------------------------------------------------------------------

Grid.MOORE = { { -1, -1 }, { 0, -1 }, { 1, -1 }, { -1, 0 }, { 1, 0 }, { -1, 1 }, { 0, 1 }, { 1, 1 } }
Grid.VON_NEUMANN = { { 0, -1 }, { -1, 0 }, { 1, 0 }, { 0, 1 } }
Grid.DIRS4 = Grid.VON_NEUMANN

-- Montako naapuria on arvoltaan value (kartan ulkopuoli lasketaan outside-arvoksi)
function Grid:neighbors(x, y, value, hood, outside, radius)
    local n = 0
    if radius and radius > 1 then
        for dy = -radius, radius do
            for dx = -radius, radius do
                if (dx ~= 0 or dy ~= 0) and self:get(x + dx, y + dy, outside) == value then n = n + 1 end
            end
        end
        return n
    end
    for _, d in ipairs(hood or Grid.MOORE) do
        if self:get(x + d[1], y + d[2], outside) == value then n = n + 1 end
    end
    return n
end

-- Life-tyyppinen sääntö merkkijonosta, esim. "B678/S345678".
-- B = montako elävää naapuria synnyttää solun, S = millä määrillä solu säilyy.
function Grid.parseRule(rule)
    local born, survive = {}, {}
    local b = rule:match("[Bb](%d*)")
    local s = rule:match("[Ss](%d*)")
    for c in (b or ""):gmatch("%d") do born[tonumber(c)] = true end
    for c in (s or ""):gmatch("%d") do survive[tonumber(c)] = true end
    return born, survive
end

-- Yksi soluautomaatin askel. Elävä solu = true.
-- rule: merkkijono tai { born = {...}, survive = {...} }
-- outside: onko kartan ulkopuoli "elävä" (seinä)
function Grid:automatonStep(rule, outside, hood)
    local born, survive
    if type(rule) == "string" then born, survive = Grid.parseRule(rule)
    else born, survive = rule.born, rule.survive end
    hood = hood or Grid.MOORE
    local w, h, data = self.w, self.h, self.data
    local nextGrid = Grid.new(w, h, false)
    local out = nextGrid.data
    local nh = #hood
    for y = 0, h - 1 do
        for x = 0, w - 1 do
            local n = 0
            for k = 1, nh do
                local nx, ny = x + hood[k][1], y + hood[k][2]
                local v
                if nx < 0 or ny < 0 or nx >= w or ny >= h then v = outside
                else v = data[ny * w + nx + 1] end
                if v == true then n = n + 1 end
            end
            local i = y * w + x + 1
            if data[i] then out[i] = survive[n] or false else out[i] = born[n] or false end
        end
    end
    return nextGrid
end

-- Satunnainen täyttö: true todennäköisyydellä p
function Grid:randomize(rng, p)
    for i = 1, self.w * self.h do self.data[i] = rng:random() < p end
end

---------------------------------------------------------------------------
-- Alueet
---------------------------------------------------------------------------

-- Yhtenäiset alueet, joissa pred(arvo) on tosi. Palauttaa listan alueista,
-- joista jokainen on lista {x, y}, suurin ensin.
function Grid:regions(pred, hood)
    local seen, regions = {}, {}
    hood = hood or Grid.DIRS4
    for y = 0, self.h - 1 do
        for x = 0, self.w - 1 do
            local i = y * self.w + x + 1
            if not seen[i] and pred(self.data[i]) then
                local region, queue, head = {}, { { x, y } }, 1
                seen[i] = true
                while head <= #queue do
                    local c = queue[head]; head = head + 1
                    table.insert(region, c)
                    for _, d in ipairs(hood) do
                        local nx, ny = c[1] + d[1], c[2] + d[2]
                        local ni = ny * self.w + nx + 1
                        if self:inBounds(nx, ny) and not seen[ni] and pred(self.data[ni]) then
                            seen[ni] = true
                            table.insert(queue, { nx, ny })
                        end
                    end
                end
                table.insert(regions, region)
            end
        end
    end
    table.sort(regions, function(a, b) return #a > #b end)
    return regions
end

-- Täyttää alle minSize ruudun alueet arvolla fillValue
function Grid:removeSmall(pred, minSize, fillValue)
    for _, r in ipairs(self:regions(pred)) do
        if #r < minSize then
            for _, c in ipairs(r) do self:set(c[1], c[2], fillValue) end
        end
    end
end

-- Pitää vain suurimman alueen, muut täytetään
function Grid:keepLargest(pred, fillValue)
    local regions = self:regions(pred)
    for i = 2, #regions do
        for _, c in ipairs(regions[i]) do self:set(c[1], c[2], fillValue) end
    end
    return regions[1]
end

-- Etäisyys (askelina) lähimpään ruutuun, jossa pred on tosi. Monilähteinen BFS.
function Grid:distanceField(pred, hood)
    local dist = Grid.new(self.w, self.h, math.huge)
    local queue, head = {}, 1
    self:each(function(x, y, v)
        if pred(v) then dist:set(x, y, 0); table.insert(queue, { x, y }) end
    end)
    hood = hood or Grid.DIRS4
    while head <= #queue do
        local c = queue[head]; head = head + 1
        local d = dist:get(c[1], c[2])
        for _, o in ipairs(hood) do
            local nx, ny = c[1] + o[1], c[2] + o[2]
            if dist:inBounds(nx, ny) and dist:get(nx, ny) > d + 1 then
                dist:set(nx, ny, d + 1)
                table.insert(queue, { nx, ny })
            end
        end
    end
    return dist
end

---------------------------------------------------------------------------
-- Kohina ja levitys
---------------------------------------------------------------------------

-- Fraktaalikohina (love.math.noise, simplex) arvoalueella 0..1.
-- scale: isompi = isommat muodot. octaves: yksityiskohtien kerrokset.
function Grid.fractalNoise(x, y, seedX, seedY, scale, octaves, persistence)
    local total, amp, freq, max = 0, 1, 1 / scale, 0
    for _ = 1, octaves or 3 do
        total = total + love.math.noise(x * freq + seedX, y * freq + seedY) * amp
        max = max + amp
        amp = amp * (persistence or 0.5)
        freq = freq * 2
    end
    return total / max
end

-- Kohinaruudukko, venytetty arvoalueelle 0..1
function Grid.noise(w, h, rng, scale, octaves, persistence)
    local g = Grid.new(w, h, 0)
    local sx, sy = rng:random() * 1000, rng:random() * 1000
    local lo, hi = math.huge, -math.huge
    for y = 0, h - 1 do
        for x = 0, w - 1 do
            local v = Grid.fractalNoise(x, y, sx, sy, scale, octaves, persistence)
            g.data[y * w + x + 1] = v
            if v < lo then lo = v end
            if v > hi then hi = v end
        end
    end
    local range = math.max(hi - lo, 0.0001)
    for i = 1, w * h do g.data[i] = (g.data[i] - lo) / range end
    return g
end

-- Poisson-levitys: pisteitä, jotka ovat vähintään r päässä toisistaan
-- (Bridsonin algoritmi). accept(x, y) suodattaa pisteet jälkikäteen, jotta
-- levitys ei katkea hylättyihin alueisiin.
function Grid.poisson(w, h, r, rng, accept, tries)
    tries = tries or 20
    local cell = r / math.sqrt(2)
    local gw, gh = math.ceil(w / cell), math.ceil(h / cell)
    local bg = {}
    local points, active = {}, {}
    local function fits(x, y)
        if x < 0 or y < 0 or x >= w or y >= h then return false end
        local cx, cy = math.floor(x / cell), math.floor(y / cell)
        for yy = math.max(0, cy - 2), math.min(gh - 1, cy + 2) do
            for xx = math.max(0, cx - 2), math.min(gw - 1, cx + 2) do
                local p = bg[yy * gw + xx]
                if p and (p[1] - x) ^ 2 + (p[2] - y) ^ 2 < r * r then return false end
            end
        end
        return true
    end
    local function add(x, y)
        local p = { x, y }
        table.insert(points, p); table.insert(active, p)
        bg[math.floor(y / cell) * gw + math.floor(x / cell)] = p
    end
    for _ = 1, 50 do
        local x, y = rng:random() * w, rng:random() * h
        if fits(x, y) then add(x, y) break end
    end
    while #active > 0 do
        local i = rng:random(#active)
        local p = active[i]
        local found = false
        for _ = 1, tries do
            local a = rng:random() * math.pi * 2
            local d = r * (1 + rng:random())
            local x, y = p[1] + math.cos(a) * d, p[2] + math.sin(a) * d
            if fits(x, y) then add(x, y); found = true break end
        end
        if not found then table.remove(active, i) end
    end
    if accept then
        local kept = {}
        for _, p in ipairs(points) do if accept(p[1], p[2]) then table.insert(kept, p) end end
        return kept
    end
    return points
end

---------------------------------------------------------------------------
-- Painotettu reitinhaku
---------------------------------------------------------------------------

-- Halvin reitti (Dijkstra binäärikekoa käyttäen). cost(x, y) palauttaa ruudun
-- hinnan tai nil, jos ruutuun ei voi mennä. Satunnainen tai kohinasta tuleva
-- hinta tekee reiteistä luonnollisesti mutkittelevia.
-- Palauttaa listan {x, y} alusta loppuun tai nil.
function Grid.cheapestPath(w, h, sx, sy, tx, ty, cost)
    local dist, prev = {}, {}
    local heap = {}
    local function push(node, d)
        table.insert(heap, { node, d })
        local i = #heap
        while i > 1 do
            local p = math.floor(i / 2)
            if heap[p][2] <= heap[i][2] then break end
            heap[p], heap[i] = heap[i], heap[p]
            i = p
        end
    end
    local function pop()
        local top = heap[1]
        local last = table.remove(heap)
        if #heap > 0 then
            heap[1] = last
            local i = 1
            while true do
                local l, r, m = i * 2, i * 2 + 1, i
                if l <= #heap and heap[l][2] < heap[m][2] then m = l end
                if r <= #heap and heap[r][2] < heap[m][2] then m = r end
                if m == i then break end
                heap[m], heap[i] = heap[i], heap[m]
                i = m
            end
        end
        return top
    end
    local start, goal = sy * w + sx, ty * w + tx
    dist[start] = 0
    push(start, 0)
    while #heap > 0 do
        local item = pop()
        local node, d = item[1], item[2]
        if node == goal then break end
        if d <= (dist[node] or math.huge) then
            local x, y = node % w, math.floor(node / w)
            for _, o in ipairs(Grid.DIRS4) do
                local nx, ny = x + o[1], y + o[2]
                if nx >= 0 and ny >= 0 and nx < w and ny < h then
                    local c = cost(nx, ny)
                    if c then
                        local nn = ny * w + nx
                        local nd = d + c
                        if nd < (dist[nn] or math.huge) then
                            dist[nn] = nd
                            prev[nn] = node
                            push(nn, nd)
                        end
                    end
                end
            end
        end
    end
    if not dist[goal] then return nil end
    local path, node = {}, goal
    while node do
        table.insert(path, 1, { node % w, math.floor(node / w) })
        node = prev[node]
    end
    return path
end

---------------------------------------------------------------------------
-- Piirtäminen
---------------------------------------------------------------------------

-- Bresenhamin viiva; fn(x, y) jokaiselle ruudulle
function Grid.line(x0, y0, x1, y1, fn)
    local dx, dy = math.abs(x1 - x0), -math.abs(y1 - y0)
    local sx, sy = x0 < x1 and 1 or -1, y0 < y1 and 1 or -1
    local err = dx + dy
    while true do
        fn(x0, y0)
        if x0 == x1 and y0 == y1 then break end
        local e2 = 2 * err
        if e2 >= dy then err = err + dy; x0 = x0 + sx end
        if e2 <= dx then err = err + dx; y0 = y0 + sy end
    end
end

-- Täytetty ellipsi
function Grid:ellipse(cx, cy, rx, ry, v)
    for y = math.floor(cy - ry), math.ceil(cy + ry) do
        for x = math.floor(cx - rx), math.ceil(cx + rx) do
            if ((x - cx) / rx) ^ 2 + ((y - cy) / ry) ^ 2 <= 1 then self:set(x, y, v) end
        end
    end
end

-- Paksu viiva (sivellin), radius ruutuina
function Grid:brushLine(x0, y0, x1, y1, radius, v)
    Grid.line(math.floor(x0), math.floor(y0), math.floor(x1), math.floor(y1), function(x, y)
        if radius <= 0 then self:set(x, y, v) else self:ellipse(x, y, radius + 0.5, radius + 0.5, v) end
    end)
end

function Grid:rect(x, y, w, h, v)
    for yy = y, y + h - 1 do
        for xx = x, x + w - 1 do self:set(xx, yy, v) end
    end
end

-- Reunat seinäksi
function Grid:border(v, thickness)
    thickness = thickness or 1
    for y = 0, self.h - 1 do
        for x = 0, self.w - 1 do
            if x < thickness or y < thickness or x >= self.w - thickness or y >= self.h - thickness then
                self:set(x, y, v)
            end
        end
    end
end

return Grid
