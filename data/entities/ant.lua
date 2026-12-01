-- Muurahainen: seuraa feromonipolkuja (kentän pheromones-simulaatio).
-- Hakee ruokaa ja tuo sen pesään.
return {
    extends = "creature",
    robotLabel = "COMPUTE NODE",
    displayName = "Ant",
    logText = "LOG: Subject: ant. Part of system computer. Processing: food.",
    behaviour = "ant",
    speed = 38,
    size = { w = 5, h = 4 },
    faction = "ant",
    health = { hp = 1 },
    deathEffect = false,
    sprite = {
        image = "assets/sprites/ant.png", frameWidth = 8, frameHeight = 6,
        offsetX = -1, offsetY = -1,
        anims = { walk_left = { "1-2", 1, 0.08 }, walk_right = { "1-2", 2, 0.08 } },
    },
}
