-- Vanha Aino: näki "sonninpään" aavikon reunalla ensimmäistä kertaa elämässään.
return {
    start = function(c)
        if c.quests.isDone("bull_head") then return "after" end
        if c.flags.get("minotaur.found_ore") then return "report" end
        if c.quests.isActive("bull_head") then return "waiting" end
        return "hello"
    end,
    nodes = {
        hello = {
            text = "Oh! A talking box. Listen, box: I saw the {bullhead} outside the desert edge yesterday. Eighty years I've lived here and never once has it come out.",
            options = {
                { text = "QUERY: BULL HEAD?", next = "what" },
                { text = "QUERY: {BULLHEAD}?", next = "what", cond = function(c) return require("engine.language").known("bullhead") end },
                { text = "ACKNOWLEDGED. WILL INVESTIGATE.", next = "thanks", effect = function(c) c.quests.start("bull_head") end },
                { text = "WORK UNFINISHED. LATER.", },
            },
        },
        what = {
            text = "Big. Horns. Lives in the old {mazehold} past the fields. Some say it dug the maze itself. Grandmother said the {oldfolk} could whistle to it, like to a sheepdog.",
            options = {
                { text = "ACKNOWLEDGED. WILL INVESTIGATE.", next = "thanks", effect = function(c) c.quests.start("bull_head") end },
                { text = "DANGER ZONE. LEAVING." },
            },
        },
        thanks = { text = "Bless your little lamp. The maze is through the hub, they say. Whatever a hub is." },
        waiting = { text = "Have you seen it yet? Be careful. Don't stand in front of it." },
        report = {
            text = "You're back! And the {bullhead}?",
            options = {
                { text = "SUBJECT RELOCATED TO ORE VEIN. SUBJECT: DIGGING. STATUS: CONTENT.", next = "done",
                  effect = function(c) c.flags.set("aino.reported") end },
            },
        },
        done = { text = "Content? Ha! Then it was just hungry for rocks all along. Take these nuts, box. They're good." },
        after = { text = "The fields are quiet again. Grandmother was right about the whistling." },
    },
}
