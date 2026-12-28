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
