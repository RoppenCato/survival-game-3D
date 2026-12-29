# Runes, the altar and the year, as they stand in 3D

`game/src/runes.gd` (`Runes`); the village's own blót is in `ch1.gd`, and the scene of both, from the first drop of blood to the stars, is `rite.gd` (`rite.md`). The 2D design is `docs/runes-rework.md`; this is chapter 1's part of it. **What is here is mine** unless marked.

- **The year:** `Play.S.season` (spring, summer, autumn, winter) and `Play.S.turned` (the day it began). The village's blót turns the first summer. After that a season is due
  once `LONG` 6 days have gone (the 2D's number), and it waits for him: nothing is lost by waiting (Robin, 2026-10-23). `Runes.turn()` turns it the morning after a rite.
- **The altar of his own** (Robin): 12 stone, buildable once Hallveig has spoken of it. A boar, a deer or a wolf is carried there and laid (E), if the season is due and a fire burns
  within 9 m; if not, a line says which is missing. E "Hold the blót": the scene (`rite.md`), and up to three stones rise. He walks up to one, reads what it does and takes it (E); lightning
  breaks the others. If he owns every rune the season turns all the same.
- **How strong the offer is** goes by the beast: boar and deer call up the gentle ones, a wolf the strong ones first.
- **Four places in him:** hand, foot, eye, heart, one rune in each (Robin). A taken stone goes into an empty place by itself. **The library stands round the altar as small stones**
  (Robin), the woken ones red; E at another wakes it there for 5 health, and nowhere else.
- **The seven runes:** the Raven-feeder (hand, `bloodlust`), the Cat's Hush and the Hunter's stride (foot), Berry-blood and the Keen Eye (eye), the Blood-debt and the Stone guard (heart). The Cat's Hush
  and the Blood-debt are Robin's names (2026-10-24); Berry-blood (it was Sugar rush) and the Raven-feeder Robin chose from the Lore Director's (2026-12-28); the Keen Eye is the canon's. What they do is said without numbers (Lorne, LD).
- **Arnor speaks at the blót** if he lives within 30 m of it: a word for the season as the blood falls, another when the lightning has written.
  Ár and Bear strength are gifts beside them, always with him.
- **Winter** gives no berries, grass, flax, angelica or roseroot by hand.
- **Each rune has a stone with its own sign** (Murray, AD): `rune_<name>` red when it is awake, `rune_<name>_off` bare when it sleeps, at the altar, at Hallveig's blót (`rune_ar`) and where the Old Man
  fell (`rune_strong`). Pictures and stones read the same file, `tools/sculpt/runesigns.json`. Signs without the canon's word (`LORE?`): the Stone guard ᛦ, the Hunter's stride and Sugar rush as in 2D.
- **Tested by script** (`play1 altar`): laid too early, laid in time, the storm, a stone taken, winter by morning, another woken. **Not tested:** how each rune feels in play; the runes' numbers are first settings.
- **Not built:** runes that change a key (the guard-blow, the dash), tiers, marks for combinations. They belong to the rework Robin has put with the pet chapter.
- **His own rite waits by its altar** until he takes a stone; the storm, the music and the hush fade between 35 and 70 m from it (`Runes.at_rite`), so he can sail off and talk to people meanwhile.
- **Bear strength** (`runes.strong`): with a beast on his back he runs and sprints as without (`hero.gd`; `qa_odd only=bear`).
