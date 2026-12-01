-- Kenttä: kartta, törmäysmaailma (bump), olennot ja järjestelmät (tiny-ecs).
--
-- Kenttä on myös se rajapinta, jonka kautta käytökset tekevät asioita:
--   level:spawn(nimi, x, y)          luo olennon
--   level:remove(e) / level:kill(e)  poistaa olennon
--   level:nearby(x, y, r, ehto)      olennot säteellä r
--   level:findNearest(e, tag, r, mustSee)
--   level:canSee(a, b)               näköyhteys
--   level:path(e, x, y)              reitti (A*) pistelistana
--   level:dig(tx, ty)                kaivaa seinän
--   level:hurt(e, määrä, lähde)      vahinko
--   level:message(teksti)            viesti ruudulle
-- Lisäksi level.map, level.player, level.rng, level.flags, level.events.
local bump = require("lib.bump")
local tiny = require("lib.tiny")
local ROT = require("lib.rot")
local Tileset = require("engine.tileset")
local mapgen = require("engine.mapgen")
local entities = require("engine.entities")
local behaviours = require("engine.behaviours")
local events = require("engine.events")
local flags = require("engine.flags")
local steer = require("engine.steer")
local signals = require("engine.signals")
local lighting = require("engine.lighting")
local assets = require("engine.assets")

local Level = {}
Level.__index = Level

-- Järjestelmät päivitysjärjestyksessä. Uuden järjestelmän voi lisätä tähän.
Level.systemModules = {
    "engine.systems.player_control",
    "engine.systems.interact",
    "engine.systems.behaviour",
    "engine.systems.movement",
    "engine.systems.puzzle",
    "engine.systems.combat",
    "engine.systems.status",
    "engine.systems.lifecycle",
    "engine.systems.lifetime",
    "engine.systems.animation",
}

-- Lataa kentän määrittelyn data/levels/<nimi>.lua (aina tuoreena)
local function loadDefinition(name)
    local chunk = assert(love.filesystem.load("data/levels/" .. name .. ".lua"))
    return chunk()
end

function Level.load(name, seed)
    local self = setmetatable({}, Level)
    self.name = name
    self.def = loadDefinition(name)
    self.events = events
    self.flags = flags
    self.time = 0
    signals.clear()

    self.tileset = Tileset.load(self.def.tileset or "assets/tiles/tileset.tsj")
    local objects
    self.map, objects, self.seed = mapgen.build(self.def.map, self.tileset, seed or self.def.seed)
    self.rng = love.math.newRandomGenerator(self.seed)

    -- Törmäysmaailma: kiinteät ruudut ja olennot
    self.bump = bump.newWorld(self.map.tileSize * 2)
    self.tileItems = {}
    for ty = 0, self.map.height - 1 do
        for tx = 0, self.map.width - 1 do self:refreshTile(tx, ty) end
    end
    self.map:onChange(function(tx, ty) self:refreshTile(tx, ty) end)

    -- Olennot ja järjestelmät
    local systems = {}
    for _, modName in ipairs(Level.systemModules) do
        table.insert(systems, require(modName)(self))
    end
    self.ecs = tiny.world(unpack(systems))

    -- Näkökenttä
    self.fov = self.def.fov and {
        radius = self.def.fov.radius or 8,
        visible = {}, explored = {},
        -- rotLove kutsuu tätä metodina, siksi ensimmäinen parametri (_)
        rot = ROT.FOV.Precise:new(function(_, x, y) return not self.map:isOpaque(x - 1, y - 1) end),
    }

    -- Tiled-objektit: aloituspiste ja olennot
    local start
    for _, o in ipairs(objects) do
        local cx, cy = o.x + o.width / 2, o.y + o.height / 2
        if o.type == "player_start" or o.name == "player_start" then
            start = { cx, cy }
        elseif o.type and o.type ~= "" then
            self:spawn(o.type, cx, cy, next(o.props) and o.props or nil)
        end
    end

    -- Pelaaja
    if not start then
        local tx, ty = self:startTile()
        start = { self.map:tileCenter(tx, ty) }
    end
    self.player = self:spawn(self.def.player or "robot", start[1], start[2])

    -- Paluuteleportti teleporttihuoneeseen pelaajan viereen
    if self.def.returnPad ~= false and name ~= "hub" then
        local ptx, pty = self.map:toTile(start[1], start[2])
        for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 }, { 1, 1 }, { -1, -1 }, { 2, 0 }, { 0, 2 } }) do
            if not self.map:isSolid(ptx + d[1], pty + d[2]) then
                local x, y = self.map:tileCenter(ptx + d[1], pty + d[2])
                self:spawn("teleporter", x, y, { interact = { level = "hub", prompt = "Return to hub" }, returnPad = true })
                break
            end
        end
    end

    -- Satunnaiset olennot
    -- spawns = { { prefab, count, minDistance, on = { "grass" }, props = {...} } }
    for _, s in ipairs(self.def.spawns or {}) do
        local on
        if s.on then
            on = {}
            for _, n in ipairs(s.on) do on[n] = true end
        end
        for _ = 1, s.count or 1 do
            local tx, ty = self:randomFloor(s.minDistance or 6, on)
            if tx then
                local x, y = self.map:tileCenter(tx, ty)
                self:spawn(s.prefab, x, y, s.props and entities.deepCopy(s.props))
            end
        end
    end

    -- Kenttäsimulaatiot (engine/simulations/<type>.lua)
    self.sims = {}
    for _, sdef in ipairs(self.def.simulations or {}) do
        local sim = require("engine.simulations." .. sdef.type)(self, sdef)
        sim.type = sdef.type
        table.insert(self.sims, sim)
    end
    if self.def.onLoad then self.def.onLoad(self) end

    self.ecs:refresh()
    self:updateFov(true)
    events.emit("level_loaded", self)
    return self
end

---------------------------------------------------------------------------
-- Kartta ja törmäykset
---------------------------------------------------------------------------

-- Pitää bump-maailman ajan tasalla, kun ruutu muuttuu
function Level:refreshTile(tx, ty)
    local i = self.map:index(tx, ty)
    local item = self.tileItems[i]
    local solid = self.map:isSolid(tx, ty)
    if solid and not item then
        item = { isTile = true, tx = tx, ty = ty }
        self.tileItems[i] = item
        local ts = self.map.tileSize
        self.bump:add(item, tx * ts, ty * ts, ts, ts)
    elseif not solid and item then
        self.bump:remove(item)
        self.tileItems[i] = nil
    end
end

-- Aloitusruutu, jos Tiledissä ei ole player_start-objektia
function Level:startTile()
    local s = self.def.playerStart
    if s then return s[1], s[2] end
    local floors = self.map:floorTiles()
    return floors[1][1], floors[1][2]
end

-- Satunnainen lattiaruutu vähintään minDistance ruudun päässä pelaajasta.
-- on = { ruudun nimi = true } rajaa ruututyyppeihin.
function Level:randomFloor(minDistance, on)
    local floors = self.map:floorTiles()
    if on then
        local list = {}
        for _, f in ipairs(floors) do
            if on[self.map.tileset:prop(self.map:get(f[1], f[2]), "name") or ""] then table.insert(list, f) end
        end
        if #list > 0 then floors = list end
    end
    local ptx, pty
    if self.player then ptx, pty = self.map:toTile(steer.center(self.player)) end
    for _ = 1, 200 do
        local f = floors[self.rng:random(#floors)]
        if not ptx or math.abs(f[1] - ptx) + math.abs(f[2] - pty) >= minDistance then
            return f[1], f[2]
        end
    end
end

-- Kaivaa seinän, jos se on kaivettavissa. Palauttaa true onnistuessa.
function Level:dig(tx, ty, into)
    if not self.map:isDiggable(tx, ty) then return false end
    local wasOre = self.map:is(tx, ty, "ore_vein")
    self.map:set(tx, ty, into or "rubble")
    events.emit("tile_dug", tx, ty)
    if wasOre then
        -- malmisuonesta irtoaa malmia
        local x, y = self.map:tileCenter(tx, ty)
        self:spawn("ore", x, y)
    end
    return true
end

---------------------------------------------------------------------------
-- Olennot
---------------------------------------------------------------------------

function Level:spawn(name, cx, cy, overrides)
    local e = entities.create(name, cx, cy, overrides)
    if e.collider then
        self.bump:add(e, e.pos.x, e.pos.y, e.size.w, e.size.h)
    end
    self.ecs:add(e)
    events.emit("entity_spawned", e)
    return e
end

function Level:remove(e)
    if e.removed then return end
    e.removed = true
    if self.bump:hasItem(e) then self.bump:remove(e) end
    self.ecs:remove(e)
end

function Level:kill(e, killer)
    if e.dead then return end
    e.dead = true
    if killer and killer.hunger and e.prefab then
        for _, food in ipairs(killer.hunger.eats or {}) do
            if food == e.prefab then killer.hunger.t = 0 end
        end
    end
    if e.drops then
        local cx, cy = steer.center(e)
        for i, item in ipairs(e.drops) do
            self:spawn(item, cx + (i - 1) * 4 - 2, cy)
        end
    end
    behaviours.hook(e, "onDeath", self, killer)
    if e.deathEffect then
        local cx, cy = steer.center(e)
        self:spawn(e.deathEffect, cx, cy)
    end
    events.emit("entity_died", e, killer)
    if e.player then events.emit("player_died", e, killer) end
    self:remove(e)
end

-- Vahinko. source on vahingon aiheuttaja (olento tai iskualue).
function Level:hurt(e, amount, source, knockback)
    if not e.health or e.dead or (e.invuln or 0) > 0 then return false end
    e.health.hp = e.health.hp - amount
    e.invuln = e.health.invulnTime or 0
    e.hurtFlash = 0.15
    if source and source.pos and knockback and knockback > 0 then
        local sx, sy = steer.center(source)
        local dx, dy = steer.dirTo(e, sx, sy)
        e.knock = { x = -dx * knockback, y = -dy * knockback, t = 0.15 }
    end
    events.emit("entity_damaged", e, amount, source)
    behaviours.hook(e, "onHurt", self, amount, source)
    if e.health.hp <= 0 then
        self:kill(e, source and (source.owner or source))
    end
    return true
end

-- Kaikki elävät olennot listana
function Level:all()
    local list = {}
    for _, e in ipairs(self.ecs.entities) do
        if not e.removed then table.insert(list, e) end
    end
    return list
end

-- Olennot, joiden keskipiste on säteellä r pisteestä (x, y), lähimmästä
-- kaukaisimpaan. predicate(e) voi rajata lisää.
function Level:nearby(x, y, r, predicate)
    local items = self.bump:queryRect(x - r, y - r, r * 2, r * 2, function(item)
        return not item.isTile and not item.removed
    end)
    local result = {}
    for _, e in ipairs(items) do
        local cx, cy = steer.center(e)
        local d = math.sqrt((cx - x) ^ 2 + (cy - y) ^ 2)
        if d <= r and (not predicate or predicate(e)) then
            e._dist = d
            table.insert(result, e)
        end
    end
    table.sort(result, function(a, b) return a._dist < b._dist end)
    return result
end

-- Lähin olento, jolla on tagi (esim. "rat" tai "player").
-- mustSee = true vaatii näköyhteyden.
function Level:findNearest(e, tag, r, mustSee)
    local cx, cy = steer.center(e)
    for _, other in ipairs(self:nearby(cx, cy, r, function(o) return o ~= e and o.tags[tag] end)) do
        if not mustSee or self:canSee(e, other) then return other end
    end
end

-- Näköyhteys olennosta toiseen (tai pisteeseen, kun b on {x, y}).
-- Kulkee viivaa pitkin neljän pikselin välein ja katsoo läpinäkymättömiä ruutuja.
function Level:canSee(a, b, maxDistance)
    local ax, ay = steer.center(a)
    local bx, by
    if b.pos then bx, by = steer.center(b) else bx, by = b[1], b[2] end
    local dx, dy = bx - ax, by - ay
    local len = math.sqrt(dx * dx + dy * dy)
    if maxDistance and len > maxDistance then return false end
    local steps = math.max(1, math.ceil(len / 4))
    local ltx, lty
    for i = 1, steps - 1 do
        local tx, ty = self.map:toTile(ax + dx * i / steps, ay + dy * i / steps)
        if tx ~= ltx or ty ~= lty then
            if self.map:isOpaque(tx, ty) then return false end
            ltx, lty = tx, ty
        end
    end
    return true
end

-- Reitti olennosta pisteeseen (pikseleinä). Palauttaa listan ruutujen
-- keskipisteitä {x, y} tai nil, jos reittiä ei ole.
function Level:path(e, x, y)
    local map = self.map
    local fx, fy = map:toTile(steer.center(e))
    local tx, ty = map:toTile(x, y)
    if map:isSolid(tx, ty) then return nil end
    local astar = ROT.Path.AStar:new(tx + 1, ty + 1, function(px, py)
        return not map:isSolid(px - 1, py - 1)
    end, { topology = 4 })
    local points = {}
    astar:compute(fx + 1, fy + 1, function(px, py)
        table.insert(points, { map:tileCenter(px - 1, py - 1) })
    end)
    if #points == 0 then return nil end
    table.remove(points, 1) -- oma ruutu
    return points
end

function Level:message(text, seconds)
    events.emit("message", text, seconds)
end

---------------------------------------------------------------------------
-- Näkökenttä
---------------------------------------------------------------------------

-- Lasketaan uudelleen vain, kun pelaaja vaihtaa ruutua
function Level:updateFov(force)
    local fov = self.fov
    if not fov or not self.player or self.player.removed then return end
    local tx, ty = self.map:toTile(steer.center(self.player))
    if not force and tx == fov.tx and ty == fov.ty then return end
    fov.tx, fov.ty = tx, ty
    fov.visible = {}
    fov.rot:compute(tx + 1, ty + 1, fov.radius, function(x, y, r, visibility)
        local i = self.map:index(x - 1, y - 1)
        if self.map:inBounds(x - 1, y - 1) then
            fov.visible[i] = visibility > 0 and 1 or nil
            fov.explored[i] = true
        end
    end)
    -- Ensimmäistä kertaa nähdyt olentotyypit (havaintoloki)
    for _, e in ipairs(self:all()) do
        if not e.player and e.prefab and self:isVisible(steer.center(e)) then
            local key = "seen." .. e.prefab
            if not flags.get(key) then
                flags.set(key, true)
                events.emit("creature_first_seen", e)
            end
        end
    end
end

-- Onko pikselipiste näkyvissä (aina true ilman näkökenttää)
function Level:isVisible(x, y)
    if not self.fov then return true end
    local tx, ty = self.map:toTile(x, y)
    return self.fov.visible[self.map:index(tx, ty)] ~= nil
end

-- Ruudun kirkkaus piirtoa varten: näkyvä 1, nähty aiemmin himmeä, muu 0
function Level:tileLight(tx, ty)
    local fov = self.fov
    if not fov then return 1 end
    local i = self.map:index(tx, ty)
    if fov.visible[i] then return 1 end
    if fov.explored[i] then return 0.3 end
    return 0
end

---------------------------------------------------------------------------
-- Päivitys ja piirto
---------------------------------------------------------------------------

local function isUpdateSystem(_, system) return not system.isDraw end

function Level:update(dt)
    self.time = self.time + dt
    self.ecs:update(dt, isUpdateSystem)
    for _, sim in ipairs(self.sims) do sim:update(dt) end
    self:updateFov(false)

    -- Havaintoloki: näkyvissä olevien olentojen katseluaika kertyy
    self.observeTimer = (self.observeTimer or 0) + dt
    if self.observeTimer >= 0.5 and self.player and not self.player.removed then
        self.observeTimer = 0
        local px, py = steer.center(self.player)
        local seen = {}
        for _, e in ipairs(self:nearby(px, py, 140, function(o) return o.logText and not seen[o.prefab] end)) do
            if self:isVisible(steer.center(e)) then
                seen[e.prefab] = true
                flags.add("observed." .. e.prefab, 0.5)
                if not flags.get("seen." .. e.prefab) then flags.set("seen." .. e.prefab) end
            end
        end
    end
end

-- Piirtää kentän kameran näkemältä alueelta (x, y, w, h)
function Level:draw(x, y, w, h, debug)
    self.map:draw(x, y, w, h, self.fov and function(tx, ty) return self:tileLight(tx, ty) end)
    for _, sim in ipairs(self.sims) do
        if sim.draw then sim:draw(x, y, w, h) end
    end

    -- Olennot piirtojärjestykseen: ensin z, sitten alareunan y
    local list = {}
    for _, e in ipairs(self.ecs.entities) do
        if not e.removed and (e.sprite or e.shape or e.beam) and (not e.hidden or self.robotView) then
            local ex, ey = e.pos.x, e.pos.y
            if ex + e.size.w + 32 > x and ex - 32 < x + w and ey + e.size.h + 32 > y and ey - 32 < y + h
                and (e.player or self:isVisible(steer.center(e))) then
                table.insert(list, e)
            end
        end
    end
    table.sort(list, function(a, b)
        local za, zb = a.z or 0, b.z or 0
        if za ~= zb then return za < zb end
        return a.pos.y + a.size.h < b.pos.y + b.size.h
    end)
    local render = require("engine.render")
    for _, e in ipairs(list) do render.entity(e) end
    lighting.draw(self, x, y, w, h)
    local font = assets.font(8)
    love.graphics.setFont(font)
    for _, e in ipairs(list) do render.speech(e, font) end
    if self.def.drawOverlay then self.def.drawOverlay(self, x, y, w, h) end
    if self.robotView then render.robotView(self, list, x, y, w, h, font) end

    if debug and debug.showColliders then render.debugColliders(self, x, y, w, h) end
end

return Level
