-- Melodiatila: robotti soittaa varoitussummerillaan säveliä 1-5.
--
-- Biokoneet ovat osittain ääniohjattuja (STORY.md). Robottia ei tehty tähän,
-- mutta se osaa tuottaa ääniä. Soitettu melodia lähetetään tapahtumana
-- "melody_played" (sävelet, x, y), ja lähellä olevat olennot voivat reagoida
-- (esim. minotaurin ohjauskoodit). Konsolin kanssa soitettuna oikea koodi
-- kytkee konsolin kanavan päälle.
--
-- Näppäimet: 1-5 tai nuolet + E, välilyönti lähettää, Esc peruu.
-- Robotti osaa aluksi vain sävelet 1-3; flags "robot.notes" kasvattaa aluetta.
local Gamestate = require("lib.hump.gamestate")
local input = require("engine.input")
local assets = require("engine.assets")
local config = require("config")
local audio = require("engine.audio")
local flags = require("engine.flags")
local signals = require("engine.signals")
local events = require("engine.events")
local steer = require("engine.steer")

local melody = {}
local MAX = 6

function melody:enter(from, console)
    self.from = from
    self.console = console
    self.notes = {}
    self.cursor = 1
    self.result = nil
    self.resultTime = 0
end

local function range() return flags.get("robot.notes", 3) end

function melody:addNote(n)
    if n > range() then
        audio.tone(110, 0.15, "square", 0.4) -- ei osaa vielä
        self.result = "NOTE OUT OF RANGE. UPGRADE REQUIRED."
        self.resultTime = 1.5
        return
    end
    if #self.notes >= MAX then table.remove(self.notes, 1) end
    table.insert(self.notes, n)
    audio.note(n)
end

local function same(a, b)
    if #a ~= #b then return false end
    for i = 1, #a do if a[i] ~= b[i] then return false end end
    return true
end

function melody:submit()
    local level = self.from.level
    local p = level.player
    local x, y = steer.center(p)
    events.emit("melody_played", self.notes, x, y)
    local c = self.console
    if c and c.interact and c.interact.code then
        -- konsoli hyväksyy, jos koodi on soitetun melodian lopussa
        local code = c.interact.code
        if type(code) == "string" then
            local t = {}
            for d in code:gmatch("%d") do table.insert(t, tonumber(d)) end
            code = t
        end
        local tail = {}
        for i = math.max(1, #self.notes - #code + 1), #self.notes do table.insert(tail, self.notes[i]) end
        if same(tail, code) then
            signals.set(c, c.interact.channel, true)
            c.anim = "on"
            if c.interact.flag then flags.set(c.interact.flag) end
            self.result = "CONTROL CODE ACCEPTED."
            for i = 1, 3 do audio.tone(880 + i * 110, 0.08, "square", 0.4) end
        else
            self.result = "CODE REJECTED."
            audio.tone(140, 0.25, "square", 0.4)
        end
        self.resultTime = 1.2
        self.closeAfter = true
    else
        Gamestate.pop()
    end
end

function melody:update(dt)
    if self.resultTime > 0 then
        self.resultTime = self.resultTime - dt
        if self.resultTime <= 0 then
            self.result = nil
            if self.closeAfter then return Gamestate.pop() end
        end
        return
    end
    if input:pressed("pause") then return Gamestate.pop() end
    if input:pressed("left") then self.cursor = (self.cursor - 2) % 5 + 1 end
    if input:pressed("right") then self.cursor = self.cursor % 5 + 1 end
    if input:pressed("interact") then self:addNote(self.cursor) end
    if input:pressed("attack") then self:submit() end
end

function melody:keypressed(key)
    local n = tonumber(key)
    if n and n >= 1 and n <= 5 then self:addNote(n) end
end

function melody:draw()
    self.from:draw()
    local W, H = config.gameWidth, config.gameHeight
    local font = assets.font(8)
    love.graphics.setFont(font)
    local x, y, w, h = W / 2 - 110, H - 96, 220, 84
    love.graphics.setColor(0.04, 0.05, 0.08, 0.92)
    love.graphics.rectangle("fill", x, y, w, h)
    love.graphics.setColor(1, 0.8, 0.3, 1)
    love.graphics.rectangle("line", x + 0.5, y + 0.5, w - 1, h - 1)
    love.graphics.print(self.console and "CONTROL CONSOLE" or "WARNING BUZZER", x + 8, y + 5)
    local colors = { { 0.9, 0.3, 0.3 }, { 0.9, 0.6, 0.3 }, { 0.9, 0.9, 0.3 }, { 0.3, 0.9, 0.4 }, { 0.3, 0.6, 0.95 } }
    for i = 1, 5 do
        local bx = x + 14 + (i - 1) * 40
        local c = colors[i]
        local usable = i <= range()
        love.graphics.setColor(c[1], c[2], c[3], usable and 1 or 0.25)
        love.graphics.rectangle(i == self.cursor and "fill" or "line", bx, y + 20, 30, 16)
        love.graphics.setColor(1, 1, 1, usable and 1 or 0.4)
        love.graphics.print(tostring(i), bx + 13, y + 24)
    end
    local seq = {}
    for _, n in ipairs(self.notes) do table.insert(seq, tostring(n)) end
    love.graphics.setColor(0.9, 1, 0.9, 1)
    love.graphics.print("PLAYED: " .. table.concat(seq, " "), x + 8, y + 44)
    if self.console and self.console.interact.hint and flags.get(self.console.interact.hint.flag or "") then
        love.graphics.setColor(0.6, 0.9, 1, 1)
        love.graphics.print("CODE ON FILE: " .. self.console.interact.hint.text, x + 8, y + 54)
    end
    love.graphics.setColor(0.6, 0.7, 0.6, 1)
    love.graphics.print(self.result or "1-5 / arrows+E: note   SPACE: send   ESC: cancel", x + 8, y + 68)
    love.graphics.setColor(1, 1, 1, 1)
end

return melody
