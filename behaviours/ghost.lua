-- Hologrammi: toistaa vanhoja ohjeitaan puhekuplina, välkkyy ja liikkuu
-- hitaasti edestakaisin.
local steer = require("engine.steer")

local B = {}
B.initial = "loop"

B.states = {
    loop = {
        update = function(e, dt, level, brain)
            brain.line = brain.line or level.rng:random(#e.lines)
            if brain.time > 4 then
                brain.time = 0
                brain.line = brain.line % #e.lines + 1
                local p = level.player
                if p and not p.removed and steer.distance(e, p) < 120 then
                    e.say = { text = e.lines[brain.line], t = 3, color = { 0.6, 0.95, 1, 1 } }
                end
            end
            brain.phase = (brain.phase or 0) + dt
            steer.moveDir(e, math.sin(brain.phase * 0.5), 0, e.talking and 0 or 8)
        end,
    },
}

return B
