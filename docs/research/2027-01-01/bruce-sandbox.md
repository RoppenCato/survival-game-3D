# Self-set goals, driven by the home (Bruce)

Sources are thin on "why"; where I say *memory* I reason from knowing the games, not from a page read today.

## 1) What the best games do, and why players like it

- **Valheim: comfort sets how long Rested lasts.** Only the best item of each kind counts (one rug, one chair, one banner, a hearth...), within ten metres. So every new material found abroad is also "one more comfort item at home", and decorating is never wasted. The buff does not get stronger, only longer: a soft reward, no punishment. This is the single cleanest "nicer home = better trip" loop in the genre. Also (*memory*): the boss trophies hung at the start stones and the portal/cart/longship chain give self-set "I need X to build Y" goals with zero quest log.
- **Minecraft / Terraria** (*memory*): no quests at all; goals come from a recipe seen and wanted. Terraria's NPCs move in when a fit room exists, so a house is an invitation, and each one who arrives sells something new.
- **V Rising:** servants go out and gather in the background; refining stations keep working; the castle's rooms give bonuses when floored for their craft. Reviewers name castle progress as the hook. Players like not redoing the resource layer they have already mastered.
- **Palworld:** PC Gamer's point: automation is loved because it removes the 400th tree and frees the player for what is fun. The complaint is that afterwards the base has nothing to say and the endgame is thin.
- **Stardew Valley:** the community centre is one big visible unfinished thing, filled at the player's pace with whatever he chooses among options; each bundle gives a small useful thing, each room a change in the world. Quests beyond that are a small board, one at a time, ignorable.
- **Satisfactory/Factorio** (*memory*): the goal is always "remove the thing I do by hand". The player writes his own to-do list because the pain is felt first, the cure seen second.
- **Subnautica** (*memory*): almost no quests; a fragment seen is a wish planted.

Common thread: **the player feels a small friction, then sees the thing that removes it, and the thing needs materials from out there.** The home is the quest giver, and it never nags.

## 2) The traps players hate

- **Followers as mouths.** Medieval Dynasty: reviewers describe hauling water, food and firewood to every house, and much of the time spent walking; forum threads are full of villagers who will not eat from the right chest. Upkeep that scales with the number of people turns the reward (more people) into more chores.
- **Automation without sight or control** (Palworld): goods pile up, nobody knows why workers stand idle.
- **Comfort as a shopping list** (Valheim, *memory*): once the list is known, people cram all items round the bed. Ugly, and done once.
- **Decay and upkeep** (V Rising's castle heart, Valheim's rain damage): widely disliked; already ruled out here.
- **Quest logs that pile up** (Enshrouded; a Steam thread complains it is unclear which of many to do). The loved sandboxes have zero to three open asks.
- **Automation that ends the game:** when everything runs itself there is no reason to go out.

## 3) Ideas for this game, best first

1. **Rested, by the home he sleeps in.** Sleeping (or the bed's "rest") under a roof by a fire gives Rested; each *kind* of comfort present in the room lengthens it: fire, bed, fur, table and seat, light, something on the wall, a trophy. One of each counts, so it asks for variety, never quantity, and the "complete home" achievement is already this list. *Why:* every pelt, horn and carved post from abroad has a place to go. *Cost:* small. *Grows out of:* `rest.gd`, the home feat, `decor.gd`. Keep it to one buff; do not add a second "comfort" meter.
2. **The hird's hands: one station, one man, one chest.** A hirdman set to a station (smokehouse, loom, woodpile, fish weir, drying rack) works it from the chest beside it while he is away, slowly, up to a full chest. He never produces from nothing: raw in, made out. *Why:* this is "make it automatic", and gathering gets a purpose: he brings the boar, finds smoked meat on return. *Cost:* middle (errands exist). *Grows out of:* `hird_home.gd`, `errand.gd`. Cap by number of hirdmen, not by menus.
3. **The larder feeds the house, and a full one gives, an empty one takes nothing.** One storehouse; what lies in it is what the hird eats. Fed well they carry the same meal buff he would, at home and on raids (better food = tougher fellows). Unfed: plain baseline, slower at the stations, as already decided. *Why:* stockpiling meat and berries has a real use, and better dishes matter twice. *Cost:* small to middle. *Grows out of:* `meals.gd`, the hird. No per-house delivery, ever (the Medieval Dynasty trap).
4. **The feast before the blót.** Since he turns the season himself: lay a table with N *different* dishes and drink before the rite; the more kinds, the better the year's send-off (one long buff for him and the hird into the next season, a guest or two from the villages). *Why:* a self-timed goal for a whole season of hunting, fishing and cooking, and "different dishes" is his own kind of achievement. *Cost:* middle. *Grows out of:* `supper.gd`, `rite.gd`, cooking.
5. **The home shows what he has done.** Trophy places: a skull over the door, the pike on the wall, a taken shield, a jarl's banner, a named weapon on a rack. Each counts as the "trophy" comfort kind and the hird and guests remark on it once. *Cost:* small. *Grows out of:* `faces.gd`, `decor.gd`, feats.
6. **Rooms that know what they are** (V Rising, lightly): a station under a roof with its own things near (smithy with a water trough and tools) works a little quicker. *Cost:* middle. Only if 2 stands and feels thin; risk of bloat.
7. **The ship as a second home:** what is built or hung aboard (shields, a carved stem, a tent) is the comfort list at sea. *Cost:* middle. Later.

**The three or four loops to carry it:** Rested (1+5), hands (2), larder and feast (3+4), ships.

## 4) What I would not do

- No upkeep, decay, mood meters or firewood for followers.
- No comfort *number* to maximise with twenty item kinds; seven kinds, seen in the room.
- No worker management screen; a man, a station, a chest.
- No new quests for any of this. The home asks by being unfinished.
- No automation of gathering itself (hirdmen felling trees for him): it removes the reason to go out. They refine; he brings.
- Not both "room bonuses" and "comfort kinds" at first: they do the same thing two ways.

## 5) Sources

- PC Gamer, Valheim comfort: https://www.pcgamer.com/increase-valheim-comfort-level-max
- Valheim comfort rules: https://www.corrosionhour.com/valheim-how-does-comfort-work/
- PC Gamer, Palworld and the 400 trees: https://www.pcgamer.com/games/survival-crafting/for-years-survival-games-have-convinced-us-that-chopping-down-400-trees-is-somehow-part-of-the-fantasy-palworld-proves-them-wrong/
- Palworld automation without control: https://www.palmods.gg/blog/palworld-base-automation-fixes
- VGC, Palworld 1.0 review (thin endgame): https://videogameschronicle.com/review/palworld-10-review
- Gaming Trend, Medieval Dynasty ("a tale of many buckets"): https://gamingtrend.com/reviews/medieval-dynasty-review-a-tale-of-many-buckets/
- PC Gamer, Medieval Dynasty review: https://www.pcgamer.com/medieval-dynasty-review/
- PC Gamer, V Rising castles: https://pcgamer.com/games/survival-crafting/v-rising-castle-relocation-heart
- Stardew bundles: https://stardewvalleywiki.com/Bundles
- Enshrouded, unclear which quest: https://steamcommunity.com/app/1203620/discussions/0/4206994256768424538

I only read search summaries of these pages, not the pages in full; Minecraft, Terraria, Factorio, Subnautica and the quest-count claims are from memory.
