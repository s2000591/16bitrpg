-- Pelin yleisasetukset yhdessä paikassa.
-- Resoluutiota ja ruutukokoa ei ole vielä lyöty lukkoon: muuta täältä, niin
-- kaikki muu (skaalaus, kamera, kartat) seuraa.
local config = {
    -- Pelin "virtuaalinen" resoluutio. Kaikki piirretään tähän kokoon ja
    -- skaalataan ikkunaan (push-kirjasto).
    gameWidth = 480,
    gameHeight = 270,
    pixelPerfect = true,      -- skaalaa vain kokonaisluvuilla (terävät pikselit)

    tileSize = 16,            -- ruudun koko pikseleinä

    cameraSmoothing = 8,      -- isompi = kamera seuraa tiukemmin

    debug = {
        enabled = true,       -- F1-F5 näppäimet käytössä
        showColliders = false,
        showStats = false,
        hotReload = true,     -- lurker lataa muuttuneet .lua-tiedostot lennossa
    },

    -- Aloituskenttä (data/levels/<nimi>.lua)
    startLevel = "labyrinth_test",
}

return config
