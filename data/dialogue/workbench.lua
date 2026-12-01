-- Työpenkki: harkot -> työkalut.
local COSTS = { drill = 2, nailgun = 3, sonic = 4 }
local NAMES = { drill = "MINING DRILL", nailgun = "NAIL GUN", sonic = "SONIC PULSE" }

local function option(tool)
    return {
        text = string.format("FABRICATE %s (%d INGOTS)", NAMES[tool], COSTS[tool]),
        cond = function(c) return not c.flags.get("weapon." .. tool) end,
        effect = function(c)
            if c.quests.has("ingot", COSTS[tool]) then
                c.quests.take("ingot", COSTS[tool])
                c.flags.set("weapon." .. tool)
                c.level:message("NEW TOOL: " .. NAMES[tool] .. " (Q TO SWITCH)", 4)
            else
                c.level:message("INSUFFICIENT INGOTS.", 2)
            end
        end,
    }
end

return {
    start = "menu",
    nodes = {
        menu = {
            speaker = "WORKBENCH",
            text = function(c) return "FABRICATOR READY. INGOTS IN CARGO: " .. c.flags.get("item.ingot", 0) .. "." end,
            options = { option("drill"), option("nailgun"), option("sonic"), { text = "EXIT." } },
        },
    },
}
