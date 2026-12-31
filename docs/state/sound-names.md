# Chapter 2's sounds: the names to call

Doug, SD, 2026-12-29. **Call them now: a name that is not made yet is silent, and sounds the day it lands.** `[x]` made, `[ ]` to come. Seconds are how long it lasts (or, before "at", when its loudest moment comes).
`Snd.at(name, where, loud, high)` for everything that is not in his own hands; `Snd.say(name)` for his own. Loud and high are 1 unless there is a reason. If something is missing, write the name you call and what is seen: I make it.
How it all plays: `docs/state/sound.md`.

## The rite (Walter)

| Call | What |
| --- | --- |
| `Snd.rite(k, secs)` | The music of the rite, in layers that grow with k: 0 a low tone and wind, .2 men's voices and one slow drum, .4 the lur, .55 women's voices and more drums, .8 all of it and the storm. Call it when k changes, or every frame. **`Snd.rite(-1.0)`: all gone at once, the stillness.** The village's procession: hold it at .3 |
| `Snd.quiet(0.0, 0.4)` | Wind, leaves, sea and birds stop (the stillness); `Snd.quiet(1.0, 5.0)` gives them back |
| `Snd.layer("rite.lur", 1.0, 2.0)` | One layer by itself: drone, men, drum, lur, women, drums, strings, storm |

| Name | What | Seconds | |
| --- | --- | --- | --- |
| `rite_rise` | One long rise, wind, skins and voices, up to the strike: begin it 7.9 s before `bolt`, beside `Snd.rite(1.0)` | 7.9, ends dead | [x] |
| `bolt` | The strike right by him: tearing, crack, body, a long roll. Anew, under its old name | 0.05 at, 9 | [x] |
| `thunder` | The same far off; call it (metres / 340) seconds after the flash | 10 | [x] |
| `lur` | One long call of the bronze horn, from who blows it | 5 | [x] |
| `drum` | One blow on the great frame drum, from who strikes it | 1.5 | [x] |
| `drip`, `blood_run` | A drop on stone; blood running along the channel | 1; 4 | [x] |
| `stone_rise` | A stone breaks up through the turf: roots tear, deep grinding, earth and pebbles run off it, a last knock | 4, the knock at 3.0 | [x] |
| `rune_fill` | The rune in it fills with red: a low tone that opens | 2 | [x] |
| `rune_look` | The stone he looks at wakes: hardly a sound | 0.9 | [x] |
| `stone_shatter` | A stone struck to pieces, and the pieces landing | 0.0 at, 2.5 | [x] |
| `rune_take` | It goes into him | 2.4 | [x] |
| `rite_voice` | After it: one thin voice, alone, far off | 16 | [x] |
| `crowd_breath` | The ring of people draws its breath | 1.4 | [x] |
| `torch_on` | A torch or a fire bowl catches | 1.2 | [x] |

## The trolls (Stan)

`_tell` is the breath before a blow, in place of `tell`. `troll_hit` is his own blow on such a hide (beside `hit`).

| Who | Names |
| --- | --- |
| The brute | `brute_breath` (now and then, near him), `brute_sniff`, `brute_grunt`, `brute_tell`, `brute_roar` (when it has seen him), `brute_hurt`, `brute_die`, `brute_step`, `brute_slam` |
| The crawler | Before it is seen: `crawl_nails` (it moves on rock, 1.2 s), `crawl_click`, `crawl_breath`. Then `crawl_shriek`, `crawl_tell`, `crawl_drop` (it lands from the roof), `crawl_hurt`, `crawl_die` |
| The lean one | `lean_whisper`, `lean_chuckle`, `lean_fingers` (on stone, 1.5 s), `lean_step`, `lean_snuff` (it puts out his torch), `lean_tell`, `lean_hurt`, `lean_die` |
| The rime-thurs | `thurs_groan`, `thurs_ice` (ice cracks as it moves), `thurs_step`, `thurs_tell`, `thurs_roar`, `thurs_slam`, `thurs_hurt`, `thurs_die`; `thurs_far` (a step, a kilometre off) |
| The very old one | `old_step` (like far thunder), `old_note` (one deep note, 9 s) |
| The tussar | `tussar_mumble`, `tussar_hum` (the father), `tussar_mother`, `tussar_young`, `tussar_old`, `tussar_laugh`, `tussar_step` |
| All | `troll_hit`, `to_stone` (2.8 s: it creaks, sets, and is still) |

All made. A crawler near him in the dark: `Snd.quiet(0.35, 3.0)` makes the cave hold its breath.

**Made since, one for each thing they still borrowed.** In the game since 2026-12-29 (`Trolls.VOICE`, `SAYS` in `troll_folk.gd`, `troll_thurs.gd`, `troll_child.gd`), as the last column has it.

| Name | How it was made | Where it goes |
| --- | --- | --- |
| `lean_laugh` (5 s) | its own dry laugh three times, each farther into the dark | jutul `roar`: off it goes with the torch out |
| `lean_wake` | lime cracks, seven joints, a breath in | jutul `notice` when he found it out |
| `lean_swing`, `lean_throw`, `lean_slam`, `lean_fall` | a long arm and five nails through air; a stone that hums; nails into rock; a bundle of poles | jutul `swing`, `throw`, `slam`, `fall` |
| `thurs_notice` | ice cracks at the neck, a long breath, a low question | thurs `notice` |
| `thurs_rise` (8 s), `thurs_lies` (8 s), `thurs_breath` (6 s) | a groan under snow, sheets go off, two feet; knee, knee, brow, a breath out; in, a wait, out | `troll_thurs.gd`: `_say("idle")` at `up` (line 62), in `_lies` (48) and by day in the hill (56): new words `rise`, `lies`, `breath` |
| `thurs_swing`, `thurs_throw`, `thurs_fall` | a stem that hums and a crown that hisses; a gust; the ground as a drum, then it snows | thurs `swing`, `throw`, `fall` |
| `old_breath` (10 s), `old_tell`, `old_hand`, `old_drag`, `old_hurt` | air in a gorge; rock turns in its bed; the ledge jumps and pieces go over the edge; a millstone as long as a ship; rock splits, far down something complains | old `idle`, `tell`, `slam`, `swing`, `hurt` (each at rate 1.0: they are made as deep as they shall be) |
| `tussar_father`, `tussar_wife`, `tussar_lad` | made voices cut in syllables and laid in another order: no word is in it | `SAYS`: stokk, mosa, kvist; `tussar_hum` and the lullabies are then for when they work |
| `tussar_child`, `tussar_child_shy`, `tussar_child_gift` | small notes; a gasp and bare feet; a tooth laid on stone, and what it is | `troll_child.gd` lines 78, 125, 132, at rate 1.0 |
| `tussar_talk` (7 s), `tussar_laugh` | all four across the hall | plays already, by day in the Warm Hall (`warm` in `Ears`) |
| `troll_far` (10 s), `troll_drag` (8 s) | one calls and is answered from another hall; something is dragged, stops, is dragged on | play already, now and then, in the trolls' cave |

## The raid (Dale)

| Names | What |
| --- | --- |
| `shout_warn`, `shout_alarm`, `shout_order`, `shout_charge`, `shout_pain`, `shout_die`, `shout_flee` | Men, no words. "Who goes there", "to arms", "you, over there", the rush, struck, killed, running |
| `shout_crew` | His own men answer together |
| `cry_fear` | A woman or a man in fear; `crowd_fear`: many, some way off (6 s) |
| `dog_alarm` | A dog has heard them (3 s) |
| `door_hit`, `door_break`, `ram_hit`, `gate_break`, `chest_force`, `bar_door` | An axe in a door, it gives; the ram, the gate gives; a chest forced; a bar laid across from within |
| `roof_catch` (2.5 s), bed `blaze`, `roof_fall` | Fire in a roof: `Snd.bed("blaze", k)` or `Ears`' fires; it falls in |
| `feet_many` (3 s) | Many men running |
| `shields_close`, `shields_beat` | A line shuts; blades beaten on shields |
| `silver`, `loot_small`, `loot_heavy` | Coins; into the bag; a great thing lifted |
| `shout_who`, `snore`, `quiet_kill`, `drop_arms`, `bucket`, `cheer` | A mutter out of the dark before he knows; a man asleep; from behind and unheard; he throws down his arms; water on the thatch; it is over and they live |

All made. How far each carries (metres at full loudness): a shout 11 to 22, `shout_crew` 24, an axe on a door 14, the ram 30, the gate 40. Several men may shout at once: each call takes another voice.

**What nobody needs to ask for:** `Ears._raid` listens to the raid itself (`game/tests/heard_raid.gd` tries it).

| Name | How it was made | When |
| --- | --- | --- |
| bed `town_awake` | thirteen men's calls near and far, feet of eleven, a door, iron taken down, a dog; no word | from the first cry, by how many are up and how near he is |
| bed `blaze` | flames in their own wind, straw that spits, timbers | the nearest roof that burns, by how much of it does; heard 90 m |
| `lur.war` | the lur's players, but short, short, long, and overblown | `lur` in a raid; the rite keeps its long call |
| `lur.answer` | the same horn from beyond a valley | once, 6 s after the first cry, where there is help over the hill (mine: he is warned that they come) |
| `gate_crack`, `door_crack` | oak tearing slowly, splinters | a gate or door has lost a third of what it stands, and again at two |
| `gate_open`, `gate_shut` | as made before | a gate's leaves swing |
| `shields_close`, `shields_beat`, `line_breaks` | twelve shields; hafts against boards; they knock apart and one goes down | the line holds; every 10 to 17 s while he is not at it; it breaks |
| `torch_throw` | a flame that flaps as it turns | the torch leaves his hand |

`pry`: a blade works the bar up (`ways_in.gd`).

No music of its own in a fight (Robin). A raid has (Robin, 2026-12-29): it follows by itself (`Ears._raid_now`); nobody needs to call `Snd.raid`.

## Places (Vern, Roy, Bruce, Keith)

**Nobody needs to do anything:** `Ears` lays what a water names (`p.sound(what, x, z, wide)` in its maker) and finds the rest in its houses (`Ears._more`): a church, a tavern, smiths and weavers, the streets along the shops, the lanes of Skuggaby, three stalls or more, a jetty, Skuggaby's two great houses, every village and farm by day.
`Ears.spot(what, where, wide)` lays one more by hand. In a raid, from the first cry, nobody trades, weaves or plays. `game/tests/heard_waters.gd` stands in each of them by day and by night.

| Kind | By day | Now and then | By night |
| --- | --- | --- | --- |
| `harbour` | bed `city_harbour` | a hull, gulls, `quay_load`, `quay_call` | bed `harbour_night` |
| `market`, `street` | beds `city_market`, `city_street` | `market_cry`, a cart, hens, a dog, jackdaws, pigeons, children | bed `city_night`, `night_watch`, a cat |
| `church`; `kirk` on an island | bed `church` within | monks; the bell at six (3 strokes), noon (5), eighteen (3); a kirk's is `bell_small`, three each time | |
| `castle`, `inn` | their own beds | `night_watch` round the castle | |
| `village`, `weaver`, `smithy` | no bed | `neighbours`, children, a saw, an axe, hens, a dog; `loom_far`; `anvil` | a dog, seldom |
| `jetty` | bed `harbour_night` | a hull, a gull; Skuggaby's harbour is one | |
| `skuggaby`, `trade` | beds `skuggaby`, `skuggaby_market` | `sleigh`, `lyre`, `snow_steps`, `door_warm` | the lanes' |
| `warm`; `hearth` | bed `warmhouse` | the Warm Hall: `tussar_talk`, `tussar_laugh`; Skuggaby's hall and cookhouse: a lyre | the same |
| `snowfield` | bed `snowfield`, by how hard it blows | `snow_gust`; by a pole `pole_rag` | `thurs_far` from where the hill walks, 130 to 900 m off |
| `fjord`, `trollcave`, `orchard`, `field`, `pond` | their own beds | `icesing`; `troll_far`, `troll_drag`; pigeons; larks; ducks | frogs |

**How they were made** (2026-12-29, those that are new):

| Name | From |
| --- | --- |
| `market_cry` | three short calls of the four recorded men, bent into a tune; three of a made woman's voice, sung |
| `quay_load`, `quay_call` | a pawl of wood, a rope's creak, a load on planks; two recorded men, one of them far |
| `night_watch` | a staff on stone three times, a man's call a fourth lower, two seconds of street round it |
| `loom_far`, `neighbours` | wood on wood behind a wall; made voices cut in syllables, laid in another order |
| `skuggaby_market` (bed, 28 s), `door_warm`, `snow_steps` | low talk under a roof, furs, a scale, coins, embers, nobody calls; two breaths of a warm room; recorded steps on snow |
| `snow_gust`, `pole_rag` | made wind that comes, passes and is gone, dry snow hissing over it; a recorded flag, a pole that knocks |
| `bee`, `wagtail`, `bat_flit` | reckoned: listen to these with doubt |
| `hopper`, `crab`, `skitter`, `robin`, `pick_ring` | noise and a tick; claws; claws; a made robin; a pick and an iron head that rings |

**`Snd.region = "south"`** (or `"north"`, `"home"`) when a water is loaded: its land, sea, villages, nights and caves have music of their own. The great city's quarters (`Ears.CITY`) have the city's.

Older: `church_bell` (12 s), `chant`, `gate_open`, `gate_shut` (a raid's gates too). A step on cobbles or flagstones is `step_cobble`; `step_ice` is winter ice so thin that no snow lies on it (`Ears.ground`).

## Beasts (Bruce)

`dog`, `dog_alarm`, `dog_growl`, `dog_whine`, `dog_pant`; `cat`, `cat_purr`, `cat_hiss`; `horse`, `horse_step`; `pig`, `duck`, `rooster`, `pigeon`, `jackdaw`, `swallow`, `skylark`, `tern`, `eider`, `puffin`, `ptarmigan`; `fox`, `squirrel`, `hedgehog`, `mouse`, `frog_call`, `seal`, `reindeer`; `scuttle` (small feet in leaves), `flutter` (a small bird flies up).

Also `horse_call` (a horse calls to another), `pig_squeal`. All made; `dog_alarm` stands with the raid.

## Small things out of Robin's reports (Angus, GD)

| Name | What | How to call it |
| --- | --- | --- |
| `bag_open`, `bag_shut` | leather: a strap out of its loop, the flap thrown back (0.4 s); the flap falls to, the strap goes through (0.3 s, lower) | `Snd.say`, in the place of `open` and `take` |
| `bag_hang` | the strap takes the weight, the belly of the bag falls against him (0.55 s, the fall at 0.2) | `Snd.say` as it lands in its slot |
| `axe_back` | the axe through the air to him: six turns, each nearer (0.7 s, 14 dB louder at the end) | `Snd.say` 0.7 s before he has it |
| `axe_caught` | the haft smacks into the palm (0.18 s); the same sound as `axe_catch` | `Snd.say` as he has it |
| `skin_field` | a knife through hide in the grass: the point goes in, two pulls, something wet under it (0.65 s) | `Snd.say` at each cut; the table keeps `cut`, or takes this too |
| `vista` | the land lies open below him: one harp, five tones from low to high, no third in them, so that it stands in any music (4.4 s) | `Snd.say` once a height |

**Blood on an arrow's hit needs nothing new:** `stick_flesh` plays already and has a wet strike in it under the thud.

## Weapons and armour (Earl)

`hit_iron` (blade on blade), `hit_mail`, `hit_lamellar`, `hit_padded`, `hithelm` (there already), `hit_painted` (a painted shield), `hit_bound` (one bound with iron), `axe_back` (the thrown axe comes through the air to him, 0.8 s), `axe_catch`; `mail_step` (soft, with each step in mail), `armour_on`, `helm_on`;
`ore`, `furnace` (bed), `pour`, `anvil`, `quench`.

Also `armour_on` (1.4 s), `helm_on`. All made. Your own names (`docs/state/arms.md`) too: `arms.mace`, `arms.axe`, `arms.knife`, `trade.silver`, `smith.strike`, `smith.furnace`, `smith.clamp` (each about 4.4 s); `arms.helm` is `hithelm`, `arms.mail` is `mail_step`. `hit_*` go in the place of `hit`, not beside it.

## Ships (Glen)

By size `small` (rowing boat, faering), `mid` (the karves), `great` (longships, the knarr): beds `hull_small`, `hull_mid`, `hull_great`; `oar_small`, `oars_mid`, `oars_great` (one stroke of all, the catch at 0.0); `sail_up`, `sail_down`, `sail_flap`, `sail_fill`; `ship_creak`, `ship_launch` (5 s), `ship_ground` (keel on sand), `ship_bump`;
`crew_heave` (one haul together), `yard_build` (a stage done).

All made. The oars' catch lies 0.06 s in, the blades within a tenth of a second of each other.

**Your own names (`docs/state/boats.md`) all sound now**, `Vessel.say` finds them: `ship.keel`, `.adze`, `.rivet`, `.plank`, `.mast` (the foot is found 1.15 s in), `.brush`, `.ready`, `.slide` (3 s), `.launch`, `.sail` (it fills at 1.35), `.crack`, `.shipoars`, `.spray`, `.shove`, `.call` are recordings of their own;
`.beach`, `.creak`, `.furl`, `.knock`, `.luff` and `ship_run` are other words for those above (`ALSO` in `snd.gd`).

**By her size and her crew, by itself** (`SIZED`, `CREWS` in `snd.gd`; which ship and how many men `Ears` sees): `ship.stroke` is `ship.stroke.4`, `.8`, `.16` or `.30`; `ship.sail`, `.furl` and `.luff` have a `.small` (the faering) and a `.great` (longships, the knarr); `.crack`, `.creak` and `.beach` a `.great`. The builders call the short name as before.
By itself too, from `Ears`: `hull_dip` (a karve) and `hull_plunge` (a longship) come down off a wave, the oftener the harder it blows and the faster she goes; `ship.lantern` as the lantern at her stern is lit, `lantern_swing` now and then while it burns.

**`ship.caulk`**, tarred wool driven into a seam with a mallet: the first half of the last step (`shipyard.gd`), before the tar is brushed on.

## Runes (Norm)

**Since the runes were made anew (Ron, 2026-12-29: seventeen plain ones) the game asks for thirteen of the forty-seven `rune.*`:** `height`, `stoneBiter`, `stoneGuard`, `cry`, `pin.in`, `bloodlust`, `seal.slide`, `hare`, `raven`, `catFoot`, `sugar`, `cairn`, and `homing.in`, which is the Stray's (`rune.axeback`, by `ALSO`).
**Thirty-four are asked for by nobody and are kept, none deleted:** `archer`, `bloodDebt`, `cast`, `einherjar`, `fire`, `fire.in`, `goat`, `grudge`, `hawk`, `hawk.down`, `homing`, `hook`, `hunterStride`, `keenEye`, `landing`, `line`, `line.in`, `north`, `pin`, `rain`, `rain.in`, `ram`, `ram.hit`, `reaper`, `running`, `seal`, `shadow`, `shadow.cut`, `sight`, `thor`, `tooth`, `tracker`, `ull`, `whirl`.
Three of them belong to runes there still are and that only have no moment: `archer` (the mark shows as he aims), `keenEye` (a beast comes onto the map), `pin` (the shot that will nail). Without a sound of their own: `ar`, `cleanCut`, `strong`; nothing asks for one. What stands below is how all of them were made and meant.

**Each of the old thirty-seven had its own sound, `rune.<id>`, and `RuneFx.sound` finds it.** Where one name is asked for twice in a move, `Snd` gives the second moment its own (`THEN`): `rune.hawk.down`, `rune.ram.hit`, `rune.shadow.cut`, and `rune.pin.in`, `.rain.in`, `.homing.in`, `.fire.in`, `.line.in` when the shot strikes. The seal's is `rune.seal` in water, `rune.seal.slide` on land.
Common to all: `rune_ready` (charged by blood), `rune_go` (a move begins), `spark` (lightning on the struck). `step_stone` (a goat's foot on rock), `stone_lift`, `rune.cairn` (Vardey, 6 s).
How: things that exist (rock, air, iron, breath, animals), and under what is more than a man can do a low tone on D, the rite's key. No sparkle, no bell.

| Rune | Made of |
| --- | --- |
| Stone-biter | a rock splits, then eight slabs one after another away from him, crumbs |
| Whirl; Long Scythe | air twice round the ear; one stroke that does not stop and goes away over the grass |
| Thor's Blow | a reckoned stroke of lightning, close: crack and blow in one, 2.5 s of low sky after |
| Hawk's Stoop | heels, three beats of great wings; down: a short scream of air, rock |
| Wild Ox | a cow's snort slowed, six hooves; against the wall: shield, wood, ribs |
| Hook | an iron hook on a chain: seventeen links run out, it bites, ten are hauled in |
| Shield-cast | boards that hum round and round, eight times a second, a rim of iron |
| War-cry | a man's yell, the same an octave down, a wolf's edge, the hills |
| Hare; Goat; Seal; Shadow | two heels and grass; five hooves and falling stones; a plunge and a long rush under water, bubbles; air that closes, then all is far off |
| Raven's Cloak | cloth opens with a clap, two wing beats, a raven's croak, wind |
| Road of Lights | six slow tones like a rim of ice, cold air, the faint dry crackle folk tell of |
| Nail; Rain; Homecoming; Red Cockerel; Spider's Line | our own bow, and with it iron, whistling shafts, a whirl, a torn flame, a line that hums out; striking: a sledge on a spike, a flock of whistles falling, the whirl coming nearer, one breath of fire, a rope's twang and a rush of air |
| Running Blade; High Hand; Wolf's Tooth; Troll's Step | a rush and a blow; a weight from above; a snarl and jaws; a troll's foot, stones jump |
| Lynx's Stare; the Unfallen | near sound sinks, a low tone, a growl hardly there; the blow, a heart that stands still, a great drum, men's voices from a far hall, all his breath |

**Those that only are** speak once as they begin to be of use (`Runes.tells`; quiet, about a second): `rune.bloodlust` (his wounds close as one falls), `rune.catFoot` (he begins to creep), `rune.hunterStride` (a wolf lets him be), `rune.ull` (he comes onto snow at a run), `rune.sugar` (a berry quickens him), `rune.tracker` (tracks show), `rune.archer` (the mark shows as he aims), `rune.keenEye` (a beast comes onto the small map),
`rune.bloodDebt` (harm struck back), `rune.grudge` (a blow fills a move), `rune.stoneGuard` (one is thrown back from the shield). On the board each stone has its own voice as it is chosen.
Older, still there and asked for nowhere: `rune_go`, `rune_slam`, `rune_leap`, `rune_back`, `rune_chill`, `rune_burn`, `rune_fear`, `rune_bleed`, `rune_seal`, `rune_climb`, `rune_grow`. In use: `rune_ready` (a wait is over), `rune_board` (put on or off in the menu), `rune_fill`, `rune_look`, `rune_take` (the rite, Vardey).

**Fishing (Norman for Angus, GD, 2026-12-31, `studios/sound/tools/fishing.py`; nobody has heard them):** `floatunder` (the one sound of a bite: one deep, round gulp of a real drop in a bowl, two octaves down, a smaller one after it), `linehum` (a wet line drawn tight, a low breathing string; how loud by how hard he draws), `sit_down` (cloth that folds, his weight on boards or grass, a breath of straw).
