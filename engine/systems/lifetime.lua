-- Olennot, joilla on rajattu elinaika (efektit, iskualueet):
-- lifetime = sekunteja. Elinajan loputtua olento poistetaan.
local tiny = require("lib.tiny")

return function(level)
    local system = tiny.processingSystem()
    system.filter = tiny.requireAll("lifetime")

    function system:process(e, dt)
        e.age = (e.age or 0) + dt
        if e.age >= e.lifetime then level:remove(e) end
    end

    return system
end
