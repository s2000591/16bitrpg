-- Tauko: pelitila jää alle pysähtyneenä ja himmennettynä.
local Gamestate = require("lib.hump.gamestate")
local input = require("engine.input")
local assets = require("engine.assets")
local config = require("config")

local pause = {}

function pause:enter(from)
    self.from = from
end

function pause:update(dt)
    if input:pressed("pause") then Gamestate.pop() end
end

function pause:draw()
    self.from:draw()
    love.graphics.setColor(0, 0, 0, 0.6)
    love.graphics.rectangle("fill", 0, 0, config.gameWidth, config.gameHeight)
    love.graphics.setColor(1, 1, 1, 1)
    local font = assets.font(16)
    love.graphics.setFont(font)
    local text = "PAUSED"
    love.graphics.print(text, math.floor((config.gameWidth - font:getWidth(text)) / 2),
        math.floor(config.gameHeight / 2 - 8))
end

return pause
