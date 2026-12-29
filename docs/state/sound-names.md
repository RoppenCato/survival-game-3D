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

No music of its own in a fight (Robin).

## Places (Vern, Roy, Bruce, Keith)

**`Ears.spot(what, where, wide)`** once for each when the place is made (or `p.sound(what, x, z, wide)` in the maker of waters, which needs nothing more); day, night, distance and all that is heard now and then in it follow by themselves. `Ears.forget()` when another water is loaded. What: `harbour`, `market`, `street`, `inn`, `church`, `castle`, `smithy`, `field`,
`orchard`, `pond` in the south; `skuggaby`, `warm` (a warm room in the snow), `snowfield`, `fjord`, `trollcave` in the north. `wide` is the radius in metres within which he is in it (a market 18, a street every 40 m with 25, the snowfield 150).

**`Snd.region = "south"`** (or `"north"`, `"home"`) when a water is loaded: its land, sea, villages, nights and caves have music of their own. A place whose `role` is `"city"` in `Village.places` has the city's; `town`, `village`, `farm`, `post` the village's.

| Names | What |
| --- | --- |
| `church_bell` (12 s), `bell_small` | The great bell, one stroke; a handbell |
| `anvil`, `cart`, `saw`, `children`, `chant` | A smith's blow or three; a cart goes by; a plank sawn; children at play; monks |
| `sleigh`, `lyre` | Bells on harness; a lyre far off |
| `gate_open`, `gate_shut` | The city's gates |

Steps: `step_cobble`, `step_ice` beside the old ones; `Ears.ground` chooses (it does not know a paved street or bare ice yet: say `Snd.step("cobble")` through it, or tell Doug, SD how to know one).

All made. The `church` rings by itself at six (3 strokes), noon (5) and eighteen (3).

## Beasts (Bruce)

`dog`, `dog_alarm`, `dog_growl`, `dog_whine`, `dog_pant`; `cat`, `cat_purr`, `cat_hiss`; `horse`, `horse_step`; `pig`, `duck`, `rooster`, `pigeon`, `jackdaw`, `swallow`, `skylark`, `tern`, `eider`, `puffin`, `ptarmigan`; `fox`, `squirrel`, `hedgehog`, `mouse`, `frog_call`, `seal`, `reindeer`; `scuttle` (small feet in leaves), `flutter` (a small bird flies up).

Also `horse_call` (a horse calls to another), `pig_squeal`. All made; `dog_alarm` stands with the raid.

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

Waiting for one line in the game: **`ship.caulk`**, tarred wool driven into a seam with a mallet, for a part of the last step in `WORK` (`shipyard.gd`), before the tar is brushed on.

## Runes (Norm)

`rune_ready` (charged by blood), `rune_go` (a rune's move begins), `rune_slam`, `rune_leap`, `rune_back`, `rune_chill`, `rune_burn`, `rune_fear`, `rune_bleed`, `spark` (lightning on the struck), `rune_seal` (into the water as a seal), `rune_climb`, `rune_grow` (it is a step stronger), `rune_board` (a stone set in its place). All made. Say when your list asks for others.
