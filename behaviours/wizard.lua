-- Velho: kulkee satunnaisiin paikkoihin ja zappaa rotat, jotka näkee suoraan
-- pää- tai sivusuunnassa (kuten dungeon-prototyypissä). Huutelee loitsuja.
local steer = require("engine.steer")

local B = {}
B.initial = "patrol"

local function zapTarget(e, level)
    local cx, cy = steer.center(e)
    for _, o in ipairs(level:nearby(cx, cy, e.zapRange, function(o) return o.tags.rat or o.tags.shrew end)) do
        local ox, oy = steer.center(o)
        -- vain suorat linjat (kuten dungeonissa) ja näköyhteys
        if (math.abs(ox - cx) < 8 or math.abs(oy - cy) < 8) and level:canSee(e, o) then return o end
    end
end

B.states = {
    patrol = {
        update = function(e, dt, level, brain)
            brain.cool = (brain.cool or 0) - dt
            if brain.cool <= 0 then
                local t = zapTarget(e, level)
                if t then
                    brain.cool = e.zapCooldown
                    local cx, cy = steer.center(e)
                    local tx, ty = steer.center(t)
                    level:spawn("zap", cx, cy, { beam = { x2 = tx, y2 = ty } })
                    level:kill(t, e)
                    if level.rng:random() < 0.5 then
                        e.say = { text = e.lines[level.rng:random(#e.lines)], t = 2 }
                    end
                    level.events.emit("wizard_zap", e, t)
                end
            end
            if not brain.path then
                local f = level.map:floorTiles()
                local pick = f[level.rng:random(#f)]
                brain.path = level:path(e, level.map:tileCenter(pick[1], pick[2]))
                if not brain.path then return end
            end
            if steer.followPath(e, brain.path) or brain.time > 20 then
                brain.path = nil
                brain.time = 0
            end
        end,
    },
}

return B
