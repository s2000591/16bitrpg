-- Reaaliaikainen taistelu: iskualueet (damage) ja kosketusvahinko
-- (contactDamage).
--
--   damage = { amount, faction, knockback }   iskualue, osuu kerran kuhunkin
--   contactDamage = { amount, knockback, active = true }
--
-- Vahinko osuu olentoihin, joilla on health ja eri faction kuin tekijällä.
local tiny = require("lib.tiny")

-- Mihin rikottava ruutu muuttuu (oletus "rubble")
local BREAKS_INTO = { bush = "grass", fungus_wall = "slime", wax_wall = "honey", cheese_wall = "rubble", mold = "floor" }

return function(level)
    local system = tiny.processingSystem()
    system.filter = tiny.requireAny("damage", "contactDamage")

    local function targetsIn(e)
        return level.bump:queryRect(e.pos.x, e.pos.y, e.size.w, e.size.h, function(item)
            return not item.isTile and item ~= e and item ~= e.owner and item.health and not item.dead
        end)
    end

    function system:process(e, dt)
        if e.dead or e.removed then return end

        local d = e.damage
        if d and d.breaks ~= false and not d.brokeTiles then
            -- iskualue rikkoo osumansa breakable-ruudut (pensaat, sieniseinät...)
            d.brokeTiles = true
            local map = level.map
            local x1, y1 = map:toTile(e.pos.x, e.pos.y)
            local x2, y2 = map:toTile(e.pos.x + e.size.w - 0.01, e.pos.y + e.size.h - 0.01)
            for ty = y1, y2 do
                for tx = x1, x2 do
                    if map:hasProp(tx, ty, "breakable") then
                        local name = map.tileset:prop(map:get(tx, ty), "name")
                        map:set(tx, ty, BREAKS_INTO[name] or "rubble")
                        level.events.emit("tile_broken", tx, ty, name)
                        level:spawn("dust", map:tileCenter(tx, ty))
                    end
                end
            end
        end
        if d then
            d.hit = d.hit or {}
            local faction = d.faction or e.faction
            for _, t in ipairs(targetsIn(e)) do
                if not d.hit[t] and t.faction ~= faction then
                    d.hit[t] = true
                    level:hurt(t, d.amount or 1, e, d.knockback)
                end
            end
        end

        local c = e.contactDamage
        if c and c.active ~= false then
            for _, t in ipairs(targetsIn(e)) do
                if t.faction ~= e.faction then
                    level:hurt(t, c.amount or 1, e, c.knockback)
                end
            end
        end
    end

    return system
end
