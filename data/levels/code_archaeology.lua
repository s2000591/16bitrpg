-- Koodiarkeologia: tämän pelin lähdekoodi kerroksina. Ylhäällä uusimmat
-- tiedostot, syvällä kirjastot. Kommentit ovat hologrammeja. Pora kaivaa
-- koodin läpi (pora odottaa aloituspaikalla).
local codebase = require("engine.generators.codebase")

return {
    name = "Code archaeology",
    title = "CODE ARCHAEOLOGY: 800 YEARS OF LAYERS",
    map = { generator = "codebase" },
    darkness = 0.35,
    music = { bpm = 80, scale = "dorian", root = 110 },
    drawOverlay = codebase.drawOverlay,
    onLoad = function(level)
        local p = level.player
        if p and not level.flags.get("weapon.drill") then
            level:spawn("weapon_drill", p.pos.x + 20, p.pos.y + 4)
        end
    end,
    spawns = { { prefab = "bat", count = 6, minDistance = 8 }, { prefab = "builder", count = 2, minDistance = 10 } },
}
