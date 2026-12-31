# Shapes that look as if they lacked their pattern (2026-12-31, Neil)

Robin, of a picture from Brynjasmark: "It kind of looks like things are missing texture? Like the tree problem we had before." The henhouse in it was mended with home's new laying; this is the search for everything else of that sort.

**How it was looked for.** All 1,380 shapes of the game were measured by script (`bot=flat_dump`, `tools/art/flat.py`: how much of what one sees is broad, of one colour, without a line; colours left white or grey; what a farther level loses of the near one, and at how many metres that level begins) and drawn alone in plain daylight, each at the size it has on a screen of 3440 by 1440 (`bot=flat_look`): at 3 and 10 m, and near and farther shape side by side at the distance where one takes the other's place. Then by eye in the script's order, weighed by how many stand in the three waters. A shape alone shows what the world hides: the bare feet of walls lie in the ground.

**What it was.** Hardly ever a missing picture: our shapes carry colour in their corners, no pictures. Two causes: the south's farther shapes, which begin at 22 to 46 m, had whole fields of one colour where the near ones have planks, logs and stones; and round smooth things (stumps, casks, sacks, vats) were one colour all round, near by too.

## Mended

| What | Where, how many | Why | How bad |
| --- | --- | --- | --- |
| House walls of planks and logs seen from 22 to 46 m on: a red house was a red sheet with a line every 0.8 m, a log house a striped one, gables were cut off flat, doors and windows showed the sky | The city, the castle, Vesterborg: 490 houses, 24 towers, gates and hoardings | farther shape too coarse | worst: the whole town from any height |
| Thatch from there on: smooth bands | 129 roofs | farther shape too coarse | bad |
| The terrace walls and their piers and stair, the streets' stairs, the quay's stair: brown fields, brown steps | 39 | stones left out far from sight in the ground, but these stand free; steps dark all along since the soft dark is laid in corners and they had corners only at their dark ends | bad, right by the street |
| The rock under the castle | 251 pieces | had the material of made things; now stone, with its cracks and moss | bad from near by |
| Tree stumps: smooth pipes | 11,171, in every wood | no lines in the bark | clearly seen at 3 m |
| Chopping blocks, the butcher's block | 212 | the same | seen in every village |
| Heaps of sacks | 164 | one smooth colour | seen |
| Stalls and awnings | 66 | a dyed cloth without a fold | seen in the market |
| The woodshed's roof (one sees its underside) | 36 | boards without grain or joint | seen |
| Vats and tubs, casks, bales, covered goods, jars, kiln and ovens | 30, 19, 17, 5, 12, 4 | one smooth colour, casks without staves | seen by the workshops and on the quay |

| The half towers of a town's wall, open behind: inside one brown sheet from floor to top, no floors, no rails | Vesterborg and Steinborg, 12 towers | farther shape: left out, for only its front had been looked at | bad: the first thing one sees inside Vesterborg's gate |
| The hall's back door: the sky in it; the sheds along the castle's wall and a gatehouse's leaves: black from behind | Steinborg, 1 and 6 | farther shape seen from behind (the sheds since this very work) | seen from the yard |
| Where Skuggaby's lanes meet (tee, corner, crossing): thin blades of snow in the air, dark slits, and a slit as high as the ridge in the closed side of tee and corner | Skuggaby, 11 | the snow was cut off open at its end (now it rounds off and lies down, and the turf has a cut side); the slit was a slip in the roof's own sum on its middle line | plainly seen from the lane below |

The barracks' and the stable's roof in the castle's yard had been lost to their maker when roofs became shapes of their own; the maker makes them whole again (`whole=True`), grey as they were.

## Mended the second time, near by (Robin's pictures of the same day)

Robin, of five pictures from Brynjasmark and its like: "It kinda looks like the color is "smeared" onto the roof", "Same with the coloroed cloth hanging. The color itself is nice, but it just looks "unreal". Theres like no texture to it.", and that things get lower in detail far off, "which is fine on a distance", "But it seem to happen or be like that up close on some things."

The first round had looked mostly at the farther shapes; these were bare close by. **The cause** is one: colour lies in the corners of a shape and runs evenly from one to the next, so that a border or a joint without two rows of corners close together is a smear a hand broad. Everything that stands in Brynjasmark, Saltvik and Tangholm (174 kinds) was drawn at 3, 6 and 12 m and put in order by eye.

| What | Where, how many in the three villages | What was done |
| --- | --- | --- |
| Thatch of the workshops, sheds and houses of the south's kind, their ridges | 19 roofs (the shed in the first picture), near and from afar | laid in wisps of 3 to 5 cm, each with a shade and a cut end of its own (`city_parts.py`, `wisps`); from afar in quiet ones of 13 cm, so that the roof does not change its look at 22 m. Strokes strewn over the old smooth slope, tried first, were crumbs on dough |
| Dyed cloths and washing on the lines | 4 kinds | a weave, uneven dye, clean borders, a seam |
| Clay between the timbers | every daub wall, his own too | strokes of the trowel, chaff, thin cracks |
| Clay walls of the city's houses, inside as well | 17 kinds of house | the same strokes (`city_house.py`, `trowelled`) |
| Washing over the city's streets | 2 kinds | woven, clean borders |
| Barrels, brine tubs | 61 | a dark joint between every two staves, grain |
| Stepping stones, doorsteps, the step at a house's door | 41 and every house | made anew: a broken outline, a worn rim, cracks, moss in flecks at the edge (`lined.py`, `slab`) |
| Crates | 45 | grain |
| Sitting logs, troughs | 28 | cracks along the log |
| Old Aslak's house: boards, beams, braces, daub, ridge | 96 | grain, strokes, straw; its clay walls lost their slanting timbers, as his own walls did before |
| Jetties' posts, beams and planks | 28 | grain |
| Benches, stools, tables, chests, workbenches, carts | 66 and more | grain; the stool's seat had a smeared zigzag |
| The pegged rail with the cloak, curtains, the screen's cloth | 5 | borders with an edge, not running into each other |
| Potter's wheel, grindstone, the bench round a tree, balks | 11 | grain |

**Baked into the villages' houses only when they are baked again** (`sh tools/world/homes.sh`): the clay, the ridge and the step at the door.

**What it costs** (`bot=shape_ab`, the old and the new shapes in turn in one run, 3440 by 1440, the card otherwise free): 0.5 to 2.5% more triangles in the picture. The card before and after, in ms: the city's gate 9.61 and 9.74, before the great house 8.16 and 8.23, the Upper town 7.74 and 7.85, the hill 8.10 and 8.14; Brynjasmark 8.76 and 8.84, Saltvik 9.96 and 10.00, Tangholm 7.96 and 7.98. That is about 1% at the most.

## Left, by weight

| What | Where, how many | Why |
| --- | --- | --- |
| Flagstones pulled out long on the slope before the keep's stair | the castle's yard | the ground's picture is laid from straight above; a slope stretches it |
| The passage through the walls' small gates and the water gate: its arch is angular and plain from afar | 6 | farther shape |
| The rock behind the rock house in Skuggaby loses its patches of snow from afar | 1 | farther shape |
| Gutters of plain stone | the city, 75 | no line in the stone, small and low |
| Hay in heaps and on racks: broad soft bands between the straws | 25 | seen at 3 m only |
| Grave mounds: smooth sod between the tufts | 22 | seen at 3 m only |
| Bollards, stone benches | 24 | plain stone; the trough by the gate stands near the road |
| The fur trader's and the villages' market stall: its cloth | 9 | a cloth without a fold, softly shaded |
| The smithy's floor and the bath's tub in Skuggaby, a wooden frame there | 3 | one colour, indoors |
| The charcoal clamp, the smoke hoods, Arnor's boards | the player's own things | not touched: they belong to those who work on the building |
| The hall's great door from afar loses its knot | 2 | farther shape |

**No faults, though the script put them high:** dark undersides of roofs, ships' hulls.

**What it costs** (3440 by 1440, the great city, old and new shapes in turn twice; the card's time that one frame in ten stays under, in ms): gate 5.5 and 5.5, the great square 8.4 and 8.4, the hill 7.8 and 7.9. The farther thatch had to be made lighter for that: with as many blades as at first it was half a millisecond worse, since the farther shapes also throw the shadows.

**From behind:** the 377 larger shapes of the towns and of Skuggaby were drawn from four sides, near and far, and put in order by what the farther one loses (`tools/art/lose.py`).

**Not looked at:** the things of the cave stood in the sheets, not in their own light and place; winter for sixteen of the mended shapes only; spring and autumn not at all (they change plants and snow, not made things).

Pictures: `pictures/flat-far.jpg` (farther shape before, after, and the near one) and `pictures/flat-near.jpg` (before, after, at 3 m) and `pictures/flat-skuggaby.jpg` (before, after).
