class_name Floes
extends RefCounted
## Drift ice (docs/state/north.md): loose plates of ice with snow on them, laid by tools/world/north_lay.py where the sea is sheltered. They ride the very swell that is drawn, go round a little on their own,
## and give way to a hull that comes: nothing stops a ship there and nothing hurts her (every number is mine). He can climb up on one, and it dips under him.

const R := [0.0, 1.9, 3.4, 0.9]          ## how far each kind reaches
const THICK := [0.0, 0.31, 0.40, 0.25]   ## and how far it stands out of the water
const FAR := 420.0                       ## not drawn beyond it
const NEAR := 80.0                       ## within it one moves every frame, beyond it the more seldom the further off it is: never so much at once that one sees it (a fifth of a pixel)

class Floe:
	var n: MeshInstance3D
	var home: Vector2
	var at: Vector2
	var off := Vector2.ZERO              ## so far a hull has shoved it
	var go := Vector2.ZERO               ## and how fast it still goes
	var yaw := 0.0
	var turn := 0.0
	var r := 1.0
	var name := ""
	var i := 0
	var due := 0.0
	var every := 0.25
	var sunk := 0.0
	var tilt := Vector2.ZERO
	var ride: Tops.Stone = null

static var list: Array[Floe] = []
static var _t := 0.0
static var _knock := 0.0

static func start(under: Node) -> void:
	list = []
	_t = 0.0
	for q: Array in Waters.it.get("floes", []):
		var f := Floe.new()
		f.name = "cold_floe_%d" % int(q[2])
		f.n = (Main.it.things as Things).one(f.name)
		f.n.visibility_range_end = FAR
		f.n.visibility_range_end_margin = 30.0
		f.n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		f.home = Vector2(q[0], q[1])
		f.yaw = q[3]
		f.r = R[int(q[2])] * float(q[4])
		f.n.scale = Vector3.ONE * float(q[4])
		f.i = list.size()
		f.due = f.i * 0.01
		under.add_child(f.n)
		list.append(f)
		_float(f, 1.0)

static func tick(dt: float) -> void:
	if list.is_empty(): return
	_t += dt
	_knock -= dt
	var h: Hero = Main.it.hero
	var p := Vector2(h.p.x, h.p.z)
	var hulls := []
	for c in Ship.all: if c.v * c.v + c.u * c.u > 0.02 or c == Ship.b: hulls.append(c)
	if Boat.b: hulls.append(Boat.b)
	var pull := Vector2(h.v.x, h.v.z) if h.swim and not Hull.leaping() and not Play.S.aboard else Vector2.ZERO
	for f in list:
		var d := f.at.distance_to(p)
		if pull.length() > 0.6 and d < f.r + 0.75 and pull.normalized().dot((f.at - p).normalized()) > 0.6:
			if f.r > 1.4: _up(f, h, p)
			else: f.go = f.go.lerp(pull * 0.5, 1.0 - exp(-3.0 * dt))      # a small one he pushes before him
			pull = Vector2.ZERO
		f.due -= dt
		if d > NEAR and f.due > 0.0: continue
		var gone := dt if d <= NEAR else minf(f.every - f.due, 0.5)
		f.every = clampf(d * 0.0006, 0.0, 0.25)
		f.due = f.every
		if d > FAR + 40.0: continue
		for b: Hull in hulls: _give(f, b, d)
		f.off += f.go * gone
		f.go *= exp(-0.8 * gone)
		f.off *= exp(-0.02 * gone)
		_float(f, gone)
		if d < 14.0 and f.ride == null: f.ride = Tops.ride(f.name, f.n)
		elif d > 18.0 and f.ride != null:
			Tops.leave(f.ride)
			f.ride = null

## Whether there is ice under him: the water carries home whoever is further out than one swims, but not him who stands on a floe.
static func holds(x: float, z: float, y: float) -> bool:
	if y < -0.6: return false
	for f in list: if f.ride != null and Vector2(x, z).distance_to(f.at) < f.r + 0.3: return true
	return false

## He swims up to it and hauls himself out.
static func _up(f: Floe, h: Hero, p: Vector2) -> void:
	var from := (p - f.at).normalized() * f.r * 0.45
	Hull.over(func() -> Vector3: return Vector3(f.at.x + from.x, f.n.position.y + _top(f, f.at + from), f.at.y + from.y), atan2(-from.x, -from.y), func() -> void:
		h.fixed = null
		h.p = Hull.last
		h.drawn = h.p.y
		h.v = Vector3.ZERO
		h.swim = false
		h.ground = true)

static func _top(f: Floe, q: Vector2) -> float:
	var y := f.ride.high(q.x, q.y, f.ride.map.top) if f.ride else Tops.NONE
	return y - f.n.position.y if y > Tops.NONE else 0.3

## A hull that comes near shoves it aside, away from her middle line, and it turns as it goes.
static func _give(f: Floe, b: Hull, d: float) -> void:
	var to := f.at - Vector2(b.x, b.z)
	var ahead := Vector2(sin(b.yaw), cos(b.yaw))
	var across := Vector2(ahead.y, -ahead.x)
	var along := to.dot(ahead)
	var side := to.dot(across)
	var reach := b.K.half.x + f.r
	if absf(along) > reach + 0.4: return
	var wide := b.K.half.y * sqrt(maxf(0.0, 1.0 - pow(minf(absf(along) / reach, 1.0), 2.0))) + f.r + 0.12
	if absf(side) > wide: return
	var s := 1.0 if side >= 0.0 else -1.0
	var speed := Vector2(b.v, b.u).length()
	f.off += across * s * (wide - absf(side))
	f.go = across * s * (0.25 + speed * 0.30) + ahead * b.v * 0.12
	f.turn = clampf(f.turn - s * signf(along) * speed * 0.05, -0.4, 0.4)
	if speed > 0.8 and _knock < 0.0 and d < 40.0:
		_knock = 0.5 + randf() * 0.5
		Snd.at("thurs_ice", Vector3(f.at.x, 0.3, f.at.y), clampf(speed * 0.05, 0.08, 0.28), 0.75 + randf() * 0.3)

## Where it lies now: on the water, leaning as the water under it leans, and lower on the side he stands on.
static func _float(f: Floe, dt: float) -> void:
	var a := _t * 0.021 + f.i * 1.7
	f.at = f.home + f.off + Vector2(sin(a), cos(a * 0.83)) * (0.8 + 0.2 * (f.i % 4))
	f.turn *= exp(-0.5 * dt)
	f.yaw += (f.turn + 0.006 * sin(f.i * 2.3)) * dt
	var r := f.r * 0.7
	var e := Sea.level(f.at.x + r, f.at.y)
	var w := Sea.level(f.at.x - r, f.at.y)
	var s := Sea.level(f.at.x, f.at.y + r)
	var n := Sea.level(f.at.x, f.at.y - r)
	var h: Hero = Main.it.hero
	var on: bool = h != null and f.ride != null and Tops.under == f.ride and Vector2(h.p.x, h.p.z).distance_to(f.at) < f.r + 0.4
	var k := 1.0 - exp(-4.0 * dt)
	f.sunk = lerpf(f.sunk, 0.10 / (f.r * f.r) + 0.02 if on else 0.0, k)
	var lean := Vector2((e - w) / (2.0 * r), (s - n) / (2.0 * r))
	if on: lean -= (Vector2(h.p.x, h.p.z) - f.at) * 0.05 / (f.r * f.r)
	f.tilt = f.tilt.lerp(lean.limit_length(0.22), k)
	var up := Vector3(-f.tilt.x, 1.0, -f.tilt.y).normalized()
	var fore := Vector3(sin(f.yaw), 0, cos(f.yaw))
	fore = (fore - up * fore.dot(up)).normalized()
	f.n.transform = Transform3D(Basis(up.cross(fore), up, fore).scaled(Vector3.ONE * f.n.scale.x), Vector3(f.at.x, (e + w + s + n) * 0.25 - f.sunk, f.at.y))
