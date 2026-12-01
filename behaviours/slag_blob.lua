-- Kuonaolento: hidas, lähestyy lämpöä (robottia), jättää välillä kuumaa kuonaa.
local steer = require("engine.steer")

local B = {}
B.initial = "ooze"
B.states = {
    ooze = {
        update = function(e, dt, level, brain)
            local p = level:findNearest(e, "player", 90, true)
            if p then
                steer.moveTowards(e, steer.center(p))
            else
                if not brain.dx or brain.time > (brain.turn or 0) then
                    local a = level.rng:random() * 6.28
                    brain.dx, brain.dy, brain.turn = math.cos(a), math.sin(a), brain.time + 3
                end
                steer.moveDir(e, brain.dx, brain.dy)
            end
            brain.drip = (brain.drip or 4) - dt
            if brain.drip <= 0 then
                brain.drip = 4 + level.rng:random() * 4
                local tx, ty = level.map:toTile(steer.center(e))
                local map = level.map
                if not map:isSolid(tx, ty) and (map:is(tx, ty, "metal_floor") or map:is(tx, ty, "grate") == false) then
                    if not map:hasProp(tx, ty, "conveyor") and not map:is(tx, ty, "hopper") then map:set(tx, ty, "slag") end
                end
            end
        end,
    },
}
return B
