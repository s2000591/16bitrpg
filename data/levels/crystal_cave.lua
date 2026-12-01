-- Kristalliluola (pimeä): resonoivat kristallit soivat. Soita ne
-- korkeuden mukaan järjestyksessä (1-2-3-4-5), niin summeri oppii sävelet 4-5.
return {
    name = "Crystal cave",
    title = "THE CRYSTAL CAVE",
    map = { generator = "crystal", seeds = 8, particles = 350 },
    darkness = 0.9,
    spawns = {
        { prefab = "firefly", count = 10, minDistance = 4 },
        { prefab = "resonator", count = 1, minDistance = 6, props = { interact = { note = 1 } } },
        { prefab = "resonator", count = 1, minDistance = 10, props = { interact = { note = 2 } } },
        { prefab = "resonator", count = 1, minDistance = 14, props = { interact = { note = 3 } } },
        { prefab = "resonator", count = 1, minDistance = 18, props = { interact = { note = 4 } } },
        { prefab = "resonator", count = 1, minDistance = 22, props = { interact = { note = 5 } } },
        { prefab = "spider", count = 3, minDistance = 12 },
        { prefab = "bat", count = 4, minDistance = 8 },
        { prefab = "weapon_sonic", count = 1, minDistance = 25 },
        { prefab = "terminal", count = 1, minDistance = 10, props = { interact = { puzzle = "replicator", channel = "crystal_terminal" } } },
    },
    onLoad = function(level)
        local played = {}
        level.events.on("crystal_rang", function(e, note)
            table.insert(played, note)
            if #played > 5 then table.remove(played, 1) end
            if table.concat(played, ",") == "1,2,3,4,5" and level.flags.get("robot.notes", 3) < 5 then
                level.flags.set("robot.notes", 5)
                level:message("BUZZER UPGRADE: NOTES 4-5 LEARNED FROM THE CRYSTALS.", 5)
            end
        end)
        level:message("The crystals hum. Lowest to highest...", 4)
    end,
}
