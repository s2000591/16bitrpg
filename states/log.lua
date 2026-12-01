-- Havaintoloki (Tab / L): robotin muistiinpanot olennoista.
-- Olento etenee tilasta toiseen sen mukaan, kuinka kauan sitä on katseltu:
--   UNKNOWN -> CLASSIFIED (nimi) -> PURPOSE IDENTIFIED (lokiteksti)
-- Katseluaika kertyy lippuun observed.<prefab> (ks. Level:update).
local Gamestate = require("lib.hump.gamestate")
local input = require("engine.input")
local assets = require("engine.assets")
local config = require("config")
local flags = require("engine.flags")
local entities = require("engine.entities")

local log = {}

function log:enter(from)
    self.from = from
    self.entries = {}
    for k in pairs(flags.values) do
        local prefab = k:match("^seen%.(.+)$")
        if prefab then
            local ok, p = pcall(entities.get, prefab)
            if ok then
                local t = flags.get("observed." .. prefab, 0)
                table.insert(self.entries, {
                    prefab = prefab, time = t,
                    name = t >= 4 and (p.displayName or prefab) or "UNKNOWN SUBJECT",
                    text = t >= 15 and (p.logText or "") or (t >= 4 and "Observation in progress..." or "Insufficient data."),
                    label = p.robotLabel,
                })
            end
        end
    end
    table.sort(self.entries, function(a, b) return a.time > b.time end)
    self.scroll = 0
end

function log:update(dt)
    if input:pressed("pause") or input:pressed("log") then return Gamestate.pop() end
    if input:pressed("down") then self.scroll = math.min(math.max(0, #self.entries - 6), self.scroll + 1) end
    if input:pressed("up") then self.scroll = math.max(0, self.scroll - 1) end
end

function log:draw()
    self.from:draw()
    local W, H = config.gameWidth, config.gameHeight
    local font = assets.font(8)
    love.graphics.setFont(font)
    love.graphics.setColor(0.02, 0.07, 0.04, 0.95)
    love.graphics.rectangle("fill", 20, 14, W - 40, H - 28)
    love.graphics.setColor(0.3, 1, 0.5, 1)
    love.graphics.rectangle("line", 20.5, 14.5, W - 41, H - 29)
    love.graphics.print("OBSERVATION LOG  (" .. #self.entries .. " SUBJECTS)", 30, 20)
    for i = 1, 6 do
        local e = self.entries[i + self.scroll]
        if not e then break end
        local y = 36 + (i - 1) * 36
        local stage = e.time >= 15 and 3 or (e.time >= 4 and 2 or 1)
        love.graphics.setColor(stage == 3 and 0.5 or 0.9, 1, stage == 1 and 0.5 or 0.7, 1)
        love.graphics.print(string.format("%-24s %s", e.name, string.rep("#", stage) .. string.rep(".", 3 - stage)), 30, y)
        if e.label and stage >= 2 then
            love.graphics.setColor(1, 0.8, 0.4, 0.9)
            local text = "REGISTRY: " .. e.label
            local maxW = W - 40 - 200
            while font:getWidth(text) > maxW and #text > 4 do text = text:sub(1, -2) end
            love.graphics.print(text, 200, y)
        end
        love.graphics.setColor(0.75, 0.9, 0.8, 1)
        love.graphics.printf(e.text, 36, y + 11, W - 80)
    end
    love.graphics.setColor(0.5, 0.7, 0.6, 1)
    love.graphics.print("UP/DOWN: scroll   TAB: close   (watch subjects longer to learn more)", 30, H - 26)
    love.graphics.setColor(1, 1, 1, 1)
end

return log
