-- Roskienkerääjä: kerää asiat, joihin kukaan ei viittaa: soran (rubble ->
-- lattia), poimittavat esineet, jotka ovat maanneet pitkään, ja...
-- robotin, jos se seisoo liian kauan paikallaan. Kerätty robotti päätyy
-- teleporttihuoneeseen ("palautettu varastoon").
local steer = require("engine.steer")

local B = {}
B.initial = "sweep"

local function playerIdle(level, brain, dt)
    local p = level.player
    if not p or p.removed then return 0 end
    if p.moving or (p.attackCooldown or 0) > 0 then brain.idle = 0 else brain.idle = (brain.idle or 0) + dt end
    return brain.idle
end

B.states = {
    sweep = {
        update = function(e, dt, level, brain)
            local idle = playerIdle(level, brain, dt)
            local p = level.player
            if idle > e.idleThreshold and p and steer.distance(e, p) < 160 then
                e.say = { text = "UNREFERENCED OBJECT DETECTED.", t = 2 }
                return "collect"
            end
            if not brain.dx or brain.time > (brain.next or 0) then
                brain.next = brain.time + 2 + level.rng:random() * 3
                local a = level.rng:random() * math.pi * 2
                brain.dx, brain.dy = math.cos(a), math.sin(a)
            end
            steer.moveDir(e, brain.dx, brain.dy)
            -- sora edessä -> lattiaksi
            local map = level.map
            local tx, ty = map:toTile(steer.center(e))
            for dy = -1, 1 do
                for dx = -1, 1 do
                    if map:is(tx + dx, ty + dy, "rubble") then map:set(tx + dx, ty + dy, level.def.collectorFloor or "floor") end
                end
            end
        end,
    },
    collect = {
        update = function(e, dt, level, brain)
            local p = level.player
            if not p or p.removed then return "sweep" end
            if playerIdle(level, brain, dt) == 0 then
                e.say = { text = "REFERENCE FOUND. CANCELLING.", t = 2 }
                return "sweep"
            end
            local px, py = steer.center(p)
            if steer.moveTowards(e, px, py, e.speed * 1.5, 12) then
                e.say = { text = "COLLECTED.", t = 2 }
                level:message("You were garbage collected. Returned to storage.", 3)
                level.flags.add("robot.collected")
                level.events.emit("change_level", "hub")
            end
        end,
    },
}

function B.onHitWall(e, tx, ty, normal, level, brain)
    brain.next = 0
end

return B
