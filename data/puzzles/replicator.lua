-- Replikaattori: sääntö B1357/S1357 monistaa minkä tahansa kuvion.
return {
    title = "CRYSTAL GROWTH CHAMBER",
    rule = "B1357/S1357",
    size = 11,
    steps = 4,
    maxCells = 1,
    targets = { { 1, 1 }, { 9, 1 }, { 1, 9 }, { 9, 9 } },
    hint = "One seed. The rule copies everything. Make it reach the four corners.",
    solution = { { 5, 5 } },
}
