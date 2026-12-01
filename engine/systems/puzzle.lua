-- Puzzle-osien perusmekaniikka.
--
--   plate = { channel = "a" }      painelaatta: päällä, kun sen päällä on
--                                  olento tai laatikko (weight ~= false)
--   lever = { channel = "b", on = false }   vipu: E kääntää (ks. interactions)
--   door = { requires = {"a", "b"}, mode = "all"|"any", invert = false }
--                                  ovi: auki, kun ehto täyttyy
--   pushable = true                laatikko: pelaaja työntää (movement)
--
-- Kanavat ovat pelkkiä nimiä, joten saman kanavan voi kytkeä moneen oveen ja
-- monen lähteen samaan oveen (ks. engine/signals.lua).
local tiny = require("lib.tiny")
local signals = require("engine.signals")

return function(level)
    local system = tiny.processingSystem()
    system.filter = tiny.requireAny("plate", "door", "lever")

    function system:process(e, dt)
        if e.removed then return end

        if e.plate then
            local items = level.bump:queryRect(e.pos.x + 2, e.pos.y + 2, e.size.w - 4, e.size.h - 4, function(o)
                return not o.isTile and o ~= e and o.collider and o.weight ~= false and not o.removed
                    and not o.plate and not o.door
            end)
            local pressed = #items > 0
            if pressed ~= e.plate.pressed then
                e.plate.pressed = pressed
                signals.set(e, e.plate.channel, pressed)
                e.anim = pressed and "on" or "off"
                level.events.emit(pressed and "plate_pressed" or "plate_released", e)
            end
        end

        if e.lever then
            e.anim = e.lever.on and "on" or "off"
            signals.set(e, e.lever.channel, e.lever.on)
        end

        if e.door then
            -- Tiledissä kanavat voi antaa pilkuilla erotettuna: "a,b"
            if type(e.door.requires) == "string" then
                local list = {}
                for c in e.door.requires:gmatch("[^,%s]+") do table.insert(list, c) end
                e.door.requires = list
            end
            local open = signals.check(e.door.requires or {}, e.door.mode)
            if e.door.invert then open = not open end
            if open ~= e.door.open then
                e.door.open = open
                e.collider.blocks = not open
                e.anim = open and "open" or "closed"
                e.z = open and 0 or 1
                level.events.emit(open and "door_opened" or "door_closed", e)
            end
        end
    end

    return system
end
