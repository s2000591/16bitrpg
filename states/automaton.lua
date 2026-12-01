-- Soluautomaattipääte: pieni puzzle-minipeli.
--
-- Pelaaja asettaa alkusolut (enintään maxCells), ja automaattia ajetaan
-- annettu määrä sukupolvia annetulla säännöllä. Tavoite täyttyy, kun kaikki
-- kohdesolut ovat elossa viimeisen sukupolven jälkeen (ja kiellettyihin ei
-- ole kasvanut mitään). Onnistuminen kytkee päätteen kanavan päälle.
--
-- Puzzle on tiedosto data/puzzles/<id>.lua:
--   return { title, rule = "B3/S23", size = 9, steps = 4, maxCells = 5,
--            targets = { {x, y}, ... }, forbidden = { {x, y} }, hint = "..." }
-- Tarinan teema: "löydä sääntöjoukko, joka ratkaisee ongelman".
local Gamestate = require("lib.hump.gamestate")
local input = require("engine.input")
local assets = require("engine.assets")
local config = require("config")
local Grid = require("engine.grid")
local signals = require("engine.signals")
local flags = require("engine.flags")
local audio = require("engine.audio")

local automaton = {}

function automaton:enter(from, id, terminal)
    self.from = from
    self.terminal = terminal
    self.puzzle = assert(love.filesystem.load("data/puzzles/" .. id .. ".lua"))()
    self.id = id
    local n = self.puzzle.size
    self.seed = Grid.new(n, n, false)
    self.grid = self.seed:copy()
    self.cx, self.cy = math.floor(n / 2), math.floor(n / 2)
    self.running = false
    self.gen = 0
    self.timer = 0
    self.message = self.puzzle.hint or ""
end

local function isIn(list, x, y)
    for _, c in ipairs(list or {}) do if c[1] == x and c[2] == y then return true end end
    return false
end

function automaton:check()
    for _, c in ipairs(self.puzzle.targets) do
        if not self.grid:get(c[1], c[2]) then return false end
    end
    for _, c in ipairs(self.puzzle.forbidden or {}) do
        if self.grid:get(c[1], c[2]) then return false end
    end
    return true
end

function automaton:update(dt)
    local p = self.puzzle
    if self.running then
        self.timer = self.timer + dt
        if self.timer > 0.35 then
            self.timer = 0
            if self.gen < p.steps then
                self.grid = self.grid:automatonStep(p.rule, false)
                self.gen = self.gen + 1
                audio.tone(300 + self.gen * 60, 0.05, "square", 0.3)
            else
                self.running = false
                if self:check() then
                    self.message = "PATTERN MATCH. CHANNEL OPEN."
                    for i = 1, 3 do audio.tone(660 + i * 120, 0.08, "square", 0.4) end
                    if self.terminal then
                        signals.set(self.terminal, self.terminal.interact.channel, true)
                        self.terminal.anim = "on"
                    end
                    flags.set("puzzle." .. self.id .. ".solved")
                    self.solved = true
                else
                    self.message = "NO MATCH. EDIT SEED AND RETRY."
                    audio.tone(140, 0.2, "square", 0.4)
                end
            end
        end
        return
    end
    if input:pressed("pause") then return Gamestate.pop() end
    if self.solved and (input:pressed("interact") or input:pressed("attack")) then return Gamestate.pop() end
    local n = p.size
    if input:pressed("left") then self.cx = (self.cx - 1) % n end
    if input:pressed("right") then self.cx = (self.cx + 1) % n end
    if input:pressed("up") then self.cy = (self.cy - 1) % n end
    if input:pressed("down") then self.cy = (self.cy + 1) % n end
    if input:pressed("interact") then
        local v = self.seed:get(self.cx, self.cy)
        if v or self.seed:count(true) < p.maxCells then
            self.seed:set(self.cx, self.cy, not v)
            audio.tone(v and 330 or 440, 0.04, "square", 0.3)
        end
        self.grid = self.seed:copy()
        self.gen = 0
    end
    if input:pressed("attack") then
        self.grid = self.seed:copy()
        self.gen = 0
        self.running = true
        self.message = "RUNNING RULE " .. p.rule
    end
end

function automaton:draw()
    self.from:draw()
    local W, H = config.gameWidth, config.gameHeight
    local p = self.puzzle
    local font = assets.font(8)
    love.graphics.setFont(font)
    local cell = math.floor(math.min(16, 170 / p.size))
    local gw = cell * p.size
    local x, y = math.floor(W / 2 - gw / 2 - 70), math.floor(H / 2 - gw / 2)
    love.graphics.setColor(0.02, 0.06, 0.04, 0.95)
    love.graphics.rectangle("fill", x - 10, y - 24, gw + 170, gw + 44)
    love.graphics.setColor(0.3, 1, 0.5, 1)
    love.graphics.rectangle("line", x - 9.5, y - 23.5, gw + 169, gw + 43)
    love.graphics.print(p.title or "AUTOMATON TERMINAL", x, y - 18)
    for cy = 0, p.size - 1 do
        for cx = 0, p.size - 1 do
            local px, py = x + cx * cell, y + cy * cell
            love.graphics.setColor(0.08, 0.16, 0.1, 1)
            love.graphics.rectangle("fill", px, py, cell - 1, cell - 1)
            if isIn(p.targets, cx, cy) then
                love.graphics.setColor(1, 0.8, 0.2, 0.8)
                love.graphics.rectangle("line", px + 0.5, py + 0.5, cell - 2, cell - 2)
            end
            if isIn(p.forbidden, cx, cy) then
                love.graphics.setColor(0.9, 0.2, 0.2, 0.7)
                love.graphics.line(px + 2, py + 2, px + cell - 3, py + cell - 3)
            end
            if self.grid:get(cx, cy) then
                love.graphics.setColor(0.4, 1, 0.55, 1)
                love.graphics.rectangle("fill", px + 2, py + 2, cell - 5, cell - 5)
            end
            if not self.running and cx == self.cx and cy == self.cy then
                love.graphics.setColor(1, 1, 1, 0.9)
                love.graphics.rectangle("line", px - 0.5, py - 0.5, cell, cell)
            end
        end
    end
    local tx = x + gw + 12
    love.graphics.setColor(0.7, 1, 0.8, 1)
    local lines = {
        "RULE  " .. p.rule,
        "STEPS " .. self.gen .. "/" .. p.steps,
        "SEED  " .. self.seed:count(true) .. "/" .. p.maxCells,
        "",
        "Yellow: must live",
        "Red: must stay empty",
        "",
        "E: toggle cell",
        "SPACE: run",
        "ESC: leave",
    }
    for i, l in ipairs(lines) do love.graphics.print(l, tx, y + (i - 1) * 10) end
    love.graphics.setColor(1, 0.9, 0.5, 1)
    love.graphics.printf(self.message, x - 4, y + gw + 6, gw + 160)
    love.graphics.setColor(1, 1, 1, 1)
end

return automaton
