-- Olennot datana ("prefabit").
--
-- Jokainen olentotyyppi on tiedosto data/entities/<nimi>.lua, joka palauttaa
-- taulun komponentteja. Prefab voi periä toisen: extends = "creature".
-- Uusi olento luodaan aina syväkopiona, joten olennot eivät jaa tauluja.
--
-- Komponentit on lueteltu ENGINE.md:ssä.
local entities = { prefabs = {} }

local function deepCopy(t)
    if type(t) ~= "table" then return t end
    local out = {}
    for k, v in pairs(t) do out[k] = deepCopy(v) end
    return out
end
entities.deepCopy = deepCopy

-- Olento (tai muu olio, jolla on metataulu) välitetään viitteenä, ei kopioida
local function isReference(v)
    return type(v) == "table" and (getmetatable(v) ~= nil or (v.pos ~= nil and v.size ~= nil))
end

-- Yhdistää b:n a:n päälle (sisäkkäiset taulut yhdistetään, eivät korvaudu)
local function merge(a, b)
    for k, v in pairs(b) do
        if isReference(v) then
            a[k] = v
        elseif type(v) == "table" and type(a[k]) == "table" and #v == 0 then
            merge(a[k], v)
        else
            a[k] = deepCopy(v)
        end
    end
    return a
end
entities.merge = merge

-- Lataa prefabin ja sen perimät prefabit yhdeksi tauluksi
function entities.get(name)
    local p = entities.prefabs[name]
    if p then return p end
    local ok, def = pcall(require, "data.entities." .. name)
    assert(ok, "Unknown entity prefab '" .. tostring(name) .. "': " .. tostring(def))
    p = {}
    if def.extends then merge(p, entities.get(def.extends)) end
    merge(p, def)
    p.extends = nil
    p.prefab = name
    entities.prefabs[name] = p
    return p
end

-- Luo uuden olennon. (cx, cy) on olennon keskipiste pikseleinä.
-- overrides yhdistetään prefabin päälle (esim. Tiled-objektin ominaisuudet).
function entities.create(name, cx, cy, overrides)
    local e = deepCopy(entities.get(name))
    if overrides then merge(e, overrides) end
    e.size = e.size or { w = 0, h = 0 }
    e.pos = { x = (cx or 0) - e.size.w / 2, y = (cy or 0) - e.size.h / 2 }
    if e.speed and not e.vel then e.vel = { x = 0, y = 0 } end
    if e.health then e.health.max = e.health.max or e.health.hp end
    e.facing = e.facing or "down"
    e.tags = e.tags or {}
    e.tags[name] = true
    return e
end

-- Tyhjentää välimuistin (kun prefab-tiedostoja on muutettu)
function entities.reload()
    for name in pairs(entities.prefabs) do
        package.loaded["data.entities." .. name] = nil
    end
    entities.prefabs = {}
end

return entities
