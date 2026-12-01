-- Etsii pelaajan lähimmän vuorovaikutettavan olennon (level.focus), jonka
-- HUD näyttää kehotteena, ja kerää poimittavat esineet.
local tiny = require("lib.tiny")
local steer = require("engine.steer")
local interactions = require("engine.interactions")

local RANGE = 22

return function(level)
    local system = tiny.processingSystem()
    system.filter = tiny.requireAll("player")

    function system:process(p, dt)
        if p.dead then level.focus = nil return end
        local cx, cy = steer.center(p)
        local best, bd
        local fx, fy = steer.facingVector(p.facing)
        for _, e in ipairs(level:nearby(cx, cy, RANGE + 8)) do
            if e ~= p and not e.removed then
                if e.pickup then
                    local ex, ey = steer.center(e)
                    if math.abs(ex - cx) < (p.size.w + e.size.w) / 2 + 2 and math.abs(ey - cy) < (p.size.h + e.size.h) / 2 + 2 then
                        interactions.pickup(e, p, level)
                    end
                elseif e.interact and (e.interact.enabled ~= false) then
                    local ex, ey = steer.center(e)
                    local dx, dy = ex - cx, ey - cy
                    -- etusijalla se, mitä kohti robotti katsoo
                    local d = math.sqrt(dx * dx + dy * dy) - (dx * fx + dy * fy) * 0.3
                    if e._dist <= RANGE + math.max(e.size.w, e.size.h) / 2 and (not bd or d < bd) then
                        best, bd = e, d
                    end
                end
            end
        end
        level.focus = best
    end

    -- interact-painallus tulee pelaajan ohjauksesta tapahtumana
    level.events.on("player_interact", function(p)
        if level.focus and not level.focus.removed then
            interactions.run(level.focus, p, level)
        end
    end)

    return system
end
