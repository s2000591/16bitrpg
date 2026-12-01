-- Vanha kaivos (pimeä): kiskot, kuilut, malmitaskut, hämähäkit ja vanhat oppaat.
return {
    name = "Old mine",
    title = "THE OLD MINE",
    map = { generator = "mine", levels = 5, shafts = 3, ore = "ore_vein" },
    darkness = 0.92,
    spawns = {
        { prefab = "firefly", count = 8 },
        { prefab = "spider", count = 5, minDistance = 10 },
        { prefab = "ghost", count = 2, minDistance = 8, props = { interact = { dialogue = "mine_guide" }, displayName = "Mine safety guide" } },
        { prefab = "builder", count = 2, minDistance = 8 },
        { prefab = "bat", count = 5, minDistance = 6 },
        { prefab = "weapon_drill", count = 1, minDistance = 20 },
    },
}
