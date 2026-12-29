# soundbox (now called Mirli): what it is and what it was good for

Robin asked for it (2026-12-28: https://github.com/mirli-ai/soundbox). The repository has since been renamed Mirli; version 0.11.0 is what was tried, on his computer, in
`studios/sound/work/` (not in git). Its code was read before anything ran. **All here is measured.** Its beasts and birds are in the
new set, which Robin has heard and likes as a whole ("The new music and sounds are great.", 2026-12-28); none of them was named by itself, and its songs nobody has heard. The start screen's theme now has three of its players in it (below); nobody has heard that either.

## What it is

A program on one's own computer (a window, a web address, a command line and a server for assistants) that runs open sound models on the graphics card: one writes what
should be heard, it makes a clip. MIT licence. **No account, no key, no payment, and no sound or text leaves the computer**; the only calls out are a check for a new version
and a count of stars, turned off with `MIRLI_UPDATE_CHECK=0`. The models are fetched once from their makers' pages.

| Model | For | Licence | Tried |
| --- | --- | --- | --- |
| MiDashengLM-Gen (3.1 GB) | effects, places, beasts; 16 kHz, one channel | Apache 2.0, no military use | yes, about 190 clips |
| ACE-Step 1.5 Turbo (5.8 GB) | songs, 48 kHz stereo; can also continue, cover or repaint a song | MIT | two songs, and as a player in one of ours: in the game |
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
`studios/sound/work/gen/ace_day_1.wav` and `ace_fight_1.wav`. 
**Playing a song of ours ("cover"): this is what it is good for.** It is given a recording and words, and plays it again with other players. Tried on the start screen's theme (27 answers):
- **How near it keeps is one number (`stay`, `audio_cover_strength`; it moves in eighths, so 0.25 and 0.3 are the same).** At 0 three notes in ten of the tune are gone; at 0.15 most of it holds, and the instruments may still change; from 0.35 everything stays, our instruments too.
- **A whole song gains little:** where the tune is safe the players stay ours as well, and it comes back too wide, with thin places 11 to 20 dB down.
- **One group at a time is the way:** the strings alone, a line shaped with the hollows of a mouth and asked for as a choir without words, the fiddle asked for as a nyckelharpa. Then nine notes in ten or more stand where they were written, within 4 to 8 cents,
  in time (one came 100 ms late and is moved back). Harp, flute, horn, bass and drum stay our own recordings. `tools/theme.py` writes the groups, lays the answers in step, makes them go round, narrows them and mixes.
- **The raid's harp** (`warsong.py`, version A, 2026-12-29): our own bowed harp of 116 seconds asked for as a tagelharpa. One answer (`work/theme/raid_a/_out/harpa1.wav`), 10 ms late and put right: 96 to 100 % of the tune in every line in tune (ours 89 to 100 %), 95 % of its strokes
  within 19 ms after the beat. It leads, ours lies 8 dB under it. Men and horns were to be tried too, but the card was busy that evening: only this one was finished in the twelve minutes a batch is given, and there was not memory enough to begin again. `cover.py` now keeps what is finished when the time is out.
- A single file of 170 seconds takes 10 seconds when the card is free, 40 when others use it. The answers lie in `work/theme/hall/` (`strings3`, `voices1`, `fiddle2`); without them only `theme.py mix band` can be made again.

## Using it again

**One model at a time, in its turn, and gone when it has answered:** they take 10 GB (the server) and 12.6 GB (songs), and two at once filled the computer on 2026-12-29. So never start one by hand: `studios/sound/tools/soundbox.sh` takes one of the places the games wait for
(`tools/gate.sh`), starts only with 15 GB of memory and 25 GB of disk free, and ends its own server after the batch, also when it fails.

`sh studios/sound/tools/soundbox.sh ask LIST.txt` asks for clips, one a line
(`name | seconds | how many | what is heard`), into `studios/sound/work/gen/`, and measures each; `MODEL=audiocpp-ace-step` for songs. `tools/survey.py` and `tools/see.py`
measure and draw what came. Say what is heard, not what it is for; ask for four and throw away three.
`sh studios/sound/tools/soundbox.sh cover SONG LIST.txt` has a song played again, many answers in one loading (`name | which recording | seed | near | stay | what is heard`), `cover.py look SONG` measures them.
