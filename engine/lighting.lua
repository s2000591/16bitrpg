-- Valaistus pimeisiin kenttiin (kentän määrittelyssä darkness = 0..1).
--
-- Valot piirretään omalle kankaalleen (canvas): ensin täysi pimeys, sitten
-- valot lisäävällä sekoituksella pehmeinä ympyröinä. Lopuksi kangas
-- piirretään näkymän päälle kertovalla sekoituksella, jolloin valaistut kohdat
-- näkyvät ja muut tummuvat.
--
-- Valonlähde on olento, jolla on light = { radius = 48, color = {r, g, b},
-- flicker = 0.1 }. Pelaajan lamppu on robotin prefabissa.
local config = require("config")
local steer = require("engine.steer")

local lighting = {}
local glow

local function glowImage()
    if glow then return glow end
    local size = 128
    local data = love.image.newImageData(size, size)
    for y = 0, size - 1 do
        for x = 0, size - 1 do
            local d = math.sqrt((x - size / 2 + 0.5) ^ 2 + (y - size / 2 + 0.5) ^ 2) / (size / 2)
            local v = math.max(0, 1 - d)
            v = v * v * (3 - 2 * v) -- pehmeä reuna
            data:setPixel(x, y, v, v, v, 1)
        end
    end
    glow = love.graphics.newImage(data)
    return glow
end

-- Piirretään kameran sisällä (maailman koordinaatit), x, y = näkymän kulma
function lighting.draw(level, x, y, w, h)
    local darkness = level.def.darkness
    if not darkness or darkness <= 0 then return end
    lighting.canvas = lighting.canvas or love.graphics.newCanvas(config.gameWidth, config.gameHeight)
    local img = glowImage()
    local prevCanvas = love.graphics.getCanvas()

    love.graphics.push("all")
    love.graphics.setCanvas(lighting.canvas)
    love.graphics.origin()
    local amb = 1 - darkness
    love.graphics.clear(amb, amb, amb * 1.05, 1)
    love.graphics.setBlendMode("add")
    local t = love.timer.getTime()
    for _, e in ipairs(level.ecs.entities) do
        local l = e.light
        if l and not e.removed then
            local cx, cy = steer.center(e)
            local r = l.radius or 48
            if l.flicker then r = r * (1 + math.sin(t * 13 + cx) * l.flicker) end
            if cx + r > x and cx - r < x + w and cy + r > y and cy - r < y + h then
                local c = l.color or { 1, 1, 1 }
                love.graphics.setColor(c[1], c[2], c[3], 1)
                love.graphics.draw(img, cx - x - r, cy - y - r, 0, r * 2 / img:getWidth(), r * 2 / img:getHeight())
            end
        end
    end
    love.graphics.pop()
    love.graphics.setCanvas(prevCanvas)

    love.graphics.push("all")
    love.graphics.setBlendMode("multiply", "premultiplied")
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(lighting.canvas, x, y)
    love.graphics.pop()
end

return lighting
