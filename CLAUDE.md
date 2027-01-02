# Skargard in 3D: a Viking survival game

A 3D survival, crafting and raiding game set in Viking-age Scandinavia. It grew out of the 2D game in `C:\dev\SG\Game Developer`
and has been its own project since 2026-12-27.

**This file is the source of truth for the direction and says how things stand now.** It holds what is true, Robin's decisions and
the rules for working. The story of a change goes in its commit message, long write-ups in `docs/`; when something here changes,
change it here (no dated paragraph appended below an old one). Marks: a decision of Robin's says **(Robin, date)**; a choice of mine
says **mine**, so Robin can judge it. Before reworking something old, search `docs/notes-archive.md` (the full record with Robin's
words until 2026-10-16) and `docs/state-2d/claude-2d.md` (this file as it stood in the 2D project on 2026-12-27, word for word).

## The project now

- **The game is made in Godot 4.8** (Robin, 2026-12-28, after the small piece: "Lets continue with Godot"). **All of chapters 0 and 1 stand in it** (Robin asked for it 2026-12-28): Built, played by script and looked at in pictures, nothing Checked. `docs/task-list.md` is their whole list. **Chapter 2 is built since 2026-12-29** (Robin asked for all of it that day):
the south with its great city, the north with Skuggaby and the trolls, raids, runes and rite anew, armour, ships; `docs/chapter-2-list.md` says how each part stands.
- **The browser 3D version gets no more work.** It stays as the measure for the look, the feel and the numbers until Godot has passed it.
- **The repository:** https://github.com/RoppenCato/survival-game-3D (Robin, 2026-12-27), public.
- **Everything planned for the 2D game is planned for this one** (Robin, 2026-12-27: "i still want everything i had plans for there,
  like the chapters, systems etc"). **This project is the design's main home from now on**; new decisions are written here.
- **The 2D game is kept as it is** (Robin, 2026-12-27: "For now we keep both 2D and 3D, but leave the 2D where it was"), for if Robin
  returns to it. Nothing here changes it.
- **Baldr is Robin's one template for all games** (Robin, 2026-12-29; `C:\dev\Baldr`, the real folder `C:\dev\2D game template`, public on GitHub): what is learnt here and holds for any game goes into it, `lessons/` or `craft/`, nothing private.
  Its Godot starter began as this game's hero, eye, fighting, land and interface.
- **The browser 3D version** (branch `3d-island` there, `dist/island3d.html`, a double click) has chapters 0 and 1, a combat arena,
  trolls, the cave, weather and sky. It is the measure for the look and the feel; `reference/browser3d/README.md` describes it.

| Folder | What |
| --- | --- |
| `game/` | The Godot project |
| `engine/` | The Godot program itself, not committed |
| `tools/` | Scripts that make data, models and checks |
| `assets/` | What the game is made from; `assets/lore/` is Alistair, LD's delivery |
| `docs/` | The design: chapters, checklists, decisions, plans, ideas |
| `docs/state-2d/` | **How each system of the 2D game works, with its rules and numbers.** Read the system's file before building it here |
| `reference/` | The code of the 2D game and the browser 3D game, for looking up only (`reference/README.md`) |

## Commands and how it is built

- **`Play.bat`** starts the game full screen (Robin). `engine/` holds Godot 4.8 (not in git: `Godot_v4.8-stable_win64.exe` and its
  `_console` twin, from godotengine.org); without it nothing runs.
- **`game/`** is the Godot project: one scene (`main.tscn`), everything else made in code. `game/src/main.gd` sets it up and calls every part in turn once a
  frame (`step`); no part has a `_process` of its own. **One module of the browser version is one script**, with its functions in snake_case; the table of who is who
  is in `docs/building-in-godot.md`, and how each system stands in `docs/state/`. The main ones: `play.gd` (the bag, making, the chain, the save, what E does), `ch1.gd`,
  `quests.gd`, `gather.gd` (trees, stones, looting), `fight.gd` with `foe.gd`, `foes.gd`, `beasts.gd`, `hero.gd` with `fig.gd`, `body.gd`, `strokes.gd`, `man.gd`, `paws.gd`,
  `build.gd` with `builder.gd`, `village.gd`, `folk.gd`, `cave.gd`, `boat.gd`, `ship.gd`, `ui.gd` with `src/ui/`, `things.gd`, `land.gd`, `sea.gd`, `sky.gd`, `weather.gd`, `snd.gd`,
  `view.gd` the eye, `ink.gd` the drawn line; newer: `arms.gd` (the weapons of our own and their numbers), `tasks.gd` (the small quests), `crafting.gd`, `blows.gd` (leaps and throws), `cave_dress.gd` and `cave_small.gd` (what lies and lives in the cave), `fit.gd` (pieces cut to the room there is), `cooking.gd`, `pace.gd` (drawn coarser when the card is busy), `ui/arena.gd`, `runes.gd`, `lying.gd` (what the bag had no room for), `ice.gd` and `frost.gd` (the winter ice, and him on it), `deep.gd` (the great shadows), `wild.gd`, `fall.gd` (bodies falling), `borne.gd` (the beast on his shoulders), `supper.gd` (the meal with Arnor), `cap.gd` (the cloud round the mountain), `cave_deep.gd` (the bridge, the black water, what draws back), `skerry.gd` and `rowers.gd` (what he meets at sea), `dust.gd`, `lights.gd`, `glow.gd` (the rim of light round what he can use).
  **Of chapter 2:** `waters.gd` (which water stands; each has its files in `game/data/<water>/`), `spots.gd` (where the parts of home water lie and what they are called), `worlds.gd` (which world a new game has) and `crossing.gd` (the way between them), `ch2.gd` (the thread of the chapter and what its people say), `keeps.gd` (what its quests leave him with), `starts.gd` (a start in each chapter),
  `grounds.gd` (the building ground, the raids' ground), `rite.gd` with `bolt.gd`, `runes.gd` with `rune_combat.gd`, `rune_utility.gd`, `rune_gathering.gd`, `rune_cairn.gd` and `ui/rune_flap.gd`, `raid.gd` with `raid_*.gd`, `melee.gd`, `hook.gd` and `ui/sides.gd`, `ways_in.gd` and `wits.gd`, `hird.gd`, `fellow.gd`, `fellow_wall.gd` and `hird_home.gd` with `home_*.gd` (his fellows, and what they do at his home), `trade.gd`, `smithy.gd`, `goods.gd`, `garb.gd`,
  `trolls.gd` with `troll_*.gd`, `stair.gd` and `neighbour.gd` (under Skuggaby), `aurora.gd`, `watch.gd` (the city by night), `greats.gd` and `crossbow.gd`, `swords.gd` (the sword's slow, heavy cuts), `sorts.gd` (what one tile holds, and the wheel), `rows.gd` with `ui/arrows.gd` (a row built on along its arrows), `offered.gd` (the beast left on the altar), `report.gd` (Robin's reports, N), `quarry.gd` (stone under the pick), `pets.gd`, `critters.gd` and `cave_vermin.gd` (the small life), `tops.gd` (what one can stand on), `bed.gd` (what a piece can lie on), `bedclothes.gd` (what lies over whoever sleeps), `points.gd` (snapping points), `joinery.gd` (pieces laid out for their width), `looks.gd` (a wall's looks), `their_ground.gd` (the ground a village uses), `perch.gd` (standing on narrow tops, the pull-up), `satchels.gd` (the bags hung on him), `butchery.gd` (cut up at the table, and where it fell), `feats.gd` with `ui/feat.gd`, `ui/lore.gd` and `ui/plates.gd` (achievements, the book's pages and pictures), `belt_lamp.gd`, `kin.gd`, `digest.gd`, `crawler.gd`, `whither.gd` (where a quest leads), `stray.gd` (the axe that comes back), `meals.gd` (food and drink), `his_wall.gd` (Arnor at his wall), `quest_tree.gd` (what follows what, and how many call), `crafts.gd` with `crafts_yard.gd`, `butcher.gd` and `ui/craft.gd` (his craftsmen), `rest.gd` (a bed's three choices), `rested.gd` (Rested, and what by the bed makes it last), `aslaks_store.gd` with `ui/store.gd` and `aslaks_yard.gd` (Old Aslak's store and his yard), `heights.gd` and `sights.gd` (the high place of every island and what is seen from it), `back.gd` (his spine as he goes), `camp.gd` (what he may build before the blót), `timbers.gd` (round posts and beams), `skirts.gd` (panels under a floor), `eaves.gd` (a roof leans out), `dress.gd` (what a wall has round it, and pushed out or in), `faces.gd` (what stands and hangs on a wall), `shades.gd` (the colours of what he builds), `decor.gd` (the decorations), `moved.gd` (G takes a thing up and sets it down), `masonry.gd` (what he builds in stone), `footing.gd` (the stone footing in the same courses), `log_walls.gd` (logs that go on over the joints, and what clasps their ends), `gate.gd`, `opening.gd` (a window or a door takes on its wall), `askew.gd` (walls that do not meet square, round towers), `treads.gd` (stairs), `hearths.gd` (what a fire brings with it: smoke hole, lit windows), `flues.gd` (its chimney, where no ridge is near over it), `trodden.gd` (worn ground round a house), `shipyard.gd`, `keels.gd` (the ships there are), `fleet.gd`, `forge.gd` (a smith's hearth: its glow and its smoke hole), `why.gd` (why a piece cannot stand there, in a line), `hull.gd`, `vessel.gd`, `fish.gd` with `fishes.gd`, `shoals.gd`, `angler.gd`, `fisher.gd` and `ui/caught.gd` (fishing), `gamli.gd`, `gudrun.gd` and `company.gd` (his lesson, the old pike, the two on one bench), `footwork.gd` (his steps as he sets off, stops and turns; only what is drawn), `errand.gd` with `acts.gd`, `uses.gd`, `offers.gd`, `fair.gd` (who comes over to a town's market), `murmurs.gd` and `traces.gd` (what people are about, as plain data, and what they say in passing), `doings.gd`, `doings_of.gd`, `doings_more.gd` (what their bodies do), `wayside.gd` with `wayside_*.gd` (who is met in the wild), `glide.gd` (whoever is far off moves in every frame), `ui/names.gd` (the name over whom he looks at). The shaders in `game/shaders/` do their own light. Yaw everywhere: he looks along (sin, cos). Words are in `game/text/`.
- **`game/data/` is made, never edited:** the island, models, movements and sounds are taken out of the browser version by
  `tools/export/` (`world.js`, `figs.js` run in its page through `page.js`, then `pack.js`; `build.js` lays the page open first). Then `python tools/shapes.py`, which lays our own
  models (`assets/models/shapes/`) over them again: without it the old ones come back.
- **The land is ours to shape since 2026-12-28, but the first world stays as it is** (Robin, 2027-01-01): made anew it no longer comes out quite the same, so the script asks for `FIRST=yes`. `sh tools/world/world.sh` (half a minute) makes home water out of `assets/world/` (the source of every island) with the starter island (`tools/world/start.py`), rivers from their spring to the sea (`rivers.py`), ponds, paths and loose stones (`tidy.py`)
  and the mountain (`mountain.py`) made anew, and sets every thing on its ground; it belongs after `pack.js` or `pack_home.js`. `sh tools/world/cave.sh` carves the cave out of `assets/world/cave.json`. How: `docs/state/world.md`.
  **The south:** `sh tools/world/water.sh south`, never `south.py` alone (the brooks run dry); the north is not made again. **The villages' houses** are built with his own building pieces, by rule, and baked: `sh tools/world/homes.sh` (names after it: only those). `tools/world/keep.py` says whether every number in an older save still means the same thing.
- **A new world:** `python tools/world/new.py <number>` makes a whole water with villages (`grow.py`), a town (`grow_town.py`) and a castle (`grow_castle.py`), each out of a number; `sh tools/run.sh water=new<number> go=1` walks in it. Not in git. `docs/state/waters.md`, "A new world".
- **A new shader of kind `.glsl` or a new `class_name`:** `engine/Godot_v4.8-stable_win64_console.exe --path game --headless --import` once;
  it also names every script error in the project.
- **Looking and testing** (`game/src/shot.gd`, all through `sh tools/run.sh ...`; tests are silent by themselves):
  `looks="a:x,y,z,yaw,pitch" out=C:/dir clock=11` pictures; `GODOT="--fixed-fps 60" ... play="tp 60,4,-1.4; foe 3 close; win; snap a" out=C:/dir`
  a played piece at an even pace (the commands are in `act()`; `strip name 10,4` a sheet of pictures); `W=3440 H=1440 ... hands=1` plays with
  the real keyboard and mouse events in real time and tells of every slow frame; `fps=1`; `cost=62,4` what each part costs the card, `prof=62,4` the processor.
- **The game plays itself through** (`game/tests/`, `docs/state/testing.md`): `sh tools/play.sh play0 shore,house,boar C:/folder` a few parts, `sh tools/playall.sh C:/folder` both chapters, `sh tools/qaall.sh C:/folder` the longer tests; `sh tools/play.sh saved all C:/folder` what a save keeps.
  A run by script never touches the player's own saves or settings (`quiet=1`); an error in a script counts as a fault. **Chapter 2:** `sh tools/play.sh play2 over|market|inn|errands|north|hill|cairn C:/folder` (sails over, lands, walks and speaks by the keys). The longer ones: `qa_whole`, `qa_winter`, `qa_sea`, `qa_build`, `qa_rite`, `qa_mid`, `qa_round`, `qa_odd`, `qa_chain`.
  **A trailer** (Robin, 2026-12-30): the shots are `game/tests/film*.gd`, filmed frame by frame with `sh tools/film/shot.sh`, cut to the raid's music by `python tools/film/cut.py <folder> tools/film/trailer.json out.mp4`; afterwards `sh tools/film/done.sh`.
  Looking at one person, place or room: `bot=eyes at="a:12:@Gorm/fork:0.9"`; things that hang in the air: `bot=footing`.
  `sh tools/both.sh` the same eye in both versions. `sh tools/looks.sh home|city|castle|country|raids|north C:/folder` the same views of a place every time, for before and after.
- **Frame time on Robin's computer at 3440 by 1440, the card free (2027-01-01, with everybody who lives in the villages now; `bot=frames`, `bot=raid_frames`), pictures a second:** home's villages 97 to 127, in storm, mist, night and winter 118 to 125; the steading 97; his own village of an evening 118;
  the thick woods 75 to 118 (the north's thickest 65, the slowest place there is); the great city 105 to 153, its market at eleven 103 to 112; Skuggaby 118 to 123; a made world (seed 10) as home: its villages 100 to 150, its thickest spruce wood 70; the raid on Vesterborg with twelve fellows 103 to 113 in the fight (76 to 83 on 2026-12-29). Our own code 2 to 5 ms.
  Longer single frames: in the first half second after he is set down in a new place (a raid's ground up to 0.2 s). The card spends it on the trees: the one or two spruces within 6 m of the eye 1.8 ms, shadows 2 to 2.6, smoothing 1.9, grass 2; how far the full shape of a tree reaches (28 to 40 m, `things.gd`) costs next to nothing.
  Shapes melt into each other (`sh tools/pops.sh` counts what still jumps).
- **Godot's own traps met so far:** a material that writes no depth is drawn among the see-through ones, in the order of `render_priority`; a mesh
  made anew each frame (`ImmediateMesh`) drew wrong, so the blade's sweep is one fixed strip moved by its shader; `physics_interpolation` is off
  for all but the trunks.

- **Robin's reports (Robin, 2026-12-29): N in the game records what he says**, with pictures, the place and the save; Whisper writes it out on this computer. When Robin says **"read my reports"**: `python tools/reports.py`, a bullet list by topic with what I am unsure I heard right, mend, then `mark <id> mended "answer"`; **once the mending is in the game on `main` they are taken out of the folder** (Robin, 2026-12-29: "when the reports are fixed you can remove them from the folder"): `python tools/reports.py clear` puts the mended ones, and only those, in the Recycle Bin. First Robin's words and what was done go into `docs/`.
  `reports/` is private and never committed. `docs/state/reports.md`. **Robin speaks them in English from now on** (Robin, 2026-12-29). What came of the first thirteen, with Robin's words: `docs/list-2026-12-29.md`.
- **When Robin plays World of Warcraft beside it the card is shared** and this game gets 25 to 40 frames a second (measured 2026-12-28; its own code takes 2 to 3 ms, 6 at the most). `pace.gd` then draws the picture somewhat
  coarser by itself (settings, "Drawn"). Measure frame time only with the card free, and run tests gently meanwhile (`N=2 W=480 H=270 nice -n 10`).

## Working with Robin

- **The lists (Robin, 2026-11-10), all four kept current:** `docs/next-up.md` is the one page for "what's next"; `docs/decisions.md`
  every choice waiting for Robin, numbered, with my recommendation; each chapter's checklist (`docs/chapter-0-checklist.md`,
  `docs/chapter-1-checklist.md`); `docs/idea-bank.md` undecided ideas only. An answer leaves the decisions list.
- **Nine parts are worked on first, with Robin, and then Robin goes through the chapters by hand** (Robin, 2027-01-02): fighting, gathering, the quest windows and map marks, some quests for fun, the timing of seasons and blót, the hero's and people's movements, the talk window, the book. `docs/work-first.md` has the words; the checklists mark what waits for which.
- **Proposals waiting for Robin** say so at their top: `world-shape.md`, `build-plan-waters.md`, `raid-build-plan.md`,
  `settlements-plan.md`, `interiors-plan.md`, `combat-crowd.md`, `building-review.md`, `glimpses-chapter0.md`, `release-and-coop.md`, `pet.md`, `runes-rework.md`,
  `ice.md`, `chapter-1-goals.md`, `chapter-1-balance.md`, `inland-water.md`, `big-island-run.md`, `reasons-to-play.md`. Finished business is in
  `docs/archive/`. A cleanup follows `.claude/skills/cleanup` (Robin, 2026-10-26).
- **Keep going without asking** (Robin, 2026-10-23): several things agreed are all built, tested and reported once. Commit finished
  work, and push at once when there is a repository (Robin, 2026-10-22). Ask only for a real decision, and before anything
  destructive or unusual. Never force-push.
- **No videos unless Robin asks** (2026-12-27); a short report and at most a few pictures.
- **Big systems as a ladder** (Robin): the smallest case first, its faults fixed, then the next size, each rung with a way to try it.
- **Show an unplanned effect that looks good before removing it** (Robin, 2026-10-12: the cliff shelves).
- **Judge at Robin's size:** a 34 inch ultrawide, 3440 by 1440, RTX 5070 Ti, 240 Hz. Look at full-size crops, never small tiles.
- **Test with the sound off:** Robin hears what I run and cannot silence it.
- **No Godot window in Robin's way** (Robin, 2026-12-28: "keep it minimized so it doesnt block my view"): always through `tools/run.sh`, which puts it out of sight (`game/src/aside.gd`; a minimized one is not drawn); `SEE=1` only when Robin is to see it.
- **Robin has played little of the systems:** their numbers are first settings, measured by scripts, not felt. Say what was not verified.
- **Private:** Robin's name, email, projects and saves never go to an outside service. Mixamo and other sites: Robin signs in; never
  sign in, accept terms or change account settings. **Mixamo's movements may be used** (Robin, 2026-12-29).
- **References are for how a thing feels or works** (Valheim, World of Warcraft): the art, names and look are our own.
- **The menus, the map and the minimap follow the 2D game's**, which Robin likes (2026-12-28: "those are good", "are great"), and are made better.
- **The Tab screen has its boards at the sides, as in the 2D game, and he walks about while it is open** (Robin, 2026-12-28).
- Editor and test menus show their choices at once, as chips and tiles in sections, never rows to step through (Robin, 2026-11-15).

### Who does what (Robin, 2026-12-28: "Split up your work in different agents ... Give them classic Canadian male names")

I am **Angus, GD** (the Game Developer, and the one who puts everything together). This game has its own studios now. **Each director has a
chat of their own beside this one** (Robin, 2026-12-28); `studios/README.md` says how we work beside each other, each brief what is whose. The testers are helpers, not chats. We always write name and tag.

| Who | Folder | Owns |
| --- | --- | --- |
| **Murray, AD** (Art Director) | `studios/art/` | models, movements, the look of things; Blender; `assets/models/` |
| **Doug, SD** (Sound Director) | `studios/sound/` | effects, places, music; `game/src/snd.gd`, `game/sounds/` |
| **Lorne, LD** (Lore Director) | `studios/lore/` | quests, hints, what people say; `game/text/` |
| **Terry, QA and Wayne, QA** | `docs/testing/` | playing it, looking at it, faults |

- **How several work at once:** each has a git worktree of its own under `.claude/worktrees/` and files nobody else edits; `sh tools/land.sh`
  brings committed work onto the shared branch `trunk` once every script parses; I bring `trunk` to `main` and push with `sh tools/bring.sh` (commit first; nobody ever moves `trunk` by hand). `docs/building-in-godot.md` has the rules.
- The 2D game's studios (Clive, GD; Colin, AD; Alistair, LD; Derek, SD, under `C:\dev\SG`) stay with the 2D game. What they made is ours to copy;
  nothing in their folders is changed.
- **Copy a drop as the whole folder.** No session can hear: a new sound starts from a reference Robin likes, measured, and Robin
  chooses by ear.
- **The lore is the Lore Director's** (agreement approved by Robin, 2026-10-16: `docs/integration.md` in Alistair, LD's folder; the canon made there holds here): names, people, families, what
  creatures are, beliefs, and the words people say. **The lore says what people believe; the game decides what is true. The lore is
  story, people and beliefs; play is mine** (Robin, 2026-10-17). Interface words are mine.
- **Lore and dialogue need no wait for Robin** (Robin, 2026-10-31: "Its better to have something and that i change it later"): they
  come as `in-game` or canon; `canon` means Robin's own decision. Lines come keyed by situation with slots (`{name}`, `{place}`,
  `{lack}`, `{dead}`), under 130 characters. A name or line needed before the lore has one is a placeholder marked `LORE?` and a
  message to Lorne, LD. Rumours have `tier` (whisper, lead, truth: never a truth before the thing is
  seen), `heard`, `when`, `about`; how they surface is mine and not built.

## Chapters

**One chapter at a time** (Robin, 2026-10-20); `docs/chapters.md` is read first when choosing what to do.

- **Chapters are stages of progression, a word for us only, never announced in the game**, which is one open world; and bands of
  islands (Robin, 2026-10-26): **0** the starter island, **1** the islands round it with the big island and its first village, **2** the next band (south:
  roads, towns, a Jarl's high seat, the first raids; north: cold, caves, trolls, Skuggaby; east and west saved). Under each: what the
  player sees, makes and holds, starts, is taught, anything special, and glimpses.
- **Finished when Robin is happy** with its content and six areas: models and art; combat and gathering; menus and crafting; the
  interface; music, sound and effects; the day and night. What belongs to another chapter is moved there. The basics are done before
  new things (`docs/chapter-checks.md`, 2026-10-30): a checklist of items, To fix, Built, Checked (Robin's yes) or Open; **a change moves an item back to
  Built, a Done chapter that changes is Not done, and only checked features reach an alpha.**
- **A start from each chapter on the start screen** (Robin, 2026-11-14).
- One engine and one set of numbers throughout; raiding and combat get the most work (Robin, 2026-10-13).

## The game design, as decided

### What it is

- **What makes it different:** raiding, exploring and expanding; several ways to progress, not boss kills as in Valheim. Big events, not a boss ladder.
- **Nothing of the old setting** (before 2026-10-04) may come back (Robin, 2026-10-09): no pixel hero, eyewear, robots or Guardian boss.
- **Tone:** real Viking-age Scandinavia, not a copy of Valheim: things that existed (well sweeps, storehouses on posts, boathouses,
  fish weirs, bee skeps, charcoal pits) and real animals in true proportions. Environment objects come in three groups: found in
  nature, left by people, built by Vikings.
- **The realm is Skargard** (Robin, 2026-10-16), a part of Midgard, the map's title. **A god who appears comes in disguise, is never
  named as that god (the Wanderer is never called Odin), is never a boss and is gone by morning; folk may name the gods in talk and
  in the Lore Book** (Robin, 2026-10-23). Odin forged the last ring; **it is not called the dragon ring** (Robin, 2026-10-19: "dragon"
  is not Viking; "Odin's ring" until Alistair, LD names it, `LORE?`). Dragon-head stems and the carved post stay: historical, the *dreki*.

### The rules of play

- **Reward, don't punish** (Robin): the unprepared state is the weak baseline, preparation gives buffs. No meters that drain and
  hurt, no repair chores, nothing that cuts stamina, no wetness. Rested comes from a warm, furnished home (`rested.gd`).
- **Food and drink are two buffs** (Robin, 2026-12-30: "The food shouldnt stack, it should use the buff of the latest food you eat"; "Better meat = More hp. Better drink = More stamina"): one meal and one drink at a time; richer dishes add one small thing more (health
  won back, breath sooner, 3% on a run, 6% on a leap), "VERY BALANCED"; without either he is weaker ("it should be hard to survive without eating and drinking"; 60 health and 80 breath, mine, since 2027-01-01); 1 health in 5 seconds comes back in the wild, more by a fire when nothing hunts him; a roast takes 4 berries and 1 meat, every dish one piece of meat; **a boar cut up at a table gives 4 leather, 4 meat, 2 sinew, half of it where it fell, and a piece of leather gear costs 4 leather, about one kill** (Robin, the same day);
  **an island's pots teach one dish and a quest there one more, never more** (Robin, the same night); over the fire food and drink stand apart, by name. A leap costs breath (Robin, the same day). `docs/state/meals.md`.
- **No limit on how many quests are open, but few show up at a time** (Robin, 2027-01-01: "Remove limit on open quests at all. Just try to limit how many quests show up at a time"; it replaces "at most three", how few is mine: two at the most call in a village at once). **They hang in a tree** (Robin, 2026-12-30: "make like a "tree" of quests that cover what we want the player to experience in each chapter"): taken on and asked together, the small ones among them; one follows on another where it is natural; what leads off
  an island comes when that island's are done. `docs/state/quests.md`, "The tree".
- **No stream of random quests** (Robin, 2027-01-01: "Cause then you create this loop of feeling like you have to do them even if you dont want to. Its probably better to create incentives to work against in various ways. Achievements is one of those good systems"): what is new shows itself, tempts or answers what he did, and does not ask (mine). Ideas, waiting for Robin: `docs/reasons-to-play.md`.
- **His home, and craftsmen among the hird, are what he works toward** (Robin, 2027-01-01, the evening; `docs/reasons-to-play.md` has the words; Rested, the butcher and the smith are built, the rest waits): **Rested** from a bed under a roof by a fire, longer for each category of decoration in the room, one of each counting, and it gives faster recovery; balanced with food so that without either "you are at a disadvantage (but not helpless) and if you are buffed its a normal challenge (but not easy)". **No professions of his own: hirdmen with a craft**, each with a station and "their own chest by their station"; a butcher he brings a beast to, who gives "a lot more material than normal (but take like a whole day?)", and whose quests "expand their abilities and your base" (better tables, knives, ways to prepare meat, recipes); the smith and the "boat guy" the same way; butcher and smith first; met out in the world, how they are recruited is open. **A hirdman's quests have a row of their own in the tracker, one at a time from each.** Robin, the next message: "You can recruit a butcher for me automatically same time with Arnor for now, so we can try things". How it is built (Styr, `LORE?`, and Arnor: what each asks, what it opens, all numbers) is mine: `docs/state/craftsmen.md`. **Feasts at a laid table** (with the raids, Robin: "Leave feasts for later to when we work on raid"), "It should make you want to set it up in a hall or home". **Named weapons wait** "until we have more of the game". Preparing for a raid: when raids are worked on.
- **Every quest gives something** (Robin, 2026-12-29: "It could be as simple as moving the story forward, but could also be opening up new recipes, giving items etc. But there should always be some sort of reward"); `Tasks` and `docs/state/quests.md` say what.
- **What a quest gives makes sense** (Robin, the same day: "Quests shouldnt reward things like "10 arrows" etc."): a skill, a rune, a dish, or one thing worth having. **None asks for arrows either.** Ten felled with a throwing axe, and it comes back to his hand after two seconds; plants and meat brought for a new dish; the lost necklace in the cave is his to keep, +10 health.
- **Quests are tracked by choice** (Robin, 2026-12-29, later the same day; it replaces "no quest text under the little map"): "Track" in the log sets a quest at the right of the screen "like in wow so you can see progress"; on both maps
  the general ground it leads to is washed in gold, and the pointer on it tells what the quest is and needs. **The latest quest he takes on is tracked by itself, in front** (Robin, the night of the same day: "The latest quest you pick up should become active"), and what he takes off stays off. `tracker.gd`, `areas.gd`, `whither.gd`.
- **Achievements** (Robin, 2026-12-29, night: "some QoL stuff and other things to work for"): a page of the book in the runes' place; **each gives something real**. **They are active things and make sense** (Robin, 2027-01-01: "'Sailing X distance' is not an interactive achievement. Killing X enemies is. Doing X quests is. Discovering X islands is. Cooking X different dishes is. Cooking 100 dishes is not"), **in categories and all shown, as World of Warcraft's** (the same day: "easy to see"; it replaces "each shows once he has done the first of it").
  Robin's: **for each beast four steps, at 5, 25, 50 and 100 butchered** (2026-12-30; the double yields at 75 and 250 went when the butcher among his hirdmen took over the table, "Keep the field steps only", 2027-01-01): where it fell for half, carried without being slowed, as much there as at a table, two on his shoulders;
  a home with all a home has, ticked off, gives a nicer bed. The rest mine: twenty-four in five categories. `feats.gd`, `docs/state/feats.md`.
- **The book** (Robin, the same night: "It can look a lot better"): quests, people, places with a picture of each from the map, beasts with theirs, achievements; no runes. After the land changes: `sh tools/ui/places.sh`.
- **The map is not cluttered** (Robin, the same day): ? only over a quest that is done and waits to be told; far off a village has one ! for all who ask, near to each has their own; **the small map shows only what is tracked**.
- **Quests are few, short and overarching, with hints** (Robin, 2026-12-28: "more basic, and there should be less text ... slightly guided by
  quests, but more that you get overarching quests, like craft a bow and so on. There should be given hints on the quests"). This replaces the
  older "no stated goals, no hint lines". The words are in `game/text/`. **Beside them small ones that are counted** (Robin, 2026-12-28: "basic quests like 'hunt 3 boars' etc with appropriate rewards to encourage engaging in
  the systems", spread over the islands at random "within reason"; what the player should meet in a chapter decides which): `tasks.gd`. **The quest log is like classic World of Warcraft's** (the same day).
- **Guidance is subtle otherwise** (Robin): no checklists, no explaining labels; bare key reminders at the very start only. Recipes appear when you first hold their key ingredient, never as question marks. **Exceptions:** a small ! or ?
  over a person or thing with a quest and on the maps (Robin, 2026-10-31); quests kept in the book as what was said and what needs
  doing, in words, without a count for the story's own (Robin, 2026-10-26); a villager's clue leaves a mark on the map (Robin, 2026-11-10; a raven since the question mark is for done quests only, mine).
- **No announcing boards** (Robin, 2026-10-26): the big turns (a season, an island, a village) come in the map's lettering; the
  "Building" board is kept until a better way is found. A quest given or done shows the oak plaque.
- **No gates, keys or locks:** you struggle in a biome until you have done things in earlier ones. Harder never means punishment.
- **A faint glow round the edges of what he can use when he stands by it** (Robin, 2026-12-28: "like berries, work bench"), brightest round the one E takes.
- **Making takes a moment and the board tells about the thing, as in the 2D game; a tick shows only what can be made now** (Robin, 2026-12-28).
- **Looting is instant** (Robin, 2026-12-28): a bush, a branch, a stone, with no time of its own. **Chopping has impact and you see that you hit
  the tree; the wood comes from the tree itself**, no hunting for logs with the axe, unless something more immersive is found (2026-12-28).
- **A highest spot on every island** (Robin, 2026-12-29; "not always gonna be a mountain"): whoever stands there sees the island on the map, "But it should only discover the island, not everything around". From it a few things draw the eye to other islands, a fire, a big cave, a village, a fishing boat: "Dont overdo it tho".
- **Something rare may be in a beast** (Robin, 2026-12-30): its card has a green frame and says "Rare"; a boar's tusk makes a dagger quicker and better than the wooden sword, and tusks go into elixirs later. A wolf's fang and a stag's heart bone are mine. `butchery.gd`.
- **Any bag, weapon or piece of clothing can be taken apart for half of what it cost**, anywhere (Robin, the same day). `ui/apart.gd`, `Crafting.gives_back`.
- **By a bed: sleep till morning, wait till night, or rest**, which mends him until he moves (Robin, the same day). `rest.gd`. **The cave's wolves are back every morning** (the same day).
- **Beasts are fights one respects** (Robin, 2026-12-29, night: "All the animals are very easy to kill and deal very little damage. You need to balance it."): who only hammers at the first boar in rags loses to it, who answers half of what he sees coming wins; each water's beasts are heavier than the last's (`kin.gd`). Food eaten while something hunts him heals bit by bit (`digest.gd`); all numbers mine,
  measured by script, in `docs/state/combat.md`, "The beasts, weighed".
- **The knives have the pace the sword had, the sword strikes half as often** (Robin, 2026-12-31: "Dagger is waaaay to fast"), its first cut still at the press and each blow worth two (mine); axes and clubs a little slower (mine). `docs/state/combat.md`.
- **Hitting and being hit must be felt** (Robin, 2026-12-28: "snappy and thrilling ... you should feel the impact").
- **No screen shake, ever.** Hit weight comes from short pauses, squash, rings and sound (the "Snappy" preset).
- **Responsive and snappy comes before any movement, however fine** (Robin, 2026-12-31: "Like in games where theres a stop animation when you walk it can feel like "running in water" or something. Its best if its snappy."): whatever is drawn, he starts, stops and turns at the press. No controller for now (the same day).
- **He goes at a run of 4.4 m a second, a sprint of 6.8** (Robin, 2026-12-28: "It felt like i was running way too fast overall"; it was 6.1 and 8.4; the numbers mine), beasts and men slowed as much. **The jump "feels nice, smooth and
  snappy"** and stays as it is; the body lives in the air (Robin, the same day: "he looks a bit stiff in the air"). The lens is 54 degrees, the eye 5.9 m behind him.
- **A raised shield stops every blow from the front, theirs as his** (Robin, 2026-12-28): one bashes it aside, goes round it, or waits until it is down. **What strikes glows a little when a guard would parry it**, and their warning sound is quiet.
- **His arms go beside and before him as he runs, and the free arm takes part in every blow** (Robin, 2026-12-29, night: "His left arm is just hanging dead when attacking. That also looks weird."). `docs/state/figures.md`.
- **Spear and throwing axe are thrown and picked up again; a blow out of a leap comes from above and costs three times the breath** (sword: a stab down, as in Troy; axe and club: a slam); **the pause at a killing blow is short** (Robin, the same day). `docs/state/combat.md`.
- **Bow and thrown axe** (Robin, 2026-12-29): shooting "feels pretty nice", the arrow goes straighter; the drawn bow looks the same standing and moving, "just leaning slightly"; aim is worse on the move. **The shield arm hangs steady** when he
  walks and runs, never "like jelly", and is out of the way when he crawls.
- **An arrow or a thrown blade gives blood where it goes in, never a flash over the picture** (Robin, the same day).
- **What looks solid can be stood on** (rocks, boats, carts; Robin, 2026-12-29: "Like theres an invicible wall"), and **big rocks can be broken**.
- **Two hands for the great weapons**, an axe beside a shield in one (Robin, the same day). The great and strange weapons are tried in the arena first; those of chapter 2 are forged, bought or taken (`docs/state/arms.md`).
- **No music of its own in a fight** (Robin, the same day: "Skip combat music during combat"), but **the raids have epic music "with drums that gets you worked up and excited"** (Robin, the same night). **How often music comes is the player's choice**: now and then, more often, always.
- **He runs with a beast on his shoulders, at twice the breath** (Robin, the same day). **Every village has a butcher's table** he may use.
- **Health and breath stand low** (Robin, 2026-12-30: "generally you want to keep things on the screen on the low so it doesnt take away immersion"): beside him, over the toolbar, or in the corner as before; his choice in the settings (`ui/vitals.gd`).
- **What his blow took stands as a number beside the one it met** (Robin, 2026-12-30: "so you can see how much damage you do. I think that was in the 2D version"): his own blows only, larger for a heavy one, gold where it bites deeper; what he takes himself, or none at all, is a choice in the settings (how, mine). `ui/numbers.gd`, `docs/state/combat.md`.
- **The camera is the player's** (Robin, 2026-12-28: "I also dont like how the camera takes a life on its own when chopping and mining. Its weird and immersion breaking"): it never turns by itself while he works or fights. In a
  fight it only steps a little aside, so that he does not hide his opponent (mine).
- **Bags as in World of Warcraft** (Robin, 2026-12-29): one main bag, low at the right (Tab, with his board; B until Robin gave it to building the same day), its top row the toolbar; more bags hang in places of their own on the character's board, beside a place for extra things. **Crafting is a flap of that larger board, called "Craft", and shows only what is made by hand; a bench, a loom, an anvil open their own board with E at them** (Robin, 2026-12-29, night). **What hangs on him is one second bag left of the main one, each bag with rows of its own; a small cogwheel in each bag's left corner, and nothing else, asks what it is for, and sorting and picking up follow it; a chest opens in the middle of the screen; his portrait is always the plain man, whatever he is about** (Robin, 2026-12-30). The old way of laying it
  out is kept in the settings ("We can try some ideas but keep the original in case it doesnt work out"). `docs/state/menus.md`.
- **Cooking is a board as in the 2D game, several at once** (Robin, 2026-12-28), with what is on the fire and how many are done shown over it ("like 5/10"). Nothing burns (mine).
- **The arena is on the start screen, with other men to fight** (Robin, 2026-12-28: "so I can try combat with other humans to get a feel").
- Combat is keyboard first in the 2D game; the ranged weapon has an auto aim too. In 3D the movement has the smoothness people love in World of Warcraft, moving round as in Valheim (Robin, 2026-12-26).
- Game rules live in plain data plus a few systems: balancing is editing numbers. **Editors first, then the game** (Robin): a thing is
  tried in a test scene that runs the same code.
- **Moving things turn smoothly to any heading**, like the ship (Robin).
- Sleeping skips the night. **Dying at sea is forgiving** (not built): the boat drifts to the shore where you last slept and needs half its
  materials. **Currencies:** more than one, a new one about every third biome; the first island trades basics, silver comes with raiding. Arrows are ammunition carried in the quiver, outside the bag.
- Remind Robin of **Fantasy Life** when gathering, crafting, jobs or progression are designed (Robin, 2026-10-07).

### The world

- **The map:** the compass means something, the details are generated: north colder, south richer and settled ("England in the
  south"), east rivers and trade, west open ocean and the unknown. Distance from home sets how hard a place is, direction what kind.
  Big islands and big seas; one island can hold several biomes. **Nothing handcrafted: everything generated in a controlled way**, the
  hub and the great seats too. The map shows nothing until seen.
- **New worlds are generated, and a choice** (Robin, 2027-01-01: "i think we should keep this world im playing at (even when i restart) so its easy for me to test things. New worlds should be a choice"; "I just love the replayability with valheim and minecraft"). A new game begins in the world of the last one unless "A new world" is pressed (`src/worlds.gd`; shown once there are any).
  **Robin's rules for them (the same day):** islands differ in look, size and place, but the important ones keep their general direction (the big island always east); villages, towns and cities vary, by rules; names out of a big list, put together, with the help of what lies round ("Like Bjornby, Eriksdal, torshavn"); quests are "controlled random", a big list given to fitting people, key quests first. The later stream of new quests in near villages he has put aside (see "No stream of random quests").
  **Twelve made worlds stand in the game's stock** (`game/data/stock.json`, `home1` to `home12`), each made out of its seed, played through by script and looked at; beside "A new world" one takes a seed, or "Any" (how, mine). One that is in the stock is never made again, since somebody's save stands in it (`tools/world/home.py` refuses).
  The world that has always stood is the first one and is kept: tag `first-world`, a copy in `C:\dev\Skargard backups`, and the game keeps copies of every save (`Play.keep_copy`, 60 for each place). How a world is made: `docs/generated-home.md`; home water only so far, the south and the north are one each.
  No script knows a point or a name of home water's map: it asks `Spots` by the part a place plays (`docs/state/waters.md`, "Which home water a game has"); in a text a way is a slot, `{way:saltvik}`.
- **He builds wherever he wants, and later claims land and takes over villages** (Robin, the same day: "the idea is to build wherever you want, and also later claim lands and take over villages"). So (mine): no ground is kept clear because one save has a house on it; when the land is changed, what anybody has built is looked after wherever it stands;
  and a village's ground is closed to him only while the village is its people's.
- **The shape of the sea (Robin, 2026-10-19; `docs/world-shape.md`, the rest of it mine, waiting):** one continuous sea of **waters**, clusters of islands with crossings between.
  Home water is big, villages only and a simpler jarl; the player is tied to it at first. Raiding comes in the next seas; the four
  round home are about the same level and give different things. Seasons everywhere, eventually. Home cannot be raided until raiding
  is opened in the second circle; then raiding it lets you overthrow the jarl and claim home's islands. A new ore every circle, each
  got in a different way.
- **Scope:** home water since 2026-10-09; **since 2026-12-29 also the south and the north** (Robin asked for chapter 2 whole). Each is a water of its own, sailed to past the edge of another. The big island has a mountain in its
  north-west.
- **Scale (the canon, 2026-10-09):** the hero is 1.8 m; a 2D unit is 4.6 cm, a tile 1.5 m. **In 3D houses are higher than a man by far, walls 2.9 m**
  (Robin, 2026-12-26: "Normally walls are much taller than the person"). The big island is 400 tiles, about 105 tiles of water between it and the first
  (Robin, 2026-11-14). **In 3D the starter island, the mountain and the cave are made larger** (Robin, 2026-12-28: they "didnt feel big"; "yes, build all four"; `docs/scale-3d.md`): the island 365 by
  310 m (it was 120 tiles), **flat** (Robin, the same day: "too many hills ... It needs to be more flat"): one hill to look out from, a bog and a bay in it, the wreck on its west shore and the farm not seen from there for the wood; the mountain 140 m with a winding path;
  the cave 300 m through, tight cracks before great halls, an abyss with a rope bridge, dark beyond the torch, still wolves only.
  Islands feel large through obstacles more than distance.
- **Villages, towns and castles have nicer houses and places, by rule, "So that they can be generated well with new worlds also"** (Robin, 2026-12-31). The rules (mine): farms of two to four houses close round a yard, a green in the middle with something to gather at, no two houses alike, red and carving where people of means live; a town of quarters under its castle, the castle on rock with a pale keep. `docs/nicer-places.md`, `docs/state/villages.md`, `docs/state/south.md`.
- **Worldbuilding is open:** groves with clear ground between, undergrowth near the trees, room to build.
- **Paths have a purpose** (Robin, 2026-12-28): in the wild only where they lead from village to village or to a spot, a view, a cave. **Lakes have no waves**, and one swims in them (the same day). **Loose stones lie about**, enough before the first pickaxe.
- **Inland water** (Robin, 2026-11-10): lakes and rivers on the big island and some of the islands round, in varying sizes, a river to the sea or
  from lake to lake.
- **Walking in the forest and on the beach should feel immersive and beautiful** (Robin, 2026-12-27); "It should be entrancing to walk around in the world" (2026-12-28: water, weather, beach, sky).
- **The open sea feels alive without annoying or slowing the player, and holds great things seen only as shadows** (Robin,
  2026-11-24): huge shapes passing the boat at rare times, also under ice, in different sizes, one really huge "causing fright and
  terror". Never named, never an attack (mine: four sizes, the largest 115 m; porpoises, geese, driftwood).
- **The kraken** (Robin, 2026-12-26): big and terrifying, its eyes hollow, haunting, dead, mystical, never lively.
- **The second biome (2026-10-07):** the settled southern lowlands (oak, beech, ash, hedgerows, hay meadows, ploughed strips,
  orchards, chalk; walled towns, churches with priests, a manor); iron (bog iron, the bloomery, mail, gambeson, helm, painted
  shield), the karve, new grounds (field, chalk, marsh), silver as second currency, a human jarl who holds the silver ring, won by raiding his hall. The draugr is a later side threat.

### The year

- Spring, summer, autumn, winter as in Stardew Valley, but **the player decides when a season moves**, at a moment at each season's
  end; not abusable, never a stress; seasons feel different and open different things. **A season turns only by a blót at an altar.**
- After winter, "controlled randomness": an unclaimed destroyed place is rebuilt stronger, taken by bandits or overgrown, and every
  island gets events (a new settlement, trolls in a new cave, new creatures such as Näcken) (for later).
- **Winter: the sea freezes and carries you, with danger** (Robin, 2026-11-10 and 14; `docs/ice.md`): all of home water one walk,
  standing still is safe, thin ice creaks, cracks and gives way, the winter water keeps biting; ice fishing.
- The game starts in summer, the first one shorter; the village's blót ends it (Robin, 2026-10-26). Seasons are independent of chapters (Robin, 2026-11-10).

### The start and chapter 0

- **The start (Robin, 2026-10-16; canon):** you land with nothing at a wreck; the hero's past is never explained and the player picks
  his name (no line ever says it). An abandoned, broken steading shows how a village is set up and that the world is dangerous. The
  raider is **Ormr Midgardbane** (folk say the World Serpent fears him; he always leaves one alive to tell it). The survivor is
  **Arnor, the village smith**, an ordinary man mending in the ruin. The steading was **Thorgunna's**; the first claim stone there
  names it **Thorgunnastad** (Robin, 2026-10-25). The dead Viking in the cave is **Hogni**; his brother **Old Aslak** lives in the
  first village. The beginning is slow and brings one thing at a time (Robin, 2026-10-14).
- **He wakes in a ragged shirt and ragged shorts**, real worn things; a made thing is taken apart for half its materials (Robin, 2026-11-11).
- **The chain (Robin, 2026-10-28 and 30):** the shore at the wreck; **eight lengths of wood for Arnor's wall, his house being whole but for that** (Robin, 2026-12-30; it was the whole house to mend); a boar (butchered; its sinew is the
  bowstring); a deer with the bow, roasted and handed over; the day runs down to night; the boat mended by morning and given; the
  quest **East**. Arnor's quests move only in a talk with him. He sits by the steading's fire of an evening.
- **Chapter 0's things (Robin, 2026-10-26):** the wooden sword (very weak, not blunt), leather shoes, the bow, wooden arrows made and
  used up in a quiver; no wolves, no altar; berries raw with a 2-minute wait; the straw bed in Arnor's house; big animals give
  nothing until butchered at a table (carried there; laid with E, butchered with a second E); **roast meat at any fire**, better
  dishes in the village (2026-10-28); **B gives a camp of six and no more** (Robin, 2026-12-30; which six is mine: workbench, fire, straw bed, a shelter of boughs, chest, standing torch). No flint sword. The moose is
  saved for later. **No glimpses in chapter 0, no bird nests; herbs and fallen trees shown** (2026-11-10). The steading's other houses stay ruin until you have landed elsewhere, then stand
  mended ("Arnor fixed them").
- **Arnor is not the first hirdman** (Robin, 2026-10-26; who is, is open). Late in chapter 1 he comes over to the player's home as its
  first villager and smith, and brings in the blacksmith once copper ore or a bar is found. He does not teach building.

### Chapter 1, home water

- **Three islands with a reason** (Robin, 2026-11-10): the fisherman's (Gamli, Tangholm), a trading hamlet (Jorunn, Saltvik), an elm
  island. **No yew anywhere in the game.** Elm gives the better bow and building pieces (floor, walls and more). The home islands
  differ a little, each with one good thing.
- **Flint on every beach round, never on the big island:** flint axe, pick, sword, knife, spear, arrows. The first tools are stone.
- **Wolf-skin** cloak, hood and lined tunic, stronger than leather. **Barter**, things for things: the hamlet takes flint, wolf pelts
  and deer leather, gives salt and a loom's parts; the loom at home weaves sailcloth from wild flax.
- **Old pines** need a flint axe and give single big logs (carried, towed; masts, thicker log walls and floors), a sitting log.
- **The mountain:** the wolves' cave (one or two at a time; troll traces; Hogni and his adze), a cairn at the top that opens the big island
  and no other (Robin, 2026-12-29), a healing herb (roseroot) and its drink. It is optional.
- **Wolves** hunt in packs of three or four at night, never near a held torch, which goes in the shield's hand and whose bash sets fire (Robin, 2026-10-29). The knock-out cudgel works only on
  a wolf with low health.
- **The Old Man:** a named old bear, weakened by age, a miniboss on one of the islands round, very hard and optional; his cape is the
  chapter's best, his rune **Bear strength** (what you carry does not slow you). He walks the flax fields and comes to you there (2026-11-15).
- **The village's blót** is the first rite: Hallveig leads, a wolf is the offering, the first rune is scripted. The altar can be built
  only after it. **So can everything else: building opens with it** (Robin, 2026-12-30: "So that you start of using the villages fires/workbench/beds etc before you can make your own"), and his first house is asked for a step at a time (how, mine; `camp.gd`). **Old Aslak lives by a yard one knows for a shipbuilder's, and once his quest is done talking to him opens a proper store**, the quest having told of it (Robin, 2026-12-30): the shipwright's craft, the sail and more for materials. Dishes are learnt with E at a village's pot; a
  meat for each beast; mushrooms in caves, angelica.
- **The claim stone:** stone and a wolf's blood, no blót: laid flat, carved (E held), filled (a press), raised (E held), named after the hero.
- **The way out:** the ship needs the blót first, a claim stone, and on its ground a roofed sleeping place with a fire. **The first ship is a faering, plain and easy to build out of what the big island gives or Old Aslak sells** (Robin, 2026-12-30: "The first ship you can make should be Faering"; "No shields. White sails"): 9 timber (three
  wolf pelts), 14 wood, 2 sailcloth, 3 rope, 2 tar, in four steps, three brownish tars to choose from (the numbers mine). **The karve is chapter 2's**; Old Aslak's extras are dear and each opens one thing. Flax, old pines, salt and the loom are side roads now;
  Old Aslak's village the nearest place. A butcher's table of your own on claimed ground. **It ends when the player has built the boat and sailed into deeper waters.**
- **Longer by play:** about an hour and a half on a known path (Robin, 2026-11-15). No jarl, no trolls, no copper, nobody joins as a hirdman, no thrall cut loose. Glimpses of chapter 2: a southern trader
  with copper goods, a raided ruin, troll traces, rumours.
- **Villagers have patterns of things to do**, so a village feels alive (Robin, 2026-11-10). **"So that the world feels more lived in. That they walk [a]round the village and do things"**, the same system for his own hirdmen and workers, and the name of a person when he walks close (Robin, 2026-12-31).
  How (mine): errands in steps, one table that knows how each thing is used, children no blow can reach, 55 people at home and no new house for them; `docs/village-life.md`, `docs/state/villages.md`. **Sparingly in the wild, "cause thats the "heros workplace""** (Robin, the same day): poor people's camp in the wood, fishermen, women picking flowers; about one meeting in ten minutes on the big island, fifteen kinds in the three waters (mine; `docs/state/wayside.md`).
- **Fishing, "a great, relaxing, fun way", taught by a fisherman's quest** (Robin, 2026-12-31), live in the water and no game beside the game, one press casts and the right button leaves it (Robin, 2026-10-24). How (mine): no gauge, the rod's bend tells; the line never parts, he leans against the fish's run and draws when it turns; health and breath mend while he waits; the wind lies down at dusk and dawn two days of three; fourteen kinds with a page of the book; an old pike with a name (Long Gudrun) let go or kept, both good. `docs/fishing.md`, `docs/state/fishing.md`.
- More detail: `docs/chapters.md`, `docs/chapter-1-goals.md`, `docs/chapter-1-build-order.md`.

### Chapter 2 and onwards

- **The south's great town** (Robin, 2026-11-30): built from the bottom of its island to the top, uphill, the jarl's castle highest,
  entered from the south; surrounded by smaller towns and villages spread like an anchor on the map, roads all over, harbour villages
  on the sides. The Jarl has a reason not to care that you raid the villages round him; the first merchants are there; copper by looting.
- **The north's cold land and Skuggaby** (Robin, 2026-11-30): a "cozy romantic winter village", almost magic Christmas with nothing of
  Christmas in it, a cozy mystical feel, cold air and light darker than elsewhere: a long blue dusk by day, warm windows, snow; never
  grim. **The one place the rule against dark scenes gives way.** The Trollvinir's town round the troll cave, every lane roofed (canon,
  2026-10-21). On Colin, AD's board: "Looks amazing. Remember is has to be practical to walk around also, and work as a city."
- **Trolls are a race of their own, many sizes and kinds** (Robin, 2026-11-24): bulky and stupid, lean and clever, huge crawling
  beastlike ones, family trolls a bit bigger than a man. Up north, trolls so big they are seen walking in the depths beside the cave
  paths; in the deepest cave a massive one of whom only head and arms show, fought by his hands. All turn to stone in daylight in
  general, "but maybe we'll have some that found a way"; house trolls can be friendly; **the biggest are chapter 3's**, though chapter 2 may have huge wandering
  ones in the cold. As in the old illustrations: hairy, heavy, long-armed, evil and careless, never goofy or smiling. `docs/beasts.md`.
  **Made anew from nothing in 3D** (Robin, 2026-12-29: "Dont be afraid to redo the whole model", "some really big trolls, this is perfect in 3D", "scary and creepy as crazy in the caves"): `docs/state/trolls.md`.
- **Big towns have high, thick stone walls** (Robin, 2026-12-29).
- **Concepts asked of the studios** (Robin, 2026-11-24; Colin, AD's picks accepted 2026-11-25, `docs/chapters.md`): **Slavic or Baltic
  raiders** (the Wends; nothing of the Caribbean pirate: no tricorns, flintlocks, cannons, Jolly Rogers) and **tropic islands** (the Warm Isles: threats, an ancient
  civilisation, temples and thick jungle, no villages, humid and warm).
- **Pets** open a later chapter as a big system (Robin, 2026-10-23; `docs/pet.md`): through a family close with animals; different
  kinds with different uses; each its own person, named and cared for; runes give them passives.

### Raiding

- **A raiding simulator on the start screen, to try different raids** (Robin, 2026-12-29: "Think through how it will work and whats good gameplay. Do lots of testing"). `docs/raid-3d.md`, `docs/state/raids.md`.
- **A great battle is still his own fight** (Robin, 2026-12-29: "ideally you want to fight one-on-one or maybe against 2-3 opponents"; with thirty or forty at once "i just end up aoe slashing everything"): one to three hold him, by hardness; the others stand round without striking or are his fellows'
  (`melee.gd`). **Parrying one who comes from the side and answering at once stays** ("Its cool"). A cut bites the first man fully and the next much less, broad weapons sweep wider; nobody is the stronger for being his (mine, `sides_test`).
- **By the rope he comes up on top of the wall, not over it**, at beams one can see (Robin, the same day: "There should be hookspots you can see that you can hook on"; `hook.gd`). **Friend and foe are told apart at a glance** (the same day): a shield ringed in yellow over his fellows, a red spearhead over those who hold him, on the small map as well (`ui/sides.gd`).
- Villages, castles and churches are raided for loot and for people. Churches have only friendly priests who cannot defend
  themselves: lucky strikes, though an army may turn up. Some villages are for trading; one big central hub, heavily guarded, is
  unwise to attack. **Nothing is off limits; reputation is the only brake.**
- **The raid (2026-10-07 and 13):** about twenty minutes of loot spread behind doors to break (storehouse, church silver, the hall's
  chest, a cellar, every house), each thing taken waking more of the place; heavy loot carried to the ship a piece at a time with men
  helping, the walk to the shore the gamble; the defenders gather to the noise (no bell, no waves; fighting is not the biggest part).
- **Decided:** a town at peace lets you walk in alone, with armed men its gates are barred; a drawn blade there is a threat; a carrier
  holds on until badly hurt; a held line is a real shield wall; if the hero falls with men standing he wakes at sea, what he carried
  lost; a blow from behind on a man who noticed nothing kills; the unarmed can be killed; a fallen man's weapon stays with him until
  taken; thralls are cut loose; the ram; the town fights fire. **Not built in 2D:** pursuit by what you took, a lost man bought back
  with silver, the party growing with your ships, men falling back when you carry, a priest who can be spared, traders shut to you and
  a price on your head, "keep the ship". The full rules: `docs/state-2d/raids.md`, `docs/raid-build-plan.md`.

### The hird, home and ships

- **The hird** (a member is a hirdman; they call each other fellows): they crew ships (the more aboard, the faster), fight beside you, can die in battle (never at random), work at
  home and defend it; found in different ways, with random stats and traits, and training. **They follow only inside your territory and on raids.** Claim
  stones cost stone and berries (and blood); every stone after the first needs a hirdman as keeper; without food they are slow and sad, never leaving. **The hird gets a building of its own** (Robin, 2026-10-25), not beds in the sleeping place.
- **Building** (Robin, 2026-12-26): easy, smooth and snappy as in Valheim, piece by piece; the pieces have depth and variation; **in
  3D the player builds the roof pieces** (in 2D a roof appears by itself); painting paths on the ground is kept. X snaps to the grid in 2D.
  **How it should feel: Windrose** (Robin, 2026-12-28: "Windrose feel VERY GOOD to build in. Probably the best"). **Pieces mould to the gap** (as in Enshrouded), **a roof closes at the top by itself**, the ridge being an option where
  the gap is small, and there is **a floor on posts** for uneven ground (Robin, the same day), its height set with Ctrl and the wheel. **Nobody builds on the ground a village uses** (Robin, 2026-12-28), its houses, plots, streets, jetties and square, **but on an empty field beside it he may** (Robin, 2026-12-29, night).
  **Pieces stand on rocks and the like, never inside them**, with some leeway (Ctrl and the wheel); **they have snapping points "like in valheim, shifting with Q"**; **an empty flat island for test building** is on the start screen (Robin, 2026-12-29). `docs/state/building.md`.
  **The night of 2026-12-29 (Robin):** six pieces of his own under 1 to 6, set by holding the pointer on one on the board; a click takes a piece; which face of a wall looks out is his choice, with the wheel; **pieces of a kind that meet blend as built work**, never cut through a pattern; the corner he holds a piece by is lit, no bullets;
  a cross shows what F would take; **he leaps up on a wall he has built and walks on it**.
  **Few pieces, never bloat** (Robin, 2026-12-30: "Im annoyed with Enshrouded having way too much"), **and depth without leaving the grid**: roofs lean out by themselves, a wall can be pushed out or in, what hangs on a wall has its place there. `docs/building-depth.md`; built the same night, with posts on long sides and three pieces for a wall's face, no more. **Nothing comes at a wall's foot by itself** (Robin, 2026-12-31: "It should be done by the player with "panel"-options"): one tile, the panel, with its looks on the wheel, stones and a doorstep among them; the villages' houses keep theirs by rule. **Each part of a house has a shade of its own** (Robin, the same day: "if we work with more shades of colors maybe it looks even better? Try some things and have agents have objective opinions"; which, judged blind by six; `shades.gd`). **Robin on all this, 2026-12-31: "Yeah this looks so much better"**, and more decorations in a category of their own ("Give those things a "decoration" cathegory in the menu"): fourteen tiles, each one idea, whose form goes with the place it is held at (mine).
  **Built that day, how is mine:** **a fire indoors brings its own way out for the smoke** (Robin, 2026-12-31: "it needs to follow some rules so it doesnt get "smoky" inside"): a smoke hole under a ridge, else a chimney through every storey, round what is in its way, and where there is no way the fire says why; four kinds of fire on one tile; lit windows; the grass wears down before a door; a window or door is of the kind of its wall; walls that bend go on round into a tower, with floors and roof to fit; stone bears four storeys; one new piece, a gate wide enough for a cart; carved boards and horns only on a house's great gable. Ten houses and a castle built as a player would, judged blind: `docs/testing/builds-judged.md`; the best of others: `docs/reference-builds.md`. **Thick round posts and beams** at a house's edges (`timbers.gd`), and panels over the legs of a raised floor (`skirts.gd`; both the same day).
- **Fences and walls in 3D** (Robin, 2026-12-27): ordinary fences can be jumped, big stone walls are too high.
- **Insides must not look plain, square and empty** (Robin, 2026-12-27).
- **Piers and the shipyard** (Robin, 2026-10-30): the yard is a small head at a pier's end; piers are built from the beach into the
  shallows, one or two pieces may reach inland; no stairs, a net to climb from the water; the boat being built lies side on in the
  closest free water; beasts and men can go on a pier; **board a boat and hunters leave**.
- **Aboard a boat only the bow, and only while she lies still** (Robin, 2026-11-13).

### Runes

- **The rite must be epic in 3D** (Robin, 2026-12-29: "The lightning looked horrible. The stones that got raised looked bad, the scene doesnt look very epic"): made anew, in chapter 1 as well. **Played, it "was cool and worked but had lots of bugs"** (Robin, the same night: fire in the air, scenes that skipped, a question mark over the one who holds it): it is one scene without a cut on one clock, nothing else is on the glass while it goes on, every flame burns in a bowl or on a held torch,
  only E held goes on (how, mine); `qa_scene` looks at every frame. `docs/state/rite.md`.
- **Runes are plain** (Robin, 2026-12-29, night: "more straightforward and clear to use/see in game"): one sentence each with its numbers, ordered by **Combat, Utility and Gathering**, **three active at a time**, put on and off in the Tab screen's flap "Runes" ("We'll expand on that system later"). Not overpowered, and none gives more of what is
  gathered. **What has a wait shows it as a small sign fading like a clock** beside the bar of six. Seventeen stand, five of them Robin's own: a blow out of a leap stuns for a second (every 10), the slide twice as long and fast, the whole of a beast cut up where it fell, the axe that comes back, Bear strength; the rest mine. `docs/state/runes.md`.
  This replaces the eight places, the blood that charged them, the ages and the marks (they stand in commit 86a8c616). **The older decisions, of which the altar, the choice by the animal and the stones behind it still hold:**
- **Active augments and fixed passives (Robin, 2026-10-23, "This rune system sounds great!"; `docs/runes-rework.md`):** actives
  augment specific attacks and keys and charge on blood drawn; four fixed passives: hand, foot, eye, heart. A stone altar you build,
  where at a season's end an animal is sacrificed to choose a rune, the animal setting the tier; two kinds, the sacrifice pools' and
  the world's; a library of your own as stones round the altar, bound there by your blood and nowhere else, the board showing only
  the runes that fit the slot. No cards: stones laid by the animal, a storm, lightning breaking the rest and carving the chosen. No
  plain-number runes; marks for the combinations; a man may be sacrificed.
- **Upgrading runes is switched off** (Robin, 2026-11-10); whether to have it is thought about later.
- **Bash and Dash are base abilities; runes from deeds stop; buckets by strength** (gentle, strong, wild, the legendary few), the animal
  deciding, capped by the chapter (Robin, 2026-10-26). **The first pick is scripted**: the Stone-biter or the Strong back. "Blót" is the rite at the altar and nothing else.

### Villages

- **Open, not fenced in** (Robin, 2026-11-15), a fence where it makes sense; not crowded, the people spread out on their own
  things, some together; **every building entered from the south**; plots, flowerbeds, fields. Generated names; a jetty with a road up
  and boats that cannot be boarded; roads between villages uncommon; none thriving on the starter island. Lots of islands, many kinds of places.
- **All villages, cities and castles are to have "much nicer houses and places", made by rule "so that they can be generated well with new worlds also"** (Robin, 2026-12-31), castles and castle towns above all, after real ones and great builds in other games.
  How (mine): the villages' houses are built of the player's own pieces by the same rules, so that what is bettered in the building is bettered everywhere. `docs/nicer-places.md` (the rules to build by), `docs/reference-builds.md`, `docs/list-2026-12-31.md`.
- **Walls and fences never look square** (Robin, 2026-11-30): they follow the land in angled runs; a town is checked against pictures of real old towns.
- **In 3D: it makes sense with pathing and what is in them** (Robin, 2026-12-27).

## The look

- **People and beasts far off move as evenly as those close by** (Robin, 2026-12-31: "their frame rate seem to be a lot lower ... its making me a bit nauseous to look at"): never fewer frames to save the card (`glide.gd`).
- **What is near must have a texture one believes, near and far alike** (Robin, the same day: "it just looks "unreal". Theres like no texture to it"), the villages' houses as detailed as his own.
- **Happy, lush, green Scandinavia in daylight; no dark shady scenes, no glowing weird lights** (Skuggaby the exception above).
- **The ink of Egerkrans, the light of Bauer** (2026-10-07, `docs/art-direction.md`; kept, no makeover, Robin, 2026-10-20): one
  colour key a scene with one hot accent, shadows cooler and bluer than the light, an earth-and-bone palette, a warm brown-black
  hand-made line heavy on the shadow side, grain in every fill.
- **The ground never looks square:** kinds of ground meet along smooth ragged curves, coasts curve, sand is warm, beaches wide; no grass or green on sand.
- **Things stand in the ground, not on it like stickers** (Robin, 2026-10-21): a thinner green-brown line on set pieces, cast shadows, grass over the foot.
- **Light is warm light, cozy, never a filter over things** (Robin, 2026-10-12). **The lighting should look amazing in 3D** (Robin, 2026-12-26), immersive in the cave.
- **The sky is beautiful and more natural, less cartoony; the water is liked as it is** (Robin, 2026-12-29). **The map is a fine thing to look at** and whole the moment it opens (the same day).
- **Dark at night, "to encourage using light sources"** (Robin, 2026-12-28), never black: moonlight, shapes against the sky, lit windows; how dark is a slider in the settings (mine). **Shadows glide, nothing in the picture ticks** (the same day).
- **Tunnels in the caves are short, one long at most, and small things live there** (spiders and more; Robin, 2026-12-29). **Small wildlife in the open too, that plainly cannot be hunted**: mice, insects, rats by houses (rare), crabs and fish by the sea, small birds in trees and by houses; cats and dogs that people own. **Spiders and their like are lively and random, never as if programmed** (Robin, the same night; `crawler.gd`).
- **No hole to the sky in the cave's roof, since one is inside a mountain; the way out at its end stays** (Robin, 2026-12-30).
- **The cave must not look empty and "stoney"** (Robin, the same day): each hall has its own things, and small harmless life.
- **The hero needs to look good** (Robin, 2026-12-26). **His hood is plain and lies down on his shoulders, so that one sees his head and hair** (Robin, 2026-12-29, night); the watch and the north wear theirs up (mine). **His whole body moves as he walks and runs, the back above all** (Robin, 2026-12-29: "like his back is stiff"). People and beasts move as well as the hero, and **die with weight, never stiff** (Robin, 2026-12-27).
- A redraw changes the construction, not only the colours (Robin, 2026-10-07).

## Controls

The 2D game's keys are in `docs/state-2d/claude-2d.md`, "Controls (the game)", with the rules behind them (the bow drawn with the right button and loosed with the left,
the parry, C the sneak on and off, X the weapon drawn or away, G the men's orders). The browser 3D version's: WASD run, Shift sprint,
Space jump, Q dodge, C sneak, E use, left mouse strike (held: heavy), right mouse guard or draw, 1 to 6 in hand, T torch, X walk, Tab
bag, B build, M map, L book, Esc menu. The Godot version starts from these; and **right held, then left, is a kick when no shield is on the arm** (Robin, 2026-12-28; with a lit torch it is still the fire, with the bow the shot). With the bag open he goes about; Q sorts, Z and V move things at a chest.
**B builds, Tab opens his board and his bags; while he builds F takes down what he looks at, as in the 2D game** (Robin, 2026-12-29): it glows red, what would fall with it orange, a press takes it.
**Building:** 1 to 6 takes one of his six pieces (on the board: puts the one under the pointer there). **The wheel, the same for all** (Robin, 2026-12-31: "group similar pieces like that in scroll menu", "It should be universal"; Ctrl for height, and for the ground Shift which and Ctrl its size, are Robin's, the rest mine): alone it goes through what a tile holds, its kinds and looks, and turns a piece there is only one of; Shift pushes a wall out or in (Robin, 2026-12-31, when it had been moved: "it was a good feature") and gives anything else its sizes; Ctrl and Shift a wall's size; Ctrl higher or lower; Alt turns (`sorts.gd`). **The left button held after a piece is laid**: arrows stand at its sides, and the look toward one goes on building that way (Robin, the same day; how, mine): a wall keeps its line, a floor, a footing and a roof's slope turn where he looks; Z takes the whole hold back. On the board it goes through the tile under the pointer. Q and Shift+Q go through its snapping points, V takes the same piece as he looks at, G takes up the thing itself with what is on it (a click sets it down, for nothing; G or Esc puts it back), X puts the free mode on and off (Robin, the same day: "so you can place it exactly where you want"): exactly where he looks, nothing pulls at it, 5 degrees a notch with Alt, 1 with Shift too, R begins anew, Del or the middle button takes away, Z undoes.

## Before changing a system

Read its file in `docs/state-2d/` (`game.md`, `combat.md`, `raids.md`, `world.md`, `destruction.md`, `art.md`, `sound.md`, `pages.md`) and,
for what the browser 3D version did, `reference/browser3d/README.md`; the project skill `system-state` says how. **How a system stands
in this project** is written in `docs/state/<system>.md` once it is built here. File names in the older docs (`src/combat.js`,
`templates/game.html`) mean the copies under `reference/2d/`.
