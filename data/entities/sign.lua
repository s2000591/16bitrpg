-- Kyltti: E lukee (interact.text).
return {
    extends = "prop",
    displayName = "Sign",
    size = { w = 12, h = 12 },
    interact = { kind = "read", prompt = "Read", text = "..." },
    sprite = { image = "assets/sprites/sign.png" },
}
