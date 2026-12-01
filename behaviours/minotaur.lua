-- Minotauri: partioi, huomaa saaliin (rotan tai pelaajan), valmistautuu ja
-- rynnii suoraan eteenpäin. Seinään osuessaan se murtaa sen ja menee tainnoksiin.
--
-- Tällä voi tehdä oikoteitä: houkuttele minotauri ryntäämään seinää kohti.
local steer = require("engine.steer")

local B = {}
B.initial = "patrol"

-- Ääniohjaus (STORY.md: minotaureja ohjattiin äänillä kuin lammaskoiraa).
-- Robotti soittaa koodin summerillaan (M). Koodit löytyvät kaivosasemalta.
B.CODES = {
    stop = { 1, 1, 2 },   -- pysähtyy ja rauhoittuu
    come = { 3, 2, 1 },   -- seuraa ääntä hetken (houkuttelu)
}

local function endsWith(notes, code)
    if #notes < #code then return false end
    for i = 1, #code do
        if notes[#notes - #code + i] ~= code[i] then return false end
    end
    return true
end

function B.init(e, level, brain)
    level.events.on("melody_played", function(notes, x, y)
        if e.removed then return end
        local cx, cy = steer.center(e)
        if (cx - x) ^ 2 + (cy - y) ^ 2 > 170 * 170 then return end
        local behaviours = require("engine.behaviours")
        if endsWith(notes, B.CODES.stop) then
            level.flags.set("minotaur.code_stop_used")
            behaviours.setState(e, "calm", level)
        elseif endsWith(notes, B.CODES.come) then
            level.flags.set("minotaur.code_come_used")
            brain.lureX, brain.lureY = x, y
            behaviours.setState(e, "lured", level)
        end
    end)
end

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

    calm = {
        enter = function(e, level, brain)
            steer.stop(e)
            e.anim = nil
            e.say = { text = "...", t = 2 }
        end,
        update = function(e, dt, level, brain)
            if brain.time > 8 then return "patrol" end
        end,
    },

    lured = {
        enter = function(e, level, brain)
            e.anim = nil
            e.say = { text = "?", t = 1.5 }
            brain.path = level:path(e, brain.lureX, brain.lureY)
        end,
        update = function(e, dt, level, brain)
            -- seuraa äänen lähdettä; perillä odottaa hetken
            if not brain.path or steer.followPath(e, brain.path) then
                steer.stop(e)
                if brain.time > 10 then return "patrol" end
            end
            -- malmisuoni (ore-ruutu) lähellä: minotauri jää kaivamaan
            local map = level.map
            local tx, ty = map:toTile(steer.center(e))
            for dy = -2, 2 do
                for dx = -2, 2 do
                    if map:is(tx + dx, ty + dy, "crystal") then return "mining" end
                end
            end
        end,
    },

    mining = {
        enter = function(e, level, brain)
            steer.stop(e)
            level.flags.set("minotaur.found_ore")
            level.events.emit("minotaur_found_ore", e)
            e.say = { text = "*dig dig dig*", t = 3 }
        end,
        update = function(e, dt, level, brain)
            -- tyytyväinen: kaivaa paikallaan eikä enää ryntäile, ja malmia irtoaa
            if brain.time > 6 then
                brain.time = 0
                e.say = { text = "*dig*", t = 1 }
                local nearbyOre = #level:nearby(e.pos.x, e.pos.y, 40, function(o) return o.prefab == "ore" end)
                if nearbyOre < 4 then
                    local cx, cy = steer.center(e)
                    level:spawn("ore", cx + level.rng:random(-10, 10), cy + 12)
                end
            end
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
