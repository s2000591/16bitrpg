-- Hämähäkki: odottaa. Kun robotti on kantamalla ja näkyvissä, se ampuu
-- verkkoa (hidastaa). Liian lähellä se perääntyy.
local steer = require("engine.steer")

local B = {}
B.initial = "wait"

B.states = {
    wait = {
        update = function(e, dt, level, brain)
            brain.cool = (brain.cool or level.rng:random()) - dt
            local p = level:findNearest(e, "player", e.range, true)
            if not p then
                steer.stop(e)
                return
            end
            if steer.distance(e, p) < 28 then
                steer.moveAway(e, steer.center(p))
            else
                steer.stop(e)
            end
            if brain.cool <= 0 then
                brain.cool = e.shootCooldown
                local cx, cy = steer.center(e)
                local px, py = steer.center(p)
                local dx, dy = steer.dirTo(e, px, py)
                local shot = level:spawn("webshot", cx + dx * 8, cy + dy * 8, { owner = e })
                shot.vel.x, shot.vel.y = dx * shot.speed, dy * shot.speed
            end
        end,
    },
}

return B
