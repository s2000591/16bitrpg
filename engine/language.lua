-- Kieli on muuttunut 800 vuodessa. Dialogeissa aaltosulkeisiin kirjoitetut
-- sanat ({skybarge}) ovat robotille tuntemattomia: ne näkyvät sotkuna,
-- kunnes robotti on kuullut sanan tarpeeksi monta kertaa (tai löytänyt sen
-- sanakirjasta). Opitut sanat ovat lippuja word.<sana>.
local flags = require("engine.flags")
local events = require("engine.events")

local language = { LEARN_AT = 3 }

local GLYPHS = { "#", "%", "&", "?", "*", "@", "~" }

function language.known(word)
    return flags.get("word." .. word:lower(), 0) >= language.LEARN_AT
end

local function scramble(word)
    local out = {}
    for i = 1, #word do
        local c = word:sub(i, i)
        out[i] = c:match("%a") and GLYPHS[(c:byte() + i) % #GLYPHS + 1] or c
    end
    return table.concat(out)
end

-- Muuntaa tekstin näytettäväksi. hear = true kasvattaa kuulemiskertoja.
function language.render(text, hear)
    return (text:gsub("{([^}]+)}", function(word)
        local key = "word." .. word:lower()
        if hear then
            local before = flags.get(key, 0)
            if before < language.LEARN_AT then
                flags.set(key, before + 1)
                if before + 1 == language.LEARN_AT then
                    events.emit("message", "NEW WORD LEARNED: " .. word:upper(), 3)
                    events.emit("word_learned", word)
                end
            end
        end
        if language.known(word) then return word end
        return scramble(word)
    end))
end

-- Montako sanaa robotti osaa
function language.vocabulary()
    local n = 0
    for k, v in pairs(flags.values) do
        if k:match("^word%.") and v >= language.LEARN_AT then n = n + 1 end
    end
    return n
end

return language
