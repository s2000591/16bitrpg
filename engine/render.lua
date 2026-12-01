-- Olentojen piirto. Olennolla on joko sprite (kuva + animaatiot) tai shape
-- (paikkamerkki: värillinen suorakulmio tai ympyrä).
--
--   shape = { kind = "rect" | "circle", color = {r, g, b, a}, fade = true }
--   fade = true himmentää olennon elinajan (lifetime) loppua kohti.
local render = {}

local function alphaOf(e)
    local a = 1
    if e.shape and e.shape.fade and e.lifetime then
        a = math.max(0, 1 - (e.age or 0) / e.lifetime)
    end
    -- Haavoittumaton pelaaja vilkkuu
    if e.player and (e.invuln or 0) > 0 and math.floor(love.timer.getTime() * 20) % 2 == 0 then
        a = a * 0.3
    end
    return a
end

function render.entity(e)
    if e.hidden then return end -- (robotin näkymä näyttää piilossa olevat merkintänä)
    local a = alphaOf(e)
    local flash = (e.hurtFlash or 0) > 0
    local x, y = math.floor(e.pos.x + 0.5), math.floor(e.pos.y + 0.5)

    if e.sprite and e.sprite._anims then
        local s = e.sprite
        local t = s.tint or { 1, 1, 1 }
        if flash then love.graphics.setColor(1, 0.35, 0.35, a) else love.graphics.setColor(t[1], t[2], t[3], a) end
        local sc = s.scale or 1
        s._anims[s._current]:draw(s._image, x + (s.offsetX or 0), y + (s.offsetY or 0), 0, sc, sc)
    elseif e.beam then
        local c = e.beam.color or { 1, 1, 1, 1 }
        love.graphics.setColor(c[1], c[2], c[3], a * (1 - (e.age or 0) / (e.lifetime or 1)))
        love.graphics.setLineWidth(2)
        love.graphics.line(e.pos.x + e.size.w / 2, e.pos.y + e.size.h / 2, e.beam.x2, e.beam.y2)
        love.graphics.setLineWidth(1)
    elseif e.shape then
        local c = e.shape.color or { 1, 0, 1, 1 }
        if flash then
            love.graphics.setColor(1, 0.35, 0.35, a)
        else
            love.graphics.setColor(c[1], c[2], c[3], (c[4] or 1) * a)
        end
        if e.shape.kind == "circle" then
            local r = math.min(e.size.w, e.size.h) / 2
            love.graphics.circle("fill", x + e.size.w / 2, y + e.size.h / 2, r)
        else
            love.graphics.rectangle("fill", x, y, e.size.w, e.size.h)
        end
    end

    -- Pieni terveyspalkki vahingoittuneille olennoille (ei pelaajalle)
    if e.health and not e.player and e.health.hp < e.health.max then
        local w = math.max(8, e.size.w)
        local bx, by = x + e.size.w / 2 - w / 2, y - 4
        love.graphics.setColor(0, 0, 0, 0.7)
        love.graphics.rectangle("fill", bx, by, w, 2)
        love.graphics.setColor(0.9, 0.2, 0.2, 1)
        love.graphics.rectangle("fill", bx, by, w * math.max(0, e.health.hp / e.health.max), 2)
    end
    love.graphics.setColor(1, 1, 1, 1)
end

-- Puhekupla olennon yläpuolella: e.say = { text = "...", t = sekunnit }
function render.speech(e, font)
    if not e.say or e.say.t <= 0 then return end
    local text = e.say.text
    local w = math.min(font:getWidth(text), 140)
    local _, lines = font:getWrap(text, 140)
    local h = #lines * font:getHeight()
    local cx = math.floor(e.pos.x + e.size.w / 2)
    local bx, by = math.floor(cx - w / 2 - 3), math.floor(e.pos.y - h - 14)
    love.graphics.setColor(0.05, 0.05, 0.08, 0.85)
    love.graphics.rectangle("fill", bx, by, w + 6, h + 4)
    love.graphics.polygon("fill", cx - 3, by + h + 4, cx + 3, by + h + 4, cx, by + h + 8)
    love.graphics.setColor(e.say.color or { 0.9, 1, 0.9, 1 })
    love.graphics.printf(text, bx + 3, by + 2, w, "center")
    love.graphics.setColor(1, 1, 1, 1)
end

-- Robotin näkymä (V): maailma robotin vanhentuneiden luokitusten läpi.
-- Olennon luokitus on prefabin robotLabel, muuten päätellään factionista.
local DEFAULT_LABELS = {
    prey = "PEST", wild = "UNREGISTERED BIO-ASSET", beast = "MINING UNIT (OVERDUE SERVICE)",
    villager = "SERVICE CLIENT", chicken = "LIVESTOCK UNIT (FAULTY)", cow = "LIVESTOCK UNIT",
    builder = "MAINTENANCE DRONE", hologram = "GUIDE SYSTEM (ONLINE)", object = "ASSET",
}
function render.robotView(level, list, x, y, w, h, font)
    love.graphics.setColor(0.1, 0.9, 0.4, 0.12)
    love.graphics.rectangle("fill", x, y, w, h)
    love.graphics.setColor(0, 0, 0, 0.18)
    for sy = y - y % 3, y + h, 3 do love.graphics.rectangle("fill", x, sy, w, 1) end
    for _, e in ipairs(list) do
        if not e.player and e.faction ~= "object" or e.robotLabel then
            local label = e.robotLabel or DEFAULT_LABELS[e.faction or ""] or "UNCLASSIFIED"
            if e.hidden then label = "SUBSURFACE CONTACT: " .. label end
            if e.villagerId then label = label .. " " .. e.villagerId end
            local lx = math.floor(e.pos.x + e.size.w / 2 - font:getWidth(label) / 2)
            local ly = math.floor(e.pos.y + e.size.h + 2)
            love.graphics.setColor(0, 0, 0, 0.6)
            love.graphics.rectangle("fill", lx - 1, ly, font:getWidth(label) + 2, 9)
            love.graphics.setColor(0.4, 1, 0.6, 1)
            love.graphics.print(label, lx, ly)
            love.graphics.setColor(0.4, 1, 0.6, 0.6)
            love.graphics.rectangle("line", math.floor(e.pos.x) - 1.5, math.floor(e.pos.y) - 1.5, e.size.w + 3, e.size.h + 3)
        end
    end
    love.graphics.setColor(1, 1, 1, 1)
end

-- Debug: törmäyslaatikot (F1)
function render.debugColliders(level, x, y, w, h)
    local items = level.bump:queryRect(x, y, w, h)
    love.graphics.setLineWidth(1)
    for _, item in ipairs(items) do
        local ix, iy, iw, ih = level.bump:getRect(item)
        if item.isTile then
            love.graphics.setColor(1, 0.3, 0.3, 0.25)
        else
            love.graphics.setColor(0.3, 1, 0.3, 0.9)
        end
        love.graphics.rectangle("line", ix + 0.5, iy + 0.5, iw - 1, ih - 1)
    end
    -- Iskualueet ja muut ilman törmäyslaatikkoa
    love.graphics.setColor(1, 1, 0.2, 0.9)
    for _, e in ipairs(level.ecs.entities) do
        if e.damage and not e.removed then
            love.graphics.rectangle("line", e.pos.x + 0.5, e.pos.y + 0.5, e.size.w - 1, e.size.h - 1)
        end
    end
    love.graphics.setColor(1, 1, 1, 1)
end

return render
