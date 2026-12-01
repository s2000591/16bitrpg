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

function H.dialogue(e, player, level)
    -- laitteet, joilla on dialogi (työpenkki, säännönvalitsin)
    pushState("states.dialogue", e.interact.dialogue, e)
end

function H.program(e, player, level)
    pushState("states.program", e)
end

-- Malmikouru: robotin keräämä malmi pudotetaan liukuhihnalle
function H.deposit(e, player, level)
    local n = flags.get("item.ore", 0)
    if n <= 0 then
        level:message("CHUTE: NO ORE IN CARGO.", 2)
        return
    end
    quests.take("ore", n)
    local x, y = e.pos.x + e.size.w / 2, e.pos.y + e.size.h + 10
    for i = 1, n do
        level:spawn("ore", x + ((i - 1) % 3 - 1) * 4, y + math.floor((i - 1) / 3) * 4)
    end
    level:message("CHUTE: " .. n .. " ORE DEPOSITED.", 2)
    audio.tone(120, 0.3, "noise", 0.4)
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
    local amount = p.amount or 1
    if amount > 0 then quests.give(p.item, amount) end
    audio.tone(990, 0.08, "square", 0.4)
    level:message(amount > 0 and ("+" .. amount .. " " .. (p.name or p.item)) or (p.name or p.item), 2)
    if p.flag then flags.set(p.flag) end
    events.emit("picked_up", e, p.item)
    level:remove(e)
end

return interactions
