-- Ammus: lentää suoraan, katoaa seinään. Osuessaan hidastaa (slowOnHit) tai
-- vahingoittaa (damageOnHit).
local B = {}
B.initial = "fly"
B.states = { fly = { update = function() end } }

function B.onHitWall(e, tx, ty, normal, level)
    level:remove(e)
end

function B.onTouch(e, other, level)
    if other == e.owner or other.faction == e.faction or not other.health then return end
    if e.slowOnHit then other.slowed = e.slowOnHit end
    if e.damageOnHit then level:hurt(other, e.damageOnHit, e, 60) end
    level.events.emit("projectile_hit", e, other)
    level:remove(e)
end

return B
