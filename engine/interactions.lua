-- Vuorovaikutus: mitä tapahtuu, kun pelaaja painaa E olennon vieressä.
--
-- Olennolla on interact = { kind = "...", prompt = "Talk", ... }. Lajit:
--   talk      dialogi (dialogue = "aino")                  -> states/dialogue
--   lever     kääntää vivun (olennolla lever-komponentti)
--   teleport  vaihtaa kenttää (level = "forest")
--   melody    melodiakonsoli: soita koodi (code = {1,3,5}, channel = "x")
--   automaton soluautomaattipääte (puzzle = "glider")      -> states/automaton
--   read      kyltti tai muistiinpano (text = "...")
--   resonate  kristalli soi (note = 1..5)
--   custom    käytöksen onInteract-koukku
--
-- Uuden lajin saa lisäämällä funktion interactions.handlers-tauluun.
-- Pickup (pickup = { item = "nut" }) kerätään pelkällä koskettamisella.
local events = require("engine.events")
local signals = require("engine.signals")
local behaviours = require("engine.behaviours")
local quests = require("engine.quests")
local audio = require("engine.audio")
local flags = require("engine.flags")

local interactions = { handlers = {} }
local H = interactions.handlers

-- Pelitilan vaihdot pyydetään tapahtumalla, pelitila hoitaa ne
local function pushState(name, ...) events.emit("push_state", name, ...) end

function H.talk(e, player, level)
    e.facingPlayer = true
    pushState("states.dialogue", e.interact.dialogue, e)
end

function H.lever(e, player, level)
    e.lever.on = not e.lever.on
    audio.tone(e.lever.on and 660 or 440, 0.08, "square", 0.4)
    signals.set(e, e.lever.channel, e.lever.on)
    events.emit("lever_pulled", e)
end

function H.teleport(e, player, level)
    audio.tone(330, 0.4, "sine", 0.5)
    events.emit("change_level", e.interact.level)
end

function H.melody(e, player, level)
    pushState("states.melody", e)
end

function H.automaton(e, player, level)
    pushState("states.automaton", e.interact.puzzle, e)
end

function H.read(e, player, level)
    pushState("states.dialogue", { text = e.interact.text, speaker = e.interact.title or "SIGN" }, e)
end

function H.resonate(e, player, level)
    audio.note(e.interact.note or 1, "bell")
    e.anim = "lit"
    e.litTime = 0.6
    events.emit("crystal_rang", e, e.interact.note)
end

function H.custom(e, player, level)
    behaviours.hook(e, "onInteract", level, player)
end

function interactions.run(e, player, level)
    local h = H[e.interact.kind]
    if h then h(e, player, level) end
    events.emit("interacted", e, player)
end

-- Poiminta koskettamalla
function interactions.pickup(e, player, level)
    local p = e.pickup
    quests.give(p.item, p.amount or 1)
    audio.tone(990, 0.08, "square", 0.4)
    level:message("+" .. (p.amount or 1) .. " " .. (p.name or p.item), 2)
    if p.flag then flags.set(p.flag) end
    events.emit("picked_up", e, p.item)
    level:remove(e)
end

return interactions
