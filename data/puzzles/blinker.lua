-- Harjoitus: vilkkuja. Life-säännöllä kolmen solun vaakarivi kääntyy pystyyn.
return {
    title = "TRAINING: BLINKER",
    rule = "B3/S23",
    size = 7,
    steps = 1,
    maxCells = 3,
    targets = { { 3, 2 }, { 3, 3 }, { 3, 4 } },
    forbidden = { { 2, 3 }, { 4, 3 } },
    hint = "Three cells. After one step they must stand upright.",
    solution = { { 2, 3 }, { 3, 3 }, { 4, 3 } },   -- testit tarkistavat, että ratkaisu toimii
}
