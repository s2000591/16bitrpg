-- Pysyvä maailma: kentät muistavat tilansa, ja aika kuluu niissä myös
-- poissa ollessa.
--
-- Kun kentästä lähdetään, siitä otetaan tilannekuva (ruudut ja olennot).
-- Kun kenttään palataan, tilannekuva palautetaan, ja poissaoloaika
-- simuloidaan nopeasti (enintään maxCatchUp sekuntia): pähkinöistä on
-- kasvanut puita, home on levinnyt, labyrintti on muuttunut.
--
-- Pelin tila (liput ja tilannekuvat) tallennetaan tiedostoon save.json
-- LÖVEn tallennuskansioon. F8 poistaa tallennuksen.
local json = require("lib.json")
local flags = require("engine.flags")
local steer = require("engine.steer")

local world = { snapshots = {}, clock = 0, maxCatchUp = 90, SAVE = "save.json", enabled = true }

-- Olennon kentät, jotka tallennetaan (muut tulevat prefabista)
local KEEP = { "health", "lever", "displayName", "interact", "sprite", "lines", "program", "hidden" }

-- Kopio, josta puuttuvat ajonaikaiset kentät (_alkuiset), funktiot,
-- kuvat ja viittaukset toisiin olentoihin (JSON-tallennusta varten)
local function clean(v, depth)
    if type(v) ~= "table" then
        if type(v) == "function" or type(v) == "userdata" then return nil end
        return v
    end
    if depth > 5 or (v.pos and v.size) then return nil end
    local out = {}
    for k, x in pairs(v) do
        if type(k) ~= "string" or k:sub(1, 1) ~= "_" then out[k] = clean(x, depth + 1) end
    end
    return out
end

function world.snapshot(level)
    if not world.enabled or level.def.persistent == false then return end
    local layers = {}
    for _, layer in ipairs(level.map.layers) do
        local copy = {}
        for i = 1, #layer.data do copy[i] = layer.data[i] end
        layers[layer.name] = copy
    end
    local ents = {}
    for _, e in ipairs(level:all()) do
        if e.prefab and not e.player and not e.lifetime and not e.returnPad then
            local cx, cy = steer.center(e)
            local item = { prefab = e.prefab, x = cx, y = cy, extra = {} }
            for _, k in ipairs(KEEP) do item.extra[k] = clean(e[k], 0) end
            table.insert(ents, item)
        end
    end
    world.snapshots[level.name] = { seed = level.seed, layers = layers, entities = ents, clock = world.clock }
end

-- Palauttaa kentän tilannekuvasta. Palauttaa simuloitavan poissaoloajan.
function world.restore(level)
    local snap = world.snapshots[level.name]
    if not snap or level.def.persistent == false then return 0 end
    for name, data in pairs(snap.layers) do
        local layer = level.map:getLayer(name)
        for i = 1, #data do layer.data[i] = data[i] end
    end
    for ty = 0, level.map.height - 1 do
        for tx = 0, level.map.width - 1 do level:refreshTile(tx, ty) end
    end
    -- olennot: poistetaan generoidut, luodaan tallennetut
    for _, e in ipairs(level:all()) do
        if not e.player and not e.returnPad then level:remove(e) end
    end
    for _, item in ipairs(snap.entities) do
        local ok = pcall(function() level:spawn(item.prefab, item.x, item.y, item.extra) end)
        if not ok then print("world: could not restore " .. tostring(item.prefab)) end
    end
    level.ecs:refresh()
    return math.min(world.maxCatchUp, world.clock - snap.clock)
end

-- Nopea simulointi: aika kuluu pienin askelin ilman piirtoa
function world.catchUp(level, seconds)
    local step = 1 / 15
    for _ = 1, math.floor(seconds / step) do level:update(step) end
end

function world.save()
    if not world.enabled then return false end
    local data = { flags = flags.values, snapshots = world.snapshots, clock = world.clock }
    local ok, text = pcall(json.encode, data)
    if ok then love.filesystem.write(world.SAVE, text) end
    return ok
end

function world.load()
    if not love.filesystem.getInfo(world.SAVE) then return false end
    local ok, data = pcall(json.decode, love.filesystem.read(world.SAVE))
    if not ok or type(data) ~= "table" then return false end
    flags.values = data.flags or {}
    world.snapshots = data.snapshots or {}
    world.clock = data.clock or 0
    return true
end

function world.wipe()
    love.filesystem.remove(world.SAVE)
    world.snapshots = {}
    world.clock = 0
    flags.clear()
end

return world
