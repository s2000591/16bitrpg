-- Mehiläinen: pölytysohjelma. Puolustaa kennoa.
return {
    extends = "creature",
    robotLabel = "POLLINATION UNIT",
    displayName = "Bee",
    logText = "LOG: Subject: bee. Program: pollination. Pollen: none found.",
    behaviour = "bee",
    speed = 45,
    size = { w = 6, h = 6 },
    faction = "bee",
    health = { hp = 1 },
    contactDamage = { amount = 1, knockback = 60, active = false },
    deathEffect = false,
    sprite = {
        image = "assets/sprites/bee.png", frameWidth = 8, frameHeight = 8,
        offsetX = -1, offsetY = -1,
        anims = { walk_left = { "1-2", 1, 0.05 }, walk_right = { "1-2", 2, 0.05 } },
    },
}
