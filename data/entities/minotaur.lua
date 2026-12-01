-- Minotauri: elävä tunnelinporauseläin. Labyrintti on sen sivutuote.
return {
    extends = "creature",
    robotLabel = "MINING UNIT B-7 (SERVICE OVERDUE 287 Y)",
    displayName = "Minotaur",
    logText = "LOG: Subject: unknown. Large. Horned. Classification pending.",
    behaviour = "minotaur",
    speed = 35,
    size = { w = 14, h = 12 },
    faction = "beast",
    health = { hp = 30 },
    contactDamage = { amount = 1, knockback = 180, active = false },
    -- käytöksen omat säädöt
    sightRange = 140,       -- kuinka kaukaa näkee saaliin
    chargeSpeed = 160,
    chargeTime = 2.0,       -- maksimikesto
    windupTime = 0.5,       -- valmistautuminen ennen ryntäystä
    stunTime = 2.0,
    patrolRadius = 10,      -- ruutuina
    sprite = {
        image = "assets/sprites/minotaur.png",
        frameWidth = 24, frameHeight = 24,
        offsetX = -5, offsetY = -12,
        anims = {
            walk_left     = { "1-2", 1, 0.25 },
            walk_right    = { "1-2", 2, 0.25 },
            charge_left   = { "1-2", 1, 0.08 },
            charge_right  = { "1-2", 2, 0.08 },
            windup_left   = { 3, 1, 1 },
            windup_right  = { 3, 2, 1 },
            stunned_left  = { 4, 1, 1 },
            stunned_right = { 4, 2, 1 },
        },
    },
}
