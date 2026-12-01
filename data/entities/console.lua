-- Melodiakonsoli: soita oikea koodi summerilla, niin kanava kytkeytyy.
return {
    extends = "prop",
    displayName = "Control console",
    collider = { blocks = true },
    size = { w = 14, h = 14 },
    interact = { kind = "melody", prompt = "Use console", code = { 1, 2, 3 }, channel = "console" },
    sprite = { image = "assets/sprites/console.png", frameWidth = 14, frameHeight = 14,
        anims = { idle = { 1, 1, 1 }, on = { 2, 1, 1 } } },
}
