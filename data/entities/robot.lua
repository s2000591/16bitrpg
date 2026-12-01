-- Pelaaja: pieni, tunnollinen työrobotti.
return {
    displayName = "Work robot",
    player = true,
    speed = 70,
    size = { w = 10, h = 10 },
    collider = {},
    faction = "player",
    z = 1,
    health = { hp = 5, invulnTime = 1.0 },
    attack = { hitbox = "slash", reach = 11, cooldown = 0.35 },
    light = { radius = 72, color = { 1, 0.95, 0.8 } },   -- lamppu pimeissä kentissä
    sprite = {
        image = "assets/sprites/robot.png",
        frameWidth = 16, frameHeight = 16,
        offsetX = -3, offsetY = -6,
        anims = {
            walk_down  = { "1-2", 1, 0.15 },
            walk_left  = { "1-2", 2, 0.15 },
            walk_right = { "1-2", 3, 0.15 },
            walk_up    = { "1-2", 4, 0.15 },
        },
    },
}
