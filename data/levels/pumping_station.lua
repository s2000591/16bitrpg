-- Pumppuasema: alue, joka elää yhä toimivan koneen tahdissa. Männät
-- iskevät rytmissä; kulje tahdissa. Maalissa odottaa kaiutinosa.
local Grid = require("engine.grid")

return {
    name = "Pumping station",
    title = "THE PUMPING STATION (RHYTHM)",
    map = {
        generator = "custom", wall = "metal_wall", floor = "metal_floor", width = 64, height = 22,
        build = function(map, opts, rng)
            local g = Grid.new(map.width, map.height, "metal_wall")
            -- pääkäytävä vasemmalta oikealle, välissä mäntäkenttiä
            g:rect(1, 8, map.width - 2, 6, "metal_floor")
            g:rect(1, 3, 6, 16, "metal_floor")
            g:rect(map.width - 8, 3, 7, 16, "metal_floor")
            for i, x0 in ipairs({ 10, 22, 34, 46 }) do
                local w = 6 + i
                for x = x0, math.min(x0 + w, map.width - 10) do
                    for y = 8, 13 do g:set(x, y, "piston_slot") end
                end
            end
            -- putket koristeeksi
            for x = 8, map.width - 10, 3 do g:set(x, 7, "pipe"); g:set(x, 14, "pipe") end
            g:border("metal_wall")
            g:paint(map, {}, function(v) return v end)
            local ts = map.tileSize
            return {
                { type = "player_start", x = 3 * ts, y = 10 * ts },
                { type = "part", x = (map.width - 4) * ts, y = 11 * ts },
                { type = "sign", x = 5 * ts, y = 5 * ts, props = { interact = {
                    text = "PUMP HALL 3. THE PISTONS KEEP THE BEAT. WALK WITH THE BEAT, NOT AGAINST IT.", prompt = "Read" } } },
            }
        end,
    },
    simulations = { { type = "rhythm", bpm = 96, period = 4, duty = 2, wave = 0.5 } },
}
