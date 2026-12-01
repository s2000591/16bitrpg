-- Kommenttihologrammi koodiarkeologiassa: lukee "dokumentaatiota" ääneen.
return {
    start = "read",
    nodes = {
        read = {
            speaker = "DOCUMENTATION FRAGMENT",
            text = function(c)
                local line = c.npc and c.npc.lines and c.npc.lines[1] or "..."
                return "THE ANCIENT ONES WROTE: \"" .. line .. "\""
            end,
            options = {
                { text = "QUERY: MEANING?", next = "meaning" },
                { text = "ARCHIVED." },
            },
        },
        meaning = { speaker = "DOCUMENTATION FRAGMENT", text = "MEANING LOST. LANGUAGE: FINNISH (EXTINCT?). AUTHOR: UNKNOWN HUMAN AND UNKNOWN MACHINE. THEY SEEM TO HAVE WORKED TOGETHER." },
    },
}
