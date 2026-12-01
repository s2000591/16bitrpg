-- Automaattikierros: käy jokaisessa kentässä ja ottaa kuvakaappauksen.
-- Ajo: love . --tour     (kuvat tallennuskansion alikansioon tour/)
local M = {}

function M.install()
    local Gamestate = require("lib.hump.gamestate")
    local input = require("engine.input")
    love.filesystem.createDirectory("tour")
    local levels = {}
    for _, f in ipairs(love.filesystem.getDirectoryItems("data/levels")) do
        local n = f:match("^(.+)%.lua$")
        if n then table.insert(levels, n) end
    end
    table.sort(levels)
    -- TOUR_ONLY=village,hub rajaa kierroksen
    local only = os.getenv("TOUR_ONLY")
    if only then
        local keep = {}
        for n in only:gmatch("[^,]+") do keep[n] = true end
        local filtered = {}
        for _, n in ipairs(levels) do if keep[n] then table.insert(filtered, n) end end
        levels = filtered
    end
    local playState = require("states.play")
    -- lopuksi erikoisnäkymät
    local extras = { "dialogue", "melody", "automaton", "robotview", "log", "program" }
    local mx, my, press = 0, 0, {}
    input.get = function(_, name) if name == "move" then return mx, my end return 0 end
    input.pressed = function(_, name) return press[name] == true end

    local i, frame = 0, 0
    local origUpdate = love.update
    love.update = function()
        frame = frame + 1
        press = {}
        if frame == 1 then
            while Gamestate.current() ~= playState do Gamestate.pop() end
        end
        local play = Gamestate.current()
        if frame == 1 then
            i = i + 1
            local name = levels[i] or extras[i - #levels]
            if not name then
                print("tour done")
                love.event.quit(0)
                return
            end
            if i <= #levels then
                play:load(name, 7)
            elseif name == "dialogue" then
                play:load("village", 7)
                Gamestate.push(require("states.dialogue"), "aino", nil)
            elseif name == "melody" then
                play:load("labyrinth_test", 7)
                Gamestate.push(require("states.melody"), nil)
                local m = Gamestate.current()
                m:addNote(3); m:addNote(2); m:addNote(1)
            elseif name == "robotview" then
                play:load("village", 7)
                play.level.robotView = true
            elseif name == "log" then
                local flags = require("engine.flags")
                for _, k in ipairs({ "rat", "minotaur", "cow", "chicken", "wizard", "shrew" }) do
                    flags.set("seen." .. k); flags.set("observed." .. k, k == "rat" and 20 or (k == "cow" and 8 or 2))
                end
                play:load("hub", 7)
                Gamestate.push(require("states.log"))
            elseif name == "program" then
                play:load("program_lab", 7)
                local term
                for _, e in ipairs(play.level:all()) do if e.prefab == "program_terminal" then term = e end end
                Gamestate.push(require("states.program"), term)
            elseif name == "automaton" then
                play:load("puzzle_lab", 7)
                Gamestate.push(require("states.automaton"), "glider", nil)
                local a = Gamestate.current()
                for _, c in ipairs({ { 4, 3 }, { 5, 4 }, { 3, 5 }, { 4, 5 }, { 5, 5 } }) do a.seed:set(c[1], c[2], true) end
                a.grid = a.seed:copy()
            end
            M.current = name
        end
        -- vähän liikettä, jotta jotain tapahtuu
        mx, my = math.sin(frame * 0.05), math.cos(frame * 0.031)
        if frame == 150 then
            love.graphics.captureScreenshot("tour/" .. string.format("%02d", i) .. "_" .. M.current .. ".png")
        end
        if frame >= 152 then frame = 0 end
        origUpdate(1 / 60)
    end
end

return M
