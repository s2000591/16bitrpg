-- Pelitila: kenttä pyörii, kamera seuraa pelaajaa.
-- Hoitaa myös kentän vaihdot (change_level) ja päälle avattavat tilat
-- (push_state: dialogi, melodia, soluautomaattipääte).
local Gamestate = require("lib.hump.gamestate")
local Timer = require("lib.hump.timer")
local config = require("config")
local input = require("engine.input")
local events = require("engine.events")
local Level = require("engine.level")
local Camera = require("engine.camera")
local hud = require("engine.hud")
local steer = require("engine.steer")
local quests = require("engine.quests")
local flags = require("engine.flags")
local rules = require("game.rules")

local play = {}

function play:enter(previous, levelName, seed)
    self:load(levelName or config.startLevel, seed)
end

function play:load(levelName, seed)
    events.clear()
    self.timer = Timer.new()
    hud.register()
    self.level = Level.load(levelName, seed)
    flags.set("visited." .. levelName)
    rules.register(self.level)
    self.camera = Camera.new()
    if self.level.player then self.camera:snap(steer.center(self.level.player)) end
    if self.level.def.title then self.level:message(">> " .. self.level.def.title, 3) end

    -- Pelaajan kuoltua kenttä alkaa alusta samalla siemenellä
    events.on("player_died", function()
        self.timer:after(2, function() self:load(self.level.name, self.level.seed) end)
    end)
    events.on("change_level", function(name, levelSeed)
        -- vaihto vasta päivityksen jälkeen, ettei vanha kenttä pyöri puoliksi
        self.pending = { name, levelSeed }
    end)
    events.on("push_state", function(name, ...)
        self.pendingState = { name, ... }
    end)
    self.questTimer = 0
end

function play:update(dt)
    if input:pressed("pause") then
        return Gamestate.push(require("states.pause"))
    end
    self.timer:update(dt)
    self.level:update(dt)
    hud.update(dt)
    self.questTimer = self.questTimer + dt
    if self.questTimer > 0.3 then
        self.questTimer = 0
        quests.update(self.level)
    end
    local p = self.level.player
    if p and not p.removed then
        local mw, mh = self.level.map:pixelSize()
        local cx, cy = steer.center(p)
        self.camera:follow(cx, cy, dt, mw, mh)
    end
    if self.pending then
        local pending = self.pending
        self.pending = nil
        return self:load(pending[1], pending[2])
    end
    if self.pendingState then
        local s = self.pendingState
        self.pendingState = nil
        return Gamestate.push(require(s[1]), unpack(s, 2))
    end
end

function play:draw()
    love.graphics.clear(0.05, 0.05, 0.07, 1)
    local x, y, w, h = self.camera:view()
    self.camera:draw(function()
        self.level:draw(x, y, w, h, config.debug)
    end)
    hud.draw(self.level, config.debug)
end

-- Debug-näppäimet
function play:keypressed(key)
    local d = config.debug
    if not d.enabled then return end
    if key == "f1" then
        d.showColliders = not d.showColliders
    elseif key == "f2" then
        d.showStats = not d.showStats
    elseif key == "f3" then
        -- näkökenttä päälle/pois
        if self.level.fov then
            self.level._fovOff, self.level.fov = self.level.fov, nil
        else
            self.level.fov, self.level._fovOff = self.level._fovOff, nil
            if self.level.fov then self.level:updateFov(true) end
        end
    elseif key == "f4" then
        self:load("hub") -- suoraan teleporttihuoneeseen
    elseif key == "f5" then
        self:load(self.level.name, nil) -- uusi siemen
    elseif key == "f6" then
        self:load(self.level.name, self.level.seed) -- sama siemen
    end
end

return play
