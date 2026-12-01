-- Juustoluola: vanha käymiskellari, jonka homeet ja hiivat ovat rakentaneet
-- oman sivilisaationsa. Home leviää; lyö sitä hillitäksesi.
return {
    name = "Cheese cave",
    title = "THE CHEESE CAVE",
    map = { generator = "cave", wall = "cheese_wall", floor = "floor", fill = 0.45, floorVariants = { rubble = 0.02 } },
    darkness = 0.45,
    simulations = { { type = "spread", tile = "mold", into = { "floor", "rubble" }, period = 1.0, chance = 0.05, max = 700 } },
    spawns = {
        { prefab = "rat", count = 14, minDistance = 6, props = { displayName = "Cheese mouse", sprite = { tint = { 1, 0.95, 0.6 } } } },
        { prefab = "firefly", count = 5 },
    },
    onLoad = function(level)
        for _ = 1, 8 do
            local tx, ty = level:randomFloor(10)
            if tx then level.map:set(tx, ty, "mold") end
        end
    end,
}
