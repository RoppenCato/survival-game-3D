# Fishing

Norman for Angus, GD, 2026-12-31. The wish: "create a great, relaxing, fun way of fishing" (Robin, the same day); for the flat game before it: "live in the game", "guiding it in the water somehow", one press casts and the
right button leaves it. The design and why: `docs/fishing.md`; what people like about fishing in games, and the true waters: `docs/reference-fishing.md`. All numbers are first settings, measured by script and felt by nobody.

| File | What |
| --- | --- |
| `fish.gd` (`Fish`) | the cast, the wait, the bite, the leading, the catch; the line, the float, the sounds; how the seat begins and ends |
| `fishes.gd` (`Fishes`) | the fourteen kinds in one table, which water it is, the hour, who bites, how long it is, what one has caught (`Play.S.fish`) |
| `shoals.gd` (`Shoals`) | the fish one sees: how they stand, glide, flee, come back; rings at the good hours |
| `angler.gd` (`Angler`) | how a body holds a rod, sits by the water, leans, lifts, holds a fish up; the same for him and for others |
| `fisher.gd` (`Fisher`) | another person who fishes: casts, waits, strikes, lands and looks at it by himself |
| `fish_shape.gd`, `shaders/fish.gdshaderinc`, `shoal.gdshader`, `fishline.gdshader` | the fish's bodies, the rod, the line |
| `ui/caught.gd` | name and length, small and low, when it is up |
| `gamli.gd`, `gudrun.gd`, `company.gd` | the fisherman's lesson, Long Gudrun, who comes to his jetty afterwards |

## How it goes

- **The water.** Dark backs stand where fish stand: by reeds, a jetty's legs and stones, over the sand, in rivers and where they run out; fifteen at most, none where no water is near him. Whoever runs or wades sees them
  shoot away; whoever is still sees them come back. What stands there is what bites there. In the good hours (dawn and dusk) there are rings and small rises. Each is a body under the face of the water, lit and hidden by it as
  anything that lies there, with a soft back on the face over it so that its heading is read in any light.
- **The cast.** The left button draws the rod back, let go it flies where he looks: 5.5 m for a short press, 12.5 for 1.2 s, 3.5 more with Gamli's line of horsehair. A plop that is never twice the same.
- **The wait.** A shadow comes within three seconds, noses, goes, comes again. 4 seconds in the middle, 12 at most; half of it with the achievement "Sitting still". A press before the bite does nothing.
- **The bite.** The float under for 1.4 s with one sound of its own. Missed, the same fish is back within 5 seconds; no bait is lost.
- **The leading.** He swims there and one sees where his head points. The left button (or W) draws him in at up to 2.6 m a second, less the more he lies across; A and D lean the rod to the left and right **of the picture**: against his run it turns him in half a second. Each
  kind has its own way (`Fish.FIGHT`): perch and herring tug and the button alone lands them, cod hangs heavy, pike rushes and hangs, flounder and eel hold the bottom, salmon and garfish leap, trout turn and turn. **Nothing breaks and no gauge is drawn: the rod is the gauge.** Its bend goes
  by the fish's weight and by what he does (`FishShape.pulls`, `bends`): a perch nods the tip, a pike at a run takes it down to a quarter circle, a cod holds it low; let go it springs straight. The line is taut as long as he pulls or is drawn. His heading is read from his wake,
  as large as it must be to be seen from the shore, and from his pale flank as he turns (`Shoals._send`, the one that is `held`). Lost is only what is left alone until it is 6 m past the cast for a second and a half.
- **Up.** Held in both hands to the light, name and length on the glass, "the longest yet" when it is true. What stands between the eye and it gives way meanwhile: reeds and bushes a whole clump at a time, stones and the like as they do before the eye elsewhere (`Fish._shows`, `uShow` in
  `thing.gdshaderinc`; `part=shows` looks from four sides). For Long Gudrun he gets to his feet if he sat, and turns with whoever goes round him; the eye never turns by itself. Left casts again at once; the right button or a step ends it at once.
- **He sits down** at the second cast on the same spot: on a jetty's or a rock's edge with his legs over it, else on the ground. Any key and he is on his feet: from the key to his feet moving 0.03 s (`part=free`).
- **Rest.** While he waits health and breath mend as by a fire, not when something hunts him; small life comes nearer who sits still; after a while without touching mouse or key the eye glides a little out over the water and is
  back the moment either is touched (settings, "Sitting at the water").
- **The keys** are shown once, bare: at the first wait and at the first fish on the hook (`Fish._reminds`). While he fishes no E prompt stands on the glass.
- **Through the ice** by the same rules, at a hole he has cut (`ice.gd`): burbot, perch, char, cod at sea.
- **The evening calm** (`Weather.calm`): on two days of three the wind lies down at dusk and dawn and the water with it, whether one fishes or not. A ship makes 90 to 94 in a hundred of her way at noon then (`bot=ships only=dusk`).

## Who bites

`Fishes.KIND`: how gladly each stands in each kind of water, each season, each part of the day, in rain, on still water, for which bait. Kinds of water: reeds, stones, sand, deep (over 3 m), lake, high (a cold lake), river, mouth, ice. The length has a long tail;
once in a long while one of those told of for years. In the bag a fish is `fish`, one to four by its size.

Measured (`part=bring`, a good player / a clumsy one who is 0.4 s late, leans wrong half the time and rests; the middle of four, seconds from bite to hand, none lost): perch 4 / 5, herring 2 / 3, pike 8 / 13, flounder 5 / 7, cod 8 / 18, garfish 6 / 11,
trout 8 / 9, eel 6 / 11, whitefish 3 / 4, turbot 8 / 15, salmon 12 / 31, char 8 / 10, burbot 6 / 9, ling 11 / 25. Whoever does nothing at all loses the runners.
Ten waters, six fish at each (`part=waters`): 4.2 s from cast to bite in the middle (2.2 to 11.5), 4.4 s to land (1.5 to 18.3).
What it costs: 0.004 to 0.006 ms a frame in a wood, 0.02 to 0.04 by the water, 0.09 to 0.13 waiting, 0.12 to 0.23 with a fish on (three runs, the computer shared); the two on the bench 0.05 beside that.
A river's water is cut where it lies under the sea's (`Land._river`): it stuck out of the troughs before every mouth as pale patches.

A flat fish is held up on its rim with its marked side to the eye. **The turbot** is near round, broad, sandy with fine grains and small knobs; **the flounder** a slim oval, olive with orange spots.

## Gamli, Long Gudrun and the bench

The words and which belongs to which moment are Lorne, LD's: `studios/lore/fishing.md`, `conditions.md`; what I wrote myself stands in `docs/fishing-words.md`. All of it is kept in `Play.S.fishing`.

- **"Sit down", "Turn her", the soup** (`gamli.gd`, `quest.fish`). He sits on a bench at the end of Tangholm's jetty as long as he teaches. Hazel and fibre make the rod; he casts first; the first bite beside him is a perch, within seven seconds, whatever one does.
  The third fish or so is a small pike, and he says his line as she runs; lost, she comes again. Then he goes up to his fire, and the dish he teaches is fish soup. About two minutes from the first cast to the soup. His lines come as talk over his head (`ui/says.gd`),
  one for each moment, and nothing waits for them.
- **A save from before:** who has the quest behind him has learnt it; who was in the middle of it is taught anew, and keeps his rod. Whoever learns to fish before Saltvik's errand is done was never asked: the quest is then passed over in silence, and Long Gudrun opens after it all the same.
- **Long Gudrun** (`gudrun.gd`, `quest.gudrun`): Gamli tells of her when he has seen three kinds in one's hand. Three know one truth each: where (Gamli: the reeds where Torstensdal's river runs out), when (Nanna: so still that the smoke stands straight up, `Weather.calm`),
  with what (Ketil at Brynjasmark: a whole perch). Without the perch the small ones bite; in the wind she stays down. When it is still she glides to and fro in the open lane before the reeds, 158 cm, and one sees her length from the sand.
  She runs eight times before she lets herself be drawn to his feet: 26 s for a good hand, about a minute for a clumsy one; left alone she is gone, and comes again the same evening.
- **The choice**, on the wheel and E while he holds her: "Let her go", and the fish run larger from then on and she is seen one day of three; "Keep her", and her head hangs on a wall (a form of the tile "Hung on a wall", `pikeW`) and there is a feast by Gamli's fire once. Both give the two old hooks. She waits a minute and a half; whoever does nothing has let her go.
- **The two on one bench** (`company.gd`): with a hook each, Ketil sits beside Gamli from 18 to 21.6, fishing, and they talk in pairs of lines 38 to 80 s apart. He is borrowed from Brynjasmark, whose people are asleep in the reckoning while he is here, and is found there all day. He comes and goes unseen; if one sits there already he walks out along the jetty
  and home again. In winter both sit at holes in the ice off the jetty. **It stands on its own**; a runner of errands for the villagers has only to leave the two alone at those hours.
- **Gamli's line of horsehair** at the end: 3.5 m more on the longest cast.
- **What is said without a board** goes through `UiSays`: a person's over his head, his own thought high in the middle on the dark ground of a note. `UiSays.who` is whoever has a line over his head just now, `UiSays.hush` a Callable another part sets when it has one of its own; unhurried lines wait for it.

## For others

- A person who fishes: `var f := Fisher.new(fig, place)`, then each time he is drawn `f.tick(dt, o)` with the `o` that goes to `Man.worker`; `f.stop()` when he goes. In a village it is enough to set `q.more.rod = f` (`folk.gd` ticks it).
- `Shoals.stands_at(x, z, r, n)`: a place near a point where one can fish, the n-th: {x, z, yaw, sits, edge, to}, or {} (a jetty's end first, then its sides, else the shore). That is the `place` above.
- `Fish.next = {kind, in, cm}`: the next bite told beforehand. `Fish.sits()`, `Fish.rests()`, `Fish.state()`.

## Trying it

`sh tools/run.sh bot=fish_test part=<part>` by real mouse and key events: `bodies` (a sheet of the fourteen), `look` (pictures of every step: `kind= cm= at=pier|lake|bog|tarn|river|mouth hour= sky=rain|mist again=1` sitting), `bring`, `waters`, `free`, `strip` (ten pictures of a run, the lean and the turn), `hole`, `cost`,
`live` (without `--fixed-fps`: by the true clock, the presses through `Input`), `shows` (a catch held up in the thick of the reeds, from four sides, before and after), `again` (she is lost and comes back), `great` (her fight alone, `n=`), `patch` (the reeds and she in them), `quest` (`save=new|begun|done how=let-go|kept player=good|clumsy only=lesson,three,truths,reeds,hooks,evening,winter`, `waits=1` until Ketil has come and gone on foot).
The sounds `floatunder`, `linehum`, `sit_down` are made by `studios/sound/tools/fishing.py`; **nobody has heard them**.
