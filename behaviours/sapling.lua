-- Unohdettu pähkinä: kasvaa puuksi, ellei sitä poimita (pähkinä on samassa
-- kohdassa poimittavana).
local steer = require("engine.steer")

local B = {}
B.initial = "grow"
B.states = {
    grow = {
        update = function(e, dt, level, brain)
            if brain.time < e.growTime then return end
            local map = level.map
            local tx, ty = map:toTile(steer.center(e))
            -- poimittiinko pähkinä?
            local cx, cy = steer.center(e)
            local nutLeft = #level:nearby(cx, cy, 6, function(o) return o.pickup and o.pickup.item == "nut" end) > 0
            if nutLeft and not map:isSolid(tx, ty) then
                local ts = map.tileSize
                local blocked = #level.bump:queryRect(tx * ts, ty * ts, ts, ts, function(o)
                    return not o.isTile and o.collider and not o.removed and not o.pickup
                end) > 0
                if not blocked then
                    map:set(tx, ty, e.growsInto)
                    -- puun alle jäävät esineet katoavat (ne ovat nyt puuta)
                    for _, n in ipairs(level.bump:queryRect(tx * ts, ty * ts, ts, ts, function(o) return o.pickup end)) do
                        level:remove(n)
                    end
                    level.events.emit("tree_grew", tx, ty)
                end
            end
            level:remove(e)
        end,
    },
}
return B
