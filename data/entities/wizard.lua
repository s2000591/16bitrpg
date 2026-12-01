-- "Velho": tuholaistorjuntarobotti, jonka persoonamoduuli on vaihdettu
-- arkiston fantasiahahmoon. Tuholaistappaja on sen "loitsu". Zappaa rotat
-- suorassa linjassa (kuten dungeonissa).
return {
    extends = "creature",
    robotLabel = "PEST CONTROL UNIT 3 (PERSONALITY: CORRUPT)",
    displayName = "Wizard",
    logText = "LOG: Subject: pest control unit. Personality module: 'WIZARD'. Not compliant.",
    behaviour = "wizard",
    speed = 30,
    size = { w = 10, h = 10 },
    faction = "wizard",
    health = { hp = 6 },
    zapRange = 80,
    zapCooldown = 1.0,
    lines = { "BEGONE, VERMIN!", "BY THE ARCANE ARTS!", "PEST LEVEL: UNACCEPTABLE.", "I AM THE WIZARD." },
    sprite = { image = "assets/sprites/dungeon/wizard.png", scale = 0.5, offsetX = -3, offsetY = -6 },
}
