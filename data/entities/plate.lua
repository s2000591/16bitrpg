-- Painelaatta: päällä, kun sen päällä on olento tai laatikko.
return {
    collider = {},
    weight = false,
    size = { w = 14, h = 14 },
    plate = { channel = "plate" },
    z = -1,
    sprite = { image = "assets/sprites/plate.png", frameWidth = 14, frameHeight = 14,
        anims = { off = { 1, 1, 1 }, on = { 2, 1, 1 } } },
}
