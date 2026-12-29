# Building and painting the ground: how it stands

Glenn, then Gordon, for Angus, GD, 2026-12-28 and 29. Code: `game/src/build.gd` (`Build`: the pieces, what they rest on, saving), `snap.gd` (`Snap`: where the next one goes), `ghosts.gd` (the piece in his hand),
`flame.gd`, `builder.gd` (`Builder`: the keys), `paint.gd` (`Paint`: the brush). The board of pieces and the belt are drawn by `src/ui/build.gd` and `pieces.gd`. `fit.gd` (`Fit`): how a piece is cut to the room there is.
`bed.gd` (`Bed`): what he builds on besides the ground, and what a piece may not stand in. `points.gd` (`Points`): the points a piece is held by. `grounds.gd` with `yard.gd`: the building ground.

**Robin:** easy, smooth and snappy as in Valheim, piece by piece; the pieces have depth and variation; the player builds the roof pieces; painting paths is kept.
Since 2026-12-28 **Windrose is the measure for how it feels** ("Windrose feel VERY GOOD to build in. Probably the best"), with Enshrouded for pieces that mould to the gap.

- **Keys:** B takes the mallet up and lays it down (Robin, 2026-12-29; for one day it was F). Left lays, held it goes on along the row (a fence, a wall, a floor). Right or Tab opens the board. Wheel turns, Ctrl (or Alt) and the wheel raises and lowers; V the same piece as the one he looks at (it was F).
  Q the next point of the piece, Shift and Q back; R lets go of turn, height and point. X or Shift held: freely, without snapping. Del or the middle button takes away and gives everything back. Z (Ctrl and Z too) undoes. 1 to 6 the belt.
  He reaches ten metres (`Snap.REACH`), a roof fifteen (mine; it was eight and thirteen).
- **F: taking down** (Robin, 2026-12-29: "in the 2D version, while building there is F for destruction"; `Builder.wreck`). What he looks at glows red, all that would fall with it orange (`Build.hung_on`, the same reckoning as the fall itself, without
  touching anything); over the belt stands what goes ("Plank wall, and 3 more with it") and what comes back. Left takes it, one press one piece (mine: held it would eat a house). Z brings it back. F, Esc or a piece chosen: he builds again; B: done. `bot=wreck` takes every piece of a house in turn.
- **Where a piece goes** is weighed from where he looks: corners first, then on in the row he is laying, then on walls and rafters, then the open ground. The piece stays put until another place is clearly better.
- **On a rock, not in it** (Robin, 2026-12-29: "You can build inside rocks and some other stuff, the building should be added on top of it, not inside it. Disclaimer, there should be some leeway to make it easier to build"):
  a rock, a stump, a wreck, a table that he looks at is what the piece lies on, by its real shape. Leeway (mine): 12 cm into it counts for nothing (`Bed.POKES`), and beyond that a part of the body may go in, a fifth of a floor, a third of a wall (`Bed.MAY`).
  A tree or a post in the midst of a piece stops it, one at its edge does not. A chest or a barrel may stand on a table; a thing stands beside a wall however it is turned, and not in another thing. Break the rock, and what it alone bore comes down.
  What stood so before, in an old save, stands.
- **Why it cannot stand is shown, not said** (mine): the piece is red; what is in its way reddens too; where nothing would hold it, thin lines hang from its corners down to where it would fall. The words come only when he presses.
- **Points as in Valheim** (Robin, the same day: "Building pieces should have snapping points like in valheim, shifting with Q"): corners, middles of edges, middle, foot and top. Of itself a piece finds its place as before; the first Q takes it by hand and moves nothing,
  the next go through its points, and the one he holds it by goes to the point of what stands that is nearest his look (1.25 m, `Points.NEAR`). Dots of vellum on the glass show both pieces' points, the one in use golden; the name of the point stands beside the
  piece's name. By hand nothing is cut to fit, and the wheel turns by 22 degrees. R, or another piece, and it finds its place by itself again (mine).
- **A press held** lays the next piece only when his look has gone out over the edge of the last (mine; from low down the floor beyond lay in line with the first, and one press laid two).
- **The grass lies down** under the piece in his hand (`uPlank`, `grass.gdshaderinc`): in high grass a floor was hardly seen.
- **A piece fits the room there is** (Robin, 2026-12-28: "the piece molds to fit the gap. So its easier to build and fit things"; `fit.gd`): boards end where the next wall stands, a wall goes up under the slope of a roof,
  a floor fills what is left between two others. The ghost shows the piece as it will be; the card leaves out what is cut away (`cut.gdshaderinc`), and what he bumps into and walks on is cut the same.
  Nothing narrower than 0.28 m (`LEAST`). Laid freely (X or Shift) a piece stays whole. The cut is saved with the piece.
- **A roof closes by itself** (Robin, the same day: "Building roof shouldnt need that top piece"): the last row of thatch from each side goes on over the top until it meets the other, whatever the width of the house; on a turf roof it is of sod.
  **The ridge is an option**, offered where the gap is small enough for it to lie over (1.25 m, `RIDGE_OVER`).
- **Its height is his to choose** (Robin, 2026-12-28: "raised and lowered with holding in ctrl and scrolling, so that you can decide the height, within reason"): Ctrl and the wheel, 10 cm a notch, 20 when they come fast (`Builder.NOTCH`), **for every kind since 2026-12-29** ("Maybe ctrl+scrolling can help").
  One rule: a floor's height itself is chosen (`Snap.level`, up to where its posts end, some 4.7 m) and holds for the next ones, so that a whole floor comes out level however the ground goes; any other piece goes so much higher or lower than it would lie
  (`Snap.lift`), and the next finds its own height again. R or another piece lets it go. It stands beside the piece's name.
- **Nobody builds in a village where people live** (Robin, the same day; `Ch1.theirs`): inside its box and 8 m round it, paths painted neither, unless his own claim stone covers the ground. The ruin on Ulfar's island is free to all.
- **The floor on posts** (`floorP`; Robin, the same day: "a floor with legs ... so you can build on uneven terrain", as in Windrose): level, its posts as long as the ground asks, 5 m at most (`DEEP`). One post where the
  corners of several floors meet, none where a wall or a beam bears the corner. 3 wood. The next one goes on level from the last.
- **What holds it up:** every piece knows how far it is from the ground through its neighbours. What loses its hold tips, drops, hops and breaks, and what it was made of flies back to him.
- **Z undoes both ways** (mine): the last forty things he did, laid or taken away. What came down with a piece comes back with it, and costs what he had back for it.
- **What falls or is taken away gives back what was in or on it:** a chest its things, a hearth its roast, a table or an altar the beast. One claim stone at a time. Nothing is laid through the ice, and only posts and
  planks under water. Building ends when he goes aboard, to bed, into the cave or takes up a beast.
- **Arnor's house** is a frame with empty places: the five gaps, then the roof from below. When it is whole, building ends by itself.
- **He walks on it:** floors, stairs and roofs carry him (`Build.deck`), ceilings stop his leap, what is between his knees and his head stops him as he walks (`Build.bars`: a stair from under it, a floor's edge on a slope, which he leaps up on; he slides along it, and is not held fast by what is built over him), doors swing, walls stop the eye and beasts (`sight`, `within`).
- **The shapes are read beside the game** once he may build, so the first piece of a kind does not stop a frame.
- **The brush** (Trodden path, Gravel path, Moss, Grass again) is a ring on the ground; the wheel makes it wider (0.6 to 3.2 m), held it paints a line however fast he looks round. Bare ground only, not under water. Free.
  Its edge is ragged, the grass goes and comes back, and it is in the save.

## The building ground

Robin, 2026-12-29: "Make me an 'empy flat island with free building on'-option in the main menu so i can just testbuild and give feedback on building". **"The building ground" on the start screen** (from the command line `ground=build`), beside the arena.
Mine: a flat green island some 210 m across with a beach round it, always clear, midday unless he chooses another hour on its board (Esc: morning, midday, evening, night). Every piece is his, costs nothing and is refused by nobody; no beast, no quest, his games are not
touched. In the north-west rocks from a step to a house's size, stumps and trees, north a hill, north-east a pond, east rough ground. **What he builds is kept between visits** in `user://building_ground.json` (places from the island's middle), with his belt, the hour
and where he stood. "Take it all away" asks once, and Z brings it back while he is there.

**A ground for something else** (`grounds.gd`): a script with `shape()`, `begin()`, `tick()`, `over()` and a line in `Grounds.KINDS`; the island is made in code in the emptiest water there is, and nothing of it is there unless it was asked for. `yard.gd` is the example.

**Tested:** `sh tools/test.sh build_test` (391 rules), `sh tools/run.sh bot=playb only=arnor|house|row|paint|feel`, `play="do fits"` (pictures of houses of many widths closed at the top) (played with the mouse and keys), `sh tools/play.sh play0 house C:/folder`, `qa_build`.
`bot=build_odd`: a floor on a boulder through a save and a load and gone with the boulder, the keys with the bag open and at a run, a door from both sides.
On the building ground (`ground=build`): `bot=yard_test` (from the start screen and back, kept, taken away), `bot=yard_play only=rocks|high|points|back|still|thing` (each rule above; whether the ghost flutters),
`bot=yard_house only=small,two,hall,ell,turf,uneven,rock,pier,pond` (houses laid piece by piece by looking: of 290 pieces 280 come right at the first look, the rest at a second), `bot=yard_hands` (in real time with the mouse's and the keys' own events), `bot=lay_cost`.
Beside 600 pieces at 3440 by 1440: 67 to 115 frames a second, the worst frame 48 ms, measured while others used the computer.
**Not good yet:** the numbers (reach, how eager it snaps, how wide, how far into a rock) are first settings Robin has not felt; the sounds have not been heard; a slip can be laid under a spruce's branches.
