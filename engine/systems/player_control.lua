-- Pelaajan ohjaus: syöte -> nopeus, suunta ja hyökkäys.
-- Pelaajalla on komponentti player = true.
local tiny = require("lib.tiny")
local input = require("engine.input")
local steer = require("engine.steer")
local weapons = require("engine.weapons")

return function(level)
    local system = tiny.processingSystem()
    system.filter = tiny.requireAll("player", "vel", "pos")

    function system:process(e, dt)
        if e.dead then return end
        e.attackCooldown = math.max(0, (e.attackCooldown or 0) - dt)

        local mx, my = input:get("move")
        local len = math.sqrt(mx * mx + my * my)
        if len > 1 then mx, my = mx / len, my / len end
        e.vel.x, e.vel.y = mx * e.speed, my * e.speed

        if input:pressed("attack") and e.attack then
            weapons.fire(e, level)
        end
        if input:pressed("weapon") then
            local w = weapons.cycle(e)
            level:message("TOOL: " .. w.name, 1.5)
        end
        if input:pressed("robotview") then
            level.robotView = not level.robotView
        end
        if input:pressed("log") then
            level.events.emit("push_state", "states.log", nil)
        end

        if input:pressed("interact") then
            level.events.emit("player_interact", e)
        end
        if input:pressed("buzzer") then
            level.events.emit("push_state", "states.melody", nil)
        end
    end

    return system
end
