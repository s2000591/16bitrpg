-- Skarabeen malmipallo: työnnettävä; rikki lyötynä siitä tulee malmia.
return {
    displayName = "Ore ball",
    collider = { blocks = true },
    pushable = true,
    size = { w = 10, h = 10 },
    faction = "object",
    health = { hp = 2 },
    drops = { "ore", "ore" },
    deathEffect = "dust",
    z = 1,
    sprite = { image = "assets/sprites/ore_ball.png" },
}
