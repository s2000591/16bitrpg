-- Käynnistys: skaalaus, pelitilat, syöte ja kuuma uudelleenlataus.
--
--   love .            peli
--   love . --test     automaattitestit (tests/run.lua)
--   love . --smoke    lyhyt automaattiajo ja kuvakaappaus (tests/smoke.lua)
--   love . --preview  generaattoreiden esikatselukuvat (tests/preview.lua)
--   love . --docs     kirjoittaa GENERATORS.md:n generaattoreiden tiedoista
--   love . --tour     käy kaikki kentät läpi ja ottaa kuvat (tests/tour.lua)
love.graphics.setDefaultFilter("nearest", "nearest")

local config = require("config")
local push = require("lib.push")
local Gamestate = require("lib.hump.gamestate")
local input = require("engine.input")

local lurker

local function hasArg(args, name)
    for _, a in ipairs(args or {}) do
        if a == name then return true end
    end
    return false
end

function love.load(args)
    push:setupScreen(config.gameWidth, config.gameHeight,
        love.graphics.getWidth(), love.graphics.getHeight(),
        { fullscreen = false, resizable = true, pixelperfect = config.pixelPerfect })

    if hasArg(args, "--test") then
        local ok = require("tests.run").run()
        love.event.quit(ok and 0 or 1)
        return
    end

    for i, a in ipairs(args or {}) do
        if a == "--preview" then
            local only = args[i + 1]
            if only and only:sub(1, 2) == "--" then only = nil end
            require("tests.preview").run(only)
            love.event.quit(0)
            return
        end
    end

    if hasArg(args, "--docs") then
        require("tests.preview").docs()
        love.event.quit(0)
        return
    end

    -- Tallennus ladataan vain tavallisessa pelissä (ei testeissä)
    if not hasArg(args, "--tour") and not hasArg(args, "--smoke") then
        require("engine.world").load()
    else
        require("engine.world").enabled = false -- automaattiajot eivät tallenna
    end

    if hasArg(args, "--tour") then
        require("tests.tour").install()
    elseif hasArg(args, "--smoke") then
        require("tests.smoke").install()
    elseif config.debug.enabled and config.debug.hotReload then
        lurker = require("lib.lurker")
        lurker.protected = { ["main.lua"] = true, ["conf.lua"] = true }
        lurker.quiet = true
    end

    Gamestate.switch(require("states.play"), config.startLevel)
end

function love.update(dt)
    dt = math.min(dt, 1 / 20) -- pitkä tauko (esim. ikkunan raahaus) ei heitä olentoja seinien läpi
    if lurker then lurker.update() end
    input:update()
    Gamestate.update(dt)
end

function love.draw()
    push:start()
    Gamestate.draw()
    push:finish()
end

function love.quit()
    local Gamestate = require("lib.hump.gamestate")
    local play = require("states.play")
    local world = require("engine.world")
    if play.level and not play.noSnapshot then
        world.snapshot(play.level)
        world.save()
    end
end

function love.resize(w, h)
    push:resize(w, h)
end

function love.keypressed(key)
    if key == "f11" then push:switchFullscreen() end
    Gamestate.keypressed(key)
end
