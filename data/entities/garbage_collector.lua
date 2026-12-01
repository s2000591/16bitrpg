-- Roskienkerääjä (kuin Pythonin roskienkeruu): kerää asiat, joihin kukaan
-- ei enää viittaa. Ei saalistaja eikä pahis. Jos robotti seisoo liian kauan
-- paikallaan, siitä tulee "viittaamaton objekti".
return {
    extends = "creature",
    robotLabel = "SANITATION SYSTEM (ACTIVE)",
    displayName = "Garbage collector",
    logText = "LOG: Subject: garbage collector. Collects unreferenced objects. Do not idle.",
    behaviour = "garbage_collector",
    speed = 22,
    size = { w = 18, h = 12 },
    faction = "collector",
    health = { hp = 40 },
    idleThreshold = 5,
    sprite = {
        image = "assets/sprites/collector.png", frameWidth = 24, frameHeight = 20,
        offsetX = -3, offsetY = -8,
        anims = { walk_left = { "1-2", 1, 0.3 }, walk_right = { "1-2", 2, 0.3 } },
    },
}
