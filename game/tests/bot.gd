class_name Bot
extends Node
## Plays the game as a player does: his keys and mouse as real events, E on what the prompt says, time moved by hand and as fast as the computer can.
## A play-through is a script of its own beside this one that extends Bot and has `play()`:   sh tools/run.sh bot=play0 out=C:/folder [only=...]
## It prints what happened with the game's own minutes; a line with !! is a fault. The last line is BOT: with how many.

const F := 1.0 / 30.0

## Hears every script error, in the game or in the play-through itself: each is a fault, once for each place. A play-through that dies halfway would otherwise end as if all were well.
class Ear extends Logger:
	var heard := {}
	var lock := Mutex.new()
	func _log_error(_f: String, file: String, line: int, code: String, why: String, _e: bool, kind: int, _b: Array[ScriptBacktrace]) -> void:
		if kind != ERROR_TYPE_SCRIPT: return
		lock.lock()
		heard["%s:%d" % [file, line]] = why if why else code
		lock.unlock()

static var ear: Ear

var main: Main
var out := ""
static var faults := 0      ## static: a test that loads a save starts the scene anew, and its faults from before were forgotten (until 2026-12-28)
var secs_played := 0.0
var _n := 0

func _ready() -> void:
	main = get_parent()
	out = main.args.get("out", "")
	main.by_hand = true
	seed(int(main.args.get("seed", "7")))
	Body.Back.off = main.args.has("old")      # his back as the movements have it, to lay a test's numbers beside those of before (src/back.gd)
	if ear == null:      # one for the whole run, though the game may be opened anew
		ear = Ear.new()
		OS.add_logger(ear)
	for i in 3: await get_tree().process_frame
	if UI.is_open(): UI.shut()
	_guard()
	await play()
	if not is_inside_tree(): return      # the game was opened anew: the bot of the new one goes on
	_errors()
	print("BOT: %s, %.1f minutes of play" % ["%d faults" % faults if faults else "no faults", secs_played / 60.0])
	_leave_off(1 if faults else 0)

## This run's own trial saves go with it (Play.path); the legs of tests/wayne.gd stay.
func _leave_off(code: int) -> void:
	for f in DirAccess.get_files_at(Play.TRIAL):
		if f.begins_with("run%d_" % OS.get_process_id()): DirAccess.remove_absolute(Play.TRIAL + f)
	get_tree().quit(code)

func play() -> void: pass

## No run hangs: after most=90 seconds of real time (or with twelve faults) it says where he was and ends.
func _guard() -> void:
	var end := Time.get_ticks_msec() + int(float(main.args.get("most", "90")) * 1000.0)
	while Time.get_ticks_msec() < end and faults < 12:
		await get_tree().process_frame
		if not is_inside_tree(): return
	_errors()
	print("!! stopped %s at %.0f, %.0f, prompt %s, quest step %s" % ["by its faults" if faults >= 12 else "by the clock", h().p.x, h().p.z, label(), Play.S.get("q")])
	print("BOT: %d faults, %.1f minutes of play, not finished" % [faults + 1, secs_played / 60.0])
	_leave_off(1)

func _errors() -> void:
	for k in ear.heard: say("!! script error at %s: %s" % [k, ear.heard[k]])
	var F := Play.fresh()
	for k in Play.S: if k != "when" and (not F.has(k) or F[k] != null and typeof(F[k]) != typeof(Play.S[k]) and not (F[k] is float and Play.S[k] is int)): say("!! not so: S.%s is not there again when a save is opened (Play.fresh)" % k)

func say(t: String) -> void:
	if t.begins_with("!!"): faults += 1
	print("[%4.1f] %s" % [secs_played / 60.0, t])

func want(ok: bool, t: String) -> bool:
	say(("   ok: " if ok else "!! not so: ") + t)
	return ok

# ---- time ----

signal _never

func step(n := 1) -> void:
	for i in n:
		if not is_inside_tree(): await _never      # the game was opened anew under it: the next one goes on (tests/waters.gd)
		main.step(F)
		secs_played += F
		_n += 1
		if _n % 30 == 0: await get_tree().process_frame

func secs(s: float) -> void: await step(roundi(s / F))

## Until something is so; false if it has not come about in that time.
func until(c: Callable, most := 10.0) -> bool:
	for i in int(most / F):
		if c.call(): return true
		await step()
	return c.call()

# ---- his hands ----

func key(c: int, on := true) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = c
	e.keycode = c
	e.pressed = on
	if is_inside_tree(): get_viewport().push_input(e, true)

func tap(c: int) -> void:
	key(c)
	key(c, false)

func button(b: int, on := true, at := Vector2(-1, -1)) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = b
	e.pressed = on
	e.position = at if at.x >= 0.0 else get_viewport().get_visible_rect().size / 2.0
	e.global_position = e.position
	get_viewport().push_input(e, true)

func click(b := MOUSE_BUTTON_LEFT) -> void:
	button(b)
	button(b, false)

## Presses something on a panel by what is written on it.
func press_on(text: String) -> bool:
	for i in 2: await get_tree().process_frame
	var c := _find(get_tree().root, text)
	if c == null:
		say("!! nothing on the panel says " + text)
		return false
	var at := c.get_global_rect().get_center()
	button(MOUSE_BUTTON_LEFT, true, at)
	button(MOUSE_BUTTON_LEFT, false, at)
	await get_tree().process_frame
	return true

func _find(n: Node, text: String) -> Control:
	if n is Control and not n.is_visible_in_tree(): return null
	if n is Control and "text" in n and str(n.text).begins_with(text): return n
	for c in n.get_children():
		var r := _find(c, text)
		if r: return r
	return null

# ---- where he is and goes ----

func h() -> Variant: return main.hero

func dist(x: float, z: float) -> float: return Vector2(h().p.x - x, h().p.z - z).length()

func look(x: float, z: float) -> void: main.view.yaw = atan2(x - h().p.x, z - h().p.z)

func tp(x: float, z: float, fx: Variant = null, fz: Variant = null) -> void:
	h().p = Vector3(x, maxf(Build.floor_at(x, z, maxf(Land.height(x, z), 0.0) + 1.2), Frost.top(x, z, 1.2)), z)
	h().drawn = h().p.y
	h().v = Vector3.ZERO
	main.view.y = NAN
	if fx != null:
		h().yaw = atan2(fx - x, fz - z)
		main.view.yaw = h().yaw
	await step(6)

## Runs to a place, round what is in the way and through the door of Arnor's house. True if he got there.
## The middle of a village's ground, by its number: the first village is 0 (docs/generated-home.md).
func green(v := 0) -> Vector2:
	var f: Array = Data.home().v_places[v].focus
	return Vector2(f[0], f[1])

## A place beside a village's green, so that he looks at it: so many metres to the south of it.
func to_green(v := 0, off := 15.0) -> void:
	var g := green(v)
	await tp(g.x, g.y + off, g.x, g.y)

## The way on foot as one who knows the country would go, round water, steeps, walls and houses: points to go by. Nothing where there is none.
func on_foot(x: float, z: float) -> Array:
	const C := 2.0
	var a := Vector2i(roundi(h().p.x / C), roundi(h().p.z / C))
	var b := Vector2i(roundi(x / C), roundi(z / C))
	var open := [[0.0, a]]      # the nearest last
	var came := {a: a}
	var cost := {a: 0.0}
	var free := {}
	var best := a
	var n := 0
	while open and n < 60000:
		n += 1
		var q: Vector2i = open.pop_back()[1]
		if (q - b).length_squared() < (best - b).length_squared(): best = q
		if (q - b).length_squared() <= 2: break
		for s: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]:
			var o := q + s
			if not free.has(o): free[o] = Land.coast(o.x * C, o.y * C) > 0.5 and main.clear(o.x * C, o.y * C) and not (Land.fresh(o.x * C, o.y * C) != null and Land.height(o.x * C, o.y * C) < Land.fresh(o.x * C, o.y * C) - 0.9)
			if not free[o] or absf(Land.height(o.x * C, o.y * C) - Land.height(q.x * C, q.y * C)) > 1.1 * s.length() * C: continue
			var g: float = cost[q] + s.length()
			if cost.has(o) and cost[o] <= g: continue
			cost[o] = g
			came[o] = q
			var f := g + Vector2(o - b).length()
			var at := open.bsearch_custom(f, func(p: Variant, v: Variant) -> bool: return (p[0] if p is Array else p) > (v[0] if v is Array else v))
			open.insert(at, [f, o])
	var out := []
	var q := best
	while q != a:
		out.push_front(Vector2(q) * C)
		q = came[q]
	return out

func go(x: float, z: float, r := 1.2, most := 40.0, stop := Callable()) -> bool:
	var home := Rect2(-3.6, 19.5, 7.2, 9.0)
	if Waters.at_home() and home.has_point(Vector2(h().p.x, h().p.z)) != home.has_point(Vector2(x, z)) and dist(x, z) > r:
		var way := [Vector2(1.2, 27.2), Vector2(1.2, 30.2)]
		if home.has_point(Vector2(x, z)): way.reverse()
		await _run(way[0].x, way[0].y, 0.7, 12.0, stop)
		look(way[1].x, way[1].y)
		await step(3)
		await use("Open")
		await secs(0.5)
		await _run(way[1].x, way[1].y, 0.7, 6.0, stop)
	if Waters.world and dist(x, z) > 20.0:      # a country no test was written for: by the way one sees on a map
		var w := on_foot(x, z)
		var t := secs_played
		for i in w.size():
			if i % 5 != 4 or i > w.size() - 4: continue
			if stop.is_valid() and stop.call() or dist(x, z) <= r or secs_played - t > most: break
			await _run(w[i].x, w[i].y, 2.2, 8.0, stop)
	return await _run(x, z, r, most, stop)

func _run(x: float, z: float, r: float, most: float, stop: Callable) -> bool:
	var was := 1e9
	var stuck := 0.0
	var side := 1.0
	var t := 0.0
	key(KEY_W)
	while dist(x, z) > r and t < most:
		look(x, z)
		if stuck > 0.0:
			main.view.yaw += side * 1.25
			stuck -= F
		await step()
		t += F
		if roundi(t / F) % 12 == 0:
			var d := dist(x, z)
			if d > was - 0.35 and stuck <= 0.0:
				stuck = 0.5 + randf() * 1.1
				if randf() < 0.45: side = -side
				if randf() < 0.3: tap(KEY_SPACE)
			was = d
		if stop.is_valid() and stop.call(): break
	key(KEY_W, false)
	await step(2)
	return dist(x, z) <= r

## At his yard, beside the slip: the board opened and the keel laid from it, then step upon step with E, until she has come to that stage (Fleet.stage_of: 1 her sides, 2 deck and mast, 3 she floats).
func shipwright(stage := 3) -> bool:
	var y: Build.Piece = null
	for q: Build.Piece in Shipyard.yards(): if y == null or dist(q.x, q.z) < dist(y.x, y.z): y = q
	if y == null: return false
	if Fleet.at_yard(y) == null:
		var d := Shipyard.desk(y)
		await tp(d.x + cos(y.a) * -0.9, d.z - sin(y.a) * -0.9, d.x, d.z)
		for i in 4: if label() == "Pick up": await use("Pick up")      # a stone or a branch that lies just there is nearer than the yard
		if not await use("The yard"):
			say("!! no yard's board: " + label())
			return false
		await until(func(): return UI.is_open() == "ship", 2.0)
		(UI.it.panels.ship as UiShip)._go.pressed.emit()
	var r: Variant = Fleet.at_yard(y)
	if r == null:
		say("!! the keel is not laid: %s, %s" % [Shipyard.rest(Keels.cost("faering", 0), y), Shipyard.no_room(y, "faering")])
		UI.shut()
		return false
	while int(r.laid) < Keels.DONE if stage == 3 else Fleet.stage_of(int(r.laid)) < stage:
		var n := int(r.laid)
		if Shipyard.it._job.is_empty():
			var T := Shipyard.pose(y, r.kind)
			var q: Vector3 = T * Vector3(-(float(Keels.marks(r.kind).B) * 0.5 + 0.7), 0, 0.4)
			if Shipyard.by_pier(y): q = Vector3(y.x + sin(y.a) * 0.9, y.y, y.z + cos(y.a) * 0.9)
			await tp(q.x, q.z, T.origin.x, T.origin.z)
			if Shipyard.by_pier(y):
				h().p.y = y.y + 0.1
				await step(4)
			await until(func(): return Play.what() != null, 4.0)      # he may be at something yet with his whole body
			var l := label()
			if l == "Pick up":      # what lies there first
				await use(l)
				await secs(0.5)
				l = label()
			say("   step %d: %s" % [n + 1, l])
			if not await use(l): return false
		if not await until(func(): return int(r.laid) > n, 12.0):
			say("!! step %d does not get done: %s" % [n + 1, label()])
			return false
		await secs(0.4)
	if stage == 3: await until(func(): return Ship.craft(int(r.id)) != null, 8.0)
	return Fleet.stage_of(int(r.laid)) >= stage

## The first shore round a point where a slip finds its place, as he would hold it in his hand ({k, x, y, z, a}); {} where there is none. theirs: a village's own beach will do.
static func a_shore(mid: Vector2, near := 60, far := 330, from := 0.0, kind := "faering", theirs := false) -> Dictionary:
	for i in 120:
		for r in range(near, far, 3):
			var p := mid + Vector2(sin(from + i * TAU / 120.0), cos(from + i * TAU / 120.0)) * r
			if absf(Land.coast(p.x, p.y) - 5.0) > 2.5 or Land.height(p.x, p.y) < 0.2: continue
			var g := {"k": "slip", "x": p.x, "y": 0.0, "z": p.y, "a": 0.0}
			Shipyard.settle(g)
			var why := Shipyard.refuse(g)
			if why == "" and not theirs: why = TheirGround.why(g.x, g.z)
			if (why == "" or theirs and why.begins_with("That is their")) and Shipyard.no_room(g, kind) in ["", why]: return g
	return {}

## His ship is one of that kind from now on, where the other lay: for what needs more hands than the faering seats.
func sails(kind: String) -> void:
	var was: Ship.Craft = Ship.at()
	var r := Fleet.add(kind)
	r.merge({"laid": Keels.DONE, "x": was.x, "z": was.z, "yaw": was.yaw}, true)
	Fleet.forget(was.rec)
	Fleet._s().at = r.id
	Ship.it._afloat()

func label() -> String:
	var a = Play.what()
	return a.label if a else "(nothing)"

## E, if the prompt begins with one of these words.
func use(words: String) -> bool:
	var l := label()
	for w in words.split("|"):
		if l.begins_with(w):
			tap(KEY_E)
			await step(2)
			return true
	return false

func idle(most := 6.0) -> void:
	await until(func(): return h().one.is_empty(), most)

# ---- what a play-through does again and again ----

func near(f: Callable) -> Array:
	var l := Things.grow.filter(func(g): return not g.off and f.call(g))
	l.sort_custom(func(a, b): return dist(a.x, a.z) < dist(b.x, b.z))
	return l

## Gathers by hand until he has so many.
func gather(it: String, n: int, kinds: Array, within := 90.0) -> void:
	var tried := 0
	var lost := 0
	while Play.count(it) < n and tried < 80:
		tried += 1
		var l := near(func(g): return g.k in kinds and Vector2(g.x + 9.0, g.z - 17.0).length() < within + 40.0 and not g.has("lost") and (g.k != "wreck" or g.hp > 0))
		if l.is_empty():
			say("!! no more to gather for " + it)
			return
		var g: Dictionary = l[0]
		if not await go(g.x, g.z, 3.2 if g.k == "wreck" else 1.0, 25.0):
			g.lost = true
			lost += 1
			say(("!!" if lost > 3 else "  ") + " could not come to %s at %.0f, %.0f" % [g.k, g.x, g.z])
			continue
		lost = 0
		look(g.x, g.z)
		await step(4)
		var had := Play.count(it)
		var both := Play.count("wood") + Play.count("stone")      # a branch beside a stone: E says the same of both
		if not await use(Gather.HAND[g.k][0]):
			if await fend(): continue      # small things on the ground wait until a fight is over
			g.lost = true
			say("!! no prompt for %s at %.1f m, but %s (at %.1f, %.1f, up %.2f, his %.2f, hp %s, hunted %s)" % [g.k, dist(g.x, g.z), label(), g.x, g.z, g.y, h().p.y, g.hp, Fight.hunted(12.0)])
			await pic("noprompt")
			continue
		if g.k != "wreck" and Play.count(it) <= had and Play.count("wood") + Play.count("stone") <= both: say("!! taking %s gave nothing" % g.k)
		await secs(0.2)

## A beast at him while he does something else: he strikes back until it is over. False if there was none.
func fend() -> bool:
	if not Fight.at_him(): return false
	var had = Play.in_hand()
	for it in ["flintSword", "woodSword", "flintAxe", "stoneAxe"]:
		if Play.count(it):
			await hand(it)
			break
	var t := secs_played
	var k := ""
	while Fight.at_him(9.0) and secs_played - t < 40.0 and not h().down:
		var b: Foe = null
		for q: Foe in Beasts.list:
			if q.alive and q.K.has("foe") and (b == null or q.d < b.d): b = q
		k = b.k
		look(b.p.x, b.p.z)
		key(KEY_W, b.d > 1.9)
		if b.d < 2.3: click()
		await secs(0.3)
	key(KEY_W, false)
	say("a %s came at him: %.0f s of fighting, health %.0f" % [k, secs_played - t, Play.S.hp])
	if h().down: say("!! it killed him")
	if had: await hand(had)
	return true

func make(it: String) -> bool:
	for r in Play.known():
		if r.it != it: continue
		var ok: bool = Play.make(r)
		say("made " + it if ok else "!! cannot make %s: has %s" % [it, bag()])
		await step(2)
		if ok and r.get("at") == "fire":
			await secs(Cooking.EACH + 0.2)
			ok = Cooking.take(Play.by_fire().id) > 0
		return ok
	say("!! no recipe known for " + it)
	return false

## Lays n of a dish over the fire he stands at, at the board as he would.
func cook(it: String, n := 1) -> bool:
	if not await use("Cook at the fire"): return false
	var m: UiMaking = UI.it.panels.bag.making
	if Cooking.dishes().all(func(r: Dictionary) -> bool: return r.it != it):
		say("!! he does not know how to cook " + it)
		return false
	m.choose(it)
	m.many(n)
	m._make()
	await step(2)
	UI.shut()
	await step(3)
	return Play.S.cook.values().any(func(c: Dictionary) -> bool: return c.q[-1].it == it)

func hand(it: String) -> void:
	if Play.in_hand() == it: return
	for i in Play.SLOTS:
		if Play.S.slots[i] and Play.S.slots[i].it == it:
			if i < 6: tap(KEY_1 + i)
			else: Play.use(i)
			await secs(0.5)
			if Play.in_hand() != it: say("!! %s not in hand but %s" % [it, Play.in_hand()])
			return
	say("!! has no " + it)

func bag() -> String:
	return ", ".join(Play.S.slots.filter(func(s): return s != null).map(func(s): return "%s %d" % [s.it, s.n])) + ", arrows %d/%d" % [Play.S.arrows, Play.S.flints]

## Fells trees until he has so much wood: the button held until it falls.
func wood(n: int, it := "wood", sp := "", within := 75.0) -> void:
	await hand("flintAxe" if Play.count("flintAxe") else "stoneAxe")
	var tried := 0
	while Play.count(it) < n and tried < 20:
		tried += 1
		var l := near(func(g): return g.k == "tree" and (g.sp == sp if sp else not g.sp in ["elm", "oldPine"]) and not g.has("lost") and (within <= 0.0 or Vector2(g.x + 9.0, g.z - 17.0).length() < within))
		if l.is_empty():
			say("!! no more trees")
			return
		var g: Dictionary = l[0]
		var out_of: Vector3 = h().p
		if not await go(g.x, g.z, 1.5, 25.0):
			say("   no way from %.1f, %.1f to the %s at %.1f, %.1f: he stands at %.1f, %.1f" % [out_of.x, out_of.z, g.sp, g.x, g.z, h().p.x, h().p.z])
			g.lost = true
			continue
		look(g.x, g.z)
		await step(3)
		var had := Play.count(it)
		var t := secs_played
		button(MOUSE_BUTTON_LEFT)
		await until(func(): return g.off, 12.0)
		button(MOUSE_BUTTON_LEFT, false)
		if not g.off:
			g.lost = true
			say("!! the %s does not fall: %.1f left of %.0f" % [g.sp, g.hp, g.max])
			continue
		var chopped := secs_played - t
		await until(func(): return not Gather.busy(), 8.0)
		await secs(1.4)
		if tried == 1: say("a %s: %.1f s of chopping, all its wood in the bag after %.1f s: %d %s" % [g.sp, chopped, secs_played - t, Play.count(it) - had, it])

## E on somebody, and through what they say. Gives the lines.
func talk(words := "Talk") -> Array:
	var said := []
	if not await use(words):
		say("!! no %s here, but %s" % [words, label()])
		return said
	while Play.talk and said.size() < 14:
		said.append(Play.talk.t[Play.talk.i])
		tap(KEY_E)
		await step(8)
	for l in said: say("      \"%s\"" % l)
	await secs(0.7)      # so long after the last word E does nothing
	return said

# ---- pictures ----

## A fish by his rod, from the cast to the bag, as one does it who looks: he waits for the float, strikes, holds the button and leans the rod against a run (docs/state/fishing.md). late: seconds behind what he sees. False if nothing came of it.
func fish_one(late := 0.2, cast := 0.5) -> bool:
	var had := int(Play.S.did.get("caught:fish", 0))
	button(MOUSE_BUTTON_LEFT)
	await secs(cast)
	button(MOUSE_BUTTON_LEFT, false)
	await until(func(): return Fish.state() == null or Fish.state().s == "wait", 4.0)
	if not await until(func(): return Fish.state() == null or Fish.state().bite > 0.0, 30.0) or Fish.state() == null: return false
	await secs(late)
	await fish_led(late)
	await until(func(): return Fish.state() == null, 5.0)
	return int(Play.S.did.get("caught:fish", 0)) > had

## From the strike until it is up or gone.
func fish_led(late := 0.2, most := 60.0) -> void:
	button(MOUSE_BUTTON_LEFT)
	var t := 0.0
	var ran := 0.0
	var on := 0
	while Fish.state() != null and Fish.state().s in ["wait", "play"] and t < most:
		var st: Dictionary = Fish.state()
		ran = ran + F if st.get("mood", "") == "run" else 0.0
		var to := 0
		if ran > late: to = -1 if Vector2(sin(st.yaw), cos(st.yaw)).dot(Vector2(-cos(main.view.yaw), sin(main.view.yaw))) > 0.0 else 1
		if to != on:
			if on: key(KEY_D if on > 0 else KEY_A, false)
			if to: key(KEY_D if to > 0 else KEY_A)
			on = to
		await step()
		t += F
	if on: key(KEY_D if on > 0 else KEY_A, false)
	button(MOUSE_BUTTON_LEFT, false)

func pic(name_: String, o := {}) -> void:
	if out == "" or DisplayServer.get_name() == "headless": return      # without a window no picture is ever drawn, and the wait for one never ends
	var v = main.view
	var was := [v.yaw, v.pitch, v.want, v.dist]
	if o.has("yaw"): v.yaw = h().yaw + o.yaw
	if o.has("pitch"): v.pitch = o.pitch
	if o.has("dist"):
		v.want = o.dist
		v.dist = o.dist
		v.got = o.dist
	if o:      # the eye is moved, not the world: it needs a moment to find its place beside him
		for i in 15: main.view.tick(F, h(), Fight.near)
	main.step(0.001)
	for i in 3: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/%s.jpg" % [out, name_], 0.9)
	v.yaw = was[0]
	v.pitch = was[1]
	v.want = was[2]
	v.dist = was[3]

## The village's rune: up to the stone the lightning wrote in, and his hand on it (rite.gd).
func by_ar() -> void:
	var s: Dictionary = Ch1._stone
	if s.is_empty(): return say("!! no stone stands by the altar")
	var a: Dictionary = Ch1.altar()
	var way := Vector2(a.x + 1.0 - s.x, a.z + 6.0 - s.z).normalized() * 1.3
	await tp(s.x + way.x, s.z + way.y, s.x, s.z)

func take_ar() -> void:
	await by_ar()
	await talk("Lay your hand on the stone")

## Until the stones stand before his own altar and wait for him.
func stones_up() -> bool: return await until(func(): return Rite.ready(), 60.0)
## Until the storm he raised is over.
func rite_over() -> bool: return await until(func(): return not Rite.on(), 100.0)
