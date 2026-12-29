# Reports: what Robin finds, told to the game

Robin, 2026-12-29: "easily just press a key ... and it would recordd my voice and transcribe it? And also take screenshots if needed? ... compile them into a bullet point list that you then can read and fix".
The key is **N** (Robin). Everything stays on this computer: `reports/` in the main folder, which git does not see (the repository is public).

## For Robin

- **N, talk, N again.** The game goes on meanwhile. A red mark high on the glass moves with the voice; if it hears nothing for three seconds it says so. Three minutes at the most.
- **Esc, Reports:** which microphone (all that Windows knows of), a bar to try it with, and every report told so far. Mended ones say "Mended: look again" with my answer; "It is good" or "Not yet" is Robin's to press.
- Then in the chat: **"read my reports"**.

## What a report holds (`game/src/report.gd`)

| File | What |
| --- | --- |
| `voice.wav` | the voice, 16 bits, one channel; its length is written every second, so a game that falls over loses at most one |
| `before_8.jpg` … `before_1.jpg` | small pictures of the eight seconds before the press |
| `at.jpg`, `end.jpg` | whole pictures at the press and at the end |
| `while_01.jpg` … | small ones, every 2.5 s while he talks |
| `now.save` | the game as it stood (not on the start screen, not while he lies dead) |
| `report.json` | place, eye, hour, weather, water, raid, in hand, quest, board, what E would do, who is near and what they do, frames a second and the worst moment lately, the last 60 quarter-seconds of his way, the last 40 keys, the faults the game has had, the version |
| `words.json` | what Whisper wrote, with how sure it was of each piece |

`reports/faults.txt` notes every fault of a script by itself, with place and version, whether Robin says anything or not.

- **The microphone** is open between the two presses and for twelve seconds when it is tried on the page, never else. It is read straight from the engine (`AudioServer.get_input_frames`), so it is on no bus and is never heard in the speakers. A run by script never opens it (`Report.feeds`: a file is heard instead);
  only `report_odd mic="<name>"` does, for two seconds, and counts frames without keeping any.
- **Small pictures** are drawn over by the card into a view of their own, 540 high, and fetched without waiting (`texture_get_data_async`); they become a jpg on another thread.
- **When a report is mended and the mending is on `main`, it is taken away** (Robin, 2026-12-29): `python tools/reports.py clear` puts those marked "mended" or "good" in the Recycle Bin and says which stay. "Not yet" can then no longer be pressed for them; what is still wrong is told anew with N.
- **Robin speaks them in English from now on** (Robin, 2026-12-29), Swedish as before is understood too.
- **Words:** `tools/words.cmd` runs Whisper (`engine/whisper/`, not in git: release b5907 of whisper.cpp for the processor, model `ggml-large-v3-turbo-q5_0`) at the lowest priority on four threads, English or Swedish as it hears, with the game's names in `NAMES`: a new name worth knowing is added there.
  Eleven seconds of voice took 20 to 45 s beside a running game. One left over when the game was closed is written out at the next start, or by `tools/reports.py`.

## For me

`python tools/reports.py` (its head says all of it): lists the new ones with what Whisper was not sure of, `sheet` lays the pictures out, `stand` gives the line that puts him where he stood (`game/tests/stand.gd`), `mark <id> mended "answer"` answers. "good" and "again" are Robin's alone; what he has called good is Checked in the chapter's list.

## Tested

**What it costs** (3440 by 1440, the card free, by the steading, 2026-12-29): 72 frames a second with nothing of it, 74 while it remembers the last seconds, 71 while he speaks; the worst single frame 16, 17 and 23 ms.

`bot=report_test voice=<wav>` (a computer's voice through the whole of it; `price=1` what it costs in frames), `bot=report_odd` (on the start screen, with the menu open, in the cave, dead, over a save that is opened; throwing away). Not tested: Robin's own voice and microphone, Swedish.
