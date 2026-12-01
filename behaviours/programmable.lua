-- Ohjelmoitava apurobotti. Robotti kirjoittaa sille säännöt päätteellä
-- (states/program.lua): enintään kolme riviä "KUN ehto -> TEE toiminto".
-- Säännöt käydään läpi järjestyksessä, ja ensimmäinen täyttyvä voittaa.
--
--   e.program = { { when = "see_rat", act = "chase" }, { when = "always", act = "follow" } }
--
-- Tarinan teema: ongelmat ratkaistaan sääntöjä muuttamalla, ei taistelemalla.
local steer = require("engine.steer")

local B = {}
B.initial = "run"

B.CONDITIONS = {
    always = function() return true end,
    see_rat = function(e, level) return level:findNearest(e, "rat", 80, true) end,
    see_rubble = function(e, level)
        local map = level.map
        local cx, cy = map:toTile(steer.center(e))
        for ty = cy - 4, cy + 4 do for tx = cx - 4, cx + 4 do
            if map:is(tx, ty, "rubble") then return { tx, ty } end
        end end
    end,
    see_ore = function(e, level)
        local cx, cy = steer.center(e)
        return level:nearby(cx, cy, 90, function(o) return o.prefab == "ore" end)[1]
    end,
    near_player = function(e, level) return level.player and steer.distance(e, level.player) < 40 end,
    far_from_player = function(e, level) return level.player and steer.distance(e, level.player) > 90 end,
    near_wall = function(e, level)
        local map = level.map
        local cx, cy = map:toTile(steer.center(e))
        local fx, fy = steer.facingVector(e.facing)
        return map:isDiggable(cx + fx, cy + fy) and { cx + fx, cy + fy }
    end,
}

B.ACTIONS = {
    idle = function(e) steer.stop(e) end,
    follow = function(e, level)
        local p = level.player
        if p then
            local px, py = steer.center(p)
            if steer.distance(e, p) > 24 then steer.moveTowards(e, px, py) else steer.stop(e) end
        end
    end,
    wander = function(e, level, brain)
        if not brain.dx or brain.time > (brain.turn or 0) then
            local a = level.rng:random() * 6.28
            brain.dx, brain.dy, brain.turn = math.cos(a), math.sin(a), brain.time + 1.5
        end
        steer.moveDir(e, brain.dx, brain.dy)
    end,
    chase = function(e, level, brain, target)
        local t = type(target) == "table" and target.pos and target or level:findNearest(e, "rat", 80, true)
        if t then steer.moveTowards(e, steer.center(t)) end
    end,
    repair = function(e, level, brain, target)
        if type(target) ~= "table" or target.pos then return steer.stop(e) end
        local x, y = level.map:tileCenter(target[1], target[2])
        local _, _, d = steer.dirTo(e, x, y)
        if d > 14 then steer.moveTowards(e, x, y) return end
        steer.stop(e)
        brain.work = (brain.work or 0) + 0.3
        if brain.work > 1.5 then
            brain.work = 0
            level.map:set(target[1], target[2], "wall")
            level:spawn("dust", x, y)
        end
    end,
    dig = function(e, level, brain, target)
        if type(target) ~= "table" or target.pos then
            return B.ACTIONS.wander(e, level, brain)
        end
        brain.work = (brain.work or 0) + 0.3
        if brain.work > 1.2 then
            brain.work = 0
            if level:dig(target[1], target[2]) then level:spawn("dust", level.map:tileCenter(target[1], target[2])) end
        end
    end,
    collect = function(e, level, brain, target)
        local ore = type(target) == "table" and target.pos and target
        if not ore then
            local cx, cy = steer.center(e)
            ore = level:nearby(cx, cy, 90, function(o) return o.prefab == "ore" end)[1]
        end
        if ore then
            if steer.moveTowards(e, ore.pos.x + 4, ore.pos.y + 3, nil, 6) then
                level:remove(ore)
                e.cargo = (e.cargo or 0) + 1
                e.say = { text = "CARGO: " .. e.cargo, t = 1 }
            end
        end
    end,
    deliver = function(e, level)
        local p = level.player
        if not p or (e.cargo or 0) == 0 then return B.ACTIONS.follow(e, level) end
        local px, py = steer.center(p)
        if steer.moveTowards(e, px, py, nil, 16) then
            level.flags.add("item.ore", e.cargo)
            level:message("HELPER DELIVERED " .. e.cargo .. " ORE.", 2)
            e.cargo = 0
        end
    end,
    flee = function(e, level)
        local t = level:findNearest(e, "rat", 80, true) or level.player
        if t then steer.moveAway(e, steer.center(t)) end
    end,
}

B.CONDITION_ORDER = { "always", "see_rat", "see_rubble", "see_ore", "near_player", "far_from_player", "near_wall" }
B.ACTION_ORDER = { "idle", "follow", "wander", "chase", "repair", "dig", "collect", "deliver", "flee" }

B.states = {
    run = {
        update = function(e, dt, level, brain)
            brain.tick = (brain.tick or 0) - dt
            if brain.tick <= 0 then
                brain.tick = 0.3
                brain.act, brain.target = "idle", nil
                for _, rule in ipairs(e.program or {}) do
                    local cond = B.CONDITIONS[rule.when]
                    local result = cond and cond(e, level)
                    if result then
                        brain.act, brain.target = rule.act, result
                        break
                    end
                end
            end
            local a = B.ACTIONS[brain.act]
            if a then a(e, level, brain, brain.target) end
        end,
    },
}

function B.onTouch(e, other, level, brain)
    -- jahdatessa apurobotti häätää rotan (tönäisee pois)
    if brain.act == "chase" and other.tags and other.tags.rat then
        level:hurt(other, 1, e, 100)
    end
end

return B
