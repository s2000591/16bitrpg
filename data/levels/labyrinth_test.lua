-- Testikenttä: generoitu labyrintti, jonka keskellä on Tiledillä tehty
-- kaivosasema (data/maps/center_room.tmj). Minotauri on asemalla
-- (Tiled-objekti), rotat ja päästäiset arvotaan labyrinttiin.
return {
    name = "Labyrinth (test)",

    map = {
        generator = "maze",       -- maze | cave | rooms | none (ks. engine/mapgen.lua)
        width = 61, height = 41,  -- labyrintissa parittomat koot
        braid = 0.15,             -- osa umpikujista puhkaistaan
        fill = "wall",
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
    },
}
