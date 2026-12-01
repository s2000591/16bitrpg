-- Pelin omat säännöt, jotka reagoivat moottorin tapahtumiin.
-- Tähän kuuluvat esim. havaintoloki, questit ja tarinan liput.
local events = require("engine.events")
local flags = require("engine.flags")
local steer = require("engine.steer")

local rules = {}

function rules.register(level)
    -- Havaintoloki: uusi olentotyyppi nähty ensimmäistä kertaa
    events.on("creature_first_seen", function(e)
        level:message(e.logText or ("LOG: New subject: " .. (e.displayName or e.prefab) .. "."))
    end)

    events.on("minotaur_stunned", function(e)
        if level:isVisible(steer.center(e)) and not flags.get("minotaur.stun_seen") then
            flags.set("minotaur.stun_seen")
            level:message("LOG: Subject collided with wall. Result: not repeatable.")
        end
    end)

    events.on("entity_died", function(e, killer)
        flags.add("killed." .. (e.prefab or "unknown"))
    end)

    events.on("player_died", function()
        level:message("UNIT DAMAGED. RESTARTING.", 2)
    end)
end

return rules
