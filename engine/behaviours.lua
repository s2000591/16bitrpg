-- Olentojen käytös tilakoneina.
--
-- Käytösmoduuli on tiedosto behaviours/<nimi>.lua. Olento käyttää sitä, kun
-- sen prefabissa on behaviour = "<nimi>". Moduulin muoto:
--
--   local B = {}
--   B.initial = "wander"                 -- aloitustila
--   B.states = {
--       wander = {
--           enter  = function(e, level, brain) end,        -- valinnainen
--           update = function(e, dt, level, brain)
--               if ... then return "charge" end            -- palauta uusi tila
--           end,
--           exit   = function(e, level, brain) end,        -- valinnainen
--       },
--   }
--   -- valinnaiset koukut:
--   function B.onHitWall(e, tx, ty, level, brain) end
--   function B.onTouch(e, other, level, brain) end
--   function B.onHurt(e, amount, source, level, brain) end
--   function B.onDeath(e, killer, level, brain) end
--   return B
--
-- brain on olennon oma muistitaulu: brain.state, brain.time (aika tilassa)
-- ja mitä tahansa muuta käytös haluaa muistaa.
local behaviours = {}

function behaviours.get(name)
    return require("behaviours." .. name)
end

local function brainOf(e, level)
    local brain = e.brain
    if not brain then
        local mod = behaviours.get(e.behaviour)
        brain = { state = nil, time = 0 }
        e.brain = brain
        if mod.init then mod.init(e, level, brain) end
        behaviours.setState(e, mod.initial, level)
    end
    return brain
end

function behaviours.setState(e, name, level)
    local mod = behaviours.get(e.behaviour)
    local brain = e.brain
    if brain.state then
        local old = mod.states[brain.state]
        if old and old.exit then old.exit(e, level, brain) end
    end
    assert(mod.states[name], "Behaviour '" .. e.behaviour .. "' has no state '" .. tostring(name) .. "'")
    brain.state = name
    brain.time = 0
    local st = mod.states[name]
    if st.enter then st.enter(e, level, brain) end
end

function behaviours.update(e, dt, level)
    local brain = brainOf(e, level)
    local mod = behaviours.get(e.behaviour)
    brain.time = brain.time + dt
    local st = mod.states[brain.state]
    local nextState = st.update and st.update(e, dt, level, brain)
    if nextState and nextState ~= brain.state then
        behaviours.setState(e, nextState, level)
    end
end

-- Kutsuu koukkua, jos olennolla on käytös ja käytöksessä koukku
function behaviours.hook(e, hookName, level, ...)
    if not e.behaviour then return end
    local mod = behaviours.get(e.behaviour)
    local fn = mod[hookName]
    if fn then
        local brain = brainOf(e, level)
        local args = { ... }
        table.insert(args, level)
        table.insert(args, brain)
        local nextState = fn(e, unpack(args))
        if type(nextState) == "string" and nextState ~= brain.state then
            behaviours.setState(e, nextState, level)
        end
    end
end

return behaviours
