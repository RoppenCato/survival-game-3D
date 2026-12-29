class_name Cooking
## What is over the fires. E at a fire opens the 2D game's cooking board (Robin, 2026-12-28: "Cooking should be the cooking menu from the 2D version. You should be able to cook several things. There can still
## be something on the fire while its active tho, and it can show a small timer of how many are done like 5/10"): one, five or all of a dish are laid on at once, one after the other gets done by itself while he goes
## about, and what is done waits by the fire until he takes it. Nothing burns.
##
## In the save: Play.S.cook[fire's id] = {"q": [{"it", "of": how many were laid on, "n": how many are done, "got": how many of those he has taken, "c": what one took}], "t": seconds the next has had}

const EACH := 5.0          ## seconds one takes over the fire
const RAW := ["boarMeat", "venison", "meat"]                         ## roasted as they are: no recipe to learn (fish has one of its own)
const POT := ["boarStew", "angelicaBroth", "fishSoup", "healingDrink", "reindeerStew"]        ## what is cooked in a pot, not on a spit

static var _over := {}      ## what hangs over each fire: id -> {"name", "g", "r": what turns}

static func start() -> void:
	_over = {}
	for raw: String in RAW:
		var it: String = Play.ITEM[raw].raw
		if not Play.RECIPES.any(func(r: Dictionary) -> bool: return r.it == it): Play.RECIPES.push_front({"it": it, "c": {raw: 1}, "key": raw, "at": "fire"})

## All he knows how to cook.
static func dishes() -> Array: return Play.known().filter(func(r: Dictionary) -> bool: return r.get("at") == "fire")

static func rows(id: String) -> Array: return Play.S.cook[id].q if Play.S.cook.has(id) else []

## The one getting done just now, or null.
static func now(id: String) -> Variant:
	for r: Dictionary in rows(id): if r.n < r.of: return r
	return null

static func ready(id: String) -> int:
	var n := 0
	for r: Dictionary in rows(id): n += int(r.n - r.got)
	return n

static func left(id: String, it: String) -> int:
	var n := 0
	for r: Dictionary in rows(id): if r.it == it: n += int(r.of - r.n)
	return n

## How many of it he has enough for.
static func most(r: Dictionary) -> int:
	var n := 20
	for k: String in r.c: n = mini(n, Play.count(k) / int(r.c[k]))
	return n

## Lays so many of a dish over a fire, as many as he has what it takes for.
static func lay(id: String, r: Dictionary, n := 1) -> int:
	n = mini(n, most(r))
	if n < 1: return 0
	for i in n: Play.pay(r.c)
	if not Play.S.cook.has(id): Play.S.cook[id] = {"q": [], "t": 0.0}
	var q: Array = Play.S.cook[id].q
	if q and q[-1].it == r.it and q[-1].n < q[-1].of: q[-1].of += n
	else: q.append({"it": r.it, "of": n, "n": 0, "got": 0, "c": r.c.duplicate()})
	Snd.say("lay", 0.8)
	UI.dirty()
	Play.save()
	return n

## What is done goes into the bag, as much as there is room for.
static func take(id: String) -> int:
	var all := 0
	for r: Dictionary in rows(id).duplicate():
		var n := 0
		while r.got < r.n and Play.room(r.it):
			Play.give(r.it, 1, true)
			r.got += 1
			n += 1
		all += n
		if n:
			UI.toast(r.it, n)
			Play.did("cooked:" + r.it)
			Play.did("made:" + r.it)
		if r.got == r.of: rows(id).erase(r)
	_clean(id)
	if all:
		Snd.say("take", 0.7)
		UI.dirty()
		Play.save()
	return all

## What is not done yet of a dish comes off again, and what it took is his.
static func off(id: String, it: String) -> void:
	for r: Dictionary in rows(id).duplicate():
		if r.it != it or r.n == r.of: continue
		if is_same(r, now(id)): Play.S.cook[id].t = 0.0
		for i in int(r.of - r.n): for k: String in r.c: Play.give(k, int(r.c[k]))
		r.of = r.n
		if r.got == r.of: rows(id).erase(r)
	_clean(id)
	Snd.say("take", 0.5, 0.9)
	UI.dirty()
	Play.save()

## A hearth that is gone gives back all that was over it.
static func empty(id: String) -> void:
	for r: Dictionary in rows(id):
		if r.n > r.got: Play.give(r.it, int(r.n - r.got))
		for i in int(r.of - r.n): for k: String in r.c: Play.give(k, int(r.c[k]))
	Play.S.cook.erase(id)

## A night has gone.
static func done_all() -> void:
	for id: String in Play.S.cook:
		for r: Dictionary in rows(id): r.n = r.of
		Play.S.cook[id].t = 0.0

static func _clean(id: String) -> void:
	if Play.S.cook.has(id) and rows(id).is_empty(): Play.S.cook.erase(id)

## A save from when one roast at a time hung over a fire: {"it", "t"}, done after 14 seconds.
static func read(cook: Dictionary) -> void:
	for id: String in cook.keys():
		var o: Dictionary = cook[id]
		if o.has("q"): continue
		var raw: Array = Play.ITEM.keys().filter(func(k: String) -> bool: return Play.ITEM[k].get("raw") == o.get("it"))
		if raw.is_empty(): cook.erase(id)
		else: cook[id] = {"q": [{"it": o.it, "of": 1, "n": 1 if o.t >= 14.0 else 0, "got": 0, "c": {raw[0]: 1}}], "t": 0.0}

# ---------------------------------------------------------------- each frame

static func tick(dt: float) -> void:
	if Play.S.cook.is_empty() and _over.is_empty(): return
	var all := Play.fires()
	for id: String in _over.keys():
		if not all.any(func(f: Dictionary) -> bool: return f.id == id): _hang({"id": id}, "")      # his hearth was taken away
	for f: Dictionary in all:
		var c: Variant = Play.S.cook.get(f.id)
		var r: Variant = now(f.id) if c != null else null
		var last: Variant = r if r != null else rows(f.id)[-1] if c != null and rows(f.id) else null
		_hang(f, "" if last == null else "cauldron" if last.it in POT else "spitRaw" if r != null and (r.n == 0 or c.t < EACH * 0.6) else "spitDone")
		if r != null:
			c.t += dt
			if c.t >= EACH:
				c.t -= EACH
				r.n = mini(int(r.of), int(r.n) + (2 if Feats.won("cook") else 1))
				if now(f.id) == null: c.t = 0.0
				Snd.at("take", Vector3(f.x, f.y, f.z), 0.8 if r.n == r.of else 0.35)
				UI.dirty()
		var m: Variant = _over.get(f.id)
		if m != null and m.name != "cauldron": m.r.rotate_object_local(Vector3.RIGHT, dt * (0.9 if r != null else 0.15))

static func _hang(f: Dictionary, name: String) -> void:
	var m: Variant = _over.get(f.id)
	if m != null and m.name == name or m == null and name == "": return
	if m != null:
		m.g.queue_free()
		_over.erase(f.id)
	if name == "": return
	var g := Node3D.new()
	var it: Node3D = Main.it.things.one(name)
	g.add_child(it)
	if name != "cauldron":
		it.position.y = 0.62
		for x in [-0.6, 0.6]:
			var fork: Node3D = Main.it.things.one("spitFork")
			fork.position.x = x
			g.add_child(fork)
	Main.it.add_child(g)
	g.position = Vector3(f.x, f.y, f.z)
	g.scale = Vector3.ONE * float(f.get("k", 1.0))
	_over[f.id] = {"name": name, "g": g, "r": it}

# ---------------------------------------------------------------- what E does at a fire

static func at_fire(f: Dictionary, d: float, p: Vector3, add: Callable) -> void:
	if d > 2.3 or absf(f.y - p.y) > 1.0: return
	var n := ready(f.id)
	if n:
		var roast := rows(f.id).all(func(r: Dictionary) -> bool: return r.n == r.got or not r.it in POT)
		add.call(("Take the roast" if roast else "Take the food") + ("" if n == 1 else "  %d" % n), f.x, f.y + 1.25, f.z, d - 1.6, take.bind(f.id))
		return
	var L := dishes()
	if L.is_empty(): return
	var can: bool = L.any(func(r: Dictionary) -> bool: return Play.can(r.c))
	var learns: bool = f.get("big") and int(f.get("l", 0)) != 3 and Ch1.pot_has_more()
	add.call("Cook at the fire", f.x, f.y + 1.25, f.z, d + (1.5 if learns else -1.4 if can else 0.4), open.bind(f.id))

static func open(id: String) -> void:
	if UI.is_open() == "bag": UI.shut(true)
	UI.open("bag", "fire:" + id)
