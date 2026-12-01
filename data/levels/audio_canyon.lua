-- Musiikkikanjoni: kenttä on tehty biisistä (data/music/demo_goa.wav).
-- Intro ja breakdown ovat sammalaukioita, dropit leveitä halleja, iskut
-- pilareita, basso jokena. Biisi soi taustalla. Vaihda oma biisi
-- määrittelyn file-kenttään.
return {
    name = "Audio canyon",
    title = "THE AUDIO CANYON (MAP = SONG)",
    map = { generator = "audiomap", file = "data/music/demo_goa.wav" },
    music = false,   -- biisi itse soi, ekosysteemimusiikki pois
    spawns = { { prefab = "firefly", count = 8 }, { prefab = "bat", count = 4 } },
    onLoad = function(level)
        local ok, src = pcall(love.audio.newSource, "data/music/demo_goa.wav", "stream")
        if ok then
            src:setLooping(true)
            src:setVolume(0.5)
            pcall(function() src:play() end)
            level.track = src
        end
    end,
}
