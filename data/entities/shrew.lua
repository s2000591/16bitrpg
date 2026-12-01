-- Päästäinen: tuotiin syömään rottia, alkoi kaivaa.
return {
    extends = "creature",
    robotLabel = "PEST CONTROL (DEFECTIVE)",
    displayName = "Shrew",
    logText = "LOG: Subject: shrew. Behaviour: digging. Purpose: unclear.",
    behaviour = "shrew",
    speed = 55,
    size = { w = 8, h = 6 },
    faction = "prey",
    health = { hp = 2 },
    -- käytöksen omat säädöt
    disturbRadius = 40,     -- näin lähellä oleva pelaaja häiritsee
    calmDownTime = 3,       -- sekuntia ennen kuin rauhoittuu
    sprite = {
        image = "assets/sprites/shrew.png",
        frameWidth = 12, frameHeight = 8,
        offsetX = -2, offsetY = -2,
        anims = {
            walk_left  = { "1-2", 1, 0.08 },
            walk_right = { "1-2", 2, 0.08 },
        },
    },
}
