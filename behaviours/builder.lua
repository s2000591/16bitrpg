-- Rakentaja: etsii läheltä kaivettua soraa (rubble) ja muuraa sen takaisin
-- seinäksi. Ei korjaa ruutua, jossa joku seisoo.
local steer = require("engine.steer")

local B = {}
B.initial = "wander"

local function findRubble(e, level)
    local map = level.map
    local cx, cy = map:toTile(steer.center(e))
    local r = e.searchRadius
    local best, bd
    for ty = cy - r, cy + r do
        for tx = cx - r, cx + r do
            if map:is(tx, ty, "rubble") then
                local d = math.abs(tx - cx) + math.abs(ty - cy)
                if not bd or d < bd then best, bd = { tx, ty }, d end
            end
        end
    end
    return best
end

B.states = {
    wander = {
        enter = function(e, level, brain) brain.look = 0 end,
        update = function(e, dt, level, brain)
            brain.look = (brain.look or 0) - dt
            if brain.look <= 0 then
                brain.look = 1
                local t = findRubble(e, level)
                if t then
                    brain.target = t
                    brain.path = level:path(e, level.map:tileCenter(t[1], t[2]))
                    if brain.path then return "go" end
                end
                local a = level.rng:random() * math.pi * 2
                brain.dx, brain.dy = math.cos(a), math.sin(a)
            end
            steer.moveDir(e, brain.dx or 0, brain.dy or 0, e.speed * 0.6)
        end,
    },
    go = {
        update = function(e, dt, level, brain)
            local t = brain.target
            if not level.map:is(t[1], t[2], "rubble") then return "wander" end
            local tx, ty = level.map:tileCenter(t[1], t[2])
            local _, _, dist = steer.dirTo(e, tx, ty)
            if dist < 14 then return "build" end
            if steer.followPath(e, brain.path) or brain.time > 10 then return "wander" end
        end,
    },
    build = {
        enter = function(e) steer.stop(e) end,
        update = function(e, dt, level, brain)
            if brain.time >= e.repairTime then
                local t = brain.target
                local ts = level.map.tileSize
                local blocked = #level.bump:queryRect(t[1] * ts, t[2] * ts, ts, ts, function(o)
                    return not o.isTile and o.collider and not o.removed
                end) > 0
                if not blocked and level.map:is(t[1], t[2], "rubble") then
                    level.map:set(t[1], t[2], level.def.builderWall or "wall")
                    level:spawn("dust", level.map:tileCenter(t[1], t[2]))
                    level.events.emit("wall_repaired", t[1], t[2])
                end
                return "wander"
            end
        end,
    },
}

function B.onHitWall(e, tx, ty, normal, level, brain)
    if brain.state == "wander" then brain.look = 0 end
end

return B
