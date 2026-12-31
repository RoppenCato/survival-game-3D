# Fishing

Robin, 2026-12-31: "Also, implementing fishing, and have that as a quest from a fisherman. Find out what people enjoy about fishing in games, and create a great, relaxing, fun way of fishing."

**What Robin decided for the 2D game holds** (2026-10-24 and 25): the catching first built was "too hard to catch"; "I dont want it to be the same catching system as Stardew valley ... I want the catching to be 'live in the game' so it doesnt become a minigame ... guiding it in the water somehow"; "casting is just one mouse1, and if you press mouse2 you cancel fishing". The world's rule is reward, never punishment.

## What stood before this (from the 2D game, thinned)

`fish.gd`: a cast to a fixed distance, a float that dips, then hold to draw and let go when he runs, with a gauge on the glass; one kind of fish. Gamli on Tangholm teaches it (`quest.fish`), and Robin had not come to it yet. The fish guided in the water, which Robin asked for, was left out. It is made anew; Gamli, his quest and what he says stay the beginning of it.

## How it is to be (mine, after `docs/reference-fishing.md`)

**Three moods in one cast: calm, start, fight**, 15 to 40 seconds. Everything is seen in the water, on the rod and on the line, and heard; nothing of it is a gauge.

| Part | Time | What one sees and hears | Hands | If he errs |
| --- | --- | --- | --- | --- |
| Look | as he likes | shadows by kind and size where the water is clear and shallow; rings on the water; a cat on the jetty that stares at the right spot | walks | nothing |
| Cast | 0.8 s | the line's long curve; a plop that is never quite the same | left: a press short, held to 1.2 s far; it lands where he looks | on land it comes back |
| Wait | 4 to 10 s in a good hour, 12 at most | a shadow within 3 s, turns, noses (one to three small nods), goes, comes back | none; from the second cast he sits down, the eye glides slowly out to the water until the mouse is moved; health and breath mend as by a fire | an early press does nothing |
| Bite | open 1.4 s | the float goes under with one deep, wet sound that nothing else in the game has | left | the same fish comes back in 2 to 5 s |
| Fight | 5 to 20 s | he swims there, a dark back with a wake, and one sees which way his head points; the rod bends as he pulls, the line hums | **lean against his run, draw when he turns**: left held (or W) draws, A and D lean the rod to the left and right of the picture and turn his head | drawing against a run gains nothing and never costs him |
| Up | 2 s | held up in both hands in the light; name and length small and low, "the longest yet" when it is; into the book | none; left casts anew | |

- **He comes in by himself; skill makes it quicker and finer.** The line never breaks, the rod never wears, no bait is lost. One way only to lose him: six metres past the cast for a second and a half, which takes doing nothing.
- **Easy first:** perch and herring come on the left button alone.
- **Six manners of fighting**, so that it is never the same and one knows him before one sees him: tugs (perch), weight (cod), rush and hang (pike), leaps (salmon, garfish: ease off while he is in the air), bottom and roots (eel, flounder: one long pull), zigzag (trout).
- **Who bites** goes by water, season, hour and weather, told by what one sees and by what folk say. A bare hook with a shred of meat is always there and free; a worm, a mussel or a small fish draws one kind sooner and is never needed.
- **The bag keeps one thing, fish**, one to four of it by size; kind, length, place and hour live in the book, on a page of its own. Salmon and eel are things of their own, for a dish each.
- **It grows by craft** (as in Fantasy Life, of which Robin wants to be reminded here): a longer cast; the counter-pull, a press just as he turns; telling the kind by the shadow.
- **Company:** a villager who sits down and fishes beside him and says little; the fishermen by the water cast, wait and lift as he does.

**First settings:** draw 2.6 m a second with his head toward him, 0.4 across, 0 in a run; a run goes out at 2 m a second for 1 to 1.8 s; a lean against him turns him in half a second and halves the run. A perch about 5 s, a pike 9, a salmon 15.

**In rungs:** 1 the cast, wait, bite and leading, with perch, herring, pike, flounder and cod, and Gamli's quest; 2 sitting, company, holding up, the page in the book; 3 the rest of the table (trout and salmon with the rivers, burbot and char with the ice); 4 one basket trap, set with E and emptied in the morning, never empty; 5 the spear by torchlight on still nights.

## The fisherman's quest

It takes `quest.fish` as it stands and gives it a second half. Names and words are the lore's.

1. **"Sit down."** Gamli gives the word on hazel; one cuts and binds the rod; he sits at the jetty's end and casts first. One casts beside him; the first bite comes within six seconds and is a perch, whatever one does. A line of his at each part, no board of keys.
2. **"Turn her."** The third or fourth fish is a small pike: his one line as she runs. Lost, he laughs and she comes again. Then soup over his fire: the dish he teaches.
3. **"The one in the reeds"**, a quest of its own when he has seen three kinds in one's hand: a pike everybody has seen, a shadow as long as an oar. Three people know one truth each: where (Gamli), when (one who rinses there: when it is so still that the smoke stands), with what (his old rival over the water, who will not speak to him). In her lip hang two old hooks, one of each man's: both have said for twenty years that he alone had her on.
4. **A choice, both good:** let her go, and the luck of it is larger fish from then on, and she is seen now and then; or keep her, the head for one's wall and a feast at the jetty. Either way the two hooks brought home set two old men on one bench, fishing, from then on: the island is changed, and one sees it.

What it gives: the skill, the soup, then Gamli's own line of horsehair (a longer cast). Never fish. Afterwards one may sit down beside him any evening, and now and then he names what bites where tonight. In winter he sits at a hole in the ice.
