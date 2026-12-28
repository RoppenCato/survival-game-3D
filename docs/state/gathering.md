# Gathering: how it stands

Angus, GD, 2026-12-28. Code: `game/src/gather.gd` (`Gather`), `fish.gd` (`Fish`), the bits that fly in `bits.gd`.

**Robin, 2026-12-28:** looting is instant; chopping must have impact and be seen; get the wood from the tree itself unless there is something more immersive.

- **By hand (E): at once.** No movement holds him; what he took hops up and comes to his chest. A bush stands on; a berry bush is the same one without its berries. What he could take has a faint rim of light (`docs/state/menus.md`). The table is `HAND`.
- **A tree** (`TREE`: blows mine, yields the 2D game's): birch 3 blows and 9 wood, pine 4 and 11, oak 5 and 14, elm 6 and 12 elm wood, an old pine 9 with a flint axe and 6 timber.
  - The axe finds the tree in front of him; he need not stand exactly right (`Gather.aim`).
  - A shield on his arm goes on his back with the first blow, of the pick and the hammer too (`figures.md`, "At work the shield is on his back").
  - **Each blow:** a cut opens in the bark where he struck first and grows, with fresh pale wood in it; chips and a little dust fly; the trunk jolts and the crown sways and drops leaves;
    time stops for 0.06 s; a billet springs out of the cut and is his. No camera shake.
  - **The eye steps 1.25 m to the side** while he works (`Gather.at_work`, read by `view.gd`), so his back does not hide the cut.
  - **The last blow:** he stands and watches. The tree goes over a hinge, slow and then fast, a little with the slope, brushing other trees, sweeping him aside and felling beasts under it.
    A second after it lies the trunk breaks up length by length and the rest of its wood flies to him. There are no logs to strike.
- **Stone** by the pick the same way: rock 3 blows, crag 8.
- **Growing back:** a tree after 4 days, a rock after 5, small things by the next morning.
- **Fishing** (`Fish`): cast, wait for the dip, press; then hold to pull and let go when the line is tight. The interface reads `Fish.gauge()`.

Tested: by script and pictures at 3440 by 1440 (a birch, a spruce), and a pine felled in play takes 2.4 s and gives all its wood after 8 s. Not judged by Robin: how it feels in the hand.
