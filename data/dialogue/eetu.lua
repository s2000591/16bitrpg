return {
    start = function(c)
        if c.quests.isDone("nut_collector") then return "after" end
        if c.quests.isActive("nut_collector") then
            return c.flags.get("item.nut", 0) >= 5 and "give" or "waiting"
        end
        return "hello"
    end,
    nodes = {
        hello = {
            text = "Do you know flying squirrels hide nuts and then FORGET them? That's how the forest grows! I want to plant my own forest. I need five nuts.",
            options = {
                { text = "NUT ACQUISITION: ACCEPTED.", effect = function(c) c.quests.start("nut_collector") end, next = "yay" },
                { text = "QUERY: PURPOSE OF FOREST?", next = "why" },
            },
        },
        why = { text = "Trees! Shade! Squirrels! Do robots not like trees?", next = "hello" },
        yay = { text = "Yay! The squirrels live in the forest. Grab the nuts before they turn into trees." },
        waiting = { text = "Five nuts! Squirrels drop them when they land." },
        give = {
            text = "You found them! Can I have them?",
            options = { { text = "TRANSFER: 5 NUTS.", effect = function(c) c.quests.take("nut", 5); c.flags.set("eetu.got_nuts") end, next = "thanks" } },
        },
        thanks = { text = "Thank you, robot! My forest will be enormous. You can visit it in a hundred years." },
        after = { text = "I planted them all in a row. Mum says that's a hedge, not a forest." },
    },
}
