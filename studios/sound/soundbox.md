# soundbox (now called Mirli): what it is and what it was good for

Robin asked for it (2026-12-28: https://github.com/mirli-ai/soundbox). The repository has since been renamed Mirli; version 0.11.0 is what was tried, on his computer, in
`studios/sound/work/` (not in git). Its code was read before anything ran. **Nobody has heard its results: all here is measured.**

## What it is

A program on one's own computer (a window, a web address, a command line and a server for assistants) that runs open sound models on the graphics card: one writes what
should be heard, it makes a clip. MIT licence. **No account, no key, no payment, and no sound or text leaves the computer**; the only calls out are a check for a new version
and a count of stars, turned off with `MIRLI_UPDATE_CHECK=0`. The models are fetched once from their makers' pages.

| Model | For | Licence | Tried |
| --- | --- | --- | --- |
| MiDashengLM-Gen (3.1 GB) | effects, places, beasts; 16 kHz, one channel | Apache 2.0, no military use | yes, about 190 clips |
| ACE-Step 1.5 Turbo (5.8 GB) | songs, 48 kHz stereo; can also continue, cover or repaint a song | MIT | two songs |
| Stable Audio 3.0, effects and small music | 44.1 kHz, the sharper choice for effects | Stability AI Community License, free under a million dollars a year, with conditions | **no: the licence is Robin's to accept** |
| ControlFoley; MiniMax Music 3 | effects to a film; songs | not for sale; conditions | no |

## How good it measured

**Speed:** 38 clips of 2 to 8 seconds in 71 seconds; a minute of song in 20 seconds. It holds about 5 GB of the card while a model is loaded.

**Effects: good for beasts and water, bad for blows.**
- **Used in the game:** wolves' howls, gulls, geese, crow, raven, two songbirds, a wolf's snarl, boar, deer and bear, water along a hull. The old ones were synthesized
  or missing; these have the roughness of real voices. (Each is cut, cleaned and made level: `gen()` and `hush()` in `tools/new_effects.py`.)
- **The farm (second asking, 100 clips):** cow, sheep, goat and hen are used; one clip in three was clean. Ice was not: asked for a crack in the ice it spoke, asked for a lake that sings it
  gave noise. Whales came as gurgling.
- **Usable, but a recording was better:** rain on leaves, waves, trunks cracking.
- **Not usable:** an axe in wood (60 to 75 per cent of it under 125 Hz, the strike anywhere from 0.1 to 1.5 s into the clip, no crack), footsteps (drowned in noise), a man's
  grunts, a campfire, a woodpecker, a tit (it made music), a hand picking berries (it made speech). "Owl" and "cuckoo" gave other small birds.
- **Always:** nothing over 8 kHz, a floor of noise under it, a length that is only roughly the one asked for.

**Songs: the asked key and nearly the asked speed, but not a game's loop.** Asked for F major at 118 it gave F major at 110; asked for D minor at 124 it gave 124. But the
summer piece begins and ends in silence (its thinnest second 30 dB under the rest), its tops were clipped, the fight has two thirds of its energy under 125 Hz, and it cannot be
told a tune: Robin's hooks would be lost. So the songs were played on recorded instruments instead (`tools/songs.py`). The two tries, for his curiosity:
`studios/sound/work/gen/ace_day_1.wav` and `ace_fight_1.wav`. Its "cover" of a song of ours was not tried; that is where it might still be useful.

## Using it again

`sh studios/sound/work/mirli.sh --port 17555 --no-ui` starts it (left stopped). `python studios/sound/tools/ask_soundbox.py LIST.txt` asks for clips, one a line
(`name | seconds | how many | what is heard`), into `studios/sound/work/gen/`, and measures each; `MODEL=audiocpp-ace-step` for songs. `tools/survey.py` and `tools/see.py`
measure and draw what came. Say what is heard, not what it is for; ask for four and throw away three.
