-- Liike ja törmäykset (bump-kirjasto).
--
-- Olento liikkuu nopeutensa (vel) ja mahdollisen tönäisyn (knock) verran.
-- Seiniä pitkin liu'utaan, joten vinottain seinään kävellessä ei jää jumiin.
-- Olennot menevät toistensa läpi, paitsi jos toisella on collider.blocks.
--
-- Törmäyksistä kutsutaan käytöksen koukkuja onHitWall ja onTouch.
local tiny = require("lib.tiny")
local behaviours = require("engine.behaviours")
local steer = require("engine.steer")

local function moveFilter(item, other)
    if other.isTile then
        if item.collider.ghost then return nil end
        return "slide"
    end
    if other.removed then return nil end
    if other.collider and other.collider.blocks and not item.collider.ghost then return "slide" end
    return "cross"
end

return function(level)
    local system = tiny.processingSystem()
    system.filter = tiny.requireAll("pos", "vel")

    function system:process(e, dt)
        if e.removed then return end
        local vx, vy = e.vel.x, e.vel.y
        if e.knock then
            vx, vy = vx + e.knock.x, vy + e.knock.y
            e.knock.t = e.knock.t - dt
            if e.knock.t <= 0 then e.knock = nil end
        end
        e.moving = (e.vel.x ~= 0 or e.vel.y ~= 0)
        if e.moving and not e.lockFacing then
            e.facing = steer.facingOf(e.vel.x, e.vel.y)
            if e.vel.x ~= 0 then e.hfacing = e.vel.x < 0 and "left" or "right" end
        end
        if vx == 0 and vy == 0 then return end

        local goalX, goalY = e.pos.x + vx * dt, e.pos.y + vy * dt
        if e.collider and level.bump:hasItem(e) then
            local ax, ay, cols, len = level.bump:move(e, goalX, goalY, moveFilter)
            e.pos.x, e.pos.y = ax, ay
            for i = 1, len do
                local col = cols[i]
                if col.other.isTile then
                    behaviours.hook(e, "onHitWall", level, col.other.tx, col.other.ty, col.normal)
                else
                    behaviours.hook(e, "onTouch", level, col.other)
                end
            end
        else
            e.pos.x, e.pos.y = goalX, goalY
        end
    end

    return system
end
