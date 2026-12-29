class_name CaveVermin
extends RefCounted
## What runs from his light in the cave (Robin, 2026-12-29: "There should be some small spider etc in the caves to give it more life"): spiders and centipedes that sit on the walls and the floor until
## he is near, and then go their own ways over the rock into its cracks; spiders that let themselves down on a thread over the way and climb up again; bats that sleep in threes and fours and one or
## two that flit by over his head. A little creepy and quite harmless: nothing of it can be struck, taken or killed. Where they sit and the lines they run along are laid by
## tools/world/cave_lay.js on the rock itself. Made and moved by src/cave_small.gd. The numbers are mine.

const SEEN := 7.5            ## so near he must be for them to sit there
const FLEE := 4.3            ## and so near for them to run: with a light; without one they mind him first at
const FELT := 1.6
const AGAIN := 45.0          ## seconds he must have been away before they sit there anew
const STEP := 0.09           ## metres between two points of a line
const LOOKS := {"spider": ["HIP .022", "STEP .012", "PACE 34.", "INK .3", "SHINE .30"], "centipede": ["HIP .009", "STEP .006", "PACE 40.", "INK .3", "SHINE .5"]}
const COUNT := {"spider": 36, "centipede": 6}
const SPEED := {"spider": [0.75, 1.25], "centipede": [0.45, 0.65]}
const SIZE := {"spider": [1.7, 2.6], "centipede": [1.7, 2.4]}      ## the eye is six metres behind him: at their own size they were not seen (Robin did not notice them)
const BIG := 5               ## in every so manyeth place one of the spiders is a big one
const HUGE := 3.9
const THREADS := 3
const FLITS := 3
const FLIT := [6.0, 16.0]    ## seconds between two that flit by

class Runner:
	var on := false
	var P: PackedVector3Array
	var N: PackedVector3Array
	var t := 0.0             ## how far along its line, in points
	var wait := 0.0
	var speed := 1.0
	var size := 1.0
	var rest := 0.0          ## until it runs on

class Place:
	var k := ""
	var at := Vector3.ZERO
	var t: Array
	var out := false         ## they sit there, or have run
	var gone := 99.0         ## how long he has been away
	var who: Array[Runner] = []
	var fled := false

class Hanger:
	var at := Vector3.ZERO
	var floor_ := 0.0
	var down := 0.0          ## metres of thread
	var turn := 0.0

class Flit:
	var on := false
	var s := 0.0             ## where along the way
	var to := 0.0
	var side := 0.0
	var own := 0.0

var small: CaveSmall
var _mm := {}
var _run := {"spider": [] as Array[Runner], "centipede": [] as Array[Runner]}
var _places: Array[Place] = []
var _hangers: Array[Hanger] = []
var _threads: Array[MeshInstance3D] = []
var _flits: Array[Flit] = []
var _next := 5.0
var _wings: MultiMesh
var _way: PackedVector3Array             ## a point each metre of the way, as high as a bat flies there; far below where it is too low
var _rnd := RandomNumberGenerator.new()

func make(room: Node3D, what: Dictionary, by: CaveSmall) -> void:
	small = by
	_rnd.seed = 71
	for k: String in COUNT:
		_mm[k] = _many(room, "cave_" + k, COUNT[k] + (THREADS if k == "spider" else 0), LOOKS[k])
		for i in COUNT[k]: _run[k].append(Runner.new())
	for c: Dictionary in what.get("crawl", []):
		var p := Place.new()
		p.k = "centipede" if c.k else "spider"
		p.at = c.at
		p.t = c.t
		_places.append(p)
	for q: Array in what.get("threads", []):
		var h := Hanger.new()
		h.at = Vector3(q[0], q[1], q[2])
		h.floor_ = q[3]
		_hangers.append(h)
	var line := StandardMaterial3D.new()
	line.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	line.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	line.albedo_color = Color(0.30, 0.27, 0.23, 0.55)
	var hair := CylinderMesh.new()
	hair.top_radius = 0.0016
	hair.bottom_radius = 0.0016
	hair.height = 1.0
	hair.radial_segments = 4
	hair.rings = 0
	for i in THREADS:
		var m := MeshInstance3D.new()
		m.mesh = hair
		m.material_override = line
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.layers = Cave.ELSEWHERE
		m.visible = false
		room.add_child(m)
		_threads.append(m)
	_hang(room, what.get("hung", []))
	_fly(room, what)

func _many(room: Node3D, shape: String, n: int, look: Array) -> MultiMesh:
	var M := MultiMesh.new()
	M.transform_format = MultiMesh.TRANSFORM_3D
	M.use_custom_data = true
	M.mesh = Data.mesh(shape, 0)
	M.instance_count = n
	M.custom_aabb = AABB(Vector3(-60, -50, -20), Vector3(150, 80, 170))
	for i in n:
		M.set_instance_transform(i, AWAY)
		M.set_instance_custom_data(i, Color(0, _rnd.randf(), 0, 0))
	var m := Data.shader("cave_crawl", "", look)
	small.mats.append(m)
	_show(room, M, m)
	return M

const AWAY := Transform3D(Basis(Vector3(0.0001, 0, 0), Vector3(0, 0.0001, 0), Vector3(0, 0, 0.0001)), Vector3(0, -30, 0))

func _show(room: Node3D, M: MultiMesh, m: Material) -> void:
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = M
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.layers = Cave.ELSEWHERE
	room.add_child(mi)

func _place(k: String, i: int, t: Transform3D, go: float) -> void:
	var M: MultiMesh = _mm[k]
	M.set_instance_transform(i, t)
	var c := M.get_instance_custom_data(i)
	if c.r != go: M.set_instance_custom_data(i, Color(go, c.g, 0, 0))

# ---------------------------------------------------------------- over the rock

func _places_near(dt: float, at: Vector3, light: bool) -> void:
	for p in _places:
		var d := p.at.distance_to(at + Vector3.UP)
		if d > SEEN:
			if p.out:
				p.gone += dt
				if p.gone > AGAIN or not p.fled and d > SEEN + 3.0:
					for r in p.who: r.on = false
					p.who = []
					p.out = false
			continue
		p.gone = 0.0
		if not p.out:
			p.out = true
			p.fled = false
			p.who = []
			for t: Array in p.t:
				var r := _free(p.k)
				if r == null: break
				r.on = true
				r.P = t[0]
				r.N = t[1]
				r.t = 0.0
				r.wait = -1.0
				r.rest = _rnd.randf() * 1.5
				r.speed = _rnd.randf_range(SPEED[p.k][0], SPEED[p.k][1])
				r.size = _rnd.randf_range(SIZE[p.k][0], SIZE[p.k][1])
				if p.k == "spider" and p.who.is_empty() and _places.find(p) % BIG == 2: r.size = HUGE
				p.who.append(r)
		if not p.fled and d < (FLEE if light else FELT):
			p.fled = true
			for r in p.who:
				r.wait = _rnd.randf() * 0.9 + 0.05
				r.rest = 0.0
			if p.who: Snd.at(Fight._either("skitter", "rat_run"), Cave.AT + p.at, 0.5 if p.k == "spider" else 0.35, 1.0 if Fight._either("skitter", "") else 1.7)

func _free(k: String) -> Runner:
	for r: Runner in _run[k]: if not r.on: return r
	return null

func _runs(dt: float) -> void:
	for k: String in _run:
		for i in _run[k].size():
			var r: Runner = _run[k][i]
			if not r.on:
				if r.speed != 0.0:
					_mm[k].set_instance_transform(i, AWAY)
					r.speed = 0.0
				continue
			var go := 0.0
			if r.wait < 0.0:             # nobody near yet: a few steps now and then, and it sits again
				r.rest -= dt
				if r.rest < 0.0 and r.t < 7.0:
					go = 0.6
					r.t += 0.45 * r.speed * dt / STEP
					if r.rest < -0.25: r.rest = 0.5 + _rnd.randf() * 2.6
			if r.wait >= 0.0:
				r.wait -= dt
				if r.wait <= 0.0:
					r.wait = 0.0
					if r.rest > 0.0: r.rest -= dt
					else:
						go = 1.0
						r.t += r.speed * dt / STEP
						if k == "spider" and _rnd.randf() < dt * 0.9: r.rest = 0.15 + _rnd.randf() * 0.35      # it stops short, and is off again
			var last := r.P.size() - 1
			if r.t >= last:
				r.on = false
				continue
			var j := int(r.t)
			var f := r.t - j
			var n := r.N[j].lerp(r.N[j + 1], f).normalized()
			var way := r.P[mini(j + 2, last)] - r.P[maxi(j - 1, 0)]
			way = (way - n * way.dot(n)).normalized()
			var s := r.size * clampf((last - r.t) * 0.7, 0.05, 1.0)      # into a crack
			_place(k, i, Transform3D(Basis(n.cross(way).normalized() * s, n * s, way * s), r.P[j].lerp(r.P[j + 1], f) + n * 0.003), go)

# ---------------------------------------------------------------- on a thread

func _spin(dt: float, at: Vector3, light: bool) -> void:
	var n := 0
	for h in _hangers:
		var d := Vector2(h.at.x - at.x, h.at.z - at.z).length()
		if d > 12.0 and h.down <= 0.0: continue
		var least := h.at.y - h.floor_ - 1.75      # as low as his brow
		var to := least if d < 7.5 and d > 1.7 and light else 0.0
		h.down = move_toward(h.down, to, dt * (0.65 if to > h.down else 1.5))
		if h.down <= 0.0 or n >= THREADS: continue
		h.turn += dt * 0.5
		var i := n
		n += 1
		var p := h.at + Vector3.DOWN * h.down + Vector3(sin(h.turn * 1.3) * 0.02, 0, cos(h.turn * 1.1) * 0.02) * h.down
		var up := Vector3(sin(h.turn), 0, cos(h.turn))
		var way := Vector3.DOWN if to >= h.down else Vector3.UP
		_place("spider", COUNT.spider + i, Transform3D(Basis(up.cross(way), up, way).scaled(Vector3.ONE * 2.6), p), 0.0 if h.down == to else 0.5)
		_threads[i].visible = true
		var line := h.at - p
		var side := line.cross(Vector3.BACK).normalized()
		_threads[i].transform = Transform3D(Basis(side, line, side.cross(line).normalized()), (h.at + p) / 2.0)
	for i in range(n, THREADS):
		if not _threads[i].visible: continue
		_threads[i].visible = false
		_mm.spider.set_instance_transform(COUNT.spider + i, AWAY)

# ---------------------------------------------------------------- bats

func _hang(room: Node3D, L: Array) -> void:
	if L.is_empty(): return
	var M := _many(room, "cave_roost", L.size(), ["SHIVER", "INK .5"])
	for i in L.size():
		var s := 1.0 + 0.4 * fposmod(i * 0.618, 1.0)
		M.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(0, i * 2.4, 0)).scaled(Vector3.ONE * s), Vector3(L[i][0], L[i][1] - 0.004, L[i][2])))

func _fly(room: Node3D, what: Dictionary) -> void:
	for i in FLITS: _flits.append(Flit.new())
	_wings = MultiMesh.new()
	_wings.transform_format = MultiMesh.TRANSFORM_3D
	_wings.mesh = small.life.bats.mesh
	_wings.instance_count = FLITS
	_wings.custom_aabb = AABB(Vector3(-60, -50, -20), Vector3(150, 80, 170))
	for i in FLITS: _wings.set_instance_transform(i, AWAY)
	_show(room, _wings, small.life._bat)
	var P: Array = what.path
	for i in range(1, P.size()):
		var a := Vector2(P[i - 1][0], P[i - 1][1])
		var b := Vector2(P[i][0], P[i][1])
		var l := a.distance_to(b)
		for k in int(l):
			var q := a.lerp(b, k / l)
			var y := CaveSmall._floor(q.x, q.y)
			var high := 1.4
			while high < 6.0 and not Cave.rock(Cave.AT.x + q.x, Cave.AT.y + y + high, Cave.AT.z + q.y): high += 0.3
			_way.append(Vector3(q.x, y + clampf(high * 0.66, 1.9, 3.6) if high > 2.9 else -99.0, q.y))

func _flitting(dt: float, at: Vector3, ahead: Vector2) -> void:
	_next -= dt
	if _next < 0.0:
		_next = _rnd.randf_range(FLIT[0], FLIT[1])
		_send(at, ahead)
	for i in FLITS:
		var f := _flits[i]
		if not f.on: continue
		f.s = move_toward(f.s, f.to, dt * 6.2)
		var p := _at(f, f.s)
		var d := _at(f, move_toward(f.s, f.to, 0.4)) - p
		if f.s == f.to or p.y < -90.0:
			f.on = false
			_wings.set_instance_transform(i, AWAY)
			continue
		_wings.set_instance_transform(i, Transform3D(Basis.looking_at(-d if d.length() > 0.01 and absf(d.y) < 0.95 * d.length() else Vector3.BACK, Vector3.UP).scaled(Vector3.ONE * (0.6 + 0.2 * f.own)), p))

func _at(f: Flit, s: float) -> Vector3:
	var j := clampi(int(s), 0, _way.size() - 2)
	var p := _way[j].lerp(_way[j + 1], s - j) if _way[j].y > -90.0 and _way[j + 1].y > -90.0 else Vector3(0, -99, 0)
	return p + Vector3(sin(s * 0.9 + f.own * 9.0) * 0.5 + f.side, 0.22 * sin(s * 1.7 + f.own * 5.0), cos(s * 0.8 + f.own * 7.0) * 0.5)

## One or two come out of the dark before him, over his head and away behind; or the other way.
func _send(at: Vector3, ahead: Vector2) -> void:
	var near := -1
	var m := 7.0
	for j in _way.size():
		var d := Vector2(_way[j].x - at.x, _way[j].z - at.z).length()
		if d < m and _way[j].y > -90.0:
			m = d
			near = j
	if near < 1 or near >= _way.size() - 1 or at.y < -20.0: return
	var on := Vector2(_way[near + 1].x - _way[near - 1].x, _way[near + 1].z - _way[near - 1].z).dot(ahead) > 0.0
	var from := near
	var to := near
	while from < _way.size() - 1 and from - near < 15 and _way[from + 1].y > -90.0: from += 1
	while to > 0 and near - to < 15 and _way[to - 1].y > -90.0: to -= 1
	if on == (_rnd.randf() < 0.25):
		var q := from
		from = to
		to = q
	if absi(from - near) < 4 or absi(from - to) < 9: return
	var left := 1 + int(_rnd.randf() < 0.45)
	for f in _flits:
		if f.on or left <= 0: continue
		left -= 1
		f.on = true
		f.own = _rnd.randf()
		f.s = from + (2.5 * left if from < to else -2.5 * left) * -1.0
		f.s = clampf(f.s, minf(from, to), maxf(from, to))
		f.to = to
		f.side = _rnd.randf_range(-0.5, 0.5)
	Snd.at(Fight._either("bat_flit", "bats_burst"), at + Cave.AT + Vector3(ahead.x * 3.0, 2.0, ahead.y * 3.0), 1.0 if Fight._either("bat_flit", "") else 0.12, 1.0 if Fight._either("bat_flit", "") else 1.4)

# ---------------------------------------------------------------- each frame

func tick(dt: float, at: Vector3, ahead: Vector2, light: bool) -> void:
	_places_near(dt, at, light)
	_runs(dt)
	_spin(dt, at, light)
	_flitting(dt, at, ahead)

func quiet() -> void:
	for p in _places:
		p.out = false
		p.who = []
		p.gone = 99.0
	for k: String in _run: for r: Runner in _run[k]: r.on = false
	for h in _hangers: h.down = 0.0
	for i in FLITS:
		_flits[i].on = false
		_wings.set_instance_transform(i, AWAY)
	_next = 5.0
	_runs(0.0)
	_spin(0.0, Vector3(0, -500, 0), false)
