-- Kyläläinen: kävelee kotinsa lähellä, pysähtyy ja kääntyy robottia kohti
-- puhuessa (e.talking asetetaan dialogitilassa).
local steer = require("engine.steer")

local B = {}
B.initial = "idle"

function B.init(e, level, brain)
    brain.hx, brain.hy = steer.center(e)
    e.villagerId = tostring(1000 + level.rng:random(8999)) -- vanha asiakasnumero robotin näkymään
end

B.states = {
    idle = {
        enter = function(e) steer.stop(e) end,
        update = function(e, dt, level, brain)
            if e.talking then
                local p = level.player
                if p then
                    local px, py = steer.center(p)
                    local dx, dy = steer.dirTo(e, px, py)
                    e.facing = steer.facingOf(dx, dy)
                end
                return
            end
            if brain.time > 1.5 + level.rng:random() * 3 then return "walk" end
        end,
    },
    walk = {
        enter = function(e, level, brain)
            local r = e.homeRadius * level.map.tileSize
            brain.tx = brain.hx + (level.rng:random() - 0.5) * 2 * r
            brain.ty = brain.hy + (level.rng:random() - 0.5) * 2 * r
        end,
        update = function(e, dt, level, brain)
            if e.talking then return "idle" end
            if steer.moveTowards(e, brain.tx, brain.ty, e.speed, 3) or brain.time > 4 then return "idle" end
        end,
    },
}

function B.onHitWall(e, tx, ty, normal, level, brain)
    if brain.state == "walk" then return "idle" end
end

return B
