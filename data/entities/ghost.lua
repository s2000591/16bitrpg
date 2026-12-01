-- Kummitus: vanha opastushologrammi, joka toistaa rikkinäistä ohjelmaansa.
return {
    displayName = "Hologram",
    logText = "LOG: Subject: hologram (mine safety guide). Content: outdated.",
    behaviour = "ghost",
    collider = { ghost = true },
    weight = false,
    speed = 8,
    size = { w = 10, h = 10 },
    z = 2,
    faction = "hologram",
    lines = { "REMEMBER: DO NOT STAND IN THE BULLS' PATH.", "SAFETY IS EVERYONE'S RESPONSIBILITY.",
              "WELCOME TO SHIFT 4471.", "PLEASE REPORT TO THE DECONTAMINATION ZONE." },
    interact = { kind = "talk", prompt = "Talk to hologram", dialogue = "hologram" },
    light = { radius = 34, color = { 0.4, 0.9, 1 }, flicker = 0.15 },
    sprite = { image = "assets/sprites/ghost.png", frameWidth = 12, frameHeight = 16, offsetX = -1, offsetY = -6,
        anims = { idle = { "1-2", 1, 0.15 } } },
}
