# Ten builds on the building ground (Neil, 2026-12-31)

Robin: "Try building diffrerent builds and find bugs to fix." Ten builds, of all the kinds of pieces there are. **The first six stand** (hut, longhouse, loft, farm round a corner, hall with cross gables, watch tower); smithy, house on a slope, keep and cottage are to come. Nothing in the game was changed for this.

| What | Command (`only=hut,long,loft,farm,cross,tower`) |
| --- | --- |
| Pictures: two sides, above, inside at 11, and one at 19.6 | `GODOT="--fixed-fps 60" W=3440 H=1440 T=110 sh tools/run.sh ground=build bot=tries_look only=hut,long,loft out=C:/folder most=100` |
| Save, what falls, a walk through, daylight through cracks | `GODOT="--fixed-fps 60" W=960 H=400 T=115 sh tools/run.sh ground=build bot=tries_test only=hut out=C:/folder most=100` |
| One fault by itself | the same with `part=step`, `part=foot` (`T=175 most=160`), `part=gap`, `part=post` |
| Every piece laid by looking and pressing | `GODOT="--fixed-fps 60" T=290 sh tools/run.sh ground=build bot=tries_hand only=hut most=270 why=1` |
| What it costs | `W=3440 H=1440 T=115 sh tools/run.sh ground=build bot=tries_test part=cost most=100` |

The plans are in `game/tests/tries_plans.gd`. For the pictures and the tests a piece is laid at its place by the game's own rules (cut, look, hold), not by the mouse; `tries_hand` does it by the mouse.

## Faults, the worst first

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

## How many pieces came where he looked

One who stands 3 to 7 m off and looks at the lower third of the place:

| Build | First look | Another | Never in four | Mostly |
| --- | --- | --- | --- | --- |
| hut | 54 | 3 | 4 | low roof 1, short post 1, stair 1, lamp 1 |
| farm | 65 | 3 | 8 | tall posts under the lean-to 3, low roof 2, beams 2, lamp 1 |
| loft | 68 | 17 | 3 | walls on the footing 4, short posts 5 at another look; low roof 2, stair 1 never |
| tower | 75 | 12 | 11 | posts on posts 8, stairs within 4 by 4 m 2, stone wall 1 |

The longhouse and the cross hall were not laid that way.

## What they cost

3440 by 1440, the card free, from the first picture's eye; what the build adds to the empty ground:

| | hut | longhouse | loft | farm | cross hall | tower |
| --- | --- | --- | --- | --- | --- | --- |
| Pieces | 89 | 260 | 120 | 122 | 308 | 130 |
| Card, ms | 0.7 | 1.6 | 0.3 | 0.9 | 1.4 | 0.5 |
| Processor, ms | 0.1 | 0.2 | 0.1 | 0.2 | 0.3 | 0.1 |
| Read from a save, ms | 74 | 282 | 83 | 54 | 489 | 65 |
