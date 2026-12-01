-- Kenno: mehiläiset puolustavat. Vahaseinät voi rikkoa (mehiläiset suuttuvat).
return {
    name = "Hive",
    title = "THE HIVE",
    music = { bpm = 128, scale = "pentatonic", root = 165 },
    map = { generator = "honeycomb", cellSize = 4.6, honey = 0.25 },
    spawns = { { prefab = "bee", count = 25, minDistance = 6 } },
}
