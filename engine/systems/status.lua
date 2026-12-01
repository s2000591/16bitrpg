-- Ajastimet, jotka kuuluvat kaikille olennoille: haavoittumattomuus
-- osuman jälkeen ja osumavälähdys.
local tiny = require("lib.tiny")

return function(level)
    local system = tiny.processingSystem()
    system.filter = tiny.requireAny("health", "hurtFlash")

    function system:process(e, dt)
        if e.invuln and e.invuln > 0 then e.invuln = e.invuln - dt end
        if e.hurtFlash and e.hurtFlash > 0 then e.hurtFlash = e.hurtFlash - dt end
    end

    return system
end
