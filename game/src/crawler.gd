class_name Crawler
extends RefCounted
## One small thing that goes about on the cave's rock, a spider or a centipede, with a nature of its own drawn by lot: how large, how quick, how often it stirs, and whether it minds a man with a fire
## (Robin, 2026-12-29: "Spiders seem to mostly run when crawling in the spaces, it looks a bit artifical when that happens (like its programmed). It should be more "lively" and random"). It walks on the
## rock's own face any way it likes, triangle to triangle (Ground: tools/export/cave_ground.gd), in starts and stops as a real one does, and its legs go with the ground it covers.
## Who is there, and who may do what at the same time, is src/cave_vermin.gd's. All numbers are mine.

enum {SIT, WALK, FEEL, CLEAN, FREEZE, DRAW, DART, GONE, THREAD}
enum {NEVER, STOPS, SHRINKS, DARTS, COMES}       ## what it does when it has noticed him: nothing, stands still, draws back a hand's breadth, is off, comes a little nearer and feels

const LEGS := {"spider": 0.0155, "centipede": 0.006}      ## how far a leg reaches before and behind, in its shape: the same as STEP in the shader

## A piece of the rock to walk on.
class Ground:
	var k := ""
	var at := Vector3.ZERO
	var tight := false
	var V: PackedVector3Array
	var S: PackedVector3Array
	var N: PackedVector3Array
	var T: PackedInt32Array
	var E: PackedInt32Array
	var holes: PackedInt32Array
	var over: PackedInt32Array
	var who: Array[Crawler] = []
	var out := false
	func _init(q: Dictionary) -> void:
		k = "centipede" if q.k else "spider"
		at = q.at
		tight = q.tight
		V = q.V
		S = q.S
		N = q.N
		T = q.T
		E = q.E
		holes = q.holes
		over = q.over
	func middle(t: int) -> Vector3: return (V[T[t * 3]] + V[T[t * 3 + 1]] + V[T[t * 3 + 2]]) / 3.0

var k := "spider"
var i := 0                    ## which of its kind's pool
var g: Ground
var tri := 0
var p := Vector3.ZERO
var dir := Vector3.BACK       ## the way it looks, along the rock
var up := Vector3.UP
var size := 2.0
var pace := 0.12              ## metres a second when it just walks
var busy := 0.5               ## how often it stirs
var minds := NEVER
var heed := 2.0               ## so near he must be for it to notice
var does := SIT
var t := 1.0                  ## until it does something else
var legs := 0                 ## walks still to come before it sits for long
var go := 0.0                 ## metres a second, now
var goal := 0.0
var turn := 0.0               ## and radians a second
var bend := 0.0
var step := 0.0
var act := 0.0                ## 1 it feels with its forelegs, -1 it cleans them
var gone := 0.0               ## 1 it is in its crack
var noted := -1.0             ## until it does something about him; -1 it has not noticed him
var again := 0.0              ## and until it may notice him anew
var met := 0.0
var rope := 0.0               ## metres of thread it hangs from
var low := 0.0
var spun := 0.0
var from := Vector3.ZERO      ## where the thread is fast
var still := false            ## nothing of it has changed since it was drawn
var rnd: RandomNumberGenerator

func born(ground: Ground, kind: String, which: int, r: RandomNumberGenerator, big: bool) -> void:
	rnd = r
	g = ground
	k = kind
	i = which
	var u := r.randf()
	if k == "spider":
		size = r.randf_range(3.1, 3.8) if big else r.randf_range(1.35, 1.95) if u < 0.66 else r.randf_range(1.95, 2.6)
		pace = r.randf_range(0.05, 0.17) * (0.75 + 0.12 * size)
		busy = r.randf_range(0.12, 1.0)
	else:
		size = r.randf_range(1.6, 2.4)
		pace = r.randf_range(0.09, 0.22)
		busy = r.randf_range(0.5, 1.0)
	var m := r.randf()
	minds = NEVER if m < 0.42 else STOPS if m < 0.62 else SHRINKS if m < 0.80 else COMES if m < 0.91 else DARTS
	if big and minds == DARTS: minds = SHRINKS
	heed = r.randf_range(0.6, 3.6) if minds != DARTS else r.randf_range(0.5, 1.9)
	tri = r.randi() % g.N.size()
	p = g.middle(tri)
	up = g.N[tri]
	dir = _along(Vector3(r.randf() - 0.5, r.randf() - 0.5, r.randf() - 0.5))
	noted = -1.0
	again = 0.0
	met = 0.0
	rope = 0.0
	gone = 0.0
	act = 0.0
	go = 0.0
	goal = 0.0
	step = r.randf() * TAU
	legs = r.randi() % 5
	still = false
	does = SIT
	t = r.randf() * 9.0
	if g.holes and r.randf() < 0.16:
		_at_hole(g.holes[r.randi() % g.holes.size()])
		does = GONE
		gone = 1.0
		t = 2.0 + r.randf() * 22.0
	elif r.randf() < 0.45: _walk()

func _at_hole(h: int) -> void:
	tri = h
	p = g.middle(h)
	up = g.N[h]

func _along(v: Vector3) -> Vector3:
	var n := g.N[tri]
	v -= n * v.dot(n)
	return v.normalized() if v.length() > 1e-4 else n.cross(Vector3(0.31, 0.7, 0.64)).normalized()

# ---------------------------------------------------------------- what it does next

func _sit(from_: float, to: float) -> void:
	does = SIT
	goal = 0.0
	turn = 0.0
	t = rnd.randf_range(from_, to)

## Some steps: seldom one long way, mostly short ones with a halt between, the halts as uneven as the steps.
func _walk() -> void:
	does = WALK
	if k == "spider":
		t = 0.12 + 1.5 * rnd.randf() * rnd.randf()
		goal = pace * rnd.randf_range(0.6, 1.5) * (2.1 if rnd.randf() < 0.09 else 1.0)
		turn = rnd.randf_range(-1.0, 1.0) * rnd.randf() * 2.6
	else:
		t = 0.7 + 4.5 * rnd.randf() * rnd.randf()
		goal = pace * rnd.randf_range(0.7, 1.3)
		turn = rnd.randf_range(-1.3, 1.3)

func _next() -> void:
	var u := rnd.randf()
	match does:
		WALK:
			legs -= 1
			if legs > 0 and u < 0.85: _sit(0.06, 0.85)
			elif legs > 0 or u < 0.2: _feel()
			else: _rest()
		SIT:
			if legs > 0: _walk()
			elif u < 0.62:
				legs = 1 + rnd.randi() % (7 if k == "spider" else 4)
				_walk()
			elif u < 0.74: _feel()
			elif u < 0.88 and k == "spider":
				does = CLEAN
				goal = 0.0
				turn = 0.0
				t = rnd.randf_range(1.6, 6.0)
			elif k == "spider":            # it only turns where it stands
				does = WALK
				goal = 0.0
				turn = rnd.randf_range(1.2, 3.0) * (1.0 if rnd.randf() < 0.5 else -1.0)
				t = rnd.randf_range(0.2, 0.9)
				legs = 1
			else: _rest()
		FEEL:
			if u < 0.6:
				legs = maxi(legs, 1 + rnd.randi() % 3)
				_walk()
			else: _rest()
		FREEZE, CLEAN:
			if u < 0.5 and legs <= 0: _rest()
			else: _walk()
		DRAW: _sit(4.0, 16.0)
		DART:
			legs -= 1
			if legs > 0:
				goal = 0.0
				does = FREEZE
				t = rnd.randf_range(0.15, 0.9)
			else: _sit(2.0, 11.0)
		GONE:
			gone = 0.999
			does = WALK
			goal = pace
			turn = rnd.randf_range(-0.4, 0.4)
			t = rnd.randf_range(0.8, 1.8)
			legs = 1 + rnd.randi() % 4
			dir = _along(g.at - p)
	still = false

func _rest() -> void:
	legs = 0
	_sit(1.0, 3.0 + 17.0 * (1.05 - busy))

func _feel() -> void:
	does = FEEL
	goal = 0.0
	turn = rnd.randf_range(-0.5, 0.5)
	t = rnd.randf_range(0.5, 2.6)

## He is there: what it does about it. False if it does nothing after all.
func answer(him: Vector3) -> bool:
	noted = -1.0
	again = rnd.randf_range(9.0, 40.0)
	if does == GONE or does == THREAD: return false
	still = false
	act = 0.0 if k == "spider" else act
	var off := _along(p - him)
	match minds:
		STOPS:
			if does != WALK: return false
			does = FREEZE
			goal = 0.0
			turn = 0.0
			t = rnd.randf_range(1.2, 7.0)
		SHRINKS:            # a hand's breadth backwards, still looking at him, or a slow turn and a few steps
			does = DRAW
			goal = -rnd.randf_range(0.07, 0.16)
			turn = clampf(_side(-off), -1.0, 1.0) * 0.8
			t = rnd.randf_range(0.6, 1.3)
		COMES:
			dir = dir.slerp(-off, 0.25).normalized() if dir.dot(-off) > -0.9 else dir
			does = WALK
			goal = pace * rnd.randf_range(0.8, 1.3)
			turn = clampf(_side(-off), -1.0, 1.0) * 1.5
			t = rnd.randf_range(0.6, 1.4)
			legs = 1
		DARTS:
			does = DART
			legs = 1 + rnd.randi() % 3
			goal = rnd.randf_range(0.55, 0.95)
			turn = clampf(_side(off), -1.0, 1.0) * 5.0
			t = rnd.randf_range(0.22, 0.6)
		_: return false
	return true

## How far that way lies to the side of where it looks: over nought to its left.
func _side(v: Vector3) -> float: return dir.cross(v).dot(g.N[tri])

## Another of them right before it: the smaller stands, then goes another way; the larger feels at it and goes round.
func meets(o: Crawler) -> void:
	met = rnd.randf_range(4.0, 9.0)
	if does == GONE or does == THREAD or does == DART: return
	still = false
	var to := _along(o.p - p)
	if size < o.size:
		does = FREEZE
		goal = 0.0
		turn = 0.0
		t = rnd.randf_range(0.25, 1.1)
		legs = 1 + rnd.randi() % 3
	else:
		_feel()
		t = rnd.randf_range(0.3, 1.2)
		legs = 2
	turn = -signf(_side(to) + 0.01) * rnd.randf_range(1.0, 2.2)

## It lets itself down on a thread from where it stands.
func let_down(how_low: float, quick: bool) -> void:
	does = THREAD
	still = false
	from = p
	rope = 0.0
	low = how_low
	goal = 1.1 if quick else rnd.randf_range(0.10, 0.38)
	go = 0.0
	turn = 0.0
	t = 99.0
	spun = rnd.randf() * TAU

# ---------------------------------------------------------------- each frame

func tick(dt: float) -> void:
	t -= dt
	again -= dt
	met -= dt
	if does == THREAD:
		_hangs(dt)
		return
	if t <= 0.0: _next()
	if does == GONE: return
	go = move_toward(go, goal, dt * (0.9 if absf(goal) > absf(go) and does != DART else 3.4))
	var want := 1.0 if does == FEEL else -1.0 if does == CLEAN else 0.0
	if k == "centipede": want = clampf(turn * 0.55 + sin(step * 0.22) * 0.35, -1.0, 1.0) * clampf(absf(go) * 9.0, 0.25, 1.0)
	act = move_toward(act, want, dt * (3.5 if k == "spider" else 2.0))
	if go == 0.0 and turn == 0.0 and act == want:
		if gone <= 0.0: return
	still = false
	var n := g.N[tri]
	var w := turn
	if does == WALK and k == "centipede": w += sin(step * 0.16 + size) * 0.9
	if w != 0.0: dir = dir.rotated(n, w * dt).normalized()
	if go != 0.0 and not _on(go * dt):       # at the end of its ground: it stops, and goes another way
		dir = _along(g.at - p).rotated(g.N[tri], rnd.randf_range(-0.9, 0.9))
		goal = 0.0
		go = 0.0
		t = minf(t, rnd.randf_range(0.1, 0.7))
		does = SIT
		legs = maxi(legs, 1)
	step = fposmod(step + (go * dt / size + w * dt * 0.022) * PI / (2.0 * LEGS[k]), TAU * 32.0)
	if does == DART or gone > 0.0 or legs == 1 and does == WALK: _by_a_crack(dt)
	up = up.lerp(_out(), 1.0 - exp(-dt * (5.0 + absf(go) * 26.0))).normalized()

## One that runs, or ends its walk, beside a crack may be gone into it; one that came out of it is all there after a few centimetres.
func _by_a_crack(dt: float) -> void:
	if gone > 0.0 and does != DART:
		gone = maxf(0.0, gone - absf(go) * dt * 9.0)
		return
	for h in g.holes:
		var d := g.middle(h) - p
		if d.length() > (0.5 if does == DART else 0.16): continue
		if d.length() > 0.05:
			dir = dir.slerp(_along(d), minf(1.0, dt * 9.0)).normalized() if dir.dot(_along(d)) > -0.95 else _along(d)
			return
		gone = minf(1.0, gone + dt * 6.0)
		goal = 0.1
		if gone >= 1.0:
			does = GONE
			go = 0.0
			goal = 0.0
			t = rnd.randf_range(6.0, 40.0)
		else: t = maxf(t, 0.1)
		return

## So many metres on over the rock. False: its ground ends here.
func _on(d: float) -> bool:
	var back := d < 0.0
	var way := -dir if back else dir
	d = absf(d)
	for q in 6:
		var n := g.N[tri]
		way = (way - n * way.dot(n)).normalized()
		var best := d
		var e := -1
		for j in 3:
			var a := g.V[g.T[tri * 3 + j]]
			var out := (g.V[g.T[tri * 3 + (j + 1) % 3]] - a).cross(n)
			var s := way.dot(out)
			if s < 1e-7: continue
			var x := (a - p).dot(out) / s
			if x < best:
				best = maxf(x, 0.0)
				e = j
		p += way * best
		d -= best
		if e < 0: break
		var over := g.E[tri * 3 + e]
		if over < 0:
			dir = -way if back else way
			return false
		if n.dot(g.N[over]) > -0.99: way = Quaternion(n, g.N[over]) * way
		tri = over
	dir = -way if back else way
	return true

## How the rock looks out right there, smooth over the edges.
func _out() -> Vector3:
	var a := g.V[g.T[tri * 3]]
	var u := g.V[g.T[tri * 3 + 1]] - a
	var v := g.V[g.T[tri * 3 + 2]] - a
	var w := p - a
	var uu := u.dot(u)
	var vv := v.dot(v)
	var uv := u.dot(v)
	var m := uu * vv - uv * uv
	if m < 1e-12: return g.N[tri]
	var b := (vv * w.dot(u) - uv * w.dot(v)) / m
	var c := (uu * w.dot(v) - uv * w.dot(u)) / m
	return (g.S[g.T[tri * 3]] * (1.0 - b - c) + g.S[g.T[tri * 3 + 1]] * b + g.S[g.T[tri * 3 + 2]] * c).normalized()

func _hangs(dt: float) -> void:
	still = false
	var down := goal > 0.0
	go = move_toward(go, goal, dt * (2.4 if goal > 0.8 else 0.7))
	rope += go * dt
	spun += dt * (0.25 + absf(go) * 1.6)
	if down and rope >= low:
		rope = low
		if go > 0.0:
			go = 0.0
			goal = 0.0
			t = rnd.randf_range(1.5, 14.0)
	elif goal == 0.0 and t <= 0.0:
		if rnd.randf() < 0.3 and low < 1.2:
			low += rnd.randf_range(0.1, 0.4)
			goal = rnd.randf_range(0.08, 0.2)
		else: goal = -rnd.randf_range(0.12, 0.42)
		t = 99.0
	elif goal < 0.0 and rope <= 0.0:
		rope = 0.0
		p = from
		go = 0.0
		legs = 2
		_sit(0.3, 2.0)
		return
	p = from + Vector3.DOWN * rope + Vector3(sin(spun * 1.3), 0, cos(spun * 1.1)) * 0.02 * rope
	if go != 0.0: step = fposmod(step + absf(go) * dt / size * PI / (2.0 * LEGS[k]) * 0.5, TAU * 32.0)

## Where it is drawn, how much its legs lift, how far on in its step it is, and what it does with its forelegs (a centipede: how it bends).
func shown() -> Transform3D:
	var s := size
	if does == THREAD and rope > 0.0:
		var o := Vector3(sin(spun), 0, cos(spun))
		var way := Vector3.DOWN if goal >= 0.0 else Vector3.UP
		return Transform3D(Basis(o.cross(way), o, way).scaled(Vector3.ONE * s), p)
	var f := (dir - up * dir.dot(up)).normalized()
	s *= maxf(0.02, 1.0 - gone)
	return Transform3D(Basis(up.cross(f) * s, up * s, f * s), p + up * (0.003 - 0.02 * gone))

func names() -> Array: return ["sits", "walks", "feels", "cleans itself", "stands still", "draws back", "runs", "is in a crack", "hangs"]      # for the tests

func lift() -> float: return clampf(absf(go) * 14.0 + (0.6 if turn != 0.0 and does == WALK else 0.0), 0.0, 1.0)
