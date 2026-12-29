class_name CaveVermin
extends RefCounted
## What creeps and hangs in the cave's tight places (Robin, 2026-12-29: "There should be some small spider etc in the caves to give it more life"; then: "Spiders seem to mostly run when crawling in the
## spaces, it looks a bit artifical when that happens (like its programmed). It should be more "lively" and random"): spiders and centipedes that live on the rock whether he comes or not, each with a nature
## of its own (src/crawler.gd). Most do not mind him; now and then one stops, one draws back, one is off, never two in the same moment and at most one that runs in some seconds; one lets itself down on its
## thread, and seldom one comes down upon him where he goes bent and walks over his arm. Beside them bats that sleep in threes and fours and one or two that flit by over his head. Quite harmless: nothing
## of it can be struck, taken or killed. Where they live is data/cave_ground.res (tools/export/cave_ground.gd). Made and moved by src/cave_small.gd. The numbers are mine.

const NEAR := 9.5            ## so near he must be for them to be there: farther than one sees anything so small by a torch
const FAR := 13.0            ## and so far for others to live there when he comes again
const LOOKS := {"spider": ["HIP .022", "STEP .0155", "FORE", "INK .3", "SHINE .30"], "centipede": ["HIP .009", "STEP .006", "BEND", "INK .3", "SHINE .5"]}
const COUNT := {"spider": 46, "centipede": 9}
const THREADS := 5
const TURNS := 1.1           ## seconds at the least between two that do something about him
const RUNS := 7.0            ## and between two that run
const OVER_HIM := [7.0, 60.0]      ## seconds he goes bent until one comes down upon him: at the least and at the most
const FLITS := 3
const FLIT := [6.0, 16.0]    ## seconds between two that flit by

## One over the way, on its thread before he comes or after, as it likes.
class Hanger:
	var at := Vector3.ZERO
	var floor_ := 0.0
	var down := 0.0          ## metres of thread
	var to := 0.0
	var v := 0.0             ## and how fast it goes
	var t := 0.0
	var turn := 0.0
	var step := 0.0
	var size := 2.4
	var shy := 0.0           ## so near he may come before it climbs; 0 it never does
	var there := false

class Flit:
	var on := false
	var s := 0.0             ## where along the way
	var to := 0.0
	var side := 0.0
	var own := 0.0

var small: CaveSmall
var _mm := {}
var _free := {"spider": [], "centipede": []}      ## numbers of the pool nobody has
var grounds: Array[Crawler.Ground] = []
var all: Array[Crawler] = []                      ## those that live now
var _look := 0                                    ## whose turn it is to look about for others
var _gate := 0.0
var _runs := 0.0
var _hangers: Array[Hanger] = []
var _threads: Array[MeshInstance3D] = []
var _used := 0
var _arm := {}                                    ## the one upon him: {t, side, size, v, step}
var _arm_in := 20.0
var _flits: Array[Flit] = []
var _next := 5.0
var _wings: MultiMesh
var _way: PackedVector3Array             ## a point each metre of the way, as high as a bat flies there; far below where it is too low
var _rnd := RandomNumberGenerator.new()

func make(room: Node3D, what: Dictionary, by: CaveSmall) -> void:
	small = by
	_rnd.seed = randi()                  # never the same twice; a test sets the seed of it all
	for k: String in COUNT:
		_mm[k] = _many(room, "cave_" + k, COUNT[k] + (THREADS + 1 if k == "spider" else 0), LOOKS[k])
		for i in COUNT[k]: _free[k].append(i)
	var f: String = Cave._file.get_base_dir() + "/cave_ground.res"
	if ResourceLoader.exists(f):
		for q: Dictionary in load(f).get_meta("ground"): grounds.append(Crawler.Ground.new(q))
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
	_arm_in = _rnd.randf_range(OVER_HIM[0], OVER_HIM[1])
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

func _put(k: String, i: int, t: Transform3D, lift := 0.0, step := 0.0, act := 0.0) -> void:
	var M: MultiMesh = _mm[k]
	M.set_instance_transform(i, t)
	M.set_instance_custom_data(i, Color(lift, M.get_instance_custom_data(i).g, fposmod(step, TAU), act))

# ---------------------------------------------------------------- on the rock

## Who lives where he comes to; those he has left behind are others the next time.
func _live(at: Vector3) -> void:
	var one := false
	for G in grounds:
		var d := G.at.distance_to(at + Vector3.UP)
		if G.out and d > FAR:
			for c in G.who: _drop(c)
			G.who = []
			G.out = false
		elif not G.out and d < NEAR and not one:      # a piece of the rock a frame
			one = true
			G.out = true
			var n := 1 if G.k == "centipede" else (int(_rnd.randf() < 0.72) + int(_rnd.randf() < 0.32)) if G.tight else (1 + int(_rnd.randf() < 0.6) + int(_rnd.randf() < 0.35))
			for i in n: _add(G, G.k)
			if G.tight and _rnd.randf() < 0.09: _add(G, "centipede")

func _add(G: Crawler.Ground, k: String) -> void:
	if _free[k].is_empty(): return
	var c := Crawler.new()
	c.born(G, k, _free[k].pop_back(), _rnd, k == "spider" and _rnd.randf() < 0.13 and not all.any(func(o): return o.size > 3.0 and o.p.distance_to(G.at) < 8.0))
	G.who.append(c)
	all.append(c)

func _drop(c: Crawler) -> void:
	_mm[c.k].set_instance_transform(c.i, AWAY)
	_free[c.k].append(c.i)
	all.erase(c)

func _creeps(dt: float, at: Vector3, light: bool) -> void:
	_gate -= dt
	_runs -= dt
	var him := at + Vector3(0, 0.9, 0)
	var hanging := 0
	for c in all:
		if c.does == Crawler.THREAD: hanging += 1
	for c in all:
		if c.noted > 0.0:
			c.noted -= dt
			if c.noted <= 0.0:
				if _gate > 0.0 or c.minds == Crawler.DARTS and _runs > 0.0: c.noted = 0.2 + _rnd.randf() * 1.4      # not two at once
				elif c.answer(him):
					_gate = TURNS * (0.5 + _rnd.randf() * 1.6)
					if c.does == Crawler.DART:
						_runs = RUNS * (0.6 + _rnd.randf())
						Snd.at(Fight._either("skitter", "rat_run"), Cave.AT + c.p, 0.35 if Fight._either("skitter", "") else 0.2, 1.0 if Fight._either("skitter", "") else 1.7)
		elif c.minds and c.again <= 0.0 and c.p.distance_to(him) < c.heed * (1.0 if light else 0.4): c.noted = 0.05 + _rnd.randf() * _rnd.randf() * 3.0
		c.tick(dt)
	# two or three each frame look whether another stands before them, and whether there is room to let themselves down
	for q in mini(3, all.size()):
		_look = (_look + 1) % all.size()
		var c := all[_look]
		if c.does == Crawler.GONE or c.does == Crawler.THREAD: continue
		if c.met <= 0.0:
			for o in all:
				if o == c or o.does == Crawler.GONE or o.does == Crawler.THREAD: continue
				if o.p.distance_squared_to(c.p) > pow(0.045 * (o.size + c.size) + 0.02, 2.0): continue
				c.meets(o)
				if o.met <= 0.0: o.meets(c)
				break
		if c.k == "spider" and c.size < 3.0 and hanging < 2 and c.does == Crawler.SIT and c.tri in c.g.over and _rnd.randf() < 0.10:
			hanging += 1
			c.let_down(_rnd.randf_range(0.15, 0.95), _rnd.randf() < 0.25)
	for c in all:
		if c.still: continue
		if c.does == Crawler.GONE: _mm[c.k].set_instance_transform(c.i, AWAY)
		else: _put(c.k, c.i, c.shown(), c.lift(), c.step, c.act)
		c.still = true
		if c.does == Crawler.THREAD and c.rope > 0.01: _line(c.from, c.p)

## A thread from there to there.
func _line(a: Vector3, b: Vector3) -> void:
	if _used >= THREADS: return
	var m := _threads[_used]
	_used += 1
	m.visible = true
	var line := a - b
	var side := line.cross(Vector3.BACK).normalized()
	m.transform = Transform3D(Basis(side, line, side.cross(line).normalized()), (a + b) / 2.0)

# ---------------------------------------------------------------- on a thread over the way

func _hangs(dt: float, at: Vector3) -> void:
	var n := 0
	for h in _hangers:
		var d := Vector2(h.at.x - at.x, h.at.z - at.z).length()
		if d > 14.0:
			h.there = false
			continue
		var most := h.at.y - h.floor_ - 1.55      # as low as his chin
		if not h.there:                           # it hangs there already, or has not come down yet, or never does this time
			h.there = true
			h.size = _rnd.randf_range(1.6, 2.9)
			h.shy = 0.0 if _rnd.randf() < 0.45 else _rnd.randf_range(0.8, 4.0)
			h.down = most * _rnd.randf_range(0.2, 1.0) if _rnd.randf() < 0.45 else 0.0
			h.to = h.down
			h.v = 0.0
			h.t = _rnd.randf_range(1.0, 25.0)
			h.turn = _rnd.randf() * TAU
		h.t -= dt
		if h.t < 0.0 or h.down > h.at.y - h.floor_ - 1.95 and d < 0.6 and h.v == 0.0:      # he is about to have it in his face: it climbs
			h.t = _rnd.randf_range(3.0, 26.0)
			h.to = clampf(h.down + _rnd.randf_range(-1.0, 1.0), 0.0, most) if h.t > 3.0 and d > 0.9 else 0.0
			h.v = _rnd.randf_range(0.9, 1.4) if h.to > h.down and _rnd.randf() < 0.25 or d < 0.9 else _rnd.randf_range(0.08, 0.4)
		elif h.shy > 0.0 and d < h.shy and h.down > 0.0 and h.to >= h.down:
			h.shy = 0.0
			h.to = maxf(0.0, h.down - _rnd.randf_range(0.15, 1.2))
			h.v = _rnd.randf_range(0.2, 0.7)
		var was := h.down
		h.down = move_toward(h.down, h.to, dt * h.v)
		if h.down == h.to: h.v = 0.0
		if h.down <= 0.0 or n >= THREADS - 2: continue
		h.turn += dt * (0.22 + h.v)
		h.step += absf(h.down - was) / h.size * PI / (2.0 * Crawler.LEGS.spider) * 0.5
		var p := h.at + Vector3.DOWN * h.down + Vector3(sin(h.turn * 1.3) * 0.02, 0, cos(h.turn * 1.1) * 0.02) * h.down
		var up := Vector3(sin(h.turn), 0, cos(h.turn))
		var way := Vector3.DOWN if h.to >= h.down else Vector3.UP
		_put("spider", COUNT.spider + n, Transform3D(Basis(up.cross(way), up, way).scaled(Vector3.ONE * h.size), p), 0.7 if h.v > 0.0 else 0.0, h.step)
		n += 1
		_line(h.at, p)
	for i in range(n, THREADS - 2): _mm.spider.set_instance_transform(COUNT.spider + i, AWAY)

# ---------------------------------------------------------------- upon him

const BONES := ["Arm", "ForeArm", "Hand"]

## Seldom, where he goes bent: one comes down on its thread upon his shoulder, goes down his arm as he crawls on, stops, feels, and lets itself down from his hand to the ground.
func _upon(dt: float, bent: bool) -> void:
	var h: Hero = Main.it.hero
	var n: int = COUNT.spider + THREADS
	if _arm.is_empty():
		if bent: _arm_in -= dt
		if _arm_in > 0.0 or not bent: return
		_arm = {"t": 0.0, "side": "Right" if h.torch_on or _rnd.randf() < 0.5 else "Left", "s": 0.0, "v": 0.0, "wait": 0.0, "size": _rnd.randf_range(1.5, 2.1), "step": 0.0, "drop": 0.0, "from": Vector3.ZERO, "seen": 0.0}
		return
	var a := h.fig.bone(_arm.side + BONES[0]).origin
	var b := h.fig.bone(_arm.side + BONES[1]).origin
	var c := h.fig.bone(_arm.side + BONES[2]).origin
	var back := -Vector3(sin(h.yaw), 0, cos(h.yaw))
	_arm.t += dt
	const COMES := 1.1       # down to him
	var L1 := a.distance_to(b)
	var L := L1 + b.distance_to(c)
	if _arm.t > COMES and _arm.drop <= 0.0:      # along the arm, by fits and starts
		_arm.wait -= dt
		if _arm.wait < 0.0:
			_arm.v = 0.0 if _arm.v > 0.0 else _rnd.randf_range(0.10, 0.34)
			_arm.wait = _rnd.randf_range(0.15, 0.5) if _arm.v > 0.0 else _rnd.randf_range(0.1, 1.2)
		_arm.s += _arm.v * dt
		_arm.step += _arm.v * dt / _arm.size * PI / (2.0 * Crawler.LEGS.spider)
	var on: float = clampf(_arm.s, 0.0, L)
	var p := a.lerp(b, on / L1) if on < L1 else b.lerp(c, (on - L1) / maxf(0.01, L - L1))
	var way := ((b - a) if on < L1 else (c - b)).normalized()
	var o := Vector3.UP * 0.6 + back * 0.75
	o = (o - way * o.dot(way)).normalized()
	p += o * lerpf(0.085, 0.045, on / L)
	var lift := 1.0 if _arm.v > 0.0 else 0.0
	if _arm.t <= COMES:
		var high: float = 0.55 * (1.0 - smoothstep(0.0, COMES, _arm.t))
		var q := p + Vector3.UP * high
		_line(p + Vector3.UP * 0.62 - Cave.AT, q - Cave.AT)
		p = q
		way = Vector3.DOWN
		o = back
		lift = 0.5
	elif _arm.s >= L or h.down:
		if _arm.drop <= 0.0: _arm.from = p
		_arm.drop += dt
		var floor_ := Land.height(_arm.from.x, _arm.from.z) + 0.01
		var y: float = _arm.from.y - 0.35 * _arm.drop - 1.6 * _arm.drop * _arm.drop
		if y > floor_:
			p = Vector3(_arm.from.x, y, _arm.from.z)
			way = Vector3.DOWN
			o = back
			_line(_arm.from - Cave.AT, p - Cave.AT)
		else:                            # and away over the ground
			_arm.seen += dt
			var on_: float = _arm.seen
			var side := Vector3(-back.z, 0, back.x)
			if on_ > 1.6:
				_mm.spider.set_instance_transform(n, AWAY)
				_arm = {}
				_arm_in = _rnd.randf_range(OVER_HIM[0] * 4.0, OVER_HIM[1] * 3.0)
				return
			if not _arm.has("way"): _arm.way = (side * (1.0 if side.dot(_arm.from - h.p) > 0.0 else -1.0) + back * 0.5).normalized()
			p = Vector3(_arm.from.x, 0, _arm.from.z) + _arm.way * 0.42 * on_
			p.y = Land.height(p.x, p.z) + 0.008
			way = _arm.way
			o = Vector3.UP
			lift = 1.0
			_arm.step += 0.42 * dt / _arm.size * PI / (2.0 * Crawler.LEGS.spider)
	var s: float = _arm.size * clampf((1.6 - _arm.seen) * 4.0, 0.05, 1.0)
	_put("spider", n, Transform3D(Basis(o.cross(way).normalized() * s, o * s, way * s), p - Cave.AT), lift, _arm.step, 0.8 if _arm.v == 0.0 and _arm.t > COMES and _arm.drop <= 0.0 and int(_arm.s * 10.0) % 2 else 0.0)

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
	_used = 0
	_live(at)
	_hangs(dt, at)
	_creeps(dt, at, light)
	_upon(dt, Main.it.hero.stoops)
	for i in range(_used, THREADS): _threads[i].visible = false
	_flitting(dt, at, ahead)

func quiet() -> void:
	for G in grounds:
		for c in G.who: _drop(c)
		G.who = []
		G.out = false
	for h in _hangers: h.there = false
	for i in THREADS + 1: _mm.spider.set_instance_transform(COUNT.spider + i, AWAY)
	for m in _threads: m.visible = false
	_arm = {}
	_arm_in = _rnd.randf_range(OVER_HIM[0], OVER_HIM[1])
	for i in FLITS:
		_flits[i].on = false
		_wings.set_instance_transform(i, AWAY)
	_next = 5.0
