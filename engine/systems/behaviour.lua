-- Ajaa olentojen käytökset (behaviours/<nimi>.lua) joka frame.
local tiny = require("lib.tiny")
local behaviours = require("engine.behaviours")

return function(level)
    local system = tiny.processingSystem()
    system.filter = tiny.requireAll("behaviour")

    function system:process(e, dt)
        if e.dead or e.removed then return end
        behaviours.update(e, dt, level)
    end

    return system
end
