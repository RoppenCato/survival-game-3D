# The southern water: Eikesund, Akkerey and Steinborg

Robin, 2026-12-29: "Make the southern islands with roads and the massive city. Surrounding islands and cities, villages. Remember you need high thick stone walls for big cities." Before that (2026-11-30): "the south's great town,
built from the bottom of its island to the top, uphill, the jarl's castle highest, entered from the south; surrounded by smaller towns and villages spread like an anchor on the map, roads all over, harbour villages on the sides."
"Walls and fences never look square." How it is done here is mine (Vern, for Angus, GD). The names and people are Lorne, LD's (`game/text/waters.json`), the city's pieces Murray, AD's (`docs/state/models.md`), the maker Keith's (`docs/state/waters.md`).

## Making it

`python tools/world/south.py` writes `game/data/south/` anew in a minute and a half, the same every time; nothing in it is placed by eye alone or edited after. `sh tools/run.sh water=south ...` shows it.

| File | What |
| --- | --- |
| `tools/world/south.py` | the order it is made in, the water's own numbers (light, haze, weather, beasts), `ways.json` for the test |
| `south_land.py` | the anchor's coast and its heights, the hill, the smaller islands' outlines |
| `south_city.py` | streets, squares, plots, the walls' lines. A street is a line of points with its height; the houses come along it by rule: kinds by street, gables to it, alleys and yards between |
| `south_wall.py` | a wall laid length by length out of the kit along such a line, bends of 15 or 30 degrees, towers, gates, stairs up; closes on itself |
| `south_kit.py` | Murray, AD's rows (`assets/models/city_buildings.json`) as the maker's houses; `INSIDE` what is ours to add in a room; stand-ins where a piece is missing |
| `south_town.py` | quay, market, church, castle, what stands along the streets and behind the houses; who lives there |
| `south_wares.py` | what the shops sell (`S`, `M`), which house is which merchant's (`SHOPS`), the way through each shop for the walking test |
| `south_country.py` | fields, hedges, orchards, the four villages at peace, roads and bridges |
| `south_raids.py` | the six guarded places and their rows for `RaidPlaces`; Alfric's two wrecks |

**After a change of a shape or a row of Murray, AD's: run it again**, the houses' plots are cut to their size.

## What stands

- **Steinborg** on the hill in the middle of Akkerey, from the quay in the south to the castle's rock 76 m up. 332 houses wall to wall along 25 streets, yards with wattle fences, sheds and plots behind them. The Long Quay with seven jetties, steps
  down into the water and nets for who has fallen in; Undergate with the market; Overgate with the cloth hall's square, The Bell Church in its yard of grass and graves; the castle with the keep, the jarl's hall on its terrace, barracks, stable, smithy, kitchen, chapel.
- **The walls:** 8 m high with a walk at 7 (the castle's 13 and 10), in lengths of 6 m that follow the slope in steps of 1.5; three gates in the town's, one in the castle's; stairs up by the gates. Guards at the gates, others on the walk. The walk, the towers, the gates, the stone quay, the street stairs and the bridge are marked `stone` (`south_kit.stone`): his feet sound so, and five metres up on it `seen:wall` is his, which the gateman's small quest waits for.
- **The city's peace** (`Ch2.struck`, `broken`; mine): who strikes somebody there is told twice, and at the third blow of a day the peace is broken until the second morning: the merchants do not sell, Ubbe says why, and Onund lifts it at
  once for 10 silver (`FINE`). Nobody is attacked, nothing is lost.
- **Shops** stand on the map and the little map with a sign each (`Trade.shops`, `ui/signs.gd`), once he has seen them.
- **At peace:** Humleby (hops), Epleton (orchards), Sildevik (herring), Tarwick (Rane's yard), roads to all, bridges over the rivers.
- **Guarded:** Skarvey, Skarvik, Alderholt, Kirkholm, Havrestad, Torgnes, Vesterborg. **Where they stand and what they hold is `south_raids.py`; how they fight is Dale's** (`docs/raid-3d.md`): the rows go to `water.json`, `raids`, and `RaidPlaces` reads them there.
- **The church on Kirkey** (`city_oldChurch_1`; mine, on Angus, GD's order: "as the Bell Church is in the city but poorer and older"): of stones off the fields, its altar to the east; folk go in by the small porch on the south side, a second door is in the west gable.
  Within: a clay floor with worn flags, a rough font, one bench, a ship and two saints half gone on the lime, a carved screen with 1.3 m between its posts, the choir with two candles, a lamp and the altar. **What is taken in the raid lies inside it:** the cup and dish and the cross on the altar, the chest in the choir,
  a crate by the west door (`south_raids.py` `kirkey`, in the church's own measures; the cross in `raid_places.gd` in metres from the place's middle: who moves the church moves it too).
- **Marks** for the quests (`Waters.it.marks`, `ch2.gd`): `steinborg`, `inn`, `church`, `alfric2`, `alfric3`.

## Rules worth knowing

- **Heights belong to the streets.** `city.lay` gives each street, square and plot its height first and stretches the ground between them; what comes after leaves that ground alone (`kept`). To move the ground there, change the street's points or the square, not the land.
- **Under a house only the strip from door to door has its height given**; along its sides the ground runs as it does round it (never over the floor), or it stood up in teeth against the walls wherever a street falls beside them. Where it falls away under the foot of stone, `water.py` `_underpin` lays dry stone down to it.
- **`isle.slope()` has round ends as wide as it is**: made broad for a quay it raises a hill in the sea.
- **Doors:** nothing is set down in a doorway (`town.in_door`), and a door that comes to look at a neighbour's wall is shut for good (`town.shut`), about one in twenty.
- **A house's plot is its row's `foot`.** Things of a row that stand in the way in the game (a sack in the back door) are left out by `skip` in `INSIDE`.
- **Light:** `warm` .55, `haze` .55 (clear air, so that the castle stands out from the sea), `wind` .8, no ice on its sea; mostly clear, winter with more rain than snow. Every ground-floor window that is open is lit by night, upstairs every other (mine).
- **Night** (Angus, GD: "Few enough that dark lanes remain between them"): two iron fire baskets by the south gate and two by the hall's steps (`tools/sculpt/city_fire.py`), a lamp by every other jetty, by the inn, the church and the market's corners; four of the watch go round with a torch, on the great street below and above and on the walls. The lanes are dark.
- **The market** (`STALLS`, `CLOTH` in `south_town.py`): each seller has a stall of his own trade (`keeps`) and stands behind it from morning to evening. A stall stands 3 m or more from the middle of a street.
- **The shops** (`south_wares.py`; Terry, QA: "alike inside and bare"): 41 houses open to the street. Each has a set of wares: cloth, pots, food, leather, or its own craft (combs, shoes), dealt so that the nearest shops like it are far off. **The craft's sign over the door says which; ordinary houses have none any more** (they had by chance, and told nothing).
- **The five he can trade with have a house of their own** (mine), sleep in the room behind the shop and stand at their stall by day:

  | Who | House | Wares | Sign |
  | --- | --- | --- | --- |
  | Skjalm | 25.8, 308.3, the market | shields, spears, swords | a helm on a shield |
  | Eadric | 13.4, 311.1, the market | bars, tools, an anvil | an anvil |
  | Bodil | 3.2, 274.7, the market | hams, cheese, bread | a pot over the fire |
  | Estrid | 9.4, 178.3, the cloth hall's square | bales, dyed yarn, cloth | a bolt of cloth |
  | Palne | 21.5, 366.2, the quay | rope, oars, sails, tar | a ship |

  Their signs (`city_shopsign_*`) are larger than the crafts' and hang from a beam that goes out from the corner of the house 40 degrees askew: seen along the street and from straight before the house as well. If the plots change, `open_shops` stops the build and says which house is gone.
- **Solid blocks under a stair** are laid as their two sides and lower end (`south_kit.blocks`): the game's walls have round ends, which stood out before the steps and held him up. The same for thick walls at a doorway (`jambs`),
  for the great stairs up the walls, for the towers' and gates' doorways (`drawn`) and for the steps in the walk (`stepped`). The walk's bends are whole floors, not strips (`floors`, `wedge`). `bot=walls water=south stairs=5` goes up them and all the way round, through the towers.
- **It has to stand within 9 s** (`qa_south` asks). A city has hundreds of houses, beds and rooms: whatever goes through all of them for each of them takes minutes (`Folk._houses` did, 2026-12-29).

## Looking and testing

- `GODOT="--fixed-fps 60" MOST=560 W=480 H=270 T=595 sh tools/play.sh qa_south all C:/folder water=south "ways=ashore|castle"` walks the ways whose names hold one of these words (`street`, `road`, `castle`, `ashore`, `shop`: from the street past the wares to the room behind; `ways.json`), `back=1` the other way. All of them at once take longer than ten minutes: a few at a time.
- `sh tools/play.sh play2 over C:/folder` sails over from home, lands, walks in and speaks with Ubbe and Onund; `market`, `inn`, `errands` the rest of the town's business. Each part is played by itself: he is laid by the jetty in the faering of the chapter's start, and what has to be done before a quest is asked (`needs` in `quests.json`, three at a time) is given him first.
- `MOST=400 T=500 sh tools/play.sh waters all C:/folder to=south` over by ship, a chest and a bed there, saved and opened, fallen, home and over again.
- `water=south bot=world` doors, beds, a whole day of everybody. `water=south bot=footing n=25` what hangs in the air.
- `W=3440 H=1440 ... water=south bot=frames hour=10 "spots=market:4,306,0,280|..."` the frame rate at places of one's own, `slow=1` tells of each slow frame.
- **By night a picture needs the lamps to have come over** (`looks=` waits 1.6 s for it since 2026-12-29): before that the streets looked blacker in pictures than in the game.

**Frame rate, 2026-12-29, 3440 by 1440, by day with everybody out, four to six other games running beside it** (home's steading, 95 on a free card, gave 83 in the same minutes): wood 123, castle yard 110, quay 106, wall-walk 91, church 86, gate 68, market 66, great street 65. The card takes 7 to 10 ms, our own code 4 to 7 (people 3 to 4 of it).
**Measured again with the card free:** Steinborg's quay 144, the market 97 to 105, the great street 101, the gate 103. Single frames of 30 ms came in the crowd, neither from our code nor from the drawing calls.

Pictures: `docs/pictures/2026-12-29/south-*.jpg`.

## Not done, or doubtful

- No children (whoever draws a blade in the town could strike them: Robin's to decide).
- The nine on the walls and with the torches have names of their own (`waters.json`, `pool.south.watch`, all given out); a tenth needs one from Lorne, LD first. For more townspeople the list has six left.
- `bot=world` is without faults (2026-12-29); now and then it tells of one in the crowd who steps on a stool, never twice the same.
- The shops are open to look into at all hours, but trade goes on at the stalls, by day.
- A handful of the 87 are still on their way home at half past eleven, those who live farthest from where they work.
