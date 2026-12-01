-- Ravintoverkko-niitty: rotat lisääntyvät, käärmeet ja pöllöt syövät niitä,
-- nälkäiset saalistajat kuolevat. Populaatiot heilahtelevat. G näyttää
-- käyrän, T kiihdyttää aikaa. Mitä tapahtuu, jos robotti häätää pöllöt?
return {
    name = "Food web meadow",
    title = "THE FOOD WEB (G: GRAPH, T: TIME x8)",
    map = { generator = "forest", density = 0.35, clearing = 0.45, river = false, paths = 2 },
    music = { bpm = 104, scale = "pentatonic", root = 131 },
    spawns = {
        { prefab = "rat", count = 14, minDistance = 4, props = { breeds = { every = 6, chance = 0.5, cap = 45, partner = 50 } } },
        { prefab = "snake", count = 4, minDistance = 10, props = {
            hunger = { max = 35, eats = { "rat", "shrew" } }, breeds = { every = 14, chance = 0.4, cap = 12, partner = 90 } } },
        { prefab = "owl", count = 2, minDistance = 12 },
        { prefab = "shrew", count = 6, minDistance = 6, props = { breeds = { every = 10, chance = 0.3, cap = 15, partner = 50 } } },
    },
    onLoad = function(level) level.showGraph = true end,
}
