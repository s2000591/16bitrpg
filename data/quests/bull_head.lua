-- Tarinan ensimmäinen viipale (STORY.md): "bull head" on nähty aavikon reunalla.
return {
    title = "The bull head",
    giver = "Old Aino",
    steps = {
        { text = "Find the bull head (Minotaur labyrinth)", done = function(f) return f.get("seen.minotaur") end },
        { text = "Find out how the bulls were controlled", done = function(f) return f.get("minotaur.codes_known") end },
        { text = "Lead the minotaur to an ore vein (buzzer: 3-2-1)", done = function(f) return f.get("minotaur.found_ore") end },
        { text = "Report to Old Aino", done = function(f) return f.get("aino.reported") end },
    },
    reward = function(f) f.add("item.nut", 3) end,
}
