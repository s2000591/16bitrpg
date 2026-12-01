-- Geenipankki (jääkenttä): jäätynyt arkisto kaikista bio-ohjelmista sulaa.
-- Jää on liukasta, lumi hidastaa. Hylätyt prototyypit juoksentelevat.
return {
    name = "Gene bank",
    title = "THE GENE BANK (THAWING)",
    map = { generator = "cave", wall = "glass", floor = "ice", fill = 0.44, iterations = 5,
            floorVariants = { snow = 0.25 } },
    -- osa jääseinistä on jäätyneitä näytteitä
    onLoad = function(level)
        local map = level.map
        for ty = 1, map.height - 2 do
            for tx = 1, map.width - 2 do
                if map:is(tx, ty, "glass") and level.rng:random() < 0.06 then map:set(tx, ty, "frozen") end
            end
        end
    end,
    spawns = {
        { prefab = "hare6", count = 5, minDistance = 8 },
        { prefab = "prototype_chicken", count = 5, minDistance = 8 },
        { prefab = "ghost", count = 2, minDistance = 8, props = { lines = {
            "SPECIMEN C-12 HAS BEEN REJECTED. REASON: OPINIONS.", "KEEP DOORS CLOSED. TEMPERATURE: RISING.",
            "ARCHIVE INTEGRITY: 31%.", "THIS VAULT CONTAINS EVERY BIO-PROGRAM EVER WRITTEN." } } },
    },
}
