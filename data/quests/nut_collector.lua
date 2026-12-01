return {
    title = "Squirrel business",
    giver = "Eetu",
    steps = {
        { text = "Collect 5 nuts (the forest squirrels drop them)", done = function(f) return f.get("item.nut", 0) >= 5 end },
        { text = "Give the nuts to Eetu", done = function(f) return f.get("eetu.got_nuts") end },
    },
}
