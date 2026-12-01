-- Luolat soluautomaatilla.
--
-- Kartta täytetään satunnaisesti seinällä (fill), ja sääntöä ajetaan
-- muutaman kierroksen. Klassinen sääntö B5678/S45678: tyhjästä tulee seinä,
-- jos ympärillä on vähintään 5 seinää, ja seinä säilyy, jos ympärillä on
-- vähintään 4. Satunnainen kohina siloittuu orgaanisiksi luoliksi.
--
-- openFix (Jim Babcockin kikka): ensimmäisillä kierroksilla myös ruutu, jonka
-- kahden ruudun säteellä on hyvin vähän seinää, muuttuu seinäksi. Isot
-- avoimet alueet saavat näin pilareita.
local Grid = require("engine.grid")

local M = {
    description = "Orgaaniset luolat soluautomaatilla (Life-tyyppinen sääntö)",
    params = {
        { "fill", 0.47, "alkutäytön seinäosuus (0..1)" },
        { "rule", "B5678/S45678", "soluautomaatin sääntö, elävä = seinä" },
        { "iterations", 5, "säännön kierrokset" },
        { "openFix", 0, "montako ensimmäistä kierrosta käyttää pilarisääntöä (0 = ei)" },
        { "smooth", 1, "lopuksi pehmennyskierroksia säännöllä B5678/S5678" },
        { "minWallSize", 8, "pienemmät seinäsaarekkeet poistetaan" },
        { "minFloorSize", 20, "pienemmät taskut täytetään (muut yhdistetään)" },
        { "wall", "wall", "seinäruutu" },
        { "floor", "floor", "lattiaruutu" },
        { "floorVariants", { moss = 0.03, rubble = 0.02 }, "koristeruudut todennäköisyyksineen" },
        { "width", 80, "leveys" },
        { "height", 50, "korkeus" },
    },
    presets = {
        { name = "classic" },
        { name = "open", fill = 0.42, iterations = 4 },
        { name = "twisty", fill = 0.5, rule = "B678/S345678", iterations = 6, smooth = 0 },
        { name = "pillars", fill = 0.45, openFix = 4, iterations = 7 },
        { name = "dense", fill = 0.53, iterations = 5, smooth = 2 },
    },
}

-- Yhteinen soluautomaattiluola (käytetään myös muista generaattoreista)
function M.carve(w, h, rng, opts)
    local g = Grid.new(w, h, true)
    g:randomize(rng, opts.fill)
    g:border(true)
    for i = 1, opts.iterations do
        if i <= (opts.openFix or 0) then
            -- seinä jos >= 5 seinää lähellä TAI <= 2 seinää kahden säteellä
            local nextGrid = Grid.new(w, h, false)
            g:each(function(x, y)
                local n1 = g:neighbors(x, y, true, nil, true)
                local n2 = g:neighbors(x, y, true, nil, true, 2)
                nextGrid:set(x, y, n1 >= 5 or n2 <= 2)
            end)
            g = nextGrid
        else
            g = g:automatonStep(opts.rule, true)
        end
        g:border(true)
    end
    for _ = 1, (opts.smooth or 0) do
        g = g:automatonStep("B5678/S5678", true)
        g:border(true)
    end
    g:removeSmall(function(v) return v == true end, opts.minWallSize or 0, false)
    g:removeSmall(function(v) return v == false end, opts.minFloorSize or 0, true)
    g:border(true)
    return g
end

function M.generate(map, opts, rng, reserved)
    local g = M.carve(map.width, map.height, rng, opts)
    g:paint(map, reserved, function(wall) return wall and opts.wall or opts.floor end)
end

return M
