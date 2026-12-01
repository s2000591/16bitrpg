-- Veikko korjaa asioita, joita kukaan muu ei enää ymmärrä.
return {
    start = function(c)
        if c.flags.get("speaker.repaired") then return "after" end
        if c.quests.isActive("loudspeaker") then return "waiting" end
        return "hello"
    end,
    nodes = {
        hello = {
            text = "See that speaker on the pole? It used to play the {morrowsong}. Every morning, two hundred years. Then one morning: nothing. The chickens went mad after that.",
            options = {
                { text = "QUERY: CAUSE OF FAILURE?", next = "cause" },
                { text = "REPAIR TASK ACCEPTED.", next = "part", effect = function(c) c.quests.start("loudspeaker") end },
            },
        },
        cause = { text = "Cable, I'd bet. Something chewed it {underneath}. But the speaker itself is cracked too, and I can't make the little round parts. The {oldfolk} city is full of speakers.", next = "hello" },
        part = { text = "Find me one of those round speaker parts in the ruined city. Then fix it yourself, you've got the hands for it. Well. The hand." },
        waiting = { text = "Any luck in the city? The holograms there still talk, they say. Don't listen too long." },
        after = { text = "Hear that? Crackly, but it's the song. Maybe the world will remember its rhythm now." },
    },
}
