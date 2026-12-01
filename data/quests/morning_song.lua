-- Kanat menettivät rytminsä, kun kaiutin vaikeni. Aamulaulu palauttaa sen.
return {
    title = "The morning song",
    giver = "The Rooster",
    steps = {
        { text = "Learn notes 4 and 5 (crystal cave)", done = function(f) return f.get("robot.notes", 3) >= 5 end },
        { text = "Play the anthem 1-3-5-3-1 near the chickens", done = function(f) return f.get("chickens.calm") end },
    },
    reward = function(f) f.add("item.egg", 3) end,
}
