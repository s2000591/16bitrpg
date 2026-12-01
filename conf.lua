-- LÖVEn käynnistysasetukset. Ajetaan ennen main.luaa.
function love.conf(t)
    t.identity = "16bitrpg"        -- tallennuskansion nimi
    t.version = "11.5"
    t.console = true               -- Windowsissa print() näkyy konsolissa
    t.window.title = "16bitrpg"
    t.window.width = 1440
    t.window.height = 810
    t.window.resizable = true
    t.window.vsync = 1
    t.window.minwidth = 480
    t.window.minheight = 270
end
