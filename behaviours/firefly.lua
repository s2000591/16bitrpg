-- Tulikärpänen: leijailee hitaasti, valaisee ympäristöään.
local B = {}
B.initial = "drift"
B.states = {
    drift = {
        update = function(e, dt, level, brain)
            brain.a = (brain.a or level.rng:random() * 6.28) + (level.rng:random() - 0.5) * dt * 4
            e.vel.x, e.vel.y = math.cos(brain.a) * e.speed, math.sin(brain.a) * e.speed
        end,
    },
}
return B
