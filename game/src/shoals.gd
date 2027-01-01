class_name Shoals
extends Node3D
## The fish one sees: a few dark backs where fish stand (by reeds, a jetty's legs, a stone, over the sand, where a river runs out), rings and small rises at the good hours. They hold still, glide, turn, go in company;
## who runs or wades near them sees them shoot away, who is still sees them come back (as src/critters.gd has it, and as lively: no two do the same). They stand at the same places for a while, so that a
## place can be learnt. What stands there is what bites there (Fishes.who). The one on his hook is one of these (src/fish.gd leads it then). Each is a body under the water (shaders/fish.gdshaderinc), seen through it
## as anything else that lies there, by day, at dusk, in rain; and a soft back on its face (shaders/shoal.gdshader), so that its heading is read in any light.
## Nothing of it is done where he has no water near him.

const CELL := 7.0            ## a square of water holds one company at the most
const FAR := 27.0            ## so far off they are there
const MOST := 15             ## so many at once
const HOLDS := {"reeds": 0.62, "stones": 0.50, "mouth": 0.60, "lake": 0.42, "high": 0.42, "river": 0.45, "sand": 0.13, "deep": 0.0}     ## how often such a square has somebody in it
const SHY := 4.6             ## how near he may come; less if he creeps or is still, more if he runs or wades
const FLAT := ["flounder", "turbot"]

class One:
	var kind := "perch"
	var cm := 25.0
	var long := 0.3            ## metres, as it is drawn
	var p := Vector2.ZERO
	var deep := 0.4            ## under the water's face,
	var deep_to := 0.4
	var yaw := 0.0
	var v := 0.0
	var st := "stand"          ## stand, glide, flee; led: src/fish.gd says what it does
	var t := 0.0
	var home := Vector2.ZERO
	var to := Vector2.ZERO
	var fast := 0.4
	var turns := 3.0           ## how quickly it can turn, radians a second
	var bend := 0.0
	var ph := randf() * TAU
	var beat := 0.3
	var grow := 0.0            ## it comes up out of the deep and is lost in it again
	var goes := false
	var lead: One = null       ## whom it goes with, and where beside it
	var off := Vector2.ZERO
	var cell := Vector2i.ZERO
	var ground := 1.0          ## how deep the water is there, how far off the shore, its height if it is a lake's: looked at now and then
	var coast := 9.0
	var lake: Variant = null
	var _look := randf() * 0.3
	var wake := 0.0
	var flash := 0.0           ## his flank, seen as he turns on the line
	var dark := 1.0            ## how well its back is seen
	var own := randf()
	var held := false          ## it hangs on his line: src/fish.gd moves it

static var it: Shoals
static var all: Array[One] = []
static var off := false        ## the tests, and films
static var _empty := {}        ## squares whose company has fled: until when
static var _queue: Array[Vector2i] = []
static var _mid := Vector2i(99999, 0)
static var _wet_near := false
static var _in := 0.0
static var _rise := 2.0
static var _still := 0.0       ## how long he has been still
static var _clock := 0.0
var _rows := {}
var _marks := MultiMesh.new()
var _mi := MultiMeshInstance3D.new()

static func start() -> void:
	all = []
	_empty = {}
	_queue = []
	_mid = Vector2i(99999, 0)
	_wet_near = false
	_in = 0.0
	_still = 0.0
	Fishes.start()
	it = Shoals.new()
	it.name = "Shoals"
	Main.it.add_child(it)
	it._make()

func _make() -> void:
	var pl := PlaneMesh.new()
	pl.size = Vector2(2, 2)
	pl.subdivide_width = 13
	pl.subdivide_depth = 17
	_marks.transform_format = MultiMesh.TRANSFORM_3D
	_marks.use_colors = true
	_marks.use_custom_data = true
	_marks.mesh = pl
	_marks.instance_count = MOST + 8
	_marks.visible_instance_count = 0
	_marks.custom_aabb = AABB(Vector3.ONE * -1e4, Vector3.ONE * 2e4)
	_mi.multimesh = _marks
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/shoal.gdshader")
	m.render_priority = 1
	_mi.material_override = m
	_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mi.visible = false
	add_child(_mi)

func _row(kind: String) -> Wild.Row:
	if not _rows.has(kind):
		_rows[kind] = Wild.it._row("fish_" + kind, FishShape.mesh(kind, true), MOST, "fish", "cull_disabled, skip_vertex_transform", ["SCHOOL", "INK .15"] + (["FLAT"] if kind in FLAT else ["WAVE 8.5"] if kind == "eel" else []))
	return _rows[kind]

# ---------------------------------------------------------------- where they are

static func wet(x: float, z: float, deep := 0.45) -> bool: return Waves.depth(x, z) > deep and Ice.at(x, z) <= 0.0

static func _hash(a: int, b: int, c: int) -> float: return fposmod(sin(a * 127.1 + b * 311.7 + c * 74.7) * 43758.547, 1.0)

## One new square a frame looked at: who stands in it now, if anybody.
static func _look_in(c: Vector2i) -> void:
	if all.size() >= MOST - 2 or _empty.get(c, 0.0) > _clock: return
	for o in all: if o.cell == c and o.st != "flee": return
	var when := int(Play.S.day.n) * 6 + int(Play.S.day.t / 4.0)
	var x := (c.x + 0.18 + 0.64 * _hash(c.x, c.y, 11)) * CELL
	var z := (c.y + 0.18 + 0.64 * _hash(c.x, c.y, 23)) * CELL
	if not wet(x, z, 0.55): return
	var w := Fishes.water(x, z)
	var t: float = Play.S.day.t
	if _hash(c.x, c.y, when) > float(HOLDS.get(w, 0.0)) * (1.25 if Fishes.good(t) else 0.9): return
	var W := Fishes.who(w, t, Sky3.season, Sky3.now.get("rain", 0.0), Sky3.now.get("wind", 1.0), "", Fishes.near_name(x, z))
	if W.is_empty(): return
	school(Fishes.pick(W, _hash(c.x, c.y, when + 77)), Vector2(x, z), c)

## A company of one kind, there. Gives back the first of them.
static func school(kind: String, at: Vector2, c := Vector2i(99999, 99999), alone := false) -> One:
	var K := Fishes.one(kind)
	var n := 1 if alone else mini(randi_range(K.many[0], K.many[1]), MOST - all.size())
	var first: One = null
	var cm := Fishes.size(kind)
	for i in n:
		var o := put(kind, at + (Vector2.from_angle(randf() * TAU) * (0.35 + 0.5 * randf()) if i else Vector2.ZERO), clampf(cm * randf_range(0.82, 1.12), K.cm[0], K.cm[1]) if i else cm)
		o.cell = c
		if first:
			o.lead = first
			o.off = Vector2(randf_range(-0.7, 0.7), randf_range(-0.9, 0.3))
			o.yaw = first.yaw + randf_range(-0.4, 0.4)
		else: first = o
	return first

static func put(kind: String, at: Vector2, cm: float) -> One:
	var o := One.new()
	o.kind = kind
	o.cm = cm
	o.long = Fishes.drawn(cm)
	o.p = at
	o.home = at
	o.to = at
	o.yaw = randf() * TAU
	o.t = randf() * 3.0
	_ground(o)
	o.deep_to = _depth_for(o)
	o.deep = o.deep_to
	all.append(o)
	return o

static func _ground(o: One) -> void:
	o.lake = Land.fresh(o.p.x, o.p.y)
	var g := Land.height(o.p.x, o.p.y)
	o.ground = (float(o.lake) if o.lake != null else 0.0) - g
	o.coast = -Land.coast(o.p.x, o.p.y)

## How far under they stand: a flat one on the bottom, the others where one can see them.
static func _depth_for(o: One) -> float:
	if o.kind in FLAT: return clampf(o.ground - 0.05, 0.12, 1.35)
	return clampf(minf(randf_range(0.22, 0.62), o.ground * 0.6), 0.14 + o.long * 0.06, 0.9)

# ---------------------------------------------------------------- each frame

static func tick(dt: float) -> void:
	if it == null or dt <= 0.0: return
	_clock += dt
	var h: Hero = Main.it.hero
	_in -= dt
	if _in < 0.0:
		_in = 0.6
		_wet_near = not off and not Cave.inside() and _any_water(h.p)
	if all.is_empty() and not _wet_near:
		if it._mi.visible:
			it._mi.visible = false
			it._send()
		return
	_still = _still + dt if h.speed < 0.2 else 0.0
	if _wet_near:
		var m := Vector2i(floori(h.p.x / CELL), floori(h.p.z / CELL))
		if _queue.is_empty() and (m != _mid or fposmod(_clock, 4.0) < dt):
			_mid = m
			for i in range(-4, 5):
				for j in range(-4, 5):
					var c := m + Vector2i(i, j)
					var d := Vector2((c.x + 0.5) * CELL - h.p.x, (c.y + 0.5) * CELL - h.p.z).length()
					if d < FAR and d > 4.0: _queue.append(c)
			_queue.shuffle()
		if _queue: _look_in(_queue.pop_back())
		_rises(dt, h)
	var shy := _shy(h)
	for i in range(all.size() - 1, -1, -1):
		var o := all[i]
		if o.st != "led": _lives(o, dt, h, shy)
		_moves(o, dt)
		var d := Vector2(h.p.x - o.p.x, h.p.z - o.p.y).length()
		if o.goes or d > FAR + 4.0 or not _wet_near and o.st != "led": o.grow -= dt * 0.8
		else: o.grow = minf(1.0, o.grow + dt * 0.9)
		if o.grow <= 0.0 and (o.goes or d > FAR + 4.0 or not _wet_near): all.remove_at(i)
	it._send()

static func _any_water(p: Vector3) -> bool:
	for r: float in [7.0, 15.0, 24.0]:
		for i in 6:
			var a := i / 6.0 * TAU + r
			var x := p.x + sin(a) * r
			var z := p.z + cos(a) * r
			if wet(x, z, 0.4) and absf(Waves.level(x, z) - p.y) < 9.0: return true
	return false

## How near he may come to them just now.
static func _shy(h: Hero) -> float:
	var k := SHY
	if Fish.sits() or _still > 5.0: k *= 0.25
	elif Main.it.hands.sneak_on: k *= 0.45
	elif h.speed > Hero.RUNS: k *= 1.5
	elif h.speed < 0.3: k *= 0.55
	if h.wet > 0.25 and h.speed > 0.3: k *= 1.5
	return k * (0.8 if h.p.y > 0.8 else 1.0)

static func _lives(o: One, dt: float, h: Hero, shy: float) -> void:
	var him := Vector2(h.p.x, h.p.z)
	var d := o.p.distance_to(him)
	o.t -= dt
	if o.st != "flee" and d < shy * (0.8 + 0.4 * o.own): scare(o, him)
	match o.st:
		"stand":
			o.fast = 0.05
			if o.lead and is_instance_valid(o.lead) and o.lead.st == "flee": scare(o, him)
			elif o.lead: _beside(o)
			elif o.t < 0.0:
				if randf() < 0.35:      # it only turns where it stands
					o.to = o.p + Vector2.from_angle(randf() * TAU) * 0.5
					o.fast = 0.12
					o.t = 0.8 + randf() * 3.0
				else:
					var to := o.home + Vector2.from_angle(randf() * TAU) * (0.6 + randf() * 2.4)
					if wet(to.x, to.y):
						o.to = to
						o.st = "glide"
						o.fast = randf_range(0.22, 0.75) if randf() < 0.85 else 1.6      # and now and then a dart
						o.t = 5.0
						if o.kind not in FLAT: o.deep_to = _depth_for(o)
					else: o.t = 0.3
		"glide":
			if o.lead: _beside(o)
			elif o.p.distance_to(o.to) < 0.25 + o.long * 0.4 or o.t < 0.0:
				o.st = "stand"
				o.t = 1.0 + randf() * randf() * 9.0
				o.to = o.p + Vector2(sin(o.yaw), cos(o.yaw)) * 0.6
		"flee":
			o.fast = maxf(0.6, o.fast - dt * 1.6)
			if o.t < 0.0 or o.p.distance_to(o.to) < 0.6: o.goes = true

## With the one that leads: a little behind and beside, and never quite there.
static func _beside(o: One) -> void:
	var l := o.lead
	if l.grow <= 0.0 or l.st == "led":
		o.lead = null
		o.home = o.p
		o.st = "stand"
		return
	var a := Vector2(cos(l.yaw), -sin(l.yaw))
	var b := Vector2(sin(l.yaw), cos(l.yaw))
	o.off += Vector2(sin(_clock * 0.7 + o.own * 40.0), cos(_clock * 0.53 + o.own * 70.0)) * 0.004
	o.to = l.p + a * o.off.x + b * (o.off.y + 0.5)
	o.fast = clampf(l.v + (o.p.distance_to(o.to) - 0.5) * 0.9, 0.05, 1.8)
	o.deep_to = l.deep_to + 0.08 * sin(o.own * 30.0)

static func scare(o: One, from: Vector2) -> void:
	if o.st in ["flee", "led"]: return
	o.st = "flee"
	var a := (o.p - from).normalized().rotated(randf_range(-0.6, 0.6))
	for w: float in [0.0, 0.7, -0.7, 1.4, -1.4]:
		o.to = o.p + a.rotated(w) * 9.0
		if wet(o.to.x, o.to.y): break
	o.fast = randf_range(2.4, 3.6)
	o.v = maxf(o.v, 1.6)
	o.turns = 9.0
	o.deep_to = minf(o.ground - 0.1, o.deep + 0.9)
	o.t = 1.4 + randf()
	o.wake = 0.9
	_empty[o.cell] = _clock + randf_range(9.0, 16.0) + randf() * 14.0      # and comes back, sooner than he thinks
	if o.lead == null:
		Bits.it.ring(o.p.x, o.p.y, 0.5 + o.long, 0.8, 1.0)
		if randf() < 0.7: Snd.at("drip", Vector3(o.p.x, 0, o.p.y), 0.6, randf_range(0.8, 1.1))

## It swims: toward `to`, at `fast`, turning as quickly as such a body can; the bend of it shows the turn before it is made.
static func _moves(o: One, dt: float) -> void:
	if o.held:
		o._look -= dt
		if o._look < 0.0:
			o._look = 0.2
			_ground(o)
		o.ph += (3.5 + 6.5 * minf(o.v, 3.5) / sqrt(maxf(0.2, o.long))) * dt
		o.beat = lerpf(o.beat, clampf(0.45 + o.v * 0.4, 0.4, 1.35), 1.0 - exp(-8.0 * dt))
		o.deep = lerpf(o.deep, minf(o.deep_to, maxf(0.05, o.ground - 0.04)), 1.0 - exp(-3.5 * dt))
		return
	var d := o.to - o.p
	var far := d.length()
	var turn := wrapf(atan2(d.x, d.y) - o.yaw, -PI, PI) if far > 0.05 else 0.0
	var by := clampf(turn * 3.2, -o.turns, o.turns) * dt * clampf(0.25 + o.v * 1.2 + o.fast, 0.2, 1.0)
	o.yaw += by
	o.bend = lerpf(o.bend, clampf(turn, -1.0, 1.0) * 0.55, 1.0 - exp(-7.0 * dt))
	o.v = lerpf(o.v, o.fast * maxf(0.2, cos(turn)) * smoothstep(0.0, 0.5, far + 0.1), 1.0 - exp(-(5.0 if o.fast > o.v else 1.7) * dt))
	var to := o.p + Vector2(sin(o.yaw), cos(o.yaw)) * o.v * dt
	o._look -= dt
	if o._look < 0.0:
		o._look = 0.25
		o.p = to
		_ground(o)
		if o.st != "led" and o.ground < 0.35: o.to = o.home      # too shallow: round
	else: o.p = to
	o.ph += (2.2 + 7.0 * minf(o.v, 3.5) / sqrt(maxf(0.2, o.long))) * dt
	o.beat = lerpf(o.beat, clampf(0.22 + o.v * 0.75, 0.2, 1.25), 1.0 - exp(-6.0 * dt))
	o.deep = lerpf(o.deep, minf(o.deep_to, maxf(0.1, o.ground - 0.04)), 1.0 - exp(-1.6 * dt))
	o.wake = lerpf(o.wake, clampf((o.v - 0.5) * 0.7, 0.0, 1.0) * (1.0 - smoothstep(0.30, 0.75, o.deep)), 1.0 - exp(-3.0 * dt))

## Rings where one takes a fly, and at the good hours one here and one there.
static func _rises(dt: float, h: Hero) -> void:
	_rise -= dt
	if _rise > 0.0: return
	var N := Sky3.now
	_rise = randf_range(1.4, 4.5) if Fishes.good(Play.S.day.t) else randf_range(7.0, 18.0)
	if N.get("rain", 0.0) > 0.25 or N.get("wind", 1.0) > 1.6 or Sky3.season == "winter": return
	var at := Vector2.INF
	if all and randf() < 0.55:
		var o: One = all.pick_random()
		if o.st in ["stand", "glide"] and o.kind not in FLAT and o.deep < 0.6: at = o.p
	if at == Vector2.INF:
		var a: float = Main.it.view.yaw + randf_range(-0.9, 0.9)
		var r := 7.0 + randf() * 19.0
		at = Vector2(h.p.x + sin(a) * r, h.p.z + cos(a) * r)
		if not wet(at.x, at.y, 0.6): return
	Bits.it.ring(at.x, at.y, randf_range(0.35, 0.8), 0.85, randf_range(1.2, 2.0))
	if randf() < 0.5: Snd.at("drip", Vector3(at.x, Waves.level(at.x, at.y), at.y), 0.5, randf_range(0.85, 1.2))

func _send() -> void:
	var n := 0
	var eye: Vector3 = Main.it.view.cam.global_position
	for o in all:
		var g := smoothstep(0.0, 1.0, o.grow)
		if g <= 0.01: continue
		var y := (float(o.lake) if o.lake != null else 0.0)
		var still := -1.0 if o.lake != null else o.ground
		(_row(o.kind)).put([o.p.x, y - o.deep - (1.0 - g) * 1.6, o.p.y, o.long, o.yaw, 0.0, 0.0, o.ph, o.beat, o.bend, still, o.coast])
		if n < _marks.instance_count:
			var s := o.long / 0.60
			var c := cos(o.yaw)
			var q := sin(o.yaw)
			var dark := g * o.dark * (1.0 - 0.75 * smoothstep(0.35, 1.3, o.deep))
			# its nose at .55 of the card
			var mid := o.p - Vector2(q, c) * s * 0.05
			# laid where one sees the body through the water's face, not over it: else there were two of them
			var up := maxf(0.6, eye.y - y)
			mid += (Vector2(eye.x, eye.z) - mid) * minf(0.5, maxf(0.0, o.deep) / (up + o.deep))
			_marks.set_instance_transform(n, Transform3D(Basis(Vector3(c, 0, -q) * s, Vector3.UP, Vector3(q, 0, c) * s), Vector3(mid.x, y, mid.y)))
			_marks.set_instance_custom_data(n, Color(dark, still, o.coast, minf(o.wake, 1.0) * g))
			_marks.set_instance_color(n, Color(fposmod(o.ph / TAU, 1.0), clampf(FishShape.along(FishShape.KIND[o.kind].wide, 0.4) * 8.0, 0.0, 1.0), clampf(0.5 + o.bend * 0.5, 0.0, 1.0), clampf(o.deep * 1.3, 0.12, 1.0)))
			n += 1
			if o.held and n < _marks.instance_count - 1:      # the one on the line: its wake as large as it must be to be read from the shore, and its flank as it turns
				var S := maxf(s * 1.25, 2.0)
				var at := mid + Vector2(q, c) * (s * 0.60 - S * 0.55)
				_marks.set_instance_transform(n, Transform3D(Basis(Vector3(c, 0, -q) * S, Vector3.UP, Vector3(q, 0, c) * S), Vector3(at.x, y + 0.004, at.y)))
				_marks.set_instance_custom_data(n, Color(-1.0, still, o.coast, o.wake * g))
				_marks.set_instance_color(n, Color(0.0, 0.5, 0.5, 0.5))
				_marks.set_instance_transform(n + 1, Transform3D(Basis(Vector3(c, 0, -q) * s * 1.12, Vector3.UP, Vector3(q, 0, c) * s * 1.12), Vector3(mid.x, y + 0.008, mid.y)))
				_marks.set_instance_custom_data(n + 1, Color(2.0 + o.flash * g, still, o.coast, 0.0))
				_marks.set_instance_color(n + 1, _marks.get_instance_color(n - 1))
				n += 2
	for k: String in _rows: (_rows[k] as Wild.Row).send()
	_marks.visible_instance_count = n
	_mi.visible = n > 0

## The nearest to a spot that would take a hook there, or null.
static func nearest(x: float, z: float, r: float, kinds: Dictionary = {}) -> One:
	var best: One = null
	var m := r
	for o in all:
		if o.st in ["flee", "led"] or o.goes or kinds and not kinds.has(o.kind): continue
		var d := o.p.distance_to(Vector2(x, z))
		if d < m:
			m = d
			best = o
	return best

# ---------------------------------------------------------------- for others: where one can fish

## A place to fish at near (x, z), for whoever lives there: {x, z, yaw, y, sits, to: the spot on the water}. Kept for the day; {} if there is no water within r. A jetty's end first, else the shore where it is deep enough a cast out.
static func stands_at(x: float, z: float, r := 40.0, n := 0) -> Dictionary:
	for p: Dictionary in Village.places:
		if not p.get("pier") or Vector2(p.pier.x - x, p.pier.z - z).length() > r + 30.0: continue
		var way := Vector2(p.pier.dx, p.pier.dz)
		var aside := Vector2(way.y, -way.x)
		# at the end with the legs over it, then along its sides
		var at := Vector2(p.pier.x, p.pier.z) - way * (0.35 if n % 3 == 0 else 2.2 * (n % 3)) + aside * (0.0 if n % 3 == 0 else 0.55 if n % 2 else -0.55)
		var out := way if n % 3 == 0 else aside * (1.0 if n % 2 else -1.0)
		var edge := at      # a quay's jetty is broader and goes on farther than a village's: he sat in the middle of it, his legs down through the planks
		for i in 80:
			var q := edge + out * 0.1
			if Things.slab_at(q.x, q.y, 3.0) < 0.2: break
			edge = q
		if edge.distance_to(at) > 0.8: at = edge - out * 0.35
		var to := at + out * 7.0
		if wet(to.x, to.y, 0.35): return {"x": at.x, "z": at.y, "yaw": atan2(out.x, out.y), "sits": true, "edge": true, "to": to}
	for i in 40:
		var a := fposmod(i * 2.39996 + n * 1.3, TAU)
		var d := r * sqrt((i + 0.5) / 40.0)
		var s := Vector2(x + sin(a) * d, z + cos(a) * d)
		if Land.fresh(s.x, s.y) != null or Land.height(s.x, s.y) < 0.25 or Land.height(s.x, s.y) > 12.0: continue
		for j in 8:
			var b := Vector2.from_angle(j / 8.0 * TAU)
			var to := s + b * 7.5
			if wet(to.x, to.y, 0.6) and wet(s.x + b.x * 4.0, s.y + b.y * 4.0, 0.2) and absf(Waves.level(to.x, to.y) - Land.height(s.x, s.y)) < 1.6 and Wild._open(s.x, s.y, 0.5):
				return {"x": s.x, "z": s.y, "yaw": atan2(b.x, b.y), "sits": n % 2 == 0, "edge": false, "to": to}
	return {}
