# The rowing boat and the small karve: how they stand

Glenn for Angus, GD, 2026-12-28. Code: `game/src/hull.gd` (`Hull`: how a hull floats, goes, strikes land and is walked on, the same for both), `boat.gd` (`Boat`), `ship.gd` (`Ship`).

- **Floating:** a hull is carried at several points along it by the waves that are drawn, so she pitches, rolls and heaves with what is seen. Water is cut out of the inside. She is solid to walk against ashore.
- **The rowing boat:** he sits on the thwart, back to the bow, both hands on the oars. W pulls, A and D turn, S backs. She is shoved off the sand by herself. The deep swell turns her home at 150 m from land. Home water across takes about 65 s.
- **The bow aboard** (Robin): only while she lies still; he stands up for it and sits down again when he rows.
- **Building the karve:** a slip on a beach of his own turns its foot to the sea. Three stages with E, each with its things: the keel, the ribs and strakes, then rigged and launched. The last needs Old Aslak's sail.
- **Sailing her:** he stands on the after bench, the tiller in his right hand. W more sail, S less (none, half, all), A and D steer. The wind is out of the west: with it behind or abeam about 8 m/s, into it 5.
  The yard and its braces swing round with the wind, the sail fills, she heels. 230 m from any land is deeper water and the chapter's end; then she turns home.
- **On the sand:** she stops and the sail comes down. Towards the deep she comes off again, poled astern with S (ten seconds at most, `qa_sea aground`) or under sail; up the beach she is held fast.
- **Never lost:** her place is written before she slides in; frozen in she comes to land in spring (`docs/state/ice.md`).
- **Aboard and ashore:** E by her side; he goes over it and along the thwarts. Ashore wherever there is ground within reach.

## Her looks

The 2D game's colours, patterns and heads; the lozenges are new (mine: the picture stones of Gotland have them). The first two of each are free, and the curl; the rest are Old Aslak's lessons once the sail is learnt.

| Row (`id`) | Choices | Lesson |
| --- | --- | --- |
| Sail (`sail_a`), Second colour (`sail_b`) | undyed, red, blue, yellow, green, brown, black, purple | dyes: 8 berries, 2 mushrooms |
| Pattern (`pattern`) | plain, stripes, checks, border, lozenges | patterns: 6 fibre, 2 angelica |
| Rail (`rail`) | shields, bare | none |
| Shields (`paint_a`), Every other (`paint_b`) | red, white, yellow, blue, green, black | paints: 4 berries, a wolf pelt |
| Stem (`head`) | a curl, a dragon, a snake, a bear | stem heads: 6 wood, 2 antlers |

- **As she is launched:** red and undyed stripes, red and white shields, the curl. The browser version's had the dragon; it is now one of the heads he learns (mine, for Robin to judge).
- **The panel** is Clark's (`game/src/ui/ship.gd`, `docs/state/menus.md`): E at the slip, "Her looks". What it asks of the ship:
  - `Ship.looks()`: the rows in order, `[{id, n, on, of: [{id, n, c, now, ok, why}]}]`. `on` false: the row has no say in this look (a second colour for a plain sail), leave it out. `c` a colour as "96392c", or "" for a tile with a picture.
    `ok` false: not learnt, `why` says so. Give it a look as `Ship.looks(l)` for one that is only tried.
  - `Ship.dress({"sail_a": "blue"}, false)` shows her in it at once and keeps nothing; `Ship.dress({...})` keeps it and saves; `Ship.dress({})` gives back what she wore. `Ship.look()` is what she wears.
- **Kept** in `Play.S.c1.ship.look`, words and no colours; a word that is no longer a choice falls back to the first look.
- **The models:** `tools/sculpt/karve_looks.py` and `tools/art/karve_parts.gd` (`assets/models/README.md`). What takes a colour is white and tinted in the game.

**Tested:** `play0 row`, `play1 ship` (all three stages, launched, sailed out past the last island), and in pictures `sh tools/run.sh play="do row side|out|near|bow"`, `play="do ship helm|wind|bow|board|looks|learn|slip|time"`.
She costs about 1 ms a frame at 3440 by 1440.
**Not good yet:** nobody has felt the speeds or the steering; the sounds are unheard; the hull's tar and trim, the ship's name and the 2D game's fittings are not built; the villages' ships are all as they were.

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
