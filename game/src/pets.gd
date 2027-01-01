class_name Pets
extends Node3D
## The dogs and cats of the villages, each somebody's own (Robin, 2026-12-29: "Cats and Dogs that people own"; what they do and every number are mine). A dog goes where its owner goes, lies by the
## fire at night, barks at a stranger until it has smelt him, and from then on comes to meet him; a cat sleeps where it is warm or high, on a crate, a barrel, a bench, and now and then moves on.
## E pats them. None of them is one of src/foe.gd: they have no life to lose, no blow finds them, and if he swings beside one it leaps aside.
## Their figures: tools/sculpt/pets.py (the dog) and cat.py. Their steps and heads: src/paws.gd. Their ways: the village's own (src/net.gd). Folk starts them once its people are there.

## whose they are in home water: kind, coat, owner. In every other water they are drawn by lot (_by_lot)
const OWN := {
	0: [["dog", "grey", "Gorm"], ["dog", "red", "Ketil"], ["cat", "pied", "Hallveig"], ["cat", "tabby", "Bera"]],
	1: [["dog", "pied", "Ingolf"], ["cat", "red", "Frida"], ["cat", "tabby", "Liv"]],
	2: [["dog", "red", "Vigdis"]],
	3: [["dog", "grey", "Hakon"], ["cat", "pied", "Jorunn"]],
	5: [["cat", "red", "Gamli"]]}
const COATS := {"dog": ["grey", "red", "pied"], "cat": ["tabby", "red", "pied"]}
const ONE_FOR := {"dog": 5, "cat": 6}          ## in other waters: one for so many people, three at the most

const FAR := 30.0                              ## beyond this they think less often
const SEEN := 75.0                             ## metres at which they are drawn
const DOG := {"walk": 0.95, "trot": 2.3, "run": 5.2,
	"smells": 13.0, "stands": 4.2, "barks": 6.5,     ## how near a stranger is before it comes at him, how far from him it stops, for how many seconds it barks
	"meets": 11.0, "with": 8.0, "again": 75.0}      ## how near one it knows is, how long it stays by him, how long until it comes again
const CAT := {"walk": 0.60, "run": 3.7, "naps": [45.0, 150.0], "sits": [14.0, 40.0], "bears": [2, 4],      ## how many strokes it bears before it goes
	"turns": 3.0, "whirls": 8.0}      ## radians a second it turns at most, walking and running: no paw could follow more
const HIGH := ["crate", "barrel", "bench", "haystack"]      ## what a cat lies on
const SINK := {"dog": 0.030, "cat": 0.0}     ## how far its hind end would sit in the ground

class Pet:
	var kind := ""
	var name_ := ""               ## what it is called (text/pets.json, Lorne, LD): he learns it the first time he pats it
	var told := false
	var coat := ""
	var who: Folk.Soul
	var v: Folk.Place
	var fig: Fig
	var x := 0.0
	var y := 0.0
	var z := 0.0
	var yaw := 0.0
	var level := 0.0
	var st := "with"              ## with, bark, meet, pat, aside, night; a cat: lie, go, pat, aside
	var does := "idle"            ## what it is at where it stands
	var t := 0.0                  ## seconds until it thinks of something else
	var path := PackedVector2Array()
	var pi := 0
	var pace := 1.0
	var speed := 0.0
	var d := 1e9                  ## how far the hero is
	var due := 0.0
	var every := 0.0             ## seconds from one pose to the next (src/glide.gd)
	var out := true
	var ask := 0.0                ## seconds until it looks for its way anew
	var met := 0.0                ## seconds until it comes to meet him again
	var knows := false            ## it has smelt him
	var next := 0.0               ## until its next bark
	var from := Vector2.ZERO      ## where it was when it went to him
	var spots := []               ## a cat's places: [x, z, how high, its way]
	var spot := -1
	var logs := []                ## the log seats of its village: where the middle is, which way it lies
	var over := 0.0               ## how much higher it leaps, over one of them
	var up := 0.0                 ## how high over the ground it lies
	var leap := -1.0              ## seconds into a leap, or -1
	var was := Vector3.ZERO       ## from where
	var to := Vector3.ZERO
	var strokes := 0
	var bears := 3
	var lag := 0.0
	var enough := false        ## a cat that has been stroked enough: not again until it has lain down anew
	var sink := 0.0
	var stale := true
	func at() -> Vector2: return Vector2(x, z)
	func key() -> String: return "%s %s" % [kind, who.n]

static var it: Pets
static var list: Array[Pet] = []
static var _found := false        ## one a frame looks for its way, no more
static var _rnd := RandomNumberGenerator.new()

static func start(places: Array[Folk.Place]) -> void:
	it = Pets.new()
	Main.it.add_child(it)
	list = []
	for v in places:
		if v.laid: continue      # those who live under a mountain (Folk._hall): no net of ways lies there
		for o: Array in OWN.get(v.i, []) if Waters.at_home() else _by_lot(v):
			var who: Folk.Soul = null
			for q in v.who: if q.n == o[2]: who = q
			if who == null: continue
			var q := Pet.new()
			q.kind = o[0]
			q.coat = o[1]
			q.who = who
			q.v = v
			q.name_ = _called(q)
			q.bears = _rnd.randi_range(CAT.bears[0], CAT.bears[1])
			var had := int(Play.S.get("here", {}).get("pets", {}).get(q.key(), 0))
			q.knows = had > 0
			q.told = had > 1
			list.append(q)

## At home by whose it is; elsewhere by lot, the same every time and no name twice while there are any left.
static func _called(q: Pet) -> String:
	var T := Text.file("pets")
	if Waters.at_home(): return T.get("home", {}).get(q.who.n, "")
	var a: Array = T.get(Waters.now, {}).get(q.kind, [])
	var n := list.filter(func(o: Pet) -> bool: return o.kind == q.kind).size()
	return a[(n * 5 + hash(Waters.now) % 7) % a.size()] if a else ""

## Whose they are in a place nobody has said anything of: the same every time.
static func _by_lot(v: Folk.Place) -> Array:
	var r := RandomNumberGenerator.new()
	r.seed = hash("pets") + v.i * 7919
	var o := []
	var left := v.who.filter(func(q: Folk.Soul) -> bool: return q.post == null and not q.more.has("beat") and not q.more.has("post"))      # none for those on guard
	for kind: String in ["dog", "cat"]:
		var n := mini(3, roundi(v.who.size() / float(ONE_FOR[kind]) + r.randf() * 0.5))
		for i in n:
			if left.is_empty(): break
			var q: Folk.Soul = left[r.randi() % left.size()]
			left.erase(q)
			o.append([kind, COATS[kind][(v.i + i) % 3], q.n])
	return o

## Its owner has gone to sea with him (Hird.join, Folk.leaves): whoever stands nearest has it from now on.
static func _passed_on(q: Pet) -> void:
	var l := q.v.who.filter(func(w: Folk.Soul) -> bool: return w.n != "" and not w.more.has("child") and w.post == null and not w.more.has("beat") and not w.more.has("post"))
	l.sort_custom(func(a: Folk.Soul, b: Folk.Soul) -> bool: return Vector2(a.x - q.x, a.z - q.z).length() < Vector2(b.x - q.x, b.z - q.z).length())
	if not l.is_empty(): q.who = l[0]

func _exit_tree() -> void:
	for q in list:
		q.v = null
		q.who = null
	list = []

# ---------------------------------------------------------------- each frame

static func tick(frame: float, h: Hero) -> void:
	if it == null or frame <= 0.0: return
	_found = false
	for q in list:
		if not q.v.on:
			q.stale = true
			q.d = 1e9
			if q.fig: q.fig.visible = false
			continue
		if q.who.n == "": _passed_on(q)
		if q.stale: _wake(q)
		q.d = Vector2(h.p.x - q.x, h.p.z - q.z).length()
		q.lag += frame
		if q.d > FAR and q.lag < 0.06 and q.speed < 0.02 and q.leap < 0.0: continue      # a far one that keeps still thinks some fifteen times a second
		var dt := minf(q.lag, 0.1)
		q.lag = 0.0
		q.ask -= dt
		q.met -= dt
		q.t -= dt
		q.next -= dt
		_minds(q, h)
		if q.leap >= 0.0: _leaping(q, dt)
		else:
			if q.kind == "dog": _dog(q, dt, h)
			else: _cat(q, dt, h)
			_go(q, dt)
			_make_way(q, dt, h)
			if q.up <= 0.0:
				if q.speed > 0.02 or q.d < 0.8 or q.level == 0.0: q.level = _floor(q)
				q.y = q.level if absf(q.y - q.level) > 1.2 else lerpf(q.y, q.level, 1.0 - exp(-14.0 * dt))
		_show(q, dt, h)

static func _floor(q: Pet) -> float:
	var g := Land.height(q.x, q.z)
	return maxf(g, Things.slab_at(q.x, q.z, q.y + 0.3 if q.y else g + 0.8))

static func _wake(q: Pet) -> void:
	q.stale = false
	if q.fig == null:
		q.fig = Fig.new()
		q.fig._build(Fig.src(q.kind), ["%s_%s" % [q.kind, q.coat]])
		(q.fig.parts["%s_%s" % [q.kind, q.coat]] as MeshInstance3D).set_instance_shader_parameter("fur", 1.0)
		it.add_child(q.fig)
	q.path = PackedVector2Array()
	q.leap = -1.0
	q.up = 0.0
	q.y = 0.0
	if q.kind == "cat":
		if q.spots.is_empty(): _places_of(q)
		_lie_at(q, _rnd.randi() % q.spots.size() if q.spots else -1)
	else:
		var s := _by(q, Vector2(q.who.x, q.who.z), 0.9, 1.9)
		q.x = s.x
		q.z = s.y
		q.st = "with"
		q.t = 0.0
	q.yaw = _rnd.randf() * TAU
	q.level = _floor(q)
	if q.up <= 0.0: q.y = q.level

## A free place round another, between so and so far.
static func _by(q: Pet, c: Vector2, least: float, most: float) -> Vector2:
	var a := _rnd.randf() * TAU
	for i in 14:
		var r := lerpf(least, most, i / 13.0)
		var s := c + Vector2(sin(a), cos(a)) * r
		a += 2.4
		if not q.v.net.is_free(s.x, s.y): continue
		if q.v.who.any(func(w: Folk.Soul) -> bool: return Vector2(w.x, w.z).distance_to(s) < 0.6 or w.spot != null and Vector2(w.spot.x, w.spot.z).distance_to(s) < 0.6): continue
		if list.any(func(o: Pet) -> bool: return o != q and o.v == q.v and o.at().distance_to(s) < 0.7): continue
		return s
	var k := q.v.net.near(c.x, c.y, most + 1.0)
	return q.v.net.place(k) if k >= 0 else c

# ---------------------------------------------------------------- how it goes

## Off to a place at a pace; false: it has to wait its turn to look for the way.
static func _off(q: Pet, to: Vector2, pace: float) -> bool:
	q.pace = pace
	if q.path.size() and q.path[q.path.size() - 1].distance_to(to) < 0.3: return true
	var a := q.at()
	if a.distance_to(to) < 0.1: return true
	if q.v.net.clear(a, to): q.path = PackedVector2Array([a, to])
	else:
		if _found or q.ask > 0.0: return false
		_found = true
		q.ask = 0.8
		q.path = q.v.net.path(a, to)
		if q.path.size() == 1: q.path = PackedVector2Array([a, to])      # both ends by the same spot of the net
	q.pi = 1
	return q.path.size() > 1

static func _there(q: Pet) -> bool: return q.path.is_empty()

static func _stop(q: Pet) -> void: q.path = PackedVector2Array()

static func _go(q: Pet, dt: float) -> void:
	var want := 0.0
	if q.path.size():
		var gap := q.path[q.pi] - q.at()
		var way := atan2(gap.x, gap.y)
		var off := absf(wrapf(way - q.yaw, -PI, PI))
		want = q.pace * (maxf(0.15, cos(off)) if q.kind == "cat" else 0.25 if off > 1.4 else 0.6 if off > 0.7 else 1.0)      # a cat goes where its nose points
		_turn(q, way, 9.0 if q.pace > 2.0 else 6.0, dt)
		q.speed = lerpf(q.speed, want, 1.0 - exp(-7.0 * dt))
		var m := minf(gap.length(), q.speed * dt)
		if q.kind == "cat" and _over_log(q): return
		if gap.length() > 1e-4:
			var u := gap.normalized() * m
			q.x += u.x
			q.z += u.y
		if gap.length() - m < 0.07:
			q.pi += 1
			if q.pi >= q.path.size(): _stop(q)
	else: q.speed = lerpf(q.speed, 0.0, 1.0 - exp(-9.0 * dt))

const LOG := Vector2(0.62, 0.20)               ## half of a log seat, along it and across, with a little at its ends
const BEYOND := 0.34                           ## so far past it a cat comes down

## The logs round the fires are free ground to the village's net of ways, or nobody could sit down: a cat whose way leads on beyond one goes over it in a leap.
static func _over_log(q: Pet) -> bool:
	if q.up > 0.0 or q.speed < 0.2: return false
	for l: Array in q.logs:
		var d: Vector2 = q.at() - l[0]
		if d.length_squared() > 1.7: continue
		var u: Vector2 = l[1]
		var n := u.orthogonal() * signf(d.dot(u.orthogonal()))      # from the log to where it is
		var off := d.dot(n)
		if off < LOG.y or off > LOG.y + 0.36: continue
		# the points of its way that lie in the log or close by it are leapt over too: turning back for one of them it hopped to and fro for ever
		var j := q.pi
		while j < q.path.size() - 1 and absf((q.path[j] - l[0]).dot(n)) < LOG.y + BEYOND and absf((q.path[j] - l[0]).dot(u)) < 1.3: j += 1
		var past: float = -(q.path[j] - l[0]).dot(n)
		if past < LOG.y: continue      # it does not lead beyond it
		var way := (q.path[j] - q.at()).normalized()
		if absf((d + way * off / -way.dot(n)).dot(u)) > LOG.x: continue      # round its end
		var on := way if way.dot(n) < -0.5 else -n
		var to := q.at() + on * (off + minf(past, LOG.y + BEYOND)) / -on.dot(n)
		if not q.v.net.is_free(to.x, to.y): continue
		_leap_to(q, Vector3(to.x, 0.0, to.y))
		q.over = 0.36
		q.pi = j
		return true
	return false

static func _in_log(q: Pet, at: Vector2) -> bool:
	return q.logs.any(func(l: Array) -> bool: return absf((at - l[0]).dot(l[1])) < LOG.x + 0.1 and absf((at - l[0]).cross(l[1])) < LOG.y + 0.2)

static func _turn(q: Pet, to: float, k: float, dt: float) -> void:
	var by := wrapf(to - q.yaw, -PI, PI) * (1.0 - exp(-k * dt))
	if q.kind == "cat" and q.leap < 0.0:
		var most: float = CAT.whirls if q.speed > 1.3 or q.st == "aside" else CAT.turns
		by = clampf(by, -most * dt, most * dt)
	q.yaw += by

## It gets up out of his way, or is pushed a little aside: he never walks through one.
static func _make_way(q: Pet, dt: float, h: Hero) -> void:
	if q.up > 0.3 or q.d > 0.62 or absf(h.p.y - q.y) > 1.0: return
	var away := (q.at() - Vector2(h.p.x, h.p.z)).normalized()
	if away == Vector2.ZERO: away = Vector2(cos(h.yaw), -sin(h.yaw))
	var s := q.at() + away * 2.4 * dt
	if q.v.net.is_free(s.x, s.y):
		q.x = s.x
		q.z = s.y
	if q.does in ["sleep", "sit"] and q.st != "pat": q.does = "idle"

## He swings beside it: it is not there any more.
static func _minds(q: Pet, h: Hero) -> void:
	if q.leap >= 0.0 or q.st == "aside" or q.d > 2.8 or not h.one.has("blow") or absf(h.p.y - q.y) > 2.0: return
	var to := q.at() - Vector2(h.p.x, h.p.z)
	if absf(wrapf(atan2(to.x, to.y) - h.yaw, -PI, PI)) > 1.5 and q.d > 1.3: return
	aside(q, Vector2(h.p.x, h.p.z))

static func aside(q: Pet, from: Vector2) -> void:
	var a := atan2(q.x - from.x, q.z - from.y)
	for o: float in [1.1, -1.1, 0.4, -0.4, 1.8, -1.8, 2.6, -2.6]:
		for r: float in [2.2, 1.4]:
			var s := q.at() + Vector2(sin(a + o), cos(a + o)) * r
			if not q.v.net.is_free(s.x, s.y) or s.distance_to(from) < 1.5: continue
			_leap_to(q, Vector3(s.x, 0.0, s.y))
			q.st = "aside"
			q.t = 2.6 + _rnd.randf() * 1.5
			q.does = "idle"
			_stop(q)
			Snd.at("dog_whine" if q.kind == "dog" else "cat_hiss", Vector3(q.x, q.y + 0.4, q.z), 0.5)
			return

## A leap from where it is to a place: y nought is the ground there.
static func _leap_to(q: Pet, to: Vector3) -> void:
	q.was = Vector3(q.x, q.y, q.z)
	var g := Land.height(to.x, to.z)
	q.to = Vector3(to.x, to.y if to.y != 0.0 else maxf(g, Things.slab_at(to.x, to.z, minf(q.y, g + 1.0) + 0.3)), to.z)
	q.up = 0.0
	q.leap = 0.0

static func _leaping(q: Pet, dt: float) -> void:
	var far := Vector2(q.to.x - q.was.x, q.to.z - q.was.z).length()
	var long := 0.24 + far * 0.10
	q.leap += dt / long
	var u := minf(1.0, q.leap)
	var p := q.was.lerp(q.to, u)
	q.x = p.x
	q.z = p.z
	q.y = lerpf(q.was.y, q.to.y, smoothstep(0.0, 1.0, u)) + sin(PI * u) * (0.08 if q.kind == "cat" and q.over == 0.0 and q.to.y < q.was.y - 0.1 else 0.14 + 0.35 * absf(q.to.y - q.was.y) + q.over)      # a cat lets itself down, it does not spring first
	q.speed = far / long
	if far > 0.15: _turn(q, atan2(q.to.x - q.was.x, q.to.z - q.was.z), 22.0, dt)
	if q.leap < 1.0: return
	q.leap = -1.0
	q.over = 0.0
	q.speed = 0.0 if q.kind == "cat" and q.up > 0.0 else 1.0
	q.y = q.to.y
	q.level = q.to.y

# ---------------------------------------------------------------- the dog

static func _dog(q: Pet, dt: float, h: Hero) -> void:
	var him := Vector2(h.p.x, h.p.z)
	var to_him := atan2(h.p.x - q.x, h.p.z - q.z)
	var hid: bool = h.down or Play.S.get("aboard", 0) != 0 or not q.v.net.is_free(him.x, him.y) and q.v.net.near(him.x, him.y, 2.0) < 0
	match q.st:
		"aside":
			_turn(q, to_him, 6.0, dt)
			if q.t < 0.0: _home(q)
			return
		"pat":
			_turn(q, to_him + 0.5, 5.0, dt)
			if q.t < 0.0:
				q.st = "meet"
				q.t = 4.0
			return
		"bark":
			if hid or q.d > DOG.smells + 9.0:
				_home(q)
				return
			_turn_to(q, to_him, dt)
			if q.t > 0.0:      # it keeps its distance, and says what it thinks
				q.does = "idle"
				if q.d > DOG.stands + 0.6: _off(q, him + (q.at() - him).normalized() * DOG.stands, DOG.run if q.d > 8.0 else DOG.trot)
				elif q.d < DOG.stands - 1.6 and _there(q): _off(q, _by(q, him + (q.at() - him).normalized() * DOG.stands, 0.0, 1.0), DOG.trot)
				if q.d < DOG.smells and q.next < 0.0:
					q.next = _rnd.randf_range(1.6, 3.0)
					q.fig.low.act("bark").t = 0.0
					q.due = 1.0
					Snd.at("dog", Vector3(q.x, q.y + 0.5, q.z), 0.9, 0.94 + 0.10 * (hash(q.key()) % 3))
			elif q.d > 1.25: _off(q, him + (q.at() - him).normalized() * 0.95, DOG.walk)      # and comes to smell him
			else:
				_stop(q)
				q.does = "idle"
				if q.t < -5.0: knows(q)
			return
		"meet":
			if hid or q.t < 0.0 or q.at().distance_to(q.from) > 16.0 or q.d > DOG.meets + 6.0:
				q.met = DOG.again * _rnd.randf_range(0.7, 1.4)
				_home(q)
				return
			var side := _beside(q, h)
			if q.at().distance_to(side) > (0.35 if q.d > 1.7 else 1.0): _off(q, side, DOG.run if q.d > 4.0 else maxf(DOG.trot if h.speed > 0.4 else DOG.walk, minf(h.speed + 0.4, DOG.run)))
			elif _there(q):
				_turn_to(q, to_him, dt)
				q.does = "sit" if h.speed < 0.3 and q.t < DOG.with - 2.5 else "idle"
			return
	# with its owner; at night by the fire
	var w := q.who
	var abed := Folk._phase() == "night"
	var asleep := q.does == "sleep" and _there(q)
	if not hid and not Ch1.riting() and h.p.y - q.y < 3.0 and not Fight.hunted(12.0):
		if not q.knows and q.d < (DOG.smells if not asleep else 6.0):
			q.st = "bark"
			q.t = DOG.barks
			q.from = q.at()
			q.does = "idle"
			_stop(q)
			return
		if q.knows and q.met < 0.0 and q.d < DOG.meets and not asleep and h.speed < 5.4 and not h.one.has("blow"):
			q.st = "meet"
			q.t = DOG.with
			q.from = q.at()
			q.does = "idle"
			_stop(q)
			return
	var o := Vector2(w.x, w.z)
	if abed or w.spot != null and w.spot.bed != null and w.st == "stay":
		if q.st != "night":
			var s := _bed_of(q)
			if _off(q, s, DOG.walk):
				q.st = "night"
				q.does = "sleep"
		return
	if q.st == "night":
		q.st = "with"
		q.t = 0.0
		q.does = "idle"
	var gap := q.at().distance_to(o)
	if gap > 16.0 and q.d > 24.0 and not q.fig.seen():      # left far behind, and nobody sees it: it is with its owner
		var s := _by(q, o, 0.9, 2.0)
		q.x = s.x
		q.z = s.y
		q.level = _floor(q)
		q.y = q.level
		_stop(q)
		return
	if w.st == "walk":      # at his heel, a little to one side
		q.does = "idle"
		q.t = _rnd.randf_range(0.5, 2.0)
		if gap > 1.5 and (q.ask < 0.0 or _there(q)):
			var a := w.yaw
			var heel := o + Vector2(sin(a), cos(a)) * -0.7 + Vector2(cos(a), -sin(a)) * 0.75
			if not q.v.net.is_free(heel.x, heel.y): heel = o - Vector2(sin(a), cos(a)) * 0.9
			q.ask = 0.0
			_off(q, heel, DOG.run if gap > 9.0 else DOG.trot if gap > 2.6 else minf(w.pace + 0.25, DOG.trot))
			q.ask = 0.35
		return
	if gap > 4.6:
		if _there(q): _off(q, _by(q, o, 0.9, 2.2), DOG.run if gap > 9.0 else DOG.trot)
		return
	if not _there(q): return
	if q.t < 0.0:
		var k := _rnd.randf()
		q.t = _rnd.randf_range(9.0, 26.0)
		if k < 0.30:      # sniffs about a little
			q.does = "graze"
			q.t = _rnd.randf_range(3.0, 6.0)
			_off(q, _by(q, o, 1.2, 3.8), DOG.walk)
		else: q.does = "sit" if k < 0.62 else "sleep" if k < 0.85 else "idle"
	elif q.does == "idle" and q.d < 4.0: _turn_to(q, to_him, dt)

## Before him and to the side it comes from, where the eye behind him sees it.
static func _beside(q: Pet, h: Hero) -> Vector2:
	var a := wrapf(atan2(q.x - h.p.x, q.z - h.p.z) - h.yaw, -PI, PI)
	var s := h.yaw + (1.0 if a >= 0.0 else -1.0) * 1.05
	var to := Vector2(h.p.x + sin(s) * 1.05, h.p.z + cos(s) * 1.05)
	return to if q.v.net.is_free(to.x, to.y) else Vector2(h.p.x, h.p.z) + (q.at() - Vector2(h.p.x, h.p.z)).normalized() * 1.1

static func _turn_to(q: Pet, a: float, dt: float) -> void:
	if _there(q): _turn(q, a, 5.0, dt)

static func _home(q: Pet) -> void:
	q.st = "with" if q.kind == "dog" else "lie"
	q.does = "idle"
	q.t = 0.5
	_stop(q)

## By the fire outdoors, or by the hearth of its owner if it rains.
static func _bed_of(q: Pet) -> Vector2:
	var L := Village.fires.filter(func(f: Dictionary) -> bool: return not f.get("forge") and Folk._is_of(q.v.p, f, 70.0))
	var home: Variant = q.who.home
	var wet := Folk._wet() or Sky3.season == "winter"
	var best: Variant = null
	var m := 1e9
	for f: Dictionary in L:
		var inside: bool = home != null and Folk._in(home, f)
		var n := Vector2(f.x - q.v.p.focus[0], f.z - q.v.p.focus[1]).length() + (0.0 if (inside if wet else f.high < 0.2) else 200.0)
		if n < m:
			m = n
			best = f
	return _by(q, Vector2(best.x, best.z), 1.15, 2.2) if best else q.at()

static func knows(q: Pet) -> void:
	if not q.knows:
		q.knows = true
		if not Play.S.here.has("pets"): Play.S.here.pets = {}
		Play.S.here.pets[q.key()] = 1
	q.st = "meet"
	q.t = 5.0
	q.from = q.at()

# ---------------------------------------------------------------- the cat

## Its places: what is flat and of the right height near its owner's house, one by the fire, one by the door, one by the hearth.
static func _places_of(q: Pet) -> void:
	var c := Vector2(q.v.p.focus[0], q.v.p.focus[1])
	var home: Variant = q.who.home
	if home != null: c = Vector2(home.x, home.z)
	var k_: Things.Kind = Things.kinds.get("logSeat")
	if k_ != null:
		for i in k_.n + k_.more.size():
			var at := Things.xf(k_.first + i if i < k_.n else k_.more[i - k_.n])
			var m := Vector2(at.origin.x, at.origin.z)
			if m.distance_to(Vector2(q.v.p.focus[0], q.v.p.focus[1])) < 70.0: q.logs.append([m, Vector2(at.basis.x.x, at.basis.x.z).normalized()])
	var L: Array = Data.home().v_things.filter(func(o: Dictionary) -> bool: return o.n in HIGH and Vector2(o.x, o.z).distance_to(c) < 26.0 and q.v.net.near(o.x, o.z, o.r + 1.0) >= 0)
	L.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Vector2(a.x, a.z).distance_to(c) < Vector2(b.x, b.z).distance_to(c))
	var seats := 0
	for o: Dictionary in L:
		if q.spots.size() >= 4: break
		if o.n == "bench":      # not one drawn up to a table, and two at the most
			if seats > 1 or Data.home().v_things.any(func(p: Dictionary) -> bool: return p.n in ["table", "foodTable"] and Vector2(p.x, p.z).distance_to(Vector2(o.x, o.z)) < 1.4): continue
			seats += 1
		if list.any(func(p: Pet) -> bool: return p != q and p.spots.any(func(s: Array) -> bool: return Vector2(s[0], s[1]).distance_to(Vector2(o.x, o.z)) < 0.5)): continue
		var g := maxf(Land.height(o.x, o.z), Things.slab_at(o.x, o.z, Land.height(o.x, o.z) + 0.8))
		var top := _top(o.n, o.x, o.z)
		if top < g + 0.25 or top > g + 1.9: continue
		if L.any(func(p: Dictionary) -> bool: return p != o and Vector2(p.x, p.z).distance_to(Vector2(o.x, o.z)) < 0.35): continue      # something stands on it
		q.spots.append([o.x, o.z, top - g, o.a])
	for f: Dictionary in Village.fires:
		if f.get("forge") or not Folk._is_of(q.v.p, f, 70.0) or f.high > 0.2 and not (home != null and Folk._in(home, f)): continue
		var s := _by(q, Vector2(f.x, f.z), 1.0, 1.8)
		for i in 8: if _in_log(q, s): s = _by(q, Vector2(f.x, f.z), 0.95, 1.6)
		q.spots.append([s.x, s.y, 0.0, atan2(f.x - s.x, f.z - s.y)])
	if home != null and home.get("door"):
		var side := Vector2(1.1, 1.0).rotated(-float(home.get("a", 0.0)))
		var k := q.v.net.near(home.door.x + side.x, home.door.z + side.y, 1.2)
		if k >= 0: q.spots.append([q.v.net.place(k).x, q.v.net.place(k).y, 0.0, home.get("a", 0.0)])
	if q.spots.is_empty():
		var s := _by(q, Vector2(q.who.x, q.who.z), 1.0, 3.0)
		q.spots.append([s.x, s.y, 0.0, 0.0])

## How high the top of that thing is there, as it is drawn (src/tops.gd).
static func _top(n: String, x: float, z: float) -> float:
	var k: Things.Kind = Things.kinds.get(n)
	if k == null: return -INF
	for i in k.n:
		var at := Things.xf(k.first + i)
		if Vector2(at.origin.x - x, at.origin.z - z).length() > 0.3: continue
		if not Tops.has(n): return at.origin.y + float(Things.box(n)[1][2]) * at.basis.get_scale().y
		var s := Tops.Stone.new()
		s.map = Tops.map_of(n)
		s.stand(at)
		var y := s.high(x, z, s.map.top)
		return y if y > Tops.NONE else -INF
	return -INF

static func _lie_at(q: Pet, i: int) -> void:
	q.spot = i
	q.st = "lie"
	if i < 0:
		q.x = q.who.x
		q.z = q.who.z
		return
	var s: Array = q.spots[i]
	q.x = s[0]
	q.z = s[1]
	q.yaw = s[3]
	q.up = s[2]
	q.y = 0.0
	q.level = _floor(q)
	q.y = q.level + s[2]
	_settle(q)

static func _settle(q: Pet) -> void:
	q.st = "lie"
	q.enough = false
	var naps := _rnd.randf() < 0.62
	q.does = "sleep" if naps else "sit"
	var r: Array = CAT.naps if naps else CAT.sits
	q.t = _rnd.randf_range(r[0], r[1])

static func _cat(q: Pet, dt: float, h: Hero) -> void:
	var to_him := atan2(h.p.x - q.x, h.p.z - q.z)
	match q.st:
		"aside":
			_turn(q, to_him, 6.0, dt)
			if q.t < 0.0: _on(q, CAT.run)
		"pat":
			_turn(q, to_him + 1.2, 4.0, dt)
			if q.t < 0.0:
				if q.strokes >= q.bears:
					q.enough = true
					q.strokes = 0
					q.bears = _rnd.randi_range(CAT.bears[0], CAT.bears[1])
					_on(q, CAT.walk)
				else:
					q.st = "lie"
					q.does = "sit"
					q.t = _rnd.randf_range(CAT.sits[0], CAT.sits[1])
		"go":
			var s: Array = q.spots[q.spot]
			if _there(q):
				var gap := q.at().distance_to(Vector2(s[0], s[1]))
				if gap < 0.25 and s[2] < 0.1:
					q.up = 0.0
					_turn(q, s[3], 4.0, dt)
					if absf(wrapf(s[3] - q.yaw, -PI, PI)) < 0.3 or q.t < 0.0: _settle(q)
				elif gap < 1.9 and s[2] >= 0.1:
					if q.t < 0.0:      # up in one leap, onto what it lies on
						var g := maxf(Land.height(s[0], s[1]), Things.slab_at(s[0], s[1], q.y + 0.3))
						_leap_to(q, Vector3(s[0], g + s[2], s[1]))
						q.up = s[2]
						_settle(q)
					else: _turn(q, atan2(s[0] - q.x, s[1] - q.z), 7.0, dt)
				elif q.ask < 0.0: _head_for(q)
			else: q.t = 0.5      # it looks up at it for a moment first
		_:
			q.up = q.spots[q.spot][2] if q.spot >= 0 else 0.0
			if q.does != "sleep" and q.d < 1.6 and h.speed > 5.0: aside(q, Vector2(h.p.x, h.p.z))
			elif q.does == "sleep" and q.d < 1.8 and h.speed > 2.0: q.does = "sit"      # it lifts its head
			elif q.t < 0.0: _on(q, CAT.walk)

## On to another of its places.
static func _on(q: Pet, pace: float) -> void:
	if q.spots.size() < 2:
		_settle(q)
		if q.spots.is_empty() or q.up > 0.0 or q.at().distance_to(Vector2(q.spots[0][0], q.spots[0][1])) < 0.3: return      # (none left that it can come to: it stays)
	var i := _rnd.randi() % q.spots.size()
	if i == q.spot: i = (i + 1) % q.spots.size()
	q.spot = i
	q.pace = pace
	q.st = "go"
	q.does = "idle"
	q.t = 0.0
	q.ask = 0.0
	if q.up > 0.0:      # down first
		var k := q.v.net.near(q.x, q.z, 1.8)
		if k >= 0: _leap_to(q, Vector3(q.v.net.place(k).x, 0.0, q.v.net.place(k).y))
	else: _head_for(q)

static func _head_for(q: Pet) -> void:
	var s: Array = q.spots[q.spot]
	var k := q.v.net.near(s[0], s[1], 1.9)
	if k < 0:
		q.spot = -1
		q.spots.erase(s)
		_on(q, q.pace)
		return
	_off(q, Vector2(s[0], s[1]) if s[2] < 0.1 else q.v.net.place(k), q.pace)

# ---------------------------------------------------------------- E

## Play asks what E would do: the one before him, if there is one.
static func what(add: Callable, p: Vector3) -> void:
	for q in list:
		if q.d > 1.9 or q.leap >= 0.0 or q.st in ["aside", "pat"] or q.enough or absf(q.y - p.y) > 1.3: continue
		var whose := q.who.n + ("'" if q.who.n.ends_with("s") else "'s")
		var called := q.name_ if q.told and q.name_ else whose + " " + q.kind
		add.call(("Pat " if q.kind == "dog" else "Stroke ") + called, q.x, q.y + (0.85 if q.kind == "dog" else 0.55), q.z, q.d * 0.8 + 1.4, pat.bind(q), {"who": q})

static func pat(q: Pet) -> void:
	var h: Hero = Main.it.hero
	if q.st == "pat" or not h.one.is_empty(): return
	h.act("interact", {"from": 0.35, "to": 0.85, "dur": 1.5, "hit": 2.0, "soft": true, "body": 0.0, "chest": 0.7, "slow": 0.0})
	_stop(q)
	if q.kind == "dog" and not q.knows: knows(q)
	q.told = true      # whoever has patted it has been told its name
	if not Play.S.here.has("pets"): Play.S.here.pets = {}
	Play.S.here.pets[q.key()] = 2
	q.st = "pat"
	q.does = "pat"
	q.t = 2.6 if q.kind == "dog" else 3.4
	q.strokes += 1
	Snd.at("dog_pant" if q.kind == "dog" else "cat_purr", Vector3(q.x, q.y + 0.3, q.z), 0.8)
	Play.did("pat:" + q.kind)

# ---------------------------------------------------------------- how it looks

static func _show(q: Pet, dt: float, h: Hero) -> void:
	var f := q.fig
	f.visible = q.d < SEEN
	if not f.visible: return
	q.due += dt
	var still := q.speed < 0.08 and q.leap < 0.0
	f.position = Vector3(q.x, q.y + q.sink, q.z)      # its place follows every frame, its bones less often further off
	f.rotation.y = q.yaw
	if q.due + dt * 0.5 < q.every and (not q.out or not f.seen()):
		if f.glide: f.glide.on(dt)
		return
	var out := not f.seen()
	var want := 0.0 if q.d < 9.0 and not (still and q.does == "sleep") else (0.03 if still else 0.016) if q.d < 25.0 else 0.05 if q.d < 40.0 else 0.10
	q.every = want if out or q.out else Glide.eased(q.every, want, q.due)
	q.out = out
	var e := minf(q.due, 0.1)
	q.due = 0.0
	var G := f.glide
	var glides := q.every > 0.0 and not out
	if glides:
		if G == null:
			G = Glide.new(f)
			f.glide = G
		G.from_here()
	var L := f.low
	var moves := q.speed > 0.12
	var n := q.does
	var bark: Fig.Act = L.act("bark") if q.kind == "dog" and q.st == "bark" else null
	if q.leap >= 0.0:
		n = "run" if q.kind == "dog" else "leap" if q.to.y > q.was.y - 0.1 else "drop"
		L.mix(n, 0.0, e, 14.0 if q.kind == "dog" else 22.0)
		L.act(n).set_part(0.15 + 0.35 * clampf(q.leap, 0.0, 1.0) if q.kind == "dog" else clampf(q.leap, 0.0, 1.0))
	elif moves:
		n = ("run" if q.speed > 3.3 else "trot" if q.speed > 1.35 else "walk") if q.kind == "dog" else ("run" if q.speed > 1.3 else "walk")
		L.mix(n, 0.0, e, 9.0)
		Paws.of(f).gait(n, q.speed, e)
	elif bark and bark.t < bark.clip.t - 0.05: L.mix("bark", 1.0, e, 16.0)
	else: L.mix(n, 1.0, e, 3.5 if n == "sleep" else 6.0)
	L.advance(e)
	q.sink = lerpf(q.sink, SINK[q.kind] if still and n == "sit" else 0.0, 1.0 - exp(-6.0 * e))
	f.position = Vector3(q.x, q.y + q.sink, q.z)
	f.rotation.y = q.yaw
	if out:
		if f.paws: f.paws.loose()
		if G: G.there()
		return
	f.sample()
	var here := f.position
	if glides: f.position += Vector3(sin(q.yaw), 0, cos(q.yaw)) * q.speed * q.every      # where its feet will be by the time it is as it is posed now
	var P := Paws.of(f)
	if q.d > Paws.NEAR or still and n == "sleep": P.loose()
	else:
		P.ask()
		P.pos = f.position
		P.yaw = q.yaw
		P.v = q.speed
		var y := q.y
		if q.up > 0.0 or absf(q.level - Land.height(q.x, q.z)) > 0.03: P.floor_at = func(_x: float, _z: float) -> float: return y
		P.free = q.leap >= 0.0 or n == "sit" or q.up > 0.0
		P.firm = 0.8
		if q.d < 7.0 and n != "graze" and not (q.kind == "cat" and moves): P.look = h.p + Vector3(0, 1.5, 0)      # a cat on its way looks where it goes
		elif n == "sit" and q.kind == "dog": P.look = Vector3(q.who.x, q.who.y + 1.4, q.who.z)
		if q.st == "bark":
			P.ears = 1.0
			P.hackles = 0.5 if q.t > 0.0 else 0.0
			P.stalk = 0.15 if q.t > 0.0 else 0.35
		elif q.st == "aside":
			P.ears = -1.0
			P.crouch = 0.10
		elif q.kind == "cat" and q.st == "go" and q.t > 0.0 and _there(q) and q.spot >= 0 and q.spots[q.spot][2] >= 0.1:      # about to leap: it measures the height, low on its hind legs
			var s: Array = q.spots[q.spot]
			P.look = Vector3(s[0], q.y + s[2] + 0.1, s[1])
			P.crouch = 0.22 * smoothstep(0.5, 0.1, q.t)
		P.after(e)
	f.write()
	if q.kind == "cat": P.smooth()
	if glides:
		f.position = here
		G.to_here(q.every, dt)
	elif G: G.there()

static func state() -> Array:
	return list.map(func(q: Pet) -> String: return "%s: %s, %s, %.0f m off%s" % [q.key(), q.st, q.does, q.d, "" if not q.knows else ", knows him"])
