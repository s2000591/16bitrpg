-- Hylätty asema: WFC on oppinut huoneet ja käytävät esimerkistä.
-- Roskienkerääjä partioi; älä jää seisomaan.
return {
    name = "Derelict station",
    title = "THE DERELICT STATION",
    map = { generator = "wfc", sample = "rooms", floor = "metal_floor", wall = "metal_wall", width = 56, height = 36 },
    collectorFloor = "metal_floor",
    spawns = {
        { prefab = "garbage_collector", count = 1, minDistance = 12 },
        { prefab = "ghost", count = 2, minDistance = 8 },
        { prefab = "builder", count = 3, minDistance = 8 },
        { prefab = "rat", count = 6, minDistance = 8 },
    },
}
