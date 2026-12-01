-- Syöte toimintoina (baton-kirjasto): koodi kysyy "move" tai "attack", ei
-- näppäimiä. Näppäimet ja peliohjaimen napit vaihdetaan vain tästä.
local baton = require("lib.baton")

local input = baton.new({
    controls = {
        left    = { "key:left", "key:a", "axis:leftx-", "button:dpleft" },
        right   = { "key:right", "key:d", "axis:leftx+", "button:dpright" },
        up      = { "key:up", "key:w", "axis:lefty-", "button:dpup" },
        down    = { "key:down", "key:s", "axis:lefty+", "button:dpdown" },
        attack  = { "key:space", "key:j", "button:a" },
        interact = { "key:e", "key:k", "button:x" },
        pause   = { "key:escape", "key:p", "button:start" },
        buzzer  = { "key:m", "button:y" },     -- robotin summeri (melodia)
        weapon  = { "key:q", "button:rightshoulder" },  -- vaihda työkalua
        robotview = { "key:v", "button:back" },         -- robotin näkymä
        log     = { "key:tab", "key:l" },               -- havaintoloki
        timewarp = { "key:t" },                         -- aikakiihdytin
        graph   = { "key:g" },                          -- populaatiokäyrä
        music   = { "key:n" },                          -- ekosysteemin musiikki päälle/pois
    },
    pairs = {
        move = { "left", "right", "up", "down" },
    },
    joystick = love.joystick.getJoysticks()[1],
})

return input
