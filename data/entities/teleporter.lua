-- Teleportti: E vie toiseen kenttään (interact.level).
return {
    extends = "prop",
    robotLabel = "TRANSIT PAD (NOMINAL)",
    displayName = "Teleporter",
    size = { w = 14, h = 14 },
    z = -1,
    interact = { kind = "teleport", level = "hub", prompt = "Teleport" },
    light = { radius = 30, color = { 0.4, 0.8, 1 }, flicker = 0.05 },
    sprite = { image = "assets/sprites/teleporter.png", frameWidth = 16, frameHeight = 16,
        offsetX = -1, offsetY = -1, anims = { idle = { "1-2", 1, 0.4 } } },
}
