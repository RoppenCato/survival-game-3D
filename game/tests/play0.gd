extends Bot
## Chapter 0 from waking by the wreck to the big island's shore, with nothing given: what he has he has gathered, made, felled, hunted and built.
## One part by itself, with what he has by then given him:   only=shore | house | boar | deer | night | row

const PARTS := ["shore", "house", "boar", "deer", "night", "row"]

## What he has when a part is played by itself; the whole run gives him nothing.
const GIVEN := {
	"house": {"q": "shore", "bag": {"stoneAxe": 1, "stonePick": 1, "woodSword": 1}},
	"boar": {"q": "meat", "whole": true, "bag": {"stoneAxe": 1, "woodSword": 1}},
	"deer": {"q": "deer", "whole": true, "bag": {"stoneAxe": 1, "woodSword": 1, "leather": 4, "sinew": 2, "wood": 14}},
	"night": {"q": "deer", "whole": true, "bag": {"stoneAxe": 1, "roastVenison": 1}},
	"row": {"q": "boat", "whole": true, "bag": {"stoneAxe": 1, "roastBoar": 2}},
}

func play() -> void:
	var only: String = main.args.get("only", "")
	if only == "":
		for p in PARTS:
			say("== " + p)
			if not await call("_" + p): return
		return
	for p in only.split(","):
		say("== %s, by itself" % p)
		await _given(GIVEN.get(p, {}))
		await call("_" + p)

func _given(o: Dictionary) -> void:
	if o.is_empty(): return
	Play.S.seen.woke = 1
	Play.S.q = o.q
	for it in o.bag: Play.give(it, o.bag[it], true)
	if o.get("whole"):
		Play.S.mend = [HisWall.GAP]
	Quests.skip_chapter(0) if o.q in ["east", "done"] else Quests.look(true)
	Play.settle()
	await step(5)
	await tp(-3, 36, -3, 30)

func _shore() -> bool:
	await secs(6.0)
	await pic("wake", {"yaw": 2.4, "pitch": 0.25, "dist": 4.0})
	await gather("wood", 8, ["branch", "wreck", "drift"])
	await gather("stone", 5, ["loose"])
	await make("stoneAxe")
	await make("stonePick")
	await make("woodSword")
	await gather("fiber", 3, ["grass", "bush"])
	say("tools: " + bag())
	await go(-3, 34, 3.0, 90.0)
	return want(Play.count("stoneAxe") == 1 and Play.count("woodSword") == 1, "he has an axe and a sword, quests: " + _open())

func _house() -> bool:
	await _arnor()
	if not want(Play.S.q == "house", "Arnor asked for his house: " + _open()): return false
	await _mend()
	await _arnor()
	if not want(Play.S.q == "meat", "the wood is his, and he asks for a boar: " + _open()): return false
	await _wall_shut()
	return true

func _boar() -> bool:
	await _hunt_boar()
	await _roast("boarMeat")
	await _arnor()
	return want(Play.S.q == "deer", "he asks for a deer: " + _open())

func _deer() -> bool:
	await _bow()
	await _hunt_deer()
	await _roast("venison")
	return want(Play.count("roastVenison") > 0, "roast venison in the bag")

func _night() -> bool:
	await _arnor()
	await secs(3.0)
	if not want(Play.S.q == "sleep", "evening, at %.1f, Arnor by the %s" % [Play.S.day.t, main.smith.at]): return false
	await go(main.smith.x - 3.0, main.smith.z + 1.5, 1.2, 20.0)
	look(main.smith.x, main.smith.z)
	await pic("evening", {"dist": 5.0, "pitch": 0.15})
	await _sleep()
	return want(Play.S.q == "boat", "morning of day %d, at %.1f" % [Play.S.day.n, Play.S.day.t])

func _row() -> bool:
	await go(0, 33, 2.0, 20.0)
	await _arnor()
	if not want(Play.S.q == "east", "the boat is his: " + _open()): return false
	await _cross()
	want(Play.S.q == "done", "he stands on the big island")
	return want(Play.S.did.has("seen:brynjasmark") or await _to_village(), "Brynjasmark found: " + _open())

func _open() -> String: return ", ".join(Quests.open_list().map(func(q): return q.title))

func _arnor() -> void:
	var A = main.smith
	for i in 5:
		if A.d > 2.4: await go(A.x, A.z, 2.0, 40.0, func(): return A.d < 2.2)
	look(A.x, A.z)
	await step(6)
	await talk()

func _in_house() -> bool: return absf(h().p.x) < 3.4 and h().p.z > 19.7 and h().p.z < 28.3

func _out() -> void:   # by the door
	if not _in_house(): return
	await go(0.75, 26.5, 0.8, 10.0)
	await go(0.75, 31.5, 1.2, 10.0)

# ---- the wall ----

func _stock(w: int, f: int) -> void:
	if Play.count("wood") >= w and Play.count("fiber") >= f: return
	if main.hands.build: tap(KEY_B)
	if Play.count("wood") < w: await wood(w + 8)
	if Play.count("fiber") < f: await gather("fiber", f + 9, ["grass", "bush"])

## The eye is brought to look straight at a point.
func _see(x: float, y: float, z: float) -> void:
	for i in 40:
		await step()
		var c: Vector3 = main.cam.global_position
		var d: Vector3 = -main.cam.global_basis.z
		var to := Vector3(x, y, z) - c
		var dy := wrapf(atan2(to.x, to.z) - atan2(d.x, d.z), -PI, PI)
		var dp := asin(to.normalized().y) - asin(d.y)
		main.view.yaw += dy * 0.8
		main.view.pitch = clampf(main.view.pitch - dp * 0.8, -1.05, 1.45)      # as far as the mouse lets him, no further
		if absf(dy) < 0.004 and absf(dp) < 0.004: break
	await step(2)

## The wood for the last of his wall, brought to him; he closes it while one looks on.
func _mend() -> void:
	want(Houses.mends.filter(func(m): return not m.on).size() == 1 and Build.lacks().is_empty(), "his house is whole but for one length of wall")
	want(main.smith.at == "wall", "and he stands at it: " + main.smith.at)
	await pic("gap", {"dist": 5.0, "pitch": 0.1})
	await _stock(HisWall.WOOD, 0)
	say("for the wall: " + bag())

func _wall_shut() -> void:
	await secs(3.4)
	want(Play.mended_all() and Houses.mends.all(func(m): return m.on), "the wall is closed")
	await go(-9, 31, 1.5, 25.0)
	look(0, 24)
	await pic("mended", {"dist": 9.0, "pitch": 0.2})

# ---- beasts ----

func _beast(k: String) -> Variant:
	var l: Array = Beasts.list.filter(func(b): return b.k == k and b.alive and not b.wait > 0)
	l.sort_custom(func(a, b): return dist(a.x, a.z) < dist(b.x, b.z))
	return l[0] if l else null

func _hunt_boar() -> void:
	await hand("woodSword")
	var b = _beast("boar")
	if b == null:
		say("!! no boar")
		return
	await go(b.x, b.z, 6.0, 90.0)
	var hp: float = Play.S.hp
	var t0 := secs_played
	var blows := 0
	var guard := false
	while b.alive and secs_played - t0 < 60.0 and not h().down:
		look(b.x, b.z)
		var d := dist(b.x, b.z)
		var comes: bool = b.st in ["charge", "gore"]      # its rush, and the toss of its head close by
		if comes and d < 3.0 and not guard:
			button(MOUSE_BUTTON_RIGHT)
			guard = true
		elif not comes and guard:
			button(MOUSE_BUTTON_RIGHT, false)
			guard = false
		key(KEY_W, d > 1.9 and not b.st in ["charge", "warn"])
		if d < 2.1 and not comes and h().one.is_empty():
			click()
			blows += 1
			if blows == 3: await pic("strike")
		await step()
	button(MOUSE_BUTTON_RIGHT, false)
	key(KEY_W, false)
	want(not b.alive, "the boar is dead after %.0f s and %d blows; he lost %.0f" % [secs_played - t0, blows, hp - Play.S.hp])
	await secs(1.2)
	await _haul(b)

func _haul(b: Variant) -> void:
	await _out()
	await go(b.x, b.z, 1.2, 40.0)
	look(b.x, b.z)
	await secs(1.0)
	if not await use("Take it up"): say("!! cannot take it up: " + label())
	await idle()
	await secs(0.7)
	await pic("carry_" + b.k, {"yaw": 2.5, "pitch": 0.1, "dist": 4.0})
	var t: Dictionary = Things.tables[0]
	for i in 6:
		if dist(t.x, t.z) < 2.3 and Fight.carrying(): break
		if not Fight.carrying():
			say("   dropped it, hp %.0f" % Play.S.hp)
			await go(b.x, b.z, 1.2, 40.0)
			look(b.x, b.z)
			await use("Take it up")
			await idle()
		await go(t.x, t.z, 2.1, 60.0, func(): return Fight.carrying() == null)
	look(t.x, t.z)
	await step(4)
	if not await use("Lay it"): say("!! cannot lay it: " + label())
	await secs(0.5)
	await pic("table_" + b.k, {"pitch": 0.4, "dist": 4.0})
	if not await use("Butcher"): say("!! cannot butcher: " + label())
	await secs(3.4)
	say("butchered: " + bag())

func _roast(it: String) -> void:
	var f: Dictionary = Things.fire
	if Play.count("berries") < 4: await gather("berries", 4, ["berry"])      # a roast takes four (Robin, 2026-12-30)
	for i in 3:
		if dist(f.x, f.z) > 1.9: await go(f.x, f.z, 1.8, 30.0)
	look(f.x, f.z)
	await step(4)
	if not await cook(Play.ITEM[it].raw):
		say("!! cannot roast %s: %s" % [it, label()])
		return
	await secs(4.0)
	await pic("roast_" + it, {"pitch": 0.35, "dist": 3.6})
	await secs(11.0)
	if not await use("Take the roast"): say("!! no roast: " + label())
	await step(8)

func _bow() -> void:
	var w: Dictionary = Things.benches[0]
	if Play.count("wood") < 8: await wood(14)
	await gather("fiber", 6, ["grass", "bush"])
	await go(w.x, w.z, 1.8, 60.0)
	for it in ["bow", "quiver", "arrow", "arrow"]: await make(it)
	tap(KEY_TAB)
	await step(3)
	await pic("bag")
	tap(KEY_TAB)
	await step(3)
	say("%s; worn %s" % [bag(), Play.S.gear])

func _hunt_deer() -> void:
	for tries in 9:
		if Play.count("venison"): return
		await hand("bow")
		var b = _beast("deer")
		await _out()
		for i in 6:
			if dist(b.x, b.z) > 28.0: await go(b.x, b.z, 26.0, 20.0, func(): return dist(b.x, b.z) < 27.0)
		tap(KEY_C)
		key(KEY_W)
		var t := secs_played
		while dist(b.x, b.z) > 15.0 - tries % 4 * 2 and secs_played - t < 50.0:
			look(b.x, b.z)
			await step()
		key(KEY_W, false)
		for side in [KEY_D, KEY_A]:      # a trunk between them: he steps aside until he sees her, as anybody would (nine arrows went into one spruce)
			t = secs_played
			while _hidden(b) and secs_played - t < (4.0 if side == KEY_D else 9.0):
				key(side)
				look(b.x, b.z)
				await step()
			key(side, false)
		say("deer %s at %.0f m%s" % [b.st, dist(b.x, b.z), ", behind a tree" if _hidden(b) else ""])
		button(MOUSE_BUTTON_RIGHT)
		for i in 58:
			var c: Vector3 = main.cam.global_position
			var to := Vector3(b.x, b.y + b.K.tall * 0.62, b.z) - c
			main.view.yaw = atan2(to.x, to.z)
			main.view.pitch = atan2(-to.y, Vector2(to.x, to.z).length())
			await step()
		await pic("aim%d" % tries)
		click()
		await secs(1.2)
		button(MOUSE_BUTTON_RIGHT, false)
		say("deer %s, arrows %d" % ["lives, %.0f left, %s" % [b.hp, b.st] if b.alive else "dead", Play.S.arrows])
		if main.hands.sneak_on: tap(KEY_C)
		if not b.alive: await _haul(b)
	want(Play.count("venison") > 0, "venison in the bag")

func _hidden(b: Variant) -> bool: return not Flight.hits(h().p + Vector3.UP * 1.45, Vector3(b.x, b.y + b.K.tall * 0.62, b.z)).is_empty()

func _sleep() -> void:
	var b: Dictionary = Things.beds[0]
	await go(0.75, 31.5, 1.2, 40.0)
	await go(0.75, 26.5, 0.8, 20.0)
	await go(b.x, b.z, 1.2, 25.0)
	look(b.x, b.z)
	await step(4)
	if not await use("Sleep till morning"): say("!! no sleep: " + label())
	await step(6)
	await pic("lie", {"pitch": 0.7, "dist": 3.0})
	await until(func(): return UI.fading == null and Play.S.q == "boat", 12.0)
	await secs(3.0)
	await pic("morning")

const SEA := 12.0
## How many squares of open water it is from each to the landing by a place.
func _sea_to(at: Vector2) -> Dictionary:
	var o := {}
	var ring := []
	for x in range(-45, 46):
		for z in range(-45, 46):
			var q := Vector2i(roundi(at.x / SEA) + x, roundi(at.y / SEA) + z)
			var c := Land.coast(q.x * SEA, q.y * SEA)
			if c < -6.0 and c > -22.0 and Vector2(x, z).length() * SEA < 190.0: ring.append(q)
	ring.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return (Vector2(a) * SEA).distance_to(at) < (Vector2(b) * SEA).distance_to(at))
	ring = ring.slice(0, 6)
	for q: Vector2i in ring: o[q] = 0
	while ring:
		var next := []
		for q: Vector2i in ring:
			for s: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var n := q + s
				if o.has(n) or absi(n.x) > 120 or absi(n.y) > 120 or Land.coast(n.x * SEA, n.y * SEA) > -7.0: continue
				o[n] = o[q] + 1
				next.append(n)
		ring = next
	return o

func _course(sea: Dictionary, bo: Variant) -> float:
	var at := Vector2i(roundi(bo.x / SEA), roundi(bo.z / SEA))
	var best := at
	var m := INF
	for x in range(-2, 3):
		for z in range(-2, 3):
			var q := at + Vector2i(x, z)
			if not sea.has(q) or q == at or not sea.has(at + Vector2i(roundi(x / 2.0), roundi(z / 2.0))) and sea.has(at): continue
			var v: float = sea[q] + 0.1 * Vector2(q * SEA).distance_to(Vector2(bo.x, bo.z)) / SEA
			if v < m:
				m = v
				best = q
	return atan2(best.x * SEA - bo.x, best.y * SEA - bo.z)

func _cross() -> void:
	var bo = Boat.at()
	await go(bo.x, bo.z, 2.5, 60.0)
	look(bo.x, bo.z)
	await step(4)
	await pic("boatside", {"dist": 7.0, "pitch": 0.25})
	var a = Play.what()
	if a == null or not await use(a.label) or not Play.S.aboard: say("!! cannot board: %s at %.1f" % [label(), dist(bo.x, bo.z)])
	await secs(1.0)
	key(KEY_W)
	var t := 0
	var sea := _sea_to(green())      # out of the bay and round its point, then east, as the water lies
	var there := false
	while Play.S.aboard == 1 and t < 9000:
		t += 1
		there = sea.get(Vector2i(roundi(bo.x / SEA), roundi(bo.z / SEA)), 99) < 2 or there and Land.coast(bo.x, bo.z) > -8.0      # (the last metres to the beach are no sea of his)
		if absf(bo.v) < 1.2 and t > 400 and there and await use("Step ashore"): break
		var to: float = atan2(green().x - bo.x, green().y - bo.z) if there else _course(sea, bo)
		var d := wrapf(to - bo.yaw, -PI, PI)
		key(KEY_A, d > 0.12)
		key(KEY_D, d < -0.12)
		await step()
		if t == 200: await pic("row", {"yaw": 0.9, "dist": 6.0, "pitch": 0.2})
		if t % 900 == 0: say("   the boat at %.0f, %.0f, speed %.1f" % [bo.x, bo.z, bo.v])
	key(KEY_W, false)
	key(KEY_A, false)
	key(KEY_D, false)
	say("ashore at %.0f, %.0f after %.0f s" % [h().p.x, h().p.z, t * F])
	await secs(2.0)
	if Play.S.q == "east": await go(green().x, green().y, 6.0, 90.0, func(): return Play.S.q != "east")
	await pic("landed")

func _to_village() -> bool:
	await go(green().x, green().y, 6.0, 90.0, func(): return Play.S.did.has("seen:brynjasmark"))
	await secs(1.0)
	await pic("village")
	return Play.S.did.has("seen:brynjasmark")
