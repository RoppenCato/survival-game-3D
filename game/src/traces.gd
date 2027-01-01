class_name Traces
extends Node3D
## What people leave behind them at their errands (`leave` in src/acts.gd), small and for a while: chips round a block, a wet place where water was carried, hay in heaps where it was mown, sparks and steam at a hearth, and the
## washing on the line, there from when it is hung out until it is taken in; and in the same way the cart where somebody has let go of it, and the lantern on its nail (Stands; Graham, 2026-12-31). It goes as it came and stands in no save. Folk calls it with what a step has left; whoever else has people may do the same.

const FAR := 48.0             ## metres from the eye beyond which nothing of it is made: nobody would see it
const MOST := 40              ## at once
const GOES := 5.0             ## seconds it takes to sink away

## What each is: its shape; size, from and to; how many lie together, within so many metres; before him so far; the seconds it stays; `one`: a new one there takes the place of the old.
const OF := {
	"chips": {"shape": "life_shavings", "size": [1.2, 1.7], "n": 3, "wide": 0.55, "ahead": 0.45, "stays": 240.0, "bits": ["chip", 8]},
	"shavings": {"shape": "life_shavings", "size": [0.75, 1.0], "n": 1, "wide": 0.05, "ahead": 0.40, "stays": 200.0},
	"mown": {"shape": "life_heap", "size": [2.2, 3.2], "n": 4, "wide": 1.5, "ahead": 0.9, "stays": 420.0},
	"wet": {"n": 0, "bits": ["drop", 9], "ahead": 0.7},
	"flour": {"n": 0, "smoke": 0.05, "stays": 1.5, "ahead": 0.5, "up": 0.85},
	"flare": {"n": 0, "bits": ["spark", 16], "ahead": 0.9, "up": 0.5},
	"sparks": {"n": 0, "bits": ["spark", 12], "ahead": 0.9, "up": 0.9},
	"hiss": {"n": 0, "smoke": 0.10, "stays": 5.0, "ahead": 0.7, "up": 0.6},
	"steam": {"n": 0, "smoke": 0.07, "stays": 40.0, "ahead": 0.7, "up": 0.6}}

class Trace:
	var node: Node3D
	var t := 0.0
	var sinks := true

class Line:                   ## a washing line, bare and with its washing
	var thing: Errand.Thing
	var wash: Node3D

## What stands or hangs at a place of offers.gd's own as long as its thing is full (Errand.Thing.full): a cart let go of, a lantern on its nail, a stool out on the jetty, a table with its two.
class Stands:
	var thing: Errand.Thing
	var node: Node3D
	var solids: Array = []
	var pane: MeshInstance3D = null      ## a lantern
	var lit := false
	var light: Lights.Source
	var at: Vector3
	var out := false              ## it is seen just now

const LIT := [16.0, 23.2]         ## the hours a lantern burns that hangs there; it is taken in in the morning
static func burning() -> bool: return Play.S.has("day") and Play.S.day.t > LIT[0] and Play.S.day.t < LIT[1]

class Cover:                  ## the cloth over the goods of a stall that nobody minds just now, and by night (tools/sculpt/stall_cloth.gd)
	var cloth: MeshInstance3D
	var at: Transform3D       ## of the stall
	var minded: Callable      ## whether somebody is behind it
	var is_ := true
	var t := 0.0              ## seconds since it was otherwise
	var on := 1.0             ## how far it is unrolled

static var it: Traces
var live: Array[Trace] = []
var lines: Array[Line] = []
var stands: Array[Stands] = []
var covers: Array[Cover] = []
var _asks := 0.0

static func _here() -> Traces:
	if it == null or not is_instance_valid(it):
		it = Traces.new()
		it.name = "Traces"
		Main.it.add_child(it)
	return it

func _exit_tree() -> void: if it == self: it = null

static func tick(dt: float) -> void: if it: it._tick(dt)

## A step is done. y: the ground there.
static func leave(what: String, at: Errand.Place, y: float) -> void:
	if what == "grain" and Main.it: return _here()._calls(at)
	if not OF.has(what) or not Main.it or not Main.it.cam: return
	var eye := Main.it.cam.global_position
	if Vector2(eye.x - at.x, eye.z - at.z).length() > FAR: return
	_here()._leave(OF[what], at, y)

func _leave(o: Dictionary, at: Errand.Place, y: float) -> void:
	var to: Vector2 = Vector2(at.x, at.z) + Vector2(sin(at.yaw), cos(at.yaw)) * o.ahead
	if o.has("bits"): Bits.burst(o.bits[0], Vector3(to.x, y + o.get("up", 0.2), to.y), o.bits[1], 0.2, 0.55)
	if o.has("smoke"):
		var s := Flame.smoke(0.55)
		s.scale = Vector3.ONE * o.smoke
		_add(s, Vector3(to.x, y + o.up, to.y), o.stays, false)
	if o.n == 0 or not Things.has(o.shape): return
	for i in int(o.n):
		var a := randf() * TAU
		var p: Vector2 = to + Vector2(sin(a), cos(a)) * o.wide * sqrt(randf())
		var m := Main.it.things.one(o.shape, 1)
		m.scale = Vector3.ONE * randf_range(o.size[0], o.size[1])
		m.rotation.y = randf() * TAU
		m.visibility_range_end = 60.0
		_add(m, Vector3(p.x, maxf(Land.height(p.x, p.y), y - 0.1) if at.open else y, p.y), o.stays * randf_range(0.8, 1.2), true)

func _add(m: Node3D, at: Vector3, stays: float, sinks: bool) -> void:
	if live.size() >= MOST: live.pop_front().node.queue_free()
	var q := Trace.new()
	q.node = m
	q.t = stays
	q.sinks = sinks
	add_child(m)
	m.position = at
	live.append(q)

func _tick(dt: float) -> void:
	for i in range(live.size() - 1, -1, -1):
		var q := live[i]
		q.t -= dt
		if q.t < GOES and q.sinks: q.node.position.y -= dt * 0.03
		if q.t < 0.0:
			q.node.queue_free()
			live.remove_at(i)
	if hens: _hens(dt)
	for l in lines: if l.wash.visible != l.thing.full: l.wash.visible = l.thing.full
	for s in stands:
		if s.out != s.thing.full: _shows(s, s.thing.full)
		if s.pane:
			var by: Errand.One = s.thing.kin[0].by
			var lit: bool = (s.out or by != null and by.here and by.does == "hang_lantern") and burning()
			if lit != s.lit: _burns(s, lit)
	_asks -= dt
	for c in covers:
		if _asks < 0.0:
			c.is_ = c.minded.call()
			c.t = 0.0 if c.is_ else c.t + 0.3
		var want := 0.0 if c.is_ or c.t < UNMINDED else 1.0
		if c.on == want: continue
		c.on = move_toward(c.on, want, dt / 0.7)
		c.cloth.visible = c.on > 0.0
		if c.on > 0.0: c.cloth.global_transform = c.at * Transform3D(Basis.from_scale(Vector3(maxf(c.on, 0.02), 1, 1)), Vector3(-1.15 * (1.0 - c.on), 0, 0))      # drawn over from one end
	if _asks < 0.0: _asks = 0.3

const UNMINDED := 7.0         ## seconds a stall may stand with nobody behind it before its goods are covered

## A stall of a village that wakes. minded() says whether somebody is behind it.
static func cover(n: String, thing_at: Vector2, minded: Callable) -> void:
	if not Things.has("life_over_" + n): return
	var me := _here()
	for i in Things.count(n):
		var at := Things.xf(Things.index(n, i))
		if Vector2(at.origin.x, at.origin.z).distance_to(thing_at) > 0.05: continue
		var c := Cover.new()
		for o in me.covers: if o.at.origin.distance_to(at.origin) < 0.05: c = o      # it woke before: the same cloth, and another who asks
		if c.cloth == null:
			c.cloth = Main.it.things.one("life_over_" + n, 1)
			me.add_child(c.cloth)
			me.covers.append(c)
			c.cloth.visibility_range_end = 120.0
		c.at = at
		c.cloth.global_transform = at
		c.minded = minded
		c.is_ = minded.call()
		c.t = UNMINDED
		c.on = 0.0 if c.is_ else 1.0
		c.cloth.visible = not c.is_
		return

## The washing lines of a village that wakes: each is drawn from now on as a line and the washing on it (tools/sculpt/cut_line.gd has parted them). out: there is washing out at this hour.
static func hang(T: Array, out: bool) -> void:
	for t: Errand.Thing in T:
		if t.n in ["cartStand", "nail", "jettySeat", "taflTable"]:
			if t.n == "nail": t.full = (Play.S.day.t > 19.4 or Play.S.day.t < 6.4) and randf() < 0.7
			_here()._stand(t)
			continue
		var bare := t.n.replace("washLine", "life_lineBare")
		if not t.n.begins_with("washLine") or not Things.has(bare): continue
		var g := -1
		for i in Things.count(t.n):
			var o := Things.xf(Things.index(t.n, i)).origin
			if Vector2(o.x, o.z).distance_to(t.at) < 0.05: g = i
		if g < 0: continue
		t.full = out and randf() < 0.75
		var l := Line.new()
		l.thing = t
		var me := _here()
		if me.lines.any(func(k: Line) -> bool: return k.thing.at.distance_to(t.at) < 0.05): continue
		var at := Things.xf(Things.index(t.n, g))
		Main.it.things.show_thing([t.n, g], false)
		var post := Main.it.things.one(bare, 1)
		l.wash = Main.it.things.one(t.n.replace("washLine", "life_lineWash"), 0)
		for m: MeshInstance3D in [post, l.wash]:
			me.add_child(m)
			m.global_transform = at
			m.visibility_range_end = 160.0
		l.wash.visible = t.full
		me.lines.append(l)

# ---------------------------------------------------------------- hens

const COME := 11.0            ## metres from which they come running to whoever throws grain
const PECK := 42.0            ## and the seconds they stay about it

class Hen:
	var b: Foe
	var was := Vector3.ZERO       ## where it lives, and how far about
	var t := 0.0

var hens: Array[Hen] = []

func _calls(at: Errand.Place) -> void:
	var to := Vector2(at.x, at.z) + Vector2(sin(at.yaw), cos(at.yaw)) * 1.6
	for b in Beasts.list:
		if b.k != "hen" or b.st == "dead" or Vector2(b.p.x, b.p.z).distance_to(to) > COME: continue
		var h: Hen = null
		for q in hens: if q.b == b: h = q
		if h == null:
			h = Hen.new()
			h.b = b
			h.was = Vector3(b.hx, b.roam, b.hz)
			hens.append(h)
		h.t = PECK * randf_range(0.8, 1.3)
		var a := randf() * TAU
		b.hx = to.x + sin(a) * 0.55
		b.hz = to.y + cos(a) * 0.55
		b.roam = 0.6
		b.bound = true

func _hens(dt: float) -> void:
	for i in range(hens.size() - 1, -1, -1):
		var h := hens[i]
		h.t -= dt
		if h.t > 0.0 and is_instance_valid(h.b) and h.b.st != "dead": continue
		if is_instance_valid(h.b):
			h.b.hx = h.was.x
			h.b.roam = h.was.y
			h.b.hz = h.was.z
		hens.remove_at(i)

# ---------------------------------------------------------------- a cart, a lantern, a stool

func _stand(t: Errand.Thing) -> void:
	for s in stands:
		if s.thing.n == t.n and s.thing.at.distance_to(t.at) < 0.05:
			s.thing = t      # the village has been laid out anew
			return
	var s := Stands.new()
	s.thing = t
	var p: Errand.Place = t.kin[0]
	for k: Errand.Place in t.kin: if k.is_ == "stand": p = k
	var y := Land.height(t.at.x, t.at.y)
	s.node = Node3D.new()
	add_child(s.node)
	s.node.position = Vector3(t.at.x, y, t.at.y)
	s.node.rotation.y = p.yaw
	match t.n:
		"cartStand":
			var d := Vector2(sin(p.yaw), cos(p.yaw))
			var axle := Land.height(t.at.x - d.x * 1.42, t.at.y - d.y * 1.42)
			var legs := Land.height(t.at.x - d.x * 0.48, t.at.y - d.y * 0.48)
			s.node.basis = Basis(Vector3.UP, p.yaw) * Basis(Vector3.RIGHT, -atan2(legs - axle, 0.94))
			s.node.position.y = axle + (legs - axle) / 0.94 * 1.42
			for q: Array in [["life_cartBed", Vector3.ZERO], ["life_cartLegs", Vector3.ZERO], ["life_wheel", Vector3(0.445, 0.33, -1.42)], ["life_wheel", Vector3(-0.445, 0.33, -1.42)]]: _part_of(s, q[0], q[1], 170.0)
			for q: Array in Offers.CART: s.solids.append([t.at.x - d.x * q[0], t.at.y - d.y * q[0], q[1], axle + 0.95, axle - 1.0])
		"nail":
			s.node.position.y = Land.height(p.x, p.z) + Offers.HANGS
			s.node.rotation.y = p.yaw + PI
			_part_of(s, "hornLantern", Vector3.ZERO, 60.0)
			s.pane = s.node.get_child(0)
			s.at = s.node.position + Vector3(-sin(p.yaw), 0, -cos(p.yaw)) * 0.35 + Vector3(0, -0.12, 0)
		"jettySeat":
			var on := Things.slab_at(t.at.x, t.at.y, maxf(y, 0.0) + 2.0)
			s.node.position.y = maxf(y, on)
			_part_of(s, "stool", Vector3.ZERO, 90.0)
		"taflTable":
			if not Things.has("elmTable"): return s.node.queue_free()
			s.node.position.y += 0.005
			_part_of(s, "elmTable", Vector3.ZERO, 120.0)
			for z: float in [0.55, -0.55]: _part_of(s, "stool", Vector3(0, 0, z), 90.0)
			var d := Vector2(cos(p.yaw), -sin(p.yaw))
			for u: float in Offers.TABLE: s.solids.append([t.at.x + d.x * u, t.at.y + d.y * u, Offers.WIDE, y + 0.77, y - 0.5])
	s.node.visible = false
	stands.append(s)
	_shows(s, t.full)

func _part_of(s: Stands, n: String, at: Vector3, far: float) -> void:
	var m := Main.it.things.one(n, 0)
	m.position = at
	m.visibility_range_end = far
	s.node.add_child(m)

func _shows(s: Stands, on: bool) -> void:
	s.out = on
	s.node.visible = on
	for q: Array in s.solids:
		if on: Things.solid(q)
		else: Things.drop_solid(q)

func _burns(s: Stands, lit: bool) -> void:
	s.lit = lit
	s.pane.material_override = Main.it.things.mats.lit if lit else Main.it.things.mats.thing      # its panes of horn shine, or do not
	if lit:
		s.light = Lights.source(s.at, 0.7, 6.0, Lights.OIL, 0.0)
		s.light.bare = true
		s.light.under = false
	else: Lights.drop(s.light)
