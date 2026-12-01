-- Turmiitit eli "Langtonin muurahaiset": minotaurin kaivusääntö.
--
-- Tarinassa labyrintti on minotaurin kaivusäännön sivutuote, kuin
-- soluautomaatti. Turmiitti on täsmälleen sellainen: kaivaja katsoo ruudun
-- tilaa, kääntyy säännön mukaan, muuttaa ruudun tilaa ja liikkuu eteenpäin.
-- Yksinkertaisesta säännöstä syntyy kaaosta, symmetriaa tai "moottoriteitä".
--
-- Sääntö on merkkijono: kirjain kerrallaan jokaiselle ruudun tilalle.
--   R = käänny oikealle, L = vasemmalle, N = suoraan, U = takaisin
-- "RL" on Langtonin muurahainen, "LLRR" kasvaa symmetriseksi sydämeksi,
-- "LRRRRRLLR" täyttää neliöitä, "RRLLLRLLLRRR" kasvattaa kolmion.
--
-- Tila 0 = koskematon kallio. Muut tilat maalataan lattioiksi, joten myös
-- se, mitä kaivaja on käynyt läpi, näkyy kuviossa. Kun sääntö palauttaa
-- ruudun tilaan 0, se on "rakentajan korjaama" seinä.
local Grid = require("engine.grid")

local M = {
    description = "Turmiitit (Langtonin muurahainen): minotaurin kaivusääntö",
    params = {
        { "rule", "LLRR", "kääntösääntö (R, L, N, U) jokaiselle tilalle" },
        { "diggers", 1, "kaivajien määrä (aloittavat keskeltä tai satunnaisista paikoista)" },
        { "steps", 12000, "askeleita yhteensä" },
        { "step", 2, "askeleen pituus: 1 = tiivis kuvio, 2 = käytävät ja seinät välissä" },
        { "spread", 0, "kaivajien hajonta keskeltä (osuus kartasta)" },
        { "tiles", { "floor", "rubble", "floor_alt", "earth_floor", "moss", "sand" }, "tilojen 1, 2, 3... ruudut" },
        { "wall", "wall", "seinäruutu (tila 0)" },
        { "width", 81, "leveys" },
        { "height", 51, "korkeus" },
    },
    presets = {
        { name = "langton", rule = "RL", steps = 11000, step = 1 },
        { name = "cardioid", rule = "LLRR", steps = 20000 },
        { name = "squares", rule = "LRRRRRLLR", steps = 30000, tiles = { "floor", "floor_alt", "rubble" } },
        { name = "triangle", rule = "RRLLLRLLLRRR", steps = 30000, tiles = { "floor", "floor_alt", "rubble" } },
        { name = "chaos_digger", rule = "RLR", steps = 25000 },
        { name = "swarm", rule = "RL", diggers = 6, spread = 0.5, steps = 18000 },
    },
}

local TURN = { R = 1, L = -1, N = 0, U = 2 }
local DX = { [0] = 0, 1, 0, -1 }
local DY = { [0] = -1, 0, 1, 0 }

function M.generate(map, opts, rng, reserved)
    local s = math.max(1, opts.step)
    local w, h = map.width, map.height
    local cw, ch = math.floor((w - 1) / s), math.floor((h - 1) / s)
    local rule = {}
    for c in opts.rule:upper():gmatch("[RLNU]") do table.insert(rule, TURN[c]) end
    local states = #rule
    local cells = Grid.new(cw, ch, 0)
    local passages = {} -- kuljetut välit (askel 2)

    local diggers = {}
    for i = 1, opts.diggers do
        local x, y = math.floor(cw / 2), math.floor(ch / 2)
        if i > 1 or opts.spread > 0 then
            x = x + math.floor((rng:random() - 0.5) * cw * opts.spread)
            y = y + math.floor((rng:random() - 0.5) * ch * opts.spread)
        end
        table.insert(diggers, { x = x, y = y, dir = rng:random(0, 3) })
    end

    for step = 1, opts.steps do
        local d = diggers[(step - 1) % #diggers + 1]
        local state = cells:get(d.x, d.y)
        d.dir = (d.dir + rule[state + 1]) % 4
        cells:set(d.x, d.y, (state + 1) % states)
        local nx, ny = d.x + DX[d.dir], d.y + DY[d.dir]
        if not cells:inBounds(nx, ny) or nx == 0 or ny == 0 or nx == cw - 1 or ny == ch - 1 then
            d.dir = (d.dir + 2) % 4 -- reunasta takaisin
            nx, ny = d.x + DX[d.dir], d.y + DY[d.dir]
        end
        if s > 1 then
            passages[(d.y * 2 + DY[d.dir]) * (cw * 2) + d.x * 2 + DX[d.dir]] = true
        end
        d.x, d.y = nx, ny
    end

    local isReserved = require("engine.mapgen").isReserved
    for cy = 0, ch - 1 do
        for cx = 0, cw - 1 do
            local state = cells:get(cx, cy)
            local tx, ty = cx * s + 1, cy * s + 1
            if state > 0 and not isReserved(reserved, tx, ty) then
                map:set(tx, ty, opts.tiles[(state - 1) % #opts.tiles + 1])
                if s > 1 then
                    -- käytävä naapuriin, jos sitä on kuljettu ja naapurikin on kaivettu
                    for dir = 1, 2 do
                        local nx, ny = cx + DX[dir], cy + DY[dir]
                        local key = (cy * 2 + DY[dir]) * (cw * 2) + cx * 2 + DX[dir]
                        local back = (ny * 2 - DY[dir]) * (cw * 2) + nx * 2 - DX[dir]
                        if (passages[key] or passages[back]) and cells:get(nx, ny, 0) > 0 then
                            map:set(tx + DX[dir], ty + DY[dir], opts.tiles[(state - 1) % #opts.tiles + 1])
                        end
                    end
                end
            end
        end
    end
end

return M
