-- Tiled-karttojen (.tmj, Tiledin JSON-muoto) lataus.
--
-- Palauttaa "palan" (piece), jonka voi leimata mihin tahansa TileMapiin:
--   piece.width, piece.height       koko ruutuina
--   piece.layers[nimi] = { gid... }  ruutukerrokset moottorin gideinä
--   piece.objects = { {name, type, x, y, width, height, props} ... }
--
-- Objektikerroksen objektit ovat esim. olentoja ("type" = prefabin nimi) tai
-- merkkipisteitä ("player_start"). Objektien sijainnit ovat pikseleitä palan
-- vasemmasta yläkulmasta.
--
-- Rajoitus: kartta saa käyttää vain yhtä tilesetiä, joka on sama kuin moottorin
-- tileset (assets/tiles/tileset.tsj).
local json = require("lib.json")
local bit = require("bit")
local Tileset = require("engine.tileset")

local tiled = {}

-- Tiledin ominaisuuksissa pistenimi tekee sisäkkäisen taulun:
-- "interact.level" = "forest"  ->  { interact = { level = "forest" } }
local function expandDotted(props)
    local out = {}
    for k, v in pairs(props) do
        local t = out
        local parts = {}
        for part in k:gmatch("[^%.]+") do table.insert(parts, part) end
        for i = 1, #parts - 1 do
            t[parts[i]] = t[parts[i]] or {}
            t = t[parts[i]]
        end
        t[parts[#parts]] = v
    end
    return out
end
tiled.expandDotted = expandDotted

local GID_MASK = 0x1FFFFFFF -- Tiled tallentaa peilaukset gidin ylimpiin bitteihin

function tiled.load(path)
    local data = json.decode(love.filesystem.read(path))
    assert(data.orientation == "orthogonal", path .. ": only orthogonal maps are supported")
    assert(not data.infinite, path .. ": infinite maps are not supported")
    assert(#data.tilesets == 1, path .. ": exactly one tileset is supported")
    local firstgid = data.tilesets[1].firstgid

    local piece = {
        path = path,
        width = data.width,
        height = data.height,
        layers = {},
        layerOrder = {},
        objects = {},
        props = Tileset.parseProperties(data.properties),
    }

    local function readLayers(list)
        for _, layer in ipairs(list) do
            if layer.type == "tilelayer" then
                assert(type(layer.data) == "table",
                    path .. ": set tile layer format to CSV (not base64) in Tiled")
                local out = {}
                for i, raw in ipairs(layer.data) do
                    local gid = bit.band(raw, GID_MASK)
                    out[i] = gid == 0 and 0 or (gid - firstgid + 1)
                end
                piece.layers[layer.name] = out
                table.insert(piece.layerOrder, layer.name)
            elseif layer.type == "objectgroup" then
                for _, o in ipairs(layer.objects) do
                    local y = o.y
                    if o.gid then y = y - o.height end -- ruutuobjektin y on alareunassa
                    table.insert(piece.objects, {
                        name = o.name,
                        type = (o.type ~= nil and o.type ~= "") and o.type or o.class,
                        x = o.x, y = y,
                        width = o.width or 0, height = o.height or 0,
                        props = expandDotted(Tileset.parseProperties(o.properties)),
                        layer = layer.name,
                    })
                end
            elseif layer.type == "group" then
                readLayers(layer.layers)
            end
        end
    end
    readLayers(data.layers)
    return piece
end

-- Leimaa palan karttaan kohtaan (ox, oy) ruutuina. Palan tyhjät (0) ruudut
-- jättävät alla olevan ennalleen, joten palan ei tarvitse olla suorakulmio.
-- Palauttaa palan objektit siirrettyinä kartan koordinaatteihin.
function tiled.stamp(map, piece, ox, oy)
    for _, name in ipairs(piece.layerOrder) do
        local src = piece.layers[name]
        for ty = 0, piece.height - 1 do
            for tx = 0, piece.width - 1 do
                local gid = src[ty * piece.width + tx + 1]
                if gid ~= 0 then
                    map:set(ox + tx, oy + ty, gid, name)
                end
            end
        end
    end
    local ts = map.tileSize
    local objects = {}
    for _, o in ipairs(piece.objects) do
        local copy = {}
        for k, v in pairs(o) do copy[k] = v end
        copy.x = o.x + ox * ts
        copy.y = o.y + oy * ts
        table.insert(objects, copy)
    end
    return objects
end

return tiled
