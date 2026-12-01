-- Vipu: E kääntää, kytkee kanavan (lever.channel).
return {
    extends = "prop",
    displayName = "Lever",
    size = { w = 12, h = 12 },
    lever = { channel = "lever", on = false },
    interact = { kind = "lever", prompt = "Pull lever" },
    sprite = { image = "assets/sprites/lever.png", frameWidth = 12, frameHeight = 12,
        anims = { off = { 1, 1, 1 }, on = { 2, 1, 1 } } },
}
