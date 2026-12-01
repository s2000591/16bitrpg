-- Leviäminen: ruutu leviää naapuriruutuihin ajan myötä (home, jää,
-- kasvillisuus, limasieni...). Ruutuun, jossa on olento, ei leviä.
--
--   { type = "spread", tile = "mold", into = { "floor", "rubble" },
--     period = 1.0, chance = 0.08, max = 600 }
-- into: mihin ruutuihin voi levitä. max: montako ruutua enintään.
-- Robotti voi lyödä hometta (breakable), joten leviämistä voi hillitä.
return function(level, opts)
    local map = level.map
    local sim = { timer = 0 }
    local into = {}
    for _, n in ipairs(opts.into or { "floor" }) do into[n] = true end

    local function occupied(tx, ty)
        local ts = map.tileSize
        return #level.bump:queryRect(tx * ts, ty * ts, ts, ts, function(o)
            return not o.isTile and o.collider and not o.removed
        end) > 0
    end

    function sim:update(dt)
        self.timer = self.timer + dt
        if self.timer < (opts.period or 1) then return end
        self.timer = 0
        local count, frontier = 0, {}
        for ty = 1, map.height - 2 do
            for tx = 1, map.width - 2 do
                if map:is(tx, ty, opts.tile) then
                    count = count + 1
                    for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
                        local nx, ny = tx + d[1], ty + d[2]
                        local name = map.tileset:prop(map:get(nx, ny), "name")
                        if into[name or ""] then table.insert(frontier, { nx, ny }) end
                    end
                end
            end
        end
        if count >= (opts.max or 600) then return end
        for _, c in ipairs(frontier) do
            if level.rng:random() < (opts.chance or 0.08) and not occupied(c[1], c[2]) then
                map:set(c[1], c[2], opts.tile)
            end
        end
    end

    return sim
end
