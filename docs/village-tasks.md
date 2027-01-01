# What villages ask for, for as long as one plays

**Put aside (Robin, 2027-01-01, later the same day: "Maybe its dumb to have lots of random quests. Cause then you create this loop of feeling like you have to do them even if you dont want to"). What takes its place: `docs/reasons-to-play.md`. Kept for what is in it about troubles with hidden causes.**

**A proposal (Angus, GD, 2027-01-01).** Nothing of it is built. It grows out of Robin's words of that day:

> "quests are "controlled random". We have a big list of options of quests that can be given to appropriate random npcs. Some key quests take priority."
> "my thoughts with expanding quests later was to generate variations of quests, and that nearby villages would get 2-3 quests at random every few days or so. So that if you want to build next to a village you would get tasks around to do."

## How it stands

41 small quests, each written by hand: 20 at home, 10 in the south, 11 in the north (`game/text/tasks.json`, `src/tasks.gd`). Who asks is dealt by lot in each new game among those whose calling it is. Each is asked once; when they are done a village has nothing more to ask. So the first half of Robin's thought stands, the second does not.

## How I would do it

1. **Every village within a day's walk of where he lives has two or three things to ask, and new ones every third day.** What he has left standing goes by itself and nobody is cross. The story's quests come first, and never more than three at a time in all (Robin, 2026-12-30).
2. **A task is put together out of parts:** who asks (by calling), what is wrong, where (a place that lies in this world), why now (the season, the weather, what really happened there), and now and then something unlooked for. Thirty kinds with five good variations each are better than three hundred that only change a number.
3. **The same trouble can end in several ways.** Wolves at the byre: follow the blood, sit up a night with a torch, or mend the fence.
4. **One sees afterwards that it was done.** The bridge is whole, the boat lies at the jetty, the byre has its door. This is what such tasks lack in most games.
5. **The village comes to know him.** Nothing that falls by itself (reward, never punish). After a handful: greeted by name, a bed, better barter. Later: they come and help him raise a house, and somebody wants to move over to him. That is the peaceful way to a village that swears to him (`docs/world-shape.md`, step 5).
6. **No kind twice running, and none again within ten days in the same village.** Nothing about arrows, no heaps of things as pay, every one gives something that makes sense (Robin's rules).

**Fantasy Life** is worth a thought here (Robin asked to be reminded of it when jobs and progression are designed): there one rises within a calling by what its master asks. So the hunter's tasks could make him better known as a hunter, the smith's as a smith.

## How they can be many without being the same (Robin asked, 2027-01-01)

> "Do you have any ideas for generating 100s (or 1000s) of quests easily that would be fun/interesting for random npcs like i mentioned?"

The number is the easy part, and it is not what makes them fun. What goes wrong in such systems is that only the words change: another name, another cave, the same walk. So one rule above the rest: **every part that is swapped must change what he does, not only what is said.**

1. **A trouble with several hidden causes, not a task.** One is told only what is wrong, and finds out why. "Something takes the fish off my racks at night": an otter (follow the wet prints to its holt, drive it off or leave it a fish), a hungry boy from the next farm (talk to him, or to his mother), a bear (a fight, or a torch through the night). Thirty troubles with five causes and three or four ways to end are about 500 that play differently, before people, places, weather and season are counted; with them, thousands.
2. **They come out of what is true in the world.** The game looks round first: who lives here, what they do, whom they are kin to, which beasts go near, what he has built, what the weather did last night. After a storm a boat is adrift and a roof is open; before winter somebody lacks wood. So they fit whoever asks, in any world.
3. **What was done is the seed of the next.** The boy who stole the fish is who later comes running when the wolves are at the byre, or asks to go with him to sea. Two or three links, never long.
4. **People want things of each other.** Two who quarrel over a boundary stone, one too shy to give a gift, a son who will not fish. He chooses whose side to take, and both remember it.
5. **One in five is not what it seemed.** The wolf is a dog somebody lost; the missing man sits with Gamli and does not want to go home.
6. **Written beforehand, put together by the game.** Hundreds of lines by calling and temper, picked and filled in. No language model in the game: it would need the net, cost money and say what is not so.
7. **Tried by script.** Every combination is played or at least reckoned through in every world: can the place be reached, is the thing there, does it end. That is what makes thousands safe.

What costs work is each new trouble (something to follow, something to see afterwards), about as much as a small quest by hand; each cause after that is cheap. So ten troubles first, with four or five causes each.

## The order

1. Ten kinds at home, asked anew, in Robin's own world. *Done when* a village he lives beside has had something new to ask for thirty days without a kind twice running.
2. What is seen afterwards, and being known.
3. The south and the north, and then the rest of the kinds.

What can go wrong: tasks that feel like chores. So they are few, near, short, and never needed for the story.
