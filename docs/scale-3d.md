# Does the world feel too small in 3D?

Robin, 2026-12-28, after playing: the starter island felt small ("You run from one end to the other in less than a min"), the cave "didnt feel big and scary",
the mountain "didnt feel big"; and: is there some truth to that when moving from 2.5D to 3D? Measured and written by Angus, GD the same day; **Robin, the same day: "yes, build all four, starting with the
camera and speed. It felt like i was running way too fast overall."** What was built is in the table; below it the analysis as it was written before.

## What was built

| Rung | Before | Now (2026-12-28) |
| --- | --- | --- |
| 1. Lens and pace | 62 degrees, the eye 5.2 m behind; run 6.1, sprint 8.4 m a second | 54 degrees, 5.9 m; run **4.4**, sprint **6.8** (slower than I proposed, after Robin's words); beasts and men slowed as much |
| 2. The mountain | 80 m, 23 s from foot to top | **140 m**, a path of 565 m, **129 s**; bent small trees, heath, bare stone and old snow going up; a cloud round it some mornings |
| 3. The cave | 131 m through, 21 s | 283 m through since 2026-12-29 (299 before), 16 m of it bent (41 before): fewer and shorter tunnels, small halls between the great ones (Robin); halls up to 68 by 39 m and 32 high; an abyss with a rope bridge; the torch reaches 15 m (26 before); two eyes that draw back; claw marks, a footprint, thighbones as long as he |
| 4. The starter island | 242 by 198 m, 40 s from end to end at a run, 29 sprinting; wreck to farm under 20 s | **365 by 310 m**, wreck to farm **60 s** along a path; bog, bay, thickets (the ridge went the same day: Robin wants it flat); from the wreck neither the farm nor the other shore |

The scripts that make the land: `docs/state/world.md`, "How the land is made". The times are by script; how it feels is Robin's to say.

## The answer: yes, and there are three reasons

The lands are the same in metres as in the 2D game. What changed is how he crosses them and how they are seen.

1. **He runs 1.7 times as fast over the same ground.** 2D: 3.6 m a second, 6.0 sprinting. 3D: 6.1 and 8.4. The plain run here is the 2D game's sprint.
2. **He sees far.** The 2D game showed a piece about 28 m wide, so the starter island was eight or nine pictures across and had to be found out. In 3D more than one
   look in five over the starter island ends at open sea: he sees that it is an island, and where it stops.
3. **The lens is wide, and the eye is behind him.** 62 degrees up and down is about 110 across on Robin's screen. A wide lens makes what is near large and what is far small: just what a
   mountain and a great hall cannot afford.

| | In 2D | In 3D now |
| --- | --- | --- |
| Starter island, 242 by 198 m | about 67 s from end to end, 40 sprinting | **40 s, 29 sprinting** |
| Mountain, 80 m high | not measured | foot to top 120 to 140 m, **about 23 s of running**; as high as six spruces on one another; from Brynjasmark a quarter of the picture's height |
| Cave | the trolls' cave: a grid of 156 by 90 m, dark, an abyss, a rope bridge, eyes in the dark | the wolves' cave, another layout: 131 m through, **about 21 s of running**; roofs of 4 to 10 m, one hall of 15 to 18 |

Others: Valheim's ordinary pace is 4 m a second and its run 7 to 8.75 (its wiki), in a world some 20 km across. So ours is quick at the plain pace, where one is most of the time, and about even at the sprint.
Skyrim's highest mountain is some 770 m in the game. Sources at the end.

## What I would do, in this order

Each rung can be tried before the next is begun.

### 1. The lens and the pace (numbers only)

- **Lens 62 to 54 degrees.** A far thing gets 1.18 times as large, at 50 degrees 1.29 times. *Robin can try this now:* Esc, Settings, "Field of view" (50 to 80). The slider did nothing until 2026-12-28.
- **Run 6.1 to 5.0, sprint 8.4 to 7.6.** Still quicker than the 2D game and than Valheim's plain pace. More than that and the big island gets long to walk and the fights lose their snap; the fighting steps stay as they are.
- By itself this takes the starter island from 40 to 48 s: it helps, it does not cure.

### 2. The mountain

- **80 to about 140 m, on a foot half as wide again** (351 to some 500 m). Height alone makes a spike, as the trial shows (`docs/pictures/scale-mountain-trial.jpeg`: 80 and 130 m, each through both lenses), so it has to grow outwards too, mostly into the sea to the west.
- **A path that winds** along ledges, 600 to 700 m instead of straight up: some two minutes, with a view opening at each turn.
- Trees smaller, bent and fewer the higher he comes, bare rock and old snow at the top, a cloud that sometimes lies round it, more haze between him and it. The eye reads size from such things.

### 3. The cave

- **Longer, and tight before it is great:** a squeeze where he must go bent, then the first hall opening. A hall only feels great after a narrow place.
- **An abyss he has to go along or over**, whose floor no torch reaches, with a rope bridge; a way through of some 300 m.
- **Darkness his torch does not fill**, a slower pace on wet stone, echo, water dripping far off, something that moves away before the light. Lower eye, nearer to him.
- Traces of something far larger than wolves (claw marks above his reach, a bone as long as he is). Still wolves only in chapter 1, trolls later.

### 4. The starter island

- **Half as long again each way** (about 360 by 300 m, over twice the land). With rung 1's pace that is about 72 s in a straight line, and
- **no straight line:** a ridge across it, thickets, a bay that cuts in, a bog; paths that wind. From the wreck he should see neither the other shore nor the steading.
- This is the largest piece of work: everything on the island gets a new place, with the quests and the tests that go with it. It also changes a decision of Robin's (120 tiles, 2026-11-14) to about 180.
- **The big island stays as it is**: 818 by 725 m is over two minutes across, longer at the new pace.

## Islands and mountains far away, and the pop-ins

**The far islands are not what popped.** They are drawn the cheap way already: each kind of far tree is one simple shape of a few hundred faces, all of them in a patch of 192 m drawn as one, the ground in three
degrees of fineness, out to 1500 m. All far trees together cost the card at most 0.4 of its 8 to 11 ms, measured in two places.

**What popped was near by:** a spruce changed from its simple shape to its full one 40 m away, an oak at 28 m, a bush at 22, the thatch of a house at 30, all from one frame to the next. That was so in the version Robin played
and still so after the work of 2026-12-28, until that evening.

**The cure, built 2026-12-28:** the two shapes melt into each other over 6 metres of running (16 for the far trees, 12 where small things end), in a fine pattern in which each fills the other's gaps.

| What jumps from one frame to the next, in a second of running | Hard switches | Melting |
| --- | --- | --- |
| On the starter island | 13 patches, 2 or 3 of them large | 4, none wider than 48 px |
| On the big island | 21, 5 of them large | 0 |
| By boat towards the big island | 8 | 0 |

(Counted in pictures at 249 places along three ways, a frame of running apart; a patch is 16 px or more on Robin's screen. A sample, not every place.)

It costs about 0.3 ms in the thickest woods. `sh tools/pops.sh C:/folder` counts again.

**Tricks kept for later**, when the world grows southwards: flat pictures of trees that turn with the eye (impostors), a coarse shape of a whole island for the horizon, lands loaded as he comes near, more haze far off.

**Not covered by the count:** people, beasts and birds coming into sight, and shadows.

## Sources

- Speed and world size in Valheim: https://valheim.fandom.com/wiki/Movement_speed, https://gamerant.com/valheim-map-size/
- What makes a map feel big or small: https://www.gamedeveloper.com/design/the-paradox-of-big-and-small-factors-that-affect-players-perception-of-map-size-in-games
- The lens and true scale: https://forums.unrealengine.com/t/is-there-any-way-to-use-real-world-scale-and-get-decent-results-without-fov-of-60/1403415
- A sense of scale: https://bugnet.io/blog/how-to-design-a-sense-of-scale
- Skyrim's mountain: https://en.m.uesp.net/wiki/Skyrim_talk:Throat_of_the_World
- Shapes for the distance in Godot: https://docs.godotengine.org/en/4.8/tutorials/3d/visibility_ranges.html
- Melting between shapes: https://cesium.com/blog/2022/10/20/smoother-lod-transitions-in-cesium-for-unreal/
