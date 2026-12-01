-- Sulatto: malmi, joka päätyy suppiloon (hopper-ruutu), sulatetaan ja
-- harkko ilmestyy ulostuloon (grate-ruudut). Liukuhihnat kuljettavat
-- malmin suppiloon ja harkot ulos.
--
--   { type = "smelter", time = 2.5, activeFlag = "plant.active" }
-- Sulatto toimii vain, kun activeFlag on asetettu (rakentajat ottivat
-- jalostamon käyttöön).
local steer = require("engine.steer")

return function(level, opts)
    local map = level.map
    local sim = { queue = {}, timer = 0, outputs = {}, nextOut = 1 }
    for ty = 0, map.height - 1 do
        for tx = 0, map.width - 1 do
            if map:is(tx, ty, "grate") then table.insert(sim.outputs, { tx, ty }) end
        end
    end

    function sim:update(dt)
        local active = not opts.activeFlag or level.flags.get(opts.activeFlag)
        -- suppiloon päätynyt malmi jonoon
        for _, e in ipairs(level:all()) do
            if e.prefab == "ore" and not e.removed then
                local tx, ty = map:toTile(steer.center(e))
                if map:is(tx, ty, "hopper") then
                    level:remove(e)
                    table.insert(self.queue, 0)
                    level.events.emit("ore_received")
                end
            end
        end
        if not active or #self.queue == 0 or #self.outputs == 0 then return end
        self.timer = self.timer + dt
        if self.timer >= (opts.time or 2.5) then
            self.timer = 0
            table.remove(self.queue, 1)
            local o = self.outputs[self.nextOut]
            self.nextOut = self.nextOut % #self.outputs + 1
            local x, y = map:tileCenter(o[1], o[2])
            level:spawn("ingot", x, y)
            level:spawn("pulse", x, y, { size = { w = 20, h = 20 }, shape = { color = { 1, 0.6, 0.2, 0.5 } } })
            level.flags.add("plant.ingots_made")
            level.events.emit("ingot_made")
        end
    end

    return sim
end
