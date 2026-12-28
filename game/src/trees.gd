class_name Trees
extends Node3D
## Trees that are cut: the notch that grows, the shake, the fall on a hinge, and the lengths of trunk it becomes. The lengths are real bodies: they roll, lie on one another and float.

const TREE := {"pine": {"hp": 5.0, "wood": 11, "leaf": "needle", "bark": 0.27, "len": 1.9, "r": 0.14}, "birch": {"hp": 4.0, "wood": 9, "leaf": "leaf", "bark": 0.17, "len": 1.7, "r": 0.105}, "oak": {"hp": 7.0, "wood": 14, "leaf": "leaf", "bark": 0.27, "len": 1.5, "r": 0.16}}
const LONG := 6.4

class Stem:
	var sp: String
	var at: Vector3
	var hp: float
	var most: float
	var r: float
	var thing: Things.Thing
	var stump: Things.Thing
	var solid: Array
	var cut: MeshInstance3D
	var cut_a := 0.0
	var gone := false

static var it: Trees
var things: Things
var list: Array[Stem] = []
var cells := {}
var shakes := []
var falling := []
var logs: Array[RigidBody3D] = []
var ground: StaticBody3D
var standing := {}
var wood := 0
var him: Hero
var foes: Array = []

func start(info: Dictionary, t: Things) -> void:
	it = self
	things = t
	for d: Dictionary in info.trees:
		var o := Stem.new()
		o.sp = d.sp
		o.at = Vector3(d.x, d.y, d.z)
		o.most = TREE[d.sp].hp
		o.hp = o.most
		o.r = d.r
		o.thing = things.all[d.q[0]][int(d.q[1])]
		if d.get("stump"): o.stump = things.all[d.stump[0]][int(d.stump[1])]
		for q in Things.near(d.x, d.z):
			if Vector2(q[0] - d.x, q[1] - d.z).length() < 0.3: o.solid = q
		list.append(o)
		var k := Vector2i(floori(d.x / 8.0), floori(d.z / 8.0))
		if not cells.has(k): cells[k] = []
		cells[k].append(o)

func near(x: float, z: float) -> Array:
	var r := []
	var i := floori(x / 8.0)
	var j := floori(z / 8.0)
	for a in range(i - 1, i + 2):
		for b in range(j - 1, j + 2): r.append_array(cells.get(Vector2i(a, b), []))
	return r

## What his axe would strike: a tree, or a trunk on the ground. Gives {tree or log, x, z, r}.
func before(p: Vector3, yaw: float) -> Dictionary:
	var best := {}
	var m := 1e9
	var f := Vector2(sin(yaw), cos(yaw))
	for l in logs:
		if absf(l.global_position.x - p.x) > 5.0 or absf(l.global_position.z - p.z) > 5.0 or absf(l.global_position.y - p.y) > 1.6: continue
		var ax := l.global_basis.y
		var half: float = l.get_meta("len") * 0.45
		var c := l.global_position + ax * clampf((p - l.global_position).dot(ax), -half, half)
		var k: float = _score(Vector2(c.x - p.x, c.z - p.z), f, 0.2, 1.4)
		if k < m:
			m = k
			best = {"log": l, "x": c.x, "z": c.z, "r": 0.0}
	for o: Stem in near(p.x, p.z):
		if o.gone: continue
		var k: float = _score(Vector2(o.at.x - p.x, o.at.z - p.z), f, 0.4, 1.35)
		if k < m:
			m = k
			best = {"tree": o, "x": o.at.x, "z": o.at.z, "r": TREE[o.sp].bark}
	return best

func _score(d: Vector2, f: Vector2, r: float, reach: float) -> float:
	var l := maxf(0.01, d.length())
	var a := d.dot(f) / l
	if l - r > reach or a < 0.35 and l - r > 0.5: return 1e9
	return l - r - a * 1.1

## The axe lands. True when it bit.
func strike(o: Dictionary, axe: bool, k := 1.0) -> bool:
	var from := atan2(him.p.x - o.x, him.p.z - o.z)
	var s := Vector3(sin(from), 0, cos(from))
	var y: float = him.p.y + 0.95
	if o.has("log"):
		var l: RigidBody3D = o.log
		if not is_instance_valid(l): return false
		if not axe:
			Snd.say("thud", 0.5)
			return false
		var hp: float = l.get_meta("hp") - k
		l.set_meta("hp", hp)
		Snd.say("chop", 0.8, 1.1)
		Bits.burst("chip", Vector3(o.x, l.global_position.y + 0.2, o.z), 12, 0.0, 1.0, s)
		if hp <= 0.0:
			Snd.say("break", 0.7, 1.2)
			Bits.burst("chip", l.global_position + Vector3(0, 0.2, 0), 16, 1.2)
			var n: int = l.get_meta("wood")
			for i in n:
				var at: Vector3 = l.global_position + l.global_basis.y * ((i + 0.5) / n - 0.5) * l.get_meta("len") + Vector3(0, 0.15, 0)
				Bits.it.to_him("firewood", at, func(): wood += 1; Snd.say("lay", 0.35, 1.3), i * 0.07)
			logs.erase(l)
			l.queue_free()
		else:
			l.apply_impulse((-s * 2.0 + Vector3(0, 0.9, 0)) * l.mass * 0.6, Vector3(o.x, l.global_position.y, o.z) - l.global_position)
		return true
	var t: Stem = o.tree
	var T: Dictionary = TREE[t.sp]
	if not axe:
		Snd.say("block" if him.kind == "sword" else "thud", 0.5)
		_shake(t, 0.3, from)
		return false
	t.hp -= k
	_floor(t.at)
	Snd.say("chop")
	_shake(t, 1.0, from)
	Bits.burst("chip", Vector3(o.x, y, o.z) + s * T.bark, 14, 0.0, 1.0, s * 1.5)
	Bits.burst(T.leaf, t.at + Vector3(0, 4.2, 0), 8, 2.6)
	if not t.cut:
		t.cut_a = from
		t.cut = things.one("notch")
		add_child(t.cut)
	var n := minf(1.0, 1.0 - t.hp / t.most)
	var sc := 0.75 + 0.7 * n
	var R: float = T.bark
	var w := 0.125 * minf(sc, R * 5.8)
	var deep := maxf(0.3, (R - sqrt(maxf(0.0, R * R - w * w)) + 0.004) / 0.036)
	t.cut.transform = Transform3D(Basis(Vector3.UP, t.cut_a - PI / 2) * Basis.from_scale(Vector3(deep, sc, w / 0.125)), t.at + Vector3(sin(t.cut_a) * R, 0.92, cos(t.cut_a) * R))
	if t.hp <= 0.0: _fell(t)
	return true

func _shake(t: Stem, k: float, a: float) -> void:
	for s in shakes.duplicate():
		if s.g == t: shakes.erase(s)
	shakes.append({"g": t, "t": 0.0, "k": k, "a": a})

func _fell(t: Stem) -> void:
	var a := atan2(t.at.x - him.p.x, t.at.z - him.p.z) + (randf() - 0.5) * 0.4
	var gx: float = Land.height(t.at.x - 1.5, t.at.z) - Land.height(t.at.x + 1.5, t.at.z)
	var gz: float = Land.height(t.at.x, t.at.z - 1.5) - Land.height(t.at.x, t.at.z + 1.5)
	a = atan2(sin(a) + gx * 0.35, cos(a) + gz * 0.35)
	var m := things.one(t.thing.name)
	add_child(m)
	m.transform = t.thing.at
	m.set_instance_shader_parameter("tint", Vector4(t.thing.tint.r, t.thing.tint.g, t.thing.tint.b, 1))
	m.set_instance_shader_parameter("foot", Vector4(-0.46, TREE[t.sp].bark * 1.15, 0, 0))   # the roots stay in the ground, with the stump
	if t.cut:
		t.cut.queue_free()
		t.cut = null
	Snd.say("fall", 0.8, 0.9)
	t.gone = true
	things.show_thing(t.thing, false)
	if t.stump: things.show_thing(t.stump, true)
	if t.solid: t.solid[3] = t.at.y + 0.3   # what is left stands knee high
	var s: float = sin(a)
	var c: float = cos(a)
	var by: float = t.at.y + 0.35
	var end: float = 1.95
	for q in [[2.2, 0.16], [3.6, 0.35], [5.0, 0.80], [6.2, 0.75]]:
		end = minf(end, PI / 2 - atan2(maxf(Land.height(t.at.x + s * q[0], t.at.z + c * q[0]), Sea.level(t.at.x + s * q[0], t.at.z + c * q[0]) - 0.4) + q[1] - by, q[0]))
	falling.append({"g": t, "m": m, "a": a, "an": 0.05, "w": 0.10, "end": maxf(0.9, end), "hits": 0, "rest": 0.0, "base": 0.0, "by": by, "met": []})
	var b: CollisionShape3D = foot.get(Vector2(t.solid[0], t.solid[1])) if t.solid else null
	if b:   # only the stump is in the way of the trunk now
		b.shape.height = 0.8
		b.position.y = t.at.y - 0.1

var todo: Array[Vector2i] = []

## The ground and what stands on it, for the trunks to lie on: made round a tree from the first blow, a square a frame, so that nothing stops when it falls.
func _floor(at: Vector3) -> void:
	var k := Vector2i(floori(at.x / 32.0), floori(at.z / 32.0))
	for i in range(-1, 2):
		for j in range(-1, 2):
			var q := k + Vector2i(i, j)
			if not standing.has(q):
				standing[q] = true
				todo.append(q)

func _square(q: Vector2i) -> void:
	if not ground:
		ground = StaticBody3D.new()
		var f := PhysicsMaterial.new()
		f.friction = 0.9
		ground.physics_material_override = f
		add_child(ground)
	var n := 65
	var d := PackedFloat32Array()
	d.resize(n * n)
	for z in n:
		for x in n: d[z * n + x] = Land.height(q.x * 32.0 + x * 0.5, q.y * 32.0 + z * 0.5) * 2.0
	var h := HeightMapShape3D.new()
	h.map_width = n
	h.map_depth = n
	h.map_data = d
	var c := CollisionShape3D.new()
	c.shape = h
	c.scale = Vector3.ONE * 0.5
	c.position = Vector3(q.x * 32.0 + 16.0, 0, q.y * 32.0 + 16.0)
	ground.add_child(c)
	for s in Things.solids:
		if floori(s[0] / 32.0) != q.x or floori(s[1] / 32.0) != q.y: continue
		var y := CylinderShape3D.new()
		y.radius = s[2]
		var g := Land.height(s[0], s[1])
		y.height = clampf(s[3] - g, 0.2, 4.0) + 0.5
		var b := CollisionShape3D.new()
		b.shape = y
		b.position = Vector3(s[0], g - 0.5 + y.height / 2, s[1])
		ground.add_child(b)
		foot[Vector2(s[0], s[1])] = b

var foot := {}

func _crash(f: Dictionary, w: float) -> void:
	var g: Stem = f.g
	var k: float = minf(1.0, w / 2.0)
	Snd.say("thud", 1.6 * k, 0.65)
	Snd.say("break", 0.8 * k, 0.7)
	for i in 10:
		var d: float = 1.2 + i * 0.8
		var x: float = g.at.x + sin(f.a) * d
		var z: float = g.at.z + cos(f.a) * d
		var h: float = Land.height(x, z)
		var y: float = maxf(h, Sea.level(x, z))
		Bits.burst("dust", Vector3(x, y + 0.15, z), int(5 * k), 1.3, 1.5)
		if i > 2: Bits.burst(TREE[g.sp].leaf, Vector3(x, y + 0.7, z), int(9 * k), 2.6, 1.5)
		if h < -0.1: Bits.splash(x, z, 1.3 * k)

func _under(f: Dictionary, p: Vector3, tall: float, r: float) -> float:
	var g: Stem = f.g
	var dx: float = p.x - g.at.x
	var dz: float = p.z - g.at.z
	var d: float = dx * sin(f.a) + dz * cos(f.a)
	var q: float = dx * cos(f.a) - dz * sin(f.a)
	if d > 0.4 and d < LONG + 0.6 and absf(q) < r and f.by + cos(f.an) * d / maxf(0.05, sin(f.an)) < p.y + tall: return -1.0 if q < 0.0 else 1.0
	return 0.0

func _sweep(f: Dictionary) -> void:
	var g: Stem = f.g
	var s: float = sin(f.a)
	var c: float = cos(f.a)
	if not him in f.met and not him.down:
		var q: float = _under(f, him.p, 1.8, 0.75)
		if q != 0.0:
			f.met.append(him)
			him.shove = Vector3(c * q * 9.0, 0, -s * q * 9.0)
			Snd.say("hurt", 0.6)
			him.reel()
	for b in foes:
		if b.alive and not b in f.met and _under(f, b.p, 1.8, 0.9) != 0.0:
			f.met.append(b)
			b.hurt(45.0, b.p - Vector3(s, 0, c), 1.4)
	for o: Stem in near(g.at.x + s * 3.0, g.at.z + c * 3.0):
		if o.gone or o == g or o in f.met: continue
		var dx: float = o.at.x - g.at.x
		var dz: float = o.at.z - g.at.z
		var d: float = dx * s + dz * c
		var q: float = absf(dx * c - dz * s)
		if d > 0.8 and d < LONG and q < 1.7 and f.by + cos(f.an) * d / maxf(0.05, sin(f.an)) < o.at.y + 6.0:
			f.met.append(o)
			_shake(o, 2.6 - q * 0.8, f.a)
			Bits.burst(TREE[o.sp].leaf, o.at + Vector3(0, 3.6, 0), 16, 2.6)
			Snd.say("swish", 0.7, 0.6)
			f.w *= 0.72 + q * 0.12

func tick(dt: float) -> void:
	if todo.size(): _square(todo.pop_back())
	for s in shakes.duplicate():
		s.t += dt
		var t: Stem = s.g
		if s.t > 1.15 or t.gone:
			if not t.gone: things.move_thing(t.thing, t.thing.at)
			shakes.erase(s)
			continue
		var w: float = (sin(s.t * 52.0) * exp(-s.t * 16.0) * 0.010 + sin(s.t * 13.0) * exp(-s.t * 3.4) * 0.013) * s.k
		var B := Basis(Vector3(cos(s.a), 0, -sin(s.a)), w)
		things.move_thing(t.thing, Transform3D(B, t.at - B * t.at) * t.thing.at)
	for f in falling.duplicate(): _fall(f, dt)
	for l in logs.duplicate():
		if l.global_position.y < -40.0:
			logs.erase(l)
			l.queue_free()

func _fall(f: Dictionary, dt: float) -> void:
	var g: Stem = f.g
	var T: Dictionary = TREE[g.sp]
	var s: float = sin(f.a)
	var c: float = cos(f.a)
	var n := maxi(1, ceili(dt / 0.008))
	var h: float = dt / n
	for i in n:
		f.w += (2.15 * sin(f.an) - 0.10 * f.w * f.w) * h
		f.an += f.w * h
		if f.an > f.end:
			f.an = f.end
			if f.w > 0.25:
				f.hits += 1
				if f.hits < 3: _crash(f, f.w * (0.7 if f.hits > 1 else 1.0))
				f.w *= -0.24
			else: f.w = 0.0
	if f.hits:
		f.rest += dt
		f.base = minf(1.0, f.base + dt * 5.0)
	_sweep(f)
	var drop: float = f.by - (Land.height(g.at.x + s * 0.5, g.at.z + c * 0.5) + 0.16)
	var up: float = -drop * f.base * f.base * 0.55 + sin(PI * f.base) * 0.10
	var foot := Vector3(g.at.x, f.by, g.at.z)
	var now := foot + Vector3(s * 0.35 * f.base, up, c * 0.35 * f.base)
	var B := Basis(Vector3(c, 0, -s), f.an)
	f.m.transform = Transform3D(B, now - B * foot) * g.thing.at
	if f.an > 0.35 and not f.hits and randf() < dt * 30.0 * f.w:
		var d: float = 2.0 + randf() * 4.0
		Bits.burst(T.leaf, Vector3(g.at.x + s * d * sin(f.an), f.by + d * cos(f.an), g.at.z + c * d * sin(f.an)), 3, 2.0)
	if f.rest > 0.85:
		f.m.queue_free()
		falling.erase(f)
		var way := Vector3(s * sin(f.an), cos(f.an), c * sin(f.an))
		for k in 3:
			var d: float = 0.45 + (k + 0.5) * (T.len + 0.06)
			_log(g.sp, now + way * d + Vector3(0, 0.05, 0), way, T.len, T.r, T.wood / 3 + (1 if k < T.wood % 3 else 0), Vector3(c * (k - 1) * 0.35, 0.3, -s * (k - 1) * 0.35))
		Snd.say("break", 0.7, 1.1)
		for k in 6:
			var d: float = 2.0 + k * 0.9
			var x: float = g.at.x + s * d
			var z: float = g.at.z + c * d
			Bits.burst(T.leaf, Vector3(x, Land.height(x, z) + 0.7, z), 8, 2.4)

func _log(sp: String, at: Vector3, way: Vector3, l: float, r: float, w: int, v: Vector3) -> void:
	var b := RigidBody3D.new()
	b.mass = 30.0
	b.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	var cy := CylinderShape3D.new()
	cy.radius = r
	cy.height = l
	var cs := CollisionShape3D.new()
	cs.shape = cy
	b.add_child(cs)
	var m := things.one("trunk_" + sp, 0)
	var box := (m.mesh as ArrayMesh).get_aabb()
	var k: float = l / box.size.x   # the shape lies along x
	m.transform = Transform3D(Basis(Vector3.FORWARD, -PI / 2) * Basis.from_scale(Vector3(k, r * 2.0 / box.size.y, r * 2.0 / box.size.z)), Vector3.ZERO)
	m.position = m.basis * -box.get_center()
	b.add_child(m)
	b.linear_damp = 0.2
	b.angular_damp = 1.2
	b.continuous_cd = true
	var f := PhysicsMaterial.new()
	f.friction = 0.8
	f.bounce = 0.12
	b.physics_material_override = f
	b.set_meta("len", l)
	b.set_meta("hp", 2.0)
	b.set_meta("wood", w)
	b.set_meta("r", r)
	add_child(b)
	var y := way.normalized()
	var z := y.cross(Vector3.UP).normalized()
	b.global_transform = Transform3D(Basis(y.cross(z), y, z), at)
	b.reset_physics_interpolation()
	b.linear_velocity = v + Vector3(randf() - 0.5, 0, randf() - 0.5) * 0.5
	b.contact_monitor = true
	b.max_contacts_reported = 2
	b.body_entered.connect(func(_o):
		var sp2 := b.linear_velocity.length()
		if sp2 > 1.3:
			Snd.say("thud", minf(1.0, sp2 / 5.0), 0.9 + randf() * 0.3))
	logs.append(b)

func _physics_process(_dt: float) -> void:
	for l in logs:
		var p := l.global_position
		if p.y > 1.0 or Land.height(p.x, p.z) > 0.3: continue
		for e in [-0.4, 0.4]:   # wood floats: each end is lifted by what of it is under
			var q: Vector3 = l.global_basis.y * e * l.get_meta("len")
			var u := clampf((Sea.level(p.x + q.x, p.z + q.z) - (p.y + q.y - l.get_meta("r"))) / (2.0 * l.get_meta("r")), 0.0, 1.2)
			if u > 0.0: l.apply_force((Vector3(0, 9.8 * 1.55 * u, 0) - l.linear_velocity * Vector3(0.7, 2.2, 0.7)) * l.mass * 0.5, q)

## The top of a trunk under his foot: he steps up on it rather than wades through it.
func over(x: float, z: float, y: float) -> float:
	var m := -1e9
	for l in logs:
		var c := l.global_position
		if absf(c.x - x) > 1.6 or absf(c.z - z) > 1.6: continue
		var h: Vector3 = l.global_basis.y * l.get_meta("len") * 0.5
		var a := c - h
		var d := Vector2(h.x, h.z) * 2.0
		var t := clampf(Vector2(x - a.x, z - a.z).dot(d) / maxf(0.01, d.length_squared()), 0.0, 1.0)
		var r: float = l.get_meta("r")
		var k: float = Vector2(x - a.x, z - a.z).distance_to(d * t)
		if k < r + 0.2:
			var top := a.y + h.y * 2.0 * t - r + 2.0 * r * sqrt(1.0 - k * k / (r + 0.2) / (r + 0.2))
			if top < y + 0.5: m = maxf(m, top)
	return m
