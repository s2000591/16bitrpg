-- Tehtävät ja esineet.
--
-- Tehtävä on tiedosto data/quests/<id>.lua:
--   return {
--       title = "The bull head",
--       giver = "Old Aino",
--       steps = {
--           { text = "Find the bull head in the labyrinth", done = function(flags) return flags.get("seen.minotaur") end },
--           { text = "Report back to Aino", done = function(flags) return flags.get("aino.reported") end },
--       },
--       reward = function(flags, level) flags.add("item.nut", 3) end,  -- valinnainen
--   }
-- Tila on lipuissa: quest.<id> = "active" | "done", quest.<id>.step = numero.
-- Esineet ovat lippuja: item.<nimi> = määrä.
local flags = require("engine.flags")
local events = require("engine.events")

local quests = { defs = {} }

function quests.get(id)
    local q = quests.defs[id]
    if not q then
        q = require("data.quests." .. id)
        q.id = id
        quests.defs[id] = q
    end
    return q
end

function quests.state(id) return flags.get("quest." .. id) end
function quests.isActive(id) return flags.get("quest." .. id) == "active" end
function quests.isDone(id) return flags.get("quest." .. id) == "done" end

function quests.start(id)
    if quests.state(id) then return end
    local q = quests.get(id)
    flags.set("quest." .. id, "active")
    flags.set("quest." .. id .. ".step", 1)
    events.emit("message", "NEW TASK: " .. q.title, 4)
    events.emit("quest_started", id)
end

-- Aktiiviset tehtävät listana { id, title, stepText }
function quests.active()
    local list = {}
    for key, value in pairs(flags.values) do
        local id = key:match("^quest%.([%w_]+)$")
        if id and value == "active" then
            local q = quests.get(id)
            local step = q.steps[flags.get("quest." .. id .. ".step", 1)]
            table.insert(list, { id = id, title = q.title, step = step and step.text or "" })
        end
    end
    table.sort(list, function(a, b) return a.id < b.id end)
    return list
end

-- Tarkistetaan aktiivisten tehtävien vaiheet (kutsutaan säännöllisesti)
function quests.update(level)
    for key, value in pairs(flags.values) do
        local id = key:match("^quest%.([%w_]+)$")
        if id and value == "active" then
            local q = quests.get(id)
            local stepKey = "quest." .. id .. ".step"
            local i = flags.get(stepKey, 1)
            local step = q.steps[i]
            while step and step.done(flags, level) do
                i = i + 1
                flags.set(stepKey, i)
                step = q.steps[i]
                if step then events.emit("message", "TASK UPDATED: " .. step.text, 4) end
            end
            if not step then
                flags.set("quest." .. id, "done")
                events.emit("message", "TASK COMPLETE: " .. q.title, 5)
                if q.reward then q.reward(flags, level) end
                events.emit("quest_done", id)
                return quests.update(level) -- lippuja muuttui kesken läpikäynnin
            end
        end
    end
end

function quests.give(item, amount)
    flags.add("item." .. item, amount or 1)
end

function quests.has(item, amount)
    return flags.get("item." .. item, 0) >= (amount or 1)
end

function quests.take(item, amount)
    flags.add("item." .. item, -(amount or 1))
end

return quests
