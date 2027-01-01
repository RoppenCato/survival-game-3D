class_name Beasts
extends Node3D
## The wood's beasts and the farms': where they live and when they come back, and how the boar, the deer and the tame ones think.
## The deer hears him long before he sees her and is gone; the boar stands its ground, lowers its head for most of a second, and comes straight.
## Everything that lives or fights is in `list`, men too. What each of them is and does: src/foe.gd; those that hunt him: src/foes.gd.

static var it: Beasts

## hp, dmg; see: how far it notices him; run; r: how thick; len: how long; tall; pace: the speeds its walk and run (and trot) were made for.
static var KIND := _kinds()
## How far off he is heard, by how he goes.
const HEAR := {"still": 4.0, "sneak": 5.0, "walk": 9.0, "run": 16.0, "sprint": 20.0}
## No beast comes nearer the steading's middle than this (less five). There is a steading only in home water.
const YARD := 30.0
static var YARD_AT := Vector2(-9, 17)
## Where they live on the starter island: the woods and the meadows, never the yard.
const HOMES := {"boar": [[-20, -52], [26, 40], [32, -34], [-62, 68], [64, 52], [-150, 58], [-72, -96], [62, -92]],
	"deer": [[36, -20], [8, -50], [46, 34], [-84, 92], [-46, -104], [-134, -100], [-176, 58], [84, 82], [-6, -96]]}      ## none on the way from the wreck to the farm: he comes there with nothing in his hands

## Where those of a kind live in the water that stands: [[x, z], ...].
static func homes(k: String) -> Array: return HOMES.get(k, []) if Waters.at_home() else []

static var list: Array[Foe] = []
static var _rng := RandomNumberGenerator.new()

static func _kinds() -> Dictionary:
	var K := {
		"boar": {"n": "Boar", "foe": true, "hp": 84.0, "dmg": 30.0, "see": 9.5, "run": 8.0, "r": 0.55, "len": 0.75, "tall": 0.95, "pace": [0.59, 3.8]},
		"deer": {"n": "Deer", "hp": 46.0, "see": 0.0, "run": 8.4, "r": 0.5, "len": 0.8, "tall": 1.45, "pace": [0.79, 6.8]},
		"cow": {"n": "Cow", "tame": true, "hp": 90.0, "see": 0.0, "run": 3.6, "r": 0.62, "len": 1.0, "tall": 1.35, "pace": [0.65, 4.7]},
		"sheep": {"n": "Sheep", "tame": true, "hp": 30.0, "see": 0.0, "run": 4.6, "r": 0.36, "len": 0.5, "tall": 0.8, "pace": [0.57, 3.6]},
		"goat": {"n": "Goat", "tame": true, "hp": 30.0, "see": 0.0, "run": 4.8, "r": 0.32, "len": 0.5, "tall": 0.85, "pace": [0.6, 4.3]},
		"reindeer": {"n": "Reindeer", "tame": true, "hp": 46.0, "see": 0.0, "run": 5.4, "r": 0.44, "len": 0.75, "tall": 1.1, "pace": [0.70, 6.0]},      # those that somebody herds (src/wayside.gd)
		"hen": {"n": "Hen", "tame": true, "hp": 6.0, "see": 0.0, "run": 2.6, "r": 0.14, "len": 0.15, "tall": 0.35, "pace": [0.3, 1.35]}}
	K.merge(Foes.FOE)
	K.merge(Foes.MEN)
	K.merge(Trolls.KIND)
	for k: String in K: K[k].name = k
	return K

# ---------------------------------------------------------------- coming and going

## One more, set out in the world. options: what Foe lets its maker say (once, den, home, leash, pack, see, night, cave, dm, wk, dummy, look).
static func make(kind: String, x: float, z: float, options := {}) -> Foe:
	var b := Trolls.one(kind, x, z, options) if KIND[kind].has("troll") else Foe.new(kind, x, z, options)
	Kin.suit(b)
	return add(b)

static func add(b: Foe) -> Foe:
	list.append(b)
	it.add_child(b)
	dress(b)
	return b

## Its body: the beast's own, or a man in clothes and with his arms.
static func dress(b: Foe) -> void:
	if b.fig:
		b.fig.queue_free()
		b.fig = null
	for m: Node3D in b.arrows:
		if is_instance_valid(m): m.queue_free()
	b.arrows = []
	if b is Troll: b.dress_up()
	elif not b.K.has("man"):
		b.fig = _reindeer(b) if b.k == "reindeer" or b.k == "deer" and float(Waters.it.snow) > 0.5 else Fig.beast(b.k)
	else: b.fig = Fig.person(b.look if b.look else clothes(b.k, b.rng.randi()))
	b.add_child(b.fig)

const HEADS := ["head_m1", "head_m3", "head_m4", "head_m2"]
const CLOTH := {"farmer": ["8a7a5a", "9a8458"], "axeman": ["7a4a36", "5a6a58"], "spearman": ["4f6a7c", "7a6a40"], "sword": ["7c3a34", "3f5a68"],
	"archer": ["5d7048", "6a6a4a"], "berserk": ["5a4a3e", "4a4038"], "captain": ["8c2f2a", "8c2f2a"]}

## What a man of a kind wears and carries; i: which of them, so that no two are alike.
static func clothes(kind: String, i: int) -> Dictionary:
	var there := Garb.of(kind, i)      # in the south and the north they are dressed as men are there
	if there: return there
	i = absi(i)
	var head: String = "head_m4" if kind == "captain" else HEADS[i % 4]
	var coat := "tunicA" if kind == "farmer" or kind == "archer" else "tunicB"
	var wear := [head, head + "_hair", coat, coat + "_trim", coat + "_shift", "arms", "trousers", "boots"]
	if kind == "captain": wear.append_array(["cloak", "cloak_trim"])
	return {"wear": wear, "arms": Foes.MEN[kind].arms, "tall": 1.05 if kind == "captain" else 1.04 if kind == "berserk" else 0.98 + (i % 3) * 0.02,
		"tint": {coat: Color(CLOTH[kind][(i >> 2) % 2]), "cloak": Color("3c3a44"), "trousers": Color(["6b665c", "5c5040"][(i >> 3) % 2])}}

## In the north the deer are reindeer: a body of their own on the deer's bones (tools/sculpt/reindeer.py), and in all they do deer. Two of five are bulls, larger and with the great antlers;
## the cows bear small ones; no two quite of a colour. Which is which hangs on where it lives, so that it is the same when he comes back.
static func _reindeer(b: Foe) -> Fig:
	var i := absi(int(b.hx * 7.0 + b.hz))
	var bull := i % 5 < 2
	b.K = b.K.merged({"n": "Reindeer", "tall": 1.18 if bull else 1.06}, true)
	var f := Fig.beast("reindeer")
	var not_his := "antlersCow" if bull else "antlersBull"
	f.parts[not_his].free()
	f.parts.erase(not_his)
	f.tint("body", [Color.WHITE, Color(1.12, 1.10, 1.08), Color(0.90, 0.89, 0.90), Color(1.05, 1.07, 1.12)][(i >> 1) % 4])
	b.size = (0.91 if bull else 0.81) + 0.012 * ((i >> 2) % 4)
	return f

## Taken away for good.
static func gone(b: Foe) -> void:
	list.erase(b)
	if b.brain: b.brain.gone()
	b.off = true
	if Fight.carrying() == b: Fight.hand_over()
	b.queue_free()

## A dead one that lay on something lies on the ground there.
static func set_down(b: Foe, x: float, z: float) -> void:
	if not is_instance_valid(b): return
	b.held = false
	b.gone = 0.0
	b.p = Vector3(x, Frost.bed(x, z), z)
	Borne.off(b, x, z)

## Its time as a body is over: another of its kind comes up somewhere it lives.
static func bury(b: Foe) -> void:
	if b.once:
		gone(b)
		return
	var where: Array = b.den if b.den else homes(b.k)
	if where.is_empty(): where = [[b.hx, b.hz]]
	var q: Array = where[b.rng.randi() % where.size()]
	var at := Vector2(q[0], q[1]) if b.den else open_ground(q[0], q[1])
	b.held = false
	b.wait = 0.0
	b.put(at.x, at.y)
	dress(b)
	b.visible = false

## Taken to pieces on the table: gone, and another in the wood after a while.
static func spent(b: Foe) -> void:
	b.held = false
	if b.once:
		gone(b)
		return
	b.wait = 150.0
	b.visible = false
	b.hp = 0.0
	b.one = {}

## A place near this one where a beast can stand: dry, out of the yard, clear of trees.
static func open_ground(x: float, z: float) -> Vector2:
	for i in 40:
		var a := x + (_rng.randf() - 0.5) * i * 1.4
		var b := z + (_rng.randf() - 0.5) * i * 1.4
		if Land.coast(a, b) < 8.0 or Vector2(a, b).distance_to(YARD_AT) < 27.0: continue
		var free := true
		for q: Array in Things.near(a, b):
			if Vector2(q[0] - a, q[1] - b).length() < q[2] + 0.9:
				free = false
				break
		if free: return Vector2(a, b)
	return Vector2(x, z)

# ---------------------------------------------------------------- the world as they meet it


## The walls near a place, out of a grid of eight metres made when the walls change.
static func walls_near(x: float, z: float) -> Array: return Things.walls_near(x, z)

## The yard and the sea turn them: where one that means to go to n goes instead.
## Whoever hunts him comes after him into the water, as deep as it can stand, and out on the ice; at peace they keep 4 m from the shore.
const WADES := {"man": 0.8, "wolf": 0.45, "boar": 0.35, "bear": 1.0, "deer": 0.5, "cow": 0.5}

## How deep the still water is at a place; 0 on land and on the ice.
static func depth(x: float, z: float) -> float:
	if Frost.top(x, z, 9.0) > -100.0: return 0.0
	var fr = Land.fresh(x, z)
	return maxf(0.0, (0.0 if fr == null else fr) - Land.height(x, z))

static func keep_off(b: Foe, n: Vector3) -> Vector3:
	if b.cave and n.x > Land.UNDER: return b.p if Cave.stands(n.x, n.z) < b.p.y - 1.2 else n      # not over the edge of the abyss, by itself or by a blow
	var man := b.K.has("man")
	var deep := depth(n.x, n.z)
	var stands: bool = deep <= WADES.get("man" if man else b.k, 0.2) or deep < depth(b.p.x, b.p.z)
	b.wade = deep
	if man: return n if stands else b.p
	var hunts: bool = b.K.has("foe") and not b.calm() and b.st != "flee"
	var shore: bool = Land.coast(n.x, n.z) >= 4.0 or hunts or Land.coast(n.x, n.z) > Land.coast(b.p.x, b.p.z)
	var here := Vector2(b.p.x, b.p.z).distance_to(YARD_AT)
	var there := Vector2(n.x, n.z).distance_to(YARD_AT)
	var yard := there < YARD - 5.0 and there < here and not b.K.has("tame")
	if not yard and shore and stands or not b.alive and Land.height(n.x, n.z) > -0.6: return n
	if b.st != "flee": b.want = atan2(b.hx - b.p.x, b.hz - b.p.z)
	if yard and here < YARD - 5.5: n = b.p      # inside already: it turns, and walks out
	elif yard:
		var out := (Vector2(n.x, n.z) - YARD_AT).normalized() * (YARD - 5.0) + YARD_AT
		n = Vector3(out.x, n.y, out.y)
	if not (shore and stands): n = b.p
	if b.st == "charge":
		b.st = "rest"
		b.t = 1.0
	return n

## Running, it takes the open way that leads away from him: off the shore, round the yard and what stands about.
static func way(b: Foe, away: float) -> float:
	var best := away
	var m := -1e9
	for i in 16:
		var a := i * PI / 8.0
		var s := sin(a)
		var c := cos(a)
		var g := cos(a - away) + 0.7 * cos(a - b.yaw)
		for r: float in [3.0, 8.0, 14.0]:
			var x := b.p.x + s * r
			var z := b.p.z + c * r
			if Land.coast(x, z) < 5.0: g -= 3.0
			if Vector2(x, z).distance_to(YARD_AT) < YARD: g -= 3.0
			if r > 3.0: continue
			for q: Array in Things.near(x, z):
				if Vector2(q[0] - x, q[1] - z).length() < q[2] + 0.8:
					g -= 0.8
					break
		if g > m:
			m = g
			best = a
	return best

## The first beast or man a flying thing meets between two points: {b, t: how far along}, or null. side: whose it is (Foe.team); it goes by its own.
static func met(a: Vector3, b: Vector3, r := 0.0, side := 1) -> Variant:
	var best: Foe = null
	var m := 1.0
	var u := b - a
	var L := maxf(1e-6, u.length_squared())
	var mid := (a + b) * 0.5
	for q: Foe in list:
		if not q.alive or q.wait > 0.0 or q.K.has("tame") or q.team == side: continue
		if absf(q.p.x - mid.x) + absf(q.p.z - mid.z) > 4.0 + q.K.tall * 0.5 + u.length(): continue
		if q is Troll:      # as he stands, limb by limb
			var n: float = q.crossed(a, b, r)
			if n >= 0.0 and n <= m:
				m = n
				best = q
			continue
		var f := Vector3(sin(q.yaw), 0, cos(q.yaw))
		for e: float in [-0.45, 0.0, 0.5]:
			var c: Vector3 = q.p + f * e * q.K.len * 1.3 + Vector3(0, q.K.tall * (0.80 if e > 0.3 else 0.66), 0)
			var t := clampf((c - a).dot(u) / L, 0.0, 1.0)
			if (a + u * t).distance_to(c) < maxf(0.34, q.K.r * 0.62) + r and t <= m:
				m = t
				best = q
	return {"b": best, "t": m} if best else null

# ---------------------------------------------------------------- what they think

## Nobody hunts him: he is aboard, sits and talks, or a panel is open (the bag only while he stands still with it).
static func at_peace() -> bool:
	var S: Variant = Play.S
	if S is Dictionary and (S.get("aboard") or Ship.on_deck()): return true
	return Main.it.hero.get("fixed") != null or Main.it.busy() and not (Main.it.roams() and Main.it.hero.speed > 0.3)

## Whether a boar comes at him: not before he has been sent for one, and not when he carries a beast already.
static func bold(b: Foe) -> bool:
	if Arena.here or b.K.has("atk") or b.k != "boar": return true
	var S: Variant = Play.S
	if not S is Dictionary or not S.has("q"): return true
	return Play.at("meat") == 0 and Fight.carrying() == null

static func heard() -> float:
	var h: Variant = Main.it.hero
	if h.one.has("blow"): return HEAR.run
	if h.speed < 0.3: return HEAR.still
	if Fight.sneaking(): return RuneUtility.hush(HEAR.sneak) * Garb.clinks()
	return HEAR.walk if h.speed < 2.6 else HEAR.run if h.speed < Hero.SPRINTS else HEAR.sprint

## What it does now: [how fast, which way it means to face, how quickly it turns there].
static func think(b: Foe, dt: float) -> Array:
	var h: Variant = Main.it.hero
	var dx: float = b.p.x - h.p.x
	var dz: float = b.p.z - h.p.z
	var out := not at_peace()
	var m := []
	if b.K.has("atk"): m = _hunter(b, dt, h, out)
	elif b.K.has("tame"): m = _tame(b, h, dx, dz)
	elif b.k == "deer": m = _deer(b, dt, h, dx, dz, out)
	elif b.dummy: return [0.0, atan2(-dx, -dz), 4.0]
	elif out or not b.calm(): m = _boar(b, dt, h, dx, dz, out)
	return m if m else _graze(b, h, dx, dz, out)

## At peace: it wanders about where it lives.
static func _graze(b: Foe, h: Variant, dx: float, dz: float, out: bool) -> Array:
	if b.bound:
		b.bound = Vector2(b.p.x - b.hx, b.p.z - b.hz).length() > b.roam * 0.5
		var a: Variant = Fight.ask(Cave, "way", [b.p.x, b.p.z, Vector2(b.hx, b.hz)]) if b.cave else null
		return [1.95, a if a is float else atan2(b.hx - b.p.x, b.hz - b.p.z) + sin(b.p.x * 0.17 + b.p.z * 0.11) * 0.3, 2.0]
	if b.t < 0.0:
		b.go = 0.0 if b.rng.randf() < 0.55 or not b.eats else 1.0
		b.eats = b.go > 0.0 or b.eats and b.rng.randf() < 0.6 or not b.eats   # it lifts its head now and then, and goes on eating
		b.t = 2.5 + b.rng.randf() * 6.0 if b.eats else 1.2 + b.rng.randf() * 2.0
		b.want = atan2(b.hx - b.p.x, b.hz - b.p.z) if Vector2(b.p.x - b.hx, b.p.z - b.hz).length() > b.roam else b.rng.randf() * TAU
	if b.night and out and not h.down:   # a pack out hunting follows him at a trot, each a little to its own side
		return [b.K.run * 0.5, atan2(-dx, -dz) + sin(b.p.x * 0.3 + b.p.z * 0.2) * 0.35, 2.2]
	return [b.go * (b.K.pace[0] * (0.9 if b.K.has("atk") else 1.0) if b.K.has("atk") or b.K.has("tame") else 1.0), b.want, 2.2]

## Whoever hunts him and comes no nearer, for a stone, a wall or a ledge between them, does not stand there running on the spot: after a while it tries to one side of it and to the other,
## and then it gives him up and goes home (Angus, GD, 2026-12-31: he and a wolf of the cave had stood an hour at either side of a stone). wants: whether it means to get at him now;
## while it waits its turn at its ring nothing is counted, and it begins anew when he goes elsewhere or it has got to him. True when it has given him up.
const TRIES := 4.0
const GIVES_UP := 8.0
const LETS_BE := 15.0      ## so long it leaves him alone then, unless he strikes it or goes elsewhere
const MOVED := 4.0         ## metres he has gone when he stands somewhere else
static func in_vain(b: Foe, dt: float, h: Variant, wants: bool) -> bool:
	var at := Vector2(h.p.x, h.p.z)
	if b.td < b.nearest - 0.3 or at.distance_to(b.mark) > MOVED or b.td < b.K.r + 2.2 and not Houses.between(b.p.x, b.p.z, at.x, at.y, maxf(b.p.y, h.p.y)):
		b.vain = 0.0
		b.nearest = b.td
		b.mark = at
		return false
	if wants: b.vain += dt
	if b.vain < GIVES_UP: return false
	b.vain = 0.0
	b.nearest = INF
	b.lets = LETS_BE
	b.grudge = 0.0
	b.st = "graze"
	b.t = 1.0
	b.a = {}
	b.bound = b.leash < 1000.0
	return true

## Which way round it goes when straight on is no use: first to one side, then to the other.
static func round_it(b: Foe) -> float:
	return 0.0 if b.vain < TRIES else 1.35 * b.way0 * (1.0 if b.vain < (TRIES + GIVES_UP) * 0.5 else -1.0)

## Whether no other is after him: then it waits for nobody's turn but its own breath.
static func _alone(b: Foe) -> bool:
	for q: Foe in list:
		if q != b and q.alive and q.K.has("atk") and not q.calm() and q.d < 20.0: return false
	return true

## Whether it leaves him alone yet, having given him up.
static func lets_be(b: Foe, h: Variant) -> bool:
	return b.lets > 0.0 and b.grudge <= 0.0 and Vector2(h.p.x, h.p.z).distance_to(b.mark) <= MOVED

static func _hunter(b: Foe, dt: float, h: Variant, out: bool) -> Array:
	b.side = 0.0
	if b.st == "graze" and out and not h.down and absf(h.p.y - b.p.y) < 4.0 and not lets_be(b, h):
		var far: float = minf(b.see if b.see > 0.0 else b.K.see, (RuneUtility.hush(9.0) * Garb.clinks() if Fight.sneaking() else 24.0) if b.night else heard() * 1.1 + 2.0)
		if b.d < far or b.grudge > 0.0 and b.d < 60.0:
			b.st = "rouse"
			b.t = 0.65
			Snd.at("tell", b.p, 1.1, 0.7 if b.K.has("boss") else 1.1)
			Snd.at(b.K.voice, b.p, 1.4 if b.K.has("boss") else 0.8, 0.62 if b.K.voice == "wolf" else 0.8)
			b.wake()
	var m := Foes.mind(b, dt, h, list)
	if m.is_empty(): return m
	var wants: bool = m[0] > 0.0 or absf(h.p.y - b.p.y) >= 2.6 if b.st == "close" else b.st in ["wind", "strike", "rest"]
	if b.K.has("shoots") or b.K.has("fears") and Fight.torch_lit() and not b.cave: b.vain = 0.0      # it stands off because it shoots, or for the fire in his hand
	elif in_vain(b, dt, h, wants or b.st == "close" and _alone(b)): return []
	if b.cave and m[0] > 0.0 and b.st == "close":   # under the rock it goes round the corners and over the bridge
		var a: Variant = Fight.ask(Cave, "way", [b.p.x, b.p.z])
		if a is float:
			b.side = 0.0
			return [maxf(m[0], b.K.trot), a, m[2]]
	if b.vain > TRIES and wants and b.st == "close": return [maxf(m[0], b.K.trot), m[1] + round_it(b), m[2]]
	return m

static func _tame(b: Foe, h: Variant, dx: float, dz: float) -> Array:
	if b.d < 1.6 and h.speed > 3.0 and b.st != "flee":
		Ears.startled(b)
		b.st = "flee"
		b.t = 0.9
		b.want = atan2(dx, dz) + (b.rng.randf() - 0.5)
	if b.st != "flee": return []
	if b.t < 0.0:
		b.st = "graze"
		b.t = 2.0
	return [b.K.run * 0.7, b.want, 5.0]

static func _deer(b: Foe, dt: float, h: Variant, dx: float, dz: float, out: bool) -> Array:
	var bay := Kin.at_bay(b, dt, h, dx, dz)
	if bay: return bay
	# with the wind in his face she hears him later, with it at his back sooner; one that has just fled him listens better
	var ear: float = heard() * (1.0 + 0.3 * wind_to(b)) * (1.3 if b.grudge > 0.0 else 1.0)
	if out and b.d < ear and b.st != "flee": b.flee(h.p)
	if b.st != "flee":
		b.wit -= dt
		if out and b.wit < 0.0:      # the others of the herd run when they see one run
			b.wit = 0.15 + b.rng.randf() * 0.5
			if b.d < 60.0 and list.any(func(q: Foe) -> bool: return q != b and q.k == "deer" and q.alive and q.st == "flee" and q.d < 40.0 and q.p.distance_squared_to(b.p) < 196.0):
				b.flee(h.p)
				return [b.K.run, b.want, 5.0]
		# a little further off she only pricks up her ears: she stands and listens his way, and goes on eating if he keeps still
		if out and b.d < ear * 1.35 + 3.0 and heard() > HEAR.sneak * Garb.clinks():
			if b.wary <= 0.0: b.want = atan2(-dx, -dz)
			b.wary = maxf(b.wary, 1.8)
		if b.wary <= 0.0: return []
		b.wary -= dt
		if b.wary <= 0.0:
			b.go = 0.0
			b.eats = true
			b.t = 2.0
		return [0.0, b.want, 2.6]
	b.wit -= dt
	if b.wit < 0.0:
		b.wit = 0.2
		b.want = way(b, atan2(dx, dz))
	if b.t < 0.0:
		if b.d < 38.0: b.t = 1.5
		else:
			b.st = "graze"
			b.t = 2.0
			b.hx = b.p.x
			b.hz = b.p.z
			b.want = b.yaw
			b.grudge = 40.0
	# it does not run as a line is drawn; and one that is wounded slows, and leaves its blood on the ground for him to follow
	var part := b.hp / b.most
	if part < 0.999: _bleeds(b, dt)
	return [b.K.run * (1.0 if part > 0.999 else lerpf(0.60, 0.92, part)), b.want + sin(b.p.x * 0.45 + b.p.z * 0.38) * (0.30 if b.d < 24.0 else 0.12), 5.0]

static func _bleeds(b: Foe, dt: float) -> void:
	b.dust -= dt
	if b.dust > 0.0 or b.d > 60.0: return
	b.dust = 0.32 + b.rng.randf() * 0.5
	Bits.burst("blood", b.p + Vector3(0, b.K.tall * 0.45, 0), 4, 0.1, 0.4)

## 1 when the wind goes from him to it, -1 when it goes the other way.
static func wind_to(b: Foe) -> float:
	var w: Variant = Main.it.sky.get("wind")
	if not w is Vector2 or w.length() < 0.01: return 0.0
	return w.normalized().dot(Vector2(b.p.x - b.him.p.x, b.p.z - b.him.p.z).normalized())

static func _boar(b: Foe, dt: float, h: Variant, dx: float, dz: float, out: bool) -> Array:
	var aw := atan2(-dx, -dz)
	var off := absf(angle_difference(b.yaw, aw))
	var yard := Vector2(h.p.x, h.p.z).distance_to(YARD_AT)
	b.pz -= dt
	if b.calm():
		var near: float = minf(b.K.see if bold(b) else 5.0, heard() * 0.75)
		if b.grudge > 0.0: near = 40.0
		if out and not h.down and b.d < near and (yard > YARD or Arena.here) and absf(h.p.y - b.p.y) < 3.0 and not lets_be(b, h):
			b.st = "turn"
			b.t = 0.55
			Snd.at("boar", b.p, 0.4, 0.8)
		else: return []
	elif h.down or not out or b.d > (24.0 if b.grudge <= 0.0 else 60.0) or yard < YARD - 4.0 and not Arena.here or Vector2(b.p.x - b.hx, b.p.z - b.hz).length() > 42.0 and b.grudge <= 0.0:
		b.st = "graze"
		b.t = 0.0
		return []
	elif in_vain(b, dt, h, true): return []
	match b.st:
		"turn":
			if b.t < 0.0 and b.d < 2.5 and off < 0.5:   # too near to run at him: it hooks with its tusks
				b.st = "gore"
				b.hooked = true
				b.stung = 0
				b.wt = HOOKS
				b.t = b.wt
				b.did = false
				Snd.at("tell_boar", b.p, 1.2, 1.1)
			elif b.t < 0.0 and b.d < 9.0 and off < 0.4:
				b.st = "warn"
				b.wt = WARNS if b.warned else WARNS_FIRST
				b.t = b.wt
				b.scrapes = 0
				Snd.at("tell_boar", b.p, 1.5)
				Snd.at("boar", b.p, 0.35, 0.7)
			return [2.6 if b.d > 7.0 or b.vain > TRIES else 0.0, aw + round_it(b), 9.0]
		"warn":
			_scrape(b)
			if b.t < 0.0:
				b.warned = true
				b.st = "charge"
				b.t = 1.15
				b.did = false
				b.stung = 0
				b.dust = 0.0
			return [0.0, aw, 7.0 if b.t > 0.2 else 0.0]
		"gore": return _gore(b, aw, off)
		"charge": return _charge(b, dt, off)
		"rest":
			if b.t < 0.0:
				if b.hooked and b.d < 4.0: _makes_room(b, aw)
				else:
					b.st = "turn"
					b.t = 0.1
			return [0.0, aw if b.t < 0.35 else b.yaw, 6.0]
		"back":
			if b.t < 0.0 or b.d > 8.0:
				b.st = "turn"
				b.t = 0.2
			return [6.6, b.want, 9.0]
	return []

## Before it runs at him it lowers its head and scrapes the ground, so that he sees it from where he stands: longer the first time.
const HOOKS := 0.52        ## how long it tells of its tusks
const WARNS_FIRST := 1.25
const WARNS := 0.90

## The sound and the turf of it, each time the forefoot is drawn back over the ground; the foot, the head and the dust are paws.gd's (`_paw_ground`).
static func _scrape(b: Foe) -> void:
	var gone := b.wt - b.t
	if gone < (b.scrapes + 0.45) * Paws.SCRAPE or gone > b.wt * 0.94: return
	b.scrapes += 1
	var f := Vector3(sin(b.yaw), 0, cos(b.yaw))
	Bits.burst("clod", b.p + f * 0.5 + Vector3(0, 0.08, 0), 7, 0.15, 1.0, -f * 2.0 + Vector3(0, 0.6, 0))
	Snd.at("bush", b.p, 0.8, 0.7)
	if b.scrapes == 2: Snd.at("boar", b.p, 0.4, 0.85)

static func _gore(b: Foe, aw: float, off: float) -> Array:
	if b.t > 0.0: return [0.0, aw, 8.0 if b.t > 0.16 else 0.0]
	if b.one.is_empty() and not b.did: b.one = {"n": "attack", "t": 0.0, "d": 0.34}
	if not b.did and b.d < 1.35 and off < 1.0:
		b.did = true
		match Fight.struck(b.K.dmg * TUSKS * b.dm, b, {"go": 7.5}):
			"parry": b.stagger(1.9)
			"block": b.stagger(0.6)
			"miss": b.did = false
			_: _makes_room(b, aw)
	if b.st == "gore" and b.t < -0.22:
		b.st = "rest"
		b.t = 0.85
	return [7.5, b.yaw, 0.0]

const TUSKS := 0.5         ## what its tusks do close by, of what it does at a run

## It has hooked him: it trots off to have room, and comes again at a run.
static func _makes_room(b: Foe, aw: float) -> void:
	b.st = "back"
	b.t = 1.6
	b.hooked = false
	b.want = way(b, aw + PI)

static func _charge(b: Foe, dt: float, off: float) -> Array:
	b.dust -= dt
	if b.dust < 0.0:
		b.dust = 0.07
		Bits.burst("dust", b.p + Vector3(0, 0.1, 0), 2)
	if not b.did and b.d < 1.25 and off < 1.2:
		b.did = true
		match Fight.struck(b.K.dmg * b.dm, b, {"go": b.K.run, "charge": true}):
			"parry": b.stagger(1.9)
			"block": b.stagger(0.8)
			"hit":
				b.one = {"n": "attack", "t": 0.0, "d": 0.35}
				b.t = minf(b.t, 0.3)
				b.home_ = true
			_: b.t = minf(b.t, 0.3)
	if b.t < 0.0 and b.st == "charge":      # past him it stands and gets its breath; when it has thrown him it is upon him again
		b.st = "rest"
		b.t = 0.40 if b.home_ else 1.15
		b.home_ = false
	return [b.K.run, b.yaw, 0.0]

# ---------------------------------------------------------------- one frame

# ---- the grass under the dead ----

const BED := {"beast": ["hips", "chest", "neck", "head"], "man": ["LeftFoot", "LeftLeg", "Hips", "Spine2", "Head", "Spine2", "Hips", "RightLeg", "RightFoot"]}
const BED_WIDE := {"wolf": 0.31, "deer": 0.30, "boar": 0.34, "bear": 0.52, "man": 0.21, "brute": 0.85, "crawler": 0.4, "jutul": 0.4, "thurs": 2.4}
static var _beds := {}              ## the bodies that press the grass flat: [the body, where it lay, its points on the ground, how wide]

## The grass is pressed flat under a body for as long as it lies there. Called every tick; a body is given its bed when it has come to rest.
static func _lie_down(dt: float) -> void:
	for id: int in _beds.keys():
		var q: Array = _beds[id]
		if is_instance_valid(q[0]) and (_fallen() if q[0] is Hero else _lies(q[0])) and _middle(q[0]).distance_to(q[1]) < 0.35: continue
		_beds.erase(id)
		Build.look_again(q[1])
	for b in list:
		if b.alive or _beds.has(b.get_instance_id()) or not _lies(b): continue
		_press(b, "man" if b.K.has("man") else b.k)
	var h: Hero = Main.it.hero
	_down_t = _down_t + dt if h.down else 0.0
	if _fallen() and not _beds.has(h.get_instance_id()): _press(h, "man")

static func _press(b: Variant, kind: String) -> void:
	var points := PackedVector2Array()
	for n: String in BED.man if kind == "man" else BED.beast:
		var o: Vector3 = b.fig.bone(n).origin
		points.append(Vector2(o.x, o.z))
	var at := _middle(b)
	_beds[b.get_instance_id()] = [b, at, points, BED_WIDE.get(kind, 0.25)]
	Build.look_again(at)

## The hero himself has fallen and lies still.
static func _fallen() -> bool: return _down_t > 1.3
static var _down_t := 0.0

static func _lies(b: Foe) -> bool:
	return b.st == "dead" and not b.held and b.wait <= 0.0 and b.visible and b.fig != null and b.gone > b.K.get("falls", 1.3) and (b.fig.fall == null or b.fig.fall.asleep and not b.fig.fall.afloat)

static func _middle(b: Variant) -> Vector3:
	return b.fig.bone("Hips" if b is Hero or b.K.has("man") else "chest").origin

static func covers(x: float, z: float) -> bool:
	var at := Vector2(x, z)
	for q: Array in _beds.values():
		if maxf(absf(q[1].x - x), absf(q[1].z - z)) > (1.7 if q[3] < 0.6 else 6.0 * q[3]): continue
		for i in q[2].size() - 1:
			if at.distance_to(Geometry2D.get_closest_point_to_segment(at, q[2][i], q[2][i + 1])) < q[3]: return true
	return false

static func start(_scene: Variant = null, _deer: Variant = null, _boar_: Variant = null, _game: Variant = null) -> void:
	list = []
	YARD_AT = Vector2(-9, 17) if Waters.at_home() else Vector2(1e7, 1e7)
	_beds = {}
	_rng.seed = 41
	it = Beasts.new()
	it.name = "Beasts"
	Main.it.add_child(it)

## The starter island's own boars and deer.
static func settle() -> void:
	if not Waters.at_home(): return
	for kind: String in HOMES:
		for q: Array in HOMES[kind]:
			var at := open_ground(q[0], q[1])
			make(kind, at.x, at.y)

static var _steps := 0      # its own count: a test plays many steps in one picture

static func tick(dt: float, _h: Variant = null) -> void:
	Digest.tick(dt)
	var h: Variant = Main.it.hero
	_steps += 1
	var n := _steps
	for i in range(list.size() - 1, -1, -1):
		var b := list[i]
		if b.wait > 0.0:
			b.wait -= dt
			if b.wait <= 0.0: bury(b)
			continue
		var far := absf(b.p.x - h.p.x) + absf(b.p.z - h.p.z)
		if b.alive and not b.held and (b.calm() or b.K.has("tame")):
			# what is far off and at peace stands still; what is a little nearer thinks every fourth frame, or eighth; and as long as one sees it thirty times a second, or fifteen, and goes on between as it went
			if far > maxf(260.0, b.K.get("far", 0.0)):
				b.d = 999.0
				b.visible = false
				continue
			var off := far > 60.0 * maxf(1.0, b.K.get("big", 1.0))
			if off and not (b.visible and b.fig and b.fig.seen()):
				b._late += dt
				if (n + i) % (4 if far < 130.0 else 8): continue
				b.tick(minf(b._late, 0.1))
				b._late = 0.0
				continue
			if not b is Troll and (off or b._every > 0.0):      # (they have a tick of their own, and are whole as long as one sees them)
				b.paced((0.033 if far < 130.0 else 0.066) if off else 0.0, dt)
				continue
		b.tick(dt)
	TrollStone.tick(dt)
	TrollChild.tick(dt)
	Edge.it.foes(dt)
	_lie_down(dt)

## A dead one laid somewhere by hand: over a stone at a blot.
static func lay(b: Foe, where: Vector3, yaw := 0.0) -> void:
	b.held = true
	b.p = where
	b.yaw = yaw
	b.d = 0.0
	b.visible = true
	b.transform = Transform3D(Basis(Vector3.UP, yaw), where)
