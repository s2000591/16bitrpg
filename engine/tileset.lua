-- Ruutukuvasto (tileset). Ladataan Tiledin .tsj-tiedostosta, joten sitä voi
-- muokata suoraan Tiledissä. Jokaisella ruudulla voi olla ominaisuuksia
-- (Tiledissä "Custom Properties"):
--   name     (string) nimi, jolla generaattorit ja koodi viittaavat ruutuun
--   solid    (bool)   ei voi kulkea läpi
--   opaque   (bool)   estää näkyvyyden (oletuksena sama kuin solid)
--   diggable (bool)   voi kaivaa (päästäiset, minotauri)
--
-- Moottorin sisällä ruudun tunniste "gid" on 1 + Tiledin id, ja 0 on tyhjä.
local json = require("lib.json")
local assets = require("engine.assets")

local Tileset = {}
Tileset.__index = Tileset

local function dirname(path)
    return path:match("^(.*)/[^/]*$") or "."
end

-- Muuntaa Tiledin [{name, type, value}] -listan tauluksi {name = value}
function Tileset.parseProperties(list)
    local props = {}
    for _, p in ipairs(list or {}) do
        props[p.name] = p.value
    end
    return props
end

function Tileset.load(path)
    local data = json.decode(love.filesystem.read(path))
    local self = setmetatable({}, Tileset)
    self.path = path
    self.name = data.name
    self.tileWidth = data.tilewidth
    self.tileHeight = data.tileheight
    self.columns = data.columns
    self.count = data.tilecount
    self.image = assets.image(dirname(path) .. "/" .. data.image)
    self.quads = {}
    self.props = {}
    self.byName = {}

    local iw, ih = self.image:getDimensions()
    for id = 0, self.count - 1 do
        local gid = id + 1
        local cx, cy = id % self.columns, math.floor(id / self.columns)
        self.quads[gid] = love.graphics.newQuad(cx * self.tileWidth, cy * self.tileHeight,
            self.tileWidth, self.tileHeight, iw, ih)
        self.props[gid] = {}
    end
    for _, tile in ipairs(data.tiles or {}) do
        local gid = tile.id + 1
        local props = Tileset.parseProperties(tile.properties)
        if props.opaque == nil then props.opaque = props.solid or false end
        self.props[gid] = props
        if props.name then self.byName[props.name] = gid end
    end
    return self
end

-- Ruudun gid nimen perusteella, esim. tileset:gid("wall")
function Tileset:gid(name)
    local gid = self.byName[name]
    assert(gid, "Tileset has no tile named '" .. tostring(name) .. "'")
    return gid
end

function Tileset:prop(gid, key)
    local p = self.props[gid]
    return p and p[key]
end

return Tileset
