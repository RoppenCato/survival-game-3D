class_name Shipyard
extends Node3D
## The yard: a slip on his own shore, or the head of a pier (Robin, 2026-10-30: "the yard is a small head at a pier's end ... the boat being built lies side on in the closest free water").
## He chooses a ship at its board (src/ui/ship.gd), and then she grows under his hands in seven steps (Keels.STEPS): keel and stems, the lower strakes, the ribs, her sides, the deck, mast and rig, tar
## and paint. Each is one E and a few strokes; what it takes comes from the bag or a chest close by, and is paid when the step stands. On the slip she runs down over the rollers into the sea,
## by the pier the wedges are knocked away and she drops into it. Any of his ships comes when she is called to a yard, and none is ever lost.
##
## Everything is free on a building ground (Grounds.gratis()).

const YARDS := ["slip", "yardP"]
const NEAR_CHEST := 14.0                        ## so near a chest's goods are as good as in his bag
const BEAT := 0.44                              ## seconds from stroke to stroke
## Each step's strokes: how many, what they sound like, what flies off, how he swings.
const WORK := [[6, "ship.adze", "chip"], [6, "ship.rivet", "chip"], [5, "ship.adze", "chip"], [6, "ship.rivet", "chip"], [5, "ship.plank", "dust"], [4, "ship.mast", "dust"], [6, "ship.brush", ""]]
const SLIDE := 3.6                              ## seconds down the rollers
const DROP := 1.5

static var it: Shipyard

## A ship that stands at a yard while she is built.
class Stand:
	var r: Dictionary
	var y: Build.Piece
	var body: Vessel
	var under: Node3D                           ## the blocks, shores, rollers or piles
	var T: Transform3D
	var solid: Array = []
	var blocks: Array = []                      ## [the block, where it stands]
	var shores: Array = []                      ## the timbers leaning against her: [the timber, its foot, its head, how thick]
	var laid := 0

var stands: Array[Stand] = []
var _job := {}                                  ## he works on her: {s, n, t, side}
var _going := {}                                ## she is on her way into the water: {body, from, to, t, r, wet}
var _seek := 0.0

static func start() -> void:
	it = Shipyard.new()
	Main.it.add_child(it)

# ---------------------------------------------------------------- the yards and their places

static func yards() -> Array: return Build.parts.filter(func(p: Build.Piece) -> bool: return p.k in YARDS)
static func first() -> Variant:
	var all := yards()
	return all[0] if all.size() else null

static func by_pier(y: Variant) -> bool: return y != null and y.k == "yardP"

## The way down to the sea from a place on a beach.
static func down(x: float, z: float) -> Vector2:
	const E := 3.0
	return -Vector2(Land.coast(x + E, z) - Land.coast(x - E, z), Land.coast(x, z + E) - Land.coast(x, z - E)).normalized()

## The way her bow will point as she goes in: the slip's foot, the pier's end.
static func out(y: Variant) -> Vector2: return Vector2(sin(y.a), cos(y.a))

## A slip in his hand turns its foot to the sea by itself and lies on the slope there. g: anything with x, y, z, a.
static func settle(g: Variant) -> void:
	var o := down(g.x, g.z)
	g.a = atan2(o.x, o.y)
	lie(g)

## So high that it lies on the ground as it is turned.
static func lie(g: Variant) -> void:
	var o := out(g)
	const E := 4.0
	g.y = maxf(Land.height(g.x, g.z), (Land.height(g.x + o.x * E, g.z + o.y * E) + Land.height(g.x - o.x * E, g.z - o.y * E)) / 2.0) + 0.02

const WAYS := 4.75              ## half the length of the slipway,
const TOP := 0.455              ## and how high its rollers are over the ground it lies on

## The slipway as it lies: it follows the slope of the shore, while the lean-to beside it stands upright (Build draws them so).
static func ways(y: Variant) -> Transform3D:
	var o := out(y)
	var a := Land.height(y.x - o.x * 4.5, y.z - o.y * 4.5)
	var b := maxf(Land.height(y.x + o.x * 4.5, y.z + o.y * 4.5), -0.45)
	return Transform3D(Basis.from_euler(Vector3(clampf(atan2(a - b, 9.0), 0.0, 0.16), y.a, 0.0)), Vector3(y.x, y.y, y.z))

## What her keel goes clear of at a place: the rollers of the slipway W, and the ground with so much over it.
static func _bed(W: Transform3D, x: float, z: float, over: float, low := -99.0) -> float:
	var g := maxf(Land.height(x, z), low) + over
	var f := Vector2(W.basis.z.x, W.basis.z.z)
	var d := Vector2(x - W.origin.x, z - W.origin.z)
	var along := d.dot(f) / f.length_squared()
	if absf(along * W.basis.z.length()) > WAYS + 0.05 or absf(d.dot(f.orthogonal())) > 1.6: return g
	return maxf(g, W.origin.y + TOP + 0.02 + along * W.basis.z.y)

## The closest water out from there with her bow that way, where no part of her keel is on the ground, or null.
static func water(x: float, z: float, o: Vector2, kind := "karve") -> Variant:
	var M := Keels.marks(kind)
	for r in range(ceili(WAYS + 0.6 + M.L * 0.48), 78):      # and clear of the slipway's end
		var q := Vector2(x, z) + o * r
		if bears(q, o, M): return q
	return null

## Whether she floats there with her bow that way, and so much water to spare under her keel.
static func bears(q: Vector2, o: Vector2, M: Dictionary, spare := 0.22) -> bool:
	var n := ceili(M.L * 0.48 / 1.3)
	for i in n + 1:
		for s in [1, -1] if i < n else [1]:      # from her ends inwards: they touch first
			var z: float = M.L * 0.48 * (n - i) / n * s
			var k: float = Keels.side(M, z)[4] - spare
			if Land.height(q.x + o.x * z, q.y + o.y * z) > k: return false
			var x: float = Keels.side(M, z)[1] * 0.6
			if Land.height(q.x + o.x * z + o.y * x, q.y + o.y * z - o.x * x) > k + 0.12 or Land.height(q.x + o.x * z - o.y * x, q.y + o.y * z + o.x * x) > k + 0.12: return false
	return true

## Why no yard may stand there, or "".
static func refuse(g: Variant) -> String:
	var g_k: Variant = g.k if g is Object else g.get("k", "slip")
	if g_k == "yardP": return _refuse_pier(g)
	var c := Land.coast(g.x, g.z)
	if c < 3.6 or c > 13.0: return "She must lie on a beach"
	var o := down(g.x, g.z)
	if absf(Land.height(g.x + o.x * 4.0, g.z + o.y * 4.0) - Land.height(g.x - o.x * 4.0, g.z - o.y * 4.0)) > 2.4: return "Too steep"
	if Village.place_at(g.x, g.z, 60): return "That is their beach"
	var w: Variant = water(g.x, g.z, o)
	if w == null or Vector2(w.x - g.x, w.y - g.z).length() > 33.0: return "No depth of water out there"
	for r in range(-6, 20, 2):
		var q := Vector2(g.x, g.z) + o * r
		for t: Array in Things.near(q.x, q.y):
			if Vector2(t[0], t[1]).distance_to(q) < t[2] + 1.3: return "Something is in the way"
	return ""

static func _refuse_pier(g: Variant) -> String:
	if Village.place_at(g.x, g.z, 60): return "That is their pier"
	if Land.height(g.x, g.z) > -0.45: return "At a pier's end, over the water"
	var o := Vector2(sin(g.a), cos(g.a))
	var q := Vector2(g.x, g.z) + o * 3.2
	if Land.height(q.x, q.y) > -0.75: return "Turn it out towards the deep"
	return ""

## Why this ship cannot be built at that yard, or "": a long one wants room on the shore, a deep one water.
static func no_room(y: Variant, kind: String) -> String:
	if y == null: return "No yard"
	var M := Keels.marks(kind)
	if by_pier(y):
		var T := pose(y, kind)
		if not bears(Vector2(T.origin.x, T.origin.z), Vector2(T.basis.z.x, T.basis.z.z), M, 0.18): return "Too shallow for her here"
		for u: float in [-0.42, -0.2, 0.0, 0.2, 0.42]:
			var q := T * Vector3(0, 0, M.L * u)
			for t: Array in Things.near(q.x, q.z):
				if t[3] > 0.0 and not (t.size() > 5 and t[5] is String and t[5] in ["boat", "ship"]) and Vector2(t[0], t[1]).distance_to(Vector2(q.x, q.z)) < t[2] + M.B * 0.45: return "Something is in the way"
		return ""
	var o := out(y)
	var w: Variant = water(y.x, y.z, o, kind)
	if w == null or Vector2(w.x - y.x, w.y - y.z).length() > 28.0 + M.L * 0.5: return "Not deep enough for her out there"
	var T := pose(y, kind)
	for u: float in [-0.45, -0.3, 0.3]:
		var q := T * Vector3(0, 0, M.L * u)
		for t: Array in Things.near(q.x, q.z):
			if t.size() > 5 and t[5] is String and t[5] in ["boat", "ship"]: continue
			if Vector2(t[0], t[1]).distance_to(Vector2(q.x, q.z)) < t[2] + M.B * 0.4: return "She is too long for this shore" if M.L > 11.0 else "Something is in the way"
	return ""

## Where she stands while she is built: on the rollers of the slipway, bow to the sea, on blocks where she is longer than it; by a pier side on, over the water on piles.
static func pose(y: Variant, kind: String) -> Transform3D:
	var M := Keels.marks(kind)
	var o := out(y)
	if by_pier(y):
		var c: Vector2 = Vector2(y.x, y.z) + o * (1.25 + M.B * 0.5 + 0.35)
		return Transform3D(Basis(Vector3.UP, atan2(o.x, o.y) + PI / 2.0), Vector3(c.x, float(M.draft) + 0.32, c.y))
	var mid := Vector2(y.x, y.z) + o * maxf(0.0, (M.L - 10.8) * 0.22)
	var W := ways(y)
	var B := W.basis
	var up := -1e9
	for q: Array in M.side:
		if absf(q[0]) > M.L * 0.42: continue
		var k := B * Vector3(0, q[5], q[0])
		up = maxf(up, _bed(W, mid.x + k.x, mid.y + k.z, 0.40, -0.6) - k.y)
	return Transform3D(B, Vector3(mid.x, up, mid.y))

## Where a ship comes to lie by a yard: out from the slip in the closest water deep enough, beside those that lie there already; by a pier side on at its end. y null: where his first yard is, or his boat.
static func berth(y: Variant, kind: String) -> Dictionary:
	if y == null: y = first()
	var M := Keels.marks(kind)
	if y == null and not Waters.at_home():      # no yard of his in this water: off the shore where one comes in to it
		var q := Crossing.landfall(Vector2(0, -1))
		var side: Vector2 = Vector2(cos(q.yaw), -sin(q.yaw)) * (M.B + 3.0)
		for i in 8:
			if _free(Vector2(q.x, q.z), M): break
			q.x += side.x
			q.z += side.y
		return q
	if by_pier(y):
		var T := pose(y, kind)
		var o := out(y)
		for i in range(0 if Fleet.at_yard(y) == null else 1, 6):      # beside the one that is being built
			var q: Vector2 = Vector2(T.origin.x, T.origin.z) + o * i * (M.B + 1.6)
			if _free(q, M) and bears(q, Vector2(T.basis.z.x, T.basis.z.z), M, 0.12): return {"x": q.x, "z": q.y, "yaw": atan2(o.x, o.y) + PI / 2.0}
		return {"x": T.origin.x, "z": T.origin.z, "yaw": atan2(o.x, o.y) + PI / 2.0}
	var p: Variant = y if y != null else Boat.place()
	var o := down(p.x, p.z) if y == null else out(y)
	var w: Variant = null
	for side: float in [0.0, 1.0, -1.0, 2.0, -2.0, 3.0, -3.0]:
		var at: Vector2 = Vector2(p.x, p.z) + Vector2(o.y, -o.x) * side * (M.B * 0.5 + 3.4)
		var way := o if side == 0.0 else down(at.x, at.y)
		var q: Variant = water(at.x, at.y, way, kind)
		if q != null and _free(q, M): return {"x": q.x, "z": q.y, "yaw": atan2(way.x, way.y)}
		if w == null: w = q
	if w == null: w = Vector2(p.x, p.z) + o * 22.0
	return {"x": w.x, "z": w.y, "yaw": atan2(o.x, o.y)}

static func _free(q: Vector2, M: Dictionary) -> bool:
	for c in Ship.all: if Vector2(c.x, c.z).distance_to(q) < (c.M.B + M.B) * 0.5 + 1.2: return false
	var bt = Boat.at()
	return bt == null or Vector2(bt.x, bt.z).distance_to(q) > M.B * 0.5 + 2.0

# ---------------------------------------------------------------- what it costs, and where it comes from

## The chests close enough to a yard.
static func _chests(y: Variant) -> Array:
	return Play.pieces("chest").filter(func(q) -> bool: return Vector2(q.x - y.x, q.z - y.z).length() < NEAR_CHEST).map(func(q) -> Array: return Play.chest(Play.chest_id({"x": q.x, "z": q.z})))

static func count(it_: String, y: Variant) -> int:
	var n := Play.count(it_)
	for c: Array in _chests(y): for s in c: if s and s.it == it_: n += int(s.n)
	return n

static func can(c: Dictionary, y: Variant) -> bool: return Grounds.gratis() or c.keys().all(func(k): return count(k, y) >= int(c[k]))

## What he must have in the bag of it, the chests given what they can.
static func rest(c: Dictionary, y: Variant) -> Dictionary:
	var o := {}
	for k: String in c:
		var n := int(c[k]) - (count(k, y) - Play.count(k))
		if n > 0: o[k] = n
	return o

static func pay(c: Dictionary, y: Variant) -> void:
	if Grounds.gratis(): return
	for k: String in c:
		var n := int(c[k])
		var own := mini(n, Play.count(k))
		if own: Play.spend(k, own)
		n -= own
		for box: Array in _chests(y):
			for i in box.size():
				var s = box[i]
				if n <= 0 or s == null or s.it != k: continue
				var m := mini(n, int(s.n))
				s.n -= m
				n -= m
				if s.n <= 0: box[i] = null

## A step of hers: what the woods and the smith give, and with the last one what she is fitted out with.
static func cost(r: Dictionary, step: int) -> Dictionary:
	var o: Dictionary = Keels.cost(r.kind, step).duplicate()
	if step == Keels.DONE - 1 and r.get("fit", "none") != "none" and not r.fit in r.get("fits", []):
		for k: String in Keels.FIT[r.fit].c: o[k] = o.get(k, 0) + int(Keels.FIT[r.fit].c[k])
	return o

static func whole(r: Dictionary, from := 0) -> Dictionary:
	var o := {}
	for i in range(from, Keels.DONE):
		var c := cost(r, i)
		for k: String in c: o[k] = o.get(k, 0) + int(c[k])
	return o

## Whether he knows of such a ship: the small ones with Old Aslak's craft, the greater as soon as he has seen the rivets they are held together with, or been told of them.
static func known(kind: String) -> bool:
	return Keels.KIND[kind].small or Grounds.gratis() or Play.S.held.has("rivet") or Play.S.quests.has("quest.yard") or Fleet.list().any(func(r): return r.kind == kind)

## Whether he has launched one of the greater ships. The karve of the first chapter runs off the same slipway, and does not count with those who ask for a longer keel (Wayne, QA).
static func great() -> bool: return Keels.ORDER.any(func(k: String) -> bool: return not Keels.KIND[k].small and Play.S.did.has("launched:" + k))

# ---------------------------------------------------------------- choosing and building

## She is to be built at that yard: nothing is paid yet. The one that was only thought of there is forgotten.
static func choose(y: Variant, kind: String, look := {}, name := "", fit := "none") -> Dictionary:
	var had = Fleet.at_yard(y)
	if had and int(had.laid) == 0: Fleet.forget(had)
	elif had: return had
	var r := Fleet.add(kind, look, name, fit)
	r.slip = [y.x, y.z]
	it.show_all()
	return r

## Nothing of her stands but a wish, or she is broken up: what has been laid in her comes back.
static func give_up(y: Variant) -> void:
	var r = Fleet.at_yard(y)
	if r == null or not it._job.is_empty(): return
	if not Grounds.gratis():
		for i in int(r.laid): for k: String in cost(r, i): Play.give(k, int(cost(r, i)[k]), true)
	Fleet.forget(r)
	it.show_all()
	Play.save()

## The next step at that yard, or null: {n, c}.
static func next(y: Variant) -> Variant:
	var r = Fleet.at_yard(y)
	if r == null: return null
	return {"n": Keels.STEPS[int(r.laid)][0], "c": cost(r, int(r.laid)), "r": r}

## Why he cannot set about the next step, or "". Old Aslak's sail is for the greater ones too.
static func why_not(r: Dictionary) -> String:
	if int(r.laid) == 5 and not Grounds.gratis() and not Play.S.held.has("l_sail"): return "Old Aslak knows how a sail is set"
	return ""

static func build(y: Variant) -> void:
	var q = next(y)
	if q == null or not it._job.is_empty() or not it._going.is_empty(): return
	if not can(q.c, y):
		UI.lack(rest(q.c, y))
		return
	var why := why_not(q.r)
	if why:
		UI.note(why)
		return
	if int(q.r.laid) == 0:
		why = no_room(y, q.r.kind)
		if why:
			UI.note(why)
			return
		_make_way(y, q.r.kind)
	it.show_all()
	var s := it._stand(q.r)
	if s == null: return
	var l: Vector3 = s.T.affine_inverse() * Main.it.hero.p
	Play.work("mallet")
	it._job = {"s": s, "side": -1.0 if l.x < 0.0 else 1.0, "z": clampf(l.z, -s.body.M.L * 0.45, s.body.M.L * 0.45), "n": 0, "t": 0.0}

## Ships that float where a new one is to stand are warped aside.
static func _make_way(y: Variant, kind: String) -> void:
	var T := pose(y, kind)
	var M := Keels.marks(kind)
	for c in Ship.all:
		if Ship.deck_of == c or Play.S.aboard == 3 and Ship.b == c: continue
		var q := T.affine_inverse() * Vector3(c.x, 0.0, c.z)
		if absf(q.x) > (M.B + c.M.B) * 0.5 + 0.4 or absf(q.z) > (M.L + c.M.L) * 0.5: continue
		var to := berth(y, c.rec.kind)
		Ship.set_at(c, to.x, to.z, to.yaw)

func _stand(r: Dictionary) -> Stand:
	for s in stands: if s.r.id == r.id: return s
	return null

## A few strokes, and she grows with each.
func _work(dt: float) -> void:
	if _job.is_empty(): return
	var s: Stand = _job.s
	var step := int(s.r.laid)
	var W: Array = WORK[mini(step, WORK.size() - 1)]
	_job.t -= dt
	var u: float = clampf((_job.n - _job.t / BEAT) / W[0], 0.0, 1.0)
	s.body.lay(step + u * 0.97)
	if _job.t > 0.0: return
	var h = Main.it.hero
	if _job.n >= W[0]:
		_job = {}
		Play.work(null)
		var c := cost(s.r, step)
		if not can(c, s.y):      # it went out of the bag meanwhile
			s.body.lay(step)
			return
		pay(c, s.y)              # paid when it stands: who leaves in the middle of the knocking has lost nothing
		done(s.r)
		return
	_job.n += 1
	_job.t = BEAT
	var at := s.T * Vector3(0, 0, _job.z)
	h.turn_to = atan2(at.x - h.p.x, at.z - h.p.z)
	var where: Vector3 = s.T * Vector3(_job.side * Keels.side(s.body.M, _job.z)[1] * 0.8, 0.1, _job.z)
	var big: float = s.body.M.L / 10.8
	h.act("overhead", {"track": Strokes.TRACK.knock, "dur": BEAT, "hit": 0.68, "root": true, "on": func():
		# the last step: tarred wool is driven into her seams first, and then the tar is brushed on (Doug, SD)
		Vessel.say("ship.caulk" if W[1] == "ship.brush" and _job.get("n", W[0]) <= W[0] / 2 else W[1], 0.8, randf_range(0.92, 1.1) / sqrt(sqrt(big)))
		if W[2]: Bits.burst(W[2], where + Vector3(randf_range(-0.3, 0.3), randf_range(0.0, 0.5), randf_range(-0.3, 0.3)), 7, 0.5)})

## A step stands.
static func done(r: Dictionary) -> void:
	var was := Fleet.stage_of(int(r.laid))
	r.laid = int(r.laid) + 1
	var now := Fleet.stage_of(int(r.laid))
	var s := it._stand(r)
	var at: Vector3 = s.T.origin if s else Main.it.hero.p
	Bits.burst("dust", Vector3(at.x, maxf(0.1, at.y - 0.5), at.z), 26, 4.0)
	Vessel.say("ship.keel" if int(r.laid) in [1, 3] else "ship.mast" if int(r.laid) == 6 else "ship.ready", 0.7, 0.9)
	Fleet._s().at = r.id
	if r.get("first") or not Ch1.c().has("ship"):
		r.first = true
		Ch1.c().ship = {"n": now, "id": r.id}
	if now != was: Play.did("ship:%d" % now)
	if int(r.laid) >= Keels.DONE:
		if r.get("fit", "none") != "none" and not r.fit in r.get("fits", []): r.fits = r.get("fits", []) + [r.fit]
		it._launch(r)
	else:
		UI.note(Keels.STEPS[int(r.laid) - 1][1])
		it.show_all()
	Play.save()

# ---------------------------------------------------------------- what stands there

## Every ship that is being built stands at her yard, as far as she has come.
func show_all() -> void:
	for i in range(stands.size() - 1, -1, -1):
		var s := stands[i]
		var y = _yard(s.r)
		if y != s.y or int(s.r.laid) == 0 and _job.get("s") != s or int(s.r.laid) >= Keels.DONE or Fleet.of(int(s.r.id)) == null or s.body.kind != s.r.kind:
			_gone(s)
			stands.remove_at(i)
	for r: Dictionary in Fleet.list():
		if int(r.laid) >= Keels.DONE or not r.get("slip") or not Fleet.here(r): continue
		var y = _yard(r)
		if y == null: continue
		var s := _stand(r)
		if s == null: s = _set_up(r, y)
		s.body.wear(Ship.look(r))
		if _job.get("s") != s: s.body.lay(float(r.laid))
		if s.laid != int(r.laid): _prop(s)

static func _yard(r: Dictionary) -> Variant:
	if not r.get("slip"): return null
	for y: Build.Piece in yards(): if Vector2(r.slip[0] - y.x, r.slip[1] - y.z).length() < 2.5: return y
	return null

func _gone(s: Stand) -> void:
	s.body.queue_free()
	if s.under: s.under.queue_free()
	for q in s.solid: _take_mover(q)

static func _take_mover(q: Array) -> void:
	for i in range(Things.movers.size() - 1, -1, -1): if is_same(Things.movers[i], q): Things.movers.remove_at(i)

func _set_up(r: Dictionary, y: Build.Piece) -> Stand:
	var s := Stand.new()
	s.r = r
	s.y = y
	s.T = pose(y, r.kind)
	s.body = Vessel.of(r.kind, Ship.look(r))
	s.body.fit(r.get("fit", "none"))
	add_child(s.body)
	s.body.transform = s.T
	s.laid = -1
	stands.append(s)
	return s

## Blocks under her keel, shores against her sides from the lower strakes on, rollers before her; by a pier piles. And she is in his way.
func _prop(s: Stand) -> void:
	s.laid = int(s.r.laid)
	if s.under: s.under.queue_free()
	for q in s.solid: _take_mover(q)
	s.solid = []
	s.shores = []
	s.under = Node3D.new()
	add_child(s.under)
	var M := s.body.M
	var L: float = M.L
	var n := maxi(3, roundi(L / 2.7))
	var pier := by_pier(s.y)
	s.blocks = []
	for i in n:
		var z := lerpf(-L * 0.36, L * 0.36, i / (n - 1.0))
		var at: Vector3 = s.T * Vector3(0, Keels.side(M, z)[4] - 0.01, z)
		var g := maxf(Land.height(at.x, at.z), -4.0)
		if not pier and Vector2(at.x - s.y.x, at.z - s.y.z).length() < WAYS + 0.2:
			g = _bed(ways(s.y), at.x, at.z, 0.0)
			if at.y - g < 0.14: continue      # there she lies on the rollers; a long one on a steep shore is held clear of them, on blocks
		var m := Main.it.things.one("yardPile" if pier else "yardBlock") as MeshInstance3D
		if pier: m.transform = Transform3D(Basis(Vector3.UP, s.y.a + PI / 2.0).scaled_local(Vector3(M.B / 2.9, 1, 1)), at)
		else:
			var tall := maxf(0.2, at.y - g + 0.10)
			m.transform = Transform3D(Basis(Vector3.UP, s.y.a) * Basis.from_scale(Vector3(1, clampf(tall / 0.43, 0.6, 3.2), 1)), at)
		s.under.add_child(m)
		if not pier: s.blocks.append([m, m.position])
	if not pier and s.laid >= 2:
		for q: Array in M.props:
			for side: float in [1.0, -1.0]:
				var a: Vector3 = s.T * Vector3(q[0] * side, q[2], q[1])
				var b: Vector3 = s.T * Vector3(q[0] * side + side * (0.75 + 0.18 * M.D), q[2], q[1])
				b.y = Land.height(b.x, b.z) - 0.10
				if b.y < -1.4 or a.y - b.y < 0.3: continue
				var m := Main.it.things.one("yardShore") as MeshInstance3D
				var thick: float = 0.045 + 0.006 * M.D
				a += (a - b).normalized() * 0.05
				_between(m, b, a, thick)
				s.under.add_child(m)
				s.shores.append([m, b, a, thick])
	var low: bool = s.laid < 2
	for q: Array in Keels.hull(s.r.kind).solid:
		var a: Vector3 = s.T * Vector3(0, 0, q[0])
		var top := a.y + (0.0 if low else float(M.D) - float(M.draft))
		var m := [a.x, a.z, 0.35 if low else q[1] * (0.7 if s.laid < 4 else 1.0), top, a.y - 3.0, "ship", -1]
		s.solid.append(m)
		Things.movers.append(m)

static func _between(m: MeshInstance3D, a: Vector3, b: Vector3, r: float) -> void:
	var d := b - a
	var z := d.normalized()
	var x := Vector3.UP.cross(z)
	x = Vector3.RIGHT if x.length() < 0.01 else x.normalized()
	m.transform = Transform3D(Basis(x * r, z.cross(x) * r, d), a)

# ---------------------------------------------------------------- the launch

## Her place in the water is saved with her at once: the game may be left while she runs.
func _launch(r: Dictionary) -> void:
	var s := _stand(r)
	var y: Variant = s.y if s else _yard(r)
	var to := berth(y, r.kind)
	r.merge(to, true)
	r.erase("slip")
	r.water = Fleet.water()
	Play.did("launched")
	Play.did("launched:" + str(r.kind))
	if s == null:
		_afloat(r)
		return
	stands.erase(s)
	for q in s.solid: _take_mover(q)
	s.body.lay(9.0)
	var logs := Node3D.new()
	add_child(logs)
	var o := Vector2(to.x - s.T.origin.x, to.z - s.T.origin.z)
	if not by_pier(y):
		for i in clampi(int(o.length() / 1.5), 4, 16):
			var p: Vector2 = Vector2(y.x, y.z) + o.normalized() * (WAYS + 0.5 + i * 1.5)      # on beyond the slipway's own rollers
			var g := Land.height(p.x, p.y)
			if g < -0.8: break
			var m := Main.it.things.one("yardLog") as MeshInstance3D
			m.transform = Transform3D(Basis(Vector3.UP, atan2(o.x, o.y) + randf_range(-0.05, 0.05)), Vector3(p.x, g + 0.10, p.y))
			logs.add_child(m)
	_going = {"body": s.body, "under": s.under, "logs": logs, "shores": s.shores, "blocks": s.blocks, "ways": Transform3D() if by_pier(y) else ways(y), "from": s.T, "to": to, "t": 0.0, "r": r, "wet": false, "ends": [[-99.0, 0.0], [-99.0, 0.0]], "pier": by_pier(y), "yaw0": s.T.basis.get_euler().y}
	Vessel.say("ship.shove", 1.6, 0.8)
	Vessel.say("ship.slide", 1.6, 0.8, s.T.origin)

func _run(dt: float) -> void:
	if _going.is_empty(): return
	var G := _going
	var body: Vessel = G.body
	var M := body.M
	G.t += dt
	var T: Transform3D
	var fast := 0.0
	var A: Transform3D = G.from
	if G.pier:      # the wedges are out: she drops, and rocks
		var u: float = clampf((G.t - 0.35) / 0.55, 0.0, 1.0)
		T = A
		T.origin.y = lerpf(A.origin.y, 0.0, u * u)
		if G.under: G.under.position.y = -1.5 * minf(1.0, u * 1.6)      # the piles' caps are knocked down before her
		T.basis = Basis.from_euler(Vector3(0, G.yaw0, 0.05 * sin(u * PI)))
		if u >= 1.0 and not G.wet: _strikes(T, M, 1.3)
		if G.t > DROP: return _ends()
	else:
		_knock(G.shores, G.t)
		for q: Array in G.blocks: q[0].position = q[1] + Vector3(0, -1.6 * smoothstep(0.1, 0.7, G.t), 0)      # struck out from under her
		var u: float = clampf((G.t - 0.35) / SLIDE, 0.0, 1.0)
		var k := u * u * (3.0 - 2.0 * u) * u + (1.0 - u) * u * u * 0.4       # slowly at first, then with all her weight, and she glides out
		k = clampf(k, 0.0, 1.0)
		var far := Vector2(G.to.x - A.origin.x, G.to.z - A.origin.z)
		var at := Vector2(A.origin.x, A.origin.z) + far * k
		fast = far.length() / SLIDE * 1.4 * sin(PI * minf(1.0, u + 0.12))
		var hd := lerp_angle(G.yaw0, G.to.yaw, smoothstep(0.1, 0.8, u))
		var o := Vector2(sin(hd), cos(hd))
		var e: float = M.L * 0.36
		var y0 := _rides(at - o * e, M, -e)
		var y1 := _rides(at + o * e, M, e)
		# never through the slipway: her bow stands out over its end, and as her middle passes it she tips and lifts her stern
		var W: Transform3D = G.ways
		var f := Vector2(W.basis.z.x, W.basis.z.z)
		var end := (WAYS * f.length() - (at - Vector2(W.origin.x, W.origin.z)).dot(f.normalized())) / maxf(0.5, o.dot(f.normalized()))
		for i in 32:
			var z: float = M.L * 0.46 * ((i % 16) / 7.0 - 1.0) if i % 16 < 15 else end
			if absf(z) > M.L * 0.46: continue
			var p := at + o * z
			var on := (z + e) / (2.0 * e)
			var d: float = _bed(W, p.x, p.y, 0.2) - Keels.side(M, z)[4] - lerpf(y0, y1, on)
			if d <= 0.0: continue
			var w := smoothstep(0.12, 0.88, on)
			y0 += d * (1.0 - w) / maxf(0.12, 1.0 - on)
			y1 += d * w / maxf(0.12, on)
		y0 = _falls(G, 0, y0, dt)
		y1 = _falls(G, 1, y1, dt)
		var pitch := clampf(atan2(y0 - y1, 2.0 * e), -0.08, 0.38)
		var ease := smoothstep(0.0, 0.18, u)
		T = Transform3D(Basis.from_euler(Vector3(lerpf(A.basis.get_euler().x, pitch, ease), hd, 0.018 * sin(G.t * 5.0) * (1.0 - u))), Vector3(at.x, lerpf(A.origin.y, (y0 + y1) / 2.0, ease), at.y))
		var stem := T * Vector3(0, 0, M.L * 0.44)
		if not G.wet and Land.height(stem.x, stem.z) < -0.35: _strikes(Transform3D(T.basis, stem), M, 1.7)
		for q in G.logs.get_children(): q.rotate_object_local(Vector3.RIGHT, fast * dt * 4.0 * float(u < 0.7))
		if u >= 1.0: return _ends()
	body.transform = T
	body.rig(0.0, 0.0, 0.0, 0.0)
	body.tick(dt, Main.it.cam.global_position.distance_to(T.origin), Sky3.now.get("blow", Vector2.ZERO))
	if G.wet: Sea.hull(T, fast, Keels.hull(body.kind).half, Keels.hull(body.kind).fine)
	# nobody is run over
	var h = Main.it.hero
	var l := T.affine_inverse() * (h.p as Vector3)
	if absf(l.x) < M.B * 0.5 + 0.5 and absf(l.z) < M.L * 0.5 + 0.8 and h.fixed == null:
		h.shove = T.basis.x * (7.0 if l.x >= 0.0 else -7.0)

## The shores are knocked away: they fall outward over their feet, one after the other from her stern.
static func _knock(l: Array, t: float) -> void:
	for i in l.size():
		var u := clampf((t - 0.05 * (i / 2)) / 0.75, 0.0, 1.0)
		if u <= 0.0: continue
		var foot: Vector3 = l[i][1]
		var up: Vector3 = l[i][2] - foot
		var out := Vector3(-up.x, 0.0, -up.z).normalized()
		var at := foot + out * up.length()
		var flat := Vector3(at.x, Land.height(at.x, at.z) + 0.05, at.z) - foot
		var from := up.normalized()
		var way := from.slerp(flat.normalized(), u * u)
		_between(l[i][0], foot + Vector3(0, 0.12 * u, 0), foot + way * up.length() + Vector3(0, 0.06 * u, 0), l[i][3])

## An end of her that has nothing under it falls, it is not there at once.
static func _falls(G: Dictionary, i: int, y: float, dt: float) -> float:
	var was: Array = G.ends[i]
	was[1] = minf(was[1] + 9.0 * dt, (was[0] - y) * 7.0) if y < was[0] else 0.0      # and the water takes it softly
	was[0] = maxf(y, was[0] - was[1] * dt)
	return was[0]

## How high her middle would be with that end of hers resting on the ground there, or borne by the water.
static func _rides(q: Vector2, M: Dictionary, z: float) -> float:
	return maxf(Waves.level(q.x, q.y) if Land.height(q.x, q.y) < 0.3 else -9.0, Land.height(q.x, q.y) + 0.16 - Keels.side(M, z)[4])

## Her stem goes into the sea: the wave she throws.
func _strikes(T: Transform3D, M: Dictionary, k: float) -> void:
	_going.wet = true
	var big: float = sqrt(M.L / 10.8)
	var p := T.origin
	Vessel.say("ship.launch", 1.5, clampf(1.1 / big, 0.65, 1.2), p)
	for s: float in [1.0, -1.0]:
		var q := T * Vector3(s * M.B * 0.45, 0, 0)
		Bits.burst("drop", Vector3(q.x, 0.2, q.z), int(26 * big), 0.9 * big, 1.1 * k, T.basis.x * s * 2.6 + Vector3(0, 2.2, 0))
	for i in 3: Play.later(0.22 * i, func(): Main.it.bits.ring(p.x, p.z, (2.0 + i * 1.6) * big, 1.0, 2.6))

func _ends() -> void:
	var G := _going
	_going = {}
	G.body.queue_free()
	if G.under: G.under.queue_free()
	G.logs.queue_free()
	_afloat(G.r)

func _afloat(r: Dictionary) -> void:
	if Ship.it == null: return
	var c := Ship.it._out(r)
	Ship.hand(c)
	c.vp = 0.05
	c.vy = -0.35
	UI.card(str(r.name), "The ice holds her. In spring she floats." if Frost.holds(c.x, c.z) else "She floats. The west wind is waiting." if r.get("first") else "She floats.")
	show_all()
	Play.save()

# ---------------------------------------------------------------- his ships, called home

## She comes to that yard, wherever she lay. False: she is there already, or he stands in her.
static func call_ship(r: Dictionary, y: Variant) -> bool:
	if int(r.laid) < Keels.DONE or y == null: return false
	var c := Ship.craft(int(r.id))
	if c and (Ship.deck_of == c or Play.S.aboard == 3 and Ship.b == c): return false
	var had := {}
	if c:
		had = {"x": c.x, "z": c.z}
		c.x += 1e5      # she is not in her own way
	var to := berth(y, r.kind)
	if c: c.x = had.x
	if c and Vector2(to.x - c.x, to.z - c.z).length() < 6.0: return false
	r.water = Fleet.water()
	r.merge(to, true)
	if c: Ship.set_at(c, to.x, to.z, to.yaw)
	else: c = Ship.it._out(r)
	Ship.hand(c)
	Vessel.say("ship.call", 0.8)
	Play.save()
	return true

## She was broken: what is left of her comes home to his nearest yard and waits there with keel, strakes and ribs whole. Whoever sinks one (the raids, a storm) calls this; nothing takes a ship from him for good.
static func wrecked(r: Dictionary) -> void:
	var c := Ship.craft(int(r.id))
	if c:
		Ship.it._away(c)
		Ship.all.erase(c)
		if Ship.b == c: Ship.b = Ship.all[-1] if Ship.all.size() else null
	r.hold = []
	var free := yards().filter(func(y) -> bool: return Fleet.at_yard(y) == null)
	if free.is_empty():      # no room at a yard: she drifts in by herself
		r.merge(berth(null, r.kind), true)
		if Ship.it: Ship.it._out(r)
		return
	r.laid = 3
	for k in ["x", "z", "yaw"]: r.erase(k)
	r.slip = [free[0].x, free[0].z]
	r.water = Fleet.water()
	it.show_all()

# ---------------------------------------------------------------- what he can do there

## Where the yard's board is: by the bench under the lean-to, or the chest on the pier.
static func desk(y: Variant) -> Vector3:
	var l := Vector3(-0.35, 0.6, -0.35) if by_pier(y) else Vector3(2.9, 0.9, -3.2)
	return Transform3D(Basis(Vector3.UP, y.a), Vector3(y.x, y.y, y.z)) * l

static func what(add: Callable, p: Vector3) -> void:
	if it == null or not it._job.is_empty() or not it._going.is_empty(): return
	for y: Build.Piece in yards():
		if absf(y.x - p.x) > 22.0 or absf(y.z - p.z) > 22.0: continue
		var q = next(y)
		var d := desk(y)
		var far := Vector2(d.x - p.x, d.z - p.z).length()
		var by := far < 2.3 or q == null and Vector2(y.x - p.x, y.z - p.z).length() < (2.4 if by_pier(y) else 4.8) and absf(p.y - y.y) < 2.0
		if q != null and by: by = far < (0.95 if by_pier(y) else 1.7)      # while she grows it is she he has come for, but close by the board
		if by and UI.it and UI.it.panels.has("ship"): add.call("The yard", d.x, d.y + 0.5, d.z, 0.5 if far < 1.7 else 0.9, UI.open.bind("ship", y.id))
		if q == null: continue
		var T := pose(y, q.r.kind)
		var M := Keels.marks(q.r.kind)
		var l := T.affine_inverse() * p
		var z := clampf(l.z, -M.L * 0.47, M.L * 0.47)
		var half: float = Keels.side(M, z)[1]
		var off := Vector2(maxf(0.0, absf(l.x) - half), l.z - z).length()
		if off > (3.0 if by_pier(y) else 2.2): continue
		var at := T * Vector3(half * 0.7 * signf(l.x), 0.55, z)
		add.call(q.n, at.x, maxf(at.y, p.y + 0.9), at.z, 0.7 + off * 0.3 - (2.8 if by_pier(y) else 0.0), build.bind(y), {"c": rest(q.c, y)} if not Grounds.gratis() else {})

static func tick(dt: float) -> void:
	if it == null: return
	it._work(dt)
	it._run(dt)
	it._seek -= dt
	if it._seek < 0.0:
		it._seek = 0.5
		it.show_all()
	if it.stands.size():
		var e: Vector3 = Main.it.cam.global_position
		for s in it.stands: s.body.tick(dt, e.distance_to(s.T.origin), Sky3.now.get("blow", Vector2.ZERO))
