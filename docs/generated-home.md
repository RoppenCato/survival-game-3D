# Home water out of a number

Robin, 2027-01-01: "the idea of the 3d survival game is also for the world to be generated, so it feels fresh every playthrough", and "Yeah" to starting: first the quests, so that they work on any map, then home water out of a
number, then a new game that draws its world from a stock made and tried beforehand. A save keeps its world. **How, below, is mine (Angus, GD).** The plan over it: `world-shape.md`, "A new world each time, in 3D".

## What is the same in every world, and what is not

- **The parts are the same, the places are not.** Chapters 0 and 1 need their parts: the steading and Arnor, a big island to the east with three villages, a mountain and its cave, a hamlet that boils salt, a ruin in its flax,
  an island of elms, one of old pines, a fisherman. Where each lies, what its land is like and what it is called comes from the number.
- **A land's number and a village's number say which part it plays, in every world** (`lands[i].id`, `v_places[i].i`). So a script may ask for village 0: that is always the one by the landing where Old Aslak and Hallveig live. It may
  never know where that is, nor what it is called.
- **The people of the story and the steading keep their names** (Arnor, Aslak, Hallveig, Gamli, Jorunn, Thorgunnastad ...), and the steading its ground: it lies at the same coordinates in every world, for the whole beginning is laid out on it
  (house x -3.6 to 3.6, z 19.5 to 28.5, the forge, the graves, the boat at -9, 17).
- **Dwellings with a set round them** (Gamli's jetty, Old Aslak's yard) are laid out once in a measure of their own, and set down where the world has them: never turned, only moved.

| Land | Key of its name | What it is, and the one good thing it has |
| --- | --- | --- |
| 0 | `thorgunnastad` | the starter island; the wreck on its west shore, the steading, no flint, nothing of chapter 1 |
| 1 | (village 0's) | the big island, east of it: villages 0, 1, 2, the mountain with the cave and the cairn, a river; roseroot on the mountain, angelica, game; **no flint** |
| 2 | (village 3's) | the hamlet that boils salt |
| 3 | (village 4's) | the ruin; **wild flax, nowhere else**, and the Old Man in it; flint |
| 4 | `almey` | elms; flint |
| 5 | `torsey` | **old pines**; flint; small |
| 6, 7, 8, 9 | `hvalsey`, `ravnsey`, `selsholm`, `svanesey` | small ones; flint (7 is the one folk speak of) |
| 10 | (village 5's) | the fisherman's |
| 11 and on | (names of their own, in `info`) | more small ones, if the number gives them |

| Village | Key | Who | What it must have |
| --- | --- | --- | --- |
| 0 | `brynjasmark` | nine of `Folk.WHO[0]` and the households' | on the west shore, toward the starter island; the altar (`altar`), a butcher's table, a cooking fire on its green, Old Aslak's yard at its shore |
| 1 | `dagnysnes` | six and the households' | by the sea with a jetty and a pier; a workbench, a butcher's table; toward the mountain |
| 2 | `torstensdal` | three and the households' | by the river or its lake, a butcher's table |
| 3 | `saltvik` | Jorunn, Asa, Hakon, Eadric and the households' | a jetty, two salt pans with their hut, a byre, a loom, a butcher's table |
| 4 | `ulfarstad` | nobody | burnt houses, its fields gone to flax |
| 5 | `tangholm` | Gamli | one house, a fire before it, the long jetty: his set |

## Where a world lies

`game/data/home<number>/`, the same kinds of files as any other water's folder (`Waters.OWN`), and one more, `spots.json`. Home water as it has stood until now is the world with no number and stays in `game/data/`; its `spots.json` is
written by `tools/world/spots.py`. `Waters.world` says which one stands ("" or "7"), `Waters.path` leads there, `Waters.now` is `home` in all of them. The cave within (`cave.res`) is one and the same. A save has `world`; one without it
has the world with no number. None of them but the stock is in git.

### spots.json

```
{"names": {"brynjasmark": "...", ... every key of the two tables above, and "thorgunnastad"},
 "at": {"jetty":  [x, z],        the end of the fisherman's jetty. His set is laid out from it (below)
        "yard":   [x, z],        the north-west corner of Old Aslak's house: 14 m from there to the east, 6 m to the south is the house; the sea lies north of it
        "reeds":  [x, z],        where Long Gudrun stands: 1.3 to 1.8 m deep, by the mouth of the river that runs by village 2, no current where she stands, knee-deep water round her for the reeds
        "reeds_from": [x, z],    from the sand here one looks out to her, 12 to 20 m off, nothing between
        "guest":  [x, z, yaw],   the chest by village 0's butcher's table
        "second": [x, z]},       open level ground by the big island's shore, far from every village, a beach and deep water before it: where chapter 2's start has his home
 "beasts": {"boar": [[x, z], ...], "deer": [...]},      the starter island's own, none on the way from the wreck to the farm, none nearer the steading than 35 m (as Beasts.HOMES until now: 8 and 9)
 "skerries": [[x, z, seed, size, turn], ...],           five or so (skerry.gd: 65 to 100 m beside the ways a man rows, never in one)
 "is": {"heart", "reach", "chart", "seen", "eye"}}      in the words of Waters.IS: its map's sheet, and where the start screen looks on from
```

**The fisherman's set**, from the jetty's end at (0, 0), x to the east, z to the south (as it has stood at 857.25, 736.75): the jetty comes from the north, its boards from z -13 to 0, its deck at .78; the bench at (.63, -1.5) looks east over water
at least 1 m deep out to (8, 2); his boat may lie on its east side nearer land than z -3, Ketil's comes to lie at (-2.2, -4.15) on the west side; along x 0 one walks from land at z -33 to the boards; the fire before his house is at (-1.8, -47.2) and his house north of it.
**Old Aslak's yard**, from `yard` (341, 56.5): all that `tools/world/aslak.py` shapes and `game/src/aslaks_yard.gd` sets down, moved and not changed: x from -3 to 18, z from -16 to 8.5 over it.

## Who builds what

| Part | File | Who |
| --- | --- | --- |
| The scripts and words freed of this one map, `spots.json` of the world that stands, the save, the new game's draw | `game/src`, `game/text`, `tools/world/spots.py` | Angus, GD |
| The starter island out of a number, and taken into a `Water` as its island 0 | `tools/world/home_start.py` (with `start.py`) | Gordon |
| The plan of the whole water, the big island, the whole put together and written | `tools/world/home.py`, `tools/world/home_big.py` | Ross |
| The islands round it, skerries, sights | `tools/world/home_rest.py` | Neil |

`home.py`, as its parts meet in it:

```
class Home:
    def __init__(s, number, turn=0): s.n, s.R (numpy Generator of its own for each part: s.dice('big')), s.names = {}, s.at = {}, s.beasts = {}, s.skerries = []
    def plan(s):    # where every island lies and how large it is: {land number: (x, z, r)}; the starter island's middle at about (-50, -14) as now, the big island east of it, the others round the two
    w = Water(f'home{number}', ...)
    home_start.lay(s)                 # island 0, whole: land, things, houses' rooms and walls, mends, J, KNOLL, lore, chests, beds ...
    home_big.lay(s)                   # island 1 and villages 0, 1, 2, in that order
    home_rest.lay(s)                  # islands 2 to 10 in their order, villages 3, 4, 5
    s.save()                          # everything, spots.json, then rivers.py, heights.py and wayside.py for it, and at the end whether the world is whole and what it lacks
```

`python tools/world/home.py 7 [C:/folder/seen from above]` ; then `sh tools/run.sh world=7 go=1`.

## When a world is whole

Said by the maker itself, with what is missing, else it throws the dice anew (at most four times):

- every door of every village can be walked to, and village 0, 1 and 2, the cave's mouth, the cairn, the shore nearest the starter island and `second` from each other, on foot, no steeper than a man climbs;
- each island can be landed on by boat, and no way between two of them runs over another's ground or a skerry;
- what each land must have is there in the numbers the quests ask for (`docs/chapter-1-goals.md`; the world that stands is the measure: about 190 flax, 60 old pines, 220 elms, 57 roseroot, 8 flint or more an island);
- there is level ground to build on in many places on the big island, not in one.

Then the game's own tests in it: `bot=world`, `bot=footing`, `bot=lakes`, `bot=climb`, `bot=village_ways`, and chapters 0 and 1 played through (`play0`, `play1`).
