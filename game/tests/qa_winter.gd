extends Bot
## Winter (Terry, QA): what the ice does to what was begun before it, and to a save, a fall and the spring.
##   sh tools/run.sh bot=qa_winter only=load,boat,... out=C:/folder      every part sets up what it needs by itself

const PARTS := ["load", "under", "boat", "ship", "spring", "carried", "heaps", "arrows", "fall", "pier", "launch", "stranded"]

static var _leg := ""            ## what the world was set up anew for
static var _was := {}

func play() -> void:
	var parts: PackedStringArray = main.args.get("only", ",".join(PARTS)).split(",")
	if _leg:
		Play.trial = false
		var l := _leg
		_leg = ""
		await call("_%s_after" % l)
	for p in parts:
		if _was.has("done_" + p): continue
		_was["done_" + p] = 1
		say("== " + p)
		_afresh()
		await call("_" + p)
		if _leg: return

func _afresh() -> void:
	UI.shut()
	Play.hush()
	if Fight.carrying(): Fight.set_down()
	Fight.calm(true)
	Hull._way = null
	Build.clear()
	Play.chapter_one()
	Ship.it._afloat()      # his ships of the part before are gone
	Play.S.p = null
	Play.settle()
	Lying.start()
	h().fixed = null
	h().down = false
	h().one = {}
	Play.S.day.t = 11.0

## Winter as the game brings it: the season alone is turned, and the ice grows.
func _season(s: String) -> void:
	Play.S.season = s
	await secs(13.0)

func _leave_and_load(leg: String) -> void:
	Play.trial = true
	Play.slot = 72
	Play.save()
	_leg = leg
	Main.pending = {"slot": 72}
	get_tree().reload_current_scene()

## A place on the sea round the big island where f holds, and how it is there.
func _sea(f: Callable, most := 420) -> Vector2:
	for a in 90:
		for r in range(150, most, 2):
			var q := green() + Vector2(sin(a * TAU / 90.0), cos(a * TAU / 90.0)) * r
			if f.call(q): return q
	say("!! no such place")
	return green()

func _thick(q: Vector2) -> bool: return Ice.at(q.x, q.y) > 0.75 and Ice.off(q.x, q.y) > 8.0 and Land.height(q.x, q.y) < -2.0

# ---- a save on the ice ----

func _load() -> void:
	await _season("winter")
	var q := _sea(_thick)
	await tp(q.x, q.y)
	await secs(1.0)
	want(Ice.over() and not h().swim, "he stands on ice of %.2f, %.0f m from land" % [Ice.at(q.x, q.y), Ice.off(q.x, q.y)])
	Ice.mark(q.x + 1.0, q.y, 1.2, 4)
	Ice.cut(q.x + 2.0, q.y)
	await secs(0.5)
	_was.hp = Play.S.hp
	_was.at = q
	await _leave_and_load("load")

func _load_after() -> void:
	say("first frame: swims %s, y %.2f, ice %.2f, grown %.2f, marks %d" % [h().swim, h().p.y, Ice.at(h().p.x, h().p.z), Ice.grown, Ice._marks.size()])
	var under := 0
	for i in 60:
		await step()
		if h().swim or h().p.y < -0.3: under += 1
	say("at %.1f, %.1f (left at %.1f, %.1f), world \"%s\", the ground %.2f, ice %.2f, on %s" % [h().p.x, h().p.z, _was.at.x, _was.at.y, Waters.world, Land.height(h().p.x, h().p.z), Ice.at(h().p.x, h().p.z), h().get("on")])
	want(under == 0 and Ice.over(), "loaded, he stands on the ice he stood on (%d frames of 60 in the water): y %.2f, health %.0f of %.0f" % [under, h().p.y, Play.S.hp, _was.hp])
	want(dist(_was.at.x, _was.at.y) < 0.5, "and where he stood")
	want(Ice._job < 0 or Ice.it._mat != null, "the ice is drawn")

# ---- a save in the winter water ----

func _under() -> void:
	await _season("winter")
	var q := _sea(_thick)
	await tp(q.x, q.y)
	await secs(0.5)
	Ice.hole(q.x, q.y, 0.92)
	await secs(1.5)
	want(h().swim, "in the water: y %.2f" % h().p.y)
	_was.hp = Play.S.hp
	await _leave_and_load("under")

func _under_after() -> void:
	await secs(2.0)
	say("after the load: swims %s, y %.2f, health %.0f, was %.0f" % [h().swim, h().p.y, Play.S.hp, _was.hp])
	key(KEY_W)
	var t := 0.0
	while not Ice.over() and t < 20.0:
		await step()
		t += F
	key(KEY_W, false)
	want(Ice.over() and not h().down, "he is up on the ice after %.1f s of swimming, health %.0f" % [t, Play.S.hp])

# ---- a boat out at sea when it freezes ----

func _boat() -> void:
	Boat.b.x += 0.0
	await tp(Boat.b.x + 1.5, Boat.b.z)
	Boat.board()
	await secs(1.0)
	want(Play.S.aboard == 1, "he sits at the oars")
	var q := _sea(func(q): return Land.coast(q.x, q.y) < -20.0 and Ice._sea(q.x, q.y) > 0.5)
	Boat.b.x = q.x
	Boat.b.z = q.y
	Boat.b.y = NAN
	await secs(1.0)
	await _season("winter")
	want(Frost.holds(Boat.b.x, Boat.b.z), "the sea is ice where she lies: %.2f, %.0f m from land" % [Ice.at(Boat.b.x, Boat.b.z), Ice.off(Boat.b.x, Boat.b.z)])
	var a := Vector2(Boat.b.x, Boat.b.z)
	say("she was put at %s, coast %.1f, off %.1f; is at %s, coast %.1f" % [q, Land.coast(q.x, q.y), Ice.off(q.x, q.y), a, Land.coast(a.x, a.y)])
	key(KEY_W)
	await secs(6.0)
	key(KEY_W, false)
	await secs(1.0)
	var went := a.distance_to(Vector2(Boat.b.x, Boat.b.z))
	want(went < 0.6, "six seconds at the oars in the ice: she went %.1f m" % went)
	await pic("boat", {"dist": 6.0, "pitch": 0.35})
	say("E says " + label())
	if want(label().begins_with("Step"), "he can leave her: " + label()):
		tap(KEY_E)
		await secs(2.0)
		want(not Play.S.aboard and Ice.over(), "out on the ice beside her: aboard %s, y %.2f, ice %.2f" % [Play.S.aboard, h().p.y, Ice.at(h().p.x, h().p.z)])
	want(Boat.near(h().p) == null, "she is frozen in till spring")
	var s := Vector2(Boat.b.x, Boat.b.z)
	await _season("spring")
	await secs(40.0)
	want(Land.coast(Boat.b.x, Boat.b.z) > -11.0 and absf(Play.S.boat.x - Boat.b.x) < 0.1, "in spring she comes in to where he can take her: coast %.1f, %.0f m from where she froze" % [Land.coast(Boat.b.x, Boat.b.z), s.distance_to(Vector2(Boat.b.x, Boat.b.z))])

# ---- the ship out at sea when it freezes ----

func _ship_afloat() -> void:
	var b := Boat.b
	Ch1.c().ship = {"n": 3, "x": b.x + 9.0 * sin(b.yaw), "z": b.z + 9.0 * cos(b.yaw), "yaw": b.yaw}
	Ship.it._afloat()

func _ship() -> void:
	_ship_afloat()
	await secs(0.5)
	var q := _sea(func(q): return Land.coast(q.x, q.y) < -40.0 and Land.coast(q.x, q.y) > -45.0)
	Ship.b.x = q.x
	Ship.b.z = q.y
	Ship.b.y = NAN
	Ship.b.float_(1.0)
	h().p = Vector3(q.x + 1.0, Ship.b.y + 0.3, q.y)
	Ship.board()
	await secs(3.5)
	want(Play.S.aboard == 3, "he stands at the helm")
	tap(KEY_W)
	tap(KEY_W)
	await secs(6.0)
	say("under sail she makes %.1f" % Ship.b.v)
	await _season("winter")
	var a := Vector2(Ship.b.x, Ship.b.z)
	tap(KEY_W)
	tap(KEY_W)
	await secs(6.0)
	var went := a.distance_to(Vector2(Ship.b.x, Ship.b.z))
	want(went < 1.0, "in the ice (%.2f, %.0f m from land) she went %.1f m in six seconds" % [Ice.at(Ship.b.x, Ship.b.z), Ice.off(Ship.b.x, Ship.b.z), went])
	await pic("ship", {"dist": 14.0, "pitch": 0.3})
	if want(label().begins_with("Step"), "he can leave her: " + label()):
		tap(KEY_E)
		await secs(5.0)
		want(not Play.S.aboard and (Ice.over() or Land.coast(h().p.x, h().p.z) > -2.0), "out beside her: aboard %s, y %.2f, ice %.2f" % [Play.S.aboard, h().p.y, Ice.at(h().p.x, h().p.z)])

# ---- spring while he stands far out ----

func _spring() -> void:
	for far in [30.0, 90.0, 150.0]:
		_afresh()
		await _season("winter")
		var q := _sea(func(q): return absf(Ice.off(q.x, q.y) - far) < 3.0 and Ice.at(q.x, q.y) > 0.3, 640)      # beyond the skerries: nearer there is no place 150 m from land
		await tp(q.x, q.y)
		await secs(1.0)
		say("he stands %.0f m from land on ice of %.2f, coast %.1f" % [Ice.off(q.x, q.y), Ice.at(q.x, q.y), Land.coast(q.x, q.y)])
		Play.S.season = "spring"
		var t := 0.0
		var wet := 0.0
		var most := 0.0
		while t < 80.0 and not (Land.coast(h().p.x, h().p.z) > -11.0 and Ice.grown <= 0.0) and not h().down:
			var a := Vector2(h().p.x, h().p.z)
			await step()
			t += F
			if h().swim: wet += F
			most = maxf(most, a.distance_to(Vector2(h().p.x, h().p.z)) / F)
		want(not h().down and t < 79.0, "after %.0f s he is within a swim of land (coast %.1f), %.0f s in the water, health %.0f, at most %.1f m/s" % [t, Land.coast(h().p.x, h().p.z), wet, Play.S.hp, most])

# ---- a beast carried through the ice, and one that lies on it in spring ----

func _thin(q: Vector2) -> bool: return Ice.at(q.x, q.y) > 0.16 and Ice.at(q.x, q.y) < 0.24 and Land.height(q.x, q.y) < -2.0

func _carried() -> void:
	await _season("winter")
	var q := _sea(_thin)
	await tp(q.x, q.y)
	await secs(0.5)
	var b := Beasts.make("deer", q.x + 1.2, q.y, {"once": true})
	b.p.y = Ice.y(b.p.x, b.p.z)
	b.hurt(999.0, h().p, 0.2)
	await secs(3.0)
	say("dead on the ice: y %.2f, state %s" % [b.p.y, b.st])
	await tp(b.p.x, b.p.z + 1.2, b.p.x, b.p.z)
	if want(await use("Take it up"), "he takes it up: " + label()):
		await idle()
		want(Fight.carrying() != null, "on his shoulders")
		Ice.strain = 0.97
		key(KEY_W)
		await until(func():      # to and fro where it is thin: straight on he came off it, onto ice that bears
			if dist(q.x, q.y) > 0.8: look(q.x, q.y)
			return h().swim, 8.0)
		key(KEY_W, false)
		want(h().swim, "through the ice with it")
		await secs(0.5)
		want(Fight.carrying() == null and b.p.y > -0.3, "it lies on the ice: y %.2f, ice %.2f, %.1f m from him%s" % [b.p.y, Ice.at(b.p.x, b.p.z), b.p.distance_to(h().p), ", still on his shoulders" if Fight.carrying() else ""])
	Play.S.season = "spring"
	await secs(14.0)
	say("in spring it lies at y %.2f (sea bed %.2f), state %s" % [b.p.y if is_instance_valid(b) else NAN, Land.height(q.x, q.y), b.st if is_instance_valid(b) else "gone"])

# ---- what lies on the ice when it goes ----

func _heaps() -> void:
	await _season("winter")
	var q := _sea(_thick)
	await tp(q.x, q.y)
	await secs(0.5)
	Lying.add("boarMeat", 3)
	await step(3)
	var y: float = Play.S.lying[0].y
	want(label().begins_with("Pick up"), "it lies on the ice at %.2f: %s" % [y, label()])
	_was.heap = Vector2(Play.S.lying[0].x, Play.S.lying[0].z)
	await tp(green().x, green().y)
	await _season("spring")
	var l: Array = Play.S.lying
	if not want(l.size() == 1, "it is there in spring"): return
	var s := Sea.level(l[0].x, l[0].z)
	want(Land.coast(l[0].x, l[0].z) > -11.0 or not Land.height(l[0].x, l[0].z) < -0.9, "where he can come to it: coast %.1f, y %.2f, sea %.2f" % [Land.coast(l[0].x, l[0].z), l[0].y, s])

# ---- arrows ----

func _arrows() -> void:
	await _season("winter")
	var q := _sea(_thick)
	await tp(q.x, q.y)
	await hand("bow")
	for i in 4:
		main.view.yaw = i * 1.4
		main.view.pitch = 0.1 + 0.12 * i
		button(MOUSE_BUTTON_RIGHT)
		await secs(1.4)
		click()
		await secs(0.1)
		button(MOUSE_BUTTON_RIGHT, false)
		await secs(2.0)
	var l := Fight._arrows.filter(func(a): return a.get("stuck", false))
	want(l.size() == 4, "four arrows shot low over the ice stand in it: %s" % [Fight._arrows.map(func(a): return [a.p, a.get("stuck")])])

# ---- a fall in winter on another island, his boat frozen in at home ----

func _fall() -> void:
	await _season("winter")
	Play.S.boat = {"x": Boat.b.x, "z": Boat.b.z, "yaw": Boat.b.yaw}
	var lay := Vector2(Boat.b.x, Boat.b.z)
	await tp(green().x, green().y)
	Play.S.hp = 0.0
	Play.die()
	await secs(6.0)
	want(not h().down and Land.coast(h().p.x, h().p.z) > 0.0, "he wakes on dry land at %.0f, %.0f" % [h().p.x, h().p.z])
	say("his boat at %.0f, %.0f, he at %.0f, %.0f; she is held: %s" % [Boat.b.x, Boat.b.z, h().p.x, h().p.z, Frost.holds(Boat.b.x, Boat.b.z)])
	want(lay.distance_to(Vector2(Boat.b.x, Boat.b.z)) < 1.0, "no boat drifts through the ice: she lies where she froze")
	await _season("spring")
	await secs(2.0)
	want(Land.land_at(Boat.b.x, Boat.b.z) == Land.land_at(h().p.x, h().p.z), "in spring she has come in by him: %.0f, %.0f" % [Boat.b.x, Boat.b.z])

# ---- building by frozen water ----

## What can be laid from the ice, by the shore and further out, and where it would stand.
func _pier() -> void:
	await _season("winter")
	Play.S.seen.builds = 1
	for k in ["l_ship", "timber", "wolfBlood"]: Play.S.held[k] = 1
	for k in ["wood", "stone", "straw", "timber", "berries"]: if Play.ITEM.has(k): Play.give(k, 60, true)
	for far in [[-3.0, -2.0], [-7.0, -6.0], [-14.0, -12.0]]:
		var q := _sea(func(q): return Land.coast(q.x, q.y) > far[0] and Land.coast(q.x, q.y) < far[1] and Ice.at(q.x, q.y) > 0.6)
		var o := -Frost.landward(q.x, q.y)
		for k in ["fence", "hearth", "bench", "claim", "pier", "chest", "post"]:
			Build.clear()
			await tp(q.x, q.y, q.x + o.x * 9.0, q.y + o.y * 9.0)
			main.building(true, k)
			main.view.pitch = 0.5
			await secs(0.6)
			var g = Builder.ghost
			var under: bool = g != null and g.y < Ice.y(g.x, g.z) - 0.25
			tap(KEY_J)
			await secs(0.4)
			var there := Build.pieces.size() > 0
			say("%s from the ice at %.0f m: %s %s, at y %.2f (bed %.2f)" % [Builder.k, -far[0], Builder.state, "laid" if there else "not laid: " + Builder.why, g.y if g else NAN, Land.height(g.x, g.z) if g else NAN])
			if there and under and k != "pier": say("!! %s laid under the ice" % k)
			main.building(false)
	Build.clear()
	# a claim and a jetty by the water that stood before: he walks on both, and the boat lies by it
	var s := _sea(func(q): return Land.coast(q.x, q.y) > -5.0 and Land.coast(q.x, q.y) < -4.0)
	var u := -Frost.landward(s.x, s.y)
	Build.place("pier", s.x, 0.0, s.y, atan2(u.x, u.y))
	await step(3)
	say("a jetty: %d there, deck %.2f, ice %.2f under it" % [Build.pieces.size(), Build.deck(s.x, s.y, 3.0), Ice.y(s.x, s.y)])
	if Build.pieces.size():
		await tp(s.x - u.x * 3.0, s.y - u.y * 3.0, s.x, s.y)
		await go(s.x, s.y, 0.6, 6.0)
		say("he stands on it at %.2f" % h().p.y)

## The ship done in winter.
func _launch() -> void:
	await _season("winter")
	_ship_afloat()
	await secs(1.0)
	var S := Ship.b
	await tp(S.x + 2.6 * cos(S.yaw), S.z - 2.6 * sin(S.yaw), S.x, S.z)
	await secs(0.5)
	want(Ship.near(h().p) == null, "she lies in the ice and is not boarded: " + label())
	await _season("spring")
	await until(func(): return Ship.near(h().p) != null, 20.0)
	await tp(S.x - 9.0 * sin(S.yaw), S.z - 9.0 * cos(S.yaw), S.x, S.z)
	var n := 0
	while not label().begins_with("Go aboard") and n < 40:
		n += 1
		await tp(S.x - (9.0 - n * 0.2) * sin(S.yaw), S.z - (9.0 - n * 0.2) * cos(S.yaw), S.x, S.z)
	want(label() == "Go aboard", "in spring she is boarded: " + label())

# ---- over the ice to another island, and then it is spring ----

func _stranded() -> void:
	await _season("winter")
	var home := Vector2(Boat.b.x, Boat.b.z)
	var q := _sea(func(q): return absf(Ice.off(q.x, q.y) - 25.0) < 4.0 and Ice.at(q.x, q.y) > 0.3)
	await tp(q.x, q.y)
	await secs(0.5)
	await tp(60, 4)
	Play.S.hp = 0.0
	Play.S.bed = {"x": 60.0, "y": Land.height(60, 4), "z": 4.0}
	Play.die()
	await secs(7.0)
	want(not h().down and Vector2(Boat.b.x, Boat.b.z).distance_to(home) < 1.0, "fallen in winter his boat lies where she froze: %.0f m from there" % Vector2(Boat.b.x, Boat.b.z).distance_to(home))
	await _season("spring")
	await secs(2.0)
	want(Land.land_at(Boat.b.x, Boat.b.z) == Land.land_at(h().p.x, h().p.z), "the ice gone, she lies by the island he stands on: %.0f, %.0f, he at %.0f, %.0f" % [Boat.b.x, Boat.b.z, h().p.x, h().p.z])
	await tp(Boat.b.x + 1.5, Boat.b.z, Boat.b.x, Boat.b.z)
	want(label() == "Take the oars", "and can be taken: " + label())
	_afresh()
	await _season("winter")
	home = Vector2(Boat.b.x, Boat.b.z)
	await tp(q.x, q.y)
	await secs(0.5)
	await tp(-3, 36)
	await _season("spring")
	await secs(2.0)
	want(Land.land_at(Boat.b.x, Boat.b.z) == Land.land_at(h().p.x, h().p.z), "walked over himself: she lies by the island he stands on: %.0f, %.0f, he at %.0f, %.0f" % [Boat.b.x, Boat.b.z, h().p.x, h().p.z])
