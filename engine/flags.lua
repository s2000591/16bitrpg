-- Pelin liput: pysyvä tieto siitä, mitä on tapahtunut
-- ("minotaur_understood", "seen.rat", "cable_break_found" ...).
-- Questit, dialogit ja havaintoloki voivat kysyä näitä.
-- Arvo voi olla mikä tahansa tallennettava arvo (true, luku, merkkijono).
local events = require("engine.events")

local flags = { values = {} }

function flags.get(name, default)
    local v = flags.values[name]
    if v == nil then return default end
    return v
end

function flags.set(name, value)
    if value == nil then value = true end
    local old = flags.values[name]
    if old == value then return end
    flags.values[name] = value
    events.emit("flag_changed", name, value, old)
end

-- Kasvattaa laskuria, esim. flags.add("rats_killed")
function flags.add(name, amount)
    flags.set(name, flags.get(name, 0) + (amount or 1))
end

function flags.clear()
    flags.values = {}
end

return flags
