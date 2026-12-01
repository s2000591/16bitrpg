-- Yhdistelmä: kartta koostetaan useammasta generaattorista. Jokainen osa
-- generoidaan omaan suorakulmioonsa, ja myöhempi osa piirtyy aiemman päälle.
-- Lopuksi kaikki yhdistetään (kuten muissakin generaattoreissa).
--
--   map = { generator = "composite", width = 80, height = 50, parts = {
--       { generator = "forest" },                              -- koko kartta
--       { generator = "ruins", rect = { 20, 12, 40, 26 } },    -- keskelle
--   } }
-- rect = { x, y, w, h } ruutuina; ilman rectiä osa täyttää koko kartan.
-- Osan muut kentät ovat sen generaattorin säätöjä.
local TileMap = require("engine.tilemap")

local M = {
    description = "Yhdistelmä: useampi generaattori samaan karttaan omiin alueisiinsa",
    params = {
        { "parts", {}, "osat: { generator = ..., rect = {x, y, w, h}, ...säädöt }" },
        { "wall", "wall", "täyte" },
        { "floor", "floor", "yhdistämisen ruutu" },
        { "width", 80, "leveys" },
        { "height", 50, "korkeus" },
    },
    presets = {
        { name = "forest_ruins", wall = "tree", floor = "path", parts = {
            { generator = "forest", river = false },
            { generator = "ruins", rect = { 18, 10, 44, 30 }, overgrowth = 0.7 },
        } },
        { name = "cave_and_mine", wall = "rock", parts = {
            { generator = "cave", rect = { 0, 0, 44, 50 }, wall = "rock" },
            { generator = "mine", rect = { 40, 0, 40, 50 }, levels = 4 },
        } },
        { name = "maze_in_forest", wall = "tree", floor = "path", parts = {
            { generator = "forest", density = 0.7 },
            { generator = "circular", rect = { 22, 8, 35, 35 }, rings = 5, wall = "tree", floor = "grass", centerFloor = "sand" },
        } },
        { name = "hive_in_cave", wall = "rock", parts = {
            { generator = "cave", wall = "rock", fill = 0.42 },
            { generator = "honeycomb", rect = { 24, 12, 32, 26 }, cellSize = 3.5 },
        } },
    },
}

function M.generate(map, opts, rng, reserved)
    local mapgen = require("engine.mapgen")
    local isReserved = mapgen.isReserved
    for _, part in ipairs(opts.parts) do
        local gen = mapgen.generators[part.generator]
        assert(gen, "Unknown generator in composite: " .. tostring(part.generator))
        local r = part.rect or { 0, 0, map.width, map.height }
        local sub = TileMap.new(r[3], r[4], map.tileset)
        local subOpts = mapgen.options(gen, part)
        subOpts.width, subOpts.height = r[3], r[4]
        local fill = map.tileset:gid(subOpts.wall or "wall")
        for y = 0, r[4] - 1 do for x = 0, r[3] - 1 do sub:set(x, y, fill) end end
        gen.generate(sub, subOpts, rng, {})
        if subOpts.floorVariants then
            for y = 0, r[4] - 1 do
                for x = 0, r[3] - 1 do
                    if sub:is(x, y, "floor") then
                        for name, chance in pairs(subOpts.floorVariants) do
                            if rng:random() < chance then sub:set(x, y, name) break end
                        end
                    end
                end
            end
        end
        for y = 0, r[4] - 1 do
            for x = 0, r[3] - 1 do
                local tx, ty = r[1] + x, r[2] + y
                if map:inBounds(tx, ty) and not isReserved(reserved, tx, ty) then
                    for _, layer in ipairs(sub.layers) do
                        local gid = layer.data[y * r[3] + x + 1]
                        if gid ~= 0 then map:set(tx, ty, gid, layer.name) end
                    end
                end
            end
        end
    end
    -- reunat kiinni
    for x = 0, map.width - 1 do map:set(x, 0, opts.wall); map:set(x, map.height - 1, opts.wall) end
    for y = 0, map.height - 1 do map:set(0, y, opts.wall); map:set(map.width - 1, y, opts.wall) end
end

return M
