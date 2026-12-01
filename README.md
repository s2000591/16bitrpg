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

On Windows, `print()` output is not shown by default. Run with `lovec.exe`
(the console version in the LÖVE install folder) or set `t.console = true` in
`conf.lua`.

## Tools

- **LÖVE** (bundles LuaJIT, so no separate Lua install is needed)
- **VS Code** with Lua (LuaLS), Local Lua Debugger and Love2D Support
  (run the game with Alt+L)
- **Tiled** for maps, **Aseprite / LibreSprite** for sprites,
  **Furnace Tracker** for SNES / Mega Drive style music
- Libraries worth a look: STI (Tiled maps), anim8 (animation), bump.lua
  (collision), push (pixel-perfect scaling), classic / middleclass (classes)

LuaLS settings in `.vscode/settings.json`: `"Lua.runtime.version": "LuaJIT"`,
plus either the LÖVE addon (Addon Manager, needs git in PATH) or
`"Lua.diagnostics.globals": ["love"]`.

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
