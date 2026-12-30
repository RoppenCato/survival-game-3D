# The boats, the ships and the yard: how they stand

Glen for Angus, GD, 2026-12-29 (chapter 2's list, part J; Robin that day: "You also need to work on the shipyard and making boats"). What Robin decided about ships is in `docs/ships-rework.md`.

| Script | What |
| --- | --- |
| `hull.gd` (`Hull`) | how a hull floats, goes, strikes land, how one gets aboard: the same for the rowing boat and every ship |
| `boat.gd` (`Boat`) | the rowing boat Arnor gives him |
| `keels.gd` (`Keels`) | **the numbers**: the six ships, what each step costs, colours, stems, fittings; the measures taken from the models (`data/ships.json`) |
| `vessel.gd` (`Vessel`) | a ship as she is seen: built so far, dressed, rigged, her oars, her sail, her lantern |
| `fleet.gd` (`Fleet`) | his ships in the save (`Play.S.fleet`), their names |
| `ship.gd` (`Ship`, `Ship.Craft`) | the ships in the water: deck, helm, sailing, the sand |
| `shipyard.gd` (`Shipyard`) | the yard: building, launching, calling, wrecks |
| `crew.gd` (`Crew`) | those who are aboard: at the oars, in the bow, on deck |
| `ui/ship.gd` (`UiShip`) | the yard's board |

## The ships

Sizes and speeds are first settings (mine), nobody has felt them. Speed in m/s: with half and all of her sail in a fair wind and nobody aboard but him, and at the oars with every place filled. Measured in the sea they come to within a tenth of it; with all her crew under all sail a fifth more (the great longship 16).

| Kind | After | Long | Oars | Half, all sail | Oars | Holds | Asks for |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Faering | Gokstad's small boat | 6.4 m | 4 | 4.8, 7.6 | 3.8 | 2 | Old Aslak's craft (**the first ship**) |
| Small karve | Skuldelev 3's size | 10.8 m | 8 | 6.2, 9.6 | 4.0 | 2 | a word with Rane in Tarwick, chapter 2 |
| Great karve | Gokstad, smaller | 15.6 m | 14 | 6.8, 10.6 | 4.6 | 4 | rivets |
| Longship (snekke) | Skuldelev 5 | 18.8 m | 20 | 7.8, 12.4 | 6.0 | 4 | rivets |
| Great longship (skeid) | Skuldelev 2 | 25.6 m | 30 | 8.4, 14.0 | 6.8 | 6 | rivets |
| Knarr | Skuldelev 1 | 15.2 m | 6 | 5.8, 9.0 | 2.6 | 12 | rivets |

- **The first ship is the faering** (Robin, 2026-12-30: "The first ship you can make should be Faering. Karve shouldnt be available yet"). She seats him and three more, which is what the way to the first raids asks for (the first is done alone, `quest.men` wants three fellows; mine). She sails to the south and the north alike.
- **The small karve is learnt from Rane at his yard in Tarwick** (`talk:rane:yard`; mine). Why there and not at Old Aslak's: his brother Hogni cut the keels and is dead, so the old man builds small; the silver of a first raid buys what she takes close by; and the need of her comes there, with a fourth fellow. Until then she is not on the board.
- **The great ones are known as soon as he has held a rivet** (`Shipyard.known`): no lock, only what they are held together with. Rivets (`rivet`) are forged at the anvil, eight from a copper bar, or bought. Tar (`tar`) is made of six wood at the bench.
- **Fittings** (one at a time, kept once paid): Raider (rowed faster, off the sand sooner), Cargo (half as much again in her hold, a little slower), Voyager (a tent, a kettle, holds her way in any wind). Each is seen in her.
- **Her looks are few at first and bought one at a time** (Robin, 2026-12-30: "There also shouldnt be as many options yet ... Maybe choose between 3 basic colors, brownish. No shields. White sails", "Aslok should sell some options, but they should be expensive and only give like one extra color and so on"). Free: three brown tars, a white sail, a bare rail, a plain stem (`Keels.FREE`, `Keels.PLAIN`).
  Everything else is a thing of its own on Old Aslak's shelf (`Keels.EXTRA`, nineteen of them): "Black sails", "A striped sail", "Shields along her rail", "A dragon's head", "Blue paint". Six lie there with the craft, for pelts, leather, antler; six more once he has sailed and the last after a greater ship of his, both for silver (mine: what, when and for how much). **The board of the yard shows only what he has** (`Keels.may`, `Ship.looks`).
  The four lessons of before (`l_dyes`, `l_patterns`, `l_paints`, `l_heads`) are no longer sold; who has learnt one keeps all it gave (`Keels.ONCE`). As words in her own record; `Ship.look()`, `Ship.dress()` as before.
- **The models** are made by `tools/sculpt/ships.py` and `tools/sculpt/shipyard.py` (docs/state/models.md). Every hull stands in the shape file as one mesh whose parts carry a number for the step they come with, so a ship half built is the same model drawn so far.

## Building one

- **The yard is a building piece**: a slip on a shore of his own (`slip`, with a lean-to, a bench, timber and a tar pot), or the head of a pier (`yardP`), as Robin asked ("the yard is a small head at a pier's end ... the boat being built lies side on in the closest free water ... a net to climb from the water"). Up to four of them (mine). One with a ship on it cannot be taken away.
- **The slip finds its own place** (Robin, 2026-12-30: "The shipyard was kinda tricky to place on the ground. It needs to adapt and be easier. Maybe give it legs like the floor we made?"). He points anywhere within some 24 m of the water: `Shipyard.settle` looks for the water's edge from there, turns the foot to it, and tries up to ten metres along the shore and a little up it, for the nearest place where nothing stands in the way and there is water for her.
  It stands on **posts down to uneven ground**, up to 4.6 m, braced where they are long; the lean-to and the pile of timber have posts of their own; Ctrl and the wheel raise or lower it. From a slipway that ends high over the shore **two long poles** go on down into the water, and she runs down on them (`Shipyard.skids`). He walks up on it (`Perch`).
  **While he holds it she is shown afloat where she will lie**, with the rollers down to the water (`Shipyard.show_where`). Where it cannot be, a few words say why: "It wants a beach", "Too steep", "No depth of water out there", "That is their beach", "Something is in the way".
  Measured (`bot=yard_shores only=survey`): of all places looked at along the shores of the big island 82 in a hundred find a slip (it was 5), on the other islands 88 to 99 (3 to 15); what is left is cliffs. A place takes 2 to 5 ms to find, once for each half metre the pointer moves.
- **E at the bench opens the yard's board.** Everything stands there at once: the ships as small pictures of themselves, colours, patterns, stems, fittings with what they take, her name (typed, or rolled with the die from `game/text/ships.json`), what she takes of what he has. She lies on the water before his eyes as she will be; the pointer over a tile shows it, a press keeps it. His other ships stand as chips at the top, and one that is far off is called from here.
  One of his that floats within 60 m of the yard comes first on it, to be painted or fitted; while nothing is being built there, a press on another kind of ship is a new one of that kind, as "A new ship" is (Wayne, QA, 2026-12-29).
  A ship whose middle line lies over a jetty when a game is opened (the land is still being shaped, a jetty may be laid where she lay) is moved to the nearest water where she floats clear of it (`Ship._clear`).
- **The faering is built in four steps, the others in seven**, each an E and a few strokes (`Keels.SHORT`, `Keels.STEPS`, `Keels.step`): the keel; her sides; mast and sail; the tar. She grows as he works. What a step takes comes from the bag or a chest within 14 m, and is paid when the step stands. `laid` counts seven parts for every ship; the faering's steps are two parts each.
- **What the first ship takes** (Robin, 2026-12-30: "To build the first ship should be relatibely easy. It should be about gathering material on the bigger island ... (or buy from Aslok) ... Maybe you would need 3 wolf pelt total"): 9 timber, 14 wood, 2 sailcloth, 3 rope, 2 tar, and the slip itself 28 wood, 6 fibre, 4 stone. All of it is had on the big island: three wolf pelts give the nine lengths of timber at Old Aslak's, eight leather the cloth, rope is made of fibre and tar of wood.
  No salt and no fish any more. Old pine felled by himself and sailcloth woven at his own loom do as well, on other islands. Old Aslak shows him how a sail is set, for nothing, once the village's blót is held and he has a claim stone and a house with a bed and a fire; the third step waits for that.
- **The slipway follows the slope of the shore, the lean-to beside it stands upright** (`Shipyard.ways`; two shapes, `yardWays` and `yardShed`; `yardSlip`, both in one, is the ghost's). She stands on its rollers, and on blocks where she is longer than it or, on a steep shore, held clear of it (her keel stays 0.2 m over the water while she is built). Where a ship may lie the whole of her keel is asked for water (`Shipyard.bears`).
- **The launch:** the shores fall away, she runs down over the rollers, her bow stands out over the slipway's end, and as her middle passes it she tips and goes in with a wave. By a pier the wedges are knocked out and she drops. Her place is saved before she moves. `Play.did("launched")` and `launched:<kind>` tell the quests of it.
  `launched:great` is any of the greater ones (`Shipyard.great`): Rane's quest "A longer keel" asks for it and for his eye on her afterwards, and Signe comes along then; the faering counts for neither, nor does the karve of an older save that was his first ship (mine).
- **On the building ground everything is free**, the lessons too (`Grounds.gratis`).

## His ships

- **Several, each with her name, looks, fittings, what lies in her and her place.** She lies where he left her, is on the map (with her name once he has two), and comes to any yard of his when she is called there.
- **None is ever lost.** `Shipyard.wrecked(rec)`: what is left of her stands at his nearest free yard again with keel, strakes and ribs whole; with no yard free she drifts home whole. Frozen in she lies still, and floats in spring (`docs/state/ice.md`).
- **Sailing to another water** the ship at hand goes with him, the others lie where they are (`Fleet.along`, called by `Crossing.over`). The scene is made anew there: whoever owns the crew sets them in her again with `Ship.crew`.
- **A save from before** has its karve still, floating or half built, in the looks she had, and builds her on in seven steps (`Fleet.adopt()` for `S.c1.ship`, `Fleet._older()` for one from before 2026-12-30, known by the lack of `S.fleet.v`); one that was only thought of, with nothing laid, becomes a faering. The quest of the ship and what follows it take any ship (`stage:ship:3`). `bot=yard_saves` opens six such saves.

## Aboard

- **E by her side** takes him over it and along the deck to the helm; E at the helm steps ashore where there is ground within reach. **Space lets go the helm**: he walks about in her, fore and aft, over the thwarts, and may leap over her side; E at the helm takes it again. She keeps still or drifts meanwhile. In the faering he sits aft at the tiller.
- **W more, S less, A and D steer.** Alone it is the sail at once (half, all); with a crew the oars first. The wind is a bonus: best a little aft of abeam, and into its eye she still makes half her way. A streamer at the masthead shows it, and the sail shivers when it is not in it.
- **The open sea in the faering:** alone under all her sail, out of a yard on the west coast of the big island and straight into the wind, she makes 4.2 m/s and is past the last island in two and a half minutes (played by script, 2026-12-30); south and north the wind is abeam or behind her. She crosses to both as every ship does.
- **Each has her own weight** (`Keels.KIND`: turn, way, heel): the faering spins and stops, the longship runs on. Faster than about 4 m/s she throws a wave from her bow and a long wake.
- **On the sand** she stops and the sail comes down; S poles her off by the shortest way to water that carries her, from any side; the key at the helm says so then ("S pole her off"). Aground he may wade ashore.
- **Jetties and quays** (`Hull.go`, `Hull.swing`): nine places along her keel are looked at, and no way or turn may bring more of them in over boards or stone than lie there already, so she goes no further in, only out. When a turn would, she is pushed off instead and comes round beside it. Astern (S) she always comes out. Ashore onto a jetty he steps a metre in on the boards.
- **Left at sea he is at her helm again** when the game is opened (`Play.S.helm`); saved ashore he stands ashore.
- **The knarr's hold lies deep:** a step of two treads at each end of it. A deck more than half a metre higher than the one he stands on is a wall to him; over the rail he goes only in a leap.
- **The lantern at her stern** is lit of a night when anybody is aboard (`Craft.lamp`).

## The crew

- `Ship.seats()`: the places in the ship at hand, `[{at: "oar" | "bow" | "deck", i, p, yaw}]`, the oars first from midships out. `Ship.crew(list of Fig)`: these are her people now; those near walk down and step aboard, the rest are simply there; who is left out steps ashore. `Ship.b.hands.ashore(where, then)`: all of them go ashore, `then(list)` when the last one stands there. `Ship.hold(list)`: great things lying in her, by the names of their shapes.
- They row in time, hands on the looms; under sail the oars are in and they sit and look about, at the sea, at each other, at him. **More hands, more speed:** at the oars by the root of how many places are filled, under sail a fifth more with all.

## Tested, and what is not

- **The yard on real shores:** `sh tools/run.sh bot=yard_shores only=survey|twenty|walk|steep` by rule, `only=lift` raised and lowered by hand, `only=look at=0,3,7 out=C:/folder`, `only=launch at=0,2`, `only=map` (where the quest leads before and after the yard) and `only=boards` in pictures (shore 0 is the beach on the west coast of the big island). Twenty shores, 2026-12-30: at sixteen she is built and floats, three are cliffs ("Too steep"), one has no beach.
- `sh tools/run.sh bot=ships [only=build,pier,sail,ground,deck,crew,fleet,old,ice,free] [kinds=karve,skeid] [quick=1] most=1500` (`T=560` before it for the whole; `free` with `ground=build`): each of the six built from nothing on three shores and by a pier, paid to the last piece, over the slipway and
  not through it, launched, sailed with none and with all hands, run aground on eight sides and poled off, walked from stem to stern, left, called, saved and loaded, wrecked, frozen in; the old save's karve. `quick=1` builds on one shore of the three only: leave it out after a change to the slip. No faults, 2026-12-29. `play0 row`, `play1 ship`, `qa_sea`, `qa_winter`, `waters`, `ui_test only=ship` too.
- **To look at one:** `play="do yard build:knarr; do yard build:skeid:0.6 (another shore); do yard board:skeid; do yard sail:karve2:14; do yard deck:knarr; do yard night:karve; do yard fits:snekke; do yard fleet; do yard cost:skeid:30"` (`game/tests/play_yard.gd`; the last number is how many are aboard).
- **What they cost** at 3440 by 1440, measured while other programs shared the card, so to about half a millisecond: 0.1 to 0.6 ms of the card for any of them, near and with her sail up. The processor: 0.2 to 0.3 ms empty, 0.4 with the great karve's fourteen, 0.9 with thirty, up to 1.4 seen once with twenty.
- **Not good yet, or not known:** nobody has steered them by hand: speeds, turning, the wind's say and the eye's place at the helm are numbers only. None of the sounds has been recorded, all are stand-ins. The names of the great ones are placeholders (`LORE?`).
  A pale six-cornered patch lay on the water once behind the knarr, in one picture of some two hundred; it did not come again and what it was is not known.

## The yard's and the ships' sounds (for Doug, SD; 2026-12-29)

Asked for by name through `Vessel.say(name, loud, pitch, where)`, which goes to `Snd` when the name has a recording and else to the old one in the last column. Small ships ask for a higher pitch, great ones for a lower.

| Name | The moment | What it is | Until then |
| --- | --- | --- | --- |
| `ship.keel` | a great timber is set on the blocks (steps 1 and 3) | one heavy dull knock of green oak on oak, the ground under it | `lay` |
| `ship.adze` | each stroke of the adze, one in 0.45 s | a sharp blade into fresh wood, a chip off | `chop` |
| `ship.rivet` | each knock on a rivet (sides and deck), quicker | a small hammer on iron against wood, a hull's hollow ring behind it | `tap` |
| `ship.plank` | a strake or a deck board is clapped home | a long board knocked in place, short | `lay` |
| `ship.mast` | the mast slides into its foot | a long wooden slide, then a deep knock | `fall` |
| `ship.brush` | tar brushed on (step 7), each stroke | a wet broom on wood | `rustle` |
| `ship.ready` | a step stands | the last knock with a little air after it, content | `questdone`, quiet |
| `ship.slide` | she runs down the rollers, 3 s | logs rolling under a great weight, gathering speed | `creak` |
| `ship.launch` | her stem strikes the water | a deep broad splash and the wave that follows, by size | `splash` |
| `ship.sail` | the sail is let down and fills | cloth running down, then one full clap of wind | `sfill` |
| `ship.furl` | the sail is taken in | wool gathered, ropes through wood | `sflap` |
| `ship.luff` | the sail shivers when the wind is not in it, now and then | heavy wool shaken | `sflap` |
| `ship.crack` | a gust fills it hard in a strong wind | one short clap | `sfill` |
| `ship.stroke` | a crew's oars go in together, one in 1.9 s; loud by how many | many blades as one, a breath, wood in the holes | `oars` |
| `ship.shipoars` | the oars are drawn in or run out | many looms over wood, a rattle that settles | `lay` |
| `ship.creak` | now and then as she works in a swell | a clinker hull bending, long and low | `creak` |
| `ship.spray` | her stem throws water over itself in a hard wind | a slap and drops on boards | `splash` |
| `ship.beach` | her keel runs up on the sand | a long hiss of sand and shingle under a keel | `land` |
| `ship.knock` | she touches a rock, a pier or another ship | a hollow knock, wood on what it was | `land` |
| `ship.shove` | she is shoved or poled off | a grunt of wood on stones, water let in | `shove` |
| `ship.call` | she comes when she is called to a yard | a horn a good way off over water | none |
| (a loop) `ship_run` | water along her side, by her speed (`Ears.env.sail`) | rushing water at a stem and along planks | the sea's own |
