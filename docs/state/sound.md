# Sound and music in the 3D game

How it stands (Doug, SD). `game/src/snd.gd` (`Snd`) plays everything; the sounds lie in `game/sounds/`.

## Two sets, and Robin chooses

- **`game/sounds/old/`** is what the browser version played (its recorded sounds and its day's and night's music byte for byte; what it made
  in code, wind, birds, crickets, waves, footsteps, made into files with the same numbers), and for places it had no music for, the 2D
  studio's pieces that Robin liked. Made by `python studios/sound/tools/old_set.py`.
- **`game/sounds/new/`** is the studio's. The new is what plays. What the new set lacks is played from the old, and the other way round.
- Each set has an `index.json`: `sounds` (name: `g` how loud, `f` its takes, `bus`, `loop`, `spread` of pitch, `far` how far it carries) and
  `music` (place: file, title, loudness). `name@b` is a second candidate for `name`. `game/sounds/names.json` holds the words for the menu.
- `game/sounds/.gdignore` keeps Godot's importer out: the files are read as they are (`.mp3`, `.ogg`).

## For whoever writes the game

| Call | What |
| --- | --- |
| `Snd.say("chop", 1.0, 1.0)` | his own sound: how loud, how high. A take is never the same twice running; pitch and level vary a little by themselves |
| `Snd.at("chop", where, 1.0, 1.0)` | the same from a place in the world: use it for everything that is not in his own hands |
| `Snd.bed("rainM", 0.6, 900.0)` | goes on until asked for at 0; the last number dulls it (a roof, a cave) |
| `Snd.water(0.5)` | falling water, 0 to 1 how near |
| `Snd.step("sand", 0.9)` | a footfall: grass, sand, wetsand, rock, gravel, wood, water, snow, mud |
| `Snd.cut("fall", 0.2)` | lets a sound that is playing die away |
| `Snd.around({...})` | what is round him: `ears.gd` tells it, no one else needs to |
| `Snd.place("village")`, `Snd.place("village", false)` | the music of a place, when he comes and when he leaves: mountain, sea, village, cave, deep (something passes below), rite, fight, title. Several may hold at once, the later in that list is heard. With none the hour decides: day, dusk, night |
| `Snd.heard` | the last names asked for, for tests; with `Snd.logging` on, `Snd.log` has all of it with loudness and distance |

Names of sounds: `game/sounds/names.json`, with what each is.

**What sounds away from him is `Snd.at`.** `FAR` in `snd.gd` says how many metres a name keeps its full loudness (7 unless named: a howl 45, thunder 90); beyond it sinks by half for
each doubling. `GAP` is the least pause of a name, so that a pack or an armful of logs does not sound at once. He hears from his own head, a quarter of the way toward the eye.

## What is round him (`game/src/ears.gd`)

Five times a second (0.03 ms a time) `Ears` tells `Snd` of the trees near by and whether they have leaves, the shore, brook and lake, fires, wind, rain, season, night and dusk, the fells,
the torch, a boat and its sail, and whether walls and a roof shut him in. Fire, brook, lake, sea and birds are heard from where they are. Indoors wind, leaves, waves and running water go
through a dull bus of their own (Outside). A frozen sea and lake are still; birds hold their peace in rain. The cave tells its own (`cave.gd`).

It also says which music holds: `title` on the start screen; `rite`; `fight` while something that means to kill him is within 25 m, and 5 s after; `deep` for the whale, the great one and
the serpent; `sea` aboard and 28 m from land, until 14; `mountain` above 30 m, until 24; `village` 3 m outside its ground, until 16. **Mine:** at night village and mountain give way to
the night's song; the ruin and the lone fisherman's Tangholm have no village song; the lesser shadows under the boat bring no `deep`.

`Ears.ground` chooses the footstep: rock, wood, water, snow, wet sand, sand, gravel, mud, grass. Under water there is nothing to do: the eye is always held above the waves.

## For the menu

`Snd.choices()` gives all there is: `effects` and `music` (`now`, `of`), `songs` and `sounds` (each with `id`, `name`, `group`, `now`, `of`).
`Snd.choose("effects", "old")` sets a whole, `Snd.choose_one("chop", "old")` or `Snd.choose_one("song:day", "new")` one by itself (`""`: it
follows the whole again), `Snd.hear("chop", "old")` lets him hear one (`Snd.hear("song:sea", "new")` until `Snd.hear("")`).
`Snd.volume("effects" | "world" | "music", 0..1)`, read back in `Snd.vol`. `Snd.save_settings()` writes the section `[sound]` of
`user://settings.cfg` and leaves the rest of the file alone; it is read at the start.

## What the new set holds

**88 names of effects in 403 files, 12 songs** (`game/sounds/` is 45 MB in all). Sources and licences: `studios/sound/CREDITS.md`; every effect's recipe `studios/sound/tools/new_effects.py`
(`python new_effects.py chop` makes one anew), every song `studios/sound/tools/songs.py`, its players `band.py`; `soundbox.md` says what that program was good for.

- **Effects** are measured against the old ones by `tools/compare.py` (`studios/sound/compared.txt`: strike, attack, decay, bands, how unlike the takes are). A new one had to do at
  least as well. **Five did worse and are not used, the old ones stay: `big` (a heavy blow), `sfill` and `sflap` (the sail), `fcast` (the cast), `crackle` (the fire's sparks).** Never made new, so
  the old plays: `tell`, `talk`, `bolt`, `gather`, `rise`, `carve`, `wake`, `drip`, `bite`, `reel`, `fsnap`, `gust`, `cave`, `cricket`, `cuckoo`, `owl`, `tit`, `finch`, `sparrow`, `pecker`, `snow`, `mud` and a few more.
- **Names that are new:** `creaktree`, `crack`, `crash` (a tree), `bush`, `pickbush`, `hitshield`, `hithelm`, `bowdraw`, `arrow`, `swim`, `unlay`, `tumble`, `tap`, `howl`, `geese`, `oars`, `questnew`, `questdone`; `hurt@b` is the blow with his own grunt.

| Song | Title | From | Length |
| --- | --- | --- | --- |
| `day` | The meadow | the third meadow, its hook note for note | 3:23 |
| `day@birch` | The birch path | mine: fiddle and whistle, a walking six; takes turns with the meadow after two times round | 1:55 |
| `dusk` | The long evening | mine: clarinet and cello, between the day's key and the night's | 2:06 |
| `night` | The meadow by night | the third night, lower instruments, a cello line of mine | 2:40 |
| `sea` | The crossing | the crossing, twice as long, the fiddle takes it over | 2:17 |
| `sea@voyage` | Fair wind | the third voyage: horn and strings; Robin never judged it | 1:35 |
| `village` | The village | the village by day, both tunes | 2:04 |
| `title` | Skargard | the calm title, a middle of mine | 2:06 |
| `mountain` | The high fells | the mountain view, fiddle, whistle, horn | 2:00 |
| `cave` | The troll's cave | the troll's cave, twice as long | 2:08 |
| `deep` | Something passes below | the serpent, half as long again | 1:27 |
| `fight` | Shield wall | the chant he liked, on a war horn; two bars rising, then drums all the way; no plucked string, no major | 1:25 |

`rite` stays the old one: it is hummed, and there is no recorded voice to hum it better.

**Measured** (`studios/sound/compared_songs.txt`): peaks 1.8 to 5.6 dB under full; no second thinner than 10 dB under the whole (the old had holes of 11 to 31 dB); in Godot the step over
each loop's join lies within the steps the music itself takes; the notes sounding beat by beat are the old song's (0.77 to 0.92 alike, against 0.51 to 0.74 for beats elsewhere; the cave, all one chord,
says least). `tools/notes_check.py` names every half-tone rub that the chord does not explain; what is left are the tunes' own passing notes.

## Heard in play (G3, 2026-12-28)

`sh studios/sound/tools/heard.sh C:/folder` (six minutes, silent; one scene: `sh tools/play.sh heard tree C:/folder`) plays seventeen scenes with `game/tests/heard.gd`: shore, wood, a
felled tree, a boar, the bow, swimming, building, an evening by the fire, a house in the rain, the village, rowing, sailing with a whale below, the cave, a storm, the rite, wolves, the
start screen. Each scene says what must be heard, what must not and which music; nothing may be doubled or come oftener in five seconds than `MOST` allows. `heard.txt` is the table: how
often, how far off, how loud against his own blow. It measures; it cannot say whether a thing is good to hear.

Put right by it: the oar was nearly as loud as a blow at every stroke (now half); a wolf pack cried in one voice at once, logs and leaping fish came in a heap; the falling tree's own
recorded landing came after the tree lay (now cut when it strikes, and `crash` plays there); the storm's wind was hardly more than a breeze's; birds sang in the storm and crickets and
crows through the rite; the howl would have carried 14 m.

**Not heard anywhere yet:** `oars` (a crew's many oars: there is no crew), `hithelm` (nobody wears a helmet; `foe.gd` calls it when one does). **Has no voice in either set:** cow, sheep, goat, hen.

## What waits for Robin's ear

Nobody has heard any of it. In the menu: old or new for effects, for music, and for each by itself. Most worth his time, in this order:

1. **Blows and the axe** (`chop`, `hit`, `heavy`, `hurt`, `block`, `parry`): the new hurt has far less rumble and more crack.
2. **Footsteps** on grass, sand, wood, stone, water: are they the right loudness under him?
3. **The meadow and the night** against the old ones: are real instruments better than the ones he knows? Then the birch path and the long evening, which are new tunes.
4. **Shield wall:** enough drums, thrilling, not happy? His last word on fight music was no to six of them.
5. **A quest given and done:** a harp and a far horn; too much, or right?
6. **The howl, geese, gulls, deer** made by the model: do they sound like the beasts?

Open for him: accepting Stability AI's licence would give sharper made effects (`studios/sound/soundbox.md`). The season songs of the 2D studio (spring, autumn, winter) lie ready for when the seasons come.

## What an export must do (written down, not tried)

There is no `game/export_presets.cfg` yet. `game/sounds/.gdignore` keeps the folder out of Godot's own list of files, and an export packs only what is in that list, so **an exported game
would be silent**: `Snd` would find neither `index.json` nor any file. One of two:

1. **Lay the folder beside the program (what I would do).** After the export copy `game/sounds/` (45 MB) to `sounds/` next to the `.exe`, and let `DIR` in `snd.gd` be
   `OS.get_executable_path().get_base_dir() + "/sounds/"` when `OS.has_feature("template")`, `res://sounds/` otherwise. Everything is read as plain files (`FileAccess`,
   `load_from_buffer`), so nothing else changes.
2. **Pack it.** Take `.gdignore` away and give the preset the filter `sounds/*` for files that are not resources. Then Godot also imports all 742 files, and it must be seen that the raw
   `.ogg` and `.mp3` are packed beside the imported ones; if only the imported ones are, `_read` has to use `load()`.

Then start the exported game once and look in its log: `Snd` must find 88 and 101 names. `studios/sound/CREDITS.md` goes with a release.

## How it works

Buses: Effects, World, Music, with a limiter over all of it; in a cave the first two get a little echo. 24 of his own sounds and 24 from
places at once, 4 of one name. Songs are read beside the game (a long one takes half a second) and crossfaded over 5 s, 1 s into a fight;
left for less than a minute and a half, a song goes on where it was. All hushes while another window is in front.

`sh studios/sound/tools/test_snd.sh` loads every file, asks for every name in both sets, runs the beds and the crossfades, with no sound driver.
