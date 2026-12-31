# Life in the villages, at his own home, and a little of it in the wild

Robin, 2026-12-31: "I want you to do some research on good idle activities for village/city people, and expand on the system we have. So that the world feels more lived in. That they walk qround the village and do things. Its great if the same
system can then also be used for your own village, so that the hirdmen and workers feel more alive and interesting. I also think it would be good if you see the name of the person when you walk close. Sparingly outside of villages/towns cause thats
the "heros workplace". But some ideas outside of villages: poor people at a smaller camp in the woods; fishermen on a boat or by water; women picking flowers in the mountains/forest. Come up with good ideas that add to immersion and implement it."

How it is done is **mine** throughout. The research is `docs/reference-life.md`.

## What we had

Everybody has a house, a bed, a calling and a day: up at dawn, from one place of work to the next, a meal at noon, the fire of an evening, two who stop to talk, in when it rains (`folk.gd`). What it lacks: nobody ever carries a thing through (the washing taken to the water, washed,
hung up); all of a calling do the same few things; nothing is the worse or the better for their work; no children, no play, no music; nobody has habits one could come to know; his own fellows have a thinner system of their own (`hird_home.gd`: sit, stand, "work").

## The idea: errands, not idling

1. **An errand is a small story in steps**, each step at a place one can see, with something in the hands: fetch, carry, do, put away. One look tells what he is about, from thirty metres by what he carries, from ten by what his hands do, from three by his face and the trace he leaves.
2. **The thing knows how it is used, not the person** (from the makers of Kingdom Come: one man furnished a village with two hundred such things in two days). Bench, well, tub, pot, block, rack, line, stall each say where one stands or sits at them, how high the hands go, what is held, how many may use it, what it leaves
   (`uses.gd`, plain data by the thing's name). What a village is given by rule, or he sets down at home, is in use at once. **One table (`acts.gd`), plain data as well**, says of every errand: who does it (calling, man, woman, child, old), when (hours, season, weather), alone or with whom, its steps, what it leaves, how often. A new errand is a new row, never new code.
3. **One runner that knows no village.** It asks its ground for places ("a water's edge", "a door", "a line to hang on", "a field", "a bench in the sun") and tells its person: go there, with this in your arms, do that. `folk.gd` gives it the villages, `hird_home.gd` his own ground, `wayside.gd` a camp in
   the woods. So whatever he builds at home (a bench, a loom, a fence with hens, a washing line, a bridge) is something his people begin to use: that is what makes his village live.
4. **Everybody has habits.** Three or four fixed things a day at a fixed hour, by his calling, his age and himself (by hand for home water's people and those of the south one knows, by number for the rest): Old Aslak on his bench in the first sun, Gorm to the well after his meal. Between them, errands by weight; never the same one twice running, never
   more than two at the same thing in one village unless the thing is done together.
5. **Together.** Some errands need two or more: a saw, a net, a haul of a boat, a wrestling bout with onlookers, a board game with one who looks on, a story by the fire, music and those who dance to it, a mother and a child, haggling at a stall, a cart one draws and one pushes.
6. **They leave traces:** washing on the line in the morning and none at night, chips by the block, fish on the racks, a swept yard's dust, smoke where something is cooked. Small, and gone again by themselves; nothing of it is kept in a save.
7. **They notice:** the weather (hood up, in under the eaves, the washing taken in), the hour, each other (a nod in passing, by those who live together a word), him (as now; children come after him a little way and scatter), a blade drawn (children in, the grown stop). Never in his way, never a crowd at a quest's person, never a voice over another.
8. **What must hold is five minutes, not a day:** an hour by day is 95 seconds of ours, and he seldom sees more of a village at a time. So: never the same thing twice in one view unless it is done together; when a village wakes everybody is somewhere in the middle of an errand, half of them on the way; two to four times as many places as people; nobody
   stands with empty hands for more than eight seconds; each one's clock is ten to forty minutes his own, so that never all rise at once.
9. **Two meals, as they had them**, in the middle of the morning and in the evening: the evening's fire is a supper with bowls, and work goes on at noon after a rest in the shade.
10. **Rain does not empty a village.** The washing in at a run, a third still out with the hood up, two or three under the eaves with handwork, smith and loom and byre as always; in a storm all in, light under the doors.
11. **They were busy before he came and are so when he goes.** Eyes and head first, the hands work on; two at most look at one time, one greets and not again for three minutes. At a drawn blade they stop and look; at a blow they step back; at blood they run.
12. **Few and good.** An errand that does not read at once, or that looks silly the tenth time, goes out again.

**First rung, 18 things** (`reference-life.md`, table B, marked 1): water hauled home and poured out; wood split and stacked; wood to the fire; the pot stirred; fish hung; hay mown; hay raked; spinning on foot and at every talk; washing at the shore; washing hung and taken in; the smith's round of fire, anvil and water; nets mended; whittling; wares looked at and bargained
over; goods up from the ship; chase; the old in the sun; hair combed. It is watched five days by script and five minutes by eye before anything is added. Then up to about 45: five errands a trade, twelve everybody's, six for the evening, five for rain, four a season, two an age.

## Children

They live where people live at peace (T52: mine, long recommended): one to three in a village, some more in the town, two in Skuggaby. **Nothing can hurt them and nothing ever tries**; at a drawn blade they run in; at the raided places there are none, nor in a raid on a village. They play (tag, a ball, sticks for swords, skipping stones, a hoop, riding a fence), help (a small bucket, feeding hens,
goats), sit by the fire at stories, go to bed early.

## Names

The name of whoever he looks at from near stands small over the head, softly come (from 6 m) and gone (at 7.5), with the calling under it in smaller letters: one at a time, two at the very most. In a village the name at once; a wanderer in the wild is "Goat girl" or "Charcoal burner" until he has talked with them. Never in a fight, a rite, with a board open, over somebody hidden by a wall; it makes room for the ! and the ?. For everyone who is somebody: villagers, Arnor, his fellows, those of the wayside. A choice in the settings.

## Outside the villages: seldom, and worth it

The wild is the hero's place of work: silence is the rule. **At most one such meeting on a walk of some minutes, never two in sight of each other, none on the starter island before he has sailed (no glimpses in chapter 0), none near a quest's place, a cave, a wreck, his own ground.** They are there on some days and not on others, gone home by night or sitting by their fire. Each can be
seen from afar as something small (a thread of smoke, a red skirt on a green slope, a boat lying still) and gives a little when he comes (most want nothing at all): a word, a rumour, a small thing for a kindness; nobody attacks, nobody is attacked, nothing is lost by passing by.

| Where | Who |
| --- | --- |
| Home water | **Poor folk at a camp in the wood** (a shelter of boughs, a small fire, a pot; three of them; a meal given is remembered); **fishermen**: one in a boat with a line off the shore, one on the rocks with a rod; **women gathering** flowers and herbs on the mountain's meadows, berries in the wood; a **goat girl** with her goats on a slope; a **charcoal burner** by his smoking clamp; a **woodcutter** at an old pine |
| On the ways between villages | a **pedlar** with his pack, one who carries a sack to the next village and back |
| The south | a **shepherd** and dog on the chalk; **pilgrims** two and two to the church; a **carter** on the road; an **eel fisher** in the marsh; a skald who rests under an oak |
| The north | a **herder** with reindeer; one who **fishes through the ice**; one who draws a **sledge of wood** home with a lantern |

**What makes a meeting good:** seen in three steps, a sign from 100 m (smoke, a song, an axe), a picture at 40, people at 10; whoever does not care runs on and has still had something. They were busy before he came. They remember: the second meeting is worth more than the first (the poor have a roof then, the pedlar knows his name). They belong somewhere: the
fishermen's boat lies at its own village of an evening. An empty camp, cold ashes, a hut in winter count too. One in six to eight minutes of walking, at most three or four on the big island at a time.

## Who builds what

| Part | Files | Who |
| --- | --- | --- |
| How things are used, the table, the runner, the villages' people by it, habits, children's days | `uses.gd`, `acts.gd`, `errand.gd`, `folk.gd` | Russell |
| New movements, things for the hands, loads, children's figures | `ways.gd`, `man.gd`, `tools/sculpt/life_*.py` | Graham |
| Names | `ui/names.gd` | Ross |
| His own people by the same table | `hird_home.gd` | Ross, when the runner stands |
| The wayside | `wayside.gd`, `game/data/wayside.json` | Leonard |
| What they say | `game/text/life.json` | Vernon |

## Judged by

Pictures and strips of a day in each village, looked at blind beside the old ones; a day counted by script (who did what, how often the same, who stood idle, who walked through what: `folk_days`); the cost at the market and in Brynjasmark, before and after (at most half a millisecond of our own code more in the town).
