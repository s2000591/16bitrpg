-- Kenttäkohtainen rakennusfunktio: kentän määrittely antaa build-funktion,
-- joka tekee kartan itse (usein muiden generaattoreiden ja Gridin avulla).
--   map = { generator = "custom", width = 60, height = 30,
--           build = function(map, opts, rng, reserved) ... return objects end }
return {
    description = "Kenttäkohtainen build-funktio kentän määrittelyssä",
    params = {
        { "build", nil, "function(map, opts, rng, reserved) -> objektit" },
        { "wall", "wall", "täyte" },
        { "floor", "floor", "yhdistämisen ruutu" },
        { "width", 60, "leveys" },
        { "height", 40, "korkeus" },
    },
    presets = {},
    generate = function(map, opts, rng, reserved)
        if opts.build then return opts.build(map, opts, rng, reserved) end
    end,
}
