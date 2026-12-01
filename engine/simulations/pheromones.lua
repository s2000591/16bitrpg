-- Feromonikentät muurahaisille (ja kaikille, jotka haistavat).
--
-- Kentät ovat ruudukkoja, joihin jätetään hajua ja joista se haihtuu ja
-- leviää. Muurahaiset jättävät "home"-hajua lähtiessään pesästä ja
-- "food"-hajua palatessaan ruoan kanssa, ja seuraavat toisen kentän
-- vahvistuvaa hajua. Näin syntyy muurahaispolkuja ilman, että kukaan
-- suunnittelee niitä.
--
-- Pelaaja voi jättää ruokahajua (playerScent = true), jolloin muurahaiset
-- seuraavat robottia. Hajun näkee kentällä himmeänä värinä (show = true).
--   { type = "pheromones", fields = { "home", "food" }, decay = 0.995, playerScent = true }
local steer = require("engine.steer")

return function(level, opts)
    local map = level.map
    local w, h = map.width, map.height
    local sim = { fields = {}, timer = 0 }
    for _, name in ipairs(opts.fields or { "home", "food" }) do
        local f = {}
        for i = 1, w * h do f[i] = 0 end
        sim.fields[name] = f
    end
    level.pheromones = sim

    function sim:deposit(name, px, py, amount)
        local tx, ty = map:toTile(px, py)
        if not map:inBounds(tx, ty) then return end
        local f = self.fields[name]
        local i = ty * w + tx + 1
        f[i] = math.min(10, f[i] + (amount or 1))
    end

    function sim:sample(name, tx, ty)
        if not map:inBounds(tx, ty) or map:isSolid(tx, ty) then return -1 end
        return self.fields[name][ty * w + tx + 1]
    end

    -- Paras naapuriruutu (8 suuntaa) hajun mukaan; palauttaa suuntavektorin
    function sim:gradient(name, px, py)
        local tx, ty = map:toTile(px, py)
        local best, bx, by = 0.05, 0, 0
        for dy = -1, 1 do
            for dx = -1, 1 do
                if dx ~= 0 or dy ~= 0 then
                    local v = self:sample(name, tx + dx, ty + dy)
                    if v > best then best, bx, by = v, dx, dy end
                end
            end
        end
        return bx, by, best
    end

    function sim:update(dt)
        if opts.playerScent and level.player and not level.player.removed and level.player.moving then
            local x, y = steer.center(level.player)
            self:deposit("food", x, y, dt * 25)
        end
        self.timer = self.timer + dt
        if self.timer < 0.25 then return end
        self.timer = 0
        local decay = opts.decay or 0.97
        for _, f in pairs(self.fields) do
            for i = 1, w * h do
                if f[i] > 0.001 then f[i] = f[i] * decay else f[i] = 0 end
            end
        end
    end

    -- Hajun näyttäminen: kutsutaan kameran sisällä ennen olentoja
    function sim:draw(x, y, vw, vh)
        if opts.show == false then return end
        local ts = map.tileSize
        local x1, y1 = math.max(0, math.floor(x / ts)), math.max(0, math.floor(y / ts))
        local x2, y2 = math.min(w - 1, math.floor((x + vw) / ts)), math.min(h - 1, math.floor((y + vh) / ts))
        local food, home = self.fields.food, self.fields.home
        for ty = y1, y2 do
            for tx = x1, x2 do
                local i = ty * w + tx + 1
                local a = math.min(0.35, (food and food[i] or 0) * 0.08)
                local b = math.min(0.25, (home and home[i] or 0) * 0.05)
                if a > 0.02 or b > 0.02 then
                    love.graphics.setColor(0.9, 0.5, 1, a)
                    love.graphics.rectangle("fill", tx * ts, ty * ts, ts, ts)
                    love.graphics.setColor(0.4, 0.8, 1, b)
                    love.graphics.rectangle("fill", tx * ts, ty * ts, ts, ts)
                end
            end
        end
        love.graphics.setColor(1, 1, 1, 1)
    end

    return sim
end
