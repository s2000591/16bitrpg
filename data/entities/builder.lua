-- Rakentaja: järjestelmän uusin bioratkaisu päästäisiä vastaan. Korjaa
-- kaivettuja seiniä (rubble -> seinä). Rytmi on hukassa, joten se korjaa
-- myös sinne, minne ei pitäisi.
return {
    extends = "creature",
    robotLabel = "MAINTENANCE DRONE (SCHEDULE LOST)",
    displayName = "Builder",
    logText = "LOG: Subject: builder. Function: wall repair. Schedule: lost.",
    behaviour = "builder",
    speed = 28,
    size = { w = 10, h = 8 },
    faction = "builder",
    health = { hp = 4 },
    repairTime = 1.5,
    searchRadius = 6,
    sprite = {
        image = "assets/sprites/builder.png", frameWidth = 12, frameHeight = 12,
        offsetX = -1, offsetY = -4,
        anims = { walk_left = { "1-2", 1, 0.2 }, walk_right = { "1-2", 2, 0.2 } },
    },
}
