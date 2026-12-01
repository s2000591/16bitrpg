-- Ruutukartta: moottorin yhteinen esitysmuoto kaikille kartoille, tulivat ne
-- generaattorista, Tiledistä tai molemmista yhdessä.
--
-- Ruutukoordinaatit (tx, ty) alkavat nollasta. Kartassa voi olla useita
-- kerroksia (esim. "ground" ja "decor"). Ruutu on kiinteä, jos jonkin
-- kerroksen ruutu on kiinteä.
local TileMap = {}
TileMap.__index = TileMap

function TileMap.new(width, height, tileset)
    local self = setmetatable({}, TileMap)
    self.width = width
    self.height = height
    self.tileset = tileset
    self.tileSize = tileset.tileWidth
    self.layers = {}
    self.layerByName = {}
    self.listeners = {}      -- funktiot, joita kutsutaan kun ruutu muuttuu
    self:getLayer("ground")  -- pääkerros on aina olemassa
    return self
end

-- Palauttaa kerroksen nimellä, luo sen tarvittaessa
function TileMap:getLayer(name)
    local layer = self.layerByName[name]
    if not layer then
        layer = { name = name, data = {}, visible = true }
        for i = 1, self.width * self.height do layer.data[i] = 0 end
        table.insert(self.layers, layer)
        self.layerByName[name] = layer
    end
    return layer
end

function TileMap:inBounds(tx, ty)
    return tx >= 0 and ty >= 0 and tx < self.width and ty < self.height
end

function TileMap:index(tx, ty)
    return ty * self.width + tx + 1
end

function TileMap:get(tx, ty, layerName)
    if not self:inBounds(tx, ty) then return 0 end
    return self:getLayer(layerName or "ground").data[self:index(tx, ty)]
end

-- gid voi olla numero tai ruudun nimi ("wall")
function TileMap:set(tx, ty, gid, layerName)
    if not self:inBounds(tx, ty) then return end
    if type(gid) == "string" then gid = self.tileset:gid(gid) end
    local layer = self:getLayer(layerName or "ground")
    local i = self:index(tx, ty)
    local old = layer.data[i]
    if old == gid then return end
    layer.data[i] = gid
    for _, fn in ipairs(self.listeners) do fn(tx, ty, gid, old, layer.name) end
end

function TileMap:onChange(fn)
    table.insert(self.listeners, fn)
end

-- Onko ruudulla ominaisuus jossain kerroksessa. Kartan ulkopuoli on kiinteää.
function TileMap:hasProp(tx, ty, key)
    if not self:inBounds(tx, ty) then return key == "solid" or key == "opaque" end
    local i = self:index(tx, ty)
    for _, layer in ipairs(self.layers) do
        local gid = layer.data[i]
        if gid ~= 0 and self.tileset:prop(gid, key) then return true end
    end
    return false
end

function TileMap:isSolid(tx, ty) return self:hasProp(tx, ty, "solid") end
function TileMap:isOpaque(tx, ty) return self:hasProp(tx, ty, "opaque") end
function TileMap:isDiggable(tx, ty) return self:hasProp(tx, ty, "diggable") end

-- Onko ruudun nimi tämä (pääkerroksessa)
function TileMap:is(tx, ty, name, layerName)
    local gid = self:get(tx, ty, layerName)
    return gid ~= 0 and self.tileset:prop(gid, "name") == name
end

-- Muunnokset ruutujen ja pikselien välillä
function TileMap:toTile(px, py)
    return math.floor(px / self.tileSize), math.floor(py / self.tileSize)
end

function TileMap:toWorld(tx, ty)
    return tx * self.tileSize, ty * self.tileSize
end

function TileMap:tileCenter(tx, ty)
    return (tx + 0.5) * self.tileSize, (ty + 0.5) * self.tileSize
end

function TileMap:pixelSize()
    return self.width * self.tileSize, self.height * self.tileSize
end

-- Kaikki kulkukelpoiset ruudut listana {tx, ty}
function TileMap:floorTiles()
    local list = {}
    for ty = 0, self.height - 1 do
        for tx = 0, self.width - 1 do
            if not self:isSolid(tx, ty) then table.insert(list, { tx, ty }) end
        end
    end
    return list
end

-- Piirtää vain näkyvän alueen ruudut (x, y, w, h pikseleinä).
-- tileVisible(tx, ty) palauttaa nil/0..1, jos näkökenttä on käytössä.
function TileMap:draw(x, y, w, h, tileVisible)
    local ts = self.tileSize
    local x1, y1 = math.max(0, math.floor(x / ts)), math.max(0, math.floor(y / ts))
    local x2 = math.min(self.width - 1, math.floor((x + w) / ts))
    local y2 = math.min(self.height - 1, math.floor((y + h) / ts))
    local image, quads = self.tileset.image, self.tileset.quads
    for _, layer in ipairs(self.layers) do
        if layer.visible then
            for ty = y1, y2 do
                for tx = x1, x2 do
                    local gid = layer.data[ty * self.width + tx + 1]
                    if gid ~= 0 then
                        local light = 1
                        if tileVisible then light = tileVisible(tx, ty) end
                        if light > 0 then
                            love.graphics.setColor(light, light, light, 1)
                            love.graphics.draw(image, quads[gid], tx * ts, ty * ts)
                        end
                    end
                end
            end
        end
    end
    love.graphics.setColor(1, 1, 1, 1)
end

return TileMap
