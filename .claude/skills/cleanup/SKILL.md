---
name: cleanup
description: The project cleanup Robin asks for ("do a cleanup", "time to declutter"). Archive what is no longer used, bring the documentation up to date with the game as it is, and go through every test scene and editor one by one. Use when Robin says cleanup, clean up, declutter or tidy the project.
---

# The cleanup

Robin's three parts (2026-10-26): archive what is unused, read the docs and update them, go through the editors one by one. Do all three
without asking, commit each on its own, one report at the end. **Deleting for good waits for Robin's word**: things are moved.

0. **Before:** `git status` clean; read `CLAUDE.md`, `docs/state/`, `docs/chapters.md` and the last cleanup's commit.
1. **Archive:** finished docs to `docs/archive/` with `git mv`, every reference rewritten (`grep -rn "<name>.md"` over `CLAUDE.md`, `docs/`,
   `game/`, `tools/`, `.claude/`). Unused code, tools and assets to `archive/` at the root, kept by path, with a `README.md` saying what, when and why, and a `.gdignore`.
   A script, scene or resource in `game/` is unused when no other file names its path or its `uid://`; check both, and code that builds a path from
   parts. Settled switches and dead branches are removed from the code, never commented out. Run the checks after each removal.
2. **Docs:** every file, name and number that `CLAUDE.md` and `docs/state/` give exists and is true; rewrite, never append a dated paragraph. Robin's
   decisions keep their marks. `docs/chapters.md` ("Where each item stands in 3D"), the checklists, `decisions.md` and `next-up.md` are current. Each
   doc's top says decided, waiting, or finished.
   `docs/state-2d/` and `reference/` are a record and stay as they are.
3. **Test scenes and editors:** open each, press everything once, no errors in the log; it runs the game's own code and numbers; nothing offered
   for a thing decided or gone; choices visible as chips and tiles in sections.
4. **Finish:** the checks named in `CLAUDE.md`, "Commands and how it is built"; start the game once; commit (and push, if there is a repository); report what was
   moved, what changed, what waits for Robin.
