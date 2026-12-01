return {
    start = function(c)
        if c.quests.isDone("ratcatcher") then return "after" end
        if c.quests.isActive("ratcatcher") then
            return c.flags.get("killed.rat", 0) >= 5 and "done" or "waiting"
        end
        return "hello"
    end,
    nodes = {
        hello = {
            text = "Rats in the grain again. They came on the {skybarges}, my mother said. Nobody's ships, nobody's rats.",
            options = {
                { text = "PEST CONTROL: AVAILABLE.", next = "deal", effect = function(c) c.quests.start("ratcatcher") end },
                { text = "QUERY: SUPPLY SHIPS?", next = "ships" },
                { text = "WORK UNFINISHED." },
            },
        },
        ships = { text = "{skybarges}. Big metal things that used to come from the sky. They stopped before I was born. The {temples} are made of them, you know. Or so the priest says.", next = "hello" },
        deal = { text = "Five rats, and I'll give you an egg. Don't ask what you'd do with an egg." },
        waiting = { text = "Still rats in the grain. Five, I said." },
        done = {
            text = "Five! You're better than that wizard. He just shouts at them.",
            options = { { text = "ACKNOWLEDGED.", effect = function(c) c.flags.set("liisa.rats_done") end } },
        },
        after = { text = "The grain is safe. For now. They always come back." },
    },
}
