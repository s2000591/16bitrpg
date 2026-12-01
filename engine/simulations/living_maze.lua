-- Elävä labyrintti: soluautomaatti pyörii kartalla pelin aikana.
--
-- Joka jaksolla (period) seinät lasketaan uudelleen säännöllä (oletuksena
-- Maze B3/S12345), joten käytävät kasvavat, sulkeutuvat ja avautuvat silmien
-- edessä. Rakentajat, jotka ovat menettäneet rytminsä. Ruutuun, jossa on
-- olento, ei kasva seinää. Robotti voi lyödä sieniseinän rikki.
--
-- Asetukset kentän simulations-listassa:
--   { type = "living_maze", rule = "B3/S12345", period = 1.2, wall = "fungus_wall",
--     floor = "slime", rect = {x, y, w, h}, changeChance = 0.5 }
local Grid = require("engine.grid")

return function(level, opts)
    local map = level.map
    local rect = opts.rect or { 1, 1, map.width - 2, map.height - 2 }
    local wall, floor = opts.wall or "fungus_wall", opts.floor or "slime"
    local born, survive = Grid.parseRule(opts.rule or "B3/S12345")
    local rule = { born = born, survive = survive }
    local sim = { timer = 0, generation = 0 }

    -- Sääntö voi vaihtua pelin aikana (säännönvalitsin)
    function sim:setRule(r)
        born, survive = Grid.parseRule(r)
        rule = { born = born, survive = survive }
    end
    if level.flags.get("living_maze.rule") then sim:setRule(level.flags.get("living_maze.rule")) end

    local function occupied(tx, ty)
        local ts = map.tileSize
        local items = level.bump:queryRect(tx * ts, ty * ts, ts, ts, function(o)
            return not o.isTile and o.collider and not o.removed
        end)
        return #items > 0
    end

    function sim:step()
        local g = Grid.new(rect[3], rect[4], false)
        for y = 0, rect[4] - 1 do
            for x = 0, rect[3] - 1 do
                g:set(x, y, map:is(rect[1] + x, rect[2] + y, wall))
            end
        end
        local nextGrid = g:automatonStep(rule, true)
        local changes = 0
        for y = 0, rect[4] - 1 do
            for x = 0, rect[3] - 1 do
                local was, now = g:get(x, y), nextGrid:get(x, y)
                local tx, ty = rect[1] + x, rect[2] + y
                -- vain sieni/lima-ruudut elävät; muut (kivi, laitteet) pysyvät
                local alive = map:is(tx, ty, wall) or map:is(tx, ty, floor)
                if alive and was ~= now and level.rng:random() < (opts.changeChance or 0.5) then
                    if now and not occupied(tx, ty) then
                        map:set(tx, ty, wall); changes = changes + 1
                    elseif not now then
                        map:set(tx, ty, floor); changes = changes + 1
                    end
                end
            end
        end
        self.generation = self.generation + 1
        level.events.emit("maze_breathed", self.generation, changes)
    end

    function sim:update(dt)
        self.timer = self.timer + dt
        if self.timer >= (opts.period or 1.2) then
            self.timer = 0
            self:step()
        end
    end

    return sim
end
