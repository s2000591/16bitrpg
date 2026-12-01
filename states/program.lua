-- Ohjelmointipääte: kolme sääntöriviä "KUN ehto -> TEE toiminto".
-- Ylös/alas valitsee rivin, vasen/oikea vaihtaa arvoa, E vaihtaa kenttää
-- (ehto/toiminto), välilyönti lataa ohjelman lähellä oleviin apurobotteihin.
local Gamestate = require("lib.hump.gamestate")
local input = require("engine.input")
local assets = require("engine.assets")
local config = require("config")
local steer = require("engine.steer")
local audio = require("engine.audio")
local programmable = require("behaviours.programmable")

local program = {}

local LABELS = {
    always = "ALWAYS", see_rat = "SEE RAT", see_rubble = "SEE RUBBLE", see_ore = "SEE ORE",
    near_player = "NEAR ME", far_from_player = "FAR FROM ME", near_wall = "FACING SOFT WALL",
    idle = "WAIT", follow = "FOLLOW ME", wander = "WANDER", chase = "CHASE RAT", repair = "REPAIR WALL",
    dig = "DIG", collect = "COLLECT ORE", deliver = "BRING ORE TO ME", flee = "FLEE",
}

function program:enter(from, terminal)
    self.from = from
    self.terminal = terminal
    local level = from.level
    local cx, cy = steer.center(terminal)
    self.bots = level:nearby(cx, cy, 160, function(o) return o.behaviour == "programmable" end)
    local first = self.bots[1]
    self.rows = {}
    for i = 1, 3 do
        local r = first and first.program and first.program[i]
        self.rows[i] = { when = r and r.when or "always", act = r and r.act or "idle", on = r ~= nil }
    end
    self.row, self.field = 1, 1
    self.message = #self.bots .. " HELPER BOT(S) IN RANGE."
end

local function cycle(list, value, d)
    for i, v in ipairs(list) do
        if v == value then return list[(i - 1 + d) % #list + 1] end
    end
    return list[1]
end

function program:update(dt)
    if input:pressed("pause") then return Gamestate.pop() end
    if input:pressed("up") then self.row = (self.row - 2) % 3 + 1 end
    if input:pressed("down") then self.row = self.row % 3 + 1 end
    if input:pressed("interact") then self.field = self.field % 3 + 1 end
    local r = self.rows[self.row]
    local d = input:pressed("right") and 1 or (input:pressed("left") and -1 or 0)
    if d ~= 0 then
        if self.field == 1 then r.on = not r.on
        elseif self.field == 2 then r.when = cycle(programmable.CONDITION_ORDER, r.when, d); r.on = true
        else r.act = cycle(programmable.ACTION_ORDER, r.act, d); r.on = true end
        audio.tone(500 + self.field * 100, 0.03, "square", 0.3)
    end
    if input:pressed("attack") then
        local prog = {}
        for _, row in ipairs(self.rows) do
            if row.on then table.insert(prog, { when = row.when, act = row.act }) end
        end
        for _, b in ipairs(self.bots) do
            b.program = prog
            b.say = { text = "PROGRAM LOADED.", t = 1.5 }
        end
        self.from.level.flags.add("helpers.programmed")
        self.message = "UPLOADED TO " .. #self.bots .. " BOT(S)."
        for i = 1, 3 do audio.tone(600 + i * 150, 0.05, "square", 0.3) end
    end
end

function program:draw()
    self.from:draw()
    local W, H = config.gameWidth, config.gameHeight
    local font = assets.font(8)
    love.graphics.setFont(font)
    local x, y, w, h = 40, 50, W - 80, 150
    love.graphics.setColor(0.06, 0.05, 0.02, 0.95)
    love.graphics.rectangle("fill", x, y, w, h)
    love.graphics.setColor(1, 0.85, 0.3, 1)
    love.graphics.rectangle("line", x + 0.5, y + 0.5, w - 1, h - 1)
    love.graphics.print("HELPER BOT PROGRAM (FIRST MATCHING RULE WINS)", x + 8, y + 6)
    for i, r in ipairs(self.rows) do
        local ry = y + 26 + (i - 1) * 22
        local sel = i == self.row
        local parts = { r.on and "[ON] " or "[--] ", "WHEN " .. LABELS[r.when], "  ->  " .. LABELS[r.act] }
        local px = x + 14
        for f, text in ipairs(parts) do
            local active = sel and f == self.field
            love.graphics.setColor(active and 1 or 0.7, active and 1 or 0.75, active and 0.5 or 0.6, r.on and 1 or 0.5)
            if active then love.graphics.rectangle("line", px - 2.5, ry - 2.5, font:getWidth(text) + 4, 13) end
            love.graphics.print(text, px, ry)
            px = px + font:getWidth(text) + 6
        end
        if sel then love.graphics.print(">", x + 5, ry) end
    end
    love.graphics.setColor(0.8, 0.8, 0.6, 1)
    love.graphics.print(self.message, x + 8, y + h - 34)
    love.graphics.setColor(0.6, 0.6, 0.5, 1)
    love.graphics.print("UP/DOWN: row  E: field  LEFT/RIGHT: change  SPACE: upload  ESC: exit", x + 8, y + h - 18)
    love.graphics.setColor(1, 1, 1, 1)
end

return program
