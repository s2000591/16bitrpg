-- Käärme: luikertelee ja jahtaa saalista (päästäiset, rotat), jonka näkee.
-- Puree myös robottia, jos se tulee liian lähelle.
local steer = require("engine.steer")

local B = {}
B.initial = "slither"

local function findPrey(e, level)
    for _, tag in ipairs(e.prey) do
        local p = level:findNearest(e, tag, 90, true)
        if p then return p end
    end
end

B.states = {
    slither = {
        update = function(e, dt, level, brain)
            brain.wiggle = (brain.wiggle or 0) + dt * 5
            if not brain.dx or brain.time > (brain.turnAt or 0) then
                local a = level.rng:random() * math.pi * 2
                brain.dx, brain.dy = math.cos(a), math.sin(a)
                brain.turnAt = brain.time + 1 + level.rng:random() * 2
            end
            -- mutkitteleva liike: suunta heiluu sivuttain
            local s = math.sin(brain.wiggle) * 0.6
            steer.moveDir(e, brain.dx - brain.dy * s, brain.dy + brain.dx * s)
            brain.look = (brain.look or 0) - dt
            if brain.look <= 0 then
                brain.look = 0.4
                local p = findPrey(e, level)
                if p then brain.prey = p return "hunt" end
            end
        end,
    },
    hunt = {
        update = function(e, dt, level, brain)
            local p = brain.prey
            if not p or p.removed or brain.time > 6 then return "slither" end
            local px, py = steer.center(p)
            steer.moveTowards(e, px, py, e.huntSpeed)
        end,
    },
}

function B.onHitWall(e, tx, ty, normal, level, brain)
    if brain.state == "slither" then brain.dx, brain.dy = normal.x ~= 0 and normal.x or brain.dx, normal.y ~= 0 and normal.y or brain.dy end
end

return B
