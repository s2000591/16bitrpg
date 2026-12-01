-- Ruudun päälle piirrettävät tiedot: terveys, viestit ja debug-tiedot.
-- Viestin saa ruudulle tapahtumalla: events.emit("message", "teksti", sekunnit)
local events = require("engine.events")
local assets = require("engine.assets")
local config = require("config")
local quests = require("engine.quests")
local flags = require("engine.flags")

local hud = { messages = {} }

function hud.register()
    hud.messages = {}
    events.on("message", function(text, seconds)
        table.insert(hud.messages, { text = text, t = seconds or 4 })
        while #hud.messages > 4 do table.remove(hud.messages, 1) end
    end)
end

function hud.update(dt)
    for i = #hud.messages, 1, -1 do
        local m = hud.messages[i]
        m.t = m.t - dt
        if m.t <= 0 then table.remove(hud.messages, i) end
    end
end

function hud.draw(level, debug)
    local font = assets.font(8)
    love.graphics.setFont(font)
    local W, H = config.gameWidth, config.gameHeight

    -- Terveys
    local p = level.player
    if p and p.health then
        for i = 1, p.health.max do
            if i <= p.health.hp then love.graphics.setColor(0.4, 0.9, 1, 1) else love.graphics.setColor(0.2, 0.25, 0.3, 1) end
            love.graphics.rectangle("fill", 6 + (i - 1) * 8, 6, 6, 6)
        end
    end

    -- Tehtävät vasemmassa yläkulmassa
    local qy = 16
    for _, q in ipairs(quests.active()) do
        love.graphics.setColor(0, 0, 0, 0.5)
        love.graphics.rectangle("fill", 4, qy - 1, math.max(font:getWidth(q.title), font:getWidth("- " .. q.step)) + 6, 21)
        love.graphics.setColor(1, 0.85, 0.4, 1)
        love.graphics.print(q.title, 7, qy)
        love.graphics.setColor(0.85, 0.85, 0.8, 1)
        love.graphics.print("- " .. q.step, 7, qy + 10)
        qy = qy + 24
    end

    -- Esineet oikeassa yläkulmassa
    local items = {}
    for k, v in pairs(flags.values) do
        local name = k:match("^item%.(.+)$")
        if name and v > 0 then table.insert(items, name .. " x" .. v) end
    end
    table.sort(items)
    if #items > 0 and not (debug and debug.showStats) then
        local text = table.concat(items, "  ")
        love.graphics.setColor(0, 0, 0, 0.5)
        love.graphics.rectangle("fill", W - font:getWidth(text) - 10, 3, font:getWidth(text) + 6, 11)
        love.graphics.setColor(0.9, 0.9, 0.7, 1)
        love.graphics.print(text, W - font:getWidth(text) - 7, 4)
    end

    -- Vuorovaikutuskehote
    local f = level.focus
    if f and not f.removed and f.interact then
        local text = "[E] " .. (f.interact.prompt or f.displayName or "Use")
        local tw = font:getWidth(text)
        love.graphics.setColor(0, 0, 0, 0.7)
        love.graphics.rectangle("fill", W / 2 - tw / 2 - 4, H - 70, tw + 8, 12)
        love.graphics.setColor(0.6, 1, 0.8, 1)
        love.graphics.print(text, math.floor(W / 2 - tw / 2), H - 68)
    end

    -- Viestit alareunassa
    for i, m in ipairs(hud.messages) do
        local y = H - 18 - (#hud.messages - i + 1) * 11
        local a = math.min(1, m.t)
        love.graphics.setColor(0, 0, 0, 0.6 * a)
        love.graphics.rectangle("fill", 4, y - 1, font:getWidth(m.text) + 6, 11)
        love.graphics.setColor(0.85, 1, 0.85, a)
        love.graphics.print(m.text, 7, y)
    end

    -- Populaatiokäyrä (G)
    if level.showGraph and level.population then
        local pop = level.population
        local gx, gy, gw, gh = W - 170, 18, 160, 90
        love.graphics.setColor(0, 0, 0, 0.75)
        love.graphics.rectangle("fill", gx, gy, gw, gh + 24)
        local maxN = 1
        for _, ser in pairs(pop.series) do
            for t = math.max(1, pop.t - 119), pop.t do maxN = math.max(maxN, ser[t] or 0) end
        end
        local palette = { { 1, 0.4, 0.4 }, { 0.4, 1, 0.4 }, { 0.5, 0.6, 1 }, { 1, 0.9, 0.3 }, { 1, 0.5, 1 }, { 0.4, 1, 1 } }
        local names = {}
        for name in pairs(pop.series) do table.insert(names, name) end
        table.sort(names)
        local legendX = gx + 4
        for i, name in ipairs(names) do
            local c = palette[(i - 1) % #palette + 1]
            local ser = pop.series[name]
            local pts = {}
            for t = math.max(1, pop.t - 119), pop.t do
                local n = ser[t] or 0
                table.insert(pts, gx + (t - math.max(1, pop.t - 119)) * gw / 120)
                table.insert(pts, gy + gh - n / maxN * (gh - 4))
            end
            love.graphics.setColor(c[1], c[2], c[3], 1)
            if #pts >= 4 then love.graphics.line(pts) end
            if i <= 6 then
                love.graphics.print(name:sub(1, 6), legendX, gy + gh + 2 + math.floor((i - 1) / 3) * 10)
                legendX = (i % 3 == 0) and gx + 4 or legendX + 52
            end
        end
    end

    -- Työkalu, aikakiihdytys ja robotin näkymä
    if p and not p.removed then
        local weapons = require("engine.weapons")
        local w = weapons.current(p)
        local tags = { "TOOL: " .. w.name }
        if level.robotView then table.insert(tags, "ROBOT VIEW") end
        local text = table.concat(tags, "  ")
        love.graphics.setColor(0, 0, 0, 0.5)
        love.graphics.rectangle("fill", 4, H - 16, font:getWidth(text) + 6, 11)
        love.graphics.setColor(0.8, 0.9, 1, 1)
        love.graphics.print(text, 7, H - 15)
    end

    -- Debug
    if debug and debug.showStats then
        local lines = {
            string.format("FPS %d", love.timer.getFPS()),
            string.format("entities %d", #level.ecs.entities),
            string.format("level %s  seed %d", level.name, level.seed),
        }
        if p then
            local tx, ty = level.map:toTile(p.pos.x, p.pos.y)
            table.insert(lines, string.format("player tile %d,%d", tx, ty))
        end
        love.graphics.setColor(1, 1, 0.4, 1)
        for i, line in ipairs(lines) do
            love.graphics.print(line, W - font:getWidth(line) - 6, 4 + (i - 1) * 10)
        end
    end
    love.graphics.setColor(1, 1, 1, 1)
end

return hud
