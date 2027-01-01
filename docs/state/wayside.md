# Met in the wild

Leonard for Angus, GD, 2026-12-31. The wish (Robin, the same day): "Sparingly outside of villages/towns cause thats the "heros workplace". But some ideas outside of villages: poor people at a smaller camp in the woods; fishermen on
a boat or by water; women picking flowers in the mountains/forest. Come up with good ideas that add to immersion and implement it." And of all of it: "So that the world feels more lived in." Who they are and what they say is the
lore's (`game/text/life.json`, `wayside`); how it works and all numbers below are mine, measured by script and felt by nobody.

| File | What |
| --- | --- |
| `tools/world/wayside.py` | where: by rule, out of the land as the game has it; writes `game/data/<water>/wayside.json`. Run last by `world.sh`, `water.sh` and `new.py` |
| `wayside.gd` (`Wayside`) | when: the rule of silence, how they come and go, the first word, the talk, what is kept |
| `wayside_of.gd` | who and what, as plain data: `KIND` (a row a meeting), `WHO` (a row a person), `ROWS` (their errands) |
| `wayside_sets.gd`, `wayside_more.gd`, `wayside_far.gd` | what stands about them: the first three; home's four; the south's and the north's |
| `wayside_doings.gd` | the movements only they have, laid beside `doings_of.gd` |
| `wayside_boat.gd` | Ref and Halli's boat, on `rowers.gd` |
| `wayside_way.gd`, `wayside_cart.gd` | those who walk a way by the clock, and what is drawn along with them |
| `wayside_herd.gd` | the beasts of whoever keeps some |
| `wayside_cut.gd` | the notch in the woodcutter's oak: a tree's own shape with a piece out of it |

The errands are run by `errand.gd`, the bodies moved by `folk.gd`, as in the villages; the wayside is in none of Folk's lists, so no rite, feast or village asks for these people.

## Who there is

| Where | Who | What they do | How often |
| --- | --- | --- | --- |
| Home, the big island | Groa, Skapti and Aud's camp in the wood by Torstensdal | a lean-to under a boat, a fire, washing, snares; the child has a farm of cones | always there |
| | Kolgrim, charcoal burner | his heap smokes white, blue the day after he is met | always there |
| | Kalf, woodcutter, at his oak | a cut in her side; the day after she lies there | always there by day |
| | Dalla and six goats | on the first slopes of the mountain | some days |
| | Gudny and Alof | pick flowers and herbs under the mountain, two places | some days |
| | Ref and Halli in their boat | a hand line off Dagnysnes, two places; at evening they row home to its jetty and go in with the fish | some days |
| | Teit, pedlar | Brynjasmark to Dagnysnes and Torstensdal, rests on a stone with his wares before him | some days |
| South | Cuthwin with Moss and nine sheep | on the hill west of the city, two places | some days |
| | Leofgyth and Tibba, pilgrims | between Humleby and the quay | some days |
| | Hroar with Patience and the hop cart | between Torgnes and Epleton, outside the villages | some days |
| | Ymme, eel fisher | on a brook's bank below Humleby, a brown path to her | some days |
| | Thorarin, skald | on a log under an oak by the road | some days |
| North | Elle and eight reindeer, one white | by a small fire with her sledge, two places | some days |
| | Brusi on the ice | a hole, a hide against the wind, the bucket over against him; on two lakes | some days |
| | Bolli and the wood sledge | the way out from Skuggaby, a lantern at its prow | some days |

## The rule of silence

- **A day is dealt once** (`_deal`) and kept in the save: those who stay (`stays`), and two or three others (`TODAY`; where there are only two, as in the north's summer, one or both), never two within 130 m of each other (`APART`). Whoever he has not met yet comes the sooner.
- **After one is met, whoever he does not know stays away for 7 minutes** of play (`QUIET`). Those who live out there and are known are exempt: they are where he left them, and to them he goes by himself.
- **Nobody comes or goes before his eyes:** they are there from 185 m (`WAKE`), gone at 205 (`SLEEP`), and never appear nearer than 112 (`AWAY`). In the evening or in rain they take up what is theirs and walk home, and are gone when he is far or looks elsewhere.
- **Where** (`KEEP`, `KINDS` in `wayside.py`): 46 m from any village, 70 from a cave's mouth, 24 from a cairn or a rune stone, 55 from an island's high place, 90 from the wreck, 60 from a hut by itself, 115 from the hill that is a giant and 70 from his way by night;
  none on the starter island. No boar has its bed within 45 m of one (`Ch1._let_live`).
- **What he has built or claimed comes first** (`_free`): a claim stone's ground, a piece of his within 17 m or ground he has painted, and nobody comes there; one who walks a way turns before what stands on it. Nothing of theirs is ever in a save as a thing.

Measured (`only=walks`: twenty-four walks of ten minutes at his run, in any direction, half of them with everybody already known): the big island 1.1 to 1.3 met in ten minutes, the south's 0.5, the north's 0.3 (in summer; in winter, with three kinds, not measured); between two he does not know 8 minutes at the least.
The trodden ways from Brynjasmark by Dagnysnes to Torstensdal and back (`only=paths`: ten days, twenty ways of 394 m at his run): 0.3 met on one way, never more than one, and always the pedlar: the others live 90 m and more from the ways. The ceiling is one and a half on the big island (Angus, GD).

## The meeting

- The first word is called from 11 to 18 m (the boat 38), once, when he faces them and nothing hunts him; it stands over the head like what is said in passing. The calling stands by the name until the first talk is over.
- E talks (whoever he faces and has not spoken with today comes before his own meat over their fire): their few lines, then a piece of news; the same day one line more; another day another greeting and the next piece. No mark over anybody: none of them has a quest.
- The camp takes a meal: a word of thanks, a better roof the day after, and Aud gives him something she has found.
- **Kept** in `Play.S.wayside`: `day`, `water`, `out` (the day's deal), `last`, `of` {id: met, day, told, fed, roof, turned, gave, fled}. A save without it begins with none; ids and places that are no longer there are left out.

## What harms them

Nothing does (the simplest honest rule, mine). A blow of his passes through them; one struck within 4.2 m of them, turned to them, and they run: home, or off into the wood where the way home would bring them nearer to him, and are not there again that day; the day after they speak as before. No
beast that hunts him chooses them. A child is never struck at by anything. In a village the pedlar is one among others and does not run from him alone.

## What there is to know when one is added

1. Words in `life.json` (the lore's), a row in `KINDS` and in `OF` of `wayside.py`, a row in `KIND`, one a person in `WHO`; what stands there as a function in `wayside_far.gd`, named in `WaysideSets.lay`; errands in `ROWS`. `python tools/world/wayside.py <water> [picture.png]`.
2. A place is written in its own measure: x to its left, z before it; `s.put` stands and is solid, `s.lay` lies, `s.spot` is where an errand is done, `s.worn` is trodden ground.
3. A load with a staff and a doing never change in the same frame.
4. A `role` of smith or fisher brings an apron (`Folk._looks`), which cuts through itself on whoever sits low: those who sit are farmers here. In the north `look.i` decides the coat (`Folk._warm`); 5, 10, 15 are the short-sleeved one.
5. **On the ice:** `WaysideSets.level` is the ground or, where it is winter, a lake's ice; `Folk._floor` asks it too. The rule puts Brusi where there are 0.7 to 1.05 m of water: the ice there bears.
6. **What is drawn** (`draws`): the cart follows its hitch as a cart does, its wheels turn by the way they go, the beast before it goes along the middle of the way and waits for him and for whoever stands in front. A sledge stands where it was let go of.
7. **The herd's** last number is how near the middle none of them has a place of its own: else a reindeer stands in the herder's lap.
8. Lanterns are `bare` (they throw no shadow): their own posts threw dark fields over the snow.
9. A new world has whichever of home's seven its land has room for (world 7: four of them).

**What it costs:** 0.05 to 0.8 ms a picture beside them, a hundredth of that from afar; 4 to 10 ms in the one picture in which their ground is laid, 185 m off. At 3440 by 1440 with and without them by turns, three times each, the card shared with others' games: camp 96, 55, 99 a second with, 56, 58, 111 without; the heap 112, 62, 116
and 62, 63, 94; the woodcutter 80, 46, 80 and 46, 47, 45. What the others did outweighs what these cost; measured since with the card free: `CLAUDE.md`, "Frame time".

**The boat's evening** (`WaysideBoat`): the line and the rope are taken in, they row home by `home`, she is laid at the free side of the jetty (`berth`, chosen by `tools/world/wayside.py`: deep enough, clear of the boats that lie there, never under the boards), the oars laid in 5 m before; Halli steps up first,
then Ref with the basket of fish, and both walk to the village's fire. She lies there until he is away or has slept. Lies one of his own boats in her place, they stay off it. Others' rowing boats, those met at sea too, leave a faint wake (`boat_wake.gdshader`).

**In winter** the camp, the heap and the goats' slope are left (`Site.left`): what is theirs (`goes` in the sets: pot, washing, sacks, tub, snares) is gone with them, no smoke, no fire, the trodden ground lies under snow; the boat on its stakes, the logs, the heap and the hut stand. In spring all of it is there again. The pedlar does not lay his wares out in the snow.

**Tests:** `LIGHT=1 T=590 GODOT="--headless --fixed-fps 60" sh tools/run.sh bot=wayside_test most=580 [only=deal,walks,paths,camp,...] [water=south|north]`; pictures: `bot=wayside_look id=camp out=C:/folder see="far:0,24,1.7:0,0,1"` (its head says the rest).

**Not felt:** nobody has played it; how it is to meet them, and whether it is rare enough, is Robin's to say.
