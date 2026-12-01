-- Automaattitestit. Ajo: love . --test
-- Tulostaa jokaisen testin tuloksen ja palauttaa true, jos kaikki menivät läpi.
local M = {}

local tests = {}
local function test(name, fn) table.insert(tests, { name = name, fn = fn }) end

local function eq(a, b, msg)
    if a ~= b then error((msg or "") .. " expected " .. tostring(b) .. ", got " .. tostring(a), 2) end
end

local Tileset = require("engine.tileset")
local tiled = require("engine.tiled")
local mapgen = require("engine.mapgen")
local entities = require("engine.entities")
local events = require("engine.events")
local flags = require("engine.flags")
local Level = require("engine.level")
local steer = require("engine.steer")

-- Onko olento kiinteän ruudun sisällä
local function insideWall(level, e)
    local map = level.map
    local x1, y1 = map:toTile(e.pos.x + 0.01, e.pos.y + 0.01)
    local x2, y2 = map:toTile(e.pos.x + e.size.w - 0.01, e.pos.y + e.size.h - 0.01)
    for ty = y1, y2 do
        for tx = x1, x2 do
            if map:isSolid(tx, ty) then return true end
        end
    end
    return false
end

local function count(level, prefab)
    local n = 0
    for _, e in ipairs(level:all()) do if e.prefab == prefab then n = n + 1 end end
    return n
end

test("tileset loads names and properties", function()
    local ts = Tileset.load("assets/tiles/tileset.tsj")
    eq(ts:gid("floor"), 1)
    assert(ts:prop(ts:gid("wall"), "solid"))
    assert(ts:prop(ts:gid("wall"), "diggable"))
    assert(ts:prop(ts:gid("wall"), "opaque"), "opaque defaults to solid")
    assert(not ts:prop(ts:gid("console"), "opaque"))
end)

test("tiled map loads layers and objects", function()
    local piece = tiled.load("data/maps/center_room.tmj")
    eq(piece.width, 15); eq(piece.height, 11)
    eq(#piece.objects, 2)
    eq(piece.objects[1].type, "minotaur")
    eq(piece.objects[2].props.interact.dialogue, "mine_guide", "dotted property")
end)

-- Jokainen generaattori ja sen jokainen esimerkki kolmella siemenellä:
-- kartta on yhtenäinen ja reunat ovat kiinteitä
for _, gen in ipairs(mapgen.list()) do
    test("generator '" .. gen .. "' presets make connected maps", function()
        local ts = Tileset.load("assets/tiles/tileset.tsj")
        local mod = mapgen.generators[gen]
        for _, preset in ipairs(mod.presets or {}) do
            for seed = 1, 3 do
                local def = { generator = gen }
                for k, v in pairs(preset) do if k ~= "name" then def[k] = v end end
                local map = mapgen.build(def, ts, seed)
                local _, n = mapgen.regions(map)
                eq(n, 1, gen .. "/" .. preset.name .. " seed " .. seed .. " regions")
                for x = 0, map.width - 1 do
                    assert(map:isSolid(x, 0) and map:isSolid(x, map.height - 1),
                        gen .. "/" .. preset.name .. " open border")
                end
            end
        end
    end)
end

test("maze generator respects a Tiled stamp", function()
    local ts = Tileset.load("assets/tiles/tileset.tsj")
    local def = { generator = "maze", width = 61, height = 41,
        stamps = { { tiled = "data/maps/center_room.tmj", at = "center" } } }
    local map, objects = mapgen.build(def, ts, 3)
    eq(#objects, 2, "stamp objects")
    local _, n = mapgen.regions(map)
    eq(n, 1)
end)

test("automaton rule parsing", function()
    local Grid = require("engine.grid")
    local born, survive = Grid.parseRule("B3/S23")
    assert(born[3] and not born[2] and survive[2] and survive[3] and not survive[4])
    -- vilkkuja (blinker) heilahtaa Life-säännöllä
    local g = Grid.new(5, 5, false)
    g:set(1, 2, true); g:set(2, 2, true); g:set(3, 2, true)
    g = g:automatonStep("B3/S23", false)
    assert(g:get(2, 1) and g:get(2, 2) and g:get(2, 3) and not g:get(1, 2))
end)

test("level loads player, Tiled objects and random spawns", function()
    events.clear(); flags.clear()
    local level = Level.load("labyrinth_test", 42)
    assert(level.player, "player")
    eq(count(level, "minotaur"), 1, "minotaur from Tiled")
    eq(count(level, "rat"), 14, "rats")
    eq(count(level, "shrew"), 5, "shrews")
    for _, e in ipairs(level:all()) do
        assert(not insideWall(level, e), e.prefab .. " spawned inside a wall")
    end
end)

test("digging updates the map and collisions", function()
    events.clear()
    local level = Level.load("labyrinth_test", 1)
    local dug
    events.on("tile_dug", function(tx, ty) dug = { tx, ty } end)
    local map = level.map
    for ty = 1, map.height - 2 do
        for tx = 1, map.width - 2 do
            if map:isDiggable(tx, ty) and not dug then
                assert(level:dig(tx, ty))
                assert(not map:isSolid(tx, ty))
                assert(level.tileItems[map:index(tx, ty)] == nil, "bump item removed")
            end
        end
    end
    assert(dug, "tile_dug event")
    assert(not level:dig(0, 0) or map:isDiggable(0, 0) == false)
end)

test("hitbox damages other factions once", function()
    events.clear()
    local level = Level.load("labyrinth_test", 3)
    local rat
    for _, e in ipairs(level:all()) do if e.prefab == "rat" then rat = e break end end
    rat.health.hp = 2
    local cx, cy = steer.center(rat)
    level:spawn("slash", cx, cy, { owner = level.player, damage = { faction = "player" } })
    level:update(1 / 60) -- lisää iskualueen maailmaan
    level:update(1 / 60)
    level:update(1 / 60)
    eq(rat.health.hp, 1, "hit only once")
    local ok = level:spawn("slash", cx, cy, { owner = level.player, damage = { faction = "prey" } })
    level:update(1 / 60); level:update(1 / 60)
    eq(rat.health.hp, 1, "same faction is not hurt")
end)

test("entity references are not copied", function()
    local a = entities.create("rat", 0, 0)
    local b = entities.create("slash", 0, 0, { owner = a })
    assert(b.owner == a)
end)

test("path finding finds a route across the maze", function()
    events.clear()
    local level = Level.load("labyrinth_test", 5)
    local map = level.map
    local floors = map:floorTiles()
    local far = floors[#floors]
    local path = level:path(level.player, map:tileCenter(far[1], far[2]))
    assert(path and #path > 10, "path")
end)

test("simulation runs 20 seconds without errors or creatures in walls", function()
    events.clear(); flags.clear()
    local level = Level.load("labyrinth_test", 7)
    local stuns, dug = 0, 0
    events.on("minotaur_stunned", function() stuns = stuns + 1 end)
    events.on("tile_dug", function() dug = dug + 1 end)
    for _ = 1, 60 * 20 do
        level:update(1 / 60)
    end
    for _, e in ipairs(level:all()) do
        if e.collider then assert(not insideWall(level, e), e.prefab .. " is inside a wall") end
    end
    print(string.format("    rats left %d, shrews %d, minotaur stuns %d, tiles dug %d",
        count(level, "rat"), count(level, "shrew"), stuns, dug))
end)

-- Jokainen kenttä latautuu ja pyörii 6 sekuntia virheittä, eikä mikään
-- kiinteä olento jää seinän sisään (lentävät ja haamut saavat)
for _, f in ipairs(love.filesystem.getDirectoryItems("data/levels")) do
    local name = f:match("^(.+)%.lua$")
    if name then
        test("level '" .. name .. "' loads and runs", function()
            events.clear(); flags.clear()
            local level = Level.load(name, 11)
            assert(level.player, "player")
            for _ = 1, 60 * 6 do level:update(1 / 60) end
            for _, e in ipairs(level:all()) do
                if e.collider and not e.collider.ghost and not e.flying and not e.pushable then
                    assert(not insideWall(level, e), name .. ": " .. tostring(e.prefab) .. " inside a wall")
                end
            end
        end)
    end
end

test("automaton puzzle solutions solve their puzzles", function()
    local Grid = require("engine.grid")
    for _, f in ipairs(love.filesystem.getDirectoryItems("data/puzzles")) do
        local p = love.filesystem.load("data/puzzles/" .. f)()
        local g = Grid.new(p.size, p.size, false)
        for _, c in ipairs(p.solution) do g:set(c[1], c[2], true) end
        assert(#p.solution <= p.maxCells, f .. " solution uses too many cells")
        for _ = 1, p.steps do g = g:automatonStep(p.rule, false) end
        for _, c in ipairs(p.targets) do assert(g:get(c[1], c[2]), f .. ": target " .. c[1] .. "," .. c[2] .. " not alive") end
        for _, c in ipairs(p.forbidden or {}) do assert(not g:get(c[1], c[2]), f .. ": forbidden cell alive") end
    end
end)

test("puzzle lab: crate on plate opens the door", function()
    events.clear(); flags.clear()
    local level = Level.load("puzzle_lab", 1)
    level:update(1 / 60)
    local door, plate, crate
    for _, e in ipairs(level:all()) do
        if e.door and not door then door = e end
        if e.plate and e.plate.channel == "r1" then plate = e end
        if e.prefab == "crate" and not crate then crate = e end
    end
    level:update(1 / 60)
    assert(door.door.open == false, "door starts closed")
    crate.pos.x, crate.pos.y = plate.pos.x, plate.pos.y
    level.bump:update(crate, crate.pos.x, crate.pos.y)
    level:update(1 / 60); level:update(1 / 60)
    assert(door.door.open == true, "door opens")
end)

test("quests advance from flags", function()
    events.clear(); flags.clear()
    local quests = require("engine.quests")
    local level = Level.load("hub", 1)
    quests.start("ratcatcher")
    assert(quests.isActive("ratcatcher"))
    flags.set("killed.rat", 5)
    quests.update(level)
    eq(flags.get("quest.ratcatcher.step"), 2)
    flags.set("liisa.rats_done")
    quests.update(level)
    assert(quests.isDone("ratcatcher"))
    eq(flags.get("item.egg"), 1)
end)

test("dialogues load and every option points to an existing node", function()
    for _, f in ipairs(love.filesystem.getDirectoryItems("data/dialogue")) do
        local d = love.filesystem.load("data/dialogue/" .. f)()
        for name, node in pairs(d.nodes) do
            if node.next then assert(d.nodes[node.next], f .. ": " .. name .. " -> " .. node.next) end
            for _, o in ipairs(node.options or {}) do
                if o.next then assert(d.nodes[o.next], f .. ": " .. name .. " option -> " .. o.next) end
            end
        end
    end
end)

test("ore plant: ore on the hopper becomes an ingot when powered", function()
    events.clear(); flags.clear()
    local level = Level.load("ore_plant", 1)
    local map = level.map
    local hx, hy
    for ty = 0, map.height - 1 do for tx = 0, map.width - 1 do
        if map:is(tx, ty, "hopper") then hx, hy = tx, ty end
    end end
    local x, y = map:tileCenter(hx, hy)
    level:spawn("ore", x, y)
    for _ = 1, 60 * 4 do level:update(1 / 60) end
    eq(flags.get("plant.ingots_made", 0), 0, "no power, no ingots")
    flags.set("plant.active")
    for _ = 1, 60 * 4 do level:update(1 / 60) end
    eq(flags.get("plant.ingots_made", 0), 1, "ingot made")
end)

test("conveyor carries items", function()
    events.clear(); flags.clear()
    local level = Level.load("ore_plant", 1)
    local map = level.map
    local cx, cy
    for tx = 0, map.width - 1 do
        if map:is(tx, 12, "conveyor_e") and not cx then cx, cy = tx, 12 end
    end
    local x, y = map:tileCenter(cx, cy)
    local ore = level:spawn("ore", x, y)
    for _ = 1, 30 do level:update(1 / 60) end
    assert(ore.pos.x > x, "ore moved east")
end)

test("language: words are learned by hearing them", function()
    flags.clear()
    local language = require("engine.language")
    local t1 = language.render("The {bullhead} is out.", true)
    assert(not t1:find("bullhead"), "unknown word scrambled")
    language.render("{bullhead}", true); local t3 = language.render("{bullhead}!", true)
    assert(t3:find("bullhead"), "learned after three times: " .. t3)
end)

test("world: snapshot and restore keep tiles and creatures", function()
    events.clear(); flags.clear()
    local world = require("engine.world")
    world.snapshots = {}
    local level = Level.load("forest", 4)
    level.map:set(5, 5, "crystal")
    local rats = count(level, "rat")
    world.snapshot(level)
    events.clear()
    local again = Level.load("forest", 4)
    world.restore(again)
    assert(again.map:is(5, 5, "crystal"), "tile restored")
    eq(count(again, "rat"), rats, "rats restored")
    local json = require("lib.json")
    assert(pcall(json.encode, { snapshots = world.snapshots }), "snapshot is JSON-safe")
    world.snapshots = {}
end)

test("drill digs an ore vein and ore drops", function()
    events.clear(); flags.clear()
    local level = Level.load("program_lab", 2)
    local p = level.player
    local tx, ty = level.map:toTile(steer.center(p))
    level.map:set(tx + 1, ty, "ore_vein")
    p.facing = "right"
    flags.set("weapon.drill")
    local weapons = require("engine.weapons")
    p.weaponIndex = 2
    eq(weapons.current(p).id, "drill")
    weapons.fire(p, level)
    level:update(1 / 60)
    assert(not level.map:isSolid(tx + 1, ty), "dug")
    local ores = 0
    for _, e in ipairs(level:all()) do if e.prefab == "ore" and level.map:toTile(e.pos.x, e.pos.y) == tx + 1 then ores = ores + 1 end end
    assert(ores >= 1, "ore dropped")
end)

test("helper bots run their program", function()
    events.clear(); flags.clear()
    local level = Level.load("program_lab", 3)
    local bot
    for _, e in ipairs(level:all()) do if e.prefab == "helperbot" then bot = e break end end
    bot.program = { { when = "see_ore", act = "collect" } }
    level:spawn("ore", bot.pos.x + 24, bot.pos.y + 4)
    for _ = 1, 60 * 6 do level:update(1 / 60) end
    assert((bot.cargo or 0) >= 1, "bot collected ore")
end)

test("food web: rats breed", function()
    events.clear(); flags.clear()
    local level = Level.load("food_web", 5)
    local before = count(level, "rat")
    for _ = 1, 60 * 20 do level:update(1 / 60) end
    assert(level.population and level.population.t >= 19, "population recorded")
    assert(count(level, "rat") ~= before or count(level, "snake") > 0, "something happened")
end)

test("flags and events", function()
    events.clear(); flags.clear()
    local changed
    events.on("flag_changed", function(name, v) changed = name .. "=" .. tostring(v) end)
    flags.add("x"); flags.add("x")
    eq(flags.get("x"), 2)
    eq(changed, "x=2")
end)

function M.run()
    local failed = 0
    for _, t in ipairs(tests) do
        local ok, err = xpcall(t.fn, debug.traceback)
        if ok then
            print("ok    " .. t.name)
        else
            failed = failed + 1
            print("FAIL  " .. t.name .. "\n" .. tostring(err))
        end
    end
    print(string.format("%d tests, %d failed", #tests, failed))
    return failed == 0
end

return M
