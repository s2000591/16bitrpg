return {
    start = "hello",
    nodes = {
        hello = {
            text = function(c)
                local lines = {
                    "Nice day. They're all nice days, really.",
                    "{Tinmen} used to work the fields, my grandad said. Then they went funny.",
                    "Don't go into the {mazehold}. Nobody goes into the {mazehold}.",
                    "The wizard? He's harmless. Mostly.",
                }
                return lines[(c.npc and #c.npc.displayName or 1) % #lines + 1]
            end,
        },
    },
}
