-- Jalostamon käyttäjä: kun jalostamo on käytössä (plant.active), kulkee
-- koneiden välillä ja kuittaa työvuoron. Muuten käyttäytyy kuin rakentaja.
local steer = require("engine.steer")
local builder = require("behaviours.builder")

local B = {}
B.initial = "wander"
B.states = {
    wander = {
        update = function(e, dt, level, brain)
            if not level.flags.get("plant.active") then
                return builder.states.wander.update(e, dt, level, brain)
            end
            if not brain.target or brain.time > 6 then
                brain.time = 0
                local map = level.map
                local spots = {}
                for ty = 1, map.height - 2 do for tx = 1, map.width - 2 do
                    if map:is(tx, ty, "metal_floor") and (map:is(tx + 1, ty, "smelter") or map:is(tx, ty + 1, "smelter")
                        or map:is(tx - 1, ty, "smelter") or map:is(tx, ty - 1, "smelter")) then
                        table.insert(spots, { tx, ty })
                    end
                end end
                if #spots > 0 then
                    local s = spots[level.rng:random(#spots)]
                    brain.target = { map:tileCenter(s[1], s[2]) }
                    brain.path = level:path(e, brain.target[1], brain.target[2])
                end
                if level.rng:random() < 0.3 then
                    local lines = { "SHIFT 4471: RESUMED.", "TEMPERATURE NOMINAL.", "QUOTA: 287 YEARS BEHIND.", "BREAK TIME: DENIED." }
                    e.say = { text = lines[level.rng:random(#lines)], t = 2 }
                end
            end
            if brain.path then steer.followPath(e, brain.path) else steer.stop(e) end
        end,
    },
    go = builder.states.go,
    build = builder.states.build,
}
B.onHitWall = builder.onHitWall
return B
