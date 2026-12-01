-- Kyläläinen. Nimi, dialogi ja ulkonäkö annetaan kentässä tai Tiledissä:
-- { displayName = "Old Aino", interact = { dialogue = "aino" }, sprite = { image = ... } }
return {
    robotLabel = "SERVICE CLIENT",
    displayName = "Villager",
    behaviour = "villager",
    collider = { blocks = true },
    weight = true,
    speed = 22,
    size = { w = 10, h = 8 },
    faction = "villager",
    z = 1,
    homeRadius = 4,
    interact = { kind = "talk", prompt = "Talk", dialogue = "villager" },
    sprite = {
        image = "assets/sprites/villager1.png", frameWidth = 12, frameHeight = 16,
        offsetX = -1, offsetY = -8,
        anims = { walk_down = { "1-2", 1, 0.2 }, walk_left = { "1-2", 2, 0.2 },
                  walk_right = { "1-2", 3, 0.2 }, walk_up = { "1-2", 4, 0.2 } },
    },
}
