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

Played by `tools/songs.py`, `tools/calm.py`, `tools/theme.py` and `tools/band.py` on **S**, nothing else but this: in `song_title_hall.ogg` the strings, the choir and the nyckelharpa are **E**. The quiet pieces are Doug, SD's, on motifs of the songs. The tunes of day, night, crossing, voyage ("Fair wind"), village, title, mountains, the
troll's cave, the serpent and Shield wall are the 2D studio's own (Derek, SD); the long evening, the birch path, the second lines and the middles are Doug, SD's.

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
| `shieldup` | The shield goes up: boards and straps | K, R |
| `shieldup@b` | The shield goes up: a firm snap | R |
| `shieldup@c` | The shield goes up: straps pulled tight | K, R |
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
| `throw_axe` | An axe thrown | K, N, Q |
| `stick_wood` | A thrown thing in wood | R, W |
| `stick_ground` | A thrown thing in the ground | K, R |
| `stick_flesh` | A thrown thing in a body | B, I, P, R, W |
| `stick_shield` | A thrown thing in a shield | R, W |
| `pull_loose` | Pulled loose again | K, R |
| `shield_stop` | Your blow stops on a shield | K, R |
| `shield_break` | A shield beaten aside | K, Q, R |
| `leap_slam` | A leap, the blow into the ground | B, K, W |
| `leap_stab` | A leap, the point first | K, Q |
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

(The table is traced from the recipes in `tools/new_effects.py` as they ran, not written from memory.)

## The old set (`game/sounds/old/`)

What the browser version and the 2D game played. Its recordings are the same sources as above, chosen by Robin in the 2D game
(`C:/dev/SG/Game Developer/assets/sfx/free/CREDITS.md` names them file by file), with EZduzziteh's squishes (opengameart.org, CC0) among them, and the shield going up (K) as the 2D game played it; the rest was made
in code by the browser version (wind, birds, crickets, waves, steps), and its music by the 2D studio in Sonic Pi, without recordings except the rite's gong (B).

## Not used, and why

- **Stable Audio 3.0** (Stability AI Community License: free under a million dollars a year, with conditions): a licence to accept is Robin's to accept.
- **ControlFoley** (non-commercial only), **MiniMax Music 3** (conditions on commercial use).
- **ACE-Step 1.5**'s two songs of its own (MIT): tried, heard by nobody, not in the game (`soundbox.md`). Its playing of our theme is: **E**.
