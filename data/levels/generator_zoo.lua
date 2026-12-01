-- Generaattorieläintarha: joka kerta eri generaattori ja esimerkki (F5 = uusi).
-- Hyvä tapa katsoa generaattoreita pelin sisältä.
local mapgen = require("engine.mapgen")

local names = {}
for _, n in ipairs(mapgen.list()) do
    if n ~= "none" and n ~= "custom" then table.insert(names, n) end
end
local pick = names[love.math.random(#names)]
local gen = mapgen.generators[pick]
local presets = gen.presets or {}
local preset = presets[love.math.random(math.max(1, #presets))] or {}
local def = { generator = pick }
for k, v in pairs(preset) do if k ~= "name" then def[k] = v end end

return {
    name = "Generator zoo",
    persistent = false,
    title = "GENERATOR ZOO: " .. pick .. " / " .. (preset.name or "default") .. "  (F5 = next)",
    map = def,
    spawns = { { prefab = "rat", count = 6 }, { prefab = "firefly", count = 4 } },
}
