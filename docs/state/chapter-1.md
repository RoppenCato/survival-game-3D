# Chapter 1's own things: how they stand

Angus, GD, 2026-12-28. Code: `game/src/ch1.gd` (`Ch1`), its cave in `cave.gd` (Bruce), its ship in `ship.gd` (Glenn). Carried over from the browser version's `ch1.js`.
Its state is `Play.S.c1`.

- **The village:** Old Aslak and his brother in the cave (Hogni and the adze), Hallveig and the blót: a wolf carried onto the stones, "Wait for dusk", the rite, a rune stone to take up,
  autumn in the morning.
  While the rite is said the eye goes slowly round the stones over the heads of those who stand there (`Ch1.watch`, 26 s; mine), the glass is clear and he stands still; at the thunder's end it
  comes back to him. The same at his own altar for the first 8 s, before the stones come up. The lightning is the weather's (`Weather.strike_at`).
- **The islands:** clues heard from people put a `?` on the map (`CLUES`); the lookout on the mountain shows every island; Jorunn's swaps, Gamli's lesson and rod.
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
