-- Yksinkertaiset syntetisoidut äänet (robotin varoitussummeri, rytmin
-- tikitys, kristallien soitto). Äänet tehdään ohjelmallisesti, joten
-- äänitiedostoja ei tarvita. Jos äänilaitetta ei ole (esim. testeissä),
-- kaikki funktiot ovat hiljaa.
local audio = { cache = {}, enabled = true }

-- Robotin summerin sävelet: C-duurin pentatoninen asteikko (1-5)
audio.NOTES = { 523.25, 587.33, 659.25, 783.99, 880.00 }

local function available()
    return audio.enabled and love.audio and love.audio.getActiveSourceCount ~= nil
end

-- wave: "square" | "sine" | "noise" | "bell"
function audio.tone(freq, seconds, wave, volume)
    local key = string.format("%s:%.1f:%.2f", wave or "square", freq, seconds)
    local src = audio.cache[key]
    if not src then
        local rate = 22050
        local n = math.floor(rate * seconds)
        local ok, data = pcall(love.sound.newSoundData, n, rate, 16, 1)
        if not ok then return end
        for i = 0, n - 1 do
            local t = i / rate
            local env = math.min(1, t * 200) * math.max(0, 1 - t / seconds)
            local v
            if wave == "sine" then v = math.sin(2 * math.pi * freq * t)
            elseif wave == "noise" then v = love.math.random() * 2 - 1
            elseif wave == "bell" then
                v = (math.sin(2 * math.pi * freq * t) + 0.5 * math.sin(2 * math.pi * freq * 2.76 * t)) * math.exp(-t * 4)
            else v = (math.floor(freq * t * 2) % 2 == 0) and 1 or -1 end
            data:setSample(i, v * env * 0.3)
        end
        local ok2, s = pcall(love.audio.newSource, data)
        if not ok2 then return end
        src = s
        audio.cache[key] = src
    end
    if not available() then return end
    pcall(function()
        local s = src:clone()
        s:setVolume(volume or 1)
        s:play()
    end)
end

function audio.note(i, wave)
    local f = audio.NOTES[((i - 1) % #audio.NOTES) + 1]
    audio.tone(f, 0.22, wave or "square", 0.6)
end

function audio.click(accent)
    audio.tone(accent and 1200 or 800, 0.05, "noise", accent and 0.5 or 0.25)
end

return audio
