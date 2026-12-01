-- Liito-orava: juoksee maassa, kiipeää ja liitää seinien ja puiden yli.
-- Laskeutuessa se piilottaa välillä pähkinän, jonka unohtaa: pähkinästä
-- kasvaa puu (sapling), ellei robotti poimi sitä ensin.
local steer = require("engine.steer")

local B = {}
B.initial = "run"

B.states = {
    run = {
        enter = function(e, level, brain)
            e.anim = nil
            brain.until_ = 1.5 + level.rng:random() * 3
            local a = level.rng:random() * math.pi * 2
            brain.dx, brain.dy = math.cos(a), math.sin(a)
        end,
        update = function(e, dt, level, brain)
            steer.moveDir(e, brain.dx, brain.dy)
            if brain.time > brain.until_ then return "glide" end
        end,
    },
    glide = {
        enter = function(e, level, brain)
            e.anim = "glide"
            e.collider.ghost = true
            e.flying = true
            local a = level.rng:random() * math.pi * 2
            brain.dx, brain.dy = math.cos(a), math.sin(a)
            brain.dist = 50 + level.rng:random() * 60
        end,
        update = function(e, dt, level, brain)
            steer.moveDir(e, brain.dx, brain.dy, e.glideSpeed)
            local map = level.map
            local tx, ty = map:toTile(steer.center(e))
            local landed = brain.time * e.glideSpeed > brain.dist and not map:isSolid(tx, ty)
            if not map:inBounds(tx, ty) or tx <= 0 or ty <= 0 or tx >= map.width - 1 or ty >= map.height - 1 then
                brain.dx, brain.dy = -brain.dx, -brain.dy
            end
            if landed then
                -- vapaa paikka laskeutua? (ei toisen olennon tai seinän päällä)
                if level.rng:random() < e.nutChance then
                    -- pähkinä ruudun keskelle, ettei se osu viereiseen puuhun
                    local nx, ny = map:tileCenter(tx, ty)
                    level:spawn("nut", nx, ny)
                    level:spawn("sapling", nx, ny)
                end
                return "run"
            end
            if brain.time > 4 then return "run" end
        end,
        exit = function(e, level, brain)
            e.collider.ghost = false
            e.flying = false
            -- jos jäi seinän sisään, siirretään lähimpään vapaaseen ruutuun
            local map = level.map
            local tx, ty = map:toTile(steer.center(e))
            if map:isSolid(tx, ty) then
                for r = 1, 4 do
                    for dy = -r, r do
                        for dx = -r, r do
                            if not map:isSolid(tx + dx, ty + dy) then
                                local x, y = map:tileCenter(tx + dx, ty + dy)
                                e.pos.x, e.pos.y = x - e.size.w / 2, y - e.size.h / 2
                                level.bump:update(e, e.pos.x, e.pos.y)
                                return
                            end
                        end
                    end
                end
            end
        end,
    },
}

function B.onHitWall(e, tx, ty, normal, level, brain)
    if brain.state == "run" then return "glide" end
end

return B
