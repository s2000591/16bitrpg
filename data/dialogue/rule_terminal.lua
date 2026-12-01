-- Elävän labyrintin säännönvalitsin: robotti valitsee, millä säännöllä
-- labyrintti kasvaa. "Löydä sääntöjoukko, joka ratkaisee ongelman."
local function setRule(c, rule, name)
    for _, sim in ipairs(c.level.sims) do
        if sim.setRule then sim:setRule(rule) end
    end
    c.flags.set("living_maze.rule", rule)
    c.level:message("GROWTH RULE: " .. name .. " (" .. rule .. ")", 4)
end

return {
    start = "menu",
    nodes = {
        menu = {
            speaker = "GROWTH CONTROLLER",
            text = function(c) return "CURRENT RULE: " .. c.flags.get("living_maze.rule", "B3/S12345") .. ". SELECT NEW RULE." end,
            options = {
                { text = "MAZE (B3/S12345): CORRIDORS", effect = function(c) setRule(c, "B3/S12345", "MAZE") end },
                { text = "MAZECTRIC (B3/S1234): STRAIGHT CORRIDORS", effect = function(c) setRule(c, "B3/S1234", "MAZECTRIC") end },
                { text = "CORAL (B3/S45678): SLOW GROWTH", effect = function(c) setRule(c, "B3/S45678", "CORAL") end },
                { text = "ANNEAL (B4678/S35678): ROUND ISLANDS", effect = function(c) setRule(c, "B4678/S35678", "ANNEAL") end },
                { text = "STAGNATION (B/S012345678): FREEZE", effect = function(c) setRule(c, "B/S012345678", "STAGNATION") end },
                { text = "EXIT." },
            },
        },
    },
}
