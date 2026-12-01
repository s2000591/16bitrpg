-- Pelaajan ohjaus: syöte -> nopeus, suunta ja hyökkäys.
-- Pelaajalla on komponentti player = true.
local tiny = require("lib.tiny")
local input = require("engine.input")
local steer = require("engine.steer")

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

        if input:pressed("attack") and e.attack and e.attackCooldown <= 0 then
            e.attackCooldown = e.attack.cooldown or 0.3
            local fx, fy = steer.facingVector(e.facing)
            local cx, cy = steer.center(e)
            local reach = e.attack.reach or 12
            level:spawn(e.attack.hitbox or "slash", cx + fx * reach, cy + fy * reach, {
                owner = e,
                damage = { faction = e.faction },
                facing = e.facing,
            })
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
