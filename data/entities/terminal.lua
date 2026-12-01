-- Soluautomaattipääte: ratkaise puzzle (data/puzzles/<interact.puzzle>.lua).
return {
    extends = "prop",
    displayName = "Automaton terminal",
    collider = { blocks = true },
    size = { w = 14, h = 14 },
    interact = { kind = "automaton", prompt = "Use terminal", puzzle = "blinker", channel = "terminal" },
    light = { radius = 22, color = { 0.4, 1, 0.6 } },
    sprite = { image = "assets/sprites/terminal.png", frameWidth = 14, frameHeight = 14,
        anims = { idle = { "1-2", 1, 0.5 }, on = { 2, 1, 1 } } },
}
