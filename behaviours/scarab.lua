-- Skarabee: vaeltelee, ja jos lähellä on malmipallo, se työntää sitä
-- (pallo on työnnettävä). Välillä se pyörittää kokoon uuden pallon.
local steer = require("engine.steer")

local B = {}
B.initial = "wander"

B.states = {
    wander = {
        update = function(e, dt, level, brain)
            if not brain.dx or brain.time > (brain.turn or 0) then
                local a = level.rng:random() * 6.28
                brain.dx, brain.dy, brain.turn = math.cos(a), math.sin(a), brain.time + 2
            end
            steer.moveDir(e, brain.dx, brain.dy)
            brain.look = (brain.look or 0) - dt
            if brain.look <= 0 then
                brain.look = 0.8
                local cx, cy = steer.center(e)
                local ball = level:nearby(cx, cy, 70, function(o) return o.prefab == "ore_ball" end)[1]
                if ball then brain.ball = ball return "push" end
                -- uusi pallo harvoin, jos niitä on vähän
                if level.rng:random() < 0.03 and #level:nearby(cx, cy, 200, function(o) return o.prefab == "ore_ball" end) < 3 then
                    level:spawn("ore_ball", cx + 12, cy)
                end
            end
        end,
    },
    push = {
        update = function(e, dt, level, brain)
            local b = brain.ball
            if not b or b.removed or brain.time > 6 then return "wander" end
            -- mene pallon taakse ja työnnä samaan suuntaan
            brain.pdx = brain.pdx or (level.rng:random() < 0.5 and 1 or -1)
            local bx, by = steer.center(b)
            local tx = bx - brain.pdx * 10
            local _, _, d = steer.dirTo(e, tx, by)
            if d > 4 then steer.moveTowards(e, tx, by) else steer.moveDir(e, brain.pdx, 0) end
        end,
        exit = function(e, level, brain) brain.pdx = nil end,
    },
}

return B
