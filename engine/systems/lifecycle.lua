-- Ravintoverkko: lisääntyminen ja nälkä.
--
--   breeds = { every = 8, chance = 0.4, cap = 30, partner = 40 }
--       joka every sekunti chance todennäköisyydellä syntyy poikanen, jos
--       saman lajin edustaja on partner-säteellä ja lajia on alle cap
--   hunger = { max = 40, eats = { "rat", "shrew" } }
--       nälkä kasvaa; ilman ateriaa max sekunnissa olento kuolee nälkään.
--       Ateria = eats-listan olennon tappaminen (Level:kill nollaa nälän).
--
-- Saalistajat ja saaliit heilahtelevat kuin Lotka-Volterran mallissa:
-- rottia tulee lisää, käärmeet lihovat ja lisääntyvät, rotat vähenevät,
-- käärmeet nääntyvät... Populaatiot kirjataan level.population-tauluun
-- (G näyttää käyrän).
local tiny = require("lib.tiny")
local steer = require("engine.steer")

return function(level)
    local system = tiny.processingSystem()
    system.filter = tiny.requireAny("breeds", "hunger")
    local counts = {}

    function system:preProcess(dt)
        counts = {}
        for _, e in ipairs(level.ecs.entities) do
            -- vain elävät olennot (ei efektejä, esineitä eikä pelaajaa)
            if e.prefab and not e.removed and e.behaviour and e.health and not e.player then
                counts[e.prefab] = (counts[e.prefab] or 0) + 1
            end
        end
        level.populationTimer = (level.populationTimer or 0) + dt
        if level.populationTimer >= 1 then
            level.populationTimer = 0
            level.population = level.population or { series = {}, t = 0 }
            local pop = level.population
            pop.t = pop.t + 1
            for name, n in pairs(counts) do
                if not pop.series[name] then pop.series[name] = {} end
            end
            for name, ser in pairs(pop.series) do ser[pop.t] = counts[name] or 0 end
        end
    end

    function system:process(e, dt)
        if e.dead or e.removed then return end
        local h = e.hunger
        if h then
            h.t = (h.t or 0) + dt
            if h.t > h.max then
                level.events.emit("starved", e)
                level:kill(e, nil)
                return
            end
        end
        local b = e.breeds
        if b then
            b.t = (b.t or level.rng:random() * b.every) + dt
            if b.t >= b.every then
                b.t = 0
                local fed = not h or h.t < h.max * 0.5   -- vain kylläinen saalistaja lisääntyy
                if fed and (counts[e.prefab] or 0) < b.cap and level.rng:random() < b.chance then
                    local cx, cy = steer.center(e)
                    local partner = level:nearby(cx, cy, b.partner or 40, function(o) return o ~= e and o.prefab == e.prefab end)[1]
                    if partner then
                        local tx, ty = level.map:toTile(cx, cy)
                        for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
                            if not level.map:isSolid(tx + d[1], ty + d[2]) then
                                local x, y = level.map:tileCenter(tx + d[1], ty + d[2])
                                level:spawn(e.prefab, x, y)
                                counts[e.prefab] = (counts[e.prefab] or 0) + 1
                                level.events.emit("born", e.prefab)
                                break
                            end
                        end
                    end
                end
            end
        end
    end

    return system
end
