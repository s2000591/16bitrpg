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

        -- Ruutujen vaikutus: slow hidastaa, slippery (jää) tekee liikkeestä liukasta
        if e.collider and not e.flying then
            local cx, cy = level.map:toTile(e.pos.x + e.size.w / 2, e.pos.y + e.size.h / 2)
            local mult = 1
            if level.map:hasProp(cx, cy, "slow") then mult = mult * 0.55 end
            if (e.slowed or 0) > 0 then
                e.slowed = e.slowed - dt
                mult = mult * 0.4
            end
            vx, vy = vx * mult, vy * mult
            -- liukuhihna kuljettaa (kaikkea, myös esineitä)
            local conv = level.map:hasProp(cx, cy, "conveyor") and level.map.tileset:prop(level.map:get(cx, cy), "conveyor")
            if conv then
                local push = 34
                if conv == "n" then vy = vy - push elseif conv == "s" then vy = vy + push
                elseif conv == "e" then vx = vx + push else vx = vx - push end
            end
            -- kuuma ruutu polttaa
            if e.health and level.map:hasProp(cx, cy, "hot") and not e.fireproof then
                level:hurt(e, 1, nil, 0)
            end
            if level.map:hasProp(cx, cy, "slippery") then
                e.slide = e.slide or { x = 0, y = 0 }
                local k = math.min(1, dt * 1.5)
                e.slide.x = e.slide.x + (vx - e.slide.x) * k
                e.slide.y = e.slide.y + (vy - e.slide.y) * k
                vx, vy = e.slide.x, e.slide.y
            else
                e.slide = { x = vx, y = vy }
            end
        end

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
        if math.abs(vx) < 0.01 and math.abs(vy) < 0.01 then return end

        local goalX, goalY = e.pos.x + vx * dt, e.pos.y + vy * dt
        if e.collider and level.bump:hasItem(e) then
            local ax, ay, cols, len = level.bump:move(e, goalX, goalY, moveFilter)
            e.pos.x, e.pos.y = ax, ay
            for i = 1, len do
                local col = cols[i]
                if col.other.isTile then
                    if e.slide then
                        -- liukuessa seinään törmäys pysäyttää liukuman sen suunnassa
                        if col.normal.x ~= 0 then e.slide.x = 0 end
                        if col.normal.y ~= 0 then e.slide.y = 0 end
                    end
                    behaviours.hook(e, "onHitWall", level, col.other.tx, col.other.ty, col.normal)
                else
                    local o = col.other
                    -- työnnettävä (laatikko): pelaaja tai muu työntäjä siirtää sitä
                    if o.pushable and e.canPush ~= false and col.type == "slide" then
                        local px, py = vx * dt, vy * dt
                        if col.normal.x ~= 0 then py = 0 else px = 0 end
                        local ox, oy = level.bump:move(o, o.pos.x + px, o.pos.y + py, moveFilter)
                        o.pos.x, o.pos.y = ox, oy
                        level.events.emit("pushed", o, e)
                    end
                    behaviours.hook(e, "onTouch", level, o)
                end
            end
        else
            e.pos.x, e.pos.y = goalX, goalY
        end
    end

    return system
end
