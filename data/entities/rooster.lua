-- Kukko: kanojen järjestäytynyt johtaja (tai niin se luulee).
return {
    extends = "chicken",
    displayName = "The Rooster",
    behaviour = "villager",
    collider = { blocks = true },
    homeRadius = 2,
    interact = { kind = "talk", prompt = "Talk to rooster", dialogue = "rooster" },
    sprite = { tint = { 1, 0.6, 0.4 } },
}
