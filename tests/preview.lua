-- Generaattoreiden esikatselukuvat. Ajo:
--   love . --preview            kaikki generaattorit ja niiden esimerkit
--   love . --preview cave       vain yksi generaattori
-- Kuvat tallentuvat LÖVEn tallennuskansioon alikansioon preview/.
local M = {}

local SCALE = 0.5 -- 16 px ruudut puolikokoon

function M.run(only)
    local Tileset = require("engine.tileset")
    local mapgen = require("engine.mapgen")
    local tileset = Tileset.load("assets/tiles/tileset.tsj")
    love.filesystem.createDirectory("preview")
    local names = only and { only } or mapgen.list()
    local count = 0
    for _, name in ipairs(names) do
        local gen = mapgen.generators[name]
        local presets = gen.presets or { { name = "default" } }
        for _, preset in ipairs(presets) do
            local def = { generator = name }
            for k, v in pairs(preset) do if k ~= "name" and k ~= "seed" then def[k] = v end end
            local t0 = love.timer.getTime()
            local ok, map = pcall(mapgen.build, def, tileset, preset.seed or 12345)
            local ms = (love.timer.getTime() - t0) * 1000
            if not ok then
                print("FAIL  " .. name .. "/" .. preset.name .. ": " .. tostring(map))
            else
                local pw, ph = map:pixelSize()
                local canvas = love.graphics.newCanvas(pw * SCALE, ph * SCALE)
                love.graphics.setCanvas(canvas)
                love.graphics.clear(0, 0, 0, 1)
                love.graphics.push()
                love.graphics.scale(SCALE)
                -- kiinteät ruudut tummennetaan, jotta rakenne erottuu pienessäkin kuvassa
                map:draw(0, 0, pw, ph, function(tx, ty)
                    if map:isSolid(tx, ty) then return map:isOpaque(tx, ty) and 0.45 or 0.8 end
                    return 1
                end)
                love.graphics.pop()
                love.graphics.setCanvas()
                local file = string.format("preview/%s__%s.png", name, preset.name)
                canvas:newImageData():encode("png", file)
                local regionOf, regions = mapgen.regions(map)
                if regions > 1 and os.getenv("DEBUG_REGIONS") then
                    local seen = {}
                    for ty = 0, map.height - 1 do
                        for tx = 0, map.width - 1 do
                            local r = regionOf[map:index(tx, ty)]
                            if r and not seen[r] then
                                seen[r] = true
                                print("  region", r, tx, ty, map.tileset:prop(map:get(tx, ty), "name"))
                            end
                        end
                    end
                end
                print(string.format("ok    %-12s %-16s %4dx%-3d %6.0f ms  regions %d",
                    name, preset.name, map.width, map.height, ms, regions))
                count = count + 1
            end
        end
    end
    print(count .. " previews in " .. love.filesystem.getSaveDirectory() .. "/preview")
end

-- Kirjoittaa GENERATORS.md:n generaattoreiden omista tiedoista: kuvaus
-- tiedoston alun kommentista, säädöt params-listasta ja esimerkit kuvineen.
-- Ajo: love . --docs   (tulos tallennuskansioon, kopioi repon juureen)
local function valueText(v)
    if type(v) == "table" then
        local parts = {}
        if #v > 0 then
            for _, x in ipairs(v) do table.insert(parts, tostring(x)) end
            return "{ " .. table.concat(parts, ", ") .. " }"
        end
        local keys = {}
        for k in pairs(v) do table.insert(keys, k) end
        table.sort(keys)
        for _, k in ipairs(keys) do table.insert(parts, k .. " = " .. tostring(v[k])) end
        return "{ " .. table.concat(parts, ", ") .. " }"
    elseif type(v) == "string" then
        return '"' .. v .. '"'
    end
    return tostring(v)
end

local function headerComment(path)
    local lines = {}
    for line in love.filesystem.lines(path) do
        local text = line:match("^%-%-%s?(.*)$")
        if not text then break end
        table.insert(lines, text)
    end
    return table.concat(lines, "\n")
end

function M.docs()
    local mapgen = require("engine.mapgen")
    local out = {}
    local function add(s) table.insert(out, s) end
    add(love.filesystem.read("docs/generators_intro.md"))
    add("")
    add("## Sisällys\n")
    for _, name in ipairs(mapgen.list()) do
        local gen = mapgen.generators[name]
        add(string.format("- [%s](#%s): %s", name, name, gen.description or ""))
    end
    for _, name in ipairs(mapgen.list()) do
        local gen = mapgen.generators[name]
        add("\n## " .. name .. "\n")
        add("```")
        add(headerComment("engine/generators/" .. name .. ".lua"))
        add("```\n")
        if gen.params and #gen.params > 0 then
            add("| Säätö | Oletus | Selitys |")
            add("|---|---|---|")
            for _, p in ipairs(gen.params) do
                add(string.format("| `%s` | `%s` | %s |", p[1], valueText(p[2]), p[3] or ""))
            end
            add("")
        end
        if gen.presets and #gen.presets > 0 then
            add("**Esimerkit** (`love . --preview " .. name .. "`):\n")
            for _, preset in ipairs(gen.presets) do
                local keys = {}
                for k in pairs(preset) do if k ~= "name" then table.insert(keys, k) end end
                table.sort(keys)
                local parts = {}
                for _, k in ipairs(keys) do table.insert(parts, k .. " = " .. valueText(preset[k])) end
                add(string.format("*%s*%s  ", preset.name, #parts > 0 and (": `" .. table.concat(parts, ", ") .. "`") or ""))
                add(string.format("![%s/%s](docs/generators/%s__%s.png)\n", name, preset.name, name, preset.name))
            end
        end
    end
    love.filesystem.write("GENERATORS.md", table.concat(out, "\n") .. "\n")
    print("wrote " .. love.filesystem.getSaveDirectory() .. "/GENERATORS.md")
end

return M
