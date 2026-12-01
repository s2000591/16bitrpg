-- Sprite-animaatiot (anim8-kirjasto).
--
--   sprite = {
--       image = "assets/sprites/robot.png",
--       frameWidth = 16, frameHeight = 16,
--       offsetX = -2, offsetY = -6,    -- piirtokohta suhteessa törmäyslaatikkoon
--       anims = {
--           walk_down = { "1-2", 1, 0.2 },  -- sarakkeet, rivi, kesto per ruutu
--           idle_down = { 1, 1, 1 },
--           ...
--       },
--   }
--
-- Animaatio valitaan nimestä <tila>_<suunta>, missä tila on e.anim (jos
-- käytös asettaa sen, esim. "stunned"), muuten "walk" tai "idle".
-- Jos animaatiota ei ole, kokeillaan vaakasuuntaa, pelkkää tilaa jne.
local tiny = require("lib.tiny")
local anim8 = require("lib.anim8")
local assets = require("engine.assets")

local function build(sprite)
    local img = assets.image(sprite.image)
    -- Ilman animaatioita koko kuva on yksi ruutu
    local fw = sprite.frameWidth or img:getWidth()
    local fh = sprite.frameHeight or img:getHeight()
    local grid = anim8.newGrid(fw, fh, img:getWidth(), img:getHeight())
    local list = {}
    for name, a in pairs(sprite.anims or { idle = { 1, 1, 1 } }) do
        list[name] = anim8.newAnimation(grid(a[1], a[2]), a[3] or 0.2)
    end
    return img, list
end

local function pick(e, anims)
    local base = e.anim or (e.moving and "walk" or "idle")
    local candidates = {
        base .. "_" .. e.facing,
        base .. "_" .. (e.hfacing or "right"),
        base,
        "walk_" .. e.facing,
        "walk_" .. (e.hfacing or "right"),
        "walk",
    }
    for _, name in ipairs(candidates) do
        if anims[name] then return name end
    end
    return next(anims)
end

return function(level)
    local system = tiny.processingSystem()
    system.filter = tiny.requireAll("sprite")

    function system:process(e, dt)
        local s = e.sprite
        if not s._anims then s._image, s._anims = build(s) end
        local name = pick(e, s._anims)
        if name ~= s._current then
            s._current = name
            s._anims[name]:gotoFrame(1)
        end
        -- idle-tilassa ilman omaa idle-animaatiota pysähdytään ensimmäiseen ruutuun
        if not e.moving and not e.anim and not name:find("^idle") then
            s._anims[name]:gotoFrame(1)
        else
            s._anims[name]:update(dt)
        end
    end

    return system
end
