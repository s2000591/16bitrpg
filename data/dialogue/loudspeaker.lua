-- Kylän kaiutin: korjattavissa, jos robotilla on kaiutinosa.
return {
    start = function(c)
        if c.flags.get("speaker.repaired") then return "playing" end
        if c.quests.has("part") then return "repair" end
        return "broken"
    end,
    nodes = {
        broken = { speaker = "LOUDSPEAKER", text = "A public address speaker. The cone is cracked. Label: 'MORNING ANTHEM 06:00. DO NOT SWITCH OFF.'" },
        repair = {
            speaker = "LOUDSPEAKER",
            text = "The cone is cracked. You have a matching speaker part.",
            options = {
                { text = "REPAIR.", next = "playing", effect = function(c)
                    c.quests.take("part", 1)
                    c.flags.set("speaker.repaired")
                    c.flags.set("robot.notes", math.max(c.flags.get("robot.notes", 3), 5))
                    local audio = require("engine.audio")
                    for i, n in ipairs({ 1, 3, 5, 3, 1 }) do audio.note(n, "sine") end
                end },
                { text = "LATER." },
            },
        },
        playing = { speaker = "LOUDSPEAKER", text = "*crackle* ...low, middle, high, middle, low... *crackle*  (Your buzzer recorded the melody: 1-3-5-3-1.)" },
    },
}
