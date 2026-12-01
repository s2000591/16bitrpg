-- Hologrammit toistavat vanhoja ohjeitaan. Vastaukset ovat 300 vuotta vanhoja.
return {
    start = "hello",
    nodes = {
        hello = {
            text = function(c) return (c.npc and c.npc.lines and c.npc.lines[1] or "WELCOME.") .. " HOW MAY THIS GUIDE ASSIST YOU, WORKER?" end,
            options = {
                { text = "QUERY: CURRENT YEAR?", next = "year" },
                { text = "QUERY: WHERE IS EVERYONE?", next = "everyone" },
                { text = "ACKNOWLEDGED." },
            },
        },
        year = { text = "THE CURRENT YEAR IS 512. SHIFT 4471 BEGINS IN: -287 YEARS. PLEASE HURRY.", next = "hello" },
        everyone = { text = "ALL PERSONNEL ARE AT THEIR STATIONS. ALL STATIONS ARE NOMINAL. THIS MESSAGE HAS BEEN REPEATED 104,935 TIMES.", next = "hello" },
    },
}
