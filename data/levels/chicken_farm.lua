-- Kanatila: kanat ovat järjestäytyneet. Kukko puhuu. Aamulaulu 1-3-5-3-1
-- rauhoittaa ne (tarvitsee sävelet 4-5).
return {
    name = "Chicken farm",
    title = "THE CHICKEN REVOLUTION",
    music = { bpm = 140, scale = "harmonic", root = 110 },   -- goa
    map = { generator = "village", houses = 2, fields = 4, chickens = 20, cows = 2, width = 60, height = 42,
            residents = { { name = "Farmer Pekka", dialogue = "villager", sprite = 5 } } },
    spawns = {
        { prefab = "chicken", count = 16, minDistance = 8, on = { "grass", "crops" } },
        { prefab = "rooster", count = 1, minDistance = 6, on = { "grass" } },
    },
    onLoad = function(level)
        if not level.flags.get("chickens.calm") then level.flags.set("chickens.revolt", true) end
        local ANTHEM = "1,3,5,3,1"
        level.events.on("melody_played", function(notes)
            local tail = {}
            for i = math.max(1, #notes - 4), #notes do table.insert(tail, notes[i]) end
            if table.concat(tail, ",") == ANTHEM then
                level.flags.set("chickens.calm")
                level.flags.set("chickens.revolt", false)
                level:message("The chickens remember the morning song.", 4)
            end
        end)
    end,
}
