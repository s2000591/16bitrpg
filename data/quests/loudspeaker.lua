-- Kylän vanha kaiutin: ennen se soitti kansallislaulua joka aamu.
return {
    title = "The loudspeaker",
    giver = "Veikko",
    steps = {
        { text = "Find a speaker part in the ruined city", done = function(f) return f.get("item.part", 0) >= 1 end },
        { text = "Repair the loudspeaker in the village square", done = function(f) return f.get("speaker.repaired") end },
    },
}
