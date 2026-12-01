-- Tapahtumaväylä (hump.signal). Kuka tahansa voi lähettää tapahtuman ja kuka
-- tahansa kuunnella sitä, eikä lähettäjän tarvitse tietää kuuntelijoista.
--
--   events.on("entity_died", function(e, killer) ... end)
--   events.emit("entity_died", e, killer)
--
-- Moottorin omat tapahtumat on lueteltu ENGINE.md:ssä.
local Signal = require("lib.hump.signal")

local events = {}
local bus = Signal.new()

-- Palauttaa kuuntelijan, jolla sen voi myöhemmin poistaa events.off:lla.
function events.on(name, fn)
    return bus:register(name, fn)
end

function events.off(name, fn)
    bus:remove(name, fn)
end

function events.emit(name, ...)
    bus:emit(name, ...)
end

-- Tyhjentää kaikki kuuntelijat, esim. kentän vaihtuessa.
function events.clear(name)
    if name then
        bus:clear(name)
    else
        bus = Signal.new()
    end
end

return events
