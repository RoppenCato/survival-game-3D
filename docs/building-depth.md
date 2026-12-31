# Buildings with depth

**Robin, 2026-12-30:** "something that many survival games with base building has troubles with is creating buildings with depth. They end up adding lot of extra pieces and snapping the weirdly offgrid etc. What if we had pieces that go well with the walls, floors etc that add depth to them? Like add some complexity and structure. I think its to create some texture in general."
To the ideas below: "Yeah its important we have it rather "simple" and dont cause too much bloat. Im annoyed with Enshrouded having way too much for example. Yeah 1,6 and the best of 2 sounds good. I think we want to make it easy also for the roofs to get depth. Its so easy to make a building into a square box. It would be nice if the roofs automatically helped lean out a bit and to give it more depth and volume."

**The rule (mine):** depth is in the piece, never in loose pieces beside the grid. What is added hangs on another piece, has one place there, takes its width, closes its own seams and falls with it. Whatever can come by itself, free, does. **Three new pieces on the board at the most.**

## Built, 2026-12-30 (how, mine; the rules and numbers are in `docs/state/building.md`)

1. **The roof, by itself** (`eaves.gd`). Half a metre out past the gable, 36 cm further past the wall, its foot bent outward; red carved boards and horns at the gable, a pole and beams' ends under the eaves. The tip lifts a hand at the gable instead of the ridge sagging: that needs no knowledge of how long a house will be. Houses that stand get it too.
2. **What comes free on a wall** (`dress.gd`): (stones along its foot and a flat one before a door came so too until Robin, 2026-12-31: "It should be done by the player with "panel"-options."; now they are looks of the panel) round posts against a side of four walls or more, at every second joint (every third left long sides of five bare).
3. **A wall pushed out or in** (`dress.gd`): Shift and the wheel, 30 or 60 cm, in the hand or where it stands. Cheeks, sill, a lid under the eaves or a small roof of boards at a gable, knees where it stands out in the air, and corners where two meet, close by themselves. No piece of its own.
4. **On the wall's face** (`faces.gd`), three pieces: a leaning prop, a small roof over a door or window, and one for what hangs there (shield, antlers, net, fish).
5. **Castles** (2026-12-31, Robin: "Do a big update on castle looks and castle towns, like you did with the village/base building"; how, mine): one new piece, the gate. The rest is what the pieces do by themselves or a look on the wheel: a window and a door take on the wall they stand in, stone has squared corners and courses that go on, the low stone wall is a breastwork with or without gaps, the window a slit, limewash.

5. **The decorations** (2026-12-31, `decor.gd`): a category of their own, fourteen tiles, with the three of point 4 the first of them, and with the carved frame, the box under a window and the stacked firewood that waited below. `docs/state/building.md`.

## Kept for later, not decided

A carved band round a house; shutters. Half a square deep (1.4 m): a porch, a gallery with posts and rail, a lean-to whose roof goes on from the main one (the porch and the lean-to had Robin's yes on 2026-10-26 for the 2D game, `building-review.md`). A second skirt of roof, a smoke louvre, crossed gable boards.
