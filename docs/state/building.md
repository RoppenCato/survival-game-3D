# Building and painting the ground: how it stands

Glenn, then Gordon, for Angus, GD, 2026-12-28 and 29. Code: `game/src/build.gd` (`Build`: the pieces, what they rest on, saving), `snap.gd` (`Snap`: where the next one goes), `ghosts.gd` (the piece in his hand),
`flame.gd`, `builder.gd` (`Builder`: the keys), `paint.gd` (`Paint`: the brush). The board of pieces and the belt are drawn by `src/ui/build.gd` and `pieces.gd`. `fit.gd` (`Fit`): how a piece is cut to the room there is.
`joinery.gd` (`Joinery`): walls, floors and fences laid out anew for each width; `looks.gd` (`Looks`): which of its kind a wall is and which face looks out; `their_ground.gd` (`TheirGround`): the ground a village uses.
`bed.gd` (`Bed`): what he builds on besides the ground, and what a piece may not stand in. `points.gd` (`Points`): the points a piece is held by. `grounds.gd` with `yard.gd`: the building ground.

**Robin:** easy, smooth and snappy as in Valheim, piece by piece; the pieces have depth and variation; the player builds the roof pieces; painting paths is kept.
Since 2026-12-28 **Windrose is the measure for how it feels** ("Windrose feel VERY GOOD to build in. Probably the best"), with Enshrouded for pieces that mould to the gap.

- **Keys:** B takes the mallet up and lays it down (Robin, 2026-12-29; for one day it was F). Left lays, held it goes on along the row (a fence, a wall, a floor). Right or Tab opens the board. The wheel turns a piece; where a wall is held by what stands it goes through the wall's looks instead, turned round and the next of its kind (below), and Alt and the wheel turn it. Ctrl and the wheel raise and lower;
  V the same piece as the one he looks at, with its look.
  Q the next point of the piece, Shift and Q back; R lets go of turn, height and point. X or Shift held: freely, without snapping. Del or the middle button takes away and gives everything back. Z (Ctrl and Z too) undoes. 1 to 6 the six pieces of his own.
  He reaches ten metres (`Snap.REACH`), a roof fifteen (mine; it was eight and thirteen).
- **Six pieces of his own** (Robin, 2026-12-29: "you should be able to mouseover a piece and press 1-6 to use that for that slot. That way you can save some different pieces to go between"): the bar under him while the mallet is out, with the pieces'
  pictures. The pointer on a piece on the board and 1 to 6 puts it there; one that is already among the six changes places with what lay there (mine). Without the board 1 to 6 takes the piece. They are each game's own and kept in its save (`Play.S.belt`; what lay in `user://belt.json` is
  taken over once); from the start floor on posts, wall, door, window, roof, gable, of these what he may build (mine). A piece in hand that is none of the six stands beside them at the left. His own bar is back when the mallet is put away.
- **Four pieces come with achievements** (`feats.md`; `Ch1.may_build`): the carved bed `bedC` (`Build.BEDS`; he sleeps better in it), the ship's post `prowP`, the high seat `highS`, the lantern on a post `lampP` (it lights the ground by itself of an evening, drawn with the material `lit`; no fire to cook at).
- **A left click on a piece on the board** takes it in hand and shuts the board (Robin, the same day: "If you just mouse1 on a piece you select that piece").
- **F: taking down** (Robin, 2026-12-29: "in the 2D version, while building there is F for destruction"; `Builder.wreck`). What he looks at glows red, all that would fall with it orange (`Build.hung_on`, the same reckoning as the fall itself, without
  touching anything); over the belt stands what goes ("Plank wall, and 3 more with it") and what comes back. Left takes it, one press one piece (mine: held it would eat a house). Z brings it back. F, Esc or a piece chosen: he builds again; B: done. `bot=wreck` takes every piece of a house in turn.
- **A cross where he aims** (Robin, the same day: "There needs to be some crosshair for the F destruction so you easy see what you target"): four short strokes of bone with ink round them while the mallet is out, larger and rust red while he takes down, closed round a dot when
  something lies under it (`ui/points.gd`). **What glows is what lies under the cross**: the ray goes against the pieces' real triangles (`Build.touch`, 0.26 ms a look), where before it went against boxes and 32 of 299 looks at posts, roofs from beneath, rails and gables gave the piece
  beside (`bot=cross_test`). V and Del look the same way. Taking down reaches 11 m from the eye's line (mine).
- **Where a piece goes** is weighed from where he looks: corners first, then on in the row he is laying, then on walls and rafters, then the open ground. The piece stays put until another place is clearly better.
- **On a rock, not in it** (Robin, 2026-12-29: "You can build inside rocks and some other stuff, the building should be added on top of it, not inside it. Disclaimer, there should be some leeway to make it easier to build"):
  a rock, a stump, a wreck, a table that he looks at is what the piece lies on, by its real shape. Leeway (mine): 12 cm into it counts for nothing (`Bed.POKES`), and beyond that a part of the body may go in, a fifth of a floor, a third of a wall (`Bed.MAY`).
  A tree or a post in the midst of a piece stops it, one at its edge does not. A chest or a barrel may stand on a table; a thing stands beside a wall however it is turned, and not in another thing. Break the rock, and what it alone bore comes down.
  What stood so before, in an old save, stands.
- **Why it cannot stand is shown, not said** (mine): the piece is red; what is in its way reddens too; where nothing would hold it, thin lines hang from its corners down to where it would fall. The words come only when he presses.
- **Points as in Valheim** (Robin, the same day: "Building pieces should have snapping points like in valheim, shifting with Q"): corners, middles of edges, middle, foot and top. Of itself a piece finds its place as before; the first Q takes it by hand and moves nothing,
  the next go through its points, and the one he holds it by goes to the point of what stands that is nearest his look (1.25 m, `Points.NEAR`). **The corner he holds it by is lit** (Robin, 2026-12-29: "make the Q indication dot more subtle, but obvious, so instead highlight the corner somehow instead of those bullets"): a short bright line runs from it along each edge that meets there and fades, with ink under it, and the
  wood in the corner is a little lighter; the corner it goes to is drawn the same, fainter and in vellum. Seen on bright wood, by night and on snow (`bot=points_look`). The name of the point stands beside the piece's name. By hand nothing is cut to fit, and the wheel turns by 22 degrees. R, or another piece, and it finds its place by itself again (mine).
- **A press held** lays the next piece only when his look has gone out over the edge of the last (mine; from low down the floor beyond lay in line with the first, and one press laid two).
- **The grass lies down** under the piece in his hand (`uPlank`, `grass.gdshaderinc`): in high grass a floor was hardly seen.
- **A piece fits the room there is** (Robin, 2026-12-28: "the piece molds to fit the gap. So its easier to build and fit things"; `fit.gd`): boards end where the next wall stands, a wall goes up under the slope of a roof,
  a floor fills what is left between two others. The ghost shows the piece as it will be; under a slope the card leaves out what is cut away (`cut.gdshaderinc`), and what he bumps into and walks on is cut the same.
  Nothing narrower than 0.28 m (`LEAST`). Laid freely (X or Shift) a piece stays whole. The cut is saved with the piece.
- **A roof closes by itself** (Robin, the same day: "Building roof shouldnt need that top piece"): the last row of thatch from each side goes on over the top until it meets the other, whatever the width of the house; on a turf roof it is of sod.
  **The ridge is an option**, offered where the gap is small enough for it to lie over (1.25 m, `RIDGE_OVER`).
- **Its height is his to choose** (Robin, 2026-12-28: "raised and lowered with holding in ctrl and scrolling, so that you can decide the height, within reason"): Ctrl and the wheel, 10 cm a notch, 20 when they come fast (`Builder.NOTCH`), **for every kind since 2026-12-29** ("Maybe ctrl+scrolling can help").
  One rule: a floor's height itself is chosen (`Snap.level`, up to where its posts end, some 4.7 m) and holds for the next ones, so that a whole floor comes out level however the ground goes; any other piece goes so much higher or lower than it would lie
  (`Snap.lift`), and the next finds its own height again. R or another piece lets it go. It stands beside the piece's name.
- **Nobody builds on the ground a village uses** (Robin, 2026-12-28), **and on the empty field beside it he may** (Robin, 2026-12-29: "I tried building close to a village, but i couldnt even build very far away from it"; `their_ground.gd`, `Ch1.theirs`): theirs is what lies 2.5 m
  round a house and what is between two houses less than 14 m apart (26 in a town), fences, wells, plots and fields, the streets and trodden ways with 1.5 m beside them, the green, the altar (8 m), the landing (9 m) and what they have set out; at a guarded place also where its men go their rounds, where his
  ship lies, and the ways up from there and to where the people run. All distances mine. Before it was the village's box and 8 m round it; of that ground 65 to 90 in a hundred is free now in home water, 42 to 52 in the villages of the south, 26 to 48 at the guarded places, 7 to 14
  in the great city, 39 in Skuggaby. The piece is red before he presses and the word says why ("This field is worked by ..."). A claim stone goes no nearer than its own ground reaches (32 m) to a house of theirs; it was 70 m from the village's middle. Its people go round
  what he builds beside them (`TheirGround.set_by`). The ruin on Ulfar's island is free to all. Laid out by a worker when he first comes near, 1 to 5 ms of the game's own time. What stands in an old save stands.
- **Which face looks out is his to choose** (Robin, the same day: "which would have been ok if i could just scroll and spin the looks"; `looks.gd`): board wall, half wall, daub, elm wall, window, door and rail have two or three looks each, and where the two faces differ (a cross-braced wall, the carved
  board over a door) the wheel goes through both ways round. **What he chose holds for the next ones until he turns again**, R or putting the mallet away; V takes a wall's look with it. Left alone a wall looks as the one it goes on from, its better face away from the floor (mine). Every
  face is finished work, seen from both sides (`bot=yard_walls only=rack`).
- **A piece is made for the width it gets** (Robin, the same day: "it should blend more naturally"; `joinery.gd`): the parts of a wall, floor or fence are laid out anew for each width, boards and staves of their own breadth, one wheel for each 45 cm in the band and evenly spaced, none under 26 cm, a brace only
  where it fits; nothing is squeezed and nothing cut through a pattern. **Where two of a kind meet there is one post**, in a row and round a corner; logs cross at the corner, stones go round it. **A row agrees**: the band and the boards of a wall are its neighbour's. A piece laid over the end of its own kind, by hand
  too, begins where that one ends (`Fit.at`, `own`). Doors and windows are not cut below 1.88 m (mine): there they are red. Old saves: walls that stood half in each other are parted when it is opened, and each row is given the look most of it has (`Build.load_saved`).
  The parts are `assets/models/shapes/joined.*.res`, made by `tools/art/joinery.gd` out of `piece.*`: **run it again after any change to those**. A new width takes 0.1 to 0.6 ms (a high stone wall 5), a known one nothing.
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
`bot=yard_walls only=his|rack|rows|floors` (the house of Robin's pictures, every kind at nine widths, every kind in a row round a corner; `old=1` the house as an old save holds it), `bot=looks_test` (the wheel, the row, V, R, a save), `bot=belt_test` (the six), `bot=cross_test`, `bot=points_look`;
`sh tools/test.sh joinery_test` what each width costs. `bot=their_ground out=C:/folder [water=south|north]` (from the start of a game): a chart of every village with what is theirs, what stands on free ground, and that no door, place of work or landing is.
Beside 600 pieces at 3440 by 1440: 67 to 115 frames a second, the worst frame 48 ms, measured while others used the computer.
**Not good yet:** the numbers (reach, how eager it snaps, how wide, how far into a rock) are first settings Robin has not felt; the sounds have not been heard; a slip can be laid under a spruce's branches.
