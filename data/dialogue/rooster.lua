-- Kukko: kanojen järjestäytynyt johtaja. Vallankumous ilman vastustajaa.
return {
    start = function(c)
        if c.flags.get("chickens.calm") then return "calm" end
        return "hello"
    end,
    nodes = {
        hello = {
            text = "BAWK. You. Machine. The {morrowsong} is gone. The morning does not start. We have organised. We are free. We do not know what to do with it.",
            options = {
                { text = "QUERY: WHICH SONG?", next = "song" },
                { text = "ASSISTANCE: OFFERED.", next = "help", effect = function(c) c.quests.start("morning_song") end },
                { text = "DANGER ZONE. LEAVING." },
            },
        },
        song = { text = "The morning song. Low, middle, high, middle, low. Everyone knows it. Everyone forgot it. BAWK.", next = "hello" },
        help = { text = "Play it. If your little beeper can reach that high. The crystals in the dark caves sing high notes, they say." },
        calm = { text = "...The morning has started. We will think about the revolution tomorrow. BAWK." },
    },
}
