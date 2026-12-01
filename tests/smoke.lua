-- Lyhyt automaattiajo: ohjaa robottia käsikirjoituksella, ottaa kuvakaappaukset
-- ja lopettaa. Ajo: love . --smoke
-- Kuvat tallentuvat LÖVEn tallennuskansioon (love.filesystem.getSaveDirectory()).
local M = {}

function M.install()
    local input = require("engine.input")
    local config = require("config")
    local Gamestate = require("lib.hump.gamestate")
    local mx, my, press = 0, 0, {}
    input.get = function(_, name) if name == "move" then return mx, my end return 0 end
    input.pressed = function(_, name) return press[name] == true end

    local frame = 0
    local origUpdate = love.update
    love.update = function()
        frame = frame + 1
        press = {}
        local play = Gamestate.current()
        if frame == 1 then play:load("labyrinth_test", 7) end
        local level = play.level
        if frame < 90 then mx, my = 1, 0
        elseif frame < 150 then mx, my = 0, 1
        elseif frame == 150 then
            mx, my = 0, 0
            love.graphics.captureScreenshot("smoke_start.png")
        elseif frame == 160 then
            -- Siirretään robotti kaivosaseman yläovelle
            local p = level.player
            local map = level.map
            local room
            for _, e in ipairs(level:all()) do if e.prefab == "minotaur" then room = e end end
            local tx, ty = map:toTile(room.pos.x, room.pos.y)
            local x, y = map:tileCenter(tx, ty - 4)
            p.pos.x, p.pos.y = x - p.size.w / 2, y - p.size.h / 2
            level.bump:update(p, p.pos.x, p.pos.y)
            level:updateFov(true)
            play.camera:snap(x, y)
        elseif frame == 200 then
            love.graphics.captureScreenshot("smoke_room.png")
        elseif frame == 205 then
            press.attack = true
        elseif frame == 300 then
            config.debug.showColliders = true
            config.debug.showStats = true
        elseif frame == 302 then
            love.graphics.captureScreenshot("smoke_debug.png")
        elseif frame == 310 then
            local n = 0
            for _ in pairs(level:all()) do n = n + 1 end
            print("smoke ok: entities " .. n .. ", player hp " .. (level.player.health and level.player.health.hp or -1))
            love.event.quit(0)
        end
        origUpdate(1 / 60)
    end
end

return M
