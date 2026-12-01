-- Mehiläinen: lentelee kotinsa ympärillä. Hyökkää, jos robotti rikkoo
-- vahaseiniä lähellä tai menee liian lähelle hunajaa.
local steer = require("engine.steer")

local B = {}
B.initial = "buzz"

function B.init(e, level, brain)
    brain.hx, brain.hy = steer.center(e)
    level.events.on("tile_broken", function(tx, ty, name)
        if e.removed or name ~= "wax_wall" then return end
        local x, y = level.map:tileCenter(tx, ty)
        if (x - brain.hx) ^ 2 + (y - brain.hy) ^ 2 < 100 * 100 then brain.angry = 6 end
    end)
end

B.states = {
    buzz = {
        enter = function(e) e.contactDamage.active = false end,
        update = function(e, dt, level, brain)
            brain.a = (brain.a or 0) + (level.rng:random() - 0.5) * 2
            local cx, cy = steer.center(e)
            local dx, dy = math.cos(brain.a), math.sin(brain.a)
            dx, dy = dx + (brain.hx - cx) * 0.03, dy + (brain.hy - cy) * 0.03
            steer.moveDir(e, dx, dy)
            if (brain.angry or 0) > 0 then return "attack" end
            local p = level:findNearest(e, "player", 30, true)
            if p then brain.angry = 3 end
        end,
    },
    attack = {
        enter = function(e) e.contactDamage.active = true end,
        update = function(e, dt, level, brain)
            brain.angry = brain.angry - dt
            local p = level.player
            if brain.angry <= 0 or not p or p.removed then return "buzz" end
            local px, py = steer.center(p)
            steer.moveTowards(e, px + (level.rng:random() - 0.5) * 20, py + (level.rng:random() - 0.5) * 20, e.speed * 1.5)
        end,
    },
}

return B
