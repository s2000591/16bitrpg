# Roadmap (draft)

Carried over from the dungeon prototype's "from sandbox to RPG" plan.

## Engine status

The first engine version exists (see ENGINE.md): game state stack,
levels from generated + Tiled maps, creatures as data with behaviours as
state machines, free movement with collisions, real-time combat, field of
view, path finding, events and flags, hot reload.

## Systems needed, roughly in order

1. **Game states** (menu, depot/hub, level, dialogue) and switching between
   them.
2. **Several levels**: loading and switching levels, mixing generated and
   handmade parts (e.g. a generated labyrinth around a handmade centre room).
3. **Creatures as data**: creature types defined as data, behaviour built from
   components (movement, pathfinding, attributes / HP).
4. **Saving and loading**.
5. **Text and dialogue**: NPCs, rumours, the robot's observation log. Keep
   texts in separate data files rather than in the code.
6. **Quests and flags** ("minotaur understood", "cable break found").

## Already explored in the dungeon prototype

Maze generation (depth-first digging), BFS pathfinding, a smooth-scrolling
camera, separate layers for terrain, creatures and effects, and creature
behaviour: rats, a wizard that zaps rats, a minotaur that charges and stuns
itself on walls, shrews that dig through walls.

Planned there but not done: Dijkstra maps, field of view, falling rubble when
too much has been dug, player bombs, a shared game clock (pause), tasks that
can be solved in many ways.

## First slice

The **minotaur level** (details in STORY.md).

## Reference games

- **Caves of Qud**: generated world plus handmade story, places and quests
- **Cogmind**: robot protagonist in a robot ecosystem
- **Outer Wilds**: progression based on knowledge
