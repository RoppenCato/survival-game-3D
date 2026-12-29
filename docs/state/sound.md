# Sound and music in the 3D game

How it stands (Doug, SD). `game/src/snd.gd` (`Snd`) plays everything; the sounds lie in `game/sounds/`.

## Two sets, and Robin chooses

- **`game/sounds/old/`** is what the browser version played (its recorded sounds and its day's and night's music byte for byte; what it made
  in code, wind, birds, crickets, waves, footsteps, made into files with the same numbers), and for places it had no music for, the 2D
  studio's pieces that Robin liked. Made by `python studios/sound/tools/old_set.py`
  out of `build/browser3d` (`sh tools/export/browser.sh` lays it there) and the 2D studio's songs; it takes the old set's place only when all of it is made.
- **`game/sounds/new/`** is the studio's. The new is what plays. What the new set lacks is played from the old, and the other way round.
- Each set has an `index.json`: `sounds` (name: `g` how loud, `f` its takes, `bus`, `loop`, `spread` of pitch, `far` how far it carries) and
  `music` (place: file, title, loudness). `name@b` is a second candidate for `name`, `as` the word for it. A song with `rest` (least and most seconds) is a
  quiet piece that comes and goes; one marked `apart` plays only when it is chosen by itself. `game/sounds/names.json` holds what each sound is, in words.
- `game/sounds/.gdignore` keeps Godot's importer out: the files are read as they are (`.mp3`, `.ogg`).

## For whoever writes the game

| Call | What |
| --- | --- |
| `Snd.say("chop", 1.0, 1.0)` | his own sound: how loud, how high. A take is never the same twice running; pitch and level vary a little by themselves |
| `Snd.at("chop", where, 1.0, 1.0)` | the same from a place in the world: use it for everything that is not in his own hands |
| `Snd.echo("drip", where, 0.5, 0.34, 2)` | the rock answers what `Snd.at` last played under that name: the same recording at the same pitch, here twice, 0.34 s apart, softer and duller each time. Call it right after `at`; the cave's drops and far stones have it. In `Snd.log` it stands as `echo`, and `heard.gd` does not count it as a sound of its own |
| `Snd.bed("rainM", 0.6, 900.0)` | goes on until asked for at 0; the last number dulls it (a roof, a cave) |
| `Snd.water(0.5)` | falling water, 0 to 1 how near |
| `Snd.step("sand", 0.9)` | a footfall: grass, sand, wetsand, rock, gravel, wood, water, snow, mud |
| `Snd.cut("fall", 0.2)` | lets a sound that is playing die away |
| `Snd.around({...})` | what is round him: `ears.gd` tells it, no one else needs to |
| `Snd.place("village")`, `Snd.place("village", false)` | the music of a place, when he comes and when he leaves: mountain, sea, village, cave, deep (something passes below), rite, raid, fight, title. Several may hold at once, the later in that list is heard. With none the hour decides: day, dusk, night |
| `Snd.raid("storm", 0.7)`, `Snd.often = 2` | the raid's music, and how often music comes in the open: both told by `ears.gd`, see "The raid's music" and "The music comes and goes" |
| `Snd.rite(0.6)`, `Snd.quiet(0.0, 0.4)`, `Snd.region = "south"`, `Ears.spot("market", where, 18.0)` | the rite's layers, the world made still, which water's music, a place that sounds: "Chapter 2" below |
| `Snd.heard` | the last names asked for, for tests; with `Snd.logging` on, `Snd.log` has all of it with loudness and distance |

Names of sounds: `game/sounds/names.json`, with what each is.

**What sounds away from him is `Snd.at`.** A name keeps its full loudness for as many metres as its entry says (`far`: the great bell 90, the ram 30), else as `FAR` in `snd.gd` does (a howl 45, thunder 90), else 7; beyond it sinks by half for
each doubling. `GAP` is the least pause of a name, so that a pack or an armful of logs does not sound at once. He hears from his own head, a quarter of the way toward the eye.

## The music comes and goes

**(Robin, 2026-12-28: "do music a bit like in breath of the wild, where it comes and goes now and then. And we have it be more ambient.")** Out in the world, day, dusk, night, mountain, sea,
village and cave, a short quiet piece is played once and lets itself out; then there is only the wind, the sea and the birds for a good while. The numbers are mine, first settings:

| Place | Pieces | Quiet after one | |
| --- | --- | --- | --- |
| day | 4 | 80 to 200 s | piano and flute; harp and flute; strings and chimes; piano and clarinet |
| dusk | 2 | 60 to 150 s | piano and clarinet; harp and cello |
| night | 3 | 110 to 260 s | piano; harp and recorder; strings and chimes |
| mountain | 3 | 70 to 180 s | strings and a far horn; harp, recorder, flute; strings and a fiddle |
| sea | 3 | 70 to 180 s | harp and flute; low bow and cello; piano and fiddle |
| village | 3 | 45 to 110 s | harp and clarinet; dulcimer and fiddle; piano and recorder |
| cave | 3 | 60 to 160 s | a drone, glints and a clarinet; a far drum, glass and cello; harp and recorder |

- Each is 43 to 60 seconds, a few notes of that place's own tune with air between them. `python studios/sound/tools/calm.py` makes them (`calm.py day 0` one, `calm.py index` the list), `calm_check.py` reads their notes for rubs.
- **There is no music for a fight** (Robin, 2026-12-28: "Skip combat music during combat"): what plays goes on, where it is quiet it stays quiet, and no piece begins until 10 to 25 s after. The songs are kept; `Snd.FIGHT_MUSIC` in `snd.gd` brings them back.
- A place he has not been in for four minutes may bring one in 5 to 14 s; the rite and the shadow below leave it quiet for 30 to 70. A piece that has begun is played to its end wherever he
  walks, but not in or out of a cave. Never the same twice running.
- **The rite, the shadow below and the start screen are whole songs as before.** The other whole songs are kept, chosen in code only (`Snd.choose_one("song:day", …)`): **the list of old and new songs and sounds is out of the settings** (Robin, 2026-12-29: "We dont need the old songs etc there"); what he had chosen in it is still heard until he lets it go there.
  `Snd.choose("music", "whole")` sets all of them at once. "From the 2D game" plays as it always did, end to end.
- **How often is a choice of the player's** (Robin, 2026-12-29: "I like how it is now, but it would be nice to have the option to have music more often, or always also"): `UI.choices.music`, 0 as in the table, 1 more often (the rests a third as long),
  2 always (4 to 10 s of breath between two pieces); missing is 0. `Ears` hands it to `Snd.often`, also in the middle of a piece: that one is played to its end, and what is chosen counts from there; more music chosen in a silence brings a piece within 2 to 5 s.
  Under 1 and 2 every third piece is a neighbour's (`KIN` in `snd.gd`: the day borrows from mountain, village and dusk), or three or four would come round too soon. A fight still brings nothing.
- Moving the music's bar brings a piece within a second, so there is something to set it by.

## What is round him (`game/src/ears.gd`)

Five times a second (0.03 ms a time) `Ears` tells `Snd` of the trees near by and whether they have leaves, the shore, brook and lake, fires, wind, rain, season, night and dusk, the fells,
the torch, a boat and its sail, and whether walls and a roof shut him in. Fire, brook, lake, sea and birds are heard from where they are. Indoors wind, leaves, waves and running water go
through a dull bus of their own (Outside); its filter and its loudness glide, and under the open sky it stands open at 16 kHz from the first moment.
**A bed that has a place (`PLACED` in `snd.gd`) is told how loud it is by `v` alone; the place says only on which side.** Its player always stands 4 m from his ear (`OFF`): Godot plays a thing at his very ear as loud as it may, whatever was asked.
When its place is gone (he has passed the edge) it dies away on the side where it was. A frozen sea and lake are still; birds hold their peace in rain. **With snow lying the wood is quieter:** what is off a little dies away a third sooner, the wind and the needles are a third and a half lower (not in a hard
wind), brushed bushes half as loud, and only tits, sparrows, crows and ravens are left, less than half as often. His own steps in the snow stand out. The cave tells its own (`cave.gd`).

It also says which music holds: `title` on the start screen; `rite`; `fight` while something that means to kill him is within 25 m, and 5 s after (which has no music, see above); `deep` for the whale, the great one and
the serpent; `sea` aboard and 28 m from land, until 14; `mountain` above 30 m, until 24; `village` 3 m outside its ground, until 16. **Mine:** at night village and mountain give way to
the night's song; the ruin and the lone fisherman's Tangholm have no village song; the lesser shadows under the boat bring no `deep`.

`Ears.ground` chooses the footstep: rock, wood, water, snow, wet sand, sand, gravel, mud, grass. Under water there is nothing to do: the eye is always held above the waves.

## What the player chooses, and what only code does

**In the settings** (`ui/settings.gd`, Keith's): three sliders, Effects, "Wind, sea and birds" and Music, and under Music "It comes": Now and then, More often, Always. No list of songs or sounds (Robin, 2026-12-29). Whoever had chosen something in the old list has one more line, "Songs and sounds you chose before": keep them, or take the game's own.
Both sets are still there, and what follows still works from code (tests, and for laying two answers beside each other):

`Snd.choices()` gives all there is: `effects` and `music` (`now`, `of`), `songs` and `sounds` (each with `id`, `name`, `group`, `now`, `of`).
`Snd.choose("effects", "old")` sets a whole, `Snd.choose_one("chop", "old")` or `Snd.choose_one("song:day", "new")` one by itself (`""`: it
follows the whole again), `Snd.hear("chop", "old")` lets him hear one (`Snd.hear("song:sea", "new")` until `Snd.hear("")`).
`Snd.volume("effects" | "world" | "music", 0..1)`, read back in `Snd.vol`. `Snd.save_settings()` writes the section `[sound]` of
`user://settings.cfg` and leaves the rest of the file alone; it is read at the start.

## The raid's music (made 2026-12-29; nobody has heard it)

**(Robin, 2026-12-29: "We need to make epic raiding music with the new tools. Something with drums that gets you worked up and excited.")** Only for raids, those of the start screen's board too; an ordinary fight still has none.

- **Ten layers of one round, all in one pulse and one key, always running together**, so that nothing is ever cut: a low drone, a heartbeat, the war drums, the running frame drums, the great drums, shouts, a bowed harp (tagelharpa), horns (lur),
  men singing without words, blades on shields. What changes is how loud each is (`RAID` in `snd.gd`).
- **It follows the raid** (`Ears._raid_now` reads it out of `raid.gd`, nothing there needs to call):

| State | When | What sounds |
| --- | --- | --- |
| near | he comes as an enemy, 140 m from the middle of the place, and nobody knows | drone and heartbeat, the frame drums as he gets near; harp or horn as if from far off |
| up | they know, but none is at him | war drums, one voice with the tune |
| storm | somebody who knows of him is within 20 m, and 7 s after | all the drums, shouts, shields, two or three with the tune |
| ours | nobody is left to stop him | the drums step back, the men sing; laden it drives again |
| home | he has called his men to the ship, has something of theirs in his arms while others still stand, or is by the ship with it | the running drums in front, harp and men; with somebody at him the great drums and shouts too |
| down | he lies there | only the drone and the heart |
| won, lost | something came home; he fell and none stood | an ending of its own that begins on the bar that sounds and takes over at the next |

- **So that twenty minutes do not wear it out:** the tune changes hands every phrase (29 s in A) and is never the same twice running (`TUNES`), sometimes there is none; when nobody has been at him for 70 s the drums sink, to half after 200 (`TIRED`), and are back in a second when somebody is; so does the heartbeat while he
  goes unseen. A tune that belongs in the next state too is sung to the end of its phrase.
- **How loud** (a raid on Havrestad played by the script, every bus written down as it would sound, music at 32 of 100): the storm lies 10 to 13 dB over the approach; his blows, the blocks and the warnings before a blow stand 6 to 13 dB over the music in everything from 250 Hz up, and only the deep bottom is the drums'. It costs nothing to speak of: ears and
  sound together 0.3 ms a frame; where it begins, one frame of 4 to 6 ms. (The rest of what the first sounds cost: "Ready before it is heard" below.)
- **Three versions were made**, `python studios/sound/tools/warsong.py make a` (b, c); as they stand they can be heard with a double click in **`studios/sound/listen/`**, each a whole raid in about three minutes by the game's own rules:
  **A, the storm** (132 beats a minute, straight and hard, a quick bowed harp) **is in the game**; **B, the oars** (108, in threes like men rowing, one calls and all answer); **C, the wolves** (76 with double strokes, the darkest, a woman's voice far off).
  `python warsong.py game b` puts another one in the game. `warlook.py song a b c` measures them.
- **Played by** our own drums, horns and shouts, reckoned singers (`choir.py`), and in A the song model's harp over our own (`soundbox.md`).
- Tests: `PART=raid sh studios/sound/tools/test_snd.sh` (every state, the change of tunes, the ending on the bar; `OUT=C:/folder` leaves what the music bus played), `heard_raids` (whole raids played by the script: which states came, for how long, how it ended; with `rec=75` it writes down what each bus would play).

## What the new set holds

**485 names of effects (three with other candidates) in 1952 files, 46 quiet pieces, 15 songs, the raid's ten layers and two endings** (`game/sounds/` is 140 MB in all). Sources and licences: `studios/sound/CREDITS.md`; every effect's recipe `studios/sound/tools/new_effects.py`
(`python new_effects.py chop` makes one anew), every song `studios/sound/tools/songs.py`, its players `band.py`; `soundbox.md` says what that program was good for.

- **Effects** are measured against the old ones by `tools/compare.py` (`studios/sound/compared.txt`: strike, attack, decay, bands, how unlike the takes are). A new one had to do at
  least as well. **Five did worse and are not used, the old ones stay: `big` (a heavy blow), `sfill` and `sflap` (the sail), `fcast` (the cast), `crackle` (the fire's sparks).** Never made new, so
  the old plays: `talk`, `bolt`, `gather`, `rise`, `carve`, `wake`, `drip`, `bite`, `reel`, `fsnap`, `gust`, `cave`, `cricket`, `cuckoo`, `owl`, `tit`, `finch`, `sparrow`, `pecker`, `snow`, `mud` and a few more.
- **The parry is made anew** (Robin, 2026-12-28: "There also needs to be a nicer sound for the parry"), four to choose from: *clear* (plays: a light strike on iron whose own three tones ring on), *singing* (with a struck bowl), *iron and oak*
  (deeper, with wood), *dry* (the new set's first). `tools/ring.py` measures them: they ring about twice as long as the dry one, and the first three have 0 to 15 parts in 100 of their strength in the sharp tones where the 2D game's has 40.
- **What comes before a blow** (Robin, 2026-12-28: "the sound effect should be more subtle"): `tell_man`, `tell_wolf`, `tell_boar`, `tell_bear`, and `tell` for anyone: a breath drawn, cloth, a foot or a paw set, no signal and no
  growl, over in a quarter of a second (the bear's 0.36). 5 to 7 dB under the old signal: 6 dB under the middle of the meadow's music, 7 dB over his own footsteps. Full loudness within 5 m (it was 14), then it sinks. The old signal is kept in the old set.
- **The shield locks into place** (`shieldup`, asked for in `hero.gd _pose`; Robin, 2026-12-28: "it would feel nice if the shield kinda snaps in place", and yes to a sound). The measure is Robin's own pick for the shield going up in the 2D game
  (H: a light knock of the boards and handled leather together); that one is in the old set as it was played there. New: *boards and straps* (plays: the same two, the knock with an edge to it), *a firm snap* (wood shut on wood, dry), *straps pulled tight* (mostly leather).
  The knock is the file's first moment, all is over within 0.17 s, and it is 10 dB under a blow caught and the parry.
- **Thrown things, great weapons, the crossbow** (Angus, GD calls them): `throw_spear`, `throw_axe` (four turns in the air, each farther off), `stick_wood`, `stick_ground`, `stick_flesh`, `stick_shield` (the haft shivers after), `pull_loose`; `shield_stop` (his blow
  stops dead: a flat knock of 40 ms and the blade's small spring back at 75; no flesh, no crack, no ring), `shield_break` (beaten aside, straps and all); `leap_slam` (on the landing Robin picked in the 2D game), `leap_stab`; `swish_great` (Robin's two swings slowed,
  loudest at 0.21 s), `hit_great`, `hit_maul`, `hit_spikes`; `cross_loose`, `cross_load` (2.0 s: the string hauled from 0.24, the nut takes it at 1.36, the bolt laid at 1.66 and 1.86). The crossbow is a recorded one.
- **His hands at work:** `make_hand` (0.9 s), `make_bench` and `make_loom` (1.3 s), as long as one thing takes, asked for once for each; many small sounds with air between, so `Snd.cut("make_bench", 0.1)` may end it anywhere. `make_done`: set down, no jingle.
- **Small lives under the ground** (`cave_small.gd`): `rat_run` (claws along the wall, asked for again every 0.75 s from where the rat has come to), `rat` (it sits up: a thin squeak or two), `bats_burst` (twenty-six of them, 3 s: it swells for one and passes over in two, once a visit),
  `frog` (into the puddle), `drip_near`, and `bat` (one alone, far off; nothing asks for it yet). His feet in a puddle in there are `step_water`, which falls with each step (`Ears.ground`). The squeaks are a recorded creature's voice played four to eight times as fast; no real bat or rat was at hand.
- **Names that are new:** `creaktree`, `crack`, `crash` (a tree), `bush`, `pickbush`, `hitshield`, `hithelm`, `bowdraw`, `arrow`, `swim`, `unlay`, `tumble`, `tap`, `howl`, `geese`, `oars`, `questnew`, `questdone`, and those of the three parts below; `hurt@b` is the blow with his own grunt.

- **The winter ice:** `icecreak` (it rises; the second warning higher and louder than the first), `icecrack` (the third, a whip), `icebreak` (through it, with the water), `icecut` (an axe in a hole),
  `icesing` (far out, a long tone that falls: rare, once in one to two and a half minutes, 21 dB under a blow). No recording of ice was at hand and the model made speech of it, so recorded cracks are
  sent through a sheet of ice reckoned by the law it bends by (`through_ice` in `new_effects.py`): high tones run ahead of low ones, and that is what makes a lake sing.
- **`passes`**, the longest shadow: 10 to 12 s, 95 parts in 100 of it under 125 Hz, two tones near 37 Hz that beat against each other. Small loudspeakers give little of it, which is as it should be.
- **`trunkhit`**, the boar against a tree (`foe.gd _ran_into`; against a wall it is still `thud`): body, trunk, and the crown's shiver 13 dB under.
- **The farm:** `cow`, `sheep`, `goat`, `hen`, and each with `_start`, one short cry when it is struck or run at. `Ears._farm` lets one of those near him call every 12 to 34 s, softly, from where it
  stands; each beast keeps a pitch of its own; still at night, in a storm and at a rite. Made by the model, cut and cleaned here; sheep and goats are given their shake.
- **What the old set has of these:** the low thunder for `passes` and the slow door for `icecreak`, which stood in for them (`pitch` in its index plays them as they were played). The rest it never had.

| Song | Title | From | Length |
| --- | --- | --- | --- |
| `day` | The meadow | the third meadow, its hook note for note | 3:23 |
| `day@birch` | The birch path | mine: fiddle and whistle, a walking six; takes turns with the meadow after two times round | 1:55 |
| `dusk` | The long evening | mine: clarinet and cello, between the day's key and the night's | 2:06 |
| `night` | The meadow by night | the third night, lower instruments, a cello line of mine | 2:40 |
| `sea` | The crossing | the crossing, twice as long, the fiddle takes it over | 2:17 |
| `sea@voyage` | Fair wind | the third voyage: horn and strings; Robin never judged it | 1:35 |
| `village` | The village | the village by day, both tunes | 2:04 |
| `title` | Skargard, calmer, with a choir | **the start screen's theme made anew** (Robin, 2026-12-28: "remake the theme using those new tools"): the tune note for note, slower (66), a flute nearly alone, then a nyckelharpa, strings, and a choir without words that hums it at the end; those three played by the song model (`tools/theme.py`, `soundbox.md`) | 2:40 |
| `title@band` | Skargard, calmer, our players alone | the same without the model; only when chosen | 2:40 |
| `title@first` | Skargard, the first | the calm title, a middle of mine: what played until then; only when chosen | 2:06 |
| `mountain` | The high fells | the mountain view, fiddle, whistle, horn | 2:00 |
| `cave` | The troll's cave | the troll's cave, twice as long | 2:08 |
| `deep` | Something passes below | the serpent, half as long again | 1:27 |
| `fight` | Shield wall (kept, not played: `Snd.FIGHT_MUSIC`) | the chant he liked, on a war horn; two bars rising, then drums all the way; no plucked string, no major | 1:25 |

`rite` is made of the layers told of below (`song_rite.ogg` is all of them in one file); the old one, hummed, is kept.

**Measured** (`studios/sound/compared_songs.txt`): peaks 1.8 to 5.6 dB under full; no second thinner than 10 dB under the whole (the old had holes of 11 to 31 dB); in Godot the step over
each loop's join lies within the steps the music itself takes; the notes sounding beat by beat are the old song's (0.77 to 0.92 alike, against 0.51 to 0.74 for beats elsewhere; the cave, all one chord,
says least). `tools/notes_check.py` names every half-tone rub that the chord does not explain; what is left are the tunes' own passing notes.

## Chapter 2 (made 2026-12-29; nobody has heard any of it)

Every name with what it is, for the builders: **`docs/state/sound-names.md`**. A builder calls a name with `Snd.say` or `Snd.at`; places go by themselves once they are told of. Robin is asked nothing yet: the list of what to listen to is below.

- **The rite** has music in eight layers that grow with it: `Snd.rite(k)` with k 0 to 1 as it goes on (skins, a low bow, men, a horn, women, more skins, strings, the storm), `Snd.rite(-1)` lets it out; left alone for two minutes it ends by itself.
  `Snd.quiet(0, 0.4)` makes the world still before the lightning, `Snd.quiet(1, 3)` gives it back. The singers are reckoned (`tools/choir.py`: a throat's pulses through a mouth, each singer with an own pitch and moment), no recording and no model.
- **Trolls**: each kind has a voice, a step, a breath before a blow and an end of its own; one hears that a crawler is near before one sees it. **The raid**: men shout, but never a word; an alarm, dogs, doors, the ram, fire, shields. Its music: "The raid's music" above.
- **Places**: `Ears.spot("market", where, 18.0)` once when a place is made, or `p.sound("market", x, z, 18)` in the maker of waters (`spots` in its `home.json`, laid by themselves); its bed by day and by night, what is heard now and then in it, near and far, follow by themselves; `Ears.forget()` when another water is loaded. A crowd is several made ones over
  each other, one of them backwards, so that nobody in it says a word. The bell of a `church` rings by itself at six (3 strokes), noon (5) and eighteen (3).
- **Every rune, every size of ship** (`rune.<id>`, `ship.stroke.4` to `.30`): one name asked for twice in a move is its two moments (`THEN` in `snd.gd`), one name aboard is the ship's own size (`SIZED`, `CREWS`).
- **A raid** is listened to by `Ears._raid`: the place that is up (`town_awake`), roofs on fire (`blaze`), gates and doors that begin to give, the wall of shields, the horn that answers. **The houses tell `Ears` what they are** (`Ears._more`): churches, taverns, looms, lanes, jetties.
- **The waters have music of their own**: `Snd.region = "south"`, `"north"` or `"home"`; the places in it (day, dusk, night, sea, village, cave) take the region's pieces, and home's where it has none. They come and go as at home.

| Place | Pieces | Quiet after one | |
| --- | --- | --- | --- |
| `south` | 3 | 70 to 180 s | sunny and wide: harp, horn, flute, strings, women far off; piano, clarinet, cello; a great harp and a fiddle |
| `south_dusk` | 2 | 60 to 160 s | strings and cello; piano, violas, a hummed close |
| `south_sea` | 2 | 70 to 180 s | a long swell under horn, flute and women; a great harp, fiddle and recorder |
| `south_village` | 2 | 45 to 110 s | dulcimer, recorder and plucked bass; harp, fiddle, clarinet |
| `city` | 3 | 50 to 130 s | a dance heard from the next street; piano, clarinet and a plucked psaltery; the monks' line and a fiddle |
| `north` | 3 | 80 to 210 s | open fifths, glass, chimes, a voice over a valley; ocarina and cello; a low recorder nearly alone |
| `north_night` | 2 | 110 to 260 s | the northern lights: tones of glass that turn over each other; a great harp and chimes |
| `north_sea` | 2 | 70 to 190 s | men low under a horn and a fiddle; harp, recorder, a woman's voice |
| `skuggaby` | 3 | 45 to 120 s | plucked strings and a cello near the fire, humming; no bells, no carol's turn: nothing of Christmas |
| `trolls` | 3 | 70 to 180 s | hardly music: a tone, a skin struck once, men so low that they might be the rock |

`tools/regions.py` holds the notes, `calm.py` plays them (`python calm.py skuggaby 0` one, `calm.py index` the list), `calm_check.py` reads them for rubs.

**Recipes** beside `new_effects.py`: `chapter2.py` (rite, trolls), `raid.py`, `places.py`, `beasts.py`, `gear.py` (weapons, armour, smithy, ships, runes), `ships.py`, `runes.py`, `trolls.py`, `streets.py` (made last, on 2026-12-29: ships by size, the runes, the trolls' own, what happens in the places), `named.py` (the shipyard and the smithy under the builders' own names; those that are only another word for one there already: `ALSO` in `snd.gd`); each `python raid.py door_hit` makes one anew. `credits.py raid` writes where its recordings come from.
**Aboard**, the water along her side is one of three by her size (`Ears.ship`, her name in `Keels.KIND`; `Ears.SIZE`).
**Reckoned, for want of a recording** (listen to these first, they are the likeliest to be wrong): the great bell, bees, the bumblebee, the wagtail, the single bat, the mouse, swallows, the tern, the ptarmigan's rattle, a cat's purr and hiss, a horse's call, the saw, mail. **Made by the model and cleaned:** most other beasts, crowds, the trolls' roars.

## Heard in play (G3, 2026-12-28)

`sh tools/play.sh heard_waters all C:/folder water=south` (or `north`) stands in every kind of place of a water by day and by night and tells what is heard there; `heard_raid` a raid, `heard_runes` the runes.
`sh studios/sound/tools/heard.sh C:/folder` (about eleven minutes, silent; one scene: `sh tools/play.sh heard tree C:/folder`) plays twenty-five scenes with `game/tests/heard.gd`: shore, wood, a
felled tree, a boar, the bow, swimming, building, an evening by the fire, a house in the rain, the village, rowing, sailing with a whale below, the cave, a storm, the rite, wolves, the
start screen, a boar against a tree, the farm's beasts, the wood in snow, the ice, the longest shadow, the rite's layers, and chapter 2's places by day and night with the bell. Each scene says what must be heard, what must not and which music; nothing may be doubled or come oftener in five seconds than `MOST` allows. `heard.txt` is the table: how
often, how far off, how loud against his own blow. It measures; it cannot say whether a thing is good to hear.

Put right by it: the oar was nearly as loud as a blow at every stroke (now half); a wolf pack cried in one voice at once, logs and leaping fish came in a heap; the falling tree's own
recorded landing came after the tree lay (now cut when it strikes, and `crash` plays there); the storm's wind was hardly more than a breeze's; birds sang in the storm and crickets and
crows through the rite; the howl would have carried 14 m.

**Made, and waiting for a line in the game (2026-12-29):** eleven runes that only are, and have no moment of their own (`sound-names.md`, "Runes"); the lean one's, the thurs's, the very old one's and the tussar's own sounds, which `Trolls.VOICE` and `SAYS` do not name yet ("The trolls"); `pry` at a barred door; `ship.caulk` in the shipyard; the older ship and armour names that the size of the ship and the kind of coat now stand for.
`python studios/sound/tools/asked.py` lists what the game asks for and lacks, and what is made and named nowhere.

## What waits for Robin's ear

**Robin has heard the new set and likes it:** "The new music and sounds are great." (Robin, 2026-12-28). That is a yes to the whole; no sound or song was named, and the cave's newest sounds may not have been heard.
**Nobody has heard what was made after that: the quiet pieces and how they come and go, the calmer theme, the parries, the shield as it locks, the warnings before a blow, the thrown things and great weapons, his hands at work, the small beasts of the cave and the near drop, the echo in the cave's great halls, and all of chapter 2.**
The settings no longer hold a list to choose from (Robin, 2026-12-29), so what has several answers comes as files to open, as the raid's three do in `studios/sound/listen/`; everything else is heard by playing. What is still open, one by one, in this order:

0. **The raid's music:** A is in the game (Angus, GD); are B or C in `studios/sound/listen/` better? Then a raid from the start screen's board: does it get you worked up, are the drums too loud against the blows, and is it still good after ten minutes? Is "always" (Settings) too much music, or right?
1. **Which parry?** Clear (in the game), singing, iron and oak, dry; the others can be laid out as files when he wants them.
2. **The warning before a blow:** a breath and a foot instead of the old signal. Too soft with music on, or right?
3. **His blow stopped on a shield, and the shield beaten aside:** does the ear know at once that the first did nothing? Then the thrown axe, the maul and the crossbow, each heard in the arena.
4. **His hands at work**: pleasant after the twentieth arrow?
5. **The shield going up:** "The shield goes up": boards and straps, a firm snap, straps pulled tight, or the 2D game's? Loud enough in a fight, and not tiresome?
6. **The theme:** with the model's choir, with our players alone, or the first?
7. **The pieces that come and go:** quiet enough, often enough, long enough? With "It comes: Always" in the settings one follows the other.
8. **Blows and the axe** (`chop`, `hit`, `heavy`, `hurt`, `block`): the new hurt has far less rumble and more crack.
9. **Footsteps** on grass, sand, wood, stone, water: are they the right loudness under him?
10. **The meadow and the night**, the whole songs, against the old ones: are real instruments better than the ones he knows? Then the birch path and the long evening, which are new tunes.
11. **A quest given and done:** a harp and a far horn; too much, or right?
12. **The howl, geese, gulls, deer** made by the model: do they sound like the beasts?
13. **Chapter 2, in this order** (heard in play): the rite as a whole ("The offering"), the great bell and the market, Skuggaby's music and its warm room, the raid's alarm and a door that gives, the crawler in the dark, the brute's roar, the south's and the north's pieces, a longship's oars; then the beasts.
14. **Made last:** under "Runes" Thor's Blow, the Stone-biter, the Hook, the Shield-cast and the Road of Lights; the horn of alarm and the one that answers; "The hill gets up"; the tussar's talk (does it sound like talk, or like cut tape?); a seller's call, the watchman, a door that opens on the snow; thirty oars against four.
15. **The fire's edge** (his report of 2026-12-29): walk to and fro 11 m from a fire, at home and on the big island; is the crackle gone? Then **the wood**: the leaves no longer snap, and wind, leaves and sea are as clear from the first step as they used to be
    only after his first time under a roof. Too bright? It is one number (`OPEN` in `snd.gd`; until then it was 2000 Hz).
16. **Are chapter 2's places loud enough?** Inn, church, market, streets, harbour, castle, Skuggaby and the Warm Hall were 13 to 32 dB louder within them than asked for, and have the loudness they were made for now.
17. **The leather bag** (opened, shut, hung in its place), **skinning in the field**, **the axe that comes back**, and **"The land lies open below him"**; is one harp right, or should it be wider?

**A choice, not made:** a single sound from a place (`Snd.at`: a blow, a dog, a door) grows louder than its number when it is nearer than its `far`: with `far` 14 it is 17 dB up at 2 m. That is how Robin has heard the game and liked it, so it is left; but the numbers and `Snd.log` do not say so.
If near things seem too loud against his own blows, this is where to turn.

Open for him: accepting Stability AI's licence would give sharper made effects (`studios/sound/soundbox.md`). The season songs of the 2D studio (spring, autumn, winter) lie ready for when the seasons come.

## What an export must do (written down, not tried)

There is no `game/export_presets.cfg` yet. `game/sounds/.gdignore` keeps the folder out of Godot's own list of files, and an export packs only what is in that list, so **an exported game
would be silent**: `Snd` would find neither `index.json` nor any file. One of two:

1. **Lay the folder beside the program (what I would do).** After the export copy `game/sounds/` (140 MB) to `sounds/` next to the `.exe`, and let `DIR` in `snd.gd` be
   `OS.get_executable_path().get_base_dir() + "/sounds/"` when `OS.has_feature("template")`, `res://sounds/` otherwise. Everything is read as plain files (`FileAccess`,
   `load_from_buffer`), so nothing else changes.
2. **Pack it.** Take `.gdignore` away and give the preset the filter `sounds/*` for files that are not resources. Then Godot also imports all 2341 files, and it must be seen that the raw
   `.ogg` and `.mp3` are packed beside the imported ones; if only the imported ones are, `_read` has to use `load()`.

Then start the exported game once and look in its log: `Snd` must find 485 and 104 entries. `studios/sound/CREDITS.md` goes with a release.

## Ready before it is heard

**Every single sound and every bed is in memory before anybody hears it** (`Snd._ahead`, `kept`; 2026-12-30): one quiet thread reads them from the moment the game starts, wind and sea first, 2046 files in 1.4 s and 59 MB, and they stay when the scene is made anew (a raid, another water, the start screen). The game's own start takes as long as before (2.1 s).
What held a frame up was the disk, 0.6 ms a file and now and then 10 or 50 when Windows had it not at hand; making a sound of what is read costs 0.03 ms (`.mp3`) or 0.1 (`.ogg`), to begin it 0.04 or 0.4. A file that is wanted before it is there is read on the spot as it used to be, and `Snd.late` tells of it: after the start there should be none.

| From a cold disk | before | after |
| --- | --- | --- |
| Havrestad, 75 s: files read in the frame that wanted them | 257, 181 | 0 in all six runs |
| frames in which sound took over 2 ms | 28, 14 | 2 or 3 |
| the longest of them | 16.2, 54.5 ms | 7.9 to 14.0 ms |
| Vesterborg with twelve fellows, 90 s: files, over 2 ms, longest | 193, 15, 10.7 ms | 0; 3, 8 and 3; 8.4 to 12.3 ms |

The longest that is left is always the first frame after loading, when `Ears` looks over all houses once (6.7 ms of it), and after it the one in which the raid's ten layers begin (2.6 to 5 ms). What was over 2 ms later than that, none to six frames in a run, once 10 ms, is most likely the computer's own: idle work of about the same length, timed beside it in the same frames, was held up as often (once or
twice a run, once for 92 ms), for other games ran meanwhile. The south's eight kinds of place, walked in and out of for 400 s: 0 files.
**Measured with** `python studios/sound/tools/cold.py` (has Windows forget the files, so that they come from the disk as on the first evening) and then `heard_raids` with `rec=75`, which tells of every frame over 2 ms. `PART=names` of `test_snd.sh` asks for every name there is and calls a late file a fault.

## How it works

Buses: Effects, World, Music, with a limiter over all of it; in a cave the first two get a little echo. 24 of his own sounds and 24 from
places at once, 4 of one name. Songs are read beside the game (a long one takes half a second) and crossfaded over 5 s, 1 s into a fight;
left for less than a minute and a half, a song goes on where it was. All hushes while another window is in front.

`sh studios/sound/tools/test_snd.sh` loads every file, asks for every name in both sets, runs the beds and the crossfades, with no sound driver, in six parts side by side (names, places, quiet, menu, often, raid: about a minute; `PART=quiet` one of them).

**Clicks, crackle and edges:**
- `sh studios/sound/tools/test_snd.sh test_edges.gd` (no window, no card; `PART=inn,fire` or `PART=doors` some of it) lays a steady tone in the place of each recording, walks in and out of every bed that has a place, through a door and into a cave:
  a fault is anything over 3 dB off what was asked for, or a tick; moments when the computer stalls are left out and counted.
- `GODOT="--audio-driver Dummy" T=120 W=480 H=270 sh tools/play.sh hark all C:/folder way=C:/way.json` (a report's trail; or `edges=fires`, `doors`, `water`, `spots`) records in the real game what each bus would play, unheard by anyone;
  `python studios/sound/tools/hark.py C:/folder World` lists every click with how hard it is and whose recording it lies in (near 1: it is that recording's own).
- `python studios/sound/tools/seam.py` says which loops tick where the end meets the beginning (`mend` closes them). A new bed is closed as it is made (`closed` in `new_effects.py`), and `soft` presses down what snaps in one that should only rustle.
