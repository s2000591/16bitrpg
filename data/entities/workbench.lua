-- Työpenkki: harkoista tehdään robotille työkaluja.
return {
    extends = "prop",
    displayName = "Workbench",
    collider = { blocks = true },
    size = { w = 14, h = 12 },
    interact = { kind = "dialogue", dialogue = "workbench", prompt = "Use workbench" },
    robotLabel = "FABRICATOR (MANUAL)",
    shape = { kind = "rect", color = { 0.55, 0.4, 0.25, 1 } },
}
