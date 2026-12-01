-- Malmi: minotaurin kaivama, kaivoksen suonista, skarabeen palloista.
-- Viedään jalostamoon, josta tulee harkkoja.
return {
    extends = "prop",
    displayName = "ore",
    size = { w = 8, h = 7 },
    vel = { x = 0, y = 0 },          -- liukuhihnat kuljettavat
    tags = { ore = true },
    pickup = { item = "ore", name = "ore" },
    sprite = { image = "assets/sprites/ore.png" },
}
