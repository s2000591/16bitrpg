-- Kuonaolento: jalostamon jätteestä syntynyt kuuma möykky. Hidas, polttaa,
-- jättää kuumaa kuonaa jälkeensä. Kuollessaan siitä jää malmia.
return {
    extends = "creature",
    displayName = "Slag blob",
    logText = "LOG: Subject: slag (animate). Origin: smelter waste. Temperature: high.",
    robotLabel = "WASTE PRODUCT (MOBILE?)",
    behaviour = "slag_blob",
    speed = 16,
    size = { w = 12, h = 9 },
    faction = "slag",
    fireproof = true,
    health = { hp = 6 },
    contactDamage = { amount = 1, knockback = 120, active = true },
    drops = { "ore" },
    light = { radius = 30, color = { 1, 0.5, 0.2 }, flicker = 0.1 },
    sprite = {
        image = "assets/sprites/slag.png", frameWidth = 14, frameHeight = 12,
        offsetX = -1, offsetY = -3,
        anims = { walk_left = { "1-2", 1, 0.4 }, walk_right = { "1-2", 2, 0.4 } },
    },
}
