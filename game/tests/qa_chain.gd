extends "res://tests/play0.gd"
## Chapter 0 saved, read from a file and gone on with at every step (Terry, QA); then what happens at every hour, when he falls, and in the wrong order.
##   sh tools/run.sh bot=qa_chain only=load,hours,fall,order out=C:/folder

const STEPS := ["woken", "asked", "half", "whole", "carrying", "roasting", "home", "supper", "slept", "aboard", "over"]
const NOT_KEPT := ["when", "aboard", "away", "played", "p", "day", "st", "hp", "fog", "cook", "buffs", "wait"]     ## these go on by themselves, or are looked at one by one

static var _at := 0              ## which step the last load came after
static var _was := {}            ## everything as it was before it

func play() -> void:
	var parts: PackedStringArray = main.args.get("only", "load,hours,fall,order").split(",")
	if parts.has("load"):
		Play.trial = false
		if _at > 0: await _look_after(STEPS[_at - 1])
		if _at < STEPS.size():
			say("== " + STEPS[_at])
			await call("_to_" + STEPS[_at])
			await _leave_and_load()
			return
	for p in parts:
		if p == "load": continue
		say("== " + p)
		await call("_" + p)

func _leave_and_load() -> void:
	Play.trial = true
	Play.slot = 71
	Play.save()
	Play.trial = false
	_was = Play.S.duplicate(true)
	_was.lacks = Build.lacks().size()
	_was.pieces = Build.pieces.size()
	_was.open = _open()
	_was.stood = main.smith.at
	_at += 1
	Play.trial = true       # until the world has read it
	Main.pending = {"slot": 71}
	get_tree().reload_current_scene()

## The same whatever order it was written in; what the book has marked as seen comes by itself.
func _plain(q: Variant) -> String:
	if q is Array and q.size() and q[0] is Array:
		var l: Array = q.map(func(e): return JSON.stringify(e))
		l.sort()
		return "\n".join(l)
	if q is Dictionary: return JSON.stringify(q.keys().filter(func(k): return not str(k).begins_with("b_")).reduce(func(a, k):
		a[str(k)] = q[k]
		return a, {}), "", true)
	return JSON.stringify(q)

func _look_after(step_: String) -> void:
	var S: Dictionary = Play.S
	for k in _was:
		if S.has(k) and k != "bodies" and not k in NOT_KEPT and _plain(S[k]) != _plain(_was[k]): say("!! %s: %s was %s and is %s" % [step_, k, str(_was[k]).left(120), str(S[k]).left(120)])
	if _was.p: want(dist(_was.p[0], _was.p[2]) < 0.3, "%s: he stands where he stood" % step_)
	if Build.lacks().size() != _was.lacks or Build.pieces.size() != _was.pieces: say("!! %s: pieces %d, were %d; the house lacks %d, lacked %d" % [step_, Build.pieces.size(), _was.pieces, Build.lacks().size(), _was.lacks])
	if _open() != _was.open: say("!! %s: quests %s, were %s" % [step_, _open(), _was.open])
	if main.smith.at != _was.stood: say("!! %s: Arnor by the %s, was by the %s" % [step_, main.smith.at, _was.stood])
	if absf(S.day.t - _was.day.t) > 0.1 or absf(S.hp - _was.hp) > 2.0: say("!! %s: hour %.1f, was %.1f; hp %.0f, was %.0f" % [step_, S.day.t, _was.day.t, S.hp, _was.hp])
	for id in S.gone:
		if int(id) in Gather.by_id and not Gather.by_id[int(id)].off and Gather.by_id[int(id)].k != "wreck": say("!! %s: what he took at %s stands there again" % [step_, id])
	# the dead beasts, each where it was: on the ground, on a table, on his back (how long they have lain goes on)
	var dead := func(L: Variant) -> Array:
		var o: Array = (L if L is Array else []).map(func(b): return "%s %s %.0f %.0f" % [b.k, b.on, b.at[0], b.at[1]] if b.on == "ground" else "%s %s" % [b.k, b.on])
		o.sort()
		return o
	if dead.call(S.bodies) != dead.call(_was.bodies): say("!! %s: the dead were %s and are %s" % [step_, dead.call(_was.bodies), dead.call(S.bodies)])
	var back: bool = "back" in _was.bodies.map(func(b): return b.on)
	if h().down or h().fixed or h().heavy != back: say("!! %s: down %s, fixed %s, heavy %s, a beast on his back %s" % [step_, h().down, h().fixed, h().heavy, back])
	await step(3)

# ---- the steps, each going on from the last ----

func _to_woken() -> void:
	await secs(5.5)
	await gather("wood", 4, ["branch", "wreck", "drift"])
	await gather("fiber", 3, ["grass", "bush"])
	Play.give("berries", 6, true)
	Play.S.hp = 50.0
	Play.use(Play.S.slots.find_custom(func(s): return s != null and s.it == "berries"))

func _to_asked() -> void:
	want(Play.S.wait.get("berries", 0.0) > 60.0, "the berries still make him wait: %s" % Play.S.wait)
	await _arnor()
	want(Play.S.q == "house", "asked for the house")

func _to_half() -> void:
	for i in [0, 2]: Play.raise(Houses.mends[i])
	var n := 0
	for l in Build.lacks():
		if n == 5: break
		Build.place(l.k, l.x, l.y, l.z, l.get("a", 0.0))
		n += 1

func _to_whole() -> void:
	want(Houses.mends.filter(func(m): return m.on).size() == 2, "two gaps mended: %d" % Houses.mends.filter(func(m): return m.on).size())
	for g in Houses.mends:
		if not g.on: Play.raise(g)
	for l in Build.lacks(): Build.place(l.k, l.x, l.y, l.z, l.get("a", 0.0))
	Play.whole()
	want(Play.mark() == "?", "the house is whole and he waits to be told")

func _to_carrying() -> void:
	want(Play.mark() == "?" and Play.mended_all(), "after the load he still waits to be told")
	await _arnor()
	want(Play.S.q == "meat", "asked for a boar")
	Play.give("stoneAxe", 1, true)
	await tp(-40, 8)
	var b := Beasts.make("boar", h().p.x, h().p.z + 1.4, {"once": true})
	b.hurt(999.0, h().p, 0.2)
	await secs(3.0)
	await tp(b.p.x, b.p.z + 1.2, b.p.x, b.p.z)      # he steps up to it: it falls as it falls
	if not await use("Take it up"): say("!! no body to take up but " + label())
	await secs(1.5)
	want(Fight.carrying() != null, "a boar on his shoulders as he leaves")

func _to_roasting() -> void:
	await secs(1.0)
	want(Fight.carrying() != null, "he still has the boar on his back after the load")
	await use("Set it down")
	await secs(1.0)
	var b := Beasts.make("boar", h().p.x, h().p.z + 1.4, {"once": true})
	b.hurt(999.0, h().p, 0.2)
	await secs(3.0)
	await tp(b.p.x, b.p.z + 1.2, b.p.x, b.p.z)
	await use("Take it up")
	await secs(1.5)
	var t: Dictionary = Things.tables[0]
	await tp(t.x, t.z + 1.5, t.x, t.z)
	await use("Lay it")
	await secs(0.4)
	await use("Butcher")
	await secs(4.0)
	want(Play.count("boarMeat") == 3 and Play.S.seen.has("boar"), "cut up: " + bag())
	var f: Dictionary = Things.fire
	await tp(f.x + 1.5, f.z, f.x, f.z)
	Play.give("boarMeat", 2, true)
	await cook("roastBoar", 0)
	await secs(Cooking.EACH + 2.0)
	want(Cooking.rows("yard")[0].n == 1 and Cooking.rows("yard")[0].of == 5, "a roast on the fire: %s" % Play.S.cook)

func _to_home() -> void:
	want(Cooking.rows("yard").size() == 1 and Cooking.rows("yard")[0].n >= 1, "the roast is on the fire still: %s" % Play.S.cook)
	await secs(Cooking.EACH * 5.0)
	var f: Dictionary = Things.fire
	await tp(f.x + 1.5, f.z, f.x, f.z)
	want(await use("Take the roast") and Play.count("roastBoar") == 5 and Play.S.cook.is_empty(), "all five are done: " + bag())
	Play.S.hp = 60.0
	Play.use(Play.S.slots.find_custom(func(s): return s != null and s.it == "roastBoar"))
	say("eaten: %s" % Play.S.buffs)
	await _arnor()
	want(Play.S.q == "deer", "asked for a deer")
	var at_ := Vector3(-22, 0, 30)
	for k in ["bench", "hearth", "chest"]:
		at_.x -= 2.5
		at_.y = Land.height(at_.x, at_.z)
		Build.place(k, at_.x, at_.y, at_.z, 0.0)
	var c: Array = Play.chest(Play.chest_id(Play.pieces("chest")[0]))
	c[3] = {"it": "wood", "n": 7}
	Play.give("torch", 1, true)
	Play.S.torch_on = true
	Play.wear()

func _to_supper() -> void:
	want(Play.S.buffs.size() == 1, "he is still well fed: %s" % Play.S.buffs)
	want(h().torch_on, "his torch is still lit")
	var c: Dictionary = Play.pieces("chest")[0]
	want(Play.chest(Play.chest_id(c))[3] != null, "what he laid in the chest is there")
	Play.give("roastVenison", 1, true)
	await _arnor()
	await secs(1.5)
	await until(func(): return not Supper.on() and UI.fading == null, 14.0)
	want(Play.S.q == "sleep" and main.smith.at == "fire", "evening by the fire")

func _to_slept() -> void:
	want(Play.S.day.t > 19.8, "evening still: %.1f" % Play.S.day.t)
	await _sleep()
	want(Play.S.q == "boat", "slept")
	await secs(1.0)

func _to_aboard() -> void:
	want(not Boat.broken, "the boat lies whole in the shallows")
	await tp(main.smith.x - 1.5, main.smith.z, main.smith.x, main.smith.z)
	await _arnor()
	want(Play.S.q == "east", "she is his")
	var bo = Boat.at()
	await go(bo.x, bo.z, 2.5, 60.0)
	look(bo.x, bo.z)
	await step(4)
	want(await use("Take the oars"), "aboard: " + label())
	await secs(2.0)
	key(KEY_W)
	await secs(8.0)
	key(KEY_W, false)
	say("rowed to %.0f, %.0f" % [bo.x, bo.z])

func _to_over() -> void:
	var bo = Boat.at()
	say("left while he rowed: he stands where he was last seen ashore, she lies where he took her, %.1f m from him" % dist(bo.x, bo.z))
	if dist(bo.x, bo.z) > 2.5: await go(bo.x, bo.z, 2.5, 30.0)
	look(bo.x, bo.z)
	await step(4)
	want(label() == "Take the oars", "and he can take the oars: " + label())

# ---- every hour at every step ----

func _set_out(q: String, hour: float) -> void:
	UI.shut()
	Play.hush()
	Play.S = Play.fresh()
	Play.S.seen.woke = 1
	Play.S.q = q
	Play.S.day.t = hour
	if q in ["boat", "east", "done"]:
		Boat.start_over()
	h().down = false
	h().fixed = null
	h().one = {}
	Play.wear()
	Play.place_arnor(true)
	await step(2)

func _hours() -> void:
	for q in Play.CHAIN:
		for t in [1.0, 5.0, 8.0, 13.0, 19.0, 20.5, 23.0]:
			await _set_out(q, t)
			var A = main.smith
			var found := false
			for a in [0.0, 0.8, -0.8, 1.6, -1.6, 2.4, -2.4, 3.1]:
				await tp(A.x + sin(A.fig.rotation.y + a) * 1.5 if A.fig else A.x + sin(a) * 1.5, A.z + cos(A.fig.rotation.y + a) * 1.5 if A.fig else A.z + cos(a) * 1.5, A.x, A.z)
				if label() == "Talk":
					found = true
					break
			if not found: say("!! at %s, %.0f o'clock, no word with Arnor by the %s at %.1f, %.1f: %s" % [q, t, A.at, A.x, A.z, label()])
	say("Arnor answers at every step and hour looked at")

# ---- falling ----

func _fell(what: String) -> void:
	var was := var_to_str([Play.S.slots, Play.S.gear, Play.S.q, Play.S.seen, Play.S.arrows])
	Play.S.hp = 1.0
	Play.die()
	await secs(5.0)
	want(await until(func(): return not h().down and not UI.fading, 6.0), what + ": he wakes")
	await secs(3.5)
	want(var_to_str([Play.S.slots, Play.S.gear, Play.S.q, Play.S.seen, Play.S.arrows]) == was, what + ": and has lost nothing")
	var I: Hands = main.hands
	var left := []
	if h().heavy: left.append("heavy")
	if h().fixed: left.append("fixed")
	if Play.talk: left.append("talk")
	if Play.S.away: left.append("away")
	if Play.S.aboard: left.append("aboard")
	if I.build: left.append("build")
	if Fight.lmb or Fight.rmb: left.append("buttons")
	if Play.tool: left.append("mallet")
	if UI.is_open(): left.append("panel " + UI.is_open())
	if h().one: left.append("act " + str(h().one.get("name")))
	want(left.is_empty(), "%s: nothing is left behind of what he did: %s" % [what, left])
	var at_: Vector3 = h().p
	key(KEY_W)
	await secs(1.0)
	key(KEY_W, false)
	want(at_.distance_to(h().p) > 1.0, what + ": and he can walk")

func _fall() -> void:
	await _set_out("meat", 12.0)
	Play.give("woodSword", 1, true)
	Play.S.arrows = 5
	await tp(-40, 8)
	await _fell("on open ground")
	await tp(-40, 8)
	var b := Beasts.make("boar", h().p.x, h().p.z + 1.4, {"once": true})
	b.hurt(999.0, h().p, 0.2)
	await secs(3.0)
	await tp(b.p.x, b.p.z + 1.2, b.p.x, b.p.z)
	await use("Take it up")
	await secs(1.5)
	want(Fight.carrying() != null, "a boar on his shoulders")
	await _fell("carrying a boar")
	want(b.gone >= 0.0 and not b.held, "the boar lies where he fell")
	await tp(main.smith.x + 1.5, main.smith.z, main.smith.x, main.smith.z)
	await use("Talk")
	await _fell("in the middle of a talk")
	UI.open("bag")
	await _fell("with the bag open")
	main.building(true)
	await step(3)
	await _fell("building")
	Play.S.bed = {"x": Things.beds[0].x, "y": Things.beds[0].get("y", h().p.y), "z": Things.beds[0].z}
	await tp(60, 4)
	button(MOUSE_BUTTON_RIGHT)
	await step(4)
	await _fell("with his guard up, far from his bed")
	button(MOUSE_BUTTON_RIGHT, false)
	want(_in_house(), "he wakes indoors: %.1f, %.1f" % [h().p.x, h().p.z])
	var t: Dictionary = Things.tables[0]
	await tp(t.x, t.z + 1.5, t.x, t.z)
	var c := Beasts.make("boar", h().p.x, h().p.z + 1.2, {"once": true})
	c.hurt(999.0, h().p, 0.2)
	await secs(3.0)
	await tp(c.p.x + 0.8, c.p.z, c.p.x, c.p.z)      # it falls a step or two off
	want(await use("Take it up"), "the boar taken up: " + label())
	await secs(1.5)
	await tp(t.x, t.z + 1.5, t.x, t.z)
	want(await use("Lay it"), "laid on the table: " + label())
	await secs(0.4)
	want(await use("Butcher"), "and cut: " + label())
	await secs(0.1)
	await _fell("cutting up a boar")
	await tp(t.x, t.z + 1.5, t.x, t.z)
	want(label() == "Butcher it", "it lies on the table still, to be cut up: " + label())

# ---- in the wrong order ----

func _order() -> void:
	await _set_out("shore", 9.0)
	for g in Houses.mends: Houses.mended(g.i, false)      # after `load` the last game's walls stand, and the new save knows nothing of them
	for it in ["wood", "fiber", "sinew", "leather", "stone"]: Play.give(it, 20, true)
	var w: Dictionary = Things.benches[0]
	await tp(w.x + 1.5, w.z, w.x, w.z)
	want(await make("bow"), "a bow before he has met anybody")
	Play.S.seen.boar = 1
	Play.S.seen.deer = 1
	Play.did("butchered:boar")
	Play.did("butchered:deer")
	Play.give("roastVenison", 1, true)
	Play.did("cooked:roastVenison")
	await _arnor()
	want(Play.S.q == "house", "boar, deer and roast before the house: %s, %s" % [Play.S.q, _open()])
	for g in Houses.mends:
		if not g.on: Play.raise(g)
	for l in Build.lacks(): Build.place(l.k, l.x, l.y, l.z, l.get("a", 0.0))
	Play.whole()
	for q in ["meat", "deer", "sleep"]:
		await _arnor()
		await secs(2.5)
		want(Play.S.q == q, "a word with Arnor, and he is at %s: %s; quests %s" % [q, Play.S.q, _open()])
	Play.S.slots.fill(null)
	Play.wear()
	want(Play.known().any(func(r): return r.it == "stoneAxe"), "his axe lost, he still knows how to make one")
	await _sleep()
	want(Play.S.q == "boat", "and sleeps")
	await _arnor()
	want(Play.S.q == "east", "and has the boat: " + _open())
	await _arnor()
	want(Play.S.q == "east", "twice asked, nothing moves on")
