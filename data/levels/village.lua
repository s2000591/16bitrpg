-- Kylä: maaseudun koalitio. Asukkailla on tehtäviä.
return {
    name = "Village",
    title = "THE VILLAGE",
    music = { bpm = 100, scale = "lydian", root = 131 },
    map = {
        generator = "village",
        residents = {
            { name = "Old Aino", dialogue = "aino", sprite = 2 },
            { name = "Liisa", dialogue = "liisa", sprite = 1 },
            { name = "Veikko", dialogue = "veikko", sprite = 3 },
            { name = "Eetu", dialogue = "eetu", sprite = 4 },
            { name = "Pekka", dialogue = "villager", sprite = 5 },
            { name = "Marja", dialogue = "villager", sprite = 1 },
        },
    },
    spawns = {
        { prefab = "wizard", count = 1, minDistance = 10 },
        { prefab = "rat", count = 6, minDistance = 10, on = { "crops", "grass" } },
    },
}
