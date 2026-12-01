-- Ajaa olentojen käytökset (behaviours/<nimi>.lua) joka frame.
local tiny = require("lib.tiny")
local behaviours = require("engine.behaviours")

return function(level)
    local system = tiny.processingSystem()
    system.filter = tiny.requireAll("behaviour")

    function system:process(e, dt)
        if e.dead or e.removed then return end
        if (e.stunned or 0) > 0 then
            -- äänipulssi tai muu tainnutus: olento seisoo paikallaan
            e.stunned = e.stunned - dt
            if e.vel then e.vel.x, e.vel.y = 0, 0 end
            return
        end
        behaviours.update(e, dt, level)
    end

    return system
end
