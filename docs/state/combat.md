# Fighting and beasts: how it stands

Ross, 2026-12-28. Everything here is **Built**; nothing is Checked. The numbers are measured by script; how it feels in the hand is Robin's to judge.

**Robin, 2026-12-28:** "Work on the combat so it feels snappy and thrilling. When hitting or get hit you should 'feel the impact'. Its important it feels good." No shake of the picture, ever.

| File | What |
| --- | --- |
| `game/src/fight.gd` (`Fight`) | His blows, guard, parry, dash, bash, bow; what a blow weighs (`FEEL`); carrying, the table, butchering |
| `game/src/swords.gd` (`Swords`) | The sword's three cuts at their own pace, and how a stroke is carried on (`carried`) |
| `game/src/stance.gd` (`Stance`) | Poses laid over the figure's movement: spear, fist, bash, torch |
| `game/src/foes.gd` (`Foes`) | Wolves, the Old Man, men: tables `FOE`, `MEN`, `WAYS`, and how they think |
| `game/src/foe.gd` (`Foe`) | One creature: where it is, being struck, thrown, falling. Its figure is Keith's |
| `game/src/beasts.gd` (`Beasts`) | Who lives where, coming back; boar, deer and livestock |
| `game/src/kin.gd` (`Kin`), `digest.gd` (`Digest`) | What the beasts of the south and the north have more; where an arrow goes in; the stag at bay. What he eats while hunted |
| `game/src/edge.gd`, `bits.gd` | The blade's sweep, the marks, the parry's ring; blood, splinters, sparks |
| `game/src/arena.gd` (`Arena`) | The ring for trying fights |
| `game/src/rune_combat.gd` | What his runes make of a leap's blow, the heavy blow, the parry, the bash and the shot: `runes.md` |

## What a blow is

- **The same frame, and one press is one blow:** a press starts the stroke in the frame it comes. Let go within 0.07 s, sword, knife and spear strike a light cut 0.13 s after the press. Held longer, the blade waits drawn back (`FEEL.gather`), and by 0.20 s it has become the heavy blow, half strong; full at 0.36 s, when the blade catches the light at its point with a tick of sound. Never a light cut first and then the heavy one. A press up to 0.32 s too early is kept and answered (0.42 with a slow weapon). A dash breaks out of any blow after one frame; the guard and the push 0.1 s after the blow has landed.
- **Each kind has its own pace** (Robin, 2026-12-31: "Dagger is waaaay to fast. Maybe dagger should be the speeed of the sword, and the sword be slowed down by half?"; the numbers mine): hammered, the knives (tusk dagger, short seax, seax) land 2.9 blows a second, which was the sword's pace, the sword 1.4. **The first blow answers the press as soon as ever**; what is slow lies between the blows (`swords.gd`: `sword1` to `sword3`, `swordHeavy`):
  the cut itself is the old one, as fast as it was; it is carried through, and what follows it is drawn round from where the last one ended (`lead`, about a quarter of a second), so the blade never stands still in a row. A press that comes late starts later in that drawing back (`o.began`), one after a pause at the cut. `next` in `STROKE`: so long after it has landed the next may begin.
  **He is not held by it:** while the blade is only drawn round, a guard, a push and a dash come at once, and the blow that is let be has cost nothing (`Fight._lets_be`); 0.28 s after a slow blow his legs and his eyes are his own (`FEEL.eased`); a guard put up forgets the press that waited (`fight_test only=pace` holds all of it).
  **Changed with it, so that the order is not absurd (mine):** what takes both hands was quicker than the new sword and has 1.2 to 1.3 a second (it was 2.0 to 2.5), axe, pick and club 2.2 (2.9), each harder by as much. Spears as they were (2.8); chopping and mining as they were; no foe's or fellow's blow is changed, they have paces of their own (`ways.gd`).
- **What a slow blow is worth** (mine): a sword's takes twice what it did, costs 10 breath (it was 5) and throws somewhat harder; over time all of it is as before, a little under. Held, it is the heavy blow at 1.4 and 2 times a common one for 20 breath (a knife's and a spear's 1.6 and 2.4 for 12, as before). A leap's blow is 2.1 times (2.5 for the quick ones).
  Since it counts as two of the quick ones (`beat`), a boar, a wolf, a man and the shields answer whoever only hammers with it as soon as before. **The knives** bite 2 to 2.6 times as deep into one who stands open or has noticed nothing, and mail counts half as much again against them otherwise (`slight`): a choice beside the sword, not a better one.
- **The blow lands where the blade is:** the edge is followed through its sweep, and the mark is put where it met them. He steps in up to 1.05 m by himself, so a light blow finds a foe 2.9 m off.
- **The held breath** (`FEEL.stop`): 0.055 s for a light blow, 0.095 the last of three, 0.12 a heavy, 0.065 a killing one (Robin, 2026-12-28: half as long as it was; the slow time after the last one falls is halved too). A slow weapon's light and last blows hold it a third longer, a knife's a little shorter (`stop`), and the air sounds lower at a sword, higher at a knife. It begins 0.018 s after the blow (0.040 when he is struck), so what is held is a body already giving.
- **Along with it:** the struck one blinks pale, shivers and is thrown the way the blade went: back and to the side, head and shoulders first, with a step to catch it (table below); a thrust or a push sends him straight back; blood or splinters; a sound; the eye goes 5 to 34 cm nearer, once, and glides back.
- **The sweep** is never narrower than 20 cm as he sees it (30 for the strong ones), with a dark rim, so that it shows on grass; on snow it is blue-grey.
- **One blow is one man's** (Robin, 2026-12-29: "i just end up aoe slashing everything with my sword til they die"; the numbers mine, `Fight.SWEEP`): he whom it is meant for has it whole; of a sword's cut 30 % is left for a second and nothing for a third (axe 25, pick 20, club 30); a last or heavy one gives 45 and 20.
  The long and the great weapons go through more of them (60, 35, 20 and 75, 55, 35), at their price in breath and time. A raised shield stops the blade there. What is left is a graze: a mark and a sound, no held breath.
- **The flow** (Robin, the same day: "Its cool you can attack and parry someone that comes from the side, effectively doing like a combo"; `Fight.FLOW`, mine): whose blow he has just parried stands open, and for 1.3 s the next stroke goes to him wherever the player looks, at no breath and a fifth quicker, 7 % more with each parry within four seconds of the last (three at the most); from the second in a row he
  also gets six breath back. The stroke after that is again for him he looks at.
- **The chain:** sword and spear have three blows, the third stronger. Held left is the heavy blow (sword and spear). Axe and pick chop on what is in front (`Gather.strike`).
- **The guard** (its shield snaps home in 0.15 s to look at, `figures.md`)**:** raised 0.24 s or less before a blow it throws the blow back (0.19 against the Old Man): a ring, slow time, the foe opened. Earlier it is taken on the shield, or on the blade for more: the foe's blade stops at the board and springs back.
- **The dash:** no blow finds him while it lasts; begun 0.20 s or less before one it is a perfect one: time goes slow, dust stands where he was, and whoever struck stumbles on after his own blow, stands open for 1.2 s and has no second blow ready.
- **Being hit:** he is knocked the way the blow went, blinks, and the edge of the picture on that side goes red for a moment. For 5 s after it he wins health back by striking one who stands open: 35% of what he deals, up to half of what he lost.
- **The numbers** (`ui/numbers.gd`; Robin, 2026-12-30: "I also want there to be numbers when doing damage, so you can see how much damage you do. I think that was in the 2D version."): what a blow of his took, rounded, springs up beside the one it met, pops, goes up and is gone in 0.95 s,
  as in the 2D game (`num()` in `reference/2d/src/combat.js`). The rest is mine. Bone for a blow, larger for a heavy one, gold where it bit deeper than such a blow does (one who stands open, from behind or unseen, an arrow in head, neck or heart, a troll on his knees struck in the head), small and pale for a graze,
  orange for what burns, in lumps of four. Only his own blows, arrows, throws and fire are told, never his fellows'; a shield that holds gives none; trees and stones none. What only kills (from behind on one who noticed nothing) says what the man had, not the great number behind it.
  A number goes with the one it is told of, beside the head, at a troll's side 2 m up, first on the side the blade goes to and the next on the other. It keeps clear of him, of health and names over heads (outward) and of other numbers (upward). The settings, "Damage numbers": what you deal; and what you take as well (red, pale off his shield); none.
  It hangs on `Foe.hurt` and the trolls' own (`UiNumbers.dealt`, the blow's `o.tell`, `o.deep`): a new `hurt` of a creature's own has to call it too.
- **The kick** (left while guarding, no shield on the arm; Robin, 2026-12-28): the sole into a man's belly, a low one at anything no taller than 1.25 m. 4 of damage, throws as hard as the bash, 0.85 s before the next. With the bow in hand
  right and left stay draw and loose. `STROKE.kick`, `kick_low`; pictures: `bot=hero_moves only=kick`.
- **The bash** (left while guarding) with the shield, sprung with both feet and landed on the front one; **with a torch lit the fire is thrust at them** and a beast burns and runs, with small flames on its back and their light round it.
- **The bow:** right draws (1.5 s), left looses. An arrow in the air is drawn 1.35 times its size with a pale streak behind it, his and theirs (`trail.gdshader`; Robin, 2026-12-28: "Its hard to see you are shooting anything").
- **How things fly** (`flight.gd`; Robin, 2026-12-29: "the arrow should go more straight than it does now. Its too bendy"; of the throwing axe: "it flew across the map, very far"): each thing is sent so that it comes to the place under the mark
  up to a distance of its own (`sure`: bow at full draw 45 m, crossbow 60, spear 22, axe 15) and falls short beyond that. Until then everything was sent in an arc to a place 90 m off whenever only sky or a far hill lay under the mark: that
  was the bend in the arrow, and the axe flew 84 to 105 m. Bow 66 m/s (it was 42), crossbow 82. An axe comes down 24 to 33 m off at the most on level ground, a spear 40 to 48; from a height farther.
  The mark stops at the first thing under it: a beast, a tree, a stone (its real shape), a wall, a roof, a built piece, the cave's rock, the ground. **Wood and earth hold what strikes them, stone and roofs throw it off** and it falls and lies there.
  What he threw never stays higher than 3 m, nor where he cannot go, and never comes to him sooner than 0.7 s after it has landed.
- **How sure his hand is** (`Flight.shaky`; Robin, 2026-12-29: "Aim should be worse when moving and shooting"; the numbers mine): standing, an arrow drawn full goes where the mark points. Going, it strays 2.4 degrees at the most, 1.3 in the middle
  (a metre at 25 m at the worst); in a leap 4.3; half drawn 0.4. The mark opens just as wide as it may stray, in 0.2 s, and has closed 0.5 s after he stops. The same for the crossbow and for what he throws. Until then it made no difference.
- **Thrown** (Robin, 2026-12-28; `Fight.THROW`, `throw_it`): the **spear** with the right button held and then left, with or without a shield; the **throwing axe** (2 wood, 1 stone, `Arms.RECIPES`) with left alone. The eye comes over his
  shoulder once the button has been held 0.28 s. A spear does 2.6 times a common blow, the axe 16. It finds whoever stands within 6 degrees of the mark (18 without aiming, when he stands within 5 m; less further off). What has struck somebody falls down by them; what
  has missed stands in the ground or the wood (`Lying.stuck`, in the save). It is back in the hand that threw it as he walks by it. With a spear in hand there is therefore no bash.
  With the last axe gone the hand's place is empty; what lands in it next (one he picks up, a gift) is in his hand at once (`Play.stow`), or he stands with empty hands if it is no hand thing.
- **A blow out of a leap** (Robin, 2026-12-28; `Fight.LEAP`, `_from_above`): left in the air. Three times the breath, 2.5 times as hard (2.1 with a slow weapon), and it lands as his feet do; it carries him up to 2.6 m to whom he means. Axe, club, pick and what
  takes both hands slam: whoever stands by is put off his feet for 0.45 s. Sword and spear are driven in point first. Less than 0.17 s above the ground it is a common blow.
- **The other weapons** (`arms.gd`; Robin, 2026-12-28: "so I can try them in the Arena"): Dane axe, great mace, two-handed sword (both hands: no shield, no torch), morning star, seax, crossbow (loads itself in 2.2 s once he
  stands still; if he goes he lets it be and begins anew). They were in the arena only until 2026-12-29; since then they are in the game as well (chapter 2: forged, bought of Skjalm or taken), with the swords, axes, spears, javelins and the mace that came then: `docs/state/arms.md`. The numbers are mine.

## Those he fights

- **A raised shield stops everything from the front** (Robin, 2026-12-28: "shouldnt take damage from attacks. You need to shieldbash to break his shield or circle round to hit from the side/back or wait til his shield is down";
  `Foes.behind`): the hardest blow, a leap, an arrow, a thrown spear. It covers 57 degrees to either side. Beaten aside by a bash or a kick it stays down 2.4 s. A man holds it up 1.3 to 2.5 s when his man is near, lets it hang 0.9 to
  1.9 s, puts it up when he sees a blow begin (as often as his `block` says), turns only 2.4 radians a second behind it, and never strikes from behind it. The first time a blow is stopped so, one line says what to do.
- **What strikes glows softly when a guard put up now would parry it** (Robin, 2026-12-28; `Foe.ripe`, `Edge.ripe`, `ripe.gdshader`): it swells for 0.2 s and is full through the parry's own time. Hidden behind his back only a trace is left.
  It is full at the moment the guard will do, not before: at three quarters it is still 0.05 s too early. What a slow picture is late with goes on into the stroke, so that it holds at thirty pictures a second as well (12 of 12; it was 12 of 17).
  Counted by script: a guard put up as it is full parries men, wolves, the Old Man and the boar (`bot=arms_test only=ripe`).

- **Their blades leave a sweep too** (`Edge.cut_by`): the same strip as his, thinner and dull, and only from 0.08 s before the blow counts until it can no longer hurt. Where it shows is where to guard.
- **What a man strikes with is at the body when it counts** (`MEETS` in `foes.gd`, one distance for each weapon): he comes on until it is, and a blow that falls short does not count. A stroke begun from far off goes slower, by 0.2 s at the most, so that the blade comes when he does (`_waits`); the glow for the parry reckons with it. A changed stroke of Keith's can move it: test part `points`, and a look from the side.
- **Every blow is told:** a drawing back of 0.34 to 0.98 s, seen and heard; it falls where it was aimed, and leaves them open after. (Second blows of a chain come after 0.20 to 0.24 s.)
- **They wait their turn:** two at once, men's blows at least 0.55 s apart, the others circle.
- **A player who only hammers is answered:** after three quick blows (a slow one counts for two) one more of them comes, sooner; a man stands the next light blow and answers it; shields go up more often; a cut wolf leaps back out of reach.
- **Wolves** (Robin, 2026-12-28: "need to do more damage and have more health"; 2026-12-29: "very easy to kill and deal very little damage") go round him and come in from where he does not look; a bite that has gone home is let go at once and the wolf is out of
  reach again; one that is cut springs back, the second cut in a row always, and is in again at once; one he walks at comes the sooner. They keep 7.5 m from a held torch. **The Old Man:** a paw, a slam that shakes the ground round him, a rush from 5 to 9.5 m; a light blow does not stop him.
- **The boar** says that it means to run at him: head down and thrown from side to side, a forefoot tearing up earth, two snorts. It takes 1.25 s the first time a boar does it, 0.90 s after that; then it comes straight. Stepping aside leaves it open for 1.15 s, a parry for 1.9.
  Who only hacks at it is answered: quick cuts do not hold it, after the second it swings its tusks (told for 0.52 s), and one cut while it scrapes is upon him the sooner. When it has hooked him it trots off for room and runs at him again. A blow that takes a fifth of its life or more checks it, once in 2.6 s.
  **If a tree, a stone or a post stands in its way it runs its head into it** and stands swaying, open for 1.5 s; the tree shivers and drops leaves, bark or splinters fly. Nothing in the game says so: it is there to be found.
- **The deer** hears him at 4 m standing, 5 sneaking, 9 walking, 16 running, 20 sprinting; the wind counts for a third, and one that has fled him hears a third better for 40 s. When one runs those within 14 m of it run too, in bends, until he is 38 m off; an arrow that strikes within 3.5 m sets it off,
  within 12 m it lifts its head. Wounded it slows, and leaves blood on the ground to follow. **A stag, or a reindeer bull (two of five), that is wounded and has him within 5 m may turn at bay** (`kin.gd`): antlers down, a foot scraping for 0.85 s, a rush of three metres, and off again.
- **Where an arrow or a thrown blade goes in counts** (`Kin.PLACE`), for beasts only: head twice, behind the shoulder 1.75, neck 1.5, breast 1.25, back and belly 0.9, haunch 0.75, leg 0.55. One that has not noticed him takes more besides, as before.
- **What he eats while hunted does its good slowly** (`digest.gd`), 5 health a second; at peace all at once, and what is left comes when the fight is over. The healing drink always helps at once.
- **The farm's beasts** are never hurt: they shy from a blade and run.
- **Where they fight:** in the shallows a blow, a fall, the Old Man's slam and a perfect dash throw up water, on snow and ice a cloud of snow (`Bits.under`, `Bits.cloud`).
- **Whoever hunts him comes after him** onto the beach, into the water as deep as it can stand (`Beasts.WADES`: a boar 0.35 m, a wolf 0.45, a man 0.8, the Old Man 1.0) and out on the ice. At peace the beasts keep 4 m from the shore. In water a beast carries its head high.
- **What hunts him in vain gives him up** (Angus, GD, 2026-12-31; how is mine). Whoever has not come nearer by 0.3 m for 4 s while he stays within 4 m of where he stood goes round, to one side for 2 s and to the other; after 8 s it goes home, and leaves him alone for 15 s, unless he
  strikes it or goes elsewhere (`Beasts.in_vain`, `round_it`, `lets_be`). It holds for wolves, the Old Man, boars and the ring's men; not for who shoots, a wolf that minds the torch, one that waits its turn beside others, trolls, or men in a raid (they have minds of their own). Behind a wall all round him, from 12 m off:
  a wolf goes after 11 s, the bear after 15, a boar after 19. In 504 fights with beasts in the open (`beast_test only=duels`) none ever gave him up, and what they cost him is as before.
  How it came up: a walk by script through the cave (`wayne1 cave seed=9`) where he and the last wolf stood an hour. It was the wolf: it hunted and ran on the spot between a stone 0.6 m thick and the rock, a gap narrower than itself, since the cave's way knew nothing of the stones (`docs/state/world.md`); he, by script, pushed at the rock on the other side.
- **How a beast falls and lies** (`fall.gd`, anew 2026-12-30 after Robin's "The wolfs legs acted weird when it died"): one heavy trunk with legs, neck and head on joints that bend the way they may and no further; how it hangs on his shoulders is `borne.gd`. The whole of it, with what was counted: `docs/state/figures.md`; the test is `bot=carcass`.
- **The dead** lie where they fall: on the ice, or, where the water is too deep to lie in, half under at the surface, going up and down with the waves (`fall.gd`). A shield floats, iron sinks. Grass is pressed flat under a dead body, and under him when he has fallen, and rises when it is gone.
- **The hunt's end:** take up, carry, lay on the table with E, butcher with a second E; broken off, it is gone on with where he was. From the water too. A lit torch stays lit while he carries. A beast forgotten on one
  table is no bar to another (`docs/state/figures.md`, "The beast on his shoulders").
- **A kind he knows weighs less** (Robin, 2026-12-30): twenty-five of it cut up and one "no longer slow you down" (`Butchery.light`, `Fight.light`: he goes, runs and sprints as with free shoulders, at the same breath); a hundred, and E by another dead one of that kind takes it up as well, "Take this one too" (`Butchery.two`, `Fight.another`). Never three, and never two kinds.
  At a table E lays one down, cuts it up with the other still on him, and lays that one down (who may not have two is offered no knife with a beast on him, as before); "Set them down" takes both off; an altar has one and he keeps the other. `Fight.carrying()` is the one that is laid first, `Fight.loads()` both. A blow that gets through to him makes him lose what he carries, two as one (0.3 s between them), and what he bends for is not taken; what lies on the table lies there still. He swims and leaps with both; dead, or through the ice, he loses both and they lie by each other.
  In the save each has `on: "back"`, the one he took first `first: true`; a save from before opens as it was.
- **The butcher's knife** (`butchery.gd`, `Butchery`; Robin, 2026-12-29: a knife should lie on the table and be the one he uses, not the bare hand): one lies on every table near him, is in his hand for the four cuts (stroke `slice`, drawn back towards him), and lies there again after.
- **What a beast gives** (`Goods.CUTS`; Robin, 2026-12-30: "Butcher one boar should give 4 leather, 4 meat, 2 sinew. Butcher in place half of that"): a boar 4 meat, 4 leather, 2 sinew; a deer 4 meat, 4 leather and an antler (mine, after the boar's); in place half (`Butchery.FIELD`), and more of both with the steps of the achievement (`feats.md`, "The steps"). **A piece of leather gear costs 4 leather, one kill** (Robin, the same day): shoes, trousers, tunic, quiver, arm guards, high boots, belt pouch (which, mine). Every dish takes one piece of meat (Robin).
- **Something rare in it** (Robin, the same evening: "Butchering should give a chance for rare material"; "Boar should have a chance to give a tusk"): a boar's **tusk**, a wolf's **fang**, the **bone out of a stag's heart** (the last two mine); one beast in five at a table, one in ten where it fell, and never more than nine
  without (`Butchery.rare`, `LUCK`, `DRY`; mine). What is rare (`"rare": true` in `goods.gd`) has a green frame round its card with "Rare" under its name, a thin green rim round its pocket and its name in green as he takes it up (`UiTip.RARE`). A tusk makes the **tusk dagger** at a bench, quicker than the wooden sword (`arms.md`),
  three fangs and a sinew a necklace, +10 breath; tusks are meant for the elixirs to come (Robin). They can be sold in the south.
- **Cut up where it fell** (Robin, the same day: once five boars have been cut up at a table, "live at the spot they are killed with your weapon, but for half the material"; deer and wolf the same): by a body **E held** (0.3 s, a ring fills round the key) is the knife, E let go takes it up as before (mine). Three cuts on his heels (`skin`) with the sword or axe he has;
  what it gives is `Butchery.FIELD`, all of it with the rune of the clean cut. A kind is learnt as `S.did["learnt:field:boar"]`, by an achievement (`feats.md`); struck in the middle of it, the beast lies there still.
- **A light at his belt** (`belt_lamp.gd`, an achievement's gift): T lights it before the torch; both hands stay free, it burns beside bow and two-hander, not under water; it frightens nobody.
- **An arrow or a thrown thing that goes in is seen on what it hits** (Robin, the same day: blood from the target "instead of a flash on the screen"): `Bits.wound`, a spray back out of the wound; the drops are drawn larger the farther off (to 3.4 times), or nothing was seen at 20 m. No light on the glass for a hit any more.
- **A save keeps the hunt** (`S.bodies`, `Fight.keep`, `Fight.put_back`): the wolf, boar or deer on his back, on the table with the cuts made, or lying as it fell, each joint in its place; the Old Man too (`c1.om_lies`). A beast that others come after takes the place of the one that lives where it did, so that their number stays. Dead men are not kept: they are gone after 14 s, and nothing can be taken from them (not built).

## Measured

Health lost is of 100. **Skill** is the script player: how often he sees a blow coming and answers it (0: he only hammers). He answers about 0.15 s before it lands, give or take 0.05. 24 fights a row. He is not a person: he never panics, never misjudges a distance, and does not use the heavy blow.

| Weapon (2026-12-31) | lands after (s) | light | last of three | heavy | blows for a farmer (45) | a wolf | a boar (58) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| bare hands | 0.12 | 3.1 | 3.2 | - | 15 | 25 | 19 |
| stone axe | 0.17 | 8.3 | 10.1 | - | 6 | 10 | 7 |
| wooden sword | 0.13 | 16.1 | 25.7 | 34.3 | 3 | 5 | 4 |
| cudgel | 0.17 | 8.9 | 9.3 | - | 6 | 9 | 7 |
| torch | 0.13 | 4.1 | 3.9 | - | 11 | 20 | 15 |
| stone spear | 0.13 | 8.3 | 12.2 | 19.4 | 6 | 10 | 7 |
| flint axe | 0.17 | 13.3 | 14.1 | - | 4 | 6 | 5 |
| flint spear | 0.13 | 9.8 | 16.2 | 25.9 | 5 | 8 | 6 |
| iron sword | 0.13 | 31.9 | 41.7 | 62.7 | 2 | 3 | 2 |
| raider's axe | 0.17 | 17.8 | 16.2 | - | 3 | 5 | 4 |
| raider's spear | 0.13 | 14.8 | 20.5 | 30.5 | 4 | 6 | 4 |

One roll each, give or take a tenth. What each does over time, the knives and the great weapons among them, is in `arms.md`.

| Button down (s), the sword's | the blow lands after the press (s) | what it is | breath (a knife's, a spear's) |
| --- | --- | --- | --- |
| 0.02 to 0.09 | 0.13 | light | 10 (5) |
| 0.11 / 0.14 / 0.17 | 0.17 / 0.18 / 0.22 | light | 10 (5) |
| 0.20 to 0.30 | 0.32 to 0.42 | heavy, half (about 26) | 20 (12) |
| 0.36 and more | 0.11 after it is let go | heavy, full (about 34) | 20 (12) |

| Blow of the wooden sword on a man | thrown back (cm) | to the side (cm) |
| --- | --- | --- |
| first, second | 45 | 30 |
| last of three | 90 | 1 |
| heavy | 76 | 48 |

Hammering eight times a second with a sword, blows land at 0.13, 0.80, 1.43, 2.22, 2.88 s, with 50 of 100 breath left; with a knife at the old sword's 0.12, 0.42, 0.77, 1.10, 1.40 s and on.

| Pressed before the blow | guard, shield | guard, blade | dash |
| --- | --- | --- | --- |
| 0.30 to 0.24 s | taken on it (2 lost) | taken on it (5 lost) | passed by |
| 0.20 to 0.04 s | thrown back | thrown back | slipped |

| Drawn | speed (m/s) | drop at 10 m | 20 m | 30 m | 40 m | harm, wooden bow | elm bow, flint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 25% | 44 | 0.10 | 0.42 | 0.94 | 1.67 | 8 | 14 |
| 50% | 51 | 0.08 | 0.31 | 0.69 | 1.22 | 12 | 21 |
| 75% | 59 | 0.06 | 0.23 | 0.52 | 0.93 | 20 | 33 |
| 100% | 66 | 0.05 | 0.18 | 0.41 | 0.73 | 30 | 51 |

**Men, weighed again 2026-12-31** (Lloyd; `fight_test only=men n=48`), today's code beside the same code with the weapons' paces of that morning: next to no difference. Health lost is give or take 8 at the most. Beasts: "The beasts, weighed".

| Fight | with | seconds | won, of 48, at skill 0 / .35 / .70 / 1 | health lost at the same | until 2026-12-31 |
| --- | --- | --- | --- | --- | --- |
| A farmer | flint axe, leather, shield | 4 | 48 / 48 / 48 / 48 | 7 / 4 / 2 / 0 | 7 / 4 / 2 / 1 |
| A swordsman | flint axe, leather, shield | 5 to 6 | 48 / 48 / 48 / 48 | 26 / 20 / 7 / 2 | 24 / 19 / 7 / 6 |
| An axeman and a spearman | flint spear, wolf-skin, shield | 9 to 11 | 48 / 48 / 48 / 48 | 36 / 28 / 13 / 3 | 34 / 30 / 16 / 4 |
| Sword, axe and a bow | flint spear, wolf-skin, shield | 14 to 17 | 45 / 45 / 48 / 48 | 61 / 59 / 36 / 22 | 62 / 62 / 32 / 25 |

**One weapon against another** (`beast_test only=arms n=48`, a shield on the arm in all; he won every time, then and now, but for two fights in 288 against the captain with the old paces):

| Health lost, poor / middling / good, until 2026-12-31 > now | wooden sword | flint axe | flint spear | forged sword |
| --- | --- | --- | --- | --- |
| A swordsman, leather | 29/11/2 > 18/9/2 | 25/16/5 > 27/17/4 | 27/12/3 > 27/11/2 | 21/9/1 > 11/8/2 |
| An axeman and a spearman, wolf-skin | 19/25/2 > 46/21/3 | 37/22/6 > 45/28/5 | 37/21/4 > 30/22/4 | 14/13/3 > 22/14/2 |
| A ship's captain, mail | 62/25/7 > 53/21/4 | 71/23/7 > 51/31/10 | 59/25/8 > 61/23/6 | 30/14/2 > 22/13/5 |

- One man alone falls to a sword sooner than before and hurts him less. **Against two at once a sword is the worse for who only hammers**: between his slow blows the other comes in. Who answers what he sees coming does not feel it.
- Health lost can pass 100 because some is won back during the fight.

## The beasts, weighed

Bruce, 2026-12-29. Robin: "All the animals are very easy to kill and deal very little damage. You need to balance it." What was asked for is Robin's; every number and way below is mine, measured by script (`bot=beast_test`), not felt.

**The boars, the cave's wolf and Arnor's island were moved on 2027-01-01** with the 60 health he has without a meal; the fights as they go now, by food and rest, stand in `meals.md`, and the tables below of blows and fights are from before for those beasts.

**The thought:** he learns from the first boar, so everything it does is told and can be stepped aside from: who only hammers in rags loses to it, who has understood comes away nearly whole. A wolf alone is a warning; three by night without fire are death for a careless man; the torch is the answer, armour and a
spear the next. Better things are felt, and each water's beasts are heavier than the last's (`Kin.OWN`), so that the arms of chapter 2 do not make them harmless. No beast has only more health: each has a way of its own that must be answered. Dying is as it was.

| Beast | health | its blow | before |
| --- | --- | --- | --- |
| Boar, Arnor's island / home / the south (a seventh larger) | 84 / 110 / 170 | charge 21 / 54 / 92, tusks half of it | 58, 14 everywhere |
| Deer, Arnor's island / home / the south / reindeer | 46 / 46 / 56 / 64 | a stag at bay 17 / 22 / 28 / 34 | 30, none |
| Wolf, home / the cave there / the north (an eighth larger) | 78 / 62 / 118 | 28, 22 / 18, 14 / 38, 30 | 64, 21 everywhere |
| The Old Man | 540 | 60, slam 75, rush 66 | 480, 40, 50, 44 |

| Light blows to fell, hammered (before 2026-12-31 > now) | boar | deer | wolf | the Old Man |
| --- | --- | --- | --- | --- |
| stone axe | 12 > 9 | 7 > 5 | 12 > 9 | 78 > 59 |
| wooden sword | 9 > 5 | 5 > 3 | 8 > 5 | 52 > 27 |
| stone spear | 9 | 6 | 9 | 58 |
| flint axe | 9 > 7 | 5 > 4 | 8 > 6 | 52 > 40 |
| flint spear | 8 | 5 | 7 | 47 |
| In the south: flint spear / copper axe / forged sword / broad spear | 12, 11 > 9, 8 > 4, 7 | 6, 5 > 4, 3 > 2, 3 | | |
| In the north: copper axe / iron sword / broad spear | | 6 > 4, 4 > 3, 4 | 10 > 8, 7 > 4, 7 | |

The sword needs half as many and gives them half as often, so a beast falls in the same time.

| One hit takes, and so many fell him (100 health) | rags | leather | wolf-skin | with the bear's cape |
| --- | --- | --- | --- | --- |
| Boar, at a run | 14 (8) > 30 (4) | 11 (10) > 23 (5) | 8 (13) > 17 (6) | 7 (15) > 15 (7) |
| Wolf | 21 (5) > 28 (4) | 16 (7) > 21 (5) | 12 (9) > 16 (7) | 10 (10) > 14 (8) |
| The Old Man's paw | 40 (3) > 60 (2) | 30 (4) > 45 (3) | 22 (5) > 34 (3) | 20 (6) > 29 (4) |

In the south its boar takes 26 in wolf-skin, 23 in mail, 17 in the jarl's (it was 8, 7 and 5); in the north a wolf 21, 19 and 14 (12, 11 and 8).

**Whole fights**, forty-eight of each: a poor hand only hammers, a middling one answers every other blow he sees coming, a good one nine of ten (and neither strikes while a blow is told). Weighed again 2026-12-31 (Lloyd), today's code beside the same code with the weapons' paces of that morning. Health lost is give or take 12 at the most, mostly 4 to 9; of fights won, some eight more or less in 48 are chance where he wins half, three where he wins nearly all.

| Fight | with | won, poor / middling / good | until 2026-12-31 | health lost | until then |
| --- | --- | --- | --- | --- | --- |
| A boar of the first island | wooden sword, rags | 0 / 46 / 48 | 3 / 44 / 48 | 112 / 50 / 11 | 109 / 51 / 13 |
| | wooden sword, leather, shield | 48 / 48 / 48 | the same | 84 / 28 / 4 | 84 / 29 / 3 |
| A lone wolf of the cave | wooden sword, rags | 48 / 48 / 48 | the same | 24 / 15 / 4 | 27 / 22 / 6 |
| Two wolves of the cave | wooden sword, rags | 30 / 43 / 48 | 48 / 44 / 48 | 91 / 42 / 9 | 54 / 50 / 11 |
| | wooden sword, leather, shield | 31 / 48 / 48 | 48 / 48 / 48 | 73 / 25 / 4 | 36 / 33 / 9 |
| A boar | wooden sword, rags | 0 / 47 / 48 | 0 / 43 / 48 | 120 / 55 / 13 | 120 / 58 / 16 |
| | wooden sword, leather, shield | 48 / 47 / 48 | 48 / 44 / 48 | 90 / 28 / 4 | 89 / 34 / 7 |
| | flint spear, leather, shield | 48 / 48 / 48 | the same | 39 / 24 / 6 | 41 / 23 / 3 |
| A wolf alone | flint axe, leather, shield | 48 / 48 / 48 | the same | 56 / 14 / 4 | 53 / 36 / 2 |
| | flint spear, wolf-skin, shield | 48 / 48 / 48 | the same | 13 / 15 / 1 | 14 / 10 / 3 |
| Three wolves | flint axe, leather, no shield | 1 / 28 / 48 | 0 / 17 / 47 | 104 / 95 / 26 | 105 / 109 / 42 |
| | flint axe, leather, shield | 1 / 28 / 48 | 0 / 20 / 48 | 104 / 92 / 18 | 104 / 108 / 21 |
| | flint spear, wolf-skin, shield | 18 / 38 / 48 | 15 / 42 / 47 | 92 / 80 / 22 | 95 / 76 / 18 |
| The Old Man | flint spear, wolf-skin, shield | 0 / 13 / 46 | 0 / 11 / 44 | 150 / 125 / 53 | 150 / 130 / 55 |
| A boar of the south | flint spear, wolf-skin, shield | 34 / 47 / 48 | 31 / 48 / 48 | 58 / 21 / 6 | 63 / 24 / 6 |
| | forged sword, mail, shield | 48 / 48 / 47 | 48 / 47 / 48 | 72 / 19 / 9 | 52 / 25 / 7 |
| Three wolves of the north | forged sword, the north's furs, shield | 10 / 35 / 48 | 13 / 33 / 48 | 100 / 71 / 20 | 98 / 83 / 20 |
| | bearded axe, long mail, shield | 0 / 37 / 48 | 0 / 41 / 48 | 109 / 83 / 14 | 108 / 89 / 20 |

**What was meant still holds, and no number of any beast was changed:** who only hammers at the first boar in rags loses to it (48 of 48), who answers half of what he sees coming wins (46 of 48); three wolves are death for a careless man with an axe (47 of 48) and mostly with a spear in wolf-skin (30 of 48); the boar of the south and the wolves of the north stand and strike more than home's (the tables above), and cost him about as much in the gear of their chapter as home's do in the first.

- **What did shift: two wolves of the cave at once, for who only hammers with the wooden sword.** He won 49 of 50 and wins two of three; who answers a quarter of the blows won 98 of 100 and wins 79; who answers half wins as often as before and loses less. Left so (mine): that morning it made no difference there whether he answered none, a quarter or half of them, and it is meant to.
  Tried and not taken: their health 62 to 44 (seven of eight won), their bite 24 to 17 (four of five) or 14 (all); each makes them milder for who has learnt than they were that morning, and the bite less than what Robin found too little. How long they rest or keep away changes nothing.
  Walked through the cave itself by the keys (`wayne1 cave`, seeds 3 to 10, ragged, the wooden sword): he fell in three of eight with either paces, and lost 92 health a walk (122 with that morning's).
- Until this weighing each fight in the ring began on the same spot with the same chance, so a row for a poor hand was one fight told twelve times: that who hammers with a forged sword "now falls to the three wolves of the north" was such a one. He fell to them in three of four before as well.

**One weapon against another, the day the paces changed** (`beast_test only=arms`, twelve of each and so only roughly true; men are under "Measured"; won by a poor, a middling and a good hand, before > now, of twelve each; in brackets the health lost):

| | wooden sword | tusk dagger | flint axe | flint spear |
| --- | --- | --- | --- | --- |
| The first boar, rags (of 16) | 2/13/16 > 0/16/16 (-107/60/13 > -112/42/14) | 16/15/16 > 16/15/16 (-42/53/7 > -70/46/11) | 10/13/16 > 3/16/16 (-86/60/14 > -104/33/7) | 16/16/16 > 16/16/16 (-42/33/13 > -42/33/10) |
| A boar, leather, shield | 12/12/12 > 12/12/12 (-90/33/5 > -90/30/6) | 12/12/12 > 12/12/12 (-34/21/4 > -56/27/5) | 12/12/12 > 12/12/12 (-70/29/6 > -79/32/7) | 12/12/12 > 12/12/12 (-34/36/6 > -34/37/4) |
| Three wolves, wolf-skin, shield | 0/10/12 > 3/10/12 (-110/66/18 > -98/78/19) | 12/11/12 > 7/11/12 (-60/64/13 > -92/67/14) | 0/8/12 > 3/12/12 (-108/96/19 > -103/81/19) | 12/11/12 > 12/10/12 (-73/60/14 > -72/91/16) |
| The Old Man, wolf-skin, shield | 0/2/11 > 0/4/11 (-136/128/51 > -127/120/39) | 0/5/11 > 0/8/12 (-147/114/44 > -152/96/46) | 0/0/12 > 0/3/12 (-115/130/57 > -118/106/44) | 0/1/12 > 0/1/11 (-147/133/55 > -147/145/38) |

Against a lone wolf, a farmer and a swordsman all four won every time, before and now. In chapter 2 (forged sword, seaxes, bearded and Dane axe, broad spear, two-handed sword against a boar of the south, a captain, three wolves of the north) a middling and a good hand came out as before. **What came out easier:** a brute of the trolls falls to an iron sword in 29 s (it was 37, twelve of twelve won both times), because the sword now gives its whole weight in the short while he can be reached; with a flint axe 45 (49), a flint spear as before. The raids came out as before for his part: at Vesterborg with twelve men he felled 8 (8.5), each of them after 2.6 blows (3.9), at Skarvik 4 (4).

- **Who only stands there among three wolves** in leather is dead after 8 s (12 before); with a torch held they come no nearer than 7.7 m and take nothing.
- **Played by Wayne's man** (`wayne1`, he sees a blow a third of a second late): the wolves' cave in a ragged shirt with a wooden sword, seven wolves by ones and twos: through, 91 health lost, one meal (with the home wolves' numbers he fell to two at once: those under the mountain are therefore leaner).
  Four wolves by night, flint spear, leather and shield: he fell when he only fought; when he lit his torch each time he was badly hurt and ate behind it he won, 323 health lost in all.
- **Arrows, a full draw** with the wooden bow / the elm bow / flint on it: a deer behind the shoulder 1 / 1 / 1, in the back 2 / 2 / 2, the haunch 3 / 2 / 2; a boar 2 / 2 / 1, 4 / 3 / 2, 4 / 3 / 3; a wolf 2 / 2 / 1, 3 / 3 / 2, 4 / 3 / 3. Twelve shot at a stag on its guard from 12 m, aimed there, felled twelve.
- **A stag at bay:** in ten hunts of 15 s close behind a wounded one it turned 7 times, struck who only ran after it 7 times (10 health a hunt), and who stepped aside never.
- A spear holds a lone wolf off for whoever hammers with it, because the last of three thrusts throws it back. Left so: that is what a spear is for.

**What it costs a frame** (all the game's own code, not the card's work; `cost_test.gd`): the empty ring 1.1 ms, one swordsman 1.4, four wolves 1.7, three men 1.8, twelve men 3.6 (worst 5.3). Pressing the grass down under a body: 0.1 to 0.4 ms, once.

## Trying it and testing it

- **For Robin: "The arena" on the start screen** (2026-12-28: "Update the arena so I can try combat with other humans to get a feel"). A board to choose on (`ui/arena.gd`), since 2026-12-29 in three leaves (the others and what they wear, weapons, clothes); men first: swordsman, axeman, spearman, archer, farmers and
  the captain, beasts after them. It begins as one axeman against sword and shield. After a fight Enter fights the same again, Esc chooses another. Nothing in it touches a save.
- **The ring by script:** `sh tools/run.sh arena=wolf:3 arms=flintAxe,flintSpear,torch wear=leather shield=1 hard=game`. `hard`: still, mild, game, fierce. From a menu: `Arena.start()`, then `Arena.begin({"wolf": 3})` or `Arena.rounds()`; Enter fights again. Nothing in it is saved (`Play.keep` is false there).
- **In a played piece** (`play="..."`): `ring wolf:2`, `arm flintAxe` or `arm none`, `shield 0`, `wear wolf`, `torch 1`, `at 1.8 wind0` (the first foe so far off, drawing back blow 0), `all charge`, `aim`, `weak 3`, `film name 5,4,900` (moments side by side; `,1` at the end: the foe alone in the middle), `tell name`.
- **The tables:** `L=200 T=170 sh tools/run.sh bot=fight_test only=pack n=24 most=150 out=C:/folder`; `pace` holds each kind's pace and what breaks out of it; `points` measures every man with a blade and the captain's shield (all come within 0.55 m of the middle of his chest when they count); the parts are blows, hold, throw, parry, points, bow, boar, crash, pack, still, men, bear, four. **The cost:** `bot=cost_test`.
- **The beasts' tables:** `L=300 T=290 GODOT="--headless --fixed-fps 60" sh tools/run.sh bot=beast_test only=fells,hits,duels,arrows,bay,food,torch who=boar,wolf,pack,bear,south,north n=12 most=280` (duels: two or three of `who` in one run; `start`, `cave` and `two` are the first island's boar and the cave's wolves; `n=48` where chance is to be told from truth, the column "give or take" is twice the error of the mean); pictures: `bot=beast_look only=side,bay,hook,bite out=C:/folder`.
- **Whether what hunts him gets to him:** `L=900 T=300 GODOT="--headless --fixed-fps 60" sh tools/run.sh bot=hunt_test out=C:/folder [only=cave,shut] [grid=4] most=280` (all over the cave with `grid=4`, ten minutes; `water=north only=cave` under Skuggaby).
- **In the game itself:** `sh tools/play.sh play0 boar C:/folder`, `play0 deer`, `play1 pack`, `play1 old`.
- **Faults of the measuring, found and mended:** the script player saw a blow only while it was drawn back, not on its way, so his skill meant nothing; and a death left "wake at home" waiting, which went off in the next fight. All tables from before that were thrown away.

## Seen at 3440 by 1440, and not seen

- **Seen, in strips of pictures:** light, last and heavy blows of the sword; axe, cudgel, spear, fists; block, parry, a killing blow, being hit; the bash with shield and torch; wolf, bear, boar, farmer, swordsman, spearman, berserker, archer; chopping a birch; a body lying on a slope. At 1600 by 900: boar and deer carried and on the table.
- **Seen in the second round:** the bash landing on its front foot; light, last and heavy blows on a man, from behind him and from the side; the swordsman's two cuts frame by frame; the blade caught on the shield; the gleam of a full wind-up; the boar's warning from 8 m; its crash into an oak; a wolf and a man on fire; the parry's ring; the dead man, wolf and hero in the grass; fights half a metre deep in the sea and on the ice; the perfect dash; cow, sheep and hens beside a blow.
- **Seen in the last round:** the captain's four strokes from the side; the foes' sweeps frame by frame; the boar's crash into a stone and a post; wolves and the Old Man biting, clawing and slamming in half a metre of water and on the ice; a man, a wolf and a boar dead in the water, a man and a boar on the ice; the kept beasts and the Old Man before and after a load.
- **Not seen:** a deer dead in the water; a boar's charge into the water. **No sound was heard:** the snorts, the tick of the wind-up, the splashes and the thud at the tree were chosen by name.

## Not good yet

- By night, away from a fire, he, the wolves and the ground are nearly one black. Asked of Norm: a rim of moonlight on figures within about 15 m, no glow.
- Three men at once are the easier for the farther throw: at skill .35 and .70 about 25 to 35% less health lost than before it.
- The tables were measured on dry land, before beasts followed him to the shore: a beach is no longer a safe place to stand.

**Two things the first version of this page had wrong:** it called the boar's crash into a tree "an idea, not built" (it was in the code, copied from the browser version and never tried); and it said a spearman's point stopped a hand short, when it stopped up to 0.8 m short.
