-- Malmikouru jalostamossa: E pudottaa kaiken kerätyn malmin liukuhihnalle.
return {
    extends = "prop",
    displayName = "Ore chute",
    collider = { blocks = true },
    size = { w = 14, h = 14 },
    interact = { kind = "deposit", prompt = "Deposit ore" },
    robotLabel = "ORE INTAKE 2",
    sprite = { image = "assets/sprites/console.png", frameWidth = 14, frameHeight = 14, tint = { 1, 0.8, 0.5 },
        anims = { idle = { 1, 1, 1 } } },
}
