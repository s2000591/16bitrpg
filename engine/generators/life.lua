-- Life-tyyppiset soluautomaatit sellaisinaan: mikä tahansa sääntö
-- muodossa B.../S..., ja näkyvät rakenteet syntyvät säännöstä itsestään.
--
-- Kiinnostavia sääntöjä:
--   B3/S12345     "Maze": kasvaa labyrinttimaisiksi käytäviksi
--   B3/S1234      "Mazectric": suorempia käytäviä
--   B3/S45678     "Coral": korallimaisia kasvustoja
--   B3678/S34678  "Day & Night": isoja symmetrisiä möhkäleitä
--   B4678/S35678  "Anneal": pyöristyneitä saarekkeita
--   B35678/S5678  "Diamoeba": timanttimaisia amebaa
--   B1357/S1357   "Replicator": monistaa kuvion, yhdestä solusta fraktaali
--
-- Alkutila voi olla satunnainen (fill) koko kartalla tai vain keskellä
-- (seedArea), jolloin rakenne kasvaa keskeltä ulospäin.
local Grid = require("engine.grid")

local M = {
    description = "Mikä tahansa Life-tyyppinen soluautomaattisääntö (Maze, Coral, Day & Night...)",
    params = {
        { "rule", "B3/S12345", "sääntö" },
        { "fill", 0.5, "alkutäytön elävien osuus siemenalueella" },
        { "seedArea", 0.25, "siemenalueen koko (osuus kartasta keskeltä, 1 = koko kartta)" },
        { "generations", 200, "sukupolvia" },
        { "alive", "wall", "mitä elävä solu on: wall tai floor" },
        { "neighborhood", "moore", "moore (8 naapuria) tai vonneumann (4)" },
        { "wall", "wall", "seinäruutu" },
        { "floor", "floor", "lattiaruutu" },
        { "width", 80, "leveys" },
        { "height", 50, "korkeus" },
    },
    presets = {
        { name = "maze", rule = "B3/S12345", seedArea = 0.3 },
        { name = "mazectric", rule = "B3/S1234", seedArea = 0.3 },
        { name = "coral", rule = "B3/S45678", seedArea = 0.2, fill = 0.5, generations = 90, alive = "wall", wall = "rock", floor = "sand" },
        { name = "day_and_night", rule = "B3678/S34678", seedArea = 1, fill = 0.5, generations = 120, alive = "wall" },
        { name = "anneal", rule = "B4678/S35678", seedArea = 1, fill = 0.5, generations = 40, alive = "wall" },
        { name = "diamoeba", rule = "B35678/S5678", seedArea = 1, fill = 0.5, generations = 60, alive = "wall", wall = "fungus_wall", floor = "slime" },
        { name = "replicator", rule = "B1357/S1357", seedArea = 0, generations = 23, alive = "wall", wall = "crystal", floor = "ice" },
    },
}

function M.generate(map, opts, rng, reserved)
    local w, h = map.width, map.height
    local g = Grid.new(w, h, false)
    if opts.seedArea <= 0 then
        g:set(math.floor(w / 2), math.floor(h / 2), true) -- yksi solu keskellä
    else
        local sw, sh = math.floor(w * math.sqrt(opts.seedArea)), math.floor(h * math.sqrt(opts.seedArea))
        local x0, y0 = math.floor((w - sw) / 2), math.floor((h - sh) / 2)
        for y = y0, y0 + sh - 1 do
            for x = x0, x0 + sw - 1 do g:set(x, y, rng:random() < opts.fill) end
        end
    end
    local hood = opts.neighborhood == "vonneumann" and Grid.VON_NEUMANN or Grid.MOORE
    local born, survive = Grid.parseRule(opts.rule)
    local rule = { born = born, survive = survive }
    for _ = 1, opts.generations do
        g = g:automatonStep(rule, false, hood)
    end
    local aliveIsWall = opts.alive == "wall"
    g:paint(map, reserved, function(alive)
        if alive == aliveIsWall then return opts.wall end
        return opts.floor
    end)
    -- reunat aina seinää
    for x = 0, w - 1 do map:set(x, 0, opts.wall); map:set(x, h - 1, opts.wall) end
    for y = 0, h - 1 do map:set(0, y, opts.wall); map:set(w - 1, y, opts.wall) end
end

return M
