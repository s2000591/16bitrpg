-- Hylätty prototyyppi: kuusijalkainen jänis. Liian nopea omaksi parhaakseen.
return {
    extends = "creature",
    robotLabel = "REJECTED PROTOTYPE H-6",
    displayName = "Six-legged hare",
    logText = "LOG: Subject: prototype H-6. Status: rejected. Legs: too many.",
    behaviour = "rat",
    speed = 90,
    size = { w = 10, h = 7 },
    faction = "prey",
    health = { hp = 2 },
    sprite = {
        image = "assets/sprites/hare6.png", frameWidth = 14, frameHeight = 11,
        offsetX = -2, offsetY = -4,
        anims = { walk_left = { "1-2", 1, 0.06 }, walk_right = { "1-2", 2, 0.06 } },
    },
}
