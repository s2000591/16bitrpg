-- Käärme: tuotiin syömään päästäisiä (kuin mummo, joka nieli kärpäsen).
return {
    extends = "creature",
    robotLabel = "PEST CONTROL TIER 2",
    displayName = "Snake",
    logText = "LOG: Subject: snake. Introduced to control shrews. Shrews: uncontrolled.",
    behaviour = "snake",
    speed = 34,
    huntSpeed = 60,
    size = { w = 10, h = 5 },
    faction = "snake",
    health = { hp = 3 },
    prey = { "shrew", "rat" },
    contactDamage = { amount = 1, knockback = 80, active = true },
    sprite = {
        image = "assets/sprites/snake.png", frameWidth = 14, frameHeight = 7,
        offsetX = -2, offsetY = -2,
        anims = { walk_left = { "1-2", 1, 0.15 }, walk_right = { "1-2", 2, 0.15 } },
    },
}
