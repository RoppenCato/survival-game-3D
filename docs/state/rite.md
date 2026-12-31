# The rite: the blót as a scene

`game/src/rite.gd` (`Rite`), built 2026-12-29 after Robin: "Take special care of the ritual, its in 3D now so it needs A LOT OF UPDATES. The lightning looked horrible. The stones that got
raised looked bad, the scene doesnt look very epic. (update chapter 1 ritual as well)." **What is here is mine** unless marked; nothing of it Checked. How runes work is `runes.md`, whose blót it is and what is said `chapter-1.md`.

- **One scene, two callers:** `Rite.hold(altar, offer, how, taken)`, the runes on offer by name; `taken` is called with the one he took ("" if there was none to offer). `Ch1.dusk` holds the village's,
  `Runes.hold` his own. `how`: `village` (the people, and one stone of two is written in by the lightning itself), `own`, `brief` (from the second time), `next` (the season to come), `word` (called with 0 to 5 at its
  moments), `over`. `PLAN` in `rite.gd` has every moment in seconds; `AFTER` what comes when a stone is taken.
- **It was played by Robin (2026-12-29): "It was cool and worked but had lots of bugs. There was fire spawned in the air, scenes kept skipping weirdly. The one holding the ritual had a questionmark during."** What was wrong and how it
  stands since is under "One line of time", "Every fire" and "The glass" below; `qa_scene` looks at every frame for the three.
- **The beast stays on the stones when it is over** (Robin, 2026-12-31: "after the ritual you should be able to bring it to the butcher table to butcher it"), the village's altar and his own (`offered.gd`): "Take it up" with E, and it is his as any he felled. Kept in the save (`c1.lain`);
  not fetched, it is gone the day after the next night and only while he is 45 m off (mine); another laid there, or the stones taken away, sets it down beside them. `bot=altar_wolf`, `bot=lain_saved`.
- **No beast comes near while it goes on** (mine, `_keep_off`): what hunts within 30 m of the altar runs from the storm. When the scene is over and he has walked 11 m from the stones, the wild is the wild again.
- **Nothing is lost by waiting or leaving:** the stones wait for him; the storm, its music and hush fade between 35 and 70 m (`Rite.here`). The broken stones, blood and scorched turf lie until morning.

## One line of time, one way of the eye (mine)

- **The scene is shown to him whole and without a cut.** The eye leaves him in the dark of the beginning, glides along one curved way through the points of `PLAN.<which>.eye` (each: when, where, what it looks at, in the altar's own measures) and
  comes home to where he sees from (`home`, `HOMEWARD`). At the stroke of his own altar it goes out once more and home (`AFTER.eye`, `AFTER.out`). `view.shows = {eye, k}` is led by it frame by frame. The fastest it goes is 5.1 m and 0.73 rad a second,
  and that only on the way home; it was six straight cuts of 4 to 8 m, and any key made another.
- **While it is shown he stands still and no key does anything to it** (nor a click, the wheel, Tab, M, L or B). Esc is the menu, behind which everything stands. **E held for 0.8 s goes on**, under a short dark, to where he is needed again: in the village the
  stone written, at his own altar the stones standing, never past his choice. Told only if he presses something ("Hold to go on", low at the right, `ui/go_on.gd`).
- **Which side the eye goes is chosen before it begins** (`_free_way`, `_has_room`): left or right, nearer or higher, so that no trunk, wall, roof, rock, he himself or the ground is in its way. Where neither side has room (a steep slope, a thicket)
  he keeps his own eye and may look about. `Rite.why` says what was in the way.
- **One clock.** `Rite.t`, then `Rite.since` from the choice or the stroke: real time, with what the game leaves out of a slow frame (`Rite.owed`), in steps small enough that no turn is passed over. All that comes at a time hangs on it (`_once`, `_soon`, `how.word`:
  "eat", "named", "go", "still"), nothing on `Play.later`. The hour goes on from the dusk of the scene to 22.3 under the last of the storm, so the sky never turns back from night to evening.

## Every fire burns on something (mine)

- `_burns` puts a flame in a bowl (`BOWL` over its foot) and nowhere else; his own altar has two small lamps beside it and two great bowls out before it, all of stones standing on the ground, kept through snow, slope and floor (`dress_own`, `STANDS`; what finds no free ground is not
  there, and has no fire). A bowl's fire goes out with the bowl. Sparks rise only from what burns, in the size of the fire (`rite_air.gdshader`, `fires`).
- **A torch's flame hangs on the torch in the hand** (`TIP`) and is there only while the hand holds it; those who stand hold it up and out from the face, and at the stroke, when they bend, out behind them (never nearer the head than half a metre). They carry it to the meal and lay it by when they stand there. One called from his meal lays the spoon by first.

## The glass (mine)

- **`Rite.quiet()`: the scene has the glass to itself.** Bars, belt, little map, tracker, keys and news fade out with the dark and come softly back (`Hud.back`); no "!" or "?" over anybody, nor on the maps (`Quests.marks()` is empty), nobody can be spoken to, and
  E offers only what is of the rite (`Rite.asks_him`). The news waits until it is over. He who has walked 11 m from his waiting stones has the glass back.
- **Afterwards "?" stands over the written stone, not over Hallveig**, until he has laid his hand on it.

## What happens, and its sounds

Seconds from the start: the village's / his own the first time / his own later. Sounds are Doug, SD's (`sound-names.md`); a name that is missing is silent.

| When | What is seen | Sound |
| --- | --- | --- |
| 0 | Dusk at once: a red band low in the sky, fires lit in the bowls. In the village the people come with torches and stand in a ring, a drum, a lur | `Snd.rite` from 0, `torch_on`, `drum`, `lur` |
| 7 to 20 | The blood fills the hollow of the stone, runs down the front and out along the ground to where the stones will come; in the village Hallveig sprinkles stones, posts and people with a twig | `drip`, `blood_run` |
| 13 to 33 / 12 / 6 | The clouds close and turn slowly round one eye over the altar; leaves, embers and cloth in the wind; far lightning | `thunder`, `Snd.rite` rising |
| 33.6 / 24.4 / 9.2 | The stones: the turf swells, cracks, sods tip off, a rough slab comes up leaning and rights itself with a knock. The sign and the band round it fill with blood | `stone_rise` (3.6 s, the knock at 3.1), `rune_fill` |
| 46.2 to 47.6 (village) | Everything holds its breath, then the stroke | `rite_rise` 7.9 s before `bolt`, `Snd.rite(-1)`, `Snd.quiet` |
| from 33.4 / 16.1 (his own) | He looks at a stone and it wakes; its name and what it does stand by it; E takes it, however long he waits | `rune_look` |
| the stroke (47.6; his own 2.7 s after he took it) | Out of the eye of the wheel. It breaks the others in pieces that fly and lie there, and burns the sign he chose white, then red. The village draws back, all but Hallveig | `bolt`, `stone_shatter`, `crowd_breath` |
| after | What was red in the stone goes into his hand (his own). The rain stops, the clouds open, stars; the first leaves, snow or blossom of the season to come drift by | `rune_take`, `Snd.rite(-1)`, `rite_voice` |

Whole: about 64 s in the village to the feast, 33 s to the choice at his own altar the first time, 16 later.

- **The village's Ár stone stands for good** where the lightning wrote it; he lays his hand on it (E) for the gift. Then the people carry their torches to the meal.
- **The sky, the light:** `rite_sky.gdshader` is the wheel of cloud (one card, drawn after the clouds), `Rite.shade` the light over the sky's own; the weather's storm runs under it, snow in winter, rain otherwise.
- **The bolt is `bolt.gd`** (the weather's, the rite's and the runes'), made anew 2026-12-29 after Robin's "The lightning looked horrible". **It is a drawing, made as it is seen** and hung up by the card between where it strikes and its place in the
  sky as they stand to the eye when it comes: real ones near by are mostly over one's head, and there a path in the world is a knot. The trunk goes down 300 steps, wanders in five sizes (`WANDER`), never more than 49 degrees from straight down; a
  fork leaves at 20 to 42 degrees, goes down and out, ends before it meets another, dies out thin (`bolt_look rule` counts all this over forty). Its core is as thick as an arm (20 cm at the ground for the great one, half in the sky), round it a violet light
  and a wide faint one in the air, both falling off to nothing.
  **Its time:** 0.11 s a faint leader; 0.085 s at full light, the strongest thing in the picture; two or three weaker beats without the forks, never dark between them; at 0.5 s it is over, and for half a second all is darker than before (`Bolt.dim`). The old channel glows out in uneven lumps, each at its own pace.
  While it stands it is the land's light, from its own side, with sharp shadows. Sparks fly in arcs, bounce and lie glowing (`bolt_sparks.gdshader`). The flash is never a white screen.
- **The strokes come out of the wheel** (`_hub`, `_rooted`): its eye flickers from within for a second and a half before (`_gathers`), and lights up round the root. At the stroke the eye of him who looks on is far enough back and looks high enough that
  the wheel, the stroke, the stone and the people are in it at once.
- **Dust takes the ink of what stands behind it** (`Dust.veil`, `Ink.veils`, up to three clouds, from size 1.1): the lines are drawn last, by what is solid, and stood hard through it. A stone's dust is thinner than earth's, and lifts.
- **The altars as places:** the village's has eight grey stones in a ring, four fire bowls, posts, three poles with skulls and cloths; his own a flat stone with a hollow and a cut in it, two lamps, two great bowls and two poles. **His library
  stands round it as small stones** (Robin), in bows, on free ground only (`Runes._stands`).
- **What the storm offers is `Runes.offer(beast)`'s:** two stones for a boar or a deer, three for a wolf or better (`SPOTS`; more places are not made). He takes the one he looks at when he stands between two (`Rite.what`), and it is his at once: a game
  saved after the choice has the rune, one saved before has the beast on the altar and the blót still to hold.
- **Models** by `tools/sculpt/rite.py` (`rite_bands.py` draws the runes of the bands: rows of the younger futhark, no words): `blotStone_1..5` and their six pieces each, `riteRing_*`, `riteSod_*`, `riteBowl`, `ritePole_*`, `altar`, `altarOwn`,
  `lur`, `riteDrum`, `blodTwig`, `blodBowl`.
- **Looking and testing:** `qa_scene` plays it from Hallveig's talk by the keys, looks at every frame for the faults above and can take a picture every half second (`testing.md`). `bot=rite_look only=village|own|brief|stone season=winter every=2 from= to= place=1`; `only=rules` its rules. Others: `play1 blot,altar`, `qa_rite`.
- **Frame time** (2026-12-29, 3440 by 1440, in real time, the card free: `L=3000 W=3440 H=1440 T=260 sh tools/run.sh bot=rite_look only=frames which=village|own most=180 out=...`): the village's 92 to 114 a second, his own 83 to 110, the game's own code 2.2 to 3.7 ms;
  with others on the card 38 to 100, and the scene is as long and as whole. Its fires, wheel and air cost the card about a tenth of a millisecond. Every kind of the bolt is drawn once as the game begins (`Bolt._begin`); without it the first stroke stood still for 129 ms.
- **Pictures:** `docs/pictures/2026-12-29/rite-stroke-village.jpg`, `rite-sign-written.jpg`, `rite-stroke-winter.jpg`.
- **Left out (mine):** a child that hides (there are no children in the game yet), and the hird at his own altar beyond Arnor's word.
