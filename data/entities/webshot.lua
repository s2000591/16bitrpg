-- Hämähäkin verkko: hidastaa osuessaan.
return {
    collider = { },
    weight = false,
    size = { w = 6, h = 6 },
    speed = 110,
    vel = { x = 0, y = 0 },
    lifetime = 2.5,
    faction = "spider",
    behaviour = "projectile",
    slowOnHit = 2.5,
    z = 5,
    sprite = { image = "assets/sprites/webshot.png" },
}
