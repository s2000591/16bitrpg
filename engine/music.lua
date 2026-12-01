-- Soiva ekosysteemi: kentän musiikki syntyy siitä, mitä maailmassa tapahtuu.
--
-- Sekvensseri käy kuudestoistaosina (bpm). Joka askeleella:
--   * tapahtumat soivat kvantisoituina: minotaurin valmistautuminen on
--     bassorumpu, tainnutus käsitaputus, kaivaminen hi-hat, rytmikentän isku
--     bassorumpu, velhon zap efekti...
--   * näkyvissä olevat olennot soittavat vuorollaan omaa ääntään: rotat
--     korkeaa näppäilyä, lehmät bassoa, kanat hi-hattia. Sävel tulee olennon
--     sijainnista ja kentän asteikosta. Mitä enemmän liikettä, sitä tiheämpää.
--   * pohjana pad-sointu tahdin alussa ja basso sointukierron mukaan.
--
-- Omat samplet: tiedosto data/music/samples/<instrumentti>.wav (tai .ogg)
-- korvaa syntetisoidun äänen (kick, hat, clap, bass, pluck, pad, zap, perc).
-- Sävelkorkeus muutetaan samplelle setPitchillä.
--
-- Kentän määrittely: music = { bpm = 120, scale = "phrygian", root = 110,
--   voices = { rat = "pluck" }, events = { minotaur_windup = "kick" } }
local events = require("engine.events")
local steer = require("engine.steer")

local music = { enabled = true, volume = 0.5 }

local SCALES = {
    minor = { 0, 2, 3, 5, 7, 8, 10 },
    phrygian = { 0, 1, 3, 5, 7, 8, 10 },       -- labyrintti: flamenco-sävy
    dorian = { 0, 2, 3, 5, 7, 9, 10 },
    lydian = { 0, 2, 4, 6, 7, 9, 11 },         -- kylä: seikkailun alku
    pentatonic = { 0, 2, 4, 7, 9 },
    harmonic = { 0, 2, 3, 5, 7, 8, 11 },       -- goa-sävy
}

-- Olentojen äänet (prefabin nimi -> instrumentti ja oktaavi)
local VOICES = {
    rat = { "pluck", 2 }, shrew = { "pluck", 1 }, chicken = { "hat", 0 }, cow = { "bass", 0 },
    minotaur = { "bass", -1 }, ant = { "perc", 0 }, bee = { "pluck", 3 }, villager = { "pad", 1 },
    snake = { "bass", 1 }, flying_squirrel = { "pluck", 2 }, builder = { "perc", 0 }, wizard = { "zap", 1 },
    spider = { "pluck", 0 }, ghost = { "pad", 2 }, firefly = { "pluck", 3 }, owl = { "pad", 0 },
    scarab = { "perc", 0 }, bat = { "pluck", 3 }, dune_worm = { "bass", -1 }, slag_blob = { "bass", 0 },
    helperbot = { "perc", 1 },
}

local EVENT_SOUNDS = {
    minotaur_windup = "kick", minotaur_stunned = "clap", tile_dug = "hat", tile_broken = "perc",
    entity_died = "clap", wizard_zap = "zap", beat = "kick", sonic_pulse = "bass", door_opened = "pad",
    plate_pressed = "perc", wall_repaired = "perc", cow_crashed = "clap", maze_breathed = "pad",
}

local cache = {}

local function synth(kind, freq)
    local key = kind .. ":" .. string.format("%.1f", freq or 0)
    if cache[key] ~= nil then return cache[key] end
    -- oma sample?
    for _, ext in ipairs({ ".wav", ".ogg" }) do
        local path = "data/music/samples/" .. kind .. ext
        if love.filesystem.getInfo(path) then
            local ok, src = pcall(love.audio.newSource, path, "static")
            if ok then cache[key] = { src = src, sample = true } return cache[key] end
        end
    end
    local rate = 22050
    local len = ({ kick = 0.35, hat = 0.05, clap = 0.18, bass = 0.22, pluck = 0.25, pad = 1.6, zap = 0.15, perc = 0.08 })[kind] or 0.2
    local n = math.floor(rate * len)
    local ok, data = pcall(love.sound.newSoundData, n, rate, 16, 1)
    if not ok then cache[key] = false return false end
    local phase = 0
    for i = 0, n - 1 do
        local t = i / rate
        local v
        if kind == "kick" then
            local f = 40 + 90 * math.exp(-t * 25)
            phase = phase + f / rate
            v = math.sin(phase * 2 * math.pi) * math.exp(-t * 9)
        elseif kind == "hat" then
            v = (love.math.random() * 2 - 1) * math.exp(-t * 70) * 0.6
        elseif kind == "clap" then
            local env = math.exp(-((t * 1000) % 12) * 0.25) * math.exp(-t * 18)
            v = (love.math.random() * 2 - 1) * env
        elseif kind == "bass" then
            phase = phase + freq / rate
            v = ((phase % 1) * 2 - 1) * math.exp(-t * 6) * 0.8
        elseif kind == "pluck" then
            phase = phase + freq / rate
            v = ((phase % 1) < 0.5 and 1 or -1) * math.exp(-t * 14) * 0.4
        elseif kind == "pad" then
            v = (math.sin(2 * math.pi * freq * t) + 0.6 * math.sin(2 * math.pi * freq * 1.5 * t)
                + 0.4 * math.sin(2 * math.pi * freq * 2.003 * t)) * math.min(1, t * 3) * math.max(0, 1 - t / len) * 0.25
        elseif kind == "zap" then
            phase = phase + (2000 - t * 10000) / rate
            v = math.sin(phase * 2 * math.pi) * math.exp(-t * 20) * 0.5
        else -- perc
            phase = phase + (300 - t * 1500) / rate
            v = math.sin(phase * 2 * math.pi) * math.exp(-t * 40)
        end
        data:setSample(i, math.max(-1, math.min(1, v)) * 0.6)
    end
    local ok2, src = pcall(love.audio.newSource, data)
    cache[key] = ok2 and { src = src } or false
    return cache[key]
end

local function play(kind, freq, volume)
    if not music.enabled then return end
    local s = synth(kind, freq)
    if not s then return end
    pcall(function()
        local c = s.src:clone()
        if s.sample and freq then c:setPitch(math.max(0.25, math.min(4, freq / 220))) end
        c:setVolume((volume or 0.6) * music.volume)
        c:play()
    end)
end

function music.new(level)
    local def = level.def.music or {}
    if def == false then return nil end
    local self = {
        level = level, bpm = def.bpm or 112, scale = SCALES[def.scale or "minor"] or SCALES.minor,
        root = def.root or 110, step = 0, timer = 0, queue = {},
        voices = setmetatable(def.voices or {}, { __index = VOICES }),
        progression = def.progression or { 0, 5, 3, 4 },
        playedNotes = 0,
    }
    local map = setmetatable(def.events or {}, { __index = EVENT_SOUNDS })
    for name, inst in pairs(EVENT_SOUNDS) do
        events.on(name, function() table.insert(self.queue, map[name] or inst) end)
    end
    for name, inst in pairs(def.events or {}) do
        if not EVENT_SOUNDS[name] then events.on(name, function() table.insert(self.queue, inst) end) end
    end
    return setmetatable(self, { __index = music })
end

function music:noteFreq(degree, octave)
    local sc = self.scale
    local d = degree % #sc
    local o = math.floor(degree / #sc) + (octave or 0)
    return self.root * 2 ^ ((sc[d + 1] + 12 * o) / 12)
end

function music:onStep()
    self.step = self.step + 1
    local s = self.step
    local bar = math.floor((s - 1) / 16)
    local chord = self.progression[bar % #self.progression + 1]
    local level = self.level

    -- jonossa olevat tapahtumat (kvantisoitu tähän askeleeseen)
    local played = 0
    for _, inst in ipairs(self.queue) do
        if played < 4 then
            play(inst, inst == "bass" and self:noteFreq(chord, -1) or self:noteFreq(chord + 4, 1), 0.7)
            played = played + 1
        end
    end
    self.queue = {}

    -- pohja: pad tahdin alussa, basso iskuilla 1 ja 3
    if s % 16 == 1 then
        play("pad", self:noteFreq(chord, 0), 0.35)
        play("pad", self:noteFreq(chord + 2, 0), 0.25)
    end
    if s % 8 == 1 then play("bass", self:noteFreq(chord, -1), 0.45) end

    -- ekosysteemi: näkyvät olennot soittavat
    local p = level.player
    if not p or p.removed then return end
    local px, py = steer.center(p)
    local list = level:nearby(px, py, 150, function(o) return o.prefab and self.voices[o.prefab] and level:isVisible(steer.center(o)) end)
    if #list == 0 then return end
    local moving = 0
    for _, o in ipairs(list) do if o.moving then moving = moving + 1 end end
    local density = math.min(0.9, 0.15 + moving / 10)
    if love.math.random() < density then
        local o = list[love.math.random(#list)]
        local v = self.voices[o.prefab]
        local tx, ty = level.map:toTile(steer.center(o))
        local degree = chord + (tx + ty) % 7
        play(v[1], self:noteFreq(degree, v[2]), 0.4)
        self.playedNotes = self.playedNotes + 1
        o.noteFlash = 0.2
    end
end

function music:update(dt)
    local interval = 60 / self.bpm / 4
    self.timer = self.timer + dt
    while self.timer >= interval do
        self.timer = self.timer - interval
        self:onStep()
    end
end

return music
