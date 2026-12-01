return {
    title = "Ratcatcher",
    giver = "Liisa",
    steps = {
        { text = "Get rid of 5 rats (anywhere)", done = function(f) return f.get("killed.rat", 0) >= 5 end },
        { text = "Tell Liisa", done = function(f) return f.get("liisa.rats_done") end },
    },
    reward = function(f) f.add("item.egg", 1) end,
}
