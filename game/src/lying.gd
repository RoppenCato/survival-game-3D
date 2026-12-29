class_name Lying
extends RefCounted
## What lies on the ground because the bag had no room for it, or because he threw it down: nothing he has won is lost. It lies where he stood, in the
## save (`Play.S.lying`), and E takes it up at once, as much as there is room for. Things put down close together are one heap.

const HEAP := 1.1        ## so near one another they are one heap
const MOST := 40         ## heaps kept; the oldest goes first
const FAR := 45.0        ## shown within this

static var _shown := {}  ## heap (its place in words) -> the node that shows it
static var _look := 0.0  ## seconds until it is looked at what they lie on
static var _young := {}  ## what he has just thrown (its place in words) -> so long yet until it can come back to his hand: thrown at his own feet it is seen there first

static func start() -> void:
	for k in _shown: if is_instance_valid(_shown[k].m): _shown[k].m.queue_free()
	_shown = {}
	_young = {}
	_look = 0.0

static func _list() -> Array:
	if not Play.S.has("lying"): Play.S.lying = []
	return Play.S.lying

## Lays n of it at his feet (a little before him), or at a place of its own.
static func add(it: String, n: int, at: Variant = null) -> void:
	if n <= 0: return
	var h: Hero = Main.it.hero
	var p: Vector3 = at if at is Vector3 else h.p + Vector3(sin(h.yaw), 0, cos(h.yaw)) * 0.8
	if not at is Vector3 and Main.it.clear and not Main.it.clear(p.x, p.z): p = h.p
	for q in _list():
		if not q.has("own") and Vector3(q.x, q.y, q.z).distance_to(p) < HEAP:
			q.its[it] = int(q.its.get(it, 0)) + n
			_wake(q)
			return
	var q := {"x": p.x, "y": _ground(p), "z": p.z, "its": {it: n}}
	_list().append(q)
	Build.look_again(p)
	while _list().size() > MOST: _gone(_list()[0])

## What he threw stands where it struck (stands: how it is turned there), alone and not in a heap; it comes back into his hand as he walks by it (Robin, 2026-12-28: "can be picked up").
static func stuck(it: String, at: Vector3, stands: Variant = null) -> void:
	var p := at
	var wet := Sea.over(p.x, p.z, -1e9)
	var q := {"x": p.x, "y": p.y, "z": p.z, "its": {it: 1}, "own": 1}
	if stands is Basis and p.y > wet - 0.3:
		var e: Vector3 = (stands as Basis).get_euler()
		q.turn = [e.x, e.y, e.z]
	else: q.y = _ground(p)
	while _list().any(func(o): return _key(o) == _key(q)): q.x += 0.02      # two in the very same place would be one
	_list().append(q)
	_young[_key(q)] = 0.7
	while _list().size() > MOST: _gone(_list()[0])

## What he has thrown and not yet taken back.
static func thrown() -> Array: return _list().filter(func(q): return q.has("own"))

static func _ground(p: Vector3) -> float:
	if Cave.inside(): return p.y
	var y := Build.floor_at(p.x, p.z, p.y + 0.6)
	return maxf(maxf(y, Frost.bed(p.x, p.z)), Sea.level(p.x, p.z) - 0.04)

## What bore a heap may be gone since: the floor under it, the winter's ice. It falls to what is there now; and what floats further out than a swimmer goes is
## washed in where he can come to it.
static func _settle(q: Dictionary) -> void:
	if q.x > Land.UNDER or Cave.inside(): return
	if q.has("turn"):      # it stands in something; when that is gone it falls and lies
		var o := Basis.from_euler(Vector3(q.turn[0], q.turn[1], q.turn[2])).y
		if Flight.holds(Vector3(q.x, q.y, q.z), o): return
		q.erase("turn")
		_wake(q)
	var p := Vector3(q.x, q.y, q.z)
	if Ice.grown <= 0.0 and Land.coast(p.x, p.z) < -9.0 and Build.deck(p.x, p.z, p.y + 0.6) < p.y - 1.0:
		p = _shallows(p)
	p.y = _ground(p)
	var s = _shown.get(_key(q))
	if s: s.floats = p.y > maxf(Build.floor_at(p.x, p.z, p.y + 0.6), Frost.bed(p.x, p.z)) + 0.02
	if absf(p.y - q.y) < (0.5 if s and s.floats else 0.12) and p.x == q.x and p.z == q.z: return
	if s and is_instance_valid(s.m): s.m.queue_free()
	_shown.erase(_key(q))
	Build.look_again(Vector3(q.x, q.y, q.z))
	q.x = p.x
	q.y = p.y
	q.z = p.z
	Build.look_again(p)

## The nearest water where a swimmer comes to it. (Until 2026-12-29 it went step by step the way the shore was felt to lie, and stopped where two islands' measures meet, 15 m out.)
static func _shallows(p: Vector3) -> Vector3:
	var r := 1.0
	while r < 500.0:
		for i in 24:
			var q := Vector3(p.x + sin(i * TAU / 24.0) * r, p.y, p.z + cos(i * TAU / 24.0) * r)
			if Land.coast(q.x, q.z) > -3.0: return q
		r += maxf(1.0, r * 0.05)
	return p

## The grass is pressed flat under a heap, or it could not be found again.
static func covers(x: float, z: float) -> bool:
	for q in Play.S.get("lying", []):
		if Vector2(q.x - x, q.z - z).length_squared() < 0.4: return true
	return false

static func _key(q: Dictionary) -> String: return "%.2f,%.2f" % [q.x, q.z]

static func _wake(q: Dictionary) -> void:
	var s = _shown.get(_key(q))
	if s: s.n = -1

static func _gone(q: Dictionary) -> void:
	_list().erase(q)
	Build.look_again(Vector3(q.x, q.y, q.z))
	var s = _shown.get(_key(q))
	if s and is_instance_valid(s.m): s.m.queue_free()
	_shown.erase(_key(q))

## Up to four things of a heap are seen, side by side.
static func _show(q: Dictionary) -> Node3D:
	var g := Node3D.new()
	var i := 0
	if q.has("turn"):
		g.add_child(Main.it.things.one(Bits.shape_of(q.its.keys()[0]), 0))
		g.transform = Transform3D(Basis.from_euler(Vector3(q.turn[0], q.turn[1], q.turn[2])), Vector3(q.x, q.y, q.z))
		Main.it.things.add_child(g)
		return g
	for it: String in q.its:
		if i > 3: break
		var m: MeshInstance3D = Main.it.things.one(Bits.shape_of(it), 0)
		g.add_child(m)
		var a := i * 2.1 + float(q.x)
		m.position = Vector3(sin(a), 0, cos(a)) * (0.0 if i == 0 else 0.34)
		m.rotation.y = a * 1.7
		i += 1
	g.position = Vector3(q.x, q.y + 0.02, q.z)
	Main.it.things.add_child(g)
	return g

static func tick(dt: float) -> void:
	var l: Array = Play.S.get("lying", [])
	if l.is_empty() and _shown.is_empty(): return
	var p: Vector3 = Main.it.hero.p
	_look -= dt
	if _look < 0.0:
		_look = 1.0
		for q in l: _settle(q)
	for k: String in _young.keys():
		_young[k] -= dt
		if _young[k] <= 0.0: _young.erase(k)
	for q in l.duplicate():
		if q.has("own") and not _young.has(_key(q)) and Vector2(q.x - p.x, q.z - p.z).length() < 1.35 and q.y - p.y < 6.0 and q.y - p.y > -2.5 and Fight._can():
			_back(q)
			continue
		var k := _key(q)
		var near: bool = Vector2(q.x - p.x, q.z - p.z).length() < FAR and absf(q.y - p.y) < 30.0
		var s = _shown.get(k)
		if s and (not near or s.n != q.its.size()):
			s.m.queue_free()
			_shown.erase(k)
			s = null
		if near and s == null: _shown[k] = {"m": _show(q), "n": q.its.size(), "floats": false}
		elif near and s.floats: s.m.position.y = Sea.level(q.x, q.z) - 0.02

## What a swimmer can reach: the nearest heap that floats by him, or null.
static func afloat(p: Vector3) -> Variant:
	var o := []
	what(func(label: String, x: float, y: float, z: float, _d: float, go: Callable): o.append({"label": label, "x": x, "y": y, "z": z, "go": go}), p)
	return o[0] if o else null

static func what(add_: Callable, p: Vector3) -> void:
	for q in Play.S.get("lying", []):
		if Vector2(q.x - p.x, q.z - p.z).length() > 1.7 or absf(q.y - p.y) > 1.6: continue
		var one: bool = q.its.size() == 1
		add_.call("Pick up the " + str(Play.ITEM[q.its.keys()[0]].n).to_lower() if one else "Pick up what lies here", q.x, q.y + 0.75, q.z, 0.15, take.bind(q))

## Back into the hand that threw it, if that is still empty; else into the bag.
static func _back(q: Dictionary) -> void:
	var S: Dictionary = Play.S
	var it: String = q.its.keys()[0]
	var slot: Variant = S.slots[S.hand] if S.hand >= 0 and S.hand < S.slots.size() else null
	if S.hand >= 0 and slot == null: S.slots[S.hand] = {"it": it, "n": 1}
	elif slot and slot.it == it and slot.n < int(Play.ITEM[it].max): slot.n += 1
	elif Play.stow(it, 1) > 0: return      # no room: it stays, and E tells him so
	Bits.it.to_him(Bits.shape_of(it), Vector3(q.x, q.y + 0.2, q.z), func(): pass)
	Snd.say(Fight._either("pull_loose", "take"), 0.6, 1.1)
	_gone(q)
	UI.dirty()
	Play.wear()

static func take(q: Dictionary) -> void:
	var got := 0
	var news := false
	for it: String in q.its.keys():
		var had := int(q.its[it])
		var left := Play.stow(it, had)
		got += had - left
		if had - left:
			news = news or not Play.S.held.has(it)
			Play.S.held[it] = int(Play.S.held.get(it, 0)) + had - left
			UI.toast(it, had - left)
			Bits.it.to_him(Bits.shape_of(it), Vector3(q.x, q.y + 0.2, q.z), func(): pass)
		if left: q.its[it] = left
		else: q.its.erase(it)
	if got: Snd.say("take", 0.7)
	else:
		UI.note("The bag is full")
		Snd.say("block", 0.25)
	if q.its.is_empty(): _gone(q)
	else: _wake(q)
	if news: UI.fresh()        # held for the first time: what it is good for, as with anything given
	if got: Quests.look()
	UI.dirty()
	Play.wear()
	Play.save()
