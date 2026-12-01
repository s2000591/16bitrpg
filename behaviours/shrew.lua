-- Päästäinen: pysyy paikallaan, kunnes sitä häiritään. Silloin se kaivaa
-- itselleen tietä poispäin häiritsijästä. Jättää pölypilviä jälkeensä.
local steer = require("engine.steer")

local B = {}
B.initial = "idle"

-- Pääsuunta poispäin pisteestä (päästäinen kaivaa suoria käytäviä)
local function awayDirection(e, x, y)
    local dx, dy = steer.dirTo(e, x, y)
    if math.abs(dx) > math.abs(dy) then return dx > 0 and -1 or 1, 0 end
    return 0, dy > 0 and -1 or 1
end

B.states = {
    idle = {
        enter = function(e, level, brain) steer.stop(e) end,
        update = function(e, dt, level, brain)
            local p = level:findNearest(e, "player", e.disturbRadius)
            if p then
                brain.disturber = p
                return "dig"
            end
        end,
    },
    dig = {
        enter = function(e, level, brain)
            brain.calm = 0
            brain.dx, brain.dy = awayDirection(e, steer.center(brain.disturber))
            level.events.emit("shrew_disturbed", e)
        end,
        update = function(e, dt, level, brain)
            local p = brain.disturber
            if p and not p.removed and steer.distance(e, p) < e.disturbRadius then
                brain.calm = 0
            else
                brain.calm = brain.calm + dt
                if brain.calm > e.calmDownTime then return "idle" end
            end
            steer.moveDir(e, brain.dx, brain.dy)
        end,
    },
}

-- Seinään osuessa kaivaa sen läpi. Jos seinä ei ole kaivettava, vaihtaa suuntaa.
function B.onHitWall(e, tx, ty, normal, level, brain)
    if brain.state ~= "dig" then return end
    brain.digTimer = (brain.digTimer or 0) + love.timer.getDelta()
    if brain.digTimer < 0.25 then return end -- kaivaminen vie hetken
    brain.digTimer = 0
    if level:dig(tx, ty) then
        level:spawn("dust", level.map:tileCenter(tx, ty))
    else
        brain.dx, brain.dy = brain.dy, -brain.dx -- käänny 90 astetta
    end
end

return B
