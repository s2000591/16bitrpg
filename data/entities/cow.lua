-- Lehmä: tavallinen biologinen lehmä, mutta osa minotaurin ohjelmasta päätyi
-- sen ohjelmaan. Minotauri vain tainnuttaa itsensä seinään, lehmä ei kestä.
return {
    extends = "creature",
    robotLabel = "LIVESTOCK UNIT (CONTAINS FOREIGN CODE)",
    displayName = "Cow",
    logText = "LOG: Subject: cow. Contains fragments of minotaur program. Caution.",
    behaviour = "cow",
    speed = 18,
    chargeSpeed = 140,
    size = { w = 14, h = 8 },
    faction = "cow",
    health = { hp = 5 },
    contactDamage = { amount = 1, knockback = 160, active = false },
    deathEffect = "splat",
    sprite = {
        image = "assets/sprites/cow.png", frameWidth = 20, frameHeight = 14,
        offsetX = -3, offsetY = -6,
        anims = { walk_left = { "1-2", 1, 0.25 }, walk_right = { "1-2", 2, 0.25 } },
    },
}
