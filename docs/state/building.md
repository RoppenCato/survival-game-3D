# Building and painting the ground: how it stands

Glenn for Angus, GD, 2026-12-28. Code: `game/src/build.gd` (`Build`: the pieces, what they rest on, saving), `snap.gd` (`Snap`: where the next one goes), `ghosts.gd` (the piece in his hand),
`flame.gd`, `builder.gd` (`Builder`: the keys), `paint.gd` (`Paint`: the brush). The board of pieces and the belt are drawn by `src/ui/build.gd` and `pieces.gd`. `fit.gd` (`Fit`): how a piece is cut to the room there is.

**Robin:** easy, smooth and snappy as in Valheim, piece by piece; the pieces have depth and variation; the player builds the roof pieces; painting paths is kept.
Since 2026-12-28 **Windrose is the measure for how it feels** ("Windrose feel VERY GOOD to build in. Probably the best"), with Enshrouded for pieces that mould to the gap.

- **Keys:** B takes the mallet up and lays it down. Left lays, held it goes on along the row (a fence, a wall, a floor). Right or Tab opens the board. Wheel turns; Q the same piece as the one he looks at.
  X or Shift held: freely, without snapping. Del or the middle button takes away and gives everything back. Z undoes. 1 to 6 the belt.
- **Where a piece goes** is weighed from where he looks: corners first, then on in the row he is laying, then on walls and rafters, then the open ground. The piece stays put until another place is clearly better.
- **A piece fits the room there is** (Robin, 2026-12-28: "the piece molds to fit the gap. So its easier to build and fit things"; `fit.gd`): boards end where the next wall stands, a wall goes up under the slope of a roof,
  a floor fills what is left between two others. The ghost shows the piece as it will be; the card leaves out what is cut away (`cut.gdshaderinc`), and what he bumps into and walks on is cut the same.
  Nothing narrower than 0.28 m (`LEAST`). Laid freely (X or Shift) a piece stays whole. The cut is saved with the piece.
- **A roof closes by itself** (Robin, the same day: "Building roof shouldnt need that top piece"): the last row of thatch from each side goes on over the top until it meets the other, whatever the width of the house.
  **The ridge is an option**, offered where the gap is small enough for it to lie over (1.25 m, `RIDGE_OVER`).
- **Its height is his to choose** (Robin, 2026-12-28: "raised and lowered with holding in ctrl and scrolling, so that you can decide the height, within reason"): Ctrl and the wheel, 20 cm a notch, fourteen to a storey; from just over the ground to as
  high as its posts reach (some 4.7 m over the lowest corner). The height chosen (`Snap.level`) holds for the next ones too, so that a whole floor comes out level however the ground goes; R or another piece lets it go. It stands beside the piece's name.
- **Nobody builds in a village where people live** (Robin, the same day; `Ch1.theirs`): inside its box and 8 m round it, paths painted neither, unless his own claim stone covers the ground. The ruin on Ulfar's island is free to all.
- **The floor on posts** (`floorP`; Robin, the same day: "a floor with legs ... so you can build on uneven terrain", as in Windrose): level, its posts as long as the ground asks, 5 m at most (`DEEP`). One post where the
  corners of several floors meet, none where a wall or a beam bears the corner. 3 wood. The next one goes on level from the last.
- **What holds it up:** every piece knows how far it is from the ground through its neighbours. What loses its hold tips, drops, hops and breaks, and what it was made of flies back to him.
- **What falls or is taken away gives back what was in or on it:** a chest its things, a hearth its roast, a table or an altar the beast. One claim stone at a time. Nothing is laid through the ice, and only posts and
  planks under water. Building ends when he goes aboard, to bed, into the cave or takes up a beast.
- **Arnor's house** is a frame with empty places: the five gaps, then the roof from below. When it is whole, building ends by itself.
- **He walks on it:** floors, stairs and roofs carry him (`Build.deck`), ceilings stop his leap, what is between his knees and his head stops him as he walks (`Build.bars`: a stair from under it, a floor's edge on a slope, which he leaps up on; he slides along it, and is not held fast by what is built over him), doors swing, walls stop the eye and beasts (`sight`, `within`).
- **The shapes are read beside the game** once he may build, so the first piece of a kind does not stop a frame.
- **The brush** (Trodden path, Gravel path, Moss, Grass again) is a ring on the ground; the wheel makes it wider (0.6 to 3.2 m), held it paints a line however fast he looks round. Bare ground only, not under water. Free.
  Its edge is ragged, the grass goes and comes back, and it is in the save.

**Tested:** `sh tools/test.sh build_test` (391 rules), `sh tools/run.sh bot=playb only=arnor|house|row|paint|feel`, `play="do fits"` (pictures of houses of many widths closed at the top) (played with the mouse and keys), `sh tools/play.sh play0 house C:/folder`, `qa_build`.
Beside 600 pieces at 3440 by 1440: 67 to 115 frames a second, the worst frame 48 ms, measured while others used the computer.
**Not good yet:** the numbers (reach, how eager it snaps, how wide) are first settings Robin has not felt; the sounds have not been heard; a slip can be laid under a spruce's branches.
