-- Testikenttä: generoitu labyrintti, jonka keskellä on Tiledillä tehty
-- kaivosasema (data/maps/center_room.tmj). Minotauri on asemalla
-- (Tiled-objekti), rotat ja päästäiset arvotaan labyrinttiin.
return {
    name = "Labyrinth (test)",
    title = "MINOTAUR LABYRINTH",
    music = { bpm = 96, scale = "phrygian", root = 110 },

    map = {
        generator = "maze",       -- maze | cave | rooms | none (ks. engine/mapgen.lua)
        width = 61, height = 41,  -- labyrintissa parittomat koot
        braid = 0.15,             -- osa umpikujista puhkaistaan
        floorVariants = { floor_alt = 0.08 },
        stamps = {
            { tiled = "data/maps/center_room.tmj", at = "center" },
        },
        -- tiled = "data/maps/jokin.tmj",  -- vaihtoehtoisesti koko kartta Tiledistä
    },

    seed = nil,                   -- nil = joka kerta eri labyrintti
    playerStart = { 1, 1 },       -- ruutuina, jos Tiledissä ei ole player_start-objektia
    player = "robot",
    fov = { radius = 9 },         -- poista, niin koko kartta näkyy

    spawns = {
        { prefab = "rat", count = 14, minDistance = 8 },
        { prefab = "shrew", count = 5, minDistance = 10 },
        { prefab = "builder", count = 3, minDistance = 10 },
    },

    -- Malmisuoni (violetit kristallit) kauas keskushuoneesta, minne minotauri
    -- houkutellaan (tarinan ratkaisu). Kristallin läpi näkee muttei kulje.
    onLoad = function(level)
        local map = level.map
        local floors = map:floorTiles()
        local best, bd = nil, -1
        local cx, cy = map.width / 2, map.height / 2
        for _, f in ipairs(floors) do
            local d = math.abs(f[1] - cx) + math.abs(f[2] - cy)
            if d > bd and f[1] > map.width * 0.6 then best, bd = f, d end
        end
        if best then
            for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
                if map:isSolid(best[1] + d[1], best[2] + d[2]) then map:set(best[1] + d[1], best[2] + d[2], "crystal") end
            end
            local x, y = map:tileCenter(best[1], best[2])
            level:spawn("sign", x, y, { interact = { text = "SURVEY MAP 7: UNMINED ORE VEIN. MARKED FOR BULL TEAM.", prompt = "Read survey marker" } })
        end
    end,
}
