-- Ohjelmoitava apurobotti: tekee, mitä ohjelmointipäätteellä käsketään.
return {
    displayName = "Helper bot",
    logText = "LOG: Subject: helper bot. Same series as me. Smaller. Obedient.",
    robotLabel = "SERVICE DRONE (MY SERIES)",
    behaviour = "programmable",
    collider = {},
    speed = 46,
    size = { w = 9, h = 8 },
    faction = "player",
    z = 1,
    health = { hp = 4 },
    program = { { when = "far_from_player", act = "follow" }, { when = "always", act = "wander" } },
    light = { radius = 24, color = { 1, 0.9, 0.6 } },
    sprite = {
        image = "assets/sprites/helperbot.png", frameWidth = 12, frameHeight = 12,
        offsetX = -1, offsetY = -3,
        anims = { walk_left = { "1-2", 1, 0.15 }, walk_right = { "1-2", 2, 0.15 } },
    },
}
