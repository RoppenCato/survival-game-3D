# The winter ice: how it stands

Norm made the ice (`game/src/ice.gd` with `shaders/ice.gdshaderinc`: how thick, how it looks, what breaks it); Angus, GD him on it (`game/src/frost.gd`, `Frost`), 2026-12-28.
Robin's rules are in `docs/ice.md`; the numbers are the 2D game's (`Ice.DEF`). **Built, not Checked.**

- **It is a floor to him** (`Frost.top`, asked by `hero.gd` where he asks for decks). Out there he may go further than a swimmer does, 165 m from land.
- **Thin ice** creaks twice, cracks once and gives way under one who moves; standing is always safe. **Nobody goes through unwarned** (mine): at least 0.45 s between each, so 1.4 s from the
  first creak to the water in a full sprint (on 0.12 to 0.3; with the 2D game's numbers alone it was 0.3 s), 2 s at a run, 1.5 to 4 s at a walk.
- **Through it:** 8 health at once and 2.5 a second in the winter water, everywhere in winter (also off the beach). What he carried is left on the ice behind him. Swimming against ice that
  holds (0.3 and over) he climbs out; thinner ice breaks before him, 0.42 s and 3 stamina a piece.
- **A hole** (E with an axe or a pick, ice of 0.35 and over, five strokes); with the rod the line goes down in the nearest hole he looks at within 5.6 m. By morning it has healed.
- **Boats lie frozen in:** no prompt until spring. Frozen in with him aboard, she stops and E is "Step out on the ice". In spring a boat left far out comes in by herself (`Hull.adrift`, 1.5 m a second), and if he
  has walked over the ice to another island, the rowing boat comes to him there (`c1.over`, `Play.boat_to`). A fall in winter does not move her (all mine).
- **Spring while he stands far out:** the water carries him home from any distance (`Frost.homeward`, 2.4 m/s): 148 m in a minute, about 20 to 30 health.
- **A save on the ice** is opened on ice that carries (`Ice.settle`). Nothing is built through it. What lay on it in spring washes in to where he can reach it.
- **What dies or is put down on the ice lies on it** (`Frost.bed`).
- **The great shadows** pass under him there too (`deep.gd`).

Tried by script: `sh tools/play.sh play1 ice` (stands, cuts, fishes, breaks through, climbs out) and `qa_winter` (the save, the boats, spring, what is laid down, arrows, falls). The ice has sounds of its own (Doug, SD, `docs/state/sound.md`): a creak that rises, a sharp crack, the breaking, the axe, and far out it sings. Not built: wolves on the ice, tracks, the thaw, skates.
For Robin to feel: whether the three creaks are warning enough, and how harsh the cold is.
