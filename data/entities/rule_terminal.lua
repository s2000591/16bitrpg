-- Säännönvalitsin: vaihtaa kentän soluautomaatin säännön (elävä labyrintti).
return {
    extends = "prop",
    displayName = "Rule selector",
    collider = { blocks = true },
    size = { w = 14, h = 14 },
    interact = { kind = "dialogue", dialogue = "rule_terminal", prompt = "Change the rule" },
    robotLabel = "GROWTH CONTROLLER",
    light = { radius = 26, color = { 0.4, 1, 0.6 } },
    sprite = { image = "assets/sprites/terminal.png", frameWidth = 14, frameHeight = 14,
        anims = { idle = { "1-2", 1, 0.5 } } },
}
