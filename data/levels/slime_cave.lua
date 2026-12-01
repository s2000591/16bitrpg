-- Limasieniverkosto (pimeä): järjestelmän reititysalgoritmi. Home leviää.
return {
    name = "Slime mould network",
    title = "THE SLIME MOULD NETWORK",
    map = { generator = "physarum", decay = 0.75, openRatio = 0.2, food = 8, width = 80, height = 50 },
    darkness = 0.8,
    simulations = { { type = "spread", tile = "mold", into = { "slime" }, period = 1.5, chance = 0.04, max = 500 } },
    spawns = {
        { prefab = "firefly", count = 14 },
        { prefab = "spider", count = 4, minDistance = 10 },
        { prefab = "rat", count = 6, minDistance = 8 },
    },
    onLoad = function(level)
        -- homeen alku muutamassa kohdassa
        for _ = 1, 6 do
            local tx, ty = level:randomFloor(12)
            if tx then level.map:set(tx, ty, "mold") end
        end
    end,
}
