-- Signaalit: puzzle-osat kytketään toisiinsa kanavien nimillä.
--
-- Lähde (painelaatta, vipu, konsoli, soluautomaattipääte...) kytkee kanavan
-- päälle tai pois: signals.set(lähde, "kanava", true). Kanava on päällä, kun
-- vähintään yksi lähde pitää sitä päällä. Vastaanottajat (ovet...) kysyvät
-- signals.isOn("kanava"). Muutoksesta lähtee tapahtuma "signal_changed".
local events = require("engine.events")

local signals = { sources = {} }

function signals.clear()
    signals.sources = {}
end

function signals.set(source, channel, on)
    if not channel then return end
    local set = signals.sources[channel]
    if not set then
        set = {}
        signals.sources[channel] = set
    end
    local was = next(set) ~= nil
    set[source] = on and true or nil
    local now = next(set) ~= nil
    if was ~= now then events.emit("signal_changed", channel, now) end
end

function signals.isOn(channel)
    local set = signals.sources[channel]
    return set ~= nil and next(set) ~= nil
end

-- Monen kanavan ehto: mode "all" (kaikki päällä) tai "any" (jokin päällä)
function signals.check(channels, mode)
    if type(channels) == "string" then return signals.isOn(channels) end
    local any, all = false, true
    for _, c in ipairs(channels) do
        if signals.isOn(c) then any = true else all = false end
    end
    if mode == "any" then return any end
    return all
end

return signals
