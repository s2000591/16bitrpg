-- Kaikulepakko: lentää siksakkia ja lähettää kaikuluotauksen (valopulssi).
local steer = require("engine.steer")

local B = {}
B.initial = "fly"
B.states = {
    fly = {
        update = function(e, dt, level, brain)
            brain.a = (brain.a or level.rng:random() * 6.28) + (level.rng:random() - 0.5) * 3 * dt * 4
            steer.moveDir(e, math.cos(brain.a), math.sin(brain.a))
            local map = level.map
            local tx, ty = map:toTile(steer.center(e))
            if tx <= 1 or ty <= 1 or tx >= map.width - 2 or ty >= map.height - 2 then brain.a = brain.a + math.pi end
            brain.ping = (brain.ping or level.rng:random() * 2) - dt
            if brain.ping <= 0 then
                brain.ping = 2 + level.rng:random() * 2
                level:spawn("ping", steer.center(e))
                level.events.emit("bat_ping", e)
            end
        end,
    },
}
return B
