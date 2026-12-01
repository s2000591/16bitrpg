-- Kuvien ja muiden resurssien välimuisti: sama tiedosto ladataan vain kerran.
local assets = { images = {}, sounds = {}, fonts = {} }

function assets.image(path)
    local img = assets.images[path]
    if not img then
        img = love.graphics.newImage(path)
        img:setFilter("nearest", "nearest")
        assets.images[path] = img
    end
    return img
end

-- kind: "static" lyhyille efekteille, "stream" musiikille
function assets.sound(path, kind)
    local key = path .. ":" .. (kind or "static")
    local s = assets.sounds[key]
    if not s then
        s = love.audio.newSource(path, kind or "static")
        assets.sounds[key] = s
    end
    return s
end

function assets.font(size)
    local f = assets.fonts[size]
    if not f then
        f = love.graphics.newFont(size, "mono")
        f:setFilter("nearest", "nearest")
        assets.fonts[size] = f
    end
    return f
end

return assets
