class_name Ship
extends Node3D
## His ships on the water: how they lie, sail and are rowed, how he comes aboard and ashore, and his walking about on their decks. Which ships he has is src/fleet.gd's; what each is like and costs
## src/keels.gd's; how she is drawn src/vessel.gd's; how she floats and what stops her src/hull.gd's; how she is built src/shipyard.gd's; who sits in her src/crew.gd's.
## The wind is out of the west, and with it behind or abeam she runs; into its eye she still makes half her way: a bonus, never a punishment.
## Ship.b is the ship at hand: the one he had to do with last. Ship.at() gives it, or null.

const OUT := 230.0                              ## so far from any land is deeper water
const BACK := 340.0                             ## and so far out the wind brings her round
const SEEN := 700.0                             ## so far off she is drawn
const LET := [0.0, 0.55, 1.0]                   ## how far the sail is let down at each height of it
const TILLER := Vector3(0.90, 0.17, 0.15)       ## where his hand is on it, by the steering oar's own measure
const LAMP := Vector3(0, -0.012, 0)              ## the horn of the lantern, from the middle of it
const STROKE := 1.9                             ## seconds: a crew's

## The sail, the oars and the rest of her, besides the hull.
class Craft extends Hull:
	var rec := {}                               ## what is saved of her (Fleet)
	var body: Vessel
	var M := {}                                 ## her marks
	var of := {}                                ## her numbers (Keels.KIND)
	var hands: Crew                             ## who is in her
	var goods: Node3D                           ## what lies in her hold
	var sail := 0                               ## how much of it he has asked for: none, half, all
	var rows := false                           ## the crew is at the oars
	var hung := 0.0                             ## how far down it has come
	var full := 0.0                             ## how full it stands
	var boom := 0.0                             ## the way the yard is braced
	var steer := 0.0
	var shiver := 0.0                           ## the wind is not in it
	var ph := 0.0                               ## where in the stroke
	var pull := 0.0                             ## how much of a stroke they take: it grows as they fall in
	var gust := 0.0
	var _creak := 6.0
	var lamp: Lights.Source                     ## the lantern at her stern, lit of a night when anybody is aboard
	var flame: Node3D
	func inv() -> Transform3D: return at().affine_inverse()
	func men() -> int: return hands.count() if hands else 0
	func oars() -> int: return M.oars.size() if rec.kind != "faering" else 2      ## how many can row: in the faering each man has a pair
	func fit() -> String: return rec.get("fit", "none")

static var it: Ship
static var b: Craft                             ## the ship at hand
static var all: Array[Craft] = []               ## every ship of his in this water that floats
static var deck_of: Craft                       ## the one on whose deck he walks

## The one at hand as she is drawn.
var body: Vessel:
	get: return b.body if b else null
var _foam := 0.0
var _told := 0.0
var _ended := false                             ## the end stands open: when it is shut she turns home again,
static var onward := false                      ## unless he has said that he sails on
var _wants := 0.0                               ## how far off the eye was before he went aboard

static func start(_scene = null) -> void:
	b = null
	deck_of = null
	all = []
	it = Ship.new()
	Main.it.add_child(it)
	it._afloat()
	Shipyard.start()

## Every ship that floats in this water is there, and the one he had to do with last is at hand.
func _afloat() -> void:
	Fleet.adopt()
	for c in all: _away(c)
	all = []
	b = null
	for r: Dictionary in Fleet.list():
		if int(r.laid) < Keels.DONE or not Fleet.here(r): continue
		if not r.has("x"): r.merge(Shipyard.berth(null, r.kind), true)
		_clear(r)
		_out(r)
	for c in all: if int(c.rec.id) == int(Fleet._s().at): b = c
	if b == null and all.size(): b = all[-1]

## A jetty has been laid where she lay when the game was saved (the land is still being shaped): she is moved to the nearest water clear of it, or no oar would ever bring her out (Wayne, QA).
func _clear(r: Dictionary) -> void:
	var M := Keels.marks(r.kind)
	var o := Vector2(sin(r.yaw), cos(r.yaw))
	var at := Vector2(r.x, r.z)
	if not _under(at, o, M.L, 0.0): return
	for far in range(2, 60, 2):
		for i in 16:
			var q := at + Vector2.from_angle(i * TAU / 16.0) * far
			if _under(q, o, M.L, M.B * 0.5 + 0.6) or not Shipyard.bears(q, o, M): continue
			r.merge({"x": q.x, "z": q.y}, true)
			return

## Whether the boards of a jetty would lie over her there: along her middle line, or so far to either side.
static func _under(q: Vector2, o: Vector2, long: float, side: float) -> bool:
	for u: float in [-0.46, -0.23, 0.0, 0.23, 0.46]:
		for s: float in [-side, side]:
			var e := q + o * long * u + Vector2(o.y, -o.x) * s
			if Things.slab_at(e.x, e.y, 1.6) > 0.1: return true
	return false

func _away(c: Craft) -> void:
	c.lie(false)
	if deck_of == c: deck_of = null
	if c.lamp: Lights.drop(c.lamp)
	c.lamp = null
	if c.hands: c.hands.gone()
	if c.body: c.body.queue_free()

## One of them set out on the water where she is.
func _out(r: Dictionary) -> Craft:
	var c := Craft.new(Keels.hull(r.kind), r.x, r.z, r.yaw)
	c.rec = r
	c.M = Keels.marks(r.kind)
	c.of = Keels.KIND[r.kind]
	c.body = Vessel.of(r.kind, r.look)
	add_child(c.body)
	c.hands = Crew.new(c)
	fitted(c)
	stowed(c)
	c.lie(true)
	c.body.transform = c.at()
	all.append(c)
	return c

static func craft(id: int) -> Craft:
	for c in all: if int(c.rec.id) == id: return c
	return null

static func at() -> Craft: return b
static func _st() -> Dictionary: return b.rec if b else {}
static func hand(c: Craft) -> void:
	b = c
	Fleet._s().at = c.rec.id

## She lies there from now on.
static func put(x: float, z: float, yaw: float) -> void: if b: set_at(b, x, z, yaw)

static func set_at(c: Craft, x: float, z: float, yaw: float) -> void:
	c.lie(false)
	c.rec.merge({"x": x, "z": z, "yaw": yaw, "water": Fleet.water()}, true)
	c.x = x
	c.z = z
	c.yaw = yaw
	c.y = NAN
	c.v = 0.0
	c.u = 0.0
	c.w = 0.0
	c.sail = 0
	c.rows = false
	c.float_(1.0)
	c.body.transform = c.at()
	c.lie(true)

static func home() -> void:
	if b == null: return
	b.yaw += PI
	b.x += sin(b.yaw) * 40.0
	b.z += cos(b.yaw) * 40.0
	b.y = NAN
	b.v = 0.0
	b.w = 0.0
	b.sail = 0
	b.rows = false
	Main.it.view.yaw = b.yaw
	b.float_(1.0)

# ---------------------------------------------------------------- what the yard says of her, asked here too

static func stage() -> int: return Fleet.stage()
static func _slip() -> Variant: return Shipyard.first()
static func _down(x: float, z: float) -> Vector2: return Shipyard.down(x, z)
static func _water(x: float, z: float, o: Vector2) -> Variant: return Shipyard.water(x, z, o)
static func settle(g: Variant) -> void: Shipyard.settle(g)
static func refuse(g: Variant) -> String: return Shipyard.refuse(g)

# ---------------------------------------------------------------- her looks

## Each row of choices: what of her look it sets, its name, its choices, how many of them are free from the start, the lesson that gives the rest, and when it has no say.
const ROWS := [
	{"id": "sail_a", "n": "Sail", "of": Keels.CLOTH, "free": 2, "lesson": "l_dyes"},
	{"id": "pattern", "n": "Pattern", "of": Keels.PATTERN, "free": 2, "lesson": "l_patterns"},
	{"id": "sail_b", "n": "Second colour", "of": Keels.CLOTH, "free": 2, "lesson": "l_dyes", "not": ["pattern", "plain"]},
	{"id": "tar", "n": "Hull", "of": Keels.TAR, "free": 4},
	{"id": "trim", "n": "Painted strake", "of": Keels.TRIM, "free": 2, "lesson": "l_paints"},
	{"id": "rail", "n": "Rail", "of": Keels.RAIL, "free": 2},
	{"id": "paint_a", "n": "Shields", "of": Keels.PAINT, "free": 2, "lesson": "l_paints", "not": ["rail", "bare"]},
	{"id": "paint_b", "n": "Every other", "of": Keels.PAINT, "free": 2, "lesson": "l_paints", "not": ["rail", "bare"]},
	{"id": "head", "n": "Stem", "of": Keels.HEAD, "free": 1, "lesson": "l_heads"}]

## Old Aslak's lessons for them, as Data.items().LESSONS has the others; the costs are the flat game's.
const LESSONS := [
	{"id": "l_dyes", "n": "Dyes for the sail", "t": "Every colour, from berries and the cave's mushrooms", "c": {"berries": 8, "mushroom": 2}, "after": "l_sail", "pic": "berries"},
	{"id": "l_patterns", "n": "The sail's patterns", "t": "Checks, a border, and lozenges", "c": {"fiber": 6, "angelica": 2}, "after": "l_sail", "pic": "sailcloth"},
	{"id": "l_paints", "n": "Shield paints", "t": "Every colour for the shields and the strake", "c": {"berries": 4, "wolfPelt": 1}, "after": "l_sail", "pic": "berries"},
	{"id": "l_heads", "n": "Carved stem heads", "t": "A dragon, a snake or a bear", "c": {"wood": 6, "antler": 2}, "after": "l_sail", "pic": "antler"}]

## What she wears, a word a row: the ship at hand, or the one asked for.
static func look(r: Variant = null) -> Dictionary:
	var l: Dictionary = Keels.LOOK.duplicate()
	var of: Dictionary = r if r is Dictionary else _st()
	var kept: Dictionary = of.get("look", {})
	for q: Dictionary in ROWS:
		if (q.of as Dictionary).has(kept.get(q.id, "")): l[q.id] = kept[q.id]
	return l

## Everything she can wear, for the panel, row by row: [{id, n, on: whether the row has a say in this look, of: [{id, n, c: its colour or "", now, ok: he knows how, why}]}].
static func looks(l := look()) -> Array:
	return ROWS.map(func(r: Dictionary) -> Dictionary:
		var knows: bool = not r.has("lesson") or Play.S.held.has(r.lesson) or Grounds.gratis()
		var i := -1
		return {"id": r.id, "n": r.n, "on": not r.has("not") or l[r.not[0]] != r.not[1], "of": r.of.keys().map(func(k: String) -> Dictionary:
			i = r.of.keys().find(k)
			var ok: bool = knows or i < r.free
			return {"id": k, "n": r.of[k].n, "c": r.of[k].get("c", ""), "now": l[r.id] == k, "ok": ok, "why": "" if ok else "Old Aslak knows how"})})

## She puts on what l says (any of the rows' words, the rest stays) and is seen in it at once. keep false: only to be looked at, dress({}) gives back what she wore.
static func dress(l: Dictionary, keep := true, c: Craft = null) -> void:
	if c == null: c = b
	if c == null: return
	var now := look(c.rec)
	for r: Dictionary in ROWS:
		if (r.of as Dictionary).has(l.get(r.id, "")): now[r.id] = l[r.id]
	if keep:
		c.rec.look = now
		Play.save()
	c.body.wear(now)

## What her fitting puts in her: a voyager's tent and kettle, a cargo ship's stakes and lashings, a raider's rack.
static func fitted(c: Craft) -> void: c.body.fit(c.fit())

# ---------------------------------------------------------------- where he can stand in her

## Her deck, her thwarts, her chests and the helmsman's step: how high it is there in her own measure. He goes from thwart to thwart where they lie close, and stands on the boards between them.
static func boards(c: Craft, x: float, z: float, going := false) -> float:
	var S: Array = Keels.side(c.M, z)
	var h: float = S[3]
	if c.M.step.size() and absf(x - c.M.step[0]) < c.M.step[2] and absf(z - c.M.step[1]) < c.M.step[3]: return c.M.step[4]
	for q: Array in c.M.get("stairs", []):      # the steps out of a deep hold
		var far: float = (z - q[0]) / q[1]
		if absf(x) < 0.5 and far > 0.0 and far < 2.0: return float(q[2]) + float(q[3]) * (2.0 if far < 1.0 else 1.0)
	for q: Dictionary in c.M.oars:
		var top: float = q.seat[2]
		if c.rec.kind in ["faering", "karve"]:
			if absf(z - q.seat[1]) < (0.52 if going else 0.15): h = maxf(h, top)
		elif absf(x - q.seat[0]) < 0.34 and absf(z - q.seat[1]) < 0.19: h = maxf(h, top)
	return h

const STEP_UP := 0.55
## The deck under a place in the world for one whose feet are at y, or -1e9.
static func deck(x: float, z: float, y: float) -> float:
	if Main.it.hero and Main.it.hero.swim: return -1e9      # out of the water he comes over her side, not through it
	for c in all:
		if absf(c.x - x) > c.M.L * 0.5 or absf(c.z - z) > c.M.L * 0.5 or Hull.leaping(): continue
		var T := c.at()
		var q := T.affine_inverse() * Vector3(x, y, z)
		if absf(q.z) > c.M.L * 0.46: continue
		if absf(q.x) > Keels.side(c.M, q.z)[1]: continue
		var h: float = Main.it.hero.speed if Main.it.hero else 0.0
		var on := T * Vector3(q.x, boards(c, q.x, q.z, h > 0.6), q.z)
		if on.y <= y + STEP_UP or deck_of == c: return on.y
	return -1e9

## Her sides, her stems and her mast hold him in while his feet are lower than her rail. Asked by the hero at each of his steps.
static func held_in(nx: float, nz: float, y: float) -> Vector2:
	var c: Craft = deck_of
	var T := c.at()
	var q := T.affine_inverse() * Vector3(nx, y, nz)
	var far: float = c.M.L * 0.46
	var over: float = q.y - Keels.side(c.M, clampf(q.z, -far, far))[2]
	if over > -0.35 and (not Main.it.hero.ground or over > 0.0): return Vector2(nx, nz)      # only in a leap, however low her rail is beside a high deck
	q.z = clampf(q.z, -far + 0.5, far - 0.5)
	var free: float = maxf(c.M.L * 0.30, absf(c.M.helm[1] if q.z < 0.0 else c.M.bow[1]))
	while absf(q.z) > free and Keels.side(c.M, q.z)[0] < c.M.B * 0.13: q.z = move_toward(q.z, 0.0, 0.08)      # where her planks end
	var half: float = maxf(0.05, minf(Keels.side(c.M, q.z)[1] - 0.24, maxf(Keels.side(c.M, q.z)[0] + 0.18, 0.12)))
	q.x = clampf(q.x, -half, half)
	var m := Vector2(q.x - c.M.mast[0], q.z - c.M.mast[1])
	var r: float = 0.24 + 0.012 * c.M.masth
	if m.length() < r:
		m = (m if m.length() > 0.01 else Vector2(1, 0)).normalized() * r
		q.x = c.M.mast[0] + m.x
		q.z = c.M.mast[1] + m.y
	# a deck too high to step up on is a wall to who stands below it
	if boards(c, q.x, q.z, true) > q.y + STEP_UP:
		var p := c.inv() * (Main.it.hero.p as Vector3)
		if boards(c, p.x, q.z, true) <= q.y + STEP_UP: q.x = p.x
		elif boards(c, q.x, p.z, true) <= q.y + STEP_UP: q.z = p.z
		else: q = p
	var o := T * q
	return Vector2(o.x, o.z)

## Whether a ship of his is so close that a swimmer keeps to her.
static func by(x: float, z: float) -> bool:
	for c in all: if Vector2(c.x - x, c.z - z).length() < c.M.L * 0.5 + 12.0: return true
	return false

static func on_deck() -> bool: return deck_of != null

## Whether he is on one of the decks now, and he goes with her as she moves.
func _decks(was: Dictionary) -> void:
	var h = Main.it.hero
	var now: Craft = null
	if not Play.S.aboard and h.fixed == null and not Hull.leaping() and not h.swim:
		for c in all:
			if absf(c.x - h.p.x) > c.M.L * 0.5 or absf(c.z - h.p.z) > c.M.L * 0.5: continue
			var before: Transform3D = was[c]
			var q: Vector3 = before.affine_inverse() * (h.p as Vector3)
			if absf(q.z) < c.M.L * 0.46 and absf(q.x) < Keels.side(c.M, q.z)[1] and q.y > boards(c, q.x, q.z) - (1.3 if deck_of == c else 0.45) and q.y < 6.0:
				now = c
				var to := c.at() * q
				h.p.x = to.x
				h.p.z = to.z
				if h.ground:
					h.p.y = to.y
					h.drawn += to.y - (before * q).y
				break
	if now == deck_of: return
	if deck_of: deck_of.lie(true)
	if now:
		now.lie(false)
		Snd.say("land", 0.35, 0.8)
	deck_of = now

# ---------------------------------------------------------------- aboard and ashore

## What he can do beside her and on her deck.
static func what(add: Callable, p: Vector3) -> void:
	Shipyard.what(add, p)
	if deck_of and not Hull.leaping():
		var c: Craft = deck_of
		if Frost.holds(c.x, c.z): return
		var q := c.at() * Keels.v(c.M.helm)
		var d := Vector2(p.x - q.x, p.z - q.z).length()
		if d < 1.9: add.call("Take the helm", q.x, q.y + 1.2, q.z, d - 0.4, take_helm.bind(c))
		return
	var o = near(p)
	if o: add.call(o.label, o.x, o.y, o.z, o.d, o.go)

static func near(p: Vector3) -> Variant:
	if Play.S.aboard or Hull.leaping() or deck_of: return null
	var best = null
	for c in all:
		var L: float = c.M.L
		if absf(c.x - p.x) > L or absf(c.z - p.z) > L or Frost.holds(c.x, c.z): continue
		var q := c.inv() * p
		var along := clampf(q.z, -L * 0.40, L * 0.40)
		var d := maxf(0.0, Vector2(maxf(0.0, absf(q.x) - Keels.side(c.M, along)[1]), q.z - along).length())
		if d > 2.9 or absf(q.y) > 3.0 or best and best.d <= d - 2.0: continue
		var a := c.beside(0.0, along * 0.9)
		var n: String = c.rec.name
		best = {"label": "Go aboard %s" % (n if all.size() > 1 else "") if all.size() > 1 else "Go aboard", "x": a.x, "y": c.y + 1.1 + Keels.side(c.M, along)[2] * 0.5, "z": a.y, "d": d - 2.0, "go": board.bind(c), "who": c}
	return best

static func board(c: Craft = null) -> void:
	if c == null:
		var o = near(Main.it.hero.p)
		c = o.who if o else b
	if c == null: return
	hand(c)
	Crossing.sets_out(c.x, c.z)
	var h = Main.it.hero
	Play.hush()
	h.shove = null
	c.lie(false)
	Play.S.aboard = 3
	Play.S.away = true
	Play.wear()
	# over her side where he stands, and aft to the helm
	var q: Vector3 = c.inv() * (h.p as Vector3)
	var side := _side(c, q)
	var way := Way.new(c, side, Keels.v(c.M.helm))
	Hull.over(func(): return c.at() * side, atan2(way.first().x, way.first().y) + c.yaw, func():
		Snd.say("land", 0.7, 0.9)
		c.vr += 0.12 * signf(q.x) * 1.4 / Keels.side(c.M, 0.0)[1]
		Hull.walk(func(k: float): return c.at() * way.at(k), way.far, it._at_helm, way.pace()), 0.55 + maxf(0.0, (c.at() * side).y - h.p.y) * 0.35)

## From her deck he takes the helm again.
static func take_helm(c: Craft) -> void:
	hand(c)
	Crossing.sets_out(c.x, c.z)
	var h = Main.it.hero
	Play.hush()
	var q: Vector3 = c.inv() * (h.p as Vector3)
	var way := Way.new(c, q, Keels.v(c.M.helm))
	deck_of = null
	Play.S.aboard = 3
	Play.S.away = true
	Play.wear()
	Hull.walk(func(k: float): return c.at() * way.at(k), way.far, it._at_helm, way.pace())

## He lets the helm go and walks about in her; she lies still meanwhile.
static func let_go() -> void:
	if b == null or Hull.leaping(): return
	if absf(b.v) > 0.9 or b.sail or b.rows:
		UI.note("Not while she runs")
		return
	var h = Main.it.hero
	var q := b.at() * Keels.v(b.M.helm)
	b.v = 0.0
	UI.keys(null)
	Hull.up = false
	Hull.grasp(false)
	b.rec.merge({"x": b.x, "z": b.z, "yaw": b.yaw, "water": Fleet.water()}, true)
	Play.S.aboard = 0
	Play.S.away = false
	h.fixed = null
	h.p = q
	h.drawn = q.y
	h.v = Vector3.ZERO
	h.ground = true
	deck_of = b
	if it._wants: Main.it.view.want = it._wants
	Play.wear()

## Where he comes over her side, or goes over it, nearest to a place.
static func _side(c: Craft, q: Vector3) -> Vector3:
	var z := clampf(q.z, -c.M.L * 0.36, c.M.L * 0.40)
	var half: float = maxf(0.0, Keels.side(c.M, z)[1] - 0.42)
	var x := clampf(q.x, -half, half)
	return Vector3(x, boards(c, x, z, true), z)

## A way along her boards from one place to another: to the middle, past the mast, along, and to where he goes.
class Way:
	var c: Craft
	var pts: Array[Vector2] = []
	var far := 0.0
	func _init(c_: Craft, a: Vector3, to: Vector3) -> void:
		c = c_
		pts = [Vector2(a.x, a.z)]
		var s := signf(to.z - a.z) if to.z != a.z else 1.0
		if absf(to.z - a.z) > 1.6: pts.append(Vector2(a.x * 0.35, a.z + 0.5 * s))
		var m := Vector2(c.M.mast[0], c.M.mast[1])
		if (a.z - m.y) * (to.z - m.y) < 0.0:
			var side := (1.0 if a.x >= 0.0 else -1.0) * (0.42 if c.M.L > 8.0 else 0.30)
			pts.append(Vector2(side, m.y - 0.5 * s))
			pts.append(Vector2(side, m.y + 0.5 * s))
		if absf(to.z - a.z) > 2.6: pts.append(Vector2(to.x * 0.4, to.z - 1.1 * s))
		pts.append(Vector2(to.x, to.z))
		for i in pts.size() - 1: far += pts[i].distance_to(pts[i + 1])
	func at(k: float) -> Vector3:
		var left := clampf(k, 0.0, 1.0) * far
		for i in pts.size() - 1:
			var l := pts[i].distance_to(pts[i + 1])
			if left <= l or i == pts.size() - 2:
				var q := pts[i].lerp(pts[i + 1], clampf(left / maxf(0.01, l), 0.0, 1.0))
				return Vector3(q.x, high(q), q.y)
			left -= l
		return Vector3.ZERO
	## Up and down in steps, not at a stroke.
	func high(q: Vector2) -> float:
		var s := 0.0
		for d: float in [-0.16, 0.0, 0.16]: s += Ship.boards(c, q.x, q.y + d, true)
		return s / 3.0
	func first() -> Vector2: return Vector2(pts[1].x - pts[0].x, pts[1].y - pts[0].y)
	func pace() -> float: return clampf(far / 2.2, 3.4, 6.4)
	func back() -> Way:
		var o := Way.new(c, Vector3.ZERO, Vector3.ZERO)
		o.pts = pts.duplicate()
		o.pts.reverse()
		o.far = far
		return o

func _at_helm() -> void:
	var V = Main.it.view
	Vessel.say("ship.shove", 1.0)
	V.yaw = b.yaw
	V.pitch = 0.20
	if Play.S.aboard == 3 and _wants < 0.1 or V.want < 10.5: _wants = V.want
	V.want = maxf(V.want, 11.0 + (float(b.M.L) - 10.8) * 0.62)
	var keys := [["W", "oars, then sail" if b.men() else "more sail"], ["S", "pole her off" if b.on > 0.004 else "less"], ["A D", "steer"], ["Space", "let go the helm"], ["E", "ashore"]]
	UI.keys(keys, 12.0)
	_stand()

## He stands at her helm at once, her sail so high and drawing.
static func helm(sail := 0) -> void:
	if b == null: return
	b.lie(false)
	deck_of = null
	Play.S.aboard = 3
	Play.S.away = true
	b.sail = sail
	b.hung = LET[sail]
	b.v = most(b, sail) * 0.8
	var h = Main.it.hero
	h.p = b.at() * Keels.v(b.M.helm)
	h.drawn = h.p.y
	h.v = Vector3.ZERO
	h.yaw = b.yaw
	it._at_helm()
	Play.wear()

## He stands at the helm and looks where she goes; in the faering he sits on her after thwart.
func _stand() -> void:
	var at_ := Keels.v(b.M.helm)
	var q := b.at() * at_
	if b.rec.kind == "faering":
		q = b.at() * Vector3(0.14, 0.185 - 0.415, -1.93)
		Main.it.hero.fixed = {"x": q.x, "y": q.y, "z": q.z, "yaw": b.yaw - 0.15, "tilt": -b.p, "roll": b.r, "clip": "sit", "rate": 0.5, "k": 9.0, "feet": Vector3(0, 0.12, 0.12), "look": b.at() * Vector3(0, 1.2, 30.0)}
		return
	Main.it.hero.fixed = {"x": q.x, "y": q.y, "z": q.z, "yaw": b.yaw - 0.12, "tilt": -0.6 * b.p, "roll": 0.6 * b.r,
		"clip": "idle", "rate": 0.7, "k": 9.0, "look": b.at() * Vector3(0, 1.6, 30.0)}

static func ashore() -> Variant:
	if b == null or absf(b.v) > 2.6 or Hull.leaping(): return null
	return b.shore(b.K.half.x + 4.0, -1.0, 45.0 if b.on > 0.004 else 7.0)      # on a wide flat he wades the rest

static func leave() -> void:
	var to = ashore()
	if to == null: return
	var c: Craft = b
	c.v = 0.0
	c.u = 0.0
	c.w = 0.0
	c.sail = 0
	c.rows = false
	Hull.up = false
	UI.keys(null)
	c.rec.merge({"x": c.x, "z": c.z, "yaw": c.yaw, "water": Fleet.water()}, true)
	Play.S.p = [to[0], Hull.ground(to), to[1], atan2(to[0] - c.x, to[1] - c.z)]      # saved on his way over the side, he is on the same shore as she
	if it._wants: Main.it.view.want = it._wants
	it._wants = 0.0
	var land := func() -> Vector3: return Vector3(to[0], Hull.ground(to), to[1])
	var q: Vector3 = c.inv() * land.call()
	var side := _side(c, q)
	var way := Way.new(c, side, Keels.v(c.M.helm)).back()
	Hull.grasp(false)
	Hull.walk(func(k: float): return c.at() * way.at(k), way.far, func():
		Hull.over(land, atan2(to[0] - c.x, to[1] - c.z), _landed, 0.7), way.pace())

static func _landed() -> void:
	b.lie(true)
	Hull.set_down()

# ---------------------------------------------------------------- sailing

## W a step more, S a step less: with a crew the oars first, then half the sail, then all of it; alone it is the sail at once.
static func trim(d: int) -> void:
	if b == null or Hull.leaping(): return
	for i in absi(d):
		var was := [b.sail, b.rows]
		if d > 0:
			if b.sail == 0 and not b.rows and b.men() > 0: b.rows = true
			else:
				b.rows = false
				b.sail = mini(2, b.sail + 1)
		else:
			if b.sail == 1 and b.men() > 0:
				b.sail = 0
				b.rows = true
			elif b.sail: b.sail -= 1
			else: b.rows = false
		if was == [b.sail, b.rows]: return
		var low: float = clampf(1.25 - float(b.M.L) * 0.018, 0.72, 1.2)
		if was[1] != b.rows: Vessel.say("ship.shipoars", 0.5 + 0.05 * b.men(), low)
		if b.sail > was[0]: Vessel.say("ship.sail", 1.6, low)
		elif b.sail < was[0]: Vessel.say("ship.furl", 1.6, low * 0.9)
		if was[0] != b.sail: Snd.say("creak", 0.7, 0.8 * low)

## What she makes at most: under half or all of her sail with a fair wind, or at her oars. More hands, more speed; a fifth more with a full crew under sail.
static func most(c: Craft, sail: int, rows := false) -> float:
	var n: float = minf(1.0, float(c.men()) / c.oars())
	if rows: return float(c.of.oars) * sqrt(n) * (1.15 if c.fit() == "raider" else 1.0)
	return 0.0 if sail == 0 else float(c.of.sail[sail - 1]) * (1.0 + 0.20 * sqrt(n)) * (0.97 if c.fit() == "cargo" else 1.0)

func _sail(dt: float) -> void:
	var c: Craft = b
	var I: Hands = Main.it.hands
	var side := (1.0 if I.k.a else 0.0) - (1.0 if I.k.d else 0.0)
	var big: float = c.M.L / 10.8
	if c.iced() and (c.sail or c.rows):        # no wind moves her out of the ice
		c.sail = 0
		c.rows = false
		Vessel.say("ship.furl", 1.5)
	c.hung = lerpf(LET[c.sail], c.hung, exp(-1.7 / sqrt(big) * dt))

	# the wind: the yard is braced round to it. Best a little aft of abeam, least into its eye, where she still makes half her way
	var wind: Vector2 = Sky3.now.get("blow", Vector2(0.80, 0.35))
	var from := wrapf(atan2(wind.x, wind.y) - c.yaw, -PI, PI)
	var cs := cos(from)
	var pull := 0.86 + 0.14 * sin(absf(from) * 1.4) if cs > -0.2 else 0.86 + (cs + 0.2) * 0.45
	pull *= clampf(0.88 + 0.14 * wind.length(), 0.9, 1.15)
	if c.fit() == "voyager": pull = maxf(pull, 0.86)
	c.boom = lerpf(clampf(from * 0.55, -0.85, 0.85), c.boom, exp(-1.6 * dt))
	c.full = lerpf(minf(1.0, pull * 1.1), c.full, exp(-2.0 * dt))
	c.shiver = lerpf(smoothstep(0.80, 0.60, pull), c.shiver, exp(-1.5 * dt))
	var top := most(c, c.sail, c.rows) * (1.0 if c.rows else pull)
	var on: float = c.of.way
	if c.rows:      # each stroke is felt
		c.pull = move_toward(c.pull, 1.0, dt / 2.5)
		top *= c.pull
		on = 0.5 * (0.35 + 1.5 * _bite(c.ph))
	else: c.pull = 0.0
	c.v += (top - c.v) * (on if top > c.v else float(c.of.way) * 0.73) * dt
	if c.sail == 0 and not c.rows and I.k.s: c.v = lerpf(-1.1, c.v, exp(-0.9 * dt))
	c.heel = c.hung * pull * sin(from) * -float(c.of.heel) * clampf(wind.length(), 0.6, 1.5) - c.w * c.v * 0.010

	c.steer = lerpf(-side * 0.30, c.steer, exp(-5.0 * dt))
	var turn_: float = c.of.turn
	c.w += side * (0.16 + 0.055 * minf(8.0, absf(c.v)) + (0.12 * c.pull if c.rows else 0.0)) * 1.5 * turn_ * (-1.0 if c.v < -0.2 else 1.0) * dt
	c.w *= exp(-1.5 * dt)
	var turn := c.swing(c.w * dt)
	Main.it.view.yaw += turn * 0.9
	c.u += -c.w * c.v * 0.35 * dt
	c.u *= exp(-1.2 * dt)
	_ground(c, dt, I)
	var was := Vector2(c.x, c.z)
	var struck := c.go(dt)
	if struck > 1.0: Vessel.say("ship.knock", clampf(struck * 0.35, 0.4, 1.4), 1.0 / sqrt(big))
	var end := c.K.half.x * 0.9
	var fore := c.beside(0.0, end)
	var aft := c.beside(0.0, -end)
	if Land.coast(fore.x, fore.y) > 1.4 and c.v > 0.0 or Land.coast(aft.x, aft.y) > 1.4 and c.v < 0.0:
		c.x = was.x
		c.z = was.y
		c.v *= -0.15
		c.u = 0.0
	_spray(dt)
	_sounds(c, dt, wind, pull)
	_far(dt)

static func _bite(ph: float) -> float:
	var u := (ph - Vessel.PULL[0]) / (Vessel.PULL[1] - Vessel.PULL[0])
	return sin(PI * u) if u > 0.0 and u < 1.0 else 0.0

## Her keel is on the sand: she stops and the sail comes down. Poled astern, or under way towards the deep, she always comes off again.
func _ground(c: Craft, dt: float, I: Hands) -> void:
	if c.on <= 0.004:
		c.ran = false
		return
	var end := c.K.half.x * 0.9
	var way := signf(c.v) if absf(c.v) > 0.05 else 1.0 if c.sail or c.rows else -1.0 if I.k.s else 0.0
	var on_to := c.beside(0.0, end * way)
	var from := c.beside(0.0, -end * way)
	var off := way != 0.0 and Land.height(on_to.x, on_to.y) < Land.height(from.x, from.y) - 0.05
	var f := (0.35 if off else minf(6.0, 3.0 + 40.0 * c.on)) * dt      # out towards the deep she comes off again, poled astern or under sail
	c.v = 0.0 if absf(c.v) < f else c.v - signf(c.v) * f
	if not off and (c.sail or c.rows):
		if not c.ran: Vessel.say("ship.beach", 1.1, 0.95 - 0.012 * float(c.M.L))
		c.sail = 0
		c.rows = false
	c.ran = true
	_pole = minf(4.0, _pole + dt) if I.k.s else 0.0
	if off or I.k.s:      # and the sea and his pole help her out by the shortest way, whichever way she lies: slowly at first, then she slides
		_seek -= dt
		if _seek < 0.0:
			_seek = 0.8
			_out_to = _deep(c)
		var go := _out_to * (1.0 + 0.45 * _pole) * (1.6 if c.fit() == "raider" else 0.9) * dt
		c.x += go.x
		c.z += go.y

var _pole := 0.0                                ## seconds he has poled
var _seek := 0.0
var _out_to := Vector2.ZERO
## The way to the closest water that carries her as she lies.
static func _deep(c: Craft) -> Vector2:
	var o := c.bow()
	for r in range(2, 72, 3):
		for i in 16:
			var d := Vector2(sin(i * PI / 8.0), cos(i * PI / 8.0))
			var q := Vector2(c.x, c.z) + d * r
			if Shipyard.bears(q, Vector2(o.x, o.z), c.M, 0.12) and not _under(q, Vector2(o.x, o.z), c.M.L, c.M.B * 0.5): return d
	return -Frost.landward(c.x, c.z)

## White water thrown from her bow, and over it when she meets a sea in a hard wind.
func _spray(dt: float) -> void:
	if b.v < 2.0: return
	var at_: float = b.K.half.x * 0.93
	var big: float = b.M.L / 10.8
	var across := Vector3(cos(b.yaw), 0, -sin(b.yaw))
	if b.vp < -0.10 / sqrt(big) and b.v > 4.5 and _foam < 1.4 and float(Sky3.now.get("sea", 1.0)) > 1.12:      # her stem goes down into it
		_foam = 5.0
		for s in [1.0, -1.0]:
			var q := b.beside(0.3 * s, at_)
			Bits.burst("drop", Vector3(q.x, Waves.level(q.x, q.y) + 0.25, q.y), int(14 * sqrt(big)), 0.4, 0.95, across * s * 2.2 + b.bow() * b.v * 0.25 + Vector3(0, 1.6, 0))
		Vessel.say("ship.spray", clampf(0.35 + b.v * 0.05, 0.3, 1.0), 1.1)
	_foam -= dt * b.v
	if _foam > 0.0: return
	_foam = 2.2
	for s in [1.0, -1.0]:
		var q := b.beside(0.4 * s, at_)
		Bits.burst("drop", Vector3(q.x, Waves.level(q.x, q.y) + 0.1, q.y), mini(10, int(b.v * sqrt(big))), 0.0, 0.6, across * s * 1.4 + b.bow() * b.v * 0.4)

## She works in the swell, her sail cracks as a gust fills it, and shivers when the wind is not in it.
func _sounds(c: Craft, dt: float, wind: Vector2, pull: float) -> void:
	var low: float = clampf(1.2 - float(c.M.L) * 0.018, 0.7, 1.15)
	c._creak -= dt * (0.6 + absf(c.vr) * 4.0 + absf(c.v) * 0.05)
	if c._creak < 0.0:
		c._creak = randf_range(4.0, 11.0)
		Vessel.say("ship.creak", randf_range(0.3, 0.7), low * randf_range(0.9, 1.1))
	var g := wind.length()
	if c.hung > 0.5 and g > 1.35 and g > c.gust + 0.10 and randf() < dt * 1.5:
		Vessel.say("ship.crack", clampf(g * 0.5, 0.5, 1.2), low * randf_range(0.95, 1.1))
		c.vr += 0.05 * signf(c.heel)
		c.gust = g
	c.gust = lerpf(g, c.gust, exp(-0.4 * dt))
	if c.hung > 0.4 and pull < 0.72 and randf() < dt * 0.5: Vessel.say("ship.luff", 0.6, low * randf_range(0.9, 1.1))

## Past the last island is deeper water, where the chapter ends; to the south and the north another water lies beyond it (crossing.gd). Elsewhere, further out, the wind brings her round.
func _far(dt: float) -> void:
	_told -= dt
	var c := Land.coast(b.x, b.z)
	var on := Crossing.next(b.x, b.z, b.yaw)
	Crossing.close(dt, -c, on)
	if not Ch1.c().get("sailed") and c < -OUT:
		Ch1.c().sailed = 1
		b.sail = 1       # in the save she lies where he went aboard, and so does he: nobody can come to her out here
		Play.did("sailed")
		Play.save()
		UI.ending()
		_ended = true
		return
	if on and c < -OUT - Crossing.OVER and not _ended: Crossing.go(on)
	if c > -BACK or on: return
	const E := 8.0
	var to := atan2(Land.coast(b.x + E, b.z) - Land.coast(b.x - E, b.z), Land.coast(b.x, b.z + E) - Land.coast(b.x, b.z - E))
	b.w += clampf(angle_difference(b.yaw, to), -1.0, 1.0) * minf(1.0, (-c - BACK) / 30.0) * 1.2 * dt
	if _told < 0.0:
		_told = 60.0
		UI.note("The wind backs and brings her round")

# ---------------------------------------------------------------- each frame

static func tick(dt: float) -> void:
	if it: it._tick(dt)

func _tick(dt: float) -> void:
	Shipyard.tick(dt)
	if all.is_empty(): return
	if _ended and UI.is_open() != "end":
		_ended = false
		if onward: Crossing.go(Crossing.next(b.x, b.z, b.yaw))
		else: home()
		onward = false
	var h = Main.it.hero
	var mine: bool = Play.S.aboard == 3
	if mine and not Hull.leaping() and Main.it.hands.jump: let_go()
	if mine: Main.it.hands.jump = false
	mine = Play.S.aboard == 3
	var was := {}
	for c in all:
		was[c] = c.at()
		_one(c, dt, mine and c == b, Vector2(h.p.x - c.x, h.p.z - c.z).length())
	_decks(was)
	if not mine or Hull.leaping(): return
	var shoots := b.standing(b.sail > 0 or b.rows or Main.it.hands.k.s)
	Hull.grasp(not shoots)
	if shoots:
		b.stand_at(Keels.v(b.M.helm) + Vector3(0, 0, 0.35 if b.M.step.size() else 1.0))
		return
	_stand()
	var tiller: Transform3D = b.body.transform * b.body.parts.steer.transform
	h.reach.R = {"w": true, "p": tiller * TILLER, "y": (tiller.basis * Vector3(1, 0, 0)).normalized(), "k": 40.0}

func _one(c: Craft, dt: float, mine: bool, far: float) -> void:
	if not mine and not deck_of == c and c.adrift(dt): c.rec.merge({"x": c.x, "z": c.z, "yaw": c.yaw}, true)
	c.body.visible = mine or far < SEEN
	var eye := 0.0 if mine else Main.it.cam.global_position.distance_to(c.body.position)
	if not mine and far > 200.0:
		if c.body.visible: c.body.tick(dt, eye, Sky3.now.get("blow", Vector2.ZERO))
		return
	if mine and not Hull.leaping() and dt > 0.0: _sail(dt)
	else:
		c.sail = 0
		c.rows = false
		c.hung = lerpf(0.0, c.hung, exp(-2.0 * dt))
		c.v = lerpf(0.0, c.v, exp(-dt * (4.0 if deck_of == c else 1.0)))
		c.heel = 0.0
	c.float_(dt)
	c.body.transform = c.at()
	_strokes(c, dt)
	c.body.rig(c.hung, c.full, c.boom, c.steer, c.shiver)
	c.body.tick(dt, eye, Sky3.now.get("blow", Vector2.ZERO))
	c.hands.tick(dt, eye)
	_lantern(c, mine or deck_of == c or c.men() > 0)
	c.shown(0.0 if mine else far)

## The horn of the lantern with a light behind it.
static func _horn() -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var y := CylinderMesh.new()
	y.top_radius = 0.054
	y.bottom_radius = 0.054
	y.height = 0.165
	y.radial_segments = 10
	y.rings = 1
	var t := StandardMaterial3D.new()
	t.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	t.albedo_color = Color("ffcf7d")
	y.material = t
	m.mesh = y
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m

func _lantern(c: Craft, aboard: bool) -> void:
	var lit: bool = aboard and Sky3.now.get("night", 0.0) > 0.2 and c.body.laid >= Keels.DONE
	if c.lamp == null:
		if not lit: return
		c.lamp = Lights.source(Vector3.ZERO, 1.5, 12.0, Lights.OIL, 0.0)
		c.lamp.under = false
		c.flame = _horn()
		c.body.add_child(c.flame)
		c.flame.position = Keels.v(c.M.lantern) + LAMP
	c.lamp.on = lit
	c.flame.visible = lit
	c.lamp.at = c.at() * (Keels.v(c.M.lantern) + LAMP)

## The oars go in together.
func _strokes(c: Craft, dt: float) -> void:
	var n := c.men()
	if n == 0 and c.pull == 0.0 and not c.body.busy: return
	var had := c.ph
	if c.rows: c.ph = fposmod(c.ph + dt / STROKE, 1.0)
	else: c.ph = lerpf(c.ph, 0.0, 1.0 - exp(-3.0 * dt))
	c.body.oars_at(c.ph if c.rows else -1.0, dt, c.hands.pulled(), c.pull)
	if not c.rows: return
	if had < Vessel.PULL[0] and c.ph >= Vessel.PULL[0]:
		Vessel.say("ship.stroke", 0.35 + 0.08 * n, 1.0)
		for i: int in c.hands.pulled():
			if i % 3 and n > 8: continue
			var q: Vector3 = c.body.transform * (c.body.oars[i].transform * Vector3(0, 0, Vessel.OAR * 0.95))
			Bits.burst("drop", Vector3(q.x, Waves.level(q.x, q.z) + 0.05, q.z), 3, 0.0, 0.6)
			Main.it.bits.ring(q.x, q.z, 0.7, 0.6, 1.3)

# ---------------------------------------------------------------- for those who fill her (the fellows, the raids)

## The places in the ship at hand: {at: "oar" | "bow" | "deck", i: which oar, p: in her own measure, yaw: which way he faces there}. The helm is the hero's.
static func seats() -> Array: return Crew.places(b) if b else []

## Who is aboard from now on: figures (Fig), each at a place, the oars first and from midships out. They sit, row and look about by themselves till they are called ashore; crew([]) empties her.
static func crew(list: Array) -> void: if b: b.hands.man(list)

## What lies in her, seen by all: a list of shapes ("barrel", "sack", "crate" ...). It is saved with her. Gives back how many she had no room for.
static func hold(list: Array) -> int:
	if b == null: return list.size()
	var room := hold_room(b)
	b.rec.hold = list.slice(0, room)
	stowed(b)
	return maxi(0, list.size() - room)

static func hold_room(c: Craft) -> int: return int(c.of.hold * (1.5 if c.fit() == "cargo" else 1.0))

## The heap in her, piece by piece on the free deck along her middle; a second layer when it is full.
static func stowed(c: Craft) -> void:
	if c.goods: c.goods.queue_free()
	c.goods = null
	var list: Array = c.rec.get("hold", [])
	if list.is_empty(): return
	c.goods = Node3D.new()
	c.body.add_child(c.goods)
	var P: Array = c.M.hold
	var rnd := RandomNumberGenerator.new()
	for i in list.size():
		rnd.seed = int(c.rec.id) * 97 + i
		var m: MeshInstance3D = Main.it.things.one(str(list[i]))
		if m.mesh == null: continue
		var box := m.mesh.get_aabb()
		var k := minf(1.0, 0.86 / maxf(box.size.x, box.size.z))
		var q := Keels.v(P[i % P.size()])
		m.scale = Vector3.ONE * k
		m.rotation.y = rnd.randf_range(-0.5, 0.5)
		m.position = q + Vector3(rnd.randf_range(-0.06, 0.06), -box.position.y * k + 0.42 * (i / P.size()), rnd.randf_range(-0.08, 0.08))
		c.goods.add_child(m)
