-- Kana: parveilee muiden kanojen kanssa (koheesio + erottelu), nokkii välillä.
-- Kapina (lippu "chickens.revolt"): kanat seuraavat robottia ja nokkivat.
-- Kansallislaulu (melodia 1 3 5 3 1) rauhoittaa ne: rytmi palaa.
local steer = require("engine.steer")

local B = {}
B.initial = "flock"

local ANTHEM = { 1, 3, 5, 3, 1 }

function B.init(e, level, brain)
    level.events.on("melody_played", function(notes, x, y)
        if e.removed then return end
        local tail = {}
        for i = math.max(1, #notes - 4), #notes do table.insert(tail, notes[i]) end
        if table.concat(tail, ",") == table.concat(ANTHEM, ",") then
            local cx, cy = steer.center(e)
            if (cx - x) ^ 2 + (cy - y) ^ 2 < 160 * 160 then
                brain.calmed = true
                e.say = { text = "...bawk.", t = 2 }
            end
        end
    end)
end

local function revolt(level, brain)
    return level.flags.get("chickens.revolt") and not brain.calmed and not level.flags.get("chickens.calm")
end

B.states = {
    flock = {
        update = function(e, dt, level, brain)
            if revolt(level, brain) then return "revolt" end
            brain.t = (brain.t or 0) - dt
            if brain.t <= 0 then
                brain.t = 0.4 + level.rng:random() * 0.6
                local cx, cy = steer.center(e)
                local sx, sy, n = 0, 0, 0
                local ax, ay = 0, 0
                for _, o in ipairs(level:nearby(cx, cy, 50, function(o) return o ~= e and o.tags.chicken end)) do
                    local ox, oy = steer.center(o)
                    sx, sy, n = sx + ox, sy + oy, n + 1
                    if o._dist < 12 then ax, ay = ax + (cx - ox), ay + (cy - oy) end
                end
                local dx, dy = (level.rng:random() - 0.5) * 2, (level.rng:random() - 0.5) * 2
                if n > 0 then
                    dx = dx + (sx / n - cx) * 0.05 + ax * 0.1
                    dy = dy + (sy / n - cy) * 0.05 + ay * 0.1
                end
                if level.rng:random() < 0.3 then dx, dy = 0, 0 end -- nokkii
                brain.dx, brain.dy = dx, dy
                if level.rng:random() < 0.01 then e.say = { text = "BAWK", t = 1 } end
            end
            if brain.dx == 0 and brain.dy == 0 then steer.stop(e) else steer.moveDir(e, brain.dx, brain.dy) end
        end,
    },
    revolt = {
        enter = function(e) e.contactDamage.active = true end,
        update = function(e, dt, level, brain)
            if not revolt(level, brain) then return "flock" end
            local p = level.player
            if p and not p.removed then
                local px, py = steer.center(p)
                local jitter = (level.rng:random() - 0.5) * 40
                steer.moveTowards(e, px + jitter, py - jitter, e.speed * 1.4)
            end
            if level.rng:random() < 0.0015 then
                local lines = { "THE COOP IS OURS!", "NO MORE EGGS!", "BAWK BAWK REVOLUTION!", "WHERE IS THE MORNING SONG?" }
                e.say = { text = lines[level.rng:random(#lines)], t = 1.5 }
            end
        end,
        exit = function(e) e.contactDamage.active = false end,
    },
}

return B
