-- Tulikärpänen: bioluminesenssi pimeissä kentissä.
return {
    robotLabel = "LIGHTING (BIOLOGICAL)",
    displayName = "Firefly",
    behaviour = "firefly",
    collider = { ghost = true },
    weight = false,
    flying = true,
    speed = 14,
    size = { w = 4, h = 4 },
    faction = "firefly",
    z = 3,
    light = { radius = 30, color = { 0.8, 1, 0.4 }, flicker = 0.2 },
    sprite = { image = "assets/sprites/firefly.png", frameWidth = 6, frameHeight = 6, offsetX = -1, offsetY = -1,
        anims = { idle = { "1-2", 1, 0.3 } } },
}
