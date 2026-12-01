-- Ruudun päälle piirrettävät tiedot: terveys, viestit ja debug-tiedot.
-- Viestin saa ruudulle tapahtumalla: events.emit("message", "teksti", sekunnit)
local events = require("engine.events")
local assets = require("engine.assets")
local config = require("config")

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

    -- Viestit alareunassa
    for i, m in ipairs(hud.messages) do
        local y = H - 6 - (#hud.messages - i + 1) * 11
        local a = math.min(1, m.t)
        love.graphics.setColor(0, 0, 0, 0.6 * a)
        love.graphics.rectangle("fill", 4, y - 1, font:getWidth(m.text) + 6, 11)
        love.graphics.setColor(0.85, 1, 0.85, a)
        love.graphics.print(m.text, 7, y)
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
