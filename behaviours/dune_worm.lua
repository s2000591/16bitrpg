-- Dyynimato: hiekan alla (hidden) se seuraa tärinää eli liikkuvaa robottia.
-- Lähellä se nousee pintaan, puree ja sukeltaa takaisin. Jos robotti
-- pysähtyy, mato menettää jäljen. Robotin näkymä (V) paljastaa sen.
local steer = require("engine.steer")

local B = {}
B.initial = "burrow"

B.states = {
    burrow = {
        enter = function(e) e.hidden = true; e.collider.ghost = true; e.contactDamage.active = false end,
        update = function(e, dt, level, brain)
            local p = level.player
            brain.dust = (brain.dust or 0) - dt
            if brain.dust <= 0 and e.moving then
                brain.dust = 0.35
                local cx, cy = steer.center(e)
                level:spawn("dust", cx, cy, { size = { w = 6, h = 6 } })
            end
            if p and not p.removed and p.moving and steer.distance(e, p) < 130 then
                local px, py = steer.center(p)
                steer.moveTowards(e, px, py)
                if steer.distance(e, p) < 14 then return "surface" end
            else
                -- vaeltelee hiekassa
                if not brain.dx or brain.time > (brain.turn or 0) then
                    local a = level.rng:random() * 6.28
                    brain.dx, brain.dy, brain.turn = math.cos(a), math.sin(a), brain.time + 2
                end
                steer.moveDir(e, brain.dx, brain.dy, e.speed * 0.5)
            end
        end,
    },
    surface = {
        enter = function(e, level)
            e.hidden = false
            e.collider.ghost = false
            e.contactDamage.active = true
            steer.stop(e)
            e.say = { text = "*SHHRRAAK*", t = 1 }
            level.events.emit("worm_surfaced", e)
        end,
        update = function(e, dt, level, brain)
            if brain.time > 1.4 then return "burrow" end
        end,
    },
}

return B
