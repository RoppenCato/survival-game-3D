# Chapter 1's own things: how they stand

Angus, GD, 2026-12-28. Code: `game/src/ch1.gd` (`Ch1`), its cave in `cave.gd` (Bruce), its ship in `ship.gd` (Glenn). Carried over from the browser version's `ch1.js`.
Its state is `Play.S.c1`.

- **The village:** Old Aslak and his brother in the cave (Hogni and the adze), Hallveig and the blót: a wolf carried onto the stones, "Wait for dusk", then the rite as
  a scene (`Rite`, `docs/state/rite.md`: since 2026-12-29, Robin: "update chapter 1 ritual as well"): the people come with torches, two stones rise, the lightning breaks one and writes Ár in the other. He lays his hand on it (E)
  and has the first rune; the stone stands there for good. The people go to their meal, and it is autumn in the morning. What is said and what it leads to stays in `ch1.gd` (`dusk`, `_says`, `_struck`).
- **Old Aslak's store** (Robin, 2026-12-30): from when he has the adze, E with him opens it (`aslaks_store.gd`, `ui/store.gd`); what he has to say of the story comes first, once. What he teaches is the shipwright's craft; the sail he shows for nothing when the time has come. After the craft what a ship may wear lies there, a thing at a time and dear (Robin, 2026-12-30; `Keels.EXTRA`, `docs/state/boats.md`), and what is bought leaves the shelf.
  What he trades by the day: three timber for a wolf's pelt (nine a day), a sailcloth for four leather (four), a rope for two leather (six), two tar for two sinew and four wood (four); goods and prices mine, dearer since Robin asked it. The quest before it says so as its reward. `bot=store_test pic=1`; the pictures `tools/ui/lessons.js`.
- **The way out needs the big island alone** (Robin, 2026-12-30): the first ship is a faering, three wolf pelts, some leather, wood and fibre in all (`docs/state/boats.md`, "Building one"). `bot=qa_whole` plays it so, every price paid. Salt, the loom and the flax, fish and the old pines are side roads now.
- **The islands:** clues heard from people put a `?` on the map (`CLUES`); the lookout on the mountain shows the big island alone (`world.md`, "The high places"); Jorunn's swaps, Gamli's lesson and rod.
- **Wolves of the night:** three or four hunt together after dark; none comes near a held torch.
- **The Old Man:** on his own island, slow and heavy; his hide, and his rune **Bear strength** in the stone beside him.
- **The claim stone:** laid, carved with six blows, filled with a wolf's blood, raised. Its ground reaches 32 m; a butcher's table can then be built there; Arnor comes over.
- **What may be built when** is `may_build`, and where not is `refuse`.

Played by script: `testing.md` says which parts pass. Not judged by Robin: all of it.

## After Wayne, QA's walk through the chapter (2026-12-28, `docs/testing/qa-4-wayne.md`)

- **Flax** grows only within 90 m of Ulfar's ruin (193 plants; `FIELDS` in `game/tests/settle.gd`), and there is no flint on the big island any more (two lay there).
- **The Old Man comes** at a walk to where flax is pulled (`Ch1.flax_pulled`, `Foe.bound`), from up to 190 m off; he turns on the hero only when he sees him.
- **Jorunn's price** is in the quest's own line; once she has said it the nearest beach with flint gets a `?` until he holds flint (`CLUES`, `_flint_known`).
- **The building slots** show what may be built already where a piece of his own still waits for the workbench (`Builder.six`).
- **On the big map** a `!` or `?` beyond the picture stands on its edge, with an arrow (`ui/signs.gd`).
- **After the village's blót** they gather at the fire with bowls for two and a half minutes, whatever the hour (`Folk.feast`): "Now we eat".
- **The hint under the small map** is set bolder, with a soft shade behind it (`ui/mini.gd`).
- **A chest a guest may use** stands by the butcher's table of the first village (`Indoors.GUEST`; mine): the bag was full the first evening, before he can build one.
