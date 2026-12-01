-- Vanha kuulutusjärjestelmän kaiutin.
return {
    extends = "prop",
    displayName = "Loudspeaker",
    collider = { blocks = true },
    size = { w = 12, h = 10 },
    interact = { kind = "talk", prompt = "Inspect loudspeaker", dialogue = "loudspeaker" },
    sprite = { image = "assets/sprites/speaker.png", offsetX = -1, offsetY = -4 },
}
