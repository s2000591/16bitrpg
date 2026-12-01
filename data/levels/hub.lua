-- Teleporttihuone: täältä pääsee kaikkiin kenttiin. Kartta on Tiledissä
-- (data/maps/hub.tmj, tehty tools/make_maps.py:llä).
return {
    name = "Transit hub",
    title = "TRANSIT HUB",
    map = { tiled = "data/maps/hub.tmj" },
    returnPad = false,
    persistent = false,   -- teleporttihuone ei muista tilaansa
}
