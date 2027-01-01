# Ten builds on the building ground (Neil, 2026-12-31)

Robin: "Try building diffrerent builds and find bugs to fix." Ten builds, of all the kinds of pieces there are. **All ten stand**: hut, longhouse, loft, farm round a corner, hall with cross gables, watch tower; then, after the judges' word on those six (`builds-judged.md`), smithy, house on a slope, keep and cottage. Nothing in the game was changed for this. Built again the same day with all that has been added since: "The second round", below.

| What | Command (`only=hut,long,loft,farm,cross,tower,smithy,slope,keep,cottage`; since 2026-12-31 `castle` too, below) |
| --- | --- |
| Pictures: two sides, above, inside at 11, and one at 19.6 (`see=f`: at 21) | `GODOT="--fixed-fps 60" W=3440 H=1440 T=110 sh tools/run.sh ground=build bot=tries_look only=hut,long,loft out=C:/folder most=100` |
| Save, what falls, a walk through, daylight through cracks | `GODOT="--fixed-fps 60" W=960 H=400 T=115 sh tools/run.sh ground=build bot=tries_test only=hut out=C:/folder most=100` |
| One fault by itself | the same with `part=step`, `part=foot` (`T=175 most=160`; `sunk=1`: a stair that goes into the ground), `part=gap`, `part=post`, `part=low` (what goes up through a low roof), `part=stone` (how high stone holds) |
| Every piece laid by looking and pressing | `GODOT="--fixed-fps 60" T=290 sh tools/run.sh ground=build bot=tries_hand only=hut most=270 why=1` (`L=900` for the whole log; the keep takes 13 minutes; `from=0 to=60` some of its rows alone, what goes before them laid by itself; `wheel=1` he turns the wheel as well and its notches are counted; `why=2` what else was offered) |
| What it costs | `W=3440 H=1440 T=115 sh tools/run.sh ground=build bot=tries_test part=cost most=100` |

The plans are in `game/tests/tries_plans.gd`. For the pictures and the tests a piece is laid at its place by the game's own rules (cut, look, hold), not by the mouse; `tries_hand` does it by the mouse.

## Faults of the first six, the worst first

"Measured": counted by a script. "Read": the cause is what the code says, not tried by changing it.

1. **A stone footing 0.34 to 0.50 m over the ground stops him dead**; he has to leap into his own house. A floor of boards at the same height he walks up on. Measured (`part=step`). `hero.gd:528` lets him over a wall only when its top is less than 0.3 over his feet, and a step is 0.5 (`Tops.STEP`). Mend: a footing's own walls by `Tops.STEP`.
2. **A stair whose foot hangs 0.25 to 0.30 m over the ground stops him now and then**: at 0.30, 10 runs of 40 and 21 sprints of 40; at 0.25, 4 sprints of 40; at 0.20 none. Measured (`part=foot`). Any stair up to a floor of a house on a footing is like that. `hero.gd:590` (`_barred`) asks 0.2 m ahead of him, where the stair is already more than a step up, before he stands on its foot. Mend: do not count a stair he is coming up; best of all, let a stair's foot go down to the ground as a post's does.
3. **On a stone footing a wall is offered a metre too low**, down inside the footing, and it is called good. At the first look 4 of the 10 pieces round the loft's ground floor, 5 of the tower's 8. Measured (`tries_hand`). The footing's lower corners are snapping points as well (`points.gd:33`), and `snap.gd:598` weighs nothing against a wall whose foot is under a floor. Mend: as posts have it at `snap.gd:643`.
4. **A post on a post is offered sunk to half in the lower one.** In the tower the right place never came at a first look above the ground, and never at all in the third and fourth storeys (8 posts). Measured. A post's middle is a snapping point and counts as much as its foot (`points.gd:39`; two points that meet weigh more than one, `snap.gd:593`). Mend: weigh against a post that overlaps another.
5. **A short post under a low roof ends 0.35 m under it in 25 of 60 floor heights**, a gap one sees through. Measured (`part=gap`). `timbers.gd:172`: `absf(h - top) > 0.4`, and the distance is just 0.4, so rounding decides. Mend: 0.45.
6. **The purlins' ends stick into the room through every gable**, as red round stubs, two or more on each side. Seen in all houses with a gable. `tools/sculpt/eaves.py`, `boards()`: the purlin goes from -0.66, the wind-board hangs 0.50 out, so 0.16 is inside and the wall is about 0.09. Mend: from -0.56.
7. **A gable over a lower roof gets no overhang, no carved boards and no horns** (the loft's south side; its north has them all). Read: `eaves.gd`, `ends()` asks at three heights whether a roof goes on there; the lower roof's top lies within 0.55 m at the lowest one, and one is enough. Mend: only when it does so at the upper two as well.
8. **Grass comes up through the floor of a wall that is pushed out** (farm, inside). `build.gd:976` leaves 0.1 m round the bay; the blades lean in farther. Mend: 0.35 there. Read.
9. **A crack of daylight, some centimetres,** at the outer upper corner of a wall pushed out at a house's corner (loft, inside, to the right of the bed). `dress.gd:213`, `_close`: the cheek, the lid and the head beam do not quite meet. Read.
10. **Hairlines** in the gable of the cross hall, where walls cut to a slope stand on each other: 80 places where a single look or two of 2600 goes out. In a picture from the door two of them were thin white dashes over the logs at the far end.

What was right: nothing fell of itself in any of the six; all were read from a save as they stood (two pieces have "no cut" written another way, nothing one sees); no lamp in a wall that I saw; he came through all rooms, up three stairs in the tower to its platform.

## New faults, from the last four

11. **A window or a door is never cut under a roof.** Under the edge or at the end of a lean-to it stands 1.0 m up through it, whichever was laid first, and is offered there as good. Measured (`part=low`). `fit.gd:59`: they "are made to one width" and go home before `_under` is asked. Mend: cut the wall over the opening; where the opening itself does not fit, say no.
12. **What stood there first is not cut when a roof is laid over it.** Posts, then the roof, is the order one builds in: every kind of wall and the tall post then stand 1.0 m through it. Laid under a roof that is there, walls end right (0.03). Measured (`part=low`). Mend: when a roof or a floor is laid, cut the walls and posts under it anew, as `Build._lean` (`build.gd:1166`) does with slopes.
13. **A tall post under the end of a slope stays whole**, 1.02 m through it; one under its middle is cut. Measured (`part=low`). `fit.gd:180`: less than 0.86 of it is under the roof, "if post: return true"; at an edge only half of a post is. Mend: 0.4 for a post.
14. **A stair in a tower hardly ever comes where one looks**: 0 of 5 in the keep, 1 of 3 in the watch tower. Measured (`tries_hand why=1`): the right place, in the middle of the opening left in the floor above, loses by 0.09 to 0.29. Nothing in `snap.gd:613` asks for an opening, while a stair 0.3 to 0.75 m from a wall gets 0.2 (`:622`) and each corner that meets 0.09; which of them won each time is my reading. Mend: a plus for a stair whose head comes up through an opening.
15. (Mended 2026-12-31, `masonry.gd`.) **Black slits down the stone's corners**, at all four corners looked at (keep, both towers), a hand's breadth here and there: the two walls' stones do not bind. Seen. One wall gives way to the other at `joinery.gd` (`meets`, `TURN`); which shape is short was not looked into.
16. **Stone shows through the floor laid at its height**, as grey-green patches along the walls (keep, the top chamber; round the stairwell). Seen. The top stones stand higher than the boards. Mend: no top course where a floor lies on it.
17. **Dark brown patches in turf**, flat and with a hard edge, up to 0.9 m long (cottage, over the west gable; small ones on every turf roof; two judges saw them). Counted in the shape: nothing dark lies on its face, so it is something drawn over it, perhaps the ink line's own skin. Cause not found.
18. **Orange patches on a turf ridge.** `fit.gd:440` takes straw to be what is less than 1.27 times as red as green; since the shades came (2026-12-30) straw is 1.26 and its cut edge 1.45, so part of it is left as straw. Read. Mend: make the sod ridge out of `Data.mesh`, before the shades.
19. (Mended 2026-12-31.) **Stone in long faces shows how it is made**: a pale ragged ledge every 0.93 m, the same three courses in each storey, and an upright seam where two pieces meet. Seen.
20. Small: a railing near the eaves goes up through the slope, uncut; the high edge of a free lean-to is a flat yellow cut.

What was right: nothing fell; all four were read from a save as they stood; stairs that go down into the ground stop nobody (0 of 40 at 0.2 to 1.6 m). He came through all of it but one leg on the slope's gallery (an open door shuts it, below). A timber storey pushed out over stone, the hoarding with its row of shields, stone and laths under the house on the slope, the raised roof over the forge and trodden earth at the doors all look good with the pieces there are.

## The second round: the ten again, dressed (2026-12-31)

Built again after everything above was mended, as a player who has found decorations (G), the wheel and Shift and the wheel. **Each house has one idea one is to remember**; the loft and the tower, the judges' two weakest, are new from the ground. The ideas are mine.

| House | Its idea |
| --- | --- |
| Hut | Fish: racks of it on the beach, nets and fish on the walls, casks on the porch, lanterns at both ends of the way |
| Longhouse | Its long sides bow out like a ship's (walls pushed 2, 2, 1, 0 notches); a shield in every bay, a leaning post at every joint |
| Loft (new) | What the farm lives on hangs and lies dry under a storey that stands a metre out on every side; a gallery under the great gable, one roof of turf |
| Farm | The yard is a room: a gateway of two horse-head posts, a rail fence, kitchen garden, washing on the line |
| Hall with cross gables | One walks up to it between ship and raven on poles and white stones |
| Tower (new) | A light by the sea: round, limed, three storeys, on it a room of boards with a window to every side and a fire in it |
| Smithy | The smith's things hang where he reaches them; charcoal, casks and wood each in their place |
| House on a slope | A garden in terraces, flowers down the gallery, lanterns under the deck |
| Keep | White over grey: the keep limed, the walls round it bare; banners high up |
| Cottage | Flowers |

### Faults met on the way

21. (Mended, `joinery.gd`.) **The top log of a wall of great logs came up 3 cm through the floor laid on it.** Great logs, a floor over them, look at the floor from above.
22. (Mended, `faces.gd`, `_top`.) **On a wall cut by a slope nothing could be hung higher than its low corner, if it was laid by one who stood inside.** Two walls of boards in a gable, laid from the room; hold a banner at them: "no room". Laid from outdoors it went. The upper edge was read off one corner, which was the low one when the wall was turned.
23. (Mended, `build.gd`, `load_saved`.) **A stair in a round tower held less after a save was read** (50 of 100 instead of 70, and what hangs on it less as well): a window found its breadth only after what touches it had been noted. Nothing fell of it in the ten.
24. (Mended, `snap.gd`.) **In a round tower a stair was offered with its head in the slanting wall**; he stuck 0.6 m under the next floor. Lay a stair in the storey over the ground of a tower of eight sides, go up. Now the place in the middle of the opening comes from nearly everywhere in the room, once he has turned it the way he wants it; which way it is to rise the game still guesses wrong as often as right.
25. (Mended, Dale.) **A pointed roof has no smoke hole.** A fire in the tower's top room burns under straw and no smoke comes out. Four slopes to a point, a hearth under them.
26. (Mended, Dale.) **A bay pushed out at the corner of a log house** shows two rows of log ends beside a pale post. Push the last wall of great logs before a corner by one. I left it out.
27. **Windows glow weakly at 19.6**, clearly from 21. The judges look at 19.6.
28. (Mended, `why.gd`: ten plain reasons, and what is in the way gets a warm rim of light.) **"No room for it there"** was all he was told, whether a hanging went past the wall's end, a post in the room stood before it or a beam's end was in the way.
29. (Mended, Dale.) **Where two turf roofs meet round a corner a green knob stands on the ridge**, and the sod ridge stops a metre short of it on either side. `only=farm`, seen from the yard. The judges' "kink where its ridge turns a corner" is the same place. Cause not looked for.
30. (Mended, Dale.) **A beam in the smithy ends otherwise after F and Z**: one end that was drawn as going on into the next beam is drawn as cut (`Timbers._beam`). `sh tools/run.sh ground=build bot=moved_test part=tries only=smithy`. It was so before number 28 was mended. Cause not looked for.

### What was asked, and how it went

`tries_test`: all ten and the castle are laid whole, a save gives back every piece as it stood, nothing falls, he comes to every place. Daylight comes in at one place in the cross hall and one in the smithy, a single look each. The hundreds the count gives for the keep are its yard, which has no roof; from its rooms none.

`tries_hand`, every piece but what hangs on walls (that is laid by its place, or by looking where it hangs under something):

| | First look | Another | With the wheel | Never in five |
| --- | --- | --- | --- | --- |
| hut | 59 | 3 | 0 | 1 |
| longhouse | 185 | 13 | 0 | 0 |
| loft | 60 | 3 | 1 | 4 |
| farm | 67 | 2 | 1 | 0 |
| cross hall | 233 | 13 | 0 | 0 |
| tower | 91 | 4 | 1 | 3 |
| smithy | 69 | 10 | 1 | 5 |
| slope | 80 | 12 | 0 | 3 |
| keep | 252 | 16 | 6 | 17 |
| cottage | 48 | 4 | 1 | 2 |
| castle | 426 | 47 | 6 | 16 |

Over all eleven 89 of a hundred came at the first look and 3 never. The eight houses counted in the first round: 88 and 4 now, 75 and 15 then; part of that is the measure, which since the first round takes for right what one who plays calls right. What still never comes is mostly posts and stairs: a stair in a room 10 to 40 cm beside where the plan has it, or rising the other way; the first posts of a lean-to that touches nothing yet; the keep's inner posts, which are offered 16 cm lower, on the head of the post below, and look the same.

## What a player wants and cannot do, or does in too many steps

Ordered by how much it would give. No new pieces unless it says so.

1. **A stair to the ground.** It has one length, 2.8 m. From a floor on a footing or on posts its foot hangs in the air, and from a porch 1 m up there is none at all. Its foot should go down as far as the ground is, and end higher where there is less room: the same piece.
2. **A tall post under a low roof** is offered 2 m off, at the house's wall; only the short one goes there, and it then reaches the ground by itself. A post should be cut to the roof whichever of the two he holds.
3. **An outer or inner corner for the short roof**: it goes along a wall, but not round a corner, so a tower cannot have a skirt of roof between two storeys.
4. **The gable of a hall eight metres wide** is six pieces over the walls, and four of them are walls that the slope cuts. The gable piece should fill what the slopes leave, as wide as it is.
5. **The order decides what one may do**: a wall under a floor or a slope that was laid first is cut and can never be pushed out ("It goes up under a slope"). The same wall laid first can.
6. **A gate in a fence** is two posts, three beams and two roofs, seven pieces, and has no leaf.
7. **Antlers do not go on a gable of 4 m**, where one wants them most: the game finds no room there (`faces.gd`, `_fits`; probably the gable's own beams, not looked into).
8. **An open door shuts a gallery or a porch 2 m wide.** It could swing in there, as it does under a small roof.
9. **Low roofs of turf** are missing; a byre and a lean-to at a turf house have to be thatched.

From the last four:

10. (Mended 2026-12-31, `opening.gd`.) **A window and a door bring a wall of boards with them, whatever wall they stand in.** A front of clay, logs or stone with a door and two windows is mostly boards: this is why all is one brown. They should take on the kind of the wall beside them. No new piece, and I think the greatest gain for looks of all in this list.
11. **Wood cannot be stacked, and a bed has nothing growing in it.** A loose beam lies on the ground and none goes on top of it. One piece, a woodpile, and a bed with something green in it would give each yard its owner.
12. **A foot of stone or laths hangs only from the outermost edge of the floors.** Under a house wall with a deck before it one must take stone walls and Ctrl and the wheel.
13. **The moss brush leaves the grass standing**, so a bed or a mossy yard can only be earth.

## What a builder in stone misses (the keep)

This list is to decide what is added; first what gives most. What I did instead stands behind it. **1 to 4 stand since 2026-12-31** (Murdoch; `docs/state/building.md`, "Walls of stone", "The gate"), and of 7 so much that eight walls turned by 45 degrees close to a tower of eight sides; keep, smithy and cross hall use them. **5, 7 and 8 stand since the castle** (below): a tower of eight sides, its floors and a roof to a point, out of the pieces there are; the banners are Walter's. Of 6 the walk on the wall is boards; the rest is open, and so is a roof of shingle.

1. **A breastwork with gaps, for the top of a wall.** Low stone walls and railings by turns, low walls doubled for the teeth.
2. **A gate**: an opening 4 m wide with a stone arch or a heavy beam over it, and leaves. Two house doors side by side, with boards round them: it is the weakest thing in the pictures.
3. **An opening in stone**: a slit and a small window. The board window looks like a hatch in the wall (10 above would mend half of it).
4. **Stone that bears more.** Alone it holds three storeys (100, 55, 10 of 100) and nothing on the third. With posts hidden in the wall or in the middle of the room it holds eight. Nobody finds that out; it should lose 25 a storey, not 45. Measured (`part=stone`).
5. **A tower's roof**: four slopes to a point, or a kind that belongs on stone (shingle). Straw and turf look like a farmhouse set on a castle.
6. **Half a storey of stone**, so that towers differ by less than 2.8 m; and **a stone stair** with **a stone floor** for the walk on the wall.
7. **A slanting wall** (45 degrees) or a round tower. Every keep is a box now, and Robin wants no square walls.
8. **A banner**: the one thing of cloth and colour for a high wall.

If only three: the breastwork, the gate, and the window that takes on its wall.

## How many pieces came where he looked

One who stands 3 to 7 m off and looks at the lower third of the place:

| Build | First look | Another | Never in four | Mostly |
| --- | --- | --- | --- | --- |
| hut | 54 | 3 | 4 | low roof 1, short post 1, stair 1, lamp 1 |
| farm | 65 | 3 | 8 | tall posts under the lean-to 3, low roof 2, beams 2, lamp 1 |
| loft | 68 | 17 | 3 | walls on the footing 4, short posts 5 at another look; low roof 2, stair 1 never |
| tower | 75 | 12 | 11 | posts on posts 8, stairs within 4 by 4 m 2, stone wall 1 |

| smithy | 63 | 12 | 20 | loose beams 10, tall posts under the lean-to 3, short posts 3 |
| slope | 74 | 13 | 14 | beams 8, short posts 3, lamp 1 |
| keep | 258 | 31 | 58 | posts on posts and in the wall 34, beams 10, stairs 5, stone 5 |
| cottage | 38 | 8 | 21 | loose beams 10, short posts 5, low roof turned another way 3 |

The longhouse and the cross hall were not laid that way. Short posts under a low roof are counted as "never" where they were offered 0.3 to 0.4 higher than planned; they are drawn down to the ground by themselves and look right.

## A castle, as a player would build it (Murdoch, 2026-12-31)

Robin: "Try to think what would improve castle builds". Built rather than thought: a curtain wall some 24 by 20 m with walks and a breastwork, a gatehouse, two towers of eight sides and one square, a keep of four storeys with a hall and a cellar, galleries, a yard on a slope with well, smithy, stable, banners and climbers; 663 pieces (`only=castle`). It stands, nothing falls, he comes through all of it (70 of 70 places), a save gives it back the same.

By hand 495 pieces of it came **444 at the first look, 33 at another, 18 never in four**. An eight-sided tower takes one turn of the wheel for its three storeys of walls; before the mending it was 76 notches. Of what never came most is what begins in the open or beside something nearer: the first wall of a tower that touches nothing (X lays it freely), two stairs side by side, posts and beams of the galleries 5, floors of half a tile 2.

What was tiresome or ugly, and is mended (`docs/state/building.md`, "Walls of stone", "The gate"): every wall of a round tower had to be turned; its floors stuck out of it or left gaps; no roof closed over it; a floor went out through the far side of a wall; a stair to the walk ended two steps under the top; a door in stone held who came aslant; E at a shut gate with a beast on his shoulders set the beast down; tops of stone hung in the air when a wall dissolved; lamps lit the storey over them and put out windows behind them.

Where the count of cracks looks out it is up through the open holes of the stairs in the two towers without a roof (looked at). Not mended: beasts and fellows do not climb stairs he has built.

## What they cost

3440 by 1440, from the first picture's eye; what the build adds to the empty ground. The first six with the card free. The last four with the computer shared: the longhouse beside them gave 1.6 on the card as before, but 0.4 on the processor instead of 0.2, so their processor numbers are too high.

| | hut | longhouse | loft | farm | cross hall | tower | smithy | slope | keep | cottage |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Pieces | 89 | 260 | 120 | 122 | 308 | 130 | 134 | 157 | 434 | 108 |
| Card, ms | 0.7 | 1.6 | 0.3 | 0.9 | 1.4 | 0.5 | 0.4 | 1.2 | 2.6 | 1.0 |
| Processor, ms | 0.1 | 0.2 | 0.1 | 0.2 | 0.3 | 0.1 | 0.2 | 0.3 | 0.5 | 0.1 |
| Read from a save, ms | 74 | 282 | 83 | 54 | 489 | 65 | 114 | 153 to 187 | 339 | 38 |

The second round, all in one run; whether the card was free was not looked at.

| | hut | longhouse | loft | farm | cross hall | tower | smithy | slope | keep | cottage |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Pieces | 103 | 289 | 110 | 130 | 327 | 126 | 133 | 164 | 392 | 114 |
| Card, ms | 0.8 | 1.8 | 0.5 | 1.2 | 1.6 | 0.9 | 1.0 | 1.3 | 2.0 | 0.9 |
| Processor, ms | 0.1 | 0.3 | 0.2 | 0.3 | 0.3 | 0.2 | 0.3 | 0.2 | 0.5 | 0.2 |
