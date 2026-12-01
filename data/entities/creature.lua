-- Perusolento, jonka muut olennot perivät (extends = "creature").
return {
    collider = {},          -- mukana törmäyksissä (bump)
    faction = "wild",       -- vahinko osuu vain eri factioniin
    z = 1,                  -- piirtokerros
    deathEffect = "puff",   -- kuollessa syntyvä efekti
}
