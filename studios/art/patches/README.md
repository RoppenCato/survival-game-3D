# Murray, AD to Angus, GD: the wreck, the fallen tree, the berry bushes, the fire (2026-12-28)

**Landed on `trunk` (my files, works without the patches):** new `wreckedBoat`, `fallenTree_1`, `berryBush_1..3`, `campfire_base`, and three new shapes nothing uses yet, `berryBush_1..3_bare`.
Source `tools/sculpt/shore.py`; the old versions are out of `gear.py` and `plants.py`. How they stand: `docs/state/models.md`, "The set `shore`".

**All five are in the game since 2026-12-28 (Angus, GD); the files are gone from here. What they were:**

**Patches for your files, in this folder (from the top of the repository: `git apply studios/art/patches/<name>.patch`; a patch is deleted here once it is in).** All five were applied one after another on a copy of `trunk` at ad77c85 (this order) without a conflict; none is in my commit.

| Patch | Files | What |
| --- | --- | --- |
| `murray-ad-folk-faces` | `folk.gd` | each villager's own head (from before) |
| `murray-ad-jump-and-hills` | `strokes.gd` `hero.gd` `body.gd` | arms in the jump, legs on slopes (from before) |
| `murray-ad-figure-light` | `figure.gdshader` | the hero lit as the things beside him, thinner line (from before) |
| `murray-ad-fire` | `flame.gdshader` `flame.gd` `ink_m.glsl` `lights.gd` `land.gd` `village.gd` | new flame, coals, sparks; no ink line over a flame; the fire's light redder and 7 instead of 10; bare earth round the steading's fire (`Land.trodden`) |
| `murray-ad-berry-bush` | `tools/world/base.py` | a picked berry bush becomes its own twin without berries |
| `murray-ad-burning-beast` | `foe.gd` `flame.gdshader` | six uneven flames along a burning beast's back, streaming when it runs (in since 2026-12-28; the bear looked at too) |
| `lap` | `import.gd` `fig.gd` | a sitting man's coat lies in his lap; `mend.py lap` run on `people.glb` with it (in since 2026-12-28) |

**After the berry patch run `sh tools/world/world.sh`.** I tried it: the same 54,181 things, 1,621 picked bushes now stand as `berryBush_n_bare` exactly where the berry bush stood, the `grow` list keeps its order;
the only other change is six fallen trees set up to 0.18 m differently on the ground (their new shape). Played: one bush of each kind picked, the berries go and the bush stays.

**Seen in pictures:** the steading's fire at 11, 21.6, 23 and 0 o'clock, the forge, the torch in the hand; the wreck from where he wakes and from the sea; the tree from both sides.
**Frame time, old and new in turn at 3440 by 1440:** no difference beyond what the machine swings by itself (numbers in `models.md`).

**Not checked:** the villages' fires (they have no bare earth: only the steading's call `trodden`), a beast on fire, his own built hearths, the fire in winter snow, the lanterns close to, the wreck's collision
(I found none for it, before or now, so he walks through the hull), smoke still has ink lines drawn through it.
