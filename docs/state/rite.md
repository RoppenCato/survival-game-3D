# The rite: the blót as a scene

`game/src/rite.gd` (`Rite`), built 2026-12-29 after Robin: "Take special care of the ritual, its in 3D now so it needs A LOT OF UPDATES. The lightning looked horrible. The stones that got
raised looked bad, the scene doesnt look very epic. (update chapter 1 ritual as well)." **What is here is mine** unless marked; nothing of it Checked. How runes work is `runes.md`, whose blót it is and what is said `chapter-1.md`.

- **One scene, two callers:** `Rite.hold(altar, offer, how, taken)`, the runes on offer by name; `taken` is called with the one he took ("" if there was none to offer). `Ch1.dusk` holds the village's,
  `Runes.hold` his own. `how`: `village` (the people, and one stone of two is written in by the lightning itself), `own`, `brief` (from the second time), `next` (the season to come), `word` (called with 0 to 5 at its
  moments), `over`. `PLAN` in `rite.gd` has every moment in seconds; `AFTER` what comes when a stone is taken.
- **He walks about all the time.** Three held pictures (the beginning, the rising, the stroke) are straight cuts; a key, a click or the wheel sends his own eye back at once (`Rite.skip`), running keys run. The side is chosen so that he does not
  stand in the picture (`_open_side`).
- **Nothing is lost by waiting or leaving:** the stones wait for him; the storm, its music and hush fade between 35 and 70 m (`Rite.here`). The broken stones, blood and scorched turf lie until morning.

## What happens, and its sounds

Seconds from the start: the village's / his own the first time / his own later. Sounds are Doug, SD's (`sound-names.md`); a name that is missing is silent.

| When | What is seen | Sound |
| --- | --- | --- |
| 0 | Dusk at once: a red band low in the sky, fires lit in the bowls. In the village the people come with torches and stand in a ring, a drum, a lur | `Snd.rite` from 0, `torch_on`, `drum`, `lur` |
| 7 to 20 | The blood fills the hollow of the stone, runs down the front and out along the ground to where the stones will come; in the village Hallveig sprinkles stones, posts and people with a twig | `drip`, `blood_run` |
| 13 to 33 / 12 / 6 | The clouds close and turn slowly round one eye over the altar; leaves, embers and cloth in the wind; far lightning | `thunder`, `Snd.rite` rising |
| 33.6 / 24 / 9 | The stones: the turf swells, cracks, sods tip off, a rough slab comes up leaning and rights itself with a knock. The sign and the band round it fill with blood | `stone_rise` (3.6 s, the knock at 3.1), `rune_fill` |
| 40 to 47.6 (village) | Everything holds its breath, then the stroke | `rite_rise` 7.9 s before `bolt`, `Snd.rite(-1)`, `Snd.quiet` |
| from 32 / 14 (his own) | He looks at a stone and it wakes; its name and what it does stand by it; E takes it, however long he waits | `rune_look` |
| the stroke (47.6; his own 2.7 s after he took it) | Out of the eye of the wheel. It breaks the others in pieces that fly and lie there, and burns the sign he chose white, then red. The village draws back, all but Hallveig | `bolt`, `stone_shatter`, `crowd_breath` |
| after | What was red in the stone goes into his hand (his own). The rain stops, the clouds open, stars; the first leaves, snow or blossom of the season to come drift by | `rune_take`, `Snd.rite(-1)`, `rite_voice` |

Whole: about 64 s in the village to the feast, 34 s to the choice at his own altar the first time, 15 later.

- **The village's Ár stone stands for good** where the lightning wrote it; he lays his hand on it (E) for the gift. Then the people carry their torches to the meal.
- **The sky, the light:** `rite_sky.gdshader` is the wheel of cloud (one card, drawn after the clouds), `Rite.shade` the light over the sky's own; the weather's storm runs under it, snow in winter, rain otherwise.
- **The bolt is `bolt.gd`** (the weather's, the rite's and the runes'), made anew 2026-12-29 after Robin's "The lightning looked horrible". **It is a drawing, made as it is seen** and hung up by the card between where it strikes and its place in the
  sky as they stand to the eye when it comes: real ones near by are mostly over one's head, and there a path in the world is a knot. The trunk goes down 300 steps, wanders in five sizes (`WANDER`), never more than 49 degrees from straight down; a
  fork leaves at 20 to 42 degrees, goes down and out, ends before it meets another, dies out thin (`bolt_look rule` counts all this over forty). Its core is as thick as an arm (20 cm at the ground for the great one, half in the sky), round it a violet light
  and a wide faint one in the air, both falling off to nothing.
  **Its time:** 0.11 s a faint leader; 0.085 s at full light, the strongest thing in the picture; two or three weaker beats without the forks, never dark between them; at 0.5 s it is over, and for half a second all is darker than before (`Bolt.dim`). The old channel glows out in uneven lumps, each at its own pace.
  While it stands it is the land's light, from its own side, with sharp shadows. Sparks fly in arcs, bounce and lie glowing (`bolt_sparks.gdshader`). The flash is never a white screen.
- **The strokes come out of the wheel** (`_hub`, `_rooted`): its eye flickers from within for a second and a half before (`_gathers`), and lights up round the root. The village's third picture stands further back and looks higher than the first version's, so
  that eye, stroke, stone and people are in it at once.
- **Dust takes the ink of what stands behind it** (`Dust.veil`, `Ink.veils`, up to three clouds, from size 1.1): the lines are drawn last, by what is solid, and stood hard through it. A stone's dust is thinner than earth's, and lifts.
- **The altars as places:** the village's has eight grey stones in a ring, four fire bowls, posts, three poles with skulls and cloths; his own a flat stone with a hollow and a cut in it, two bowls and two poles. **His library
  stands round it as small stones** (Robin), in bows, on free ground only (`Runes._stands`).
- **Models** by `tools/sculpt/rite.py` (`rite_bands.py` draws the runes of the bands: rows of the younger futhark, no words): `blotStone_1..5` and their six pieces each, `riteRing_*`, `riteSod_*`, `riteBowl`, `ritePole_*`, `altar`, `altarOwn`,
  `lur`, `riteDrum`, `blodTwig`, `blodBowl`.
- **Looking and testing:** `bot=rite_look only=village|own|brief|stone season=winter every=2 from= to= place=1`; `only=rules` its rules. Others: `play1 blot,altar`, `qa_rite`.
- **Frame time** (2026-12-29, 3440 by 1440, `only=frames which=village|own`, two to four other games running on the card; **with the card free the village's 83 to 99, no frame over 28 ms**): the village's 73 to 86 a second from beginning to end, no frame over 33 ms once it has begun; his own 60 to 68, about 40 for
  ten seconds in which the card was busy with others (not measured with the card free). Every kind of the bolt is drawn once as the game begins (`Bolt._begin`); without it the first stroke stood still for 129 ms.
- **Pictures:** `docs/pictures/2026-12-29/rite-stroke-village.jpg`, `rite-sign-written.jpg`, `rite-stroke-winter.jpg`.
- **Left out (mine):** a child that hides (there are no children in the game yet), and the hird at his own altar beyond Arnor's word.
