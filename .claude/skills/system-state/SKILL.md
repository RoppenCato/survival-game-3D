---
name: system-state
description: Before building or changing any system of the 3D game (movement, combat, building, the world, raids, villages, runes, art, sound), read how the 2D game and the browser 3D version did it and how it stands here, and after the change write down what is now true. Use whenever a game system is worked on.
---

# How each system stands

1. **How it stands here:** `docs/state/<system>.md`, if it exists. A system gets this file when it is first built in this project.
2. **How it was decided and worked out in 2D:** `docs/state-2d/`, with the rules and numbers:

| File | What it covers |
| --- | --- |
| `game.md` | chapter 0, gathering, the bag, crafting, building, home, the year, weather, swimming, day and night, food, beasts, the cave, runes, the hird, villages, boats, the sea, fishing, the map, the UI |
| `combat.md` | the fight |
| `raids.md` | men, towns and raids |
| `destruction.md` | breaking, burning, mending |
| `world.md` | the islands, mountains, caves, villages |
| `art.md`, `sound.md`, `pages.md` | the studios' pipelines, the 2D pages |
| `claude-2d.md` | the 2D project's CLAUDE.md, with "How the game fits together": what each system touches |

3. **How the browser 3D version did it:** `reference/browser3d/README.md`, then its `src/`. A file name in the 2D docs (`src/combat.js`) is under `reference/2d/`.
4. **After the change**, write what is now true in `docs/state/<system>.md`: what it does, its numbers, whose decision (Robin's with the date, or "mine"). Update the system's line in `docs/chapters.md`, "Where each item stands in 3D", and the chapter's checklist. A change to the direction or a decision of Robin's goes in `CLAUDE.md`.

Never change `docs/state-2d/` or `reference/`: they are a record.
