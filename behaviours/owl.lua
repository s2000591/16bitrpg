-- Pöllö: lentää korkealla (seinien yli), sukeltaa saaliin päälle, istuu välillä.
local steer = require("engine.steer")

local B = {}
B.initial = "glide"

B.states = {
    glide = {
        update = function(e, dt, level, brain)
            brain.a = (brain.a or level.rng:random() * 6.28) + (level.rng:random() - 0.5) * dt * 2
            steer.moveDir(e, math.cos(brain.a), math.sin(brain.a), e.speed * 0.7)
            local map = level.map
            local tx, ty = map:toTile(steer.center(e))
            if tx <= 1 or ty <= 1 or tx >= map.width - 2 or ty >= map.height - 2 then brain.a = brain.a + math.pi end
            brain.look = (brain.look or 0) - dt
            if brain.look <= 0 then
                brain.look = 0.5
                local hungry = e.hunger and (e.hunger.t or 0) > e.hunger.max * 0.3
                if hungry then
                    local prey = level:findNearest(e, "rat", 110) or level:findNearest(e, "snake", 110)
                    if prey then brain.prey = prey return "dive" end
                end
            end
            if brain.time > 12 then return "perch" end
        end,
    },
    dive = {
        update = function(e, dt, level, brain)
            local p = brain.prey
            if not p or p.removed or brain.time > 4 then return "glide" end
            local px, py = steer.center(p)
            steer.moveTowards(e, px, py, e.speed * 1.6)
            if steer.distance(e, p) < 8 then
                level:kill(p, e)
                e.say = { text = "HOO.", t = 1 }
                return "perch"
            end
        end,
    },
    perch = {
        enter = function(e) steer.stop(e) end,
        update = function(e, dt, level, brain)
            if brain.time > 4 then return "glide" end
        end,
    },
}
return B
