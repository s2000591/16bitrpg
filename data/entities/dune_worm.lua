-- Dyynimato: liikkuu hiekan alla näkymättömänä ja tuntee tärinän. Jos
-- robotti liikkuu, mato tulee kohti ja nousee pintaan puremaan. Paikallaan
-- seisova robotti on sille näkymätön.
return {
    extends = "creature",
    displayName = "Dune worm",
    logText = "LOG: Subject: dune worm. Senses vibration. Countermeasure: stand still.",
    robotLabel = "IRRIGATION BORER (UNSUPERVISED)",
    behaviour = "dune_worm",
    speed = 40,
    size = { w = 12, h = 10 },
    faction = "worm",
    health = { hp = 8 },
    contactDamage = { amount = 1, knockback = 160, active = false },
    collider = { ghost = true },
    hidden = true,
    sprite = {
        image = "assets/sprites/worm.png", frameWidth = 16, frameHeight = 14,
        offsetX = -2, offsetY = -4,
        anims = { walk_left = { "1-2", 1, 0.2 }, walk_right = { "1-2", 2, 0.2 } },
    },
}
