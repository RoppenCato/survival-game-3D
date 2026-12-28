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
| `Snd.around({...})` | what is round him, a few times a second: trees, shore, fire, wind, brook (0 to 1), night, dusk, torch, aboard, sail, fells, cave ("", "troll", "mine", "sea"). Wind, leaves, waves, birds, crickets, the fire's crackle and the cave's drops follow from it. Not called: shore and trees are guessed from `tick` |
| `Snd.place("village")`, `Snd.place("village", false)` | the music of a place, when he comes and when he leaves: mountain, sea, village, cave, deep (something passes below), rite, fight, title. Several may hold at once, the later in that list is heard. With none the hour decides: day, dusk, night |
| `Snd.heard` | the last names asked for, for tests |

Names of sounds: `game/sounds/names.json`, with what each is.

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

## What waits for Robin's ear

Nobody has heard any of it. In the menu: old or new for effects, for music, and for each by itself. Most worth his time, in this order:

1. **Blows and the axe** (`chop`, `hit`, `heavy`, `hurt`, `block`, `parry`): the new hurt has far less rumble and more crack.
2. **Footsteps** on grass, sand, wood, stone, water: are they the right loudness under him?
3. **The meadow and the night** against the old ones: are real instruments better than the ones he knows? Then the birch path and the long evening, which are new tunes.
4. **Shield wall:** enough drums, thrilling, not happy? His last word on fight music was no to six of them.
5. **A quest given and done:** a harp and a far horn; too much, or right?
6. **The howl, geese, gulls, deer** made by the model: do they sound like the beasts?

Open for him: accepting Stability AI's licence would give sharper made effects (`studios/sound/soundbox.md`). For a release: `game/sounds/` carries `.gdignore`, so an export
leaves it out unless it is laid beside the game or the mark is taken away; the season songs of the 2D studio (spring, autumn, winter) lie ready for when the seasons come.

## How it works

Buses: Effects, World, Music, with a limiter over all of it; in a cave the first two get a little echo. 24 of his own sounds and 24 from
places at once, 4 of one name. Songs are read beside the game (a long one takes half a second) and crossfaded over 5 s, 1 s into a fight;
left for less than a minute and a half, a song goes on where it was. All hushes while another window is in front.

`sh studios/sound/tools/test_snd.sh` loads every file, asks for every name in both sets, runs the beds and the crossfades, with no sound driver.
