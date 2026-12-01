-- Liito-orava: metsitysohjelma. Liitää seinien yli, piilottaa pähkinöitä ja
-- unohtaa suurimman osan, joten niistä kasvaa puita.
return {
    extends = "creature",
    robotLabel = "REFORESTATION UNIT",
    displayName = "Flying squirrel",
    logText = "LOG: Subject: flying squirrel. Program: reforestation. Memory: poor.",
    behaviour = "flying_squirrel",
    speed = 50,
    glideSpeed = 110,
    size = { w = 8, h = 8 },
    faction = "prey",
    health = { hp = 2 },
    nutChance = 0.4,
    sprite = {
        image = "assets/sprites/dungeon/squirrel_sheet.png", frameWidth = 32, frameHeight = 32,
        scale = 0.5, offsetX = -4, offsetY = -6,
        anims = { walk_left = { 1, 1, 1 }, walk_right = { 1, 2, 1 },
                  glide_left = { 2, 1, 1 }, glide_right = { 2, 2, 1 } },
    },
}
