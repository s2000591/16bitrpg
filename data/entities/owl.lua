-- Pöllö: ravintoverkon huippu. Lentää, saalistaa rottia ja käärmeitä.
return {
    displayName = "Owl",
    logText = "LOG: Subject: owl. Predator. Rats: concerned.",
    robotLabel = "PEST CONTROL (BIOLOGICAL)",
    behaviour = "owl",
    collider = { ghost = true },
    weight = false,
    flying = true,
    speed = 50,
    size = { w = 10, h = 10 },
    faction = "owl",
    health = { hp = 3 },
    z = 3,
    hunger = { max = 45, eats = { "rat", "snake" } },
    breeds = { every = 20, chance = 0.3, cap = 5, partner = 120 },
    sprite = { image = "assets/sprites/owl.png", frameWidth = 14, frameHeight = 14, offsetX = -2, offsetY = -3,
        anims = { idle = { 1, 1, 1 }, walk = { "1-2", 1, 0.15 } } },
}
