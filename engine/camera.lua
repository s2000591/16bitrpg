-- Kamera (hump.camera): seuraa kohdetta pehmeästi ja pysyy kartan sisällä.
local HumpCamera = require("lib.hump.camera")
local config = require("config")

local Camera = {}
Camera.__index = Camera

function Camera.new()
    local self = setmetatable({}, Camera)
    self.cam = HumpCamera.new(0, 0)
    self.x, self.y = 0, 0
    return self
end

-- Hyppää suoraan kohteeseen (esim. kentän alussa)
function Camera:snap(x, y)
    self.x, self.y = x, y
end

-- Seuraa pistettä. Kartan koko (mapW, mapH) pitää kameran reunojen sisällä.
function Camera:follow(x, y, dt, mapW, mapH)
    local k = 1 - math.exp(-config.cameraSmoothing * dt)
    self.x = self.x + (x - self.x) * k
    self.y = self.y + (y - self.y) * k
    if mapW then
        local hw, hh = config.gameWidth / 2, config.gameHeight / 2
        if mapW > config.gameWidth then
            self.x = math.max(hw, math.min(mapW - hw, self.x))
        else
            self.x = mapW / 2
        end
        if mapH > config.gameHeight then
            self.y = math.max(hh, math.min(mapH - hh, self.y))
        else
            self.y = mapH / 2
        end
    end
end

-- Näkyvä alue pikseleinä (x, y, w, h)
function Camera:view()
    local w, h = config.gameWidth, config.gameHeight
    return math.floor(self.x - w / 2), math.floor(self.y - h / 2), w, h
end

-- Piirtää fn:n kameran läpi. Sijainti pyöristetään, jotta pikselit pysyvät terävinä.
function Camera:draw(fn)
    self.cam:lookAt(math.floor(self.x + 0.5), math.floor(self.y + 0.5))
    self.cam:attach(0, 0, config.gameWidth, config.gameHeight, true)
    fn()
    self.cam:detach()
end

return Camera
