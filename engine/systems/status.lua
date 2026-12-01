-- Ajastimet, jotka kuuluvat kaikille olennoille: haavoittumattomuus
-- osuman jälkeen ja osumavälähdys.
local tiny = require("lib.tiny")

return function(level)
    local system = tiny.processingSystem()
    system.filter = tiny.requireAny("health", "hurtFlash", "say", "litTime")

    function system:process(e, dt)
        if e.invuln and e.invuln > 0 then e.invuln = e.invuln - dt end
        if e.hurtFlash and e.hurtFlash > 0 then e.hurtFlash = e.hurtFlash - dt end
        if e.litTime then
            e.litTime = e.litTime - dt
            if e.litTime <= 0 then e.litTime = nil; e.anim = nil end
        end
        if e.say then
            e.say.t = e.say.t - dt
            if e.say.t <= 0 then e.say = nil end
        end
    end

    return system
end
