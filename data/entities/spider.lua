-- Hämähäkki: jalostettu silkkiä varten (kaapelien eristeet, luolien tuet).
-- Ampuu verkkoa, joka hidastaa.
return {
    extends = "creature",
    robotLabel = "SILK PRODUCTION UNIT",
    displayName = "Spider",
    logText = "LOG: Subject: spider. Program: silk production. Output: excessive.",
    behaviour = "spider",
    speed = 30,
    size = { w = 9, h = 7 },
    faction = "spider",
    health = { hp = 3 },
    range = 90,
    shootCooldown = 2.2,
    sprite = {
        image = "assets/sprites/spider.png", frameWidth = 12, frameHeight = 10,
        offsetX = -1, offsetY = -2,
        anims = { walk_left = { "1-2", 1, 0.15 }, walk_right = { "1-2", 2, 0.15 } },
    },
}
