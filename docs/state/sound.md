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

## How it works

Buses: Effects, World, Music, with a limiter over all of it; in a cave the first two get a little echo. 24 of his own sounds and 24 from
places at once, 4 of one name. Songs are read beside the game (a long one takes half a second) and crossfaded over 5 s, 1 s into a fight;
left for less than a minute and a half, a song goes on where it was. All hushes while another window is in front.

`sh studios/sound/tools/test_snd.sh` loads every file, asks for every name in both sets, runs the beds and the crossfades, with no sound driver.
