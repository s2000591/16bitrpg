-- Muurahaispesä: muurahaiset tekevät feromonipolkuja ruoan ja pesän välille.
-- Robotti jättää ruokahajua (violetti), joten muurahaiset seuraavat sitä.
return {
    name = "Ant nest",
    title = "THE ANT NEST (THE SYSTEM'S COMPUTER)",
    map = { generator = "ant_nest", ants = 30 },
    simulations = { { type = "pheromones", fields = { "home", "food" }, decay = 0.96, playerScent = true } },
    spawns = { { prefab = "snake", count = 1, minDistance = 20 } },
}
