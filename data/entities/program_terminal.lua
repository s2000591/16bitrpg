-- Ohjelmointipääte: kirjoita säännöt lähellä oleville apuroboteille.
return {
    extends = "prop",
    displayName = "Programming terminal",
    collider = { blocks = true },
    size = { w = 14, h = 14 },
    interact = { kind = "program", prompt = "Program helper bots" },
    robotLabel = "DRONE CONTROLLER",
    light = { radius = 26, color = { 1, 0.9, 0.4 } },
    sprite = { image = "assets/sprites/terminal.png", frameWidth = 14, frameHeight = 14, tint = { 1, 0.9, 0.5 },
        anims = { idle = { "1-2", 1, 0.5 } } },
}
