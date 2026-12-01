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
local world = require("engine.world")
local music = require("engine.music")

local play = {}

function play:enter(previous, levelName, seed)
    self:load(levelName or config.startLevel, seed)
end

function play:load(levelName, seed)
    -- vanhan kentän tila talteen (pysyvä maailma) ja tallennus
    if self.level and not self.noSnapshot then
        world.snapshot(self.level)
        world.save()
    end
    if self.level and self.level.track then pcall(function() self.level.track:stop() end) end
    events.clear()
    self.timer = Timer.new()
    hud.register()
    local snap = world.snapshots[levelName]
    self.level = Level.load(levelName, snap and snap.seed or seed)
    local away = world.restore(self.level)
    if away > 3 then
        world.catchUp(self.level, away)
        self.level:message(string.format("TIME ELAPSED SINCE LAST VISIT: %d S. SIMULATED.", away), 4)
    end
    self.warp = 1
    self.music = music.new(self.level)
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
    if input:pressed("timewarp") then
        self.warp = self.warp == 1 and 8 or 1
        self.level:message(self.warp > 1 and "TIME ACCELERATION x8" or "TIME NORMAL", 1.5)
    end
    if input:pressed("graph") then self.level.showGraph = not self.level.showGraph end
    if input:pressed("music") then
        music.enabled = not music.enabled
        self.level:message(music.enabled and "ECOSYSTEM MUSIC ON" or "ECOSYSTEM MUSIC OFF", 1.5)
    end
    if self.music then self.music:update(dt) end
    self.timer:update(dt)
    for _ = 1, self.warp do self.level:update(dt) end
    world.clock = world.clock + dt * self.warp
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
        world.snapshots[self.level.name] = nil -- uusi kenttä, vanha tila unohtuu
        self.noSnapshot = true
        self:load(self.level.name, nil) -- uusi siemen
        self.noSnapshot = false
    elseif key == "f6" then
        self:load(self.level.name, self.level.seed) -- sama siemen
    elseif key == "f8" then
        -- poistaa tallennuksen ja kenttien muistin
        world.wipe()
        self.noSnapshot = true
        self:load("hub")
        self.noSnapshot = false
        self.level:message("SAVE WIPED.", 2)
    end
end

return play
