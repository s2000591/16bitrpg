-- Rotta: ei kenenkään ohjelma, alkuperäinen ongelma.
return {
    extends = "creature",
    robotLabel = "PEST (STOWAWAY)",
    displayName = "Rat",
    logText = "LOG: Subject: rodent. Program: none. Stowaway.",
    behaviour = "rat",
    speed = 40,
    size = { w = 8, h = 6 },
    faction = "prey",
    health = { hp = 1 },
    sprite = {
        image = "assets/sprites/rat.png",
        frameWidth = 12, frameHeight = 8,
        offsetX = -2, offsetY = -2,
        anims = {
            walk_left  = { "1-2", 1, 0.12 },
            walk_right = { "1-2", 2, 0.12 },
        },
    },
}
