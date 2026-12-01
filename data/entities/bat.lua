-- Kaikulepakko: lentää pimeässä ja lähettää kaikuluotauksen, joka valaisee
-- hetkeksi ympäristön.
return {
    displayName = "Echo bat",
    logText = "LOG: Subject: echo bat. Emits sonar. Side effect: light.",
    robotLabel = "SURVEY DRONE (BIOLOGICAL)",
    behaviour = "bat",
    collider = { ghost = true },
    weight = false,
    flying = true,
    speed = 55,
    size = { w = 8, h = 6 },
    faction = "bat",
    health = { hp = 1 },
    z = 3,
    deathEffect = "puff",
    sprite = { image = "assets/sprites/bat.png", frameWidth = 10, frameHeight = 8, offsetX = -1, offsetY = -1,
        anims = { idle = { "1-2", 1, 0.1 }, walk = { "1-2", 1, 0.1 } } },
}
