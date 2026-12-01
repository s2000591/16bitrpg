-- Ovi: auki, kun door.requires-kanavat ovat päällä (mode "all" tai "any").
return {
    displayName = "Door",
    collider = { blocks = true },
    weight = false,
    size = { w = 16, h = 16 },
    door = { requires = { "door" }, mode = "all" },
    z = 1,
    sprite = { image = "assets/sprites/door.png", frameWidth = 16, frameHeight = 16,
        anims = { closed = { 1, 1, 1 }, open = { 2, 1, 1 } } },
}
