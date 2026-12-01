-- Rytmi: kentän kello lyö tahtia (bpm), ja maailma liikkuu sen mukaan.
--
-- Tarinan rytmikenttä: alue, joka elää yhä toimivan rytmilähteen tahdissa
-- (vanhan koneen jyske, pumput). Joka iskulla lähtee tapahtuma "beat"
-- (iskun numero), ja level.beat kertoo, missä mennään.
--
-- Männät: ruudut "piston" ja "piston_slot" vuorottelevat kiinteän ja
-- avoimen välillä iskujen mukaan. Ruudun vaihe tulee sen x-koordinaatista,
-- joten männät aaltoilevat. Männän alle jäävä pelaaja saa iskun.
--
--   { type = "rhythm", bpm = 100, period = 4, duty = 2, wave = 1 }
--   period: montako iskua yksi kierto kestää, duty: montako niistä kiinni,
--   wave: vaiheen muutos ruutua kohti (0 = kaikki yhtä aikaa)
local audio = require("engine.audio")

return function(level, opts)
    local map = level.map
    local sim = { time = 0, beat = 0, pistons = {} }
    local period, duty, wave = opts.period or 4, opts.duty or 2, opts.wave or 1
    for ty = 0, map.height - 1 do
        for tx = 0, map.width - 1 do
            if map:is(tx, ty, "piston") or map:is(tx, ty, "piston_slot") then
                table.insert(sim.pistons, { tx, ty, phase = math.floor(tx * wave) % period })
            end
        end
    end

    local function crush(tx, ty)
        local ts = map.tileSize
        local items = level.bump:queryRect(tx * ts + 2, ty * ts + 2, ts - 4, ts - 4, function(o)
            return not o.isTile and o.collider and not o.removed
        end)
        for _, o in ipairs(items) do
            if o.health then level:hurt(o, 1, { pos = { x = tx * ts + 4, y = ty * ts + 4 }, size = { w = 8, h = 8 } }, 200) end
        end
        return #items > 0
    end

    function sim:onBeat()
        self.beat = self.beat + 1
        level.beat = self.beat
        audio.click(self.beat % 4 == 0)
        for _, p in ipairs(self.pistons) do
            local closed = (self.beat + p.phase) % period < duty
            if closed then
                if not crush(p[1], p[2]) then map:set(p[1], p[2], "piston") end
            else
                map:set(p[1], p[2], "piston_slot")
            end
        end
        level.events.emit("beat", self.beat)
    end

    function sim:update(dt)
        self.time = self.time + dt
        local interval = 60 / (opts.bpm or 100)
        while self.time >= interval do
            self.time = self.time - interval
            self:onBeat()
        end
        level.beatPhase = self.time / interval
    end

    return sim
end
