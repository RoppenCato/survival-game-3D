# Everything on the glass, as it stands in 3D

`game/src/ui.gd` (`UI`), `game/src/hud.gd` (`Hud`) and `game/src/ui/`. The look and the layout follow the 2D game's boards, which Robin likes (2026-12-28). **What is here is mine** unless marked.

## How it is built

- **Units:** the picture is 900 units high whatever the window; everything is laid out in them and scaled, so letters are cut at the screen's own size. "Size" in the settings goes from 0.7 to 1.3.
- **Pictures:** `node tools/ui/art.js` draws the oak, vellum, iron, signs, book and rune stones into `game/ui/art/` at twice their size (`pieces.json`: how wide, how far the corners reach).
  **The boards of the Tab screen are cut, not drawn:** `python tools/ui/carve.py` makes a height for every point (plaits over and under, sockets, seams, nails), lights it from the upper left and lays oak, leather or iron on it (`carved.json`; `carve.py game/ui/art window,pack` only those).
  Each is a whole picture of its board, with the places cut in, so its measures stand both there and in `bag.gd`: change both. Import once after either.
  `python tools/ui/lit.py` makes `game/ui/icon_lit/`, the item pictures as they lie on dark oak: lifted, thin things stouter, a fine pale edge. On vellum the ones in `game/ui/icon/` are used. After either: import once.
- **`UiLook`** draws them and holds the one Theme (`Button`, `Chip`, `Row`, `RowInk`, `Vellum`, `Well`, `Ink`, `Head`, `Small`).
- **`UiPanel`** is what every board extends: `build`, `enter(id)`, `leave`, `refresh` (something he carries changed), `step(dt)`. Buttons are real Controls with their words as `text`, so a test can press them.
- **No part has a `_process`:** `Main.step` calls `UI.tick(real)`. A draw happens only when something changed (`UI.dirty()`), save for what moves in the world and the small map.

## Who calls what

- To say something: `UI.toast(item, n)`, `note(words)`, `lack(cost)`, `quest(title, done)`, `keys(rows, s)`, `speech(who, line, more)`, `flash("hurt"|"white")`, `fade(callable, seconds, word)` (its callable is always called).
- Boards: `UI.open("bag"|"map"|"book"|"menu"|"title"|"end"|"ship"|"arena", id)`; `"bag"` with `"fire:" + id` is the cooking board, `UI.shut()`, `UI.is_open()`, `UI.shop(title, sub, rows)`. E shuts all of them but the menu, the start screen and the end; the map and the book also shut on their own key. The world stands still for the menu and the start screen only.
- The board of pieces belongs to `Builder` (`open_board`, `close_board`, `choose`); `UI` shows it while `Builder.is_open`.
- `UI.aimed(d)` is a movement of the mouse with his speed and turning set in; `UI.leave_for(deed)` darkens the picture and does a deed that ends this world (another save), after the frame.

## The parts

- **HUD:** health and strength, food at work under them, the bar of six, arrows, what E does at the thing itself with its price (`c`) or a small line (`sub`), marks over heads, a hurt beast's health,
  the bow's aim, the fish on the line (`Fish.gauge()`: the line sags while there is give in it, straight and red when it is about to part). No gathering prompt while a foe is after him within 6 m. Red at the edges only under a quarter of his health.
- **Where the prompt stands** (`Hud._place_for`): at the thing; never on him or on anybody else, but over or beside whoever is in the way, at most 230 units off; else low, over the bar of six. "Set it down" is always there.
  For 0.6 s after a talk, unless he steps away, E does nothing; "Mend the wall" and "Lay the roof" wait 1.8 s and are not offered while he looks at Arnor rather than at the place (`Play.what`).
- **Over somebody who moves the prompt goes with them, every frame** (Robin, 2026-12-28: "whenever theres an action bubble and the target is moving, the bubble glithches"): what E does is asked for only twelve times a second and the
  prompt stood still in between. A hint over what moves says whose it is (`who`: a person, a beast, a boat, he himself) and is moved with it. Whoever it stands over may be 3.3 m off before he loses them, not 2.6 (`Folk.had`). `bot=follow` measures it.
- **News:** what comes at one go (within 0.45 s) is one row of pictures and numbers. Of new things to make at most three are named, first what an open quest waits for; the rest are marked in the bag.
  What somebody calls after him is over when he is 5 m away.
- **Bags, himself and making** (`bag.gd`, `making.gd`, the rules in `src/satchels.gd`; Robin, 2026-12-29, after World of Warcraft: "You have a main bag like in wow. Opens on B and is shown on the bottom right. The top 6 row is your toolbar like
  before. You can have more bags in slots. These are equipped in the character panel"): **Tab** opens his bags, low at the right (his own, its top row the bar of six, and every bag he has hung on in a window of its own over and beside it),
  and the great board at the left: himself with what he wears, under him the panel for extra things (his neck, four pegs for bags), his numbers on a sheet beside him, and on the flap **Making** what can be made, with the
  bags in sight all the while (it opens there by itself at a bench, or when there is something new to make). A chest or a fire stands where he stood. Tab, E and Esc shut it; B shuts it and takes the mallet up (Robin, the same day: "i think B should be build. Bags can open with tab and the character panel").
  **A bag** is hung on with the right button or laid on a peg, taken off the same way when what is in it has room elsewhere ("Empty it first"), changed for a larger one in one move. What `S.slots` holds: his own 24 places, then each hung bag's in the order of
  the pegs (`S.bags`). Belt pouch 6 (leather 3, sinew 1, by hand), sailcloth sack 12 (at a loom), merchant's bag 18 (Estrid sells it): all mine. An older save has empty pegs.
  **The old way is kept** (Robin: "keep the original in case it doesnt work out"): settings, "The bag", "As before, at the left": himself and the bag at the left, the making or the chest at the right, the flaps Gear and Stats, the pegs on a narrow board.
  Where the glass is too narrow for all he has hung on, it is laid the new way all the same (`UiBag.cramped`).
  The middle is clear and never dimmed. **He goes about with it open** (`Main.roams`; Robin, 2026-12-28: "you should be able to move around while in the menu"): WASD, Shift, Space, C and X, no blows. The mouse, held and drawn beside the boards, turns the eye; the wheel brings it nearer.
  What stands at hand is looked at five times a second, so a bench he walks up to opens its recipes; a chest shuts when he is 2.6 m from it. Beasts leave him alone only while he stands still with it (mine).
  Q sorts what lies under the bar (or the chest), Z puts into the chest what it holds already, V fills up what he carries (Robin's keys from the 2D game).
  With the mouse: drag, or press and press; Shift sends, Ctrl takes half, the right button uses, 1 to 6 put it in the bar.
- **The crafting board** (`making.gd`, `src/crafting.gd`; Robin, 2026-12-28: "The crafting needs to be updated also, from the 2D version ... like crafting time, info about the items"): the list at the left, the thing chosen on vellum at the right: its
  picture, where and how long it is made, its line (`item.<it>`), **its numbers with those of what he has now of its kind beside them** (`facts.gd`; the 2D game's rule, no green +3), what it takes as have/need. **It takes time:** 1 s by hand,
  1.5 at a bench or loom; a press pays, the button turns into Cancel and fills; called off, or broken off by a blow, all of it comes back. **Shift makes five** in half the time (or as many as he has what it takes for: mine). By hand he goes about
  meanwhile, with the bag open or shut (then a ring by the bar of six shows it); at a bench it is off when he leaves its reach or shuts the board. What went in is in the save (`S.making`), so a game left in the middle loses nothing.
  **"Only what I can make now"** (Robin, the same day: "a filter to tick to only show what can be crafted ... so you dont see the workbench stuff"), kept in the settings. What belongs to a bench he does not stand at is never among what he makes by hand:
  it has its own heading, folded away. **The nail** in the card's corner pins a thing up: a slip under his health while he goes about, with what it takes and what he has of it (`slips.gd`; three at most, `S.slips`).
  `Play.make` still makes at once, for the tests.
- **Cards by the pointer** (`tip.gd`, `facts.gd`): a thing's line and numbers, asked for where the game uses them. **What is at work in him** (the meals under his health) says what it gives and how long is left when the pointer is on it (Robin, 2026-12-28).
- **How the Tab screen looks** (Robin, 2026-12-28: "The Bag and Character Panel needs updating so it looks better. It looks to plain and "AI" right now"; how, is mine): **he stands in a doorway of carved oak**, posts and arch one plait, behind him a fjord painted as in an old print;
  what he wears lies in sockets round him, an empty one has the outline of what goes there; on a shelf under his feet three numbers with signs (blow, off every blow, at a run; the pointer tells which). His numbers are on a vellum sheet nailed to the same board. **The bag is a sewn satchel**, across it a belt with
  brass rivets for the six at hand. **A chest** is seen from above, rooms with walls between and iron at the corners. The crafting and cooking boards are of the same oak with a rope cut along the rim. The other way tried, a woven red hanging and an open chest, was too loud beside the world.
  The arena, the map, the shop, the menu and the glass still have the older, plainer oak.
  The boards of the bags, each of its own stuff (leather, sailcloth, dark leather with brass), are cut by the same `carve.py`; the pictures of the bags are of models (`tools/sculpt/bags.py`).
- **More of the bag:**
  **Taking apart** (Robin, 2026-11-11): at a workbench, a made thing carried over to the vellum card.
- **Cooking** (E at a fire): the same board with the fire's dishes alone; `play.md`, "Cooking".
- **The building ground's board** (`ui/yard.gd`, on Esc there; Robin, 2026-12-29; `building.md`): the hour as chips, "Take it all away" (asked once), settings, the start screen, and Build, large. The start screen's list goes higher up when there is more to choose from.
- **The arena's board** (`arena.gd`, "The arena" on the start screen; Robin, 2026-12-28): who stands against him as pictures (left adds, right takes away, eight at most), sets, his weapons and clothes, how hard, how many strike at once, whether he
  can fall. `combat.md`, "Trying it".
  The weapons lie in heaps by kind (`UiArena.HEAPS`; a new one goes there too, else it lies in a heap of its own behind the rest); the pointer on one tells its numbers. One without a picture of its own shows that of the shape that stands in for it, with its name over it.
- **Map** (M, `chart.gd`, `map.gd`, `signs.gd`; made finer 2026-12-29 out of Robin's reports: "it can look much finer", and it opened far too slowly): the land's own heights are drawn once into sheets on the graphics card (`sheet`, `ground`, `offing`,
  and `relief`: how the light falls from the north-west over small slopes and wide ones), then painted each frame by `ui/shader/map.gdshader`: meadows in washes with the dried edge of the brush, a dark floor under the woods, fells hatched down the slope,
  a sea that goes from green shallows to deep blue, with pen-drawn waves and the engraver's lines along the coast. Fog in squares of 10 m, in the save as text; an island's high place opens that island whole (`reveal`, `world.md`). Wheel, drag, right button sets or takes a mark of ten kinds.
  **It stands whole in the first frame, on every opening** (Robin): nothing is uncovered anew any more; `bot=map_open` steps through three openings frame by frame and wants it so.
  **Every tree stands where it stands in the world** (`UiChart.marks`): in five steps, `FEW`, the farther off one looks the fewer; houses, churches, a keep and towers grow a little as one comes nearer; a town's walls (`walls`, `wall.gdshader`) run as its own pieces run.
  **In the open sea** serpent, whale, porpoises and a tusked fish are drawn (`beasts`), only where he has seen the sea and never near a shore: ornament, no hint of anything (mine). **Round the paper** goes the World Serpent with his tail in his mouth (`_paint_edge`, mine).
  Islands are named in red-brown capitals, villages in dark ink. Its pictures are drawn by `node tools/ui/chart.js` (`glyphs`, `deeps`, `wyrm`, `wyrm_head`, `chart.json`).
  **The signs** (Robin, 2026-12-29: "those icons on the map needs updating too, to fit the art") are of the same hand and out of the same script (`tools/ui/marks.js`): the places, his own ten marks, the raven, the quests' ! and ? and the boss with their number.
  **Who asks** (`UiChart.asking`, `UiSigns`; Robin, the same day: "The map shouldnt me cluttered"): ! and, for a quest that is done, ?. Under 2.2 units a metre a village has one of each over its sign for all its people, nearer each stands where the person is; none is pushed to the paper's edge. The pointer
  on one says who it is. **What he was told of or saw from a high place** and has not come to is a raven (`sign_news`, mine; it was a red "?"), with its words under the pointer.
  **The seasons:** winter's paper is snowed, the sea ice, trees bare or snowed; in autumn the leaf trees are yellow. No snow lies on the tops of the south.
  Pictures of it anywhere: `W=3440 H=1440 sh tools/run.sh bot=map_looks views="isle:0,0,3.4;all:470,-45,0.1" out=C:/folder [season=winter] [water=south] [some=1] [cave=1] [realm=1] [price=1]`. It costs the card about 2 ms while it is open; the small map nothing one can measure.
- **All the waters** (`realm.gd`, drawn out past the edge): each water small, in the same paint, on the same paper.
- **Under the mountain** (`Cave.inside()`): both maps show the cave's own ways as far as he has walked and seen them, the rest dark rock, and no mark but the way out; no marks of his own are set there.
  Kept in the save behind the map's own text (`Play.S.fog`, after a `|`). The floor comes from `Cave.chart()`.
- **Minimap** (`mini.gd`): the same paint. It turns with him or stands still with north up (Robin, 2026-12-28: "an options in Options to choose if the minimap turns or is static"): the settings have a page of their own for it, **Minimap**
  (as one row among the picture's he did not find it). **Nearer and farther** in five steps, kept in the settings (`UI.choices.near`): the keys + and - as his keyboard prints them (on a Swedish one they are not where an English one has them) and those of the
  number pad, Alt with the wheel (not while he builds: there it is the piece's), and with the pointer free the wheel over the map and the two studs on its rim. The keys and studs are mine; what was there before could not be pressed, for the open board lay over it.
  Round it the wind's vane, the year, the hour. **Of quests only those he tracks** (Robin, 2026-12-29): the ground of each, or its number at the rim pointing there (the nearest of its grounds; two the same way stand beside each other). Beasts as dots with the Keen eye.
- **Tracked quests** (Robin, 2026-12-29: "an option to track a quest. The tracked quest should show as a text on the screens side (like in wow) so you can see progress"): `S.track`, at most five (mine), the newest first; that place is their number everywhere. **A quest just taken is tracked by itself, in front** (Robin, the night of 2026-12-29: "The latest quest you pick up should become active"; `Quests.taken`); several at once, the story's own is in front; with five the one that has stood there longest gives way. What he lets go of stays let go, also when the game is opened again.
  *At the side* (`tracker.gd`): under the small map each with its number, its name and what it asks with the count (the story's in words), "Go and tell Gorm" when it is done; a line lights up when it has moved on. Gone while a board is open.
  *On both maps* (`areas.gd`): the ground it leads to in a wash of gold inside a pen's line, broken where he has not been, the number in the middle, ? there when it is done. The pointer on it brightens it and a card tells what the quest is, what it needs and whom it is for.
- **Where a quest leads** (`whither.gd`, `Whither.areas(id)`: [{x, z, r, known, ready}]): `LEADS` says it for every quest of the story, step by step. A small one: whoever asked once it is done; the place that is to be found (`Tasks.lies`); else the ground where the thing is had (`HAD`: where that beast lives,
  where that plant grows), of all such the nearest to whoever asked, kept as long as anything is left there; the north's wolves have no den and hunt by night, so a wide stretch of the pack's island. Wood, stone, fish and what is made have none, and the log says "No place of its own". H has a hint for the one in front, else the story's (`S.follow`). `bot=track`.
- **The pointer:** `UI.at` (where, in units), `UI.pointing()` (it is a pointer, not his eye), `UI.shift`. Read these and never the mouse itself, so that a test can point.
- **Portraits:** `game/ui/portrait/<name>.png`, small letters, the last word of the name (`aslak.png`, `hallveig.png`, `gamli.png`, `jorunn.png`, `eadric.png`), made by `tools/art/portraits/make.py` (`models.md`, Portraits); import once and they show in the talk and in the book.
- **Book** (L, `book.gd`): with no quest open it opens on the newest page; people, places, beasts. Its thumb **Runes** (once he has one) opens the runes' board.
- **The runes' board** (`runes.gd`, 2026-12-29; what is on it: `docs/state/runes.md`): from his altar, from the third flap of the Tab screen, from the book, and from the arena to try any of them. A picture stone with himself in its
  doorway and his eight places round him, a sheet of vellum beside it. Its art is made by `python tools/ui/runeart.py` (`bildstone`, `stone_1..3`, `runes.json`) and `tools/ui/signs.py` (the signs); the small moving drawings are
  drawn in code (`rune_tales.gd`, one function for each). **The stones beside the toolbar** (`charge.gd`) fill with the blood he draws. The book's old pictures `rune_<id>.png` are used by nothing any more.
- **The quest log**, its first part (`log.gd`; Robin, 2026-12-28: "The questlog needs to lock better. Maybe something similar to classic world of warcraft"): at the left the quests under the place each belongs to, what nobody asked of him under "My own", the done ones under
  "Done"; each heading folds at a press; a small quest shows its count or "ready" at the end of its line, a tracked one its number. At the right the page: title, who and where, his face if there is one, what was said, **What is asked** (a small quest with a count, "Boars hunted 1/3";
  the story's in words with a box to tick, `goal.<condition>` in `game/text/ui.json`, never a number), the hints asked for, **What you get** with pictures. Buttons: A hint, **Track** (or Shift and a press on its line), Show on the map (opens the map with him and the place both in the picture, tracked or not), Give up (small ones only; it asks once more).
  A small quest's page comes from `Quests.page(id)` (`tasks.gd`), the story's is made in the log out of `quests.json`. What somebody waits for tells how far it has come beside what he picks up
  ("+2 Wood 7 of 20", `Tasks.asked`), so that only a hunt's steps and the last of a gathering are told in a line of their own (mine).
- **Menu and start screen** (`menu.gd`, `title.gd`, `settings.gd`): three places, a name, a start from each chapter (Robin, 2026-11-14), old and new sounds and songs as chips, mouse, eye, size, keys. **Drawn** (`pace.gd`): By itself, Finest, Quicker, Quickest. By itself the picture is
  drawn at 0.87, 0.77 or 0.67 of its size and sharpened up again when the card cannot keep 74 a second, taken back when that saves nothing, and finer again when there is room. The boards are always drawn whole.
- **A rim of light** (`glow.gd`; Robin, 2026-12-28: "a faint glow around the edges of interactable objects when next to them, like berries, work bench"): round bushes, loose stones and all else he gathers by hand, benches,
  chests, beds, looms, the butcher's table, fires, doors, his boat and what lies thrown down; seven at most. Full round the one E would take, half round the rest within reach; warm, thin, outside the thing's own outline only.
  Off in talk, in a fight, while building, swimming or aboard. It is the thing's own shape three times over with a stencil (`thing.gdshaderinc`, `GLOW`).
- **Board of pieces** (`build.gd`, `pieces.gd`): all he can build at once, in groups; the pictures are the pieces' own shapes, set up before an eye of their own once and inked (`UiPieces.sheet` and `stand`, for any shape).
- **The yard's board** (E at the slip or the pier's yard, `ship.gd`; `docs/state/boats.md`): at the right, all choices at once as tiles: the ships drawn from their own measures, cloth, patterns in her own colours, tar, trim, shields, stem heads, fittings with their price under them, her name with a die beside it, what she takes of what he has, and his other ships as chips. The pointer over a tile shows it on her, a press keeps it; held beside the board it turns the eye round her, the wheel comes nearer.
  What Old Aslak has not taught is faint, can be seen on her but not kept. A row with no say is gone and those under it move up. The eye goes out to her over the water (`View.shows`), her sail comes down and is braced towards it;
  held beside the board the pointer goes round her, the wheel nearer. From over 160 m off: "She lies by another shore".

## Trying it

- `L=900 W=3440 H=1440 sh tools/run.sh bot=ui_test pic=1 only=bag,map out=C:/folder` presses and looks (`hud bag craft chest shop menu title map mini book build ship keen apart reel cave fog time prompt after`); `time` measures. `bot=ui_begin` goes from the start screen into a new game and back.
- A run by script never reads or writes his saves or settings (`quiet`): `UI.save_settings`, `Snd.save_settings`, `Play.keep`, the belt.
- **Not tested:** the pointer being caught and let go with a real mouse and Alt+Tab (a test must not take Robin's mouse), full screen, a controller (there is none). The sounds were chosen by name, not heard.
