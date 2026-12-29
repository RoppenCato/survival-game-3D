# Where every sound comes from, and under what licence

Nothing here needs payment, an account or a credit; the authors get one anyway. The game's own sets are `game/sounds/old/` and `game/sounds/new/`.
The recordings themselves are not in this repository: those of the 2D studio lie in `C:/dev/SG/Sound Director/sfx/*/ref/` (each folder's `README.md` has the
exact pages), the instruments and the made clips in `studios/sound/work/` (not in git; `tools/samples_get.py` fetches the instruments again).

## The sources

| Mark | Who, what | Licence |
| --- | --- | --- |
| **B** | Joseph Sardin, BigSoundBank (bigsoundbank.com): rain, thunder, wind, steps, rowing, flags, bodies falling, stones, drops, fire, stirred water, slaps, punches, a pig | CC0 |
| **W** | Mo'ad, Wood Chopping Sound Pack (yuralria.itch.io): axes, splitting, felling, branches | free in any project; not to be sold on unaltered. Here every piece is cut, filtered and layered |
| **R** | rubberduck, 100 CC0 metal and wood SFX, 80 CC0 creature SFX (opengameart.org) | CC0 |
| **K** | Kenney (kenney.nl): Impact Sounds, RPG Audio | CC0 |
| **I** | Independent.nu, sent in by qubodup (opengameart.org): 35 wooden cracks and hits, 8 wet squish impacts | CC0 |
| **P** | qubodup, Punch (opengameart.org) | CC0 |
| **H** | HaelDB, male grunts and yells (opengameart.org) | CC0 (offered also as OGA-BY 3.0; taken as CC0) |
| **A** | AntumDeluge and Department64, Tree Creaking (opengameart.org) | CC0 |
| **J** | jasinski, Beach Ocean Waves, cut by qubodup (opengameart.org) | CC0 |
| **N** | Still North Media (Ben Jaszczak, Brian Nelson), Medieval Sound Effects: Weapon Textures (opengameart.org) | CC0 |
| **U** | USC Cinema, SSE Library: Weapons, and Still North Media's arrows passing (archive.org, opengameart.org) | CC0 |
| **Q** | remaxim and qubodup, 3 melee sounds (opengameart.org) | free for any use (public domain, CC0 or WTFPL) |
| **M** | made here by the model MiDashengLM-Gen run in soundbox (`soundbox.md`) | the model: Apache 2.0, with its makers' ban on military use; what it makes is ours |
| **E** | made here by the model ACE-Step 1.5 Turbo run in soundbox (`soundbox.md`), from our own recording of our own notes | the model: MIT; what it makes is ours |
| **S** | Versilian Studios (Sam Gossner), VSCO 2 Community Edition and Versilian Community Sample Library (github.com/sgossner/VSCO-2-CE, github.com/sgossner/VCSL): every instrument in the new songs | CC0 |

## The new songs (`game/sounds/new/song_*.ogg`), the quiet pieces (`calm_*.ogg`), and a quest given and done (`questnew`, `questdone`)

Played by `tools/songs.py`, `tools/calm.py`, `tools/theme.py` and `tools/band.py` on **S**, nothing else but this: in `song_title_hall.ogg` the strings, the choir and the nyckelharpa are **E**. The quiet pieces are Doug, SD's, on motifs of the songs; those of the south, the north, Skuggaby and the caves are new tunes of the same hand (`tools/regions.py`). Their singers, and the rite's, are reckoned (`tools/choir.py`): no voice was recorded, no model used. The tunes of day, night, crossing, voyage ("Fair wind"), village, title, mountains, the
troll's cave, the serpent and Shield wall are the 2D studio's own (Derek, SD); the long evening, the birch path, the second lines and the middles are Doug, SD's.

**The raid's music** (`raid_*.ogg`, and the three to listen to in `studios/sound/listen/`; `tools/warsong.py`): tunes and drums are Doug, SD's. Drums, horns and our bowed harp **S**, shouts **H**, blades on shields **K**, singers reckoned (`tools/choir.py`); the harp that leads in A is **E**, with ours under it.

## The new effects (`game/sounds/new/`), each by what it is cut and layered from

| Name | What it is | From |
| --- | --- | --- |
| `chop` | Axe into wood | W |
| `creaktree` | A trunk creaks | A, R |
| `fall` | A tree falls | A, I, W |
| `crash` | The trunk lands | B, I, W |
| `thud` | A log lands | K, R |
| `break` | Wood breaks | R, W |
| `rock` | Pick on rock | B, K |
| `cut` | A plant cut | W |
| `bush` | A bush brushed | W |
| `pickbush` | A bush picked | W |
| `take` | Picked up | K |
| `swish` | A swing | Q |
| `heavy` | A heavy swing | Q |
| `spear` | A spear's thrust | Q |
| `hit` | A blow lands | B, I, P |
| `club` | The club lands | B, I, P, R |
| `hitshield` | A blow on a shield | R, W |
| `block` | Blocked | P, R, W |
| `hithelm` | A blow on a helmet | B, K, R |
| `shieldup` | The shield goes up: boards and straps | K, R, U |
| `shieldup@b` | The shield goes up: a firm snap | R |
| `shieldup@c` | The shield goes up: straps pulled tight | K, R, U |
| `parry` | Parried, clear | K |
| `parry@b` | Parried, singing | B, K |
| `parry@c` | Parried, iron and oak | K, R |
| `parry@d` | Parried, dry | K, R |
| `gbreak` | Guard broken | R, W |
| `hurt` | Being hit | B, I, K, P |
| `hurt@b` | Being hit | B, H, I, K, P |
| `tell` | A blow coming | B, K |
| `tell_man` | A blow coming, a man | B, K |
| `tell_wolf` | A blow coming, a wolf | B, M, K |
| `tell_boar` | A blow coming, a boar | M, K |
| `tell_bear` | A blow coming, a bear | M, K |
| `throw_spear` | A spear thrown | K, Q |
| `throw_axe` | An axe thrown | K, N, Q, U |
| `stick_wood` | A thrown thing in wood | R, W |
| `stick_ground` | A thrown thing in the ground | K, R |
| `stick_flesh` | A thrown thing in a body | B, I, P, R, W |
| `stick_shield` | A thrown thing in a shield | R, W |
| `pull_loose` | Pulled loose again | K, R |
| `shield_stop` | Your blow stops on a shield | K, R |
| `shield_break` | A shield beaten aside | K, Q, R |
| `leap_slam` | A leap, the blow into the ground | B, K, U, W |
| `leap_stab` | A leap, the point first | K, Q, U |
| `swish_great` | A two-handed swing | Q |
| `hit_great` | A two-handed blow lands | B, I, K, P, R, W |
| `hit_maul` | A maul lands | B, I, K, P, R |
| `hit_spikes` | A morning star lands | B, I, P, R |
| `cross_loose` | The crossbow loosed | N, R |
| `cross_load` | The crossbow spanned | K, N, R |
| `make_hand` | Made by hand | K, R |
| `make_bench` | Made at the workbench | R, W |
| `make_loom` | Made at the loom | B, K, R |
| `make_done` | It is done | K, R |
| `bat` | A bat | K, R |
| `rat` | A rat sits up | K, R |
| `rat_run` | A rat runs | K, W |
| `bats_burst` | The bats burst out | K, Q, R |
| `frog` | A frog into the water | B |
| `drip_near` | A drop close by | B |
| `man` | A man struck | H |
| `cry` | A war cry | H |
| `die` | Falling dead | B, K, P |
| `dash` | A dodge | K, Q |
| `bowdraw` | The string drawn | N |
| `shoot` | Loosed | N, R, U |
| `arrow` | The arrow hits | R, W |
| `draw` | Taken in hand | K, N |
| `step_grass` | Step on grass | K, W |
| `step_sand` | Step on sand | B, K |
| `step_wetsand` | Step on wet sand | B, K |
| `step_mud` | Step in mud | B, K |
| `step_snow` | Step in snow | B |
| `step_rock` | Step on stone | B, K |
| `step_gravel` | Step on gravel | B, K |
| `step_wood` | Step on wood | K |
| `step_water` | Step in water | B |
| `swim` | A swimming stroke | B |
| `splash` | A splash | B, P |
| `puddle` | Through a puddle | B |
| `jump` | A jump | K |
| `land` | Landing | B, K, W |
| `lay` | A piece set | K, R, W |
| `unlay` | A piece taken up | R |
| `tumble` | A piece falls | R |
| `stone` | Stone | B, K |
| `creak` | A door | K, R |
| `page` | A page | K |
| `open` | The book opens | K |
| `close` | The book shuts | K |
| `tap` | A press in a menu | R, W |
| `next` | The next line | R, W |
| `howl` | Wolves howl | M |
| `cow`, `cow_start` | A cow; startled | M |
| `sheep`, `sheep_start` | A sheep; startled | M |
| `goat`, `goat_start` | A goat; startled | M |
| `hen` | A hen | M |
| `hen_start` | A hen startled, her wings | K, M |
| `trunkhit` | A boar runs into a tree | B, K, W |
| `icecreak`, `icecrack` | Thin ice creaks and cracks | I, through a sheet of ice reckoned here (`through_ice`) |
| `icebreak` | Through the ice | B, I, P |
| `icecut` | A hole cut in the ice | B, I, K |
| `icesing` | The ice sings | I, through four kilometres of the same ice |
| `passes` | The longest shadow | tones made here; B, M |
| `gull` | A gull | M |
| `geese` | Geese pass | M |
| `crow` | A crow | M |
| `raven` | A raven | M |
| `blackbird` |  | M |
| `warbler` |  | M |
| `wolf` | A wolf | M |
| `boar` | A boar | B, M |
| `bear` | A bear | M |
| `deer` | A deer | M |
| `oar` | An oar | A, B |
| `oars` | A crew's oars | A, B |
| `shove` | Pushed off | A, B, J |
| `wave` | A wave on the shore | J |
| `plop` | The float lands | B |
| `fland` | A fish landed | B, I |
| `wind` | Wind | B |
| `leaves` | Leaves | W |
| `brook` | A brook | B |
| `wash` |  | J |
| `hull` | Water along the hull | B, M |
| `fire` | A fire | B |
| `pop` |  | W |
| `drop` | Drops in the cave | B |
| `rainL` | Light rain | B |
| `rainM` | Rain | B |
| `rainH` | Hard rain | B |
| `rainW` | Rain on the sea | B |
| `thunder` | Thunder | B |
| `crack` | A trunk cracks through | I, R, W |
| `crawl_breath` | Breath in the dark | B, R |
| `brute_roar` | The brute roars | B, M, R |
| `troll_hit` | A blow on a troll | B, K |
| `lean_step` | The lean one walks | B, K |
| `drum` | The great drum | S |
| `bolt` | The lightning | B, I |
| `stone_rise` | A stone breaks up | B, I, K, W |
| `drip` | A drop falls | B, K |
| `stone_shatter` | A stone shatters | B, I, K |
| `blood_run` | Blood runs | B |
| `rune_fill` | The rune fills | B, K |
| `rune_look` | A stone wakes | K |
| `rune_take` | It goes into him | B, Q |
| `rite_wind` | The wind that is called | B |
| `lur` | The horn | S |
| `rite_rise` | The rise before the strike | B, S |
| `rite_voice` | The voice after | M |
| `crowd_breath` | They draw their breath | B |
| `torch_on` | A torch catches | B, Q |
| `brute_grunt` | The brute grunts | M, R |
| `brute_breath` | The brute breathes | B, M, R |
| `brute_sniff` | The brute has his scent | B, M |
| `brute_tell` | The brute before its blow | B, K, R |
| `brute_hurt` | The brute is hurt | M, R |
| `brute_die` | The brute dies | M, R |
| `brute_step` | The brute walks | K, R, W |
| `brute_slam` | The brute strikes the ground | B, K |
| `crawl_nails` | Nails in the dark | B, K |
| `crawl_click` | Clicking in the dark | I, R |
| `crawl_shriek` | The crawler shrieks | M, R |
| `crawl_tell` | The crawler before its spring | B, K |
| `crawl_drop` | The crawler drops down | B, I, K, P |
| `crawl_hurt` | The crawler is hurt | M, R |
| `crawl_die` | The crawler dies | I, M, R |
| `lean_whisper` | The lean one whispers | M |
| `lean_chuckle` | The lean one laughs | M |
| `lean_fingers` | Long fingers on stone | B, K |
| `lean_snuff` | The torch is blown out | B |
| `lean_tell` | The lean one before its blow | B, K |
| `lean_hurt` | The lean one is hurt | B, R |
| `lean_die` | The lean one dies | M, R |
| `thurs_ice` | Ice on the rime-thurs | B, I |
| `thurs_groan` | The rime-thurs groans | I, M |
| `thurs_roar` | The rime-thurs roars | B, I, M |
| `thurs_step` | The rime-thurs walks | B, I, K |
| `thurs_far` | The rime-thurs far off | B, K |
| `thurs_tell` | The rime-thurs before its blow | B, I |
| `thurs_slam` | The rime-thurs strikes | B, I, K |
| `thurs_hurt` | The rime-thurs is hurt | B, I, M |
| `thurs_die` | The rime-thurs falls | B, I, K, M |
| `old_step` | The very old one walks | B, K |
| `old_note` | The very old one's note | B, M |
| `tussar_hum` | The tussar father hums | reckoned |
| `tussar_mumble` | The tussar father mumbles | M |
| `tussar_mother` | The tussar mother | M |
| `tussar_young` | The tussar child | R |
| `tussar_old` | The old tussar | M, R |
| `tussar_laugh` | A tussar laughs | M |
| `tussar_step` | A tussar walks | K |
| `to_stone` | Turned to stone | B, I, K, M |
| `shout_warn` | Who is there? | H |
| `shout_alarm` | To arms | H |
| `shout_order` | An order | H |
| `shout_charge` | They come | H |
| `shout_pain` | A man struck | H |
| `shout_die` | A man falls | H, R |
| `shout_flee` | He runs for it | B, H |
| `shout_who` | A mutter out of the dark | H |
| `shout_crew` | Your men answer | H, M |
| `cheer` | They live, and shout | H, K |
| `cry_fear` | A cry of fear | H, M |
| `crowd_fear` | People fleeing, some way off | K, M |
| `feet_many` | Many feet | K |
| `dog_alarm` | A dog has heard | B |
| `door_hit` | An axe in a door | K, R, W |
| `door_break` | The door gives | I, K, R, W |
| `bar_door` | The bar laid across | K, R |
| `ram_hit` | The ram | H, I, K, R |
| `gate_break` | The gate gives | I, K, R, W |
| `chest_force` | A chest forced | I, K, R |
| `roof_catch` | Fire in the thatch | B, I, Q, W |
| `blaze` | A house on fire | B, I |
| `roof_fall` | The roof falls in | B, I, K |
| `bucket` | Water on the fire | B, K |
| `shields_close` | A line of shields shuts | K, R |
| `shields_beat` | Blades on shields | H, K, R |
| `drop_arms` | He throws down his arms | K, R |
| `silver` | Silver | K, R |
| `loot_small` | Into the bag | K, R |
| `loot_heavy` | A great thing lifted | H, K, R |
| `snore` | A man asleep | R |
| `quiet_kill` | From behind, unheard | B, H, I, K, P, R |
| `city_harbour` | The city's harbour | B, K, M |
| `harbour_night` | The harbour by night | B, K, M |
| `city_market` | The market | K, M, R |
| `city_street` | A street in the city | B, K, M |
| `city_night` | The city by night | B, K, M |
| `inn` | The tavern | B, I, K, M |
| `church` | Within the church | K |
| `castle` | Up at the castle | B, K, M, R |
| `skuggaby` | Skuggaby | B, I, K, M |
| `warmhouse` | A warm room in the snow | B, I, K |
| `snowfield` | The open snow | B, M |
| `fjord_ice` | The frozen fjord | B, I |
| `troll_deep` | The trolls' cave | B, K, M |
| `bees` | Bees in an orchard | reckoned |
| `frogs` | Frogs in a pond | M |
| `church_bell` | The great bell | K |
| `bell_small` | A small bell | K |
| `anvil` | The smith's anvil | K |
| `cart` | A cart goes by | B, K, M |
| `saw` | A plank is sawn | K |
| `children` | Children at play | M |
| `chant` | Monks at their hours | reckoned |
| `sleigh` | A horse and sledge | B, K |
| `lyre` | Somebody plays, indoors | S |
| `gate_open` | The city gate opens | B, K, R |
| `gate_shut` | The city gate shuts | K, R |
| `step_cobble` | A step on cobbles | B, K |
| `step_ice` | A step on ice | B, I, K |
| `dog` | A dog | B |
| `dog_growl` | A dog growls | M |
| `dog_whine` | A dog whines | M |
| `dog_pant` | A dog pants | M |
| `cat` | A cat | M |
| `cat_purr` | A cat purrs | reckoned |
| `cat_hiss` | A cat hisses | I |
| `horse` | A horse snorts | M |
| `horse_call` | A horse calls | R |
| `horse_step` | A hoof | B, K |
| `pig` | A pig | M |
| `pig_squeal` | A pig, caught | M |
| `reindeer` | A reindeer | I, M |
| `seal` | A seal | M |
| `fox` | A fox | M |
| `squirrel` | A squirrel | M |
| `hedgehog` | A hedgehog | R, W |
| `mouse` | A mouse | W |
| `frog_call` | One frog | M |
| `scuttle` | Something small runs | K, W |
| `flutter` | Small wings | K |
| `skylark` | A skylark | M |
| `swallow` | Swallows | reckoned |
| `jackdaw` | Jackdaws | M |
| `pigeon` | A dove | M |
| `rooster` | A cock crows | M |
| `duck` | Ducks | M |
| `tern` | A tern | reckoned |
| `eider` | Eiders | M |
| `puffin` | Puffins | M |
| `ptarmigan` | A ptarmigan | K |
| `hit_iron` | Iron on iron | B, K, R |
| `hit_mail` | On mail | B, K, R |
| `hit_lamellar` | On small plates | B, K, R |
| `hit_padded` | On a padded coat | B, K |
| `hit_painted` | On a painted shield | K, R |
| `hit_bound` | On a shield bound with iron | K, R |
| `axe_back` | The axe comes back | Q |
| `axe_catch` | The axe is caught | B, K, R |
| `mail_step` | A step in mail | B, K |
| `armour_on` | The mail put on | B, K |
| `helm_on` | The helmet put on | K, R |
| `ore` | The pick finds ore | B, K |
| `furnace` | The furnace | B, I |
| `pour` | Copper poured | B |
| `quench` | Hot iron in water | B |
| `hull_small` | Under way, a small boat | M |
| `hull_mid` | Under way, a karve | B, M |
| `hull_great` | Under way, a longship | B, K, M |
| `oar_small` | Two oars | A, B |
| `oars_mid` | Eight oars | A, B, K |
| `oars_great` | Twenty oars | A, B, H, K |
| `sail_up` | The sail goes up | B |
| `sail_down` | The sail comes down | B, K |
| `sail_flap` | The great sail flaps | B, K |
| `sail_fill` | The great sail fills | A, B, K |
| `ship_creak` | A ship creaks | B |
| `ship_launch` | She is launched | B, H, J, K, M |
| `ship_ground` | She takes the ground | B, K, M |
| `ship_bump` | Hull against pier | B, K |
| `crew_heave` | All together | B, H, R |
| `yard_build` | A ship is built | K, W |
| `rune_ready` | It has drunk enough | B |
| `rune_go` | A rune let go | B, Q |
| `rune_slam` | The ground passes it on | B, K |
| `rune_leap` | The long leap | K, Q |
| `rune_back` | Gone, and there | K, Q |
| `rune_chill` | Cold | B, I |
| `rune_burn` | Fire | B, I, Q |
| `rune_fear` | A roar not his own | H |
| `rune_bleed` | The cut that does not close | B, I, P |
| `spark` | Lightning leaps | I |
| `rune_seal` | The water is his | B |
| `rune_climb` | Hands find holds | B, K |
| `rune_grow` | A step stronger | B |
| `rune_board` | A stone set in place | B |
| `ship.keel` | A great timber on the blocks | B, K |
| `ship.adze` | An adze takes a chip | K, W |
| `ship.rivet` | A rivet knocked home | K |
| `ship.plank` | A strake clapped in place | K, R |
| `ship.mast` | The mast finds its foot | B, K |
| `ship.brush` | Tar brushed on | I |
| `ship.ready` | A step of her stands | B, K |
| `ship.slide` | Down the rollers | B, K, M |
| `ship.launch` | Her stem strikes the water | B, J, K |
| `ship.sail` | The sail falls and fills | B, K |
| `ship.crack` | A hard gust in the sail | B, I, K |
| `ship.shipoars` | Oars drawn in | B, K |
| `ship.spray` | Water over the stem | B, K |
| `ship.shove` | Shoved off | B, J, K |
| `ship.call` | She has heard your call | S |
| `arms.mace` | A mace strikes | B, I, K |
| `arms.axe` | A bearded axe bites | B, I, K, P, W |
| `arms.knife` | A seax goes in | B, I, N, P |
| `trade.silver` | Silver weighed | R |
| `smith.strike` | At the anvil | K, R |
| `smith.furnace` | At the furnace | B, I, R |
| `smith.clamp` | The charcoal clamp | B, I, K |
| `ship.stroke.4` | Four at the oars | A, B, K |
| `ship.stroke.8` | Eight at the oars | A, B, H, K |
| `ship.stroke.16` | Sixteen to twenty at the oars | A, B, H, J, K |
| `ship.stroke.30` | Thirty oars | A, B, H, J, K |
| `ship.sail.small` | A small sail set | A, B |
| `ship.sail.great` | A longship's sail set | B, K |
| `ship.furl.small` | A small sail taken in | B, K |
| `ship.furl.great` | A longship's sail taken in | B, K |
| `ship.luff.small` | A small sail shivers | B |
| `ship.luff.great` | A longship's sail shivers | B, K |
| `ship.crack.great` | A gust strikes the great sail | A, B, I, K |
| `ship.creak.great` | A longship bends in the swell | B |
| `hull_dip` | A karve comes down off a wave | B, J, K |
| `hull_plunge` | A longship comes down off a wave | B, J, K |
| `ship.beach.great` | A longship runs up on the sand | B, J, K, M |
| `ship.caulk` | Wool driven into a seam | K |
| `ship.lantern` | The ship's lantern is lit | B, K |
| `lantern_swing` | The lantern swings on its hook | B, K |
| `rune.stoneBiter` | The Stone-biter: the ground breaks in a line | B, I, K |
| `rune.whirl` | The Whirl: all the way round | K, Q, W |
| `rune.reaper` | The Long Scythe: the blow goes on | Q, W |
| `rune.thor` | Thor's Blow: lightning on the struck | B, I, K |
| `rune.hawk` | The Hawk's Stoop: up | K, M, Q |
| `rune.hawk.down` | The Hawk's Stoop: down on him | B, I, K, Q, R |
| `rune.ram` | The Wild Ox: behind the shield | K, M, Q |
| `rune.ram.hit` | The Wild Ox: into what stands behind him | B, I, K, R |
| `rune.hook` | The Hook: a chain runs out and is hauled | B, K, Q, R |
| `rune.cast` | The Shield-cast: it flies and spins | K, Q |
| `rune.cry` | The War-cry | H, M |
| `rune.hare` | The Hare's Leap | K, Q |
| `step_stone` | A hard foot on bare rock | B, K |
| `rune.goat` | The Goat's Foot: up the rock | B, K, Q |
| `rune.seal` | The Seal's Way in the water | B, Q |
| `rune.seal.slide` | The Seal's Way on land | B, K, W |
| `rune.shadow` | The Shadow: gone from their eyes | B, K, Q |
| `rune.shadow.cut` | The Shadow: the blow nobody saw | B, I, K, N, P, Q |
| `rune.raven` | The Raven's Cloak opens | B, K, M |
| `rune.north` | The Road of Lights under his feet | I |
| `rune.pin` | The Nail is shot | A, N, Q, R, U |
| `rune.pin.in` | The Nail goes in | B, I, K, P, W |
| `rune.rain` | The Rain is shot | N, Q, R, U |
| `rune.rain.in` | The Rain falls | Q |
| `rune.homing` | The Homecoming is thrown | Q |
| `rune.homing.in` | The Homecoming turns back | K, Q |
| `rune.fire` | The Red Cockerel is shot | B, N, Q, R, U |
| `rune.fire.in` | The Red Cockerel bursts into flame | B, I, K, Q |
| `rune.line` | The Spider's Line runs out | K, N, R, U |
| `rune.line.in` | The Spider's Line takes him with it | B, K, Q |
| `rune.running` | The Running Blade | B, I, K, P, Q |
| `rune.height` | The High Hand | B, K |
| `rune.tooth` | The Wolf's Tooth | B, I, M, P |
| `rune.bloodlust` | The Raven-feeder | B, M |
| `rune.catFoot` | The Cat's Hush | K, M |
| `rune.landing` | The Troll's Step | B, K |
| `rune.hunterStride` | The Forest's Peace | M, W |
| `rune.ull` | Ull's Shoes | B, Q |
| `rune.sugar` | Berry-blood | B, I |
| `rune.tracker` | The Tracker | B, I, K |
| `rune.archer` | The Archer's Eye | B |
| `rune.keenEye` | The Keen Eye | M |
| `rune.sight` | The Lynx's Stare | B, M |
| `rune.bloodDebt` | The Blood-debt | B, K |
| `rune.grudge` | The Grudge | B, M |
| `rune.stoneGuard` | The Stone Guard | B, K |
| `rune.einherjar` | The Unfallen | B, H, K, R |
| `rune.cairn` | The cairn on Vardey is raised | B |
| `stone_lift` | A stone taken up or laid | B, K |
| `lean_laugh` | The lean one goes off laughing | K, M |
| `lean_wake` | It was no dripstone | B, I |
| `lean_swing` | A long arm and five nails | K, Q |
| `lean_throw` | It throws a small stone | Q |
| `lean_slam` | Both hands down into the rock | B, I, K |
| `lean_fall` | The lean one falls | B, I, K |
| `thurs_notice` | The rime-thurs has seen him | B, I, M |
| `thurs_rise` | The hill gets up | B, I, K, M |
| `thurs_lies` | He lies down at dawn | B, I, K, M |
| `thurs_breath` | The hill breathes | M |
| `thurs_swing` | A pine comes round | Q |
| `thurs_throw` | A boulder goes over | Q |
| `thurs_fall` | The rime-thurs falls | B, I, K |
| `old_breath` | The very old one breathes | B |
| `old_tell` | A hand is lifted | B |
| `old_hand` | The hand comes down | B, K |
| `old_drag` | The hand is drawn along the stone | B |
| `old_hurt` | Its hand is cut | B, I, M |
| `troll_far` | Somewhere in the mountain one calls | M |
| `troll_drag` | Something is dragged behind the wall | B, K |
| `tussar_father` | The father speaks | M |
| `tussar_wife` | The mother speaks | M |
| `tussar_lad` | The young one speaks | M |
| `tussar_child` | The child by himself | R |
| `tussar_child_shy` | The child is gone | B, K, R |
| `tussar_child_gift` | The child lays down a tooth | B, K, R |
| `tussar_talk` | The family talks across the hall | M, R |
| `lur.war` | The horn of alarm | S |
| `lur.answer` | A horn answers from over the hill | S |
| `town_awake` | The whole place is up | B, H, K, R |
| `door_crack` | A board in the door splits | I, K, W |
| `gate_crack` | The gate begins to give | B, I, K, W |
| `line_breaks` | The wall of shields breaks | H, K, R |
| `pry` | A bar worked up with a blade | B, K, R |
| `torch_throw` | A torch flies | B |
| `market_cry` | A seller calls | H, M |
| `quay_load` | A load is set down on the quay | B, K, W |
| `quay_call` | A ship calls to the quay | H |
| `night_watch` | The watchman's round | B, H, K, R |
| `loom_far` | Somebody weaves behind the wall | B, K |
| `neighbours` | Two talk over a fence | M |
| `skuggaby_market` | Trade in Skuggaby | B, I, K, M |
| `door_warm` | A door opens on the snow | B, K, M |
| `snow_steps` | Somebody goes by in the snow | B |
| `snow_gust` | A gust over the open snow | M |
| `pole_rag` | The red rag on its pole | B |
| `bee` | A bumblebee | reckoned |
| `hopper` | A grasshopper leaps | K |
| `robin` | A robin | M |
| `wagtail` | A wagtail | reckoned |
| `crab` | A crab over the stones | K |
| `skitter` | Thin legs in the dark | K |
| `bat_flit` | One bat past his head | reckoned |
| `pick_ring` | The pick rings on hard rock | B, K, R |
| `bag_open` | The leather bag is opened | K, R |
| `bag_shut` | The leather bag is shut | K, R |
| `bag_hang` | A bag is hung in its place | K |
| `skin_field` | A beast is skinned in the field | B, K, P |
| `vista` | The land lies open below him | S |

(The table is traced from the recipes in `tools/new_effects.py` as they ran, not written from memory.)

## The old set (`game/sounds/old/`)

What the browser version and the 2D game played. Its recordings are the same sources as above, chosen by Robin in the 2D game
(`C:/dev/SG/Game Developer/assets/sfx/free/CREDITS.md` names them file by file), with EZduzziteh's squishes (opengameart.org, CC0) among them, and the shield going up (K) as the 2D game played it; the rest was made
in code by the browser version (wind, birds, crickets, waves, steps), and its music by the 2D studio in Sonic Pi, without recordings except the rite's gong (B).

## Not used, and why

- **Stable Audio 3.0** (Stability AI Community License: free under a million dollars a year, with conditions): a licence to accept is Robin's to accept.
- **ControlFoley** (non-commercial only), **MiniMax Music 3** (conditions on commercial use).
- **ACE-Step 1.5**'s two songs of its own (MIT): tried, heard by nobody, not in the game (`soundbox.md`). Its playing of our theme and of the raid's harp is: **E**.
