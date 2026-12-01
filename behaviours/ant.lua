-- Muurahainen: feromonien seuraaja (kentän pheromones-simulaatio).
--   search: vaeltelee, seuraa ruokahajua, jättää kotihajua
--   carry:  löysi ruokaa, palaa kohti pesää kotihajua seuraten, jättää ruokahajua
-- Yksittäinen muurahainen on tyhmä; polut syntyvät yhteisestä hajusta.
local steer = require("engine.steer")

local B = {}
B.initial = "search"

local function wander(e, level, brain, field)
    local ph = level.pheromones
    local cx, cy = steer.center(e)
    brain.a = (brain.a or level.rng:random() * 6.28) + (level.rng:random() - 0.5) * 1.2
    local dx, dy = math.cos(brain.a), math.sin(brain.a)
    if ph then
        local gx, gy, strength = ph:gradient(field, cx, cy)
        if strength > 0.05 then
            dx, dy = dx * 0.4 + gx, dy * 0.4 + gy
            brain.a = math.atan2(dy, dx)
        end
    end
    steer.moveDir(e, dx, dy)
end

B.states = {
    search = {
        enter = function(e) e.sprite.tint = nil end,
        update = function(e, dt, level, brain)
            local ph = level.pheromones
            local cx, cy = steer.center(e)
            if ph then ph:deposit("home", cx, cy, dt * 3) end
            wander(e, level, brain, "food")
            brain.look = (brain.look or 0) - dt
            if brain.look <= 0 then
                brain.look = 0.3
                local food = level:nearby(cx, cy, 10, function(o) return o.foodSource end)[1]
                if food then return "carry" end
            end
        end,
    },
    carry = {
        enter = function(e, level, brain)
            e.sprite.tint = { 1, 1, 0.6 }
            brain.a = brain.a + math.pi
        end,
        update = function(e, dt, level, brain)
            local ph = level.pheromones
            local cx, cy = steer.center(e)
            if ph then ph:deposit("food", cx, cy, dt * 6) end
            local hill = level:nearby(cx, cy, 60, function(o) return o.antHill end)[1]
            if hill then
                local hx, hy = steer.center(hill)
                steer.moveTowards(e, hx, hy)
                if hill._dist < 8 then
                    level.flags.add("ants.food_delivered")
                    level.events.emit("ant_delivered", e)
                    return "search"
                end
            else
                wander(e, level, brain, "home")
            end
            if brain.time > 40 then return "search" end
        end,
    },
}

function B.onHitWall(e, tx, ty, normal, level, brain)
    brain.a = math.atan2(normal.y, normal.x) + (level.rng:random() - 0.5) * 1.5
end

return B
