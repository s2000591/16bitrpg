# 16bitrpg

A 16-bit style RPG made with Lua and [LÖVE](https://love2d.org). A hobby
project, started in December 2026.

The story and world come from my earlier Python/pygame roguelike sandbox
[s2000591/dungeon](https://github.com/s2000591/dungeon): a small, dutiful work
robot in a forgotten colony whose ecosystem of engineered creatures lost its
rhythm when shrews dug through a cable. See [STORY.md](STORY.md).

## Running

```
love .
```

All libraries are included in `lib/`, so nothing else needs installing.
`conf.lua` turns the console on, so `print()` output is visible on Windows.

The game starts in the **teleport hub**, which leads to every level.

**Controls**: WASD / arrows to move, Space or J to use the tool (attack,
drill...), Q to switch tool, E to interact, M to play the robot's buzzer
(notes 1-5), V for the robot's view, Tab for the observation log, T for time
acceleration, G for the population graph, N to toggle the ecosystem music,
Esc or P to pause, F11 fullscreen. A gamepad works too. The game saves
automatically (F8 wipes the save).

**Debug keys**: F1 colliders, F2 stats, F3 field of view on/off,
F4 teleport hub, F5 new level (new seed), F6 restart the same level.

Code changes are reloaded while the game runs (lurker), so behaviours can be
tweaked without restarting.

How the engine works: see **[ENGINE.md](ENGINE.md)** (in Finnish).
Map generators with pictures: **[GENERATORS.md](GENERATORS.md)**.
Levels, creatures, quests and puzzles: **[LEVELS.md](LEVELS.md)**.

## Tools

- **LÖVE** 11.5 (bundles LuaJIT, so no separate Lua install is needed)
- **VS Code** with Lua (LuaLS), Local Lua Debugger and Love2D Support
  (run the game with Alt+L). LuaLS settings are in `.vscode/settings.json`.
- **Tiled** for maps (save as .tmj, tile layer format CSV),
  **Aseprite / LibreSprite** for sprites,
  **Furnace Tracker** for SNES / Mega Drive style music

## How the code is made

The code is mostly written by AI (Claude). I edit things myself, e.g. creature
behaviour and puzzles.

## Decisions so far

- **Language**: code (names of variables, functions, files etc.) strictly in
  English; comments in Finnish
- **Movement**: free (not tile by tile)
- **Combat**: real-time
- **Maps**: generated parts and handmade Tiled maps together
- **Libraries**: use existing ones as much as possible
- **Resolution / pixel scale**: decided later. The game is not strictly
  16-bit, so it can make use of modern machines.
- **Engine structure**: as flexible as possible, because not everything the
  game needs is known yet

## Plans

- **Music**: I compose it myself. One leitmotif (the colony's old anthem)
  across the game, a different style per area (see STORY.md).
  - Adaptive music: songs made of layers whose volumes follow the game state,
    e.g. the minotaur's distance. Intense A section while it charges, lighter
    B section while it is stunned.
- **Levels**: very different from each other, born where ecosystems have
  collided. First slice: the **minotaur labyrinth**.
- **Creatures** that follow their own simple rules, so situations emerge that
  nobody scripted. Understanding a creature's rules is the player's power.
- **Systems**: see [ROADMAP.md](ROADMAP.md).
