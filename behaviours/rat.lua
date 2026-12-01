-- Rotta: vaeltelee sattumanvaraisesti ja pakenee uhkaa.
local steer = require("engine.steer")

local B = {}
B.initial = "wander"

local function newDirection(e, level, brain)
    if level.rng:random() < 0.25 then
        brain.dx, brain.dy = 0, 0 -- pysähtyy hetkeksi
    else
        local a = level.rng:random() * math.pi * 2
        brain.dx, brain.dy = math.cos(a), math.sin(a)
    end
    brain.turnAt = brain.time + 0.5 + level.rng:random() * 1.5
end

-- Uhka = pelaaja tai minotauri lähellä ja näkyvissä
local function threat(e, level)
    return level:findNearest(e, "player", 40, true) or level:findNearest(e, "minotaur", 56, true)
end

B.states = {
    wander = {
        enter = function(e, level, brain) newDirection(e, level, brain) end,
        update = function(e, dt, level, brain)
            if brain.time >= brain.turnAt then newDirection(e, level, brain) end
            steer.moveDir(e, brain.dx, brain.dy)
            brain.lookTimer = (brain.lookTimer or 0) - dt
            if brain.lookTimer <= 0 then
                brain.lookTimer = 0.25
                local t = threat(e, level)
                if t then
                    brain.threat = t
                    return "flee"
                end
            end
        end,
    },
    flee = {
        update = function(e, dt, level, brain)
            local t = brain.threat
            if not t or t.removed or brain.time > 1.2 then return "wander" end
            steer.moveAway(e, steer.center(t))
            e.vel.x, e.vel.y = e.vel.x * 1.6, e.vel.y * 1.6
        end,
    },
}

function B.onHitWall(e, tx, ty, normal, level, brain)
    if brain.state == "wander" then newDirection(e, level, brain) end
end

return B
