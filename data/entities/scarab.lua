-- Skarabee: kerää malmipölyä palloiksi ja vierittää niitä. Pallon voi lyödä
-- rikki (malmia!) tai antaa skarabeen viedä sen pesäänsä.
return {
    extends = "creature",
    displayName = "Scarab",
    logText = "LOG: Subject: scarab. Program: mineral collection. Output: balls.",
    robotLabel = "ORE COLLECTOR (BIOLOGICAL)",
    behaviour = "scarab",
    speed = 26,
    size = { w = 10, h = 8 },
    faction = "scarab",
    health = { hp = 3 },
    sprite = {
        image = "assets/sprites/scarab.png", frameWidth = 12, frameHeight = 10,
        offsetX = -1, offsetY = -2,
        anims = { walk_left = { "1-2", 1, 0.2 }, walk_right = { "1-2", 2, 0.2 } },
    },
}
