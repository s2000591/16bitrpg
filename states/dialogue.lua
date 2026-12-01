-- Dialogitila: tekstilaatikko pelin päällä, valinnat ylös/alas ja E/välilyönti.
--
-- Dialogi on tiedosto data/dialogue/<id>.lua:
--   return {
--       start = "hello",                -- tai function(ctx) return "..." end
--       nodes = {
--           hello = {
--               speaker = "Old Aino",
--               text = "Did you see it? The bull head!",    -- tai function(ctx)
--               effect = function(ctx) end,                  -- ajetaan kun solmu avautuu
--               options = {
--                   { text = "QUERY: LOCATION?", next = "where" },
--                   { text = "ACKNOWLEDGED.", effect = function(ctx) ctx.quests.start("bull_head") end },
--                   { text = "...", cond = function(ctx) return ctx.flags.get("x") end },
--               },
--               next = "more",                               -- ilman valintoja: jatka tähän
--           },
--       },
--   }
-- ctx = { flags, quests, level, npc, player, signals }
-- Robotti puhuu valinnoissa työmaafraaseilla, koska se ei osaa muuta (vielä).
local Gamestate = require("lib.hump.gamestate")
local input = require("engine.input")
local assets = require("engine.assets")
local config = require("config")
local flags = require("engine.flags")
local quests = require("engine.quests")
local signals = require("engine.signals")
local audio = require("engine.audio")
local language = require("engine.language")

local dialogue = {}

function dialogue:enter(from, id, npc)
    self.from = from
    self.npc = npc
    if type(id) == "table" then
        self.data = { start = "only", nodes = { only = { speaker = id.speaker, text = id.text } } }
    else
        local chunk = assert(love.filesystem.load("data/dialogue/" .. id .. ".lua"))
        self.data = chunk()
    end
    local level = from.level
    self.ctx = { flags = flags, quests = quests, signals = signals, level = level, npc = npc, player = level and level.player }
    local start = self.data.start
    if type(start) == "function" then start = start(self.ctx) end
    self:open(start or "start")
end

function dialogue:open(name)
    local node = self.data.nodes[name]
    if not node then return Gamestate.pop() end
    self.node = node
    if node.effect then node.effect(self.ctx) end
    local text = node.text
    if type(text) == "function" then text = text(self.ctx) end
    -- kielen muutos: {sanat} näkyvät sotkuna, kunnes robotti oppii ne
    self.text = language.render(text or "", true)
    self.shown = 0
    self.choice = 1
    self.options = {}
    for _, o in ipairs(node.options or {}) do
        if not o.cond or o.cond(self.ctx) then table.insert(self.options, o) end
    end
    if self.npc then self.npc.talking = true end
end

function dialogue:leave()
    if self.npc then self.npc.talking = false end
end

function dialogue:update(dt)
    local before = math.floor(self.shown)
    self.shown = math.min(#self.text, self.shown + dt * 60)
    if math.floor(self.shown) > before and math.floor(self.shown) % 3 == 0 then
        audio.tone(220 + (math.floor(self.shown) % 5) * 30, 0.02, "square", 0.08)
    end
    local confirm = input:pressed("attack") or input:pressed("interact")
    if input:pressed("pause") then return Gamestate.pop() end
    if self.shown < #self.text then
        if confirm then self.shown = #self.text end
        return
    end
    if #self.options > 0 then
        if input:pressed("up") then self.choice = (self.choice - 2) % #self.options + 1 end
        if input:pressed("down") then self.choice = self.choice % #self.options + 1 end
        if confirm then
            local o = self.options[self.choice]
            if o.effect then o.effect(self.ctx) end
            if o.next then self:open(o.next) else Gamestate.pop() end
        end
    elseif confirm then
        if self.node.next then self:open(self.node.next) else Gamestate.pop() end
    end
end

function dialogue:draw()
    self.from:draw()
    local W, H = config.gameWidth, config.gameHeight
    local font = assets.font(8)
    love.graphics.setFont(font)
    local boxH = 70 + #self.options * 10
    local x, y, w = 12, H - boxH - 8, W - 24
    love.graphics.setColor(0.04, 0.05, 0.08, 0.92)
    love.graphics.rectangle("fill", x, y, w, boxH)
    love.graphics.setColor(0.5, 0.9, 0.7, 1)
    love.graphics.rectangle("line", x + 0.5, y + 0.5, w - 1, boxH - 1)
    local speaker = self.node.speaker or (self.npc and self.npc.displayName) or ""
    if speaker ~= "" then
        love.graphics.setColor(1, 0.85, 0.4, 1)
        love.graphics.print(speaker, x + 8, y + 6)
    end
    love.graphics.setColor(0.92, 0.95, 0.92, 1)
    love.graphics.printf(self.text:sub(1, math.floor(self.shown)), x + 8, y + 20, w - 16)
    if self.shown >= #self.text then
        for i, o in ipairs(self.options) do
            local sel = i == self.choice
            love.graphics.setColor(sel and 0.5 or 0.45, sel and 1 or 0.7, sel and 0.8 or 0.6, 1)
            love.graphics.print((sel and "> " or "  ") .. language.render(o.text, false), x + 12, y + boxH - (#self.options - i + 1) * 10 - 6)
        end
        if #self.options == 0 then
            love.graphics.setColor(0.6, 0.8, 0.7, 0.5 + 0.5 * math.sin(love.timer.getTime() * 6))
            love.graphics.print("[E]", x + w - 24, y + boxH - 14)
        end
    end
    love.graphics.setColor(1, 1, 1, 1)
end

return dialogue
