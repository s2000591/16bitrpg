-- Minotauri: partioi, huomaa saaliin (rotan tai pelaajan), valmistautuu ja
-- rynnii suoraan eteenpäin. Seinään osuessaan se murtaa sen ja menee tainnoksiin.
--
-- Tällä voi tehdä oikoteitä: houkuttele minotauri ryntäämään seinää kohti.
local steer = require("engine.steer")

local B = {}
B.initial = "patrol"

local function lookForPrey(e, level)
    return level:findNearest(e, "rat", e.sightRange, true)
        or level:findNearest(e, "player", e.sightRange, true)
end

B.states = {
    patrol = {
        enter = function(e, level, brain)
            e.anim = nil
            brain.path = nil
            brain.waitUntil = brain.time + level.rng:random() * 1.5
        end,
        update = function(e, dt, level, brain)
            -- katsele ympärilleen muutaman kerran sekunnissa
            brain.lookTimer = (brain.lookTimer or 0) - dt
            if brain.lookTimer <= 0 then
                brain.lookTimer = 0.2
                local prey = lookForPrey(e, level)
                if prey then
                    brain.target = prey
                    return "windup"
                end
            end
            if brain.time < brain.waitUntil then
                steer.stop(e)
                return
            end
            if not brain.path then
                -- uusi satunnainen kohde läheltä
                local map = level.map
                local cx, cy = map:toTile(steer.center(e))
                local r = e.patrolRadius
                for _ = 1, 20 do
                    local tx = cx + level.rng:random(-r, r)
                    local ty = cy + level.rng:random(-r, r)
                    if not map:isSolid(tx, ty) then
                        brain.path = level:path(e, map:tileCenter(tx, ty))
                        if brain.path then break end
                    end
                end
                if not brain.path then brain.waitUntil = brain.time + 1 return end
            end
            if steer.followPath(e, brain.path) then
                brain.path = nil
                brain.waitUntil = brain.time + 0.5 + level.rng:random() * 2
            end
        end,
    },

    windup = {
        enter = function(e, level, brain)
            steer.stop(e)
            e.anim = "windup"
            local tx, ty = steer.center(brain.target)
            brain.cdx, brain.cdy = steer.dirTo(e, tx, ty)
            e.facing = steer.facingOf(brain.cdx, brain.cdy)
            e.hfacing = brain.cdx < 0 and "left" or "right"
            e.lockFacing = true
            level.events.emit("minotaur_windup", e, brain.target)
        end,
        update = function(e, dt, level, brain)
            if brain.time >= e.windupTime then return "charge" end
        end,
        exit = function(e) e.lockFacing = false end,
    },

    charge = {
        enter = function(e, level, brain)
            e.anim = "charge"
            e.contactDamage.active = true
            e.lockFacing = true
        end,
        update = function(e, dt, level, brain)
            steer.moveDir(e, brain.cdx, brain.cdy, e.chargeSpeed)
            if brain.time >= e.chargeTime then return "patrol" end
        end,
        exit = function(e)
            e.contactDamage.active = false
            e.lockFacing = false
        end,
    },

    stunned = {
        enter = function(e, level, brain)
            steer.stop(e)
            e.anim = "stunned"
            level.events.emit("minotaur_stunned", e)
        end,
        update = function(e, dt, level, brain)
            if brain.time >= e.stunTime then return "patrol" end
        end,
    },
}

-- Ryntäys seinään: seinä murtuu (jos voi) ja minotauri menee tainnoksiin
function B.onHitWall(e, tx, ty, normal, level, brain)
    if brain.state ~= "charge" then return end
    if level:dig(tx, ty) then
        level:spawn("dust", level.map:tileCenter(tx, ty))
    end
    return "stunned"
end

-- Osuma herättää: rynnii kohti lyöjää
function B.onHurt(e, amount, source, level, brain)
    local attacker = source and (source.owner or source)
    if attacker and brain.state == "patrol" then
        brain.target = attacker
        return "windup"
    end
end

return B
