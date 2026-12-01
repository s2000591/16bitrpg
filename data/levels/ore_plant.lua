-- Malmijalostamo: robottiajan tehdas, jonka rakentajat ottavat käyttöön,
-- kun virta kytketään. Malmikouru -> liukuhihna -> suppilo -> sulatto ->
-- harkko -> liukuhihna -> työpenkki (harkoista työkaluja).
-- Malmia saa: minotaurilta (houkuttele malmisuonelle), kaivoksen ja aavikon
-- malmisuonista poralla, skarabeiden palloista.
local Grid = require("engine.grid")

return {
    name = "Ore processing plant",
    title = "ORE PROCESSING PLANT 2",
    music = { bpm = 120, scale = "minor", root = 82 },
    map = {
        generator = "custom", wall = "metal_wall", floor = "metal_floor", width = 50, height = 26,
        build = function(map, opts, rng)
            local g = Grid.new(map.width, map.height, "metal_floor")
            g:border("metal_wall")
            -- tulolinja: kourun alta itään suppiloon
            for x = 8, 21 do g:set(x, 12, "conveyor_e") end
            g:set(8, 11, "conveyor_s")
            g:set(22, 12, "hopper")
            g:rect(23, 10, 4, 5, "smelter")
            g:set(27, 12, "grate")
            for x = 28, 40 do g:set(x, 12, "conveyor_e") end
            -- laava-allas sulaton takana (kuuma!) ja putkia
            g:rect(23, 16, 4, 2, "lava")
            for x = 4, 46, 4 do g:set(x, 2, "pipe"); g:set(x, 23, "pipe") end
            g:rect(18, 5, 1, 4, "metal_wall"); g:rect(32, 5, 1, 4, "metal_wall")
            g:rect(18, 17, 1, 5, "metal_wall"); g:rect(32, 17, 1, 5, "metal_wall")
            g:paint(map, {}, function(v) return v end)
            local ts = map.tileSize
            local function at(tx, ty) return (tx + 0.5) * ts, (ty + 0.5) * ts end
            local objects = {}
            local function obj(t, tx, ty, props)
                local x, y = at(tx, ty)
                table.insert(objects, { type = t, x = x, y = y, props = props or {} })
            end
            obj("player_start", 3, 12)
            obj("ore_chute", 8, 10)
            obj("lever", 12, 5, { lever = { channel = "power" }, interact = { prompt = "POWER" } })
            obj("workbench", 44, 9)
            obj("sign", 4, 9, { interact = { text = "PLANT 2. DEPOSIT ORE IN THE CHUTE. PULL THE POWER LEVER. INGOTS ARRIVE ON THE RIGHT. FABRICATE TOOLS AT THE WORKBENCH.", prompt = "Read" } })
            for i = 1, 3 do obj("operator", 14 + i * 6, 7) end
            obj("slag_blob", 25, 20)
            obj("slag_blob", 40, 20)
            obj("ore", 5, 15); obj("ore", 6, 16); obj("ore", 5, 17)
            return objects
        end,
    },
    simulations = { { type = "smelter", time = 2.5, activeFlag = "plant.active" } },
    onLoad = function(level)
        level.events.on("lever_pulled", function(e)
            if e.lever.channel == "power" then
                level.flags.set("plant.active", e.lever.on)
                level:message(e.lever.on and "POWER ON. BUILDERS: SHIFT 4471 RESUMED." or "POWER OFF.", 4)
            end
        end)
        -- vipu muistaa tilansa
        if level.flags.get("plant.active") then
            for _, e in ipairs(level:all()) do if e.lever then e.lever.on = true end end
        end
    end,
}
