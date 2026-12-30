# How the game is played by script

Angus, GD, 2026-12-28. Code: `game/tests/`. The scripts press the real keys and the real mouse (`push_input`), so what they do a player can do.

| What | How |
| --- | --- |
| Every script parses | `sh tools/check.sh` (3 s) |
| A part of chapter 0, by itself | `sh tools/play.sh play0 shore C:/folder` : `shore house boar deer night row` |
| Several in a row | `sh tools/play.sh play0 shore,house,boar C:/folder` |
| A part of chapter 1 | `sh tools/play.sh play1 home C:/folder` : `village back cave blot home altar arnor ice made mountain pines isles old pack ship` |
| Chapter 1 walked, rowed and fought at a middling hand | `sh tools/play.sh wayne1 village C:/folder`, then `errand cave+wolf+blot salt flint hunt pack stone house sail flax pines fish loom ship out`, each from the save the last one left (begun from another save he stands on the wrong island and swims against the edge of the sea: "not at ..." then is no fault of the game) |
| Chapter 2 from the start screen, as one who has never seen it | `sh tools/play.sh wayne2 title C:/folder`, then `home south city jarl market skarvik raid after men home2 north below lodger hill smith`, each from the save the last one left (301 and on; `from=305` for another). In the south he goes by the streets of `data/south/ways.json`. Apart: `raid3 leave` (with three fellows), `loot helm bedfall blade law apples voices map` |
| What chapter 2 has beside its story: the yard and a greater ship, his own rite, the bell, the keys, noon, the cairn, the end card, saves in awkward moments, raids with four | `sh tools/play.sh wayne3 <leg> C:/folder from=<slot> to=<slot>`; legs in `LEGS3`: `errands stock homeward pines yard trial seen`, `blot rune`, `night snow vardey noon osric`, `end card`, `odd cases=borne,laid,storm,stones,took,night,wall,mist,out,hall,raid` (each: left, opened again, compared), `raid4 place=kirkholm`, `ram` (a ship steered into the quay with every key) |
| Every part of both chapters, three at a time (6 minutes) | `sh tools/playall.sh C:/folder` |
| The longer tests that look for trouble, three at a time | `sh tools/qaall.sh C:/folder` ; with a word, those lines only: `sh tools/qaall.sh C:/folder qa_sea`. It gives every test a folder for pictures, so never with `--headless`: a picture is never done there, and the test stands until the clock stops it |
| His own fight in a battle, the parry to the side, whom a cut bites; with `crew=6` the signs over both sides | `sh tools/run.sh ground=raid place=torgnes hour=13 crew=0 hard=game bot=raid_melee` |
| Men further off, who think more seldom than the picture is drawn, go as evenly as ever; and up the great city's wall by the rope with no raid about, saved on the rope and on the walk and opened again | `sh tools/run.sh ground=raid place=vesterborg hour=13 crew=0 bot=raid_glide`; `sh tools/run.sh chapter=2 bot=raid_rope` |
| The frame rate, sixteen places in real time (nobody else on the card, Robin's browser neither: `nvidia-smi` must say a few per cent; else run the old and the new version in turn and compare) | `W=3440 H=1440 L=200 T=230 sh tools/run.sh bot=frames most=220 out=C:/folder` |
| Every beast against every weapon and coat of its chapter, whole fights at three hands, arrows, the stag at bay, food in a fight | `sh tools/run.sh bot=beast_test only=fells,hits,duels,arrows,bay,food,torch who=boar,wolf` ; pictures `bot=beast_look` |
| The newer fighting rules (shields that hold, throws, leaps, the glow, the crossbow, every weapon) | `sh tools/run.sh bot=arms_test only=shields,throws,leaps,ripe,cross,all` ; pictures `bot=arms_look` |
| The rite, looked at over time, and its rules | `sh tools/play.sh rite_look rules C:/folder`; pictures: `rite_look village C:/folder every=2 from=0 to=70 season=winter place=1` (`own`, `brief`, `stone`). In other tests: `by_ar()`, `take_ar()`, `stones_up()`, `rite_over()` in `bot.gd` |
| **Food, the tree of quests, Aslak's store and yard, Arnor's wall** | `meals_test` (what one eats and drinks, by a fire and in the wild), `tree_test` (eight orders at random: never more than three open, none out of its turn, no dead end), `store_test` (pictures with `out=`), `aslaks_yard`, `wall_look`; all but the pictures with `GODOT="--fixed-fps 60 --headless"` and then without `out=` (a picture waits for a frame that is never drawn there) |
| **Far trees, the cave's roof** (Neil) | `trees_come way=300,150/395,98` (goes there in the computer's own time and counts the trees that still stand as the shape for far away; a jump by `tp` never shows it, for it makes everything at once), `trees_far` (the crowns past 156 m beside what they ought to look like), `cave_roof every=9` (the roof all along the way with the dark taken away), `cave_leaks` |
| **A piece of film** (the trailer, Robin, 2026-12-30) | `sh tools/film/shot.sh <shot> C:/folder` with `BOT=film`, `film_more` or `film_raid`: a film of 1920 by 1080 with the sound in it, heard by nobody; `sh tools/film/sheet.sh C:/folder <shot>` twelve pictures of it on a sheet; `python tools/film/cut.py C:/folder tools/film/trailer.json out.mp4` lays them together on the bars of the raid's music; `sh tools/film/done.sh` when done |
| **The rite as he plays it, every frame looked at:** every flame in a bowl or on a torch that is held, the eye never leaping (11 m, 3.4 rad a second), the clock neither behind nor back, no sign, name, bar or news on the glass, nobody moved at once, no leap of the light, stones level with the ground | `sh tools/play.sh qa_scene village,own,brief,goon,mash,pause,wolves,places,twice,saved C:/folder beat=even` or `beat=uneven` (25 to 40 a second, now and then 100 and 250 ms); `beast= season= ground=x,z turn= seed= hour=`; pictures: `W=3440 H=1440 ... film=0.5`. In its own time, so a busy card changes nothing |
| Lightning: its rules, the drawing itself over the sea, near, by day, in storm, far | `sh tools/play.sh bolt_look rule,shapes,near,day,storm,far C:/folder` |
| The achievements: what each asks and gives, a home ticked off piece by piece, saves from before | `sh tools/run.sh bot=feats_test` ; pictures `only=look out=...` |
| The book: every page there can be, its links, what is seen of a place, other waters, a small glass, what it costs | `sh tools/run.sh bot=book_test [water=south] [only=pages,links,fog,small,empty,none,pace]` ; pictures `only=look at=people,place.brynjasmark out=...` |
| What the small quests teach: the Stray, a dish for two things brought, the necklace in the cave | `sh tools/run.sh bot=learnt only=axe,dish,beads,old`; `only=look pic=1 out=...` (with a window) |
| The small quests: the deal, a hunt asked, counted, told and paid, the wolf's altar, Arnor's three | `sh tools/run.sh bot=tasks_test only=deal,whole,altar,arnor` |
| The small quests of the south and the north, each asked, given and ended by talk; the city's peace; the shops | `sh tools/run.sh water=south bot=small_test clock=11` ; `water=north` |
| How much game there is and how far to the nearest; the butcher's tables; a boar cut up in Torstensdal | `sh tools/run.sh bot=game_count` |
| How the beasts die and lie, and how still one hangs on his shoulders, counted | `GODOT="--fixed-fps 60" sh tools/run.sh bot=carcass only=falls n=3` ; `only=carry kinds=wolf,deer,boar` (`hz=190 uneven=1` as on Robin's screen); pictures `only=look,film,worn W=3440 H=1440 out=C:/folder` |
| Running with a beast on his shoulders, its pace and its price | `sh tools/run.sh bot=carry_run` |
| Whether the eye leaps as he turns it, standing and running, by houses | `sh tools/run.sh bot=spin at=0,30;-3,24` (`save=` a copy of a save) |
| What jumps into another shape as he runs (pop-ins), along three ways | `sh tools/pops.sh C:/folder` |
| How long the mountain's path takes and whether he sticks; with `way=1` the way from the wreck to the farm | `T=200 GODOT="--fixed-fps 60" sh tools/run.sh bot=climb most=600 out=C:/folder` |
| The high place of every island: walked up to from the shore, that island and no other on the map, once, kept in the save; what the far things cost | `T=110 sh tools/run.sh [water=south] bot=heights_test most=105 out=C:/folder [l=0,3] [only=walk,once,saved,cost]` |
| Whether he gets onto what looks as if one could stand on it; falls among close things; along the walls in every village house, never set on its roof | `T=600 sh tools/run.sh bot=tops_test only=boulder most=560` (`only=lost n=60`, `only=roof`, `only=inside`, one house: `at=489`, every one and not one of each kind: `all=1`) |
| Whether he gets up, down and along slopes drawn by lot | `T=80 GODOT="--fixed-fps 60" sh tools/run.sh bot=hills n=60 isle=0 out=C:/folder` (`show=x,z,yaw` one of them in pictures) |
| The rim of light round what he can use, one thing after another | `GODOT="--fixed-fps 60" sh tools/run.sh bot=glow_test out=C:/folder pic=1` |
| Whether anything in the grass goes with him (the eye and the clock held, only his place moved) | `W=1720 H=720 sh tools/run.sh bot=grass out=C:/folder [pic=1]` |
| Whether the sun's shadows glide: standing at five places, and running | `W=1290 H=540 T=90 sh tools/run.sh bot=shadows most=88 out=C:/folder [only=trees,house,evening,village,far,running]` |
| How dark the nights are by moon, weather and snow, what a torch gives, whether a foe six metres off is seen, how softly the evening falls | `W=1720 H=720 T=90 sh tools/run.sh bot=nights out=C:/folder [only=meadow,torch] [nights=0.2]` |
| Where his arms go as he runs, against his own trunk; a fault if one hangs back or both hands are behind him | `GODOT="--fixed-fps 60" T=110 W=480 H=270 sh tools/run.sh bot=swing most=100 out=C:/folder ground=build [gaits=run,sprint,back,left] [with=bare,ironSword,flintSpear,torch,ironSword+shield] [slope=0.35] [cloak=wolfCloak]`; `pic=1` strips, `game=1 W=3440 H=1440` as Robin sees him |
| Whether his free arm takes part in every blow, leap and throw, where it goes, how the elbow bends, whether it jumps | `GODOT="--fixed-fps 60" T=170 W=480 H=270 sh tools/run.sh bot=free_hand most=160 out=C:/folder [with=ironSword,stoneAxe] [torch=0,1] [ways=ready,run,sprint] [every=1]` |
| His hood that lies down, over each coat and under each cloak | `GODOT="--fixed-fps 60" T=170 W=700 H=700 sh tools/run.sh bot=hood_look most=160 out=C:/folder [only=coats,cloaks,moves,blows,game]` |
| The other men in all they do, five in a row; `bare=1` without shields | `GODOT="--fixed-fps 60" T=170 W=1600 H=460 sh tools/run.sh bot=people_moves most=160 out=C:/folder only=fight [bare=1]` |
| Whether the bow drawn on the move is the bow drawn standing: every way, starts, stops, strafes, turning the eye, sneaking, in a leap, on slopes and in the shallows, loosing, in every coat, with the shield on his back and with every bow; a fault if anything is off or leaps | `LIGHT=1 T=170 GODOT="--fixed-fps 60 --headless" sh tools/run.sh bot=draw_test most=160 [only=ways,things,bows,ground,shot,leap,near] [set=shield] [of=w,strafes] [say=1]`; pictures `W=1200 H=1200 GODOT="--fixed-fps 60" ... only=look out=C:/folder [leap=1]`, `W=3440 H=1440 ... only=game` |
| How he holds himself: the bow drawn as he goes every way, how true he shoots, the blow wound up, the shield arm in every gait and stroke, bent under a low roof | `GODOT="--fixed-fps 60" T=170 W=900 H=900 sh tools/run.sh bot=postures most=160 out=C:/folder [only=bow,sure,charge,arm,stoop] [pic=1]`; `charge` and `arm` take `with=ironSword,daneAxe how=bare,shield,torch`, `arm` also `strokes=cuts,heavy,bash,parry,hurt` or `gait=runs,sprints` and `trace=1` (every frame), `stoop` takes `with=ironSword+shield,elmBow+bare`, `guard=1`, `foe=1`, `strike=1`, `spot=5` |
| What he throws, hundreds of times at whatever there is (stones, trees, walls, roofs, water, beasts, shields, a house, the cave): how far, how it lies, whether he gets it back | `L=400 T=175 W=480 H=270 sh tools/run.sh bot=throws most=165 out=C:/folder [only=stone,rock,cave] [with=throwAxe,raidSpear] [n=12] [seed=3]`, a few parts at a time; `only=look` sheets seen from the side |
| What he can stand on, walk under and is stopped by (rocks, boats, tables, roofs) | `sh tools/run.sh bot=tops_test out=C:/folder` ; the maps are made by `sh tools/world/tops.sh`, after any new or changed shape |
| Every loose stone and boulder broken, and what only rings | `sh tools/run.sh bot=quarry_test out=C:/folder` |
| The small beasts of the open land: each in its place and hour, does it flee, what he meets in 90 seconds, what they cost | `T=600 sh tools/run.sh bot=critters_test most=600 out=C:/folder [only=crab,mouse,robin,walk,winter,cost]` |
| Dogs and cats: a stranger barked at, patted, with their owners, by the fire at night, a swing beside one | `T=600 sh tools/run.sh bot=pets_test most=600 out=C:/folder [place=0] [only=stranger,follow,cats,night,cost]` |
| Whether every animal's legs keep pace with the ground, the order its feet land in and how deep a sole goes under the ground (more than 5 mm is seen); `pic=1` a sheet of each from the side | `GODOT="--fixed-fps 60" W=480 H=300 T=100 L=200 sh tools/run.sh bot=gaits out=C:/folder [only=wolf,dog]` |
| How a cat or a dog moves: sheets of its walk, run, turning, rest and leaps, and in numbers how far a standing paw slides | `W=1100 H=860 GODOT="--fixed-fps 60" T=150 sh tools/run.sh bot=pets_moves most=140 out=C:/folder [kind=dog] [coat=red] [only=slide,shape,walk,run,turn,rest,leap]` ; in its village at playing distance: `W=2560 H=1440 ... only=village [log=1] [up=1]` ; does every cat of a village come from each of its places to each other: `T=150 sh tools/run.sh bot=pets_moves most=140 out=C:/folder only=ways [place=0]` (0, 1, 3 and 5 have cats) |
| How lively the cave's small life is where he goes bent: how many move at once, set off together, how fast; a strip of it | `sh tools/run.sh bot=cave_lively only=count,strip [at=1 still=1 every=0.8] out=C:/folder` |
| Whether he, or a body struck down there, can get into the cave's rock: every metre and a half along the foot of its walls | `for k in 0 1 2; do GODOT="--fixed-fps 60" T=170 sh tools/run.sh bot=cave_leaks only=him part=$k/6 most=140 & done; wait` ; the same with `only=dead` (a few seconds), and `only=houses at=378,107` for the walls of houses |
| The cave's spiders, centipedes and bats; the way through from point to point | `sh tools/run.sh bot=cave_vermin_test out=C:/folder` ; `sh tools/run.sh bot=cave_walk wolves=1 out=C:/folder` |
| North from the open sea at the side of home | `GODOT="--fixed-fps 60" sh tools/play.sh play2 aside C:/folder` |
| Over to another water and home again: the start of chapter 2, the mist, a chest and a bed there, saved, fallen, home, over once more | `T=400 sh tools/play.sh waters all C:/folder [to=trial]` |
| Any place of any water from behind him, in one run | `sh tools/run.sh water=south play="tp x,z,yaw[,height]; wait 40; snap name; ..." out=C:/folder` : the height puts him on a floor, a deck or a wall's walk; `sneak 1` bends him, `from x,h,z,yaw,pitch` is an eye of its own until `eye off` |
| Any water's doors, people, ground, lakes, and what hangs in the air | `sh tools/run.sh water=south bot=world` ; `bot=lakes` ; `bot=footing n=25` |
| The map of a water and the sheet of all of them | `sh tools/run.sh water=south bot=charts out=C:/folder [all=1]` |
| The ships and the yard | `T=560 sh tools/run.sh bot=ships most=1500 quick=1` ; pictures: `do yard ...` (`docs/state/boats.md`) |
| The menus, and all that stands on the glass at once (`only=glass`) | `sh tools/run.sh bot=ui_test out=C:/folder pic=1 only=bag,shop [letters=1.3]` (how large he has set the letters and boards) |
| The numbers beside those he strikes | `GODOT="--fixed-fps 60" W=3440 H=1440 T=120 sh tools/run.sh bot=numbers_test out=C:/folder` (`only=light,heavy,open,sweep,shield,arrow,fire,others,choice,fight,trolls`); in a raid with his fellows: `ground=raid place=skarvik hour=17 crew=5 bot=numbers_raid` |
| Health and breath in each of their three places | `W=3440 H=1440 sh tools/run.sh bot=vitals_look how=side\|belt\|corner out=C:/folder` ; `only=places` : in a boat, on snow, in the cave |
| The camp of before the blót, and building opened by it | `sh tools/run.sh bot=camp_test only=camp\|after\|house\|old out=C:/folder` |
| Every portrait on the talk board | `sh tools/run.sh bot=talk_faces out=C:/folder [only=arnor,gorm]` |
| What is heard, scene by scene, in silence | `sh studios/sound/tools/heard.sh C:/folder` (`docs/state/sound.md`) |
| Pictures of one moment | `game/src/shot.gd`, `play="..."` |

- `bot.gd` is what they share: walk there, look at it, press the prompt that begins with these words, chop, make a thing, talk, take a picture, and `want(...)`, which counts a fault.
- A run stops itself after `MOST` seconds or twelve faults. `play.sh` prints what the bot said and every script error once.
- A beast or a thing made in a test is used the frame after, never in the same one.
- A part played by itself gets what a player would have by then (`GIVEN`); the whole run gets nothing.

**Where the window is:** out of sight, at -12000 (`game/src/aside.gd`, since 2026-12-28; until then every test window stood in the upper left corner of Robin's screen, for Godot draws one asked for
beyond the edge back into it). For less than a second after it opens a sliver of 13 by 55 pixels is seen in the lower right corner. `SEE=1` leaves it in sight. A minimized window is not drawn.

## The runes

`T=300 W=480 H=270 GODOT="--fixed-fps 60" sh tools/run.sh bot=runes_test only=rules,combat,utility,gathering`: three at a time, waits, saves, and each rune with and without it, in numbers. `only=odd,places` (`T=500`): each out of a leap, in
water, twice, dying, with its mark gone, with every weapon, in the cave. `only=gain n=24` (`T=500`; `shots=1` only the bow): fights to the end with and without, as the table in `runes.md`; run it when a number changes.
`sh tools/run.sh ground=raid place=skarvik hour=12 crew=3 bot=runes_afield`: in a raid among his own men, and struck down there; `bot=runes_afield only=boat`: aboard.
`W=3440 H=1440 ... bot=runes_look out=C:/folder [only=height,...,bar]`: a strip of each rune, and of the signs beside the bar. `bot=runes_board out=C:/folder`: the menu with none, few and all, by presses, and the arena's. `bot=runes_cairn`:
the cairn on Vardey (`T=300`). `bot=runes_saves`: five old saves.

## A save opened again

`sh tools/play.sh saved all C:/folder` (`game/tests/saved.gd`): he gets things, builds, wakes a rune, takes what grows about him, saves; the game is opened anew from that save and everything is compared. So are the beasts he has killed (one lying, one on the table half cut, one on his back, and the Old Man), which are then used; and last a save without their key is opened.
Winter, boats, building, the rite, things broken off, an hour of coming and going, and chapter 1 whole in one game: `qa_winter`, `qa_sea`, `qa_build`, `qa_rite`, `qa_mid`, `qa_round`, `qa_whole`; `docs/testing/qa-3-terry.md`.
Building on an empty island: `ground=build` with `bot=yard_play`, `yard_house`, `yard_hands`, or `bot=yard_test` from the start screen (`building.md`); any test can have that island with `ground=build`. What is built there by a script is the run's own file and goes with it.
What a wall looks like and where it may stand (2026-12-29): `yard_walls`, `looks_test`, `belt_test`, `cross_test`, `points_look`, `stand_built` on that island, `their_ground` in each water, `sh tools/test.sh joinery_test`; `building.md` says what each is for.
**Look for `!!` in what a run says:** the count in its last line begins again whenever the game is loaded.
The odd cases (struck, fallen, left and loaded in the middle of something, a full bag, the wrong order): `bot=qa_odd`, `qa_chain`, `qa_ch1`; `docs/testing/qa-1-terry.md`.
**A player's own old save, always a copy:** `GODOT="--fixed-fps 60" W=3440 H=1440 sh tools/run.sh bot=old_save save=C:/a/copy.save out=C:/folder` (`old_save.gd`): it is laid among the trial saves and opened; everything he had must be there, every board opens and is pictured, and it is the same after it is written and opened again.

**A run by script keeps its saves in `user://trial_saves/`** (`Play.folder()`), so it can never read, write or delete the player's own in `user://saves/`. The slots below 100 are that run's alone (`run<number>_1.save`) and go
with it, so several can save at once; from 100 on they are the legs of `wayne` and `wayne1`, which go on from one run to the next.
Whatever is to outlive a night at the computer must be a key of `Play.fresh()`: a save keeps no others.

**Script errors count** (2026-12-28): the bot hears every script error itself, in the game or in the play-through, and counts each place as a fault. Before that a play-through whose own
script died halfway ended with "no faults"; only the log showed it.

**A player's own save in a new version:** copy it out of `%APPDATA%/Godot/app_userdata/.../saves` first, then `sh tools/run.sh bot=any_save file=C:/copy/1.save out=C:/folder` loads the copy, goes on for a while, saves and loads again. The file itself is only read.
- **Without a window (`GODOT="--headless --fixed-fps 60"`) building is some twenty times slower** (2026-12-29: a part of `playb` 26 s with a window, not done in 85 without): run what lays pieces with one. The rest of the rules tests are quicker without.
- `sh tools/run.sh bot=bags only=hang,screen,kinds,old,save,shop [pic=1] [letters=1.3]` (`hang` first): the bags, both ways of laying them, at any size of glass, what each is for (`kinds`: asked with the pointer, sorted, picked up), a save from when a pouch had six places. `bot=mended`: what the reports of 2026-12-29 asked for.
- `ground=build bot=wreck` (without the ground he has no building yet): taking down (F while building), every piece of a house. `bot=track` (`only=areas water=south|north` in the other waters): the tracked quests, a new one tracked by itself (`only=taken`), their grounds, the maps. `bot=map_looks marks=1 views="far:300,0,0.9" out=<a folder that is there>`: a picture of the map with every kind of mark on it.
