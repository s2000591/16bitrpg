-- Robotin aseet ja työkalut. Pääpaino ei ole taistelussa, joten aseet ovat
-- enemmän työkaluja: pora kaivaa, naulapyssy ampuu, äänipulssi tainnuttaa.
--
-- Omistetut aseet ovat lippuja (weapon.drill = true). Lyönti on aina
-- käytössä. Q vaihtaa asetta. Uuden aseen saa lisäämällä taulun
-- weapons.defs-listaan.
local steer = require("engine.steer")
local flags = require("engine.flags")
local audio = require("engine.audio")

local weapons = {}

weapons.defs = {
    {
        id = "slash", name = "Manipulator arm", cooldown = 0.35,
        fire = function(e, level)
            local fx, fy = steer.facingVector(e.facing)
            local cx, cy = steer.center(e)
            level:spawn("slash", cx + fx * 11, cy + fy * 11, { owner = e, damage = { faction = e.faction }, facing = e.facing })
        end,
    },
    {
        id = "drill", name = "Mining drill", cooldown = 0.2,
        fire = function(e, level)
            -- kaivaa edessä olevan kaivettavan ruudun ja vahingoittaa vähän
            local fx, fy = steer.facingVector(e.facing)
            local cx, cy = steer.center(e)
            local tx, ty = level.map:toTile(cx + fx * 12, cy + fy * 12)
            if level:dig(tx, ty) then
                level:spawn("dust", level.map:tileCenter(tx, ty))
                audio.tone(90, 0.12, "noise", 0.4)
            end
            level:spawn("slash", cx + fx * 10, cy + fy * 10, { owner = e, damage = { faction = e.faction, amount = 2, knockback = 40 },
                size = { w = 8, h = 8 }, shape = { color = { 1, 0.8, 0.3, 0.6 } } })
        end,
    },
    {
        id = "nailgun", name = "Nail gun", cooldown = 0.28,
        fire = function(e, level)
            local fx, fy = steer.facingVector(e.facing)
            local cx, cy = steer.center(e)
            local n = level:spawn("nail", cx + fx * 8, cy + fy * 8, { owner = e, faction = e.faction })
            n.vel.x, n.vel.y = fx * n.speed, fy * n.speed
            audio.tone(1400, 0.03, "noise", 0.3)
        end,
    },
    {
        id = "sonic", name = "Sonic pulse", cooldown = 1.4,
        fire = function(e, level)
            -- tönäisee ja tainnuttaa kaikki lähellä (biokoneet ovat ääniohjattuja)
            local cx, cy = steer.center(e)
            for _, o in ipairs(level:nearby(cx, cy, 56, function(o) return o ~= e and o.behaviour end)) do
                local dx, dy = steer.dirTo(o, cx, cy)
                o.knock = { x = -dx * 220, y = -dy * 220, t = 0.2 }
                o.stunned = 1.5
            end
            level:spawn("pulse", cx, cy)
            audio.tone(220, 0.3, "sine", 0.6)
            level.events.emit("sonic_pulse", cx, cy)
        end,
    },
}

local byId = {}
for _, w in ipairs(weapons.defs) do byId[w.id] = w end
weapons.byId = byId

-- Robotin käytössä olevat aseet
function weapons.owned()
    local list = {}
    for _, w in ipairs(weapons.defs) do
        if w.id == "slash" or flags.get("weapon." .. w.id) then table.insert(list, w) end
    end
    return list
end

function weapons.current(e)
    local list = weapons.owned()
    local i = ((e.weaponIndex or 1) - 1) % #list + 1
    return list[i], i, #list
end

function weapons.cycle(e)
    local _, i, n = weapons.current(e)
    e.weaponIndex = i % n + 1
    local w = weapons.current(e)
    return w
end

function weapons.fire(e, level)
    local w = weapons.current(e)
    if (e.attackCooldown or 0) > 0 then return end
    e.attackCooldown = w.cooldown
    w.fire(e, level)
end

return weapons
