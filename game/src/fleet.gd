class_name Fleet
extends RefCounted
## His ships, each with a name, a look, her fittings, what lies in her and where she is (Robin, 2026-10-22: several ships, each stays where it was left and can be called to any of your yards;
## never lost). Only what is saved: how they float and sail is src/ship.gd's, how they are built src/shipyard.gd's.
##
## S.fleet: {list, at: the one he had to do with last, n: the last number given}. One ship: {id, kind (Keels.KIND), name, look, fit, hold: [shapes], x, z, yaw, laid: how many of Keels.STEPS stand,
## slip: [x, z] of the yard she is built at, water: which water she lies in}. S.fleet.v: 2 since the faering is the first ship and what she wears is bought a thing at a time (2026-12-30).

static func _s() -> Dictionary:
	if not Play.S.has("fleet") or not Play.S.fleet.has("list"): Play.S.fleet = {"list": [], "at": 0, "n": 0, "v": 2}
	if int(Play.S.fleet.get("v", 1)) < 2:
		Play.S.fleet.v = 2
		_older()
	return Play.S.fleet

## A save from when the karve of home water was the first ship and was launched in red stripes with shields along her rail: whoever has begun one keeps her, what he could give her then, and what he has learnt.
static func _older() -> void:
	for r: Dictionary in Play.S.fleet.list:      # a karve he only thought of, nothing laid: it is a faering he will build there
		if r.kind == "karve" and int(r.laid) < 1 and not r.has("x"): r.merge({"kind": "faering", "look": Keels.PLAIN.duplicate(), "fit": "none"}, true)
	if Play.S.fleet.list.all(func(r: Dictionary) -> bool: return int(r.laid) < 1 and not r.has("x")): return
	for k in ["x_red", "x_stripes", "x_shields", "x_strake", "x_blacktar"]: Play.S.held[k] = 1

static func list() -> Array: return _s().list

static func of(id: int) -> Variant:
	for r: Dictionary in list(): if int(r.id) == id: return r
	return null

## Which water he is in now (Keith's Waters): the ships of the others lie there till he comes again.
static func water() -> String: return str(Play.S.get("water", "")) if Play.S.get("water") else "home"
static func here(r: Dictionary) -> bool: return str(r.get("water", "home")) == water()

## He sails to another water: the ship at hand comes with him (Crossing.over).
static func along(S: Dictionary, to: String) -> void:
	var F: Dictionary = S.get("fleet", {})
	for r: Dictionary in F.get("list", []): if int(r.id) == int(F.at): r.water = to

static func floats(r: Dictionary) -> bool: return int(r.laid) >= Keels.DONE and r.has("x")

## A new one, nothing of her built yet.
static func add(kind: String, look := {}, name := "", fit := "none") -> Dictionary:
	var s := _s()
	s.n = int(s.n) + 1
	var l: Dictionary = first_look(kind)
	l.merge(look, true)
	var r := {"id": s.n, "kind": kind, "name": name if name else roll(kind), "look": l, "fit": fit, "fits": [], "hold": [], "laid": 0, "water": water()}
	s.list.append(r)
	return r

static func forget(r: Dictionary) -> void:
	for i in range(list().size() - 1, -1, -1): if int(list()[i].id) == int(r.id): list().remove_at(i)

## As his are launched, all alike: undyed cloth, a bare rail, a plain stem.
static func first_look(_kind: String) -> Dictionary: return Keels.PLAIN.duplicate()

## She that is being built at a yard, or null.
static func at_yard(p: Variant) -> Variant:
	for r: Dictionary in list():
		if int(r.laid) < Keels.DONE and r.get("slip") and here(r) and Vector2(r.slip[0] - p.x, r.slip[1] - p.z).length() < 2.5: return r
	return null

## The small karve of chapter 1 was kept by itself (S.c1.ship: n 0 to 3, x, z, yaw, look): she becomes one of his ships, with what she wore. Whoever writes that record anew
## (a start from chapter 2, a test) gives him that ship.
static func adopt() -> void:
	var c: Dictionary = Ch1.c()
	var s = c.get("ship")
	if not s is Dictionary or s.has("id") or int(s.get("n", 0)) < 1: return
	var n := int(s.n)
	for i in range(list().size() - 1, -1, -1): if list()[i].get("first"): list().remove_at(i)
	var wore: Dictionary = Keels.LOOK.duplicate()
	wore.merge(s.get("look", {}), true)
	var r := add("karve", wore)
	r.first = true
	r.laid = [0, 1, 5, Keels.DONE][mini(n, 3)]
	_older()
	if s.has("x"): r.merge({"x": s.x, "z": s.z, "yaw": s.yaw}, true)
	if n < 3:
		var p = Ship._slip()
		if p: r.slip = [p.x, p.z]
	_s().at = r.id
	c.ship = {"n": n, "id": r.id}

## Whether one of his is more than the first ship: so those ask who want to see a longer keel. The karve of an old save, built in home water, does not count (Wayne, QA).
static func greater() -> bool: return list().any(func(r: Dictionary) -> bool: return r.kind != "faering" and not r.get("first") and int(r.laid) >= Keels.DONE)

## How far his first ship has come, as the quests ask it: 1 her keel, 2 her sides and deck, 3 one floats.
static func stage() -> int:
	adopt()
	var best := 0
	for r: Dictionary in list(): best = maxi(best, stage_of(int(r.laid)))
	return best

static func stage_of(laid: int) -> int: return 3 if laid >= Keels.DONE else 2 if laid >= 5 else 1 if laid >= 1 else 0

# ---------------------------------------------------------------- names

static var _names := {}
## A name none of his has yet.
static func pool(kind: String) -> Array:
	if _names.is_empty(): _names = JSON.parse_string(FileAccess.get_file_as_string("res://text/ships.json"))
	return _names.get(kind, []) + _names.any

static func roll(kind: String) -> String:
	var names := pool(kind)
	var free := names.filter(func(n: String) -> bool: return not list().any(func(r): return r.name == n))
	return str((free if free.size() else names).pick_random())

## What he has written, or what she was called before it.
static func call_her(r: Dictionary, name: String) -> void:
	var n := " ".join(name.split(" ", false)).left(22)
	if n: r.name = n
