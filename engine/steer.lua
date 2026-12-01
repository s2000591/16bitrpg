-- Apufunktioita käytöksille: liikkuminen, suunnat ja reitin seuraaminen.
-- Liike tapahtuu asettamalla olennon nopeus (e.vel); movement-järjestelmä
-- hoitaa varsinaisen liikkeen ja törmäykset.
local steer = {}

function steer.center(e)
    return e.pos.x + e.size.w / 2, e.pos.y + e.size.h / 2
end

function steer.distance(a, b)
    local ax, ay = steer.center(a)
    local bx, by = steer.center(b)
    return math.sqrt((bx - ax) ^ 2 + (by - ay) ^ 2)
end

-- Yksikkövektori a:sta b:hen (tai pisteeseen x, y)
function steer.dirTo(e, x, y)
    local cx, cy = steer.center(e)
    local dx, dy = x - cx, y - cy
    local len = math.sqrt(dx * dx + dy * dy)
    if len < 0.0001 then return 0, 0, 0 end
    return dx / len, dy / len, len
end

function steer.stop(e)
    e.vel.x, e.vel.y = 0, 0
end

-- Liikkuu kohti pistettä. Palauttaa true, kun perillä (alle 'tolerance' px).
function steer.moveTowards(e, x, y, speed, tolerance)
    local dx, dy, len = steer.dirTo(e, x, y)
    if len <= (tolerance or 2) then
        steer.stop(e)
        return true
    end
    speed = speed or e.speed
    e.vel.x, e.vel.y = dx * speed, dy * speed
    return false
end

-- Liikkuu poispäin pisteestä
function steer.moveAway(e, x, y, speed)
    local dx, dy = steer.dirTo(e, x, y)
    speed = speed or e.speed
    e.vel.x, e.vel.y = -dx * speed, -dy * speed
end

-- Liikkuu suuntaan (dx, dy), joka normalisoidaan
function steer.moveDir(e, dx, dy, speed)
    local len = math.sqrt(dx * dx + dy * dy)
    if len == 0 then return steer.stop(e) end
    speed = speed or e.speed
    e.vel.x, e.vel.y = dx / len * speed, dy / len * speed
end

-- Reitin seuraaminen. path on level:path():n palauttama pistelista.
-- Pidä reitti brainissa: brain.path = level:path(...); sitten joka frame
-- if steer.followPath(e, brain.path) then ... perillä ... end
function steer.followPath(e, path, speed)
    if not path or #path == 0 then
        steer.stop(e)
        return true
    end
    local p = path[1]
    if steer.moveTowards(e, p[1], p[2], speed, 1.5) then
        table.remove(path, 1)
        if #path == 0 then return true end
    end
    return false
end

-- Neljä pääsuuntaa vektorista (sprite-suuntaa varten)
function steer.facingOf(dx, dy)
    if math.abs(dx) > math.abs(dy) then
        return dx < 0 and "left" or "right"
    end
    return dy < 0 and "up" or "down"
end

local FACING_VECTORS = { left = { -1, 0 }, right = { 1, 0 }, up = { 0, -1 }, down = { 0, 1 } }
function steer.facingVector(facing)
    local v = FACING_VECTORS[facing] or FACING_VECTORS.down
    return v[1], v[2]
end

return steer
