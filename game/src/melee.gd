class_name Melee
extends RefCounted
## A great battle round him, and in the middle of it a fight of his own (Robin, 2026-12-29: "ideally you want to fight one-on-one or maybe against 2-3 opponents"). Of all who are after him one, two or three hold him;
## the next stand round them with their shields up and look for their chance; the rest are taken up by his fellows or stand off. When one falls or gives way the next steps in, a breath later, with a shout and
## rather from the side: so that the parry to the side and the answer before him become one flow (src/fight.gd, "the flow").
## And the place itself comes in parts, each from where it stood, with a breath between. Ten times a second, for them all at once (Raid.tick); who does what of it: src/raid_men.gd, src/fellow.gd.
## How a blow is struck is Foes.mind's, for all alike.

const ROOM := {"still": 1, "mild": 1, "game": 2, "fierce": 3}      ## how many may hold him at a time, by how hard the raid is; a captain counts for two
const BREATH := {"still": 1.6, "mild": 1.6, "game": 0.9, "fierce": 0.5}      ## seconds before the next steps in
const RING := {"still": 2, "mild": 2, "game": 3, "fierce": 4}      ## how many stand round them, waiting
const NEAR := 5.4                 ## there they stand, metres from him,
const FAR := 6.9
const REAR := 10.5                ## and there those behind them
const LETS_GO := 9.5              ## who is so far from him no longer holds him
const COMES := 3.0                ## when he comes so near one of the ring, that one gives ground
const PART := 6                   ## so many of the place stand together
const CALLED := 13.0              ## who comes so near where they stand has them upon him
const PAUSE := 6.0                ## seconds before the next part comes out

static var holds: Array = []      ## those who hold him (RaidMen)
static var ring: Array = []       ## those who wait their turn about him
static var rear: Array = []       ## and those behind them
static var at_him: Array = []     ## the bodies of those who may strike at him: who holds him, who shoots at him, a dog
static var on := {}               ## a man's instance id: the bodies of those who have him for theirs
static var parts: Array = []      ## {at: where they stand, men, out}
static var _t := 0.0
static var _next := 0.0           ## when the next may step in
static var _way := 1.0            ## which way they go round
static var _called := -99.0
static var _shout := 0.0

static func start() -> void:
	holds = []
	ring = []
	rear = []
	at_him = []
	on = {}
	parts = []
	_t = 0.0
	_next = 0.0
	_called = -99.0

## How hard it is: what is chosen on the raids' board, or as the game itself is.
static func hard() -> String: return str(RaidGround.O.hard) if Grounds.on() and ROOM.has(RaidGround.O.hard) else "game"
static func room() -> int: return ROOM[hard()]

static func tick(dt: float) -> void:
	_t -= dt
	if _t > 0.0: return
	_t = 0.1
	if parts.is_empty() and Raid.men.size() > 0: _part_them()
	var h: Hero = Main.it.hero
	var mates: Array = Fellow.standing().filter(func(f: Fellow) -> bool: return is_instance_valid(f.b) and f.b.alive)
	_count()
	if Raid.roused < 0.0 and holds.is_empty(): return
	_call_out(h, mates)
	_sort(h, mates)
	_stand(h)
	_spread(h, mates)

static func _count() -> void:
	on.clear()
	for w: Wits in Wits.all:
		if w.foe == null or not is_instance_valid(w.foe) or not w.foe is Foe: continue
		var id: int = w.foe.get_instance_id()
		if on.has(id): on[id].append(w.b)
		else: on[id] = [w.b]

static func on_him(b: Foe) -> int: return on[b.get_instance_id()].size() if on.has(b.get_instance_id()) else 0

# ---------------------------------------------------------------- who holds him

## A captain is a fight of its own.
static func _weighs(m: RaidMen) -> int: return 2 if m.b.K.has("boss") else 1

static func _busy(m: RaidMen) -> bool: return m.b.st == "wind" or m.b.st == "strike"

static func _in_line(m: RaidMen) -> bool: return m.slot != null and Raid.holds()

static func _round(m: RaidMen, h: Hero) -> float: return atan2(m.b.p.x - h.p.x, m.b.p.z - h.p.z)

static func _sort(h: Hero, mates: Array) -> void:
	var after := []
	at_him = []
	for m: RaidMen in Raid.men:
		m.role = ""
		if m.mood != "roused" or not m.b.alive or not m.foe is Hero or h.down: continue
		if m.tower and m._with_him and m.fights(): after.append(m)      # up on the wall's walk with him: his man like any other
		elif m.tower or m.b.K.has("shoots") or m is RaidDog: at_him.append(m.b)
		elif m.fights() and m.blaze == null: after.append(m)
	var had := holds.size()
	holds = holds.filter(func(m: RaidMen) -> bool: return after.has(m) and m.b.td < (4.2 if _in_line(m) else LETS_GO))
	if holds.size() < had: _next = maxf(_next, Raid.clock + BREATH[hard()])
	# one who has had enough of it gives way to the next, if there is one
	for m: RaidMen in holds.duplicate():
		if m.gave or m.b.hp > m.b.most * 0.3 or m.b.K.has("boss") or _busy(m) or after.size() <= holds.size() or m.b.open > 0.0: continue
		m.gave = true
		if m.b.rng.randf() < 0.4:
			holds.erase(m)
			m.spent = Raid.clock + 7.0
			_next = maxf(_next, Raid.clock + BREATH[hard()] * 0.6)
	# whom he goes for himself is his man, and the one furthest off lets go
	var his: Variant = _chosen(h)
	if his != null and after.has(his) and not holds.has(his):
		holds.append(his)
		if _load() > room() and holds.size() > 1:
			var off: Array = holds.filter(func(m: RaidMen) -> bool: return m != his and not _busy(m) and not m.b.K.has("boss"))
			off.sort_custom(func(p: RaidMen, q: RaidMen) -> bool: return p.b.td > q.b.td)
			if off.size(): holds.erase(off[0])
	if _load() < room() and Raid.clock >= _next:
		var best: RaidMen = null
		var least := 1e9
		for m: RaidMen in after:
			if holds.has(m) or holds.size() and _load() + _weighs(m) > room(): continue
			if m.b.td > (3.4 if _in_line(m) else 11.0) or absf(m.b.p.y - h.p.y) > 2.4: continue
			var s: float = m.b.td + (6.0 if m.spent > Raid.clock else 0.0) - (2.0 if m.b.K.has("boss") else 0.0)
			var a := _round(m, h)
			if absf(angle_difference(Main.it.view.yaw, a)) > 2.3: s += 2.5      # not from where he cannot see it coming
			for q: RaidMen in holds: s += absf(absf(angle_difference(_round(q, h), a)) - 1.5) * 1.6
			if s < least:
				least = s
				best = m
		if best != null:
			holds.append(best)
			_next = Raid.clock + BREATH[hard()] * (1.7 if holds.size() == 1 else 1.0)
			best.steps_in()
	for m: RaidMen in holds:
		m.role = "holds"
		at_him.append(m.b)
	# the others: one of his fellows who has a hand free, or a place in the ring
	var rest: Array = after.filter(func(m: RaidMen) -> bool: return not holds.has(m) and not _in_line(m))
	rest.sort_custom(func(p: RaidMen, q: RaidMen) -> bool: return p.b.td < q.b.td)
	ring = []
	rear = []
	var n: int = RING[hard()] - (1 if mates.size() > 2 else 0)
	for m: RaidMen in rest:
		var f: Variant = null if m.tower else _taken_up(m, mates, rest.size() > mates.size())
		if f != null:
			m.foe = f.b
			var id: int = f.b.get_instance_id()
			if on.has(id): on[id].append(m.b)
			else: on[id] = [m.b]
			continue
		m.role = "ring" if ring.size() < n else "rear"
		(ring if m.role == "ring" else rear).append(m)

static func _load() -> int:
	var n := 0
	for m: RaidMen in holds: n += _weighs(m)
	return n

## Whom he strikes at, or stands before with his face to him.
static func _chosen(h: Hero) -> Variant:
	var b: Variant = Fight._cut.get("foe") if not Fight._cut.is_empty() else null
	if b == null or not is_instance_valid(b): b = Fight.target(1.5)
	if b == null or not is_instance_valid(b) or not b.brain is RaidMen: return null
	return b.brain if b.td < 3.6 else null

## The fellow this one turns to: one who comes at him, else the nearest who has nobody.
static func _taken_up(m: RaidMen, mates: Array, many: bool) -> Variant:
	var best: Variant = null
	var least := 1e9
	for f: Fellow in mates:
		if absf(f.b.p.y - m.b.p.y) > 2.2: continue
		var d: float = f.b.p.distance_to(m.b.p)
		var his: bool = is_same(f.foe, m.b)
		var n := on_him(f.b)
		if d > (14.0 if his else 11.0 if n == 0 else 7.0 if n == 1 and many else 0.0): continue
		var s := d + n * 4.0 - (5.0 if his else 0.0)
		if s < least:
			least = s
			best = f
	return best

# ---------------------------------------------------------------- those who wait

## Where each of them stands: round him, apart from each other and from those who hold him, going slowly the same way about; never where the player's eye is.
static func _stand(h: Hero) -> void:
	var at := Vector2(h.p.x, h.p.z)
	var behind := wrapf(Main.it.view.yaw + PI, -PI, PI)
	if randf() < 0.01: _way = -_way
	for m: RaidMen in ring + rear:
		if m.stands_at == Vector2.INF or m.b.td > 14.0: m.round_him = _round(m, h)
		var a: float = m.round_him + (_way * 0.012 if m.role == "ring" else 0.0)
		for q: RaidMen in holds + ring + rear:
			if q == m or (q.role == "rear") != (m.role == "rear") and q.role != "holds": continue
			var e := angle_difference(_round(q, h) if q.role == "holds" else q.round_him, a)
			var gap := 0.75 if q.role == "holds" else 0.62
			if absf(e) < gap: a += (0.045 if e >= 0.0 else -0.045)
		var eye := angle_difference(behind, a)
		if absf(eye) < 0.55: a += 0.05 if eye >= 0.0 else -0.05
		var r: float = (NEAR + (FAR - NEAR) * m.b.rng.randf() if m.off == 0.0 else m.off)
		m.off = r
		if m.role == "rear": r += REAR - NEAR
		if m.feint > Raid.clock: r -= 1.5
		var p := at + Vector2(sin(a), cos(a)) * r
		if Wits.net != null and not Wits.net.is_free(p.x, p.y):
			var found := false
			for k: float in [-1.4, 1.6, -2.4]:
				var q := at + Vector2(sin(a), cos(a)) * (r + k)
				if Wits.net.is_free(q.x, q.y):
					p = q
					found = true
					break
			if not found:      # a house stands there: he stays where he is, and they go round the other way
				if m.role == "ring": _way = signf(angle_difference(a, m.round_him)) if a != m.round_him else -_way
				a = _round(m, h)
				p = m.here()
		m.round_him = wrapf(a, -PI, PI)
		m.stands_at = p
	_shout -= 0.1
	if _shout < 0.0 and ring.size():      # one of them makes as if he came, or beats on his shield
		_shout = randf_range(2.2, 4.5)
		var m: RaidMen = ring[randi() % ring.size()]
		m.feint = Raid.clock + 0.7
		if randf() < 0.45: Snd.at("shields_beat" if m.b.K.has("block") else "shout_warn", m.b.p + Vector3(0, 1.4, 0), 0.45, m.b.rng.randf_range(0.95, 1.1))

## One of the ring, or behind it, for a frame: [how fast, which way, how quickly he turns]; as Foes.mind gives it.
static func waits(m: RaidMen, dt: float) -> Array:
	var b := m.b
	var h: Hero = Main.it.hero
	if b.st == "graze": m.rouse(0.15)
	if b.st != "close": return Foes.mind(b, dt, h, [])      # what he has begun he ends
	b.side = 0.0
	b.up -= dt
	b.no_up -= dt
	b.pz -= dt
	b.cd = maxf(b.cd - dt, 0.25)
	var aw := atan2(h.p.x - b.p.x, h.p.z - b.p.z)
	if m.role == "ring" and b.K.has("block") and b.no_up <= 0.0 and b.td < 9.0: b.up = maxf(b.up, 0.3)
	if m.stands_at == Vector2.INF: return [0.0, aw, 8.0]
	var e: Vector2 = m.stands_at - m.here()
	var l := e.length()
	if l > 4.0: return m.walk(m.stands_at, b.K.run if l > 7.0 else b.K.trot * 1.3, dt, 0.6)
	if b.td < COMES and l < 0.8:      # he comes: a step back, and the shield stays up
		e = -Vector2(sin(aw), cos(aw))
		l = 1.0
	var pace := clampf((l - 0.12) * 1.8, 0.0, b.K.trot)
	if pace < 0.12: return [0.0, aw, 8.0]
	e = e.normalized() * pace
	b.side = e.dot(Vector2(cos(aw), -sin(aw)))
	return [e.dot(Vector2(sin(aw), cos(aw))), aw, 8.0]

## Two who hold him stand well apart, so that one comes from the side.
static func apart(m: RaidMen) -> void:
	var b := m.b
	if b.st != "close" or b.td > 5.0 or holds.size() < 2: return
	var h: Hero = Main.it.hero
	var a := _round(m, h)
	for q: RaidMen in holds:
		if q == m or not is_instance_valid(q.b): continue
		var e := angle_difference(a, _round(q, h))
		if absf(e) < 1.2: b.side = (1.0 if e >= 0.0 else -1.0) * b.K.trot * 0.75

# ---------------------------------------------------------------- the pairs draw apart over the ground

static func _spread(h: Hero, mates: Array) -> void:
	var at := Vector2(h.p.x, h.p.z)
	var L := []
	for f: Fellow in mates:
		f.drift = Vector2.ZERO
		if f.foe is Foe and is_instance_valid(f.foe) and f.foe.brain is RaidMen and f.b.td < 3.5 and f.job == null and Fellow.order.k != "wall": L.append([f, (f.here() + f.foe.brain.here()) / 2.0])
	for q: Array in L:
		var v := Vector2.ZERO
		for o: Array in L:
			if is_same(o, q) or is_same(o[0].foe, q[0].foe): continue
			var e: Vector2 = q[1] - o[1]
			var l := e.length()
			if l < 4.0: v += (e / l if l > 0.05 else Vector2.RIGHT.rotated(q[0].i)) * (1.0 - l / 4.0)
		if holds.size():
			var e: Vector2 = q[1] - at
			var l := e.length()
			if l < 5.0 and l > 0.05: v += e / l * (1.0 - l / 5.0) * 1.6
		v = (v * 1.3).limit_length(0.8)
		if v.length() < 0.1: continue
		var to: Vector2 = q[1] + v.normalized() * 1.6
		if Wits.net != null and not Wits.net.is_free(to.x, to.y): continue
		q[0].drift = v
		if not holds.has(q[0].foe.brain) and not _in_line(q[0].foe.brain): q[0].foe.brain.drift = v

# ---------------------------------------------------------------- the place comes in parts

## Who stands with whom: by where their posts are. A small place is one part.
static func _part_them() -> void:
	var L: Array = Raid.fighters().filter(func(m: RaidMen) -> bool: return not m.tower)
	if L.is_empty(): return
	var n := 1 if L.size() < 9 else clampi(ceili(L.size() / float(PART)), 2, 6)
	var mid := []
	if Raid.gather != Vector2.INF: mid.append(Raid.gather)
	for m: RaidMen in L: if m.b.K.has("boss") and mid.size() < n: mid.append(m.post)
	while mid.size() < n:      # the next is he who stands furthest from all of them
		var best := Vector2.INF
		var far := -1.0
		for m: RaidMen in L:
			var d := 1e9
			for q: Vector2 in mid: d = minf(d, q.distance_to(m.post))
			if d > far:
				far = d
				best = m.post
		mid.append(best)
	if mid.is_empty(): mid.append(L[0].post)
	for q: Vector2 in mid.slice(0, n): parts.append({"at": q, "men": [], "out": n == 1})
	for turn in 3:
		for p: Dictionary in parts: p.men = []
		for m: RaidMen in L:      # to the nearest that has room
			var best := {}
			for p: Dictionary in parts: if (n == 1 or p.men.size() <= PART) and (best.is_empty() or p.at.distance_to(m.post) < best.at.distance_to(m.post)): best = p
			if best.is_empty(): best = parts[0]
			best.men.append(m)
		for p: Dictionary in parts:
			if p.men.is_empty(): continue
			var s := Vector2.ZERO
			for m: RaidMen in p.men: s += m.post
			p.at = s / p.men.size()
	parts = parts.filter(func(p: Dictionary) -> bool: return p.men.size() > 0)
	for p: Dictionary in parts:
		for m: RaidMen in p.men: m.part = p
		if Wits.net == null: continue
		var k: int = Wits.net.near(p.at.x, p.at.y, 6.0)
		p.at = Wits.net.place(k) if k >= 0 else p.men[0].post

## He is one of those who come out: he stands with nobody, or his part has been called.
static func out(m: RaidMen) -> bool: return m.part == null or m.part.out or _in_line(m)

static func call_part(p: Dictionary) -> void:
	if p.out: return
	p.out = true
	_called = Raid.clock
	var who: Array = p.men.filter(func(m: RaidMen) -> bool: return Raid.men.has(m) and m.mood == "roused")
	if who.size(): Snd.at("shout_charge", who[0].b.p + Vector3(0, 1.6, 0), 1.1, 0.95)
	if who.size() > 2: Snd.at("feet_many", who[0].b.p, 0.9)

## The next part comes when somebody is upon it, or when those who are out have grown few, and never two at once.
static func _call_out(h: Hero, mates: Array) -> void:
	var here: Array = [Vector2(h.p.x, h.p.z)] if not h.down else []
	for f: Fellow in mates: here.append(f.here())
	if here.is_empty(): return
	var live := 0
	for m: RaidMen in Raid.men: if out(m) and m.mood == "roused" and m.fights() and not m.tower: live += 1
	var next := {}
	var least := 1e9
	for p: Dictionary in parts:
		if p.out or not p.men.any(func(m: RaidMen) -> bool: return Raid.men.has(m) and m.mood == "roused"): continue
		var d := 1e9
		for q: Vector2 in here: d = minf(d, q.distance_to(p.at))
		if d < CALLED and p.men.any(func(m: RaidMen) -> bool: return Raid.men.has(m) and m.spot != Vector2.INF and Raid.clock - m.known < 1.0): return call_part(p)
		if d < least:
			least = d
			next = p
	if next.is_empty() or live >= 2 + room() / 2 + ceili(mates.size() * 0.8) or Raid.clock - _called < PAUSE or Raid.clock - Raid.roused < 2.0: return
	call_part(next)
