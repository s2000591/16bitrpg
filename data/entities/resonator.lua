-- Resonoiva kristalli: soi koskettaessa (interact.note = 1..5).
return {
    extends = "prop",
    displayName = "Resonating crystal",
    collider = { blocks = true },
    size = { w = 10, h = 10 },
    interact = { kind = "resonate", prompt = "Touch crystal", note = 1 },
    light = { radius = 26, color = { 0.6, 0.5, 1 } },
    sprite = { image = "assets/sprites/resonator.png", frameWidth = 10, frameHeight = 14, offsetY = -4,
        anims = { idle = { 1, 1, 1 }, lit = { 2, 1, 1 } } },
}
