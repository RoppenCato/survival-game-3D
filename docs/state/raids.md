# Raids and fellows (chapter 2)

Robin, 2026-12-29: "Implement raiding, and create a raiding simulator in the main menu where I can try out different raids. Think through how it will work and whats good gameplay. Do lots of testing."
Why it is as it is: `docs/raid-3d.md`. The older rules of Robin's (`CLAUDE.md`, "Raiding") hold: no waves, no bell, fighting is not the biggest part, nothing is off limits. Every number here is mine (Dale) and none has been felt by Robin.
**The one idea: a place that wakes up.** Nobody knows what he has not seen, heard or been told; everything he takes is one more minute there; he alone says when it is enough.

## Where it is

| What | File |
| --- | --- |
| The place awake: noise, the cry, the line, the beginning and the end of a raid | `raid.gd` |
| Which place, when it wakes and sleeps, what it remembers, his fellows ashore and aboard | `raid_site.gd` |
| The places as data: water.json, "raids" (`tools/world/south_raids.py`), and what is added to them | `raid_places.gd` |
| Who guards it; who only lives there; its dogs | `raid_men.gd`, `raid_folk.gd`, `raid_dog.gd` |
| Loot; fire; palisades, gates, towers, low places, the water gate; barred doors and the ram; the rope and hook | `raid_loot.gd`, `raid_fire.gd`, `raid_wall.gd`, `ways_in.gd`, `hook.gd` |
| The stone jambs of a gateway made square, so that a man goes through | `gateway.gd` |
| What every man with a mind has, whichever side: whom he fights, how he walks there | `wits.gd`, on `net.gd` |
| The battle round him: who holds him, who waits, who is taken up by his fellows; the parts of a place | `melee.gd` |
| Who is with him and whom he fights: the signs over their heads and on the small map | `ui/sides.gd` |
| Fellows: who is his; in the raid; his shield wall; at home | `hird.gd`, `fellow.gd`, `fellow_wall.gd`, `hird_home.gd` with `home_ground.gd`, `home_life.gd`, `home_habits.gd`, `home_talk.gd` |
| Tried from the start screen: the world, the board, the words on G and the card after, the reckoning | `raid_ground.gd`, `ui/raid.gd`, `ui/raid_hud.gd`, `ui/reckoning.gd` |

**The tests' own sky:** `raid_bot.gd` steps only what a raid is made of, to be quick. Until 2026-12-29 the sky was not among it and stood at nine in the morning, so that every "night" raid of the tests was played against daylight eyes: numbers from
before that morning are worth nothing for the night. Whoever steps parts of the game himself steps `main._hour` too.

**The ground men walk on** (`net.gd`) knows beforehand which parts of it hang together: a search for a way that is not there cost 50 ms a step before a shut gate. Who cannot come to a place goes as near as he can and looks over at it.
**It and his body agree on every square** (2026-12-29; before, men and the script player stuck by beds, wells and screens): a way begins and ends on its own side of a thin wall (`beside`); the openings between two pieces of a wattle screen are found as doors are
(`_gaps`; whole back rooms were nobody's ground); and while he comes up to the place the net feels its free squares over with the things' real outlines (`feel`, seven tenths of a millisecond a frame, done in some twenty seconds).

`Foe.team` says the side (0 the beasts and the place, 1 his); `Foe.brain` is the mind (a `Wits`), asked by `foe.gd` for whom he marks, where he goes and what a blow does. How a blow is struck is still `Foes.mind`, one for all.
**A corner is passed** at 0.15 m, or at 0.45 m when nothing stands before the next one, or after 0.6 s near it (`Net.passed`, `Wits._round`): by nearness alone they counted the end of a screen as rounded from its wrong side and walked against it for good; without the last, one circled a corner for nine seconds.
**A way begins where it begins** (`Net.begins`): who stands on no free square, up on a bed or behind a screen's end, goes to the way's first point before the second; everybody skipped it, and one walked from a bed in Skarvik straight against the screen for good. No opening in a screen frees a square that lies in the
house wall behind it (Alderholt).
**Who has been thrust past a corner does not go back for it**, and four seconds about one spot make anyone look for his way anew: five men of Vesterborg stood in one doorway for half a minute, those who were through it wanting in again to the corner they had missed.
**A stroke ends when whom it was meant for is gone**, a man or a door; one stood frozen in his.
**A ring of scripts must not close:** nothing of these names `Ways` or types with `Man` (`docs/godot-traps.md`).

## The seven places

| Rung | Place | Men by day / night | Worth | Meant for | What is its own |
| --- | --- | --- | --- | --- | --- |
| 1 | Skarvey, a hut | 1 | 12 | alone | |
| 2 | Skarvik, a hamlet | 3 | 40 | alone | the silver is in the eel barrel, and five in a purse on the table by the fire |
| 3 | Alderholt, a farm | 4 | 55 | and two | dogs over the silver; meat quiets them; a smokehouse alone; sheep |
| 4 | Kirkholm, a church | 1 | 80 | and three | never locked, by two doors; the silver and the cross on its altar behind a carved screen, a cellar, priests who only pray; five men over the hill three minutes after the cry |
| 5 | Havrestad, a village with a hall | 7 | 95 | and four | a horn that carries 110 m |
| 6 | Torgnes, a trading post | 11 / 9 | 140 | and eight | palisade, gates shut at dusk, a tower, a low place at the back |
| 7 | Vesterborg, a walled town | 26 / 15 | 250 | and ten | a shield wall in the gate, archers on the wall, a water gate; Hemming: his sword and helm are taken from him where he falls, his coat and cloak lie in his chest |

**In the game the hut on Skarvey is Skarvik's** (Wayne, QA, 2026-12-29: he was sent to Skarvik and landed by the hut, 75 m from it): one raid, its man and its chest with the others', one name on the map of places (`RaidPlaces.PART_OF`). From the start screen it is still a raid of its own, the first rung.
Worth is counted in silver's weight; where the silver lies hidden is rolled anew each time. **Rare pieces** (`RARE`): the spectacle helm, the wave sword or the crested helm, one chance in five at Alderholt, a third at Havrestad, nearly half at Torgnes.

## The rules

- **Eyes:** 30 m by day, 11 by night, half in fog, twice as far to him with a torch or by a fire; full 60 degrees to a side, half to 100, nothing behind; bent he is seen from 0.6 of it. It takes a quarter of a second at arm's length, two and a half at the edge: he turns his head, comes to look, then knows.
- **Ears:** a bent step 2 m, a walk 5, a run 10, a clash 22, a dog 28, a shout 30, an axe on a door 32, the horn 110; a wall takes four tenths off, who sleeps hears less than half, one in three sleeps lightly.
- **The cry** goes from mouth to mouth, again every four seconds. One abed needs five to nine seconds and comes without his shield.
- **At peace he walks about there.** What makes him an enemy: a drawn weapon where somebody sees it (a torch, a pick or a rod is none), a hand in their chest, a blow at a door. The gates are shut at dusk.
- **A blow from behind** on a man who has noticed nothing kills. A body in the open is found.
- **A great battle, and in it a fight of his own** (Robin, 2026-12-29: "ideally you want to fight one-on-one or maybe against 2-3 opponents"; the numbers mine; `melee.gd`): one man holds him at a time on still and mild, two in the game itself, three on fierce; a captain
  counts for two, so he is a duel. Two who hold him stand well apart: one comes from the side. The next two to four stand round him at 5 to 7 m, shields up, going slowly about, beating on them, making as if they came; the others are taken up by his fellows, one each, or stand further off. Only who holds him strikes at
  him (and who shoots, and a dog). When one falls, or has had enough of it, the next steps in with a shout a breath later (1.6, 0.9, 0.5 s), rather from the side than from behind him. **Whom he goes for himself is his man at once.** His fellows leave his last man to him, unless he has a third of his health left.
- **A place comes in parts** (`Melee._part_them`): they stand together as their posts lie, six or so in each. The first come at the cry; the next when somebody is within 13 m of where they stand, or shoots at them, or when those who are out have grown few, six seconds after the last at the soonest.
- **The pairs draw apart** over the open ground, and away from him (`Melee._spread`); nobody goes through anybody (`Wits._keep_apart`).
- **A man under his blade** (`RaidMen._gives_ground`): cut twice in a row he goes back a step with his shield up and waits; then it takes a bash, a parry or a way round him. What fellows and guards do to each other is a little over half of what the blow would do to him or from him, the same for both sides (`Wits.AMONG_THEM` 0.55): they are at it longer, and he decides it.
- **Three with shields** and a place to hold stand as a wall. Nothing comes through it from the front; broken by a bash, by going round it, by fire or arrows from behind it. A gap closes again unless somebody goes through it within two and a half seconds; when it burns behind them half of
  them stay.
- **It is lost** when the captain is down and more than half of them: the rest throw down their arms or run. Nobody hunts the last one through a cabbage patch.
- **Doors:** a bar holds 8 blows of a light axe or is lifted with a blade in 3 seconds, quietly; a lock 10; a gate 36, or six swings of a log with four men at it. A gate is opened from within with E. Whoever of theirs is inside lifts his own bar and comes out.
  A bar he has lifted with his blade is not laid again while the raid lasts (it was, by those inside, in the same instant).
- **Nothing goes through a wall:** no blow, no hand in a chest, no bar of health seen (`Houses.between`).
- **Up on a wall by rope and hook** (`hook.gd`; Robin, 2026-12-29: "it should be climbing up to the top, not over the whole wall and down on the other side. There should be hookspots you can see that you can hook on"): on every wall with a walk stand a few small hoists, a beam over the edge with an iron ring
  in its end, seen from afar against the sky and with the game's own rim of light when he is near enough: 24 m apart on walls of stone (eight at Vesterborg, the rest on Steinborg's walls), 16 m on a palisade, where a step of boards behind the logs and a ladder down from it are made with each (seven at Torgnes). They are laid out by rule
  (`Hook.lay`, `Hook.palisade`): level ground to throw from, not by a gate, a tower or a stair. E throws within 6.5 m of the foot; the hook flies, catches and rings, he runs to the rope and climbs at 1.9 m a second; who keeps on goes over, who lets go of the key hangs with his eyes at the edge and looks, as long as he likes. Then he **stands on the walk** and goes where he will: along it, down
  a stair, a ladder, by the rope again on either side (E, the side he looks to), or he leaps. The rope hangs where he left it, one at a time. Struck, or letting go (Space), he slides down it and is not hurt. Nobody follows him by it. Kirkholm's and the city's churchyards have only low walls, which he jumps.
- **Guards on the walk** (mine): who sees him on the rope runs along the walk and cuts it in a second and a half; one with a spear fights him up there and does not leave the walk; thrust off it he is dead. While he fights up there the eye steps to the open side, not in among the battlements (`view.gd`, `_battlement`). Vesterborg has two archers over the gate and two spearmen, by night one of each.
- **Over the low place in a palisade his men follow him** (mine, 2026-12-29: folk speak of the gap at the back of Torgnes, and they stood without): one at a time, twelve in a quarter of a minute, out again the same way; not with a load (`Fellow._by_low`).
- **Three quiet ways into Vesterborg by night:** the rope; the water gate, whose grate comes down at dusk to three quarters of a metre over the water, so that a boat stays out and a swimmer does not (a slip of boards leads up out of the basin); the small gate in the east, whose bar a blade works up in six
  seconds, behind one man on watch. The main gate is opened from within for the others. **The loud ways:** the ram, the axe, and a lit torch laid at the foot of a gate (E): it stands 42 seconds, heard and seen all the while.
- **Fire:** a lit torch thrown on thatch. It climbs from piece to piece; a hall falls in in about two minutes and what is in it is lost; the place's people leave him to put it out, and four of them cannot when it has caught well. Not in rain; turf and boards do not burn. The villages' own houses, each in one shape, burn as well since 2026-12-31 (`docs/state/world.md`, "They burn in a raid").
- **Loot:** small things go into the bag at once. Great things are carried in the arms, weapon away, shield on his back, at 3.3 m a second. The hall's chest and the bell take two: alone he drags them at 1.8, and the nearest of his men takes the other end by himself.
- **What is under deck is brought ashore** at home and by the quays of Steinborg and Skuggaby (`RaidLoot.QUAYS`, 150 m), never by a beach he has robbed.
- **Away** is 45 m from where the ship lay (or "Sail" by her, in the trial). What is aboard counts. **If he falls** with a fellow standing he wakes three steps up the beach from the ship, they about him, and what he had in his arms is lost; alone they push his ship off with him in her: he wakes in his bed if he has one in this water, else at the helm 110 m out, and the place keeps its things (`RaidSite.adrift`).
- **The place remembers** (`Play.S.guarded`): its dead, its empty chests, its broken doors; on its guard for 4 days, whole again after 12; word goes 900 m and lasts 2 days there. `Play.S.raids` is what the quests and the talk ask.
- **From a tower** (`Fight.PAST`, `RaidMen._free_shot`; mine) an arrow goes out past his own tower's posts and is held when the next tower or the walk of the wall is in its way: outwards he reaches all round, inwards the gatehouse shelters who stands close behind it.
- **Saved in the middle of one** (`RaidSite.keep`, from `Play.pack`; mine): what he has is gone from the place and still counts as taken, what he has not found lies where it lay, those who fell are not there, the doors he broke are off. The others stand at
  their posts again, on their guard, and his men sit in the ship until he calls them. Whoever sails from there has raided it.

## His fellows

Twelve persons of Lorne, LD's (`waters.json`, "fellows"). They stand where the story puts them (`Hird.waiting`) and join in a talk (`Hird.words`), each on his own terms (`Hird.HOW`, `PAY`). Dressed by how many raids they have come home from.
**G gives the word**, the number says which: with me, hold, at them, the door, carry, to the ship, and from three shields on the wall. Until he has said "carry" a first time, one of them asks whether they shall, once a raid, when something heavy lies there and all is quiet (`Fellow._would_carry`). They sneak when he sneaks and strike when he has struck or been seen; his blade and arrow go past them.
**Tola at Havrestad** is a thrall: when the cry goes she kneels where she is; E cuts her loose while nobody who bears arms has her or him in sight, or none is left standing, and she takes up what lies there and is his (`RaidFolk` temper "thrall", `Fellow._loose`).
**His shield wall** has its shields up before anybody is there to fight, goes before him at his walk and waits for no straggler; a man pushed aside by a stone lets him by only when he is upon him.
**His men are known at a glance** (Robin, 2026-12-29: "It needs to be easier to see which hirdmen are with you and who you are fighting against"; how is mine): all wear yellow, which nobody who fights against him does, and bear the shield he has painted for himself (`Play.S.paint`; a guard whose board would be the same has another). Over the head of each stands that
shield, small, in a yellow ring as long as his health, his name when he looks at him; over those who hold him a red spearhead that points down at them, with what is left of them, the one his next blow goes to larger, edged and named; over those who wait a small dull one, over an archer as he draws. Round and pointed: told apart without their colours. None on folk and
thralls; none lies on another; they are on the glass, so night and smoke take nothing of them. On the small map yellow rounds and red points. Only in a raid or when his fellows fight.
**They never hold him** (Angus, GD, 2026-12-29: "the hero is never stopped by a fellow"): who is before him as he goes steps aside at 4.6 m a second, or goes on before him out of a doorway; when they touch, only the fellow is moved. None stands in a doorway or
before his eye. Into a house under 34 square metres nobody follows: they wait two paces off its door, their backs to it.
One who falls lies until somebody helps him up (E, or one of them when it is quiet). Who lies there when the ship goes is lost for good.
**They speak at sea**, by turns, every 50 to 85 seconds (`Hird._talk`): Lorne, LD's lines for the sea, the storm, the cold, land in sight, and each one's own.
If he falls on a raid and wakes in a bed on another island, his ship comes after him.
At home they live by what he has built there, in errands as the villages' people do (`villages.md`, "The people at his own home"); they come aboard when he sails and sit at the oars.

## The trial on the start screen

"The raids": the place with its picture, men, worth and how many it is meant for; hour, weather, by shore or by land; which of the twelve and how armed; what is in his hand and on him; how hard. Then the reckoning with Again, Another, Start screen. Nothing of it is saved.
From the command line: `sh tools/run.sh ground=raid place=skarvik hour=23 sky=fog by=sea crew=3 arms=axe wear=mail hard=hard`.

## How raids go now (night to 2026-12-30; `raid_plays`, 68 raids by the player of script, four of each; nobody has felt these numbers)

Hardness "game". Home: how much of the place's worth came aboard; lost: fellows left behind, on the average; lasts and blows: how long a man he fells himself stands, and how many cuts it takes (long times are men his fellows are at as well).

| Place | Manner, fellows | Home | Minutes | He fell | Lost | A man lasts | Blows |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Skarvik | careful, alone | 70 % | 5.8 | never | | 1.0 s | 3.0 |
| | bold, three | 47 % | 3.3 | never | 0 | 1.6 | 4.0 |
| Alderholt | careful, alone | 63 % | 6.1 | never | | 1.8 | 3.5 |
| | bold, alone | 37 % | 3.1 | never | | 2.5 | 3.4 |
| Kirkholm | careful, alone | 61 % | 3.5 | never | | 1.9 | 5.0 |
| | bold, three | 78 % | 1.0 | never | 0 | 1.8 | 5.0 |
| Havrestad | careful, three | 72 % | 5.1 | never | 0 | 3.2 | 5.8 |
| | bold, three; six | 72; 78 % | 5.1; 4.5 | never; 1 of 4 | 0 | 15.4; 5.0 | 4.5; 3.8 |
| Torgnes | bold, three | nothing | 1.0 | driven off | 2.8 | 5.9 | 4.4 |
| | bold, six | 25 % | 3.6 | 1 of 4 | 2.8 | 10.0 | 3.6 |
| | bold, eight | 47 % | 6.2 | never | 0 | 17.7 | 4.3 |
| | careful, six | 17 % | 8.0 | 4 of 4 | 0 | 4.5 | 3.9 |
| | careful, eight | 58 % | 9.6 | 1 of 4 | 0 | 4.2 | 4.0 |
| Vesterborg | bold, six | nothing | 1.3 | 2 of 4 | 4.0 | 5.0 | 4.0 |
| | bold, twelve | 57 % | 3.8 | 4 of 4 | 0 | 3.3 | 3.6 |
| | careful, six | 47 % | 7.3 | never | 0 | 3.7 | 4.7 |
| | careful, twelve | 44 % | 8.4 | never | 0 | 1.7 | 3.8 |

**After the weapons' new paces (2026-12-31, Lloyd):** Vesterborg, bold, twelve, three seeds of four raids each, beside the same twelve with that morning's paces: home 52 % (52), 4.0 minutes (4.5), he fell in 8 of 12 (9), no fellow lost but in one raid, where all were (before: five men, in three raids); he fells 10 men himself (8), each after 2.5 blows (4.3). At him 1.3 on the average (1.3), three at the most, now and then four; never four for more than a hundredth of the time. So it is still a fight against one to three.

**Against before** (Vesterborg, bold, twelve): a man lasted 1.1 to 1.9 seconds and 2.5 to 4.1 blows. One of his cuts bites 1.0 to 1.1 men (1.1 to 1.25 where he runs into the wall of Torgnes).
At him, that is within four metres and after him, are 1.0 to 1.25 on the average and three at the most, once four; at Torgnes 1.3 to 2.0 and now and then five, for there he runs into a shield wall five men wide. They too take turns: no more strike than may hold him.
**Among themselves** a blow does 0.55 of its harm to either side (`Wits.AMONG_THEM`, mine): three against three are at it for 32 seconds (19 before) and either may win (14 and 10 of 24, `sides_test`). Nobody is the stronger for being his.
**Still short of the aim:** a raid is meant to take some twenty minutes and takes one to ten; the player of script knows where everything lies and looks at nothing. A man alone or without a shield still falls in two seconds: it is those with shields and the captain who are a fight.
Fellows are lost only where there are too few of them; with as many as the place is meant for nobody was, in 36 raids: it may be too kind.

## How raids went before that (2026-12-29; `raid_plays`, 244 raids by the player of script; nobody has felt these numbers)

Home: how much of the place's worth came aboard. Careful: by night, bent, away when he has some six tenths; bold: at noon, straight in; greedy: by night, everything.

| Place | With | Careful | Bold | Greedy | He fell |
| --- | --- | --- | --- | --- | --- |
| Skarvey | alone | 100 %, 0.7 min | 86 %, 0.4 | 100 %, 0.7 | never |
| Skarvik | alone | 71 %, 6 min | 59 %, 2.5 | 93 %, 6.4 | never |
| Alderholt | two | 58 %, 6.7 min | 58 %, 4.4 (alone 23 %) | 73 %, 7.7 | alone by day, twice in three |
| Kirkholm | three | 66 %, 3 min | 78 %, 1.5 | 100 %, 5.1 | never |
| Havrestad | four | 64 %, 3.7 min | 72 %, 4.4 (with two nothing) | 94 %, 6.9 | once in four by day |
| Torgnes | eight | 57 %, 9.8 min, half or more 12 times of 13 | nine 52 %, 4.7 (six: once nothing and all six lost) | 59 %, 9.6 | one time in four or five |
| Vesterborg | ten | 42 %, 8.5 min, a man lost | eleven 56 %, 4 (eight: nothing, seven lost) | 60 %, 8.2 | seldom with ten or more |

**Vesterborg by night, by each way in** (15 men; worth 234): with ten by the small gate 142 to 150 in five minutes, by the burnt gate 91 to 149, by the water 68 to 100 and by the rope 79 and 86, once 13 (he opens the great gate from within for the others). With three by the rope 101. **Alone** the small gate brings 65 to 142 home (once nothing), the water gate 26 to 88 or he falls, by the rope he
falls nearly always, at the burnt gate he is driven off. The rope lies on the raid board from the start. Careful raids there stay a little under the half that was the aim.

**What was changed because of it:** Skarvik got its purse; Torgnes is meant for eight, not six, and two of its men are away by night (six were beaten off every other time); the corner rules above; fellows over the low place.

**Frame time** at Vesterborg with twelve fellows, all awake, 3440 by 1440 (`raid_frames`; old and new code in turn, four and five rounds, the card and the processor shared with others, so only the comparison counts). Robin, 2026-12-29: "its slightly laggy". Milliseconds of our own code, the middle of the rounds: Measured once more on everything put together (2026-12-30, three rounds in turn): the fight 38, 30, 51 a second before, 43, 43, 62 after; `raid_frames` sets him in the open since then, not in a room.

| | Before | After | One in a hundred, before | After |
| --- | --- | --- | --- | --- |
| When they cry out | 7.7, 8.4 | 5.8, 6.2 | 20 | 11 to 12 |
| The fight | 7.2, 8.3 | 5.2, 5.5 | 14 | 10 to 11 |
| Later in it | 6.4, 7.5 | 4.8, 5.0 | 11 to 12 | 10 to 11 |

A third less in the thick of it (28 and 34 %), a quarter at the cry. The men alone (`Beasts.tick`) went from 4.7 to 2.1. What is left is mostly not the raid's: the sky 0.45, he himself 0.43, the eye 0.23. Part of the gain is that thirteen of them are at it at a time and not twenty.
**How** (all mine): a man further than 16 m off with nobody at him, or further than 20 and between two blows, thinks and picks his step twenty to forty times a second and **glides between** (`Foe._glides`, `_coast`); the picture eases into what the true step was otherwise (`_slip`), so that he goes no less evenly than before (`raid_glide`: 1 in a hundred pictures uneven, 7 without any
of it, for they step aside for each other). His limbs are posed by the clock and not by the picture, and since 2026-12-31 glide from pose to pose (`Foe._show_man`; how: `figures.md`, "Those further off"): ten times a second beyond 45 m, thirteen to 45, seventeen within 26, thirty in a blow, sixty at the hero's side. Ways are sought on a thread beside, one after another (`Net.ask`): they took up to 30 ms of one picture. In a fight the ground is felt over at a fifth of the pace.

## Tests

All with `GODOT="--fixed-fps 60"`; those without pictures run `--headless` as well. **`sh tools/qaall.sh C:/folder raid_`** runs a dozen of them, each with its right place, hour and crew (they stand there and in the head of `raid_town.gd`).

| `bot=` | What |
| --- | --- |
| `raid_first`, `raid_crew`, `raid_doors` | one guard and what he sees and hears; fellows and every word; every way through a door |
| `raid_melee` (`hard=`, `crew=0`; with `crew=6` the signs) | eight about him: how many hold him and who strikes; the ring; a parry to the side and the answer; whom one cut bites; the signs of both sides by day and night |
| `raid_over` (`all=1`: every beam of the south) | up at every beam and along the walk, down without and within; hung there, struck off, let go, cut down; a guard who cuts the rope, one who fights him on the walk |
| `raid_water`, `raid_fall`, `gates_test` | in by the water gate at night; he falls and they bring him to the ship; every stone gateway can be walked through |
| `raid_cover crew=0` | the share of the open ground that is hidden from the guards' posts, standing and bent, and how far it is to the loot and between the posts: run it before and after anything is set down in a place |
| `raid_reach`, `net_at at="x,z;x,z"` | rooms and chests nobody can come to; the net drawn round a spot, with what stands there |
| `raid_town only=` gate, low, dog, horn, fire, church, hill, line, tower, jarl, streets, two, breaks, purse | what is each place's own, each part on the place made anew; `low` by night with `crew=6`: his men over it after him and back |
| `raid_loose` (with `chapter=2`) | the hut belongs to Skarvik; Tola in the middle of a raid |
| `raid_room` (`big=1`: the great ones too, the church) | six fellows behind him into every small house, with and without a barrel, and through each gate both ways: he is never held |
| `raid_alone` | he falls with nobody by him; what the place remembers, and when it is whole again |
| `raid_saved` | saved in the thick of it, a fellow lying and a chest in his arms: who lay lies, the chest is at his feet, nobody is lost |
| `raid_half` | the game saved and opened again in the middle of one: twice, then he sails; and once more, and he falls |
| `raid_frames` | the frame rate with a whole place awake |
| `raid_glide` | those further off, who think more seldom than the picture is drawn, go as evenly as ever |
| `raid_rope` (`chapter=2`) | up the great city's wall with no raid about; saved on the rope and on the walk and opened again |
| `raid_see`, `raid_ways` | each place looked at; he walks from everywhere to everything, and nobody sticks |
| `raid_game`, `raid_way` (with `chapter=2`) | from his home to Skarvik and back; from Steinborg's quay with those who join there, and Onund's word after |
| `raid_start`, `raid_again` | from the start screen and back; raid after raid from the board |
| `raid_plays n=21` | raids by a player of script, careful, bold and greedy; `python tools/raids.py <logs>` counts them |
| `raid_test`, `hird_test`, `sides_test` | the rules one by one |
