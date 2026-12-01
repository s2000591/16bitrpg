-- Kana: biologisesti ohjelmoitu, ei sama kuin Maan kana. Alkuperäinen
-- ruoantuotanto. Menetti rytminsä ja karkasi. Parveilee.
return {
    extends = "creature",
    robotLabel = "FOOD PRODUCTION UNIT (OFFLINE)",
    displayName = "Chicken",
    logText = "LOG: Subject: chicken (engineered). Status: loose. Mood: organised.",
    behaviour = "chicken",
    speed = 36,
    size = { w = 8, h = 7 },
    faction = "chicken",
    health = { hp = 2 },
    contactDamage = { amount = 1, knockback = 60, active = false },
    deathEffect = "puff",
    sprite = {
        image = "assets/sprites/chicken.png", frameWidth = 12, frameHeight = 12,
        offsetX = -2, offsetY = -4,
        anims = { walk_left = { "1-2", 1, 0.12 }, walk_right = { "1-2", 2, 0.12 } },
    },
}
