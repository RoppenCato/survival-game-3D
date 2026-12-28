# Building and painting the ground: how it stands

Glenn for Angus, GD, 2026-12-28. Code: `game/src/build.gd` (`Build`: the pieces, what they rest on, saving), `snap.gd` (`Snap`: where the next one goes), `ghosts.gd` (the piece in his hand),
`flame.gd`, `builder.gd` (`Builder`: the keys), `paint.gd` (`Paint`: the brush). The board of pieces and the belt are drawn by `src/ui/build.gd` and `pieces.gd`.

**Robin:** easy, smooth and snappy as in Valheim, piece by piece; the pieces have depth and variation; the player builds the roof pieces; painting paths is kept.

- **Keys:** B takes the mallet up and lays it down. Left lays, held it goes on along the row (a fence, a wall, a floor). Right or Tab opens the board. Wheel turns; Q the same piece as the one he looks at.
  X or Shift held: freely, without snapping. Del or the middle button takes away and gives everything back. Z undoes. 1 to 6 the belt.
- **Where a piece goes** is weighed from where he looks: corners first, then on in the row he is laying, then on walls and rafters, then the open ground. The piece stays put until another place is clearly better.
- **What holds it up:** every piece knows how far it is from the ground through its neighbours. What loses its hold tips, drops, hops and breaks, and what it was made of flies back to him.
- **What falls or is taken away gives back what was in or on it:** a chest its things, a hearth its roast, a table or an altar the beast. One claim stone at a time. Nothing is laid through the ice, and only posts and
  planks under water. Building ends when he goes aboard, to bed, into the cave or takes up a beast.
- **Arnor's house** is a frame with empty places: the five gaps, then the roof from below. When it is whole, building ends by itself.
- **He walks on it:** floors, stairs and roofs carry him (`Build.deck`), ceilings stop his leap, what is between his knees and his head stops him as he walks (`Build.bars`: a stair from under it, a floor's edge on a slope, which he leaps up on; he slides along it, and is not held fast by what is built over him), doors swing, walls stop the eye and beasts (`sight`, `within`).
- **The shapes are read beside the game** once he may build, so the first piece of a kind does not stop a frame.
- **The brush** (Trodden path, Gravel path, Moss, Grass again) is a ring on the ground; the wheel makes it wider (0.6 to 3.2 m), held it paints a line however fast he looks round. Bare ground only, not under water. Free.
  Its edge is ragged, the grass goes and comes back, and it is in the save.

**Tested:** `sh tools/test.sh build_test` (360 rules), `sh tools/run.sh bot=playb only=arnor|house|row|paint|feel` (played with the mouse and keys), `sh tools/play.sh play0 house C:/folder`, `qa_build`.
Beside 600 pieces at 3440 by 1440: 67 to 115 frames a second, the worst frame 48 ms, measured while others used the computer.
**Not good yet:** the numbers (reach, how eager it snaps, how wide) are first settings Robin has not felt; the sounds have not been heard; a slip can be laid under a spruce's branches.
