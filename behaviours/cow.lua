-- Lehmä: laiduntaa. Jos se näkee robotin, se tuijottaa, ja minotaurin
-- ohjelmanpätkä herää: valmistautuminen ja ryntäys suoraan. Seinään
-- osuessaan lehmä ei kestä kuten minotauri.
local steer = require("engine.steer")

local B = {}
B.initial = "graze"

B.states = {
    graze = {
        enter = function(e) e.anim = nil end,
        update = function(e, dt, level, brain)
            if not brain.dx or brain.time > (brain.next or 0) then
                brain.next = brain.time + 1 + level.rng:random() * 3
                if level.rng:random() < 0.5 then brain.dx, brain.dy = 0, 0
                else
                    local a = level.rng:random() * math.pi * 2
                    brain.dx, brain.dy = math.cos(a), math.sin(a)
                end
            end
            if brain.dx == 0 then steer.stop(e) else steer.moveDir(e, brain.dx, brain.dy) end
            brain.look = (brain.look or 0) - dt
            if brain.look <= 0 then
                brain.look = 0.5
                local p = level:findNearest(e, "player", 70, true)
                if p then brain.target = p return "stare" end
            end
        end,
    },
    stare = {
        enter = function(e, level, brain)
            steer.stop(e)
            e.say = { text = "MOO?", t = 1.2 }
        end,
        update = function(e, dt, level, brain)
            local p = brain.target
            if not p or p.removed or steer.distance(e, p) > 100 then return "graze" end
            if brain.time > 1.6 then
                local px, py = steer.center(p)
                brain.cdx, brain.cdy = steer.dirTo(e, px, py)
                return "charge"
            end
        end,
    },
    charge = {
        enter = function(e, level, brain)
            e.contactDamage.active = true
            e.lockFacing = true
            e.hfacing = brain.cdx < 0 and "left" or "right"
            e.say = { text = "MOOOO!", t = 1 }
        end,
        update = function(e, dt, level, brain)
            steer.moveDir(e, brain.cdx, brain.cdy, e.chargeSpeed)
            if brain.time > 2 then return "graze" end
        end,
        exit = function(e)
            e.contactDamage.active = false
            e.lockFacing = false
        end,
    },
}

function B.onHitWall(e, tx, ty, normal, level, brain)
    if brain.state == "charge" then
        level.events.emit("cow_crashed", e)
        level:kill(e, nil)
    end
end

return B
