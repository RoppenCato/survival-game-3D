class_name Households
extends RefCounted
## Who lives in a village beside those who stood there first: every house has its household, or the middle of a village stands empty by day (Angus, GD, measured with tests/folk_stage.gd). Home water's are Lorne, LD's, by name
## (text/households.json); in any other water, one made out of a number as well, they come by rule out of the lore's pool of names (text/waters.json). They are the last of a village's people: whoever was there before
## keeps his number, and with it his clothes, his clock and his bed. Nothing of them is in a save. How many, and the rule, are mine.

## How many a dwelling holds at least and at most, by what its place is; what is not named here (a lone fisherman's, a guarded place) gets nobody more. And how many a whole place has at the most by this rule.
const SIZE := {"village": {"longhouse": [4, 6], "house": [2, 3]}, "hamlet": {"longhouse": [4, 6], "house": [2, 3]}, "farm": {"longhouse": [4, 6], "house": [2, 3]}, "town": {"house": [1, 3], "shop": [1, 2]}}
const MOST := {"village": 14, "hamlet": 10, "farm": 7, "town": 7}

## Whoever has no house of his own in the village lives with a neighbour. No house is built for them in home water as it stands, for there are saves with houses of their own in it, anywhere; a water made anew may have one for each.
const LODGES := {"Bergthora": "Hallveig", "Hallfred": "Vigdis"}

## Rows as Folk.of_place has them, the fourth thing always there: home (the lot he lives in), wed (whose bed is his too), kin (names), and what Folk._born knows of (child, calling, look).
static func of(v: Folk.Place) -> Array:
	if v.i >= 50 or RaidPlaces.ids().has(v.p.get("key", "")): return []
	return _named(v) if Waters.at_home() else _by_rule(v)

# ---------------------------------------------------------------- home water, by name

static func _named(v: Folk.Place) -> Array:
	var F: Dictionary = Text.file("households")
	var homes := {}
	var L := []
	var full := {}
	for q: Folk.Soul in v.who:
		homes[q.n] = q.home
		if q.home: full[_key(q.home)] = true
	for c: Dictionary in F.who + F.children:
		if c.at != v.p.name: continue
		if not homes.has(c.house):
			if LODGES.has(c.house): homes[c.house] = homes.get(LODGES[c.house])
			else: for o: Dictionary in _dwellings(v): if not homes.has(c.house) and not full.has(_key(o)): homes[c.house] = o
		var m := {"home": homes.get(c.house), "kin": c.of, "id": c.id}
		homes[c.name] = m.home
		var child: bool = c.has("age")
		var is_: String = c.is.get_slice(".", 0)
		if child:
			m.child = int(c.age)
			m.calling = "%s's %s" % [c.of[0], "girl" if c.girl else "boy"]
		else:
			for w: String in ["'s wife", "'s husband"]: if is_.contains(w): m.wed = is_.get_slice(w, 0)
			if c.calling == "elder": m.calling = is_.get_slice(" and ", 0)      # "Frida's father"
		L.append([c.name, "child" if child else c.calling, c.girl if child else c.woman, m])
	_faces(v, L)
	return L

static func _key(o: Dictionary) -> Vector2: return Vector2(o.x, o.z)

## The houses with beds in them, those nearest the middle first.
static func _dwellings(v: Folk.Place) -> Array:
	var f := Vector2(v.p.focus[0], v.p.focus[1])
	var L: Array = Folk._lots(v.p).filter(func(o: Dictionary) -> bool: return not o.get("only") and not o.get("ruin") and Folk._beds_in(o) > 0)
	var had := {}
	L = L.filter(func(o: Dictionary) -> bool:      # a house of several rooms is written down once for each
		if had.has(_key(o)): return false
		had[_key(o)] = true
		return true)
	L.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _key(a).distance_to(f) < _key(b).distance_to(f))
	return L

# ---------------------------------------------------------------- any other, by rule

static func _by_rule(v: Folk.Place) -> Array:
	var role: String = v.p.get("role", "")
	if not SIZE.has(role) or v.who.size() >= MOST[role]: return []
	var r := RandomNumberGenerator.new()
	r.seed = v.i * 7717 + int(v.p.focus[0]) * 31 + int(v.p.focus[1])
	var L := []
	var work := _work(v)
	for o: Dictionary in _dwellings(v):
		if not SIZE[role].has(o.id): continue
		var there: Array = v.who.filter(func(q: Folk.Soul) -> bool: return Folk._same(q.home, o))
		if there.any(func(q: Folk.Soul) -> bool: return q.role == "guest"): continue      # who may go with the hero has nobody he would leave
		var many: int = mini(r.randi_range(SIZE[role][o.id][0], SIZE[role][o.id][1]), Folk._beds_in(o) * 2)
		var grown: Array = there.filter(func(q: Folk.Soul) -> bool: return not q.more.has("child")).map(func(q: Folk.Soul) -> bool: return q.woman)
		var young: int = there.size() - grown.size()
		var old := false
		var pair := []      # the grown of this house that are new: a child is theirs, never somebody's of whom the lore has not said it
		var n: int = there.size()
		while n < many and v.who.size() + L.size() < MOST[role]:
			var kind := "grown"
			if grown.size() >= 2 or pair.size() == 2:
				if pair.size() == 2 and young < 1 + int(o.id == "longhouse") and r.randf() < 0.6: kind = "child"
				elif not old and r.randf() < 0.5: kind = "elder"
			var woman: bool = r.randf() < 0.5 if grown.is_empty() or kind != "grown" else not grown[-1]
			var name_ := _name(v, L, woman, r)
			if name_ == "": return _dressed(v, L)
			var m := {"home": o, "kin": []}
			if kind == "child":
				_child(m, pair, woman, r)
				young += 1
			elif kind == "elder": old = true
			else:
				grown.append(woman)
				if there.is_empty() and pair.size() == 1:
					m.wed = pair[0][0]
					pair[0][3].wed = name_
			var row := [name_, "child" if kind == "child" else "elder" if kind == "elder" else _calling(v, L, work, woman, r), woman, m]
			if kind == "grown": pair.append(row)
			L.append(row)
			n += 1
		# where two of the new ones keep house and the place has few children, there is one more, in with its parents
		var few: int = v.who.filter(func(q: Folk.Soul) -> bool: return q.more.has("child")).size() + L.filter(func(q: Array) -> bool: return q[1] == "child").size()
		if role != "town" and young == 0 and pair.size() >= 2 and few < FEW:
			var woman := r.randf() < 0.5
			var name_ := _name(v, L, woman, r)
			if name_ == "": return _dressed(v, L)
			var m := {"home": o}
			_child(m, pair, woman, r)
			L.append([name_, "child", woman, m])
	return _dressed(v, L)

const FEW := 3      ## children a place has, before one is given beyond what the houses hold

static func _child(m: Dictionary, pair: Array, woman: bool, r: RandomNumberGenerator) -> void:
	m.child = r.randi_range(5, 11)
	m.kin = pair.slice(0, 2).map(func(q: Array) -> String: return q[0])
	m.calling = "%s's %s" % [pair[r.randi() % 2][0], "girl" if woman else "boy"]

static func _dressed(v: Folk.Place, L: Array) -> Array:
	_faces(v, L)
	return L

## A name of that water's pool that nobody in it has; of the other pool when there is none left: the south has had Norse neighbours for a hundred years.
static func _name(v: Folk.Place, L: Array, woman: bool, r: RandomNumberGenerator) -> String:
	if _had.is_empty():
		for q: Folk.Soul in Folk.list: _had[q.n] = true
		for q: Variant in Text.file("waters").people: if q is Dictionary: _had[q.name] = true
	var P: Dictionary = Text.file("waters").pool
	var own: String = "north" if float(Waters.it.get("snow", 0.0)) > 0.5 else "south"
	for k: String in [own, "south" if own == "north" else "north"]:
		var F: Array = P[k]["women" if woman else "men"].filter(func(n: String) -> bool: return not _had.has(n))
		if F.is_empty(): continue
		var n: String = F[r.randi() % F.size()]
		_had[n] = true
		return n
	# more folk than names (a grown world has a hundred, the pools eighty): one that is borne in another village, never in this
	var here := v.who.map(func(q: Folk.Soul) -> String: return q.n) + L.map(func(q: Array) -> String: return q[0])
	var G: Array = P[own]["women" if woman else "men"].filter(func(n: String) -> bool: return not n in here)
	return "" if G.is_empty() else G[r.randi() % G.size()]
static var _had := {}

## What there is to do in a place, and for how many: by what stands there. Each new one takes what lacks hands the most.
static func _work(v: Folk.Place) -> Dictionary:
	var f := Vector2(v.p.focus[0], v.p.focus[1])
	var many := func(names: Array) -> int:
		var n := 0
		for k: String in names:
			for i in Things.count(k): n += int(Vector2(Things.raw[Things.index(k, i) * 16 + 9], Things.raw[Things.index(k, i) * 16 + 11]).distance_to(f) < 70.0)
		return n
	var sea: bool = v.p.get("pier") != null or Data.home().v_boats.any(func(b: Dictionary) -> bool: return Vector2(b.x, b.z).distance_to(f) < 70.0)
	var land := float(v.p.get("role") != "town")
	return {"farmer": 2.5 * land, "shepherd": land, "goatherd": 0.8 * land, "dairy": land, "carter": 1.0 - land, "cooper": 1.0 - land, "weaver": 1.0 + minf(2.0, many.call(["loom"])), "brewer": 1.0, "woodcutter": 1.0, "thatcher": 0.7, "ropemaker": 0.7 if sea else 0.0,
		"fisher": 3.0 if sea else 0.0, "netmaker": 1.0 if sea else 0.0, "smith": float(many.call(["anvil"]) > 0), "merchant": minf(3.0, many.call(["stall_1", "stall_2"]))}

const HIS := ["smith", "woodcutter", "thatcher", "carter", "cooper"]
const HERS := ["dairy", "brewer", "weaver"]

static func _calling(v: Folk.Place, L: Array, work: Dictionary, woman: bool, r: RandomNumberGenerator) -> String:
	var best := "weaver"
	var m := -INF
	for k: String in work:
		if work[k] <= 0.0 or k in (HIS if woman else HERS): continue
		var have := v.who.filter(func(q: Folk.Soul) -> bool: return q.role == k).size() + L.filter(func(q: Array) -> bool: return q[1] == k).size()
		if work[k] < 1.5 and have: continue      # one of that is enough
		var u: float = work[k] / (have + 1.0) * r.randf_range(0.6, 1.4)
		if u > m:
			m = u
			best = k
	return best

# ---------------------------------------------------------------- how they look

const OLD_MEN := ["head_m3", "head_m4"]

## Nobody of a village has another's face: each new one has that of somebody who lives elsewhere (Folk.FACE), and they never meet.
static func _faces(v: Folk.Place, L: Array) -> void:
	var worn := {}
	for q: Folk.Soul in v.who: for n: String in q.fig.parts: if n.begins_with("head_"): worn[n] = true
	var r := RandomNumberGenerator.new()
	r.seed = v.i * 311 + 7
	for q: Array in L:
		if q[3].has("child"): continue
		var F: Array = []
		if q[1] == "elder": F = ["head_f3", "head_f2"] if q[2] else OLD_MEN
		else:
			for n: String in Folk.FACE:
				if (n in WOMEN) == q[2]: F.append(Folk.FACE[n])
		var free: Array = F.filter(func(n: String) -> bool: return not worn.has(n))
		if free.is_empty(): free = F
		var head: String = free[0] if q[1] == "elder" else free[r.randi() % free.size()]
		worn[head] = true
		q[3].look = {"head": head}
		if WEARS.has(q[0]): q[3].look.merge(WEARS[q[0]])
const WOMEN := ["Dagny", "Bera", "Halla", "Liv", "Sigrun", "Vigdis", "Gunnhild", "Frida", "Nanna", "Jorunn", "Asa"]
const WEARS := {"Steinvor": {"dye": "4f7391", "apron": true}, "Bergthora": {"apron": true}, "Dotta": {"apron": true}, "Alfdis": {"dye": "b7a04e"}, "Thorbrand": {"cloak": "5a4a3c"}, "Hrapp": {"cloak": "4c4a50"}, "Finna": {"cloak": "5b5148"}}
