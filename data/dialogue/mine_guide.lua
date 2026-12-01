-- Kaivosaseman turvaopas (labyrintin keskushuone): kertoo minotaurien ohjauskoodit.
return {
    start = "hello",
    nodes = {
        hello = {
            text = "MINE SAFETY GUIDE. REMEMBER: DO NOT STAND IN THE BULLS' PATH. HOW MAY THIS GUIDE ASSIST YOU?",
            options = {
                { text = "QUERY: BULL CONTROL?", next = "codes" },
                { text = "QUERY: PURPOSE OF BULLS?", next = "purpose" },
                { text = "ACKNOWLEDGED." },
            },
        },
        codes = {
            text = "MINING BULLS RESPOND TO TONE CODES. HALT: LOW, LOW, MIDDLE (1-1-2). FOLLOW: HIGH, MIDDLE, LOW (3-2-1). WORKERS WITHOUT A WHISTLE MAY USE ANY WARNING BUZZER.",
            effect = function(c) c.flags.set("minotaur.codes_known") end,
            next = "ore",
        },
        ore = { text = "BULLS DIG TOWARDS ORE. THIS MINE IS EXHAUSTED. PLEASE LEAD BULLS TO THE NEW VEIN (SURVEY MAP 7, PURPLE CRYSTALS).", next = "hello" },
        purpose = { text = "MINING BULLS ARE LIVING TUNNEL BORERS. THEIR DIGGING RULE IS SIMPLE: DIG TOWARDS ORE. IF NO ORE, KEEP DIGGING. HAVE A SAFE SHIFT.", next = "hello" },
    },
}
