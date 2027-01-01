extends Bot
## Fishing, by the real keys and the mouse (docs/state/fishing.md):   GODOT="--fixed-fps 60" T=400 sh tools/run.sh bot=fish_test part=bring most=380 out=C:/folder
## part: bodies (every kind in a row, pictures), look (one cast from first to last, pictures; at=pier|lake|reeds|river  hour=19.6  kind=perch  view=...), bring (every kind by a good player, a clumsy one and one who does nothing),
## waters (a hundred casts at ten waters), free (nothing ever holds him), hole (through the ice), cost,
## live (by the true clock and through Input; without --fixed-fps), again (Long Gudrun lost, and back), great (her fight alone), patch,
## quest (Gamli's lesson, Long Gudrun and the evenings after, from the first word to the last: save=new|begun|done, how=let-go|kept, player=good|clumsy, only=lesson,three,truths,reeds,hooks,evening,winter).

const PIER := Vector2(857.15, 736.8)      ## the end of Tangholm's jetty: he looks out over the water with rising z

func play() -> void:
	Play.S.q = "free"
	Play.S.name = "Orm"
	Play.S.day.t = float(main.args.get("hour", "11"))
	for b: Foe in Beasts.list.duplicate(): Beasts.gone(b)
	h().one = {}      # he lies on the shore as a game begins, and gets up
	await call({"look": "look_", "free": "frees", "patch": "patch_"}.get(main.args.get("part", "bring"), main.args.get("part", "bring")))

func rod() -> void:
	Play.S.slots[0] = {"it": "rod", "n": 1}
	if Play.hand_kind() != "rod": tap(KEY_1)
	await secs(0.6)

## The land about to a place, its people and all, before he stands there.
func to(x: float, z: float, fx: float, fz: float) -> void:
	await tp(x, z, fx, fz)
	for i in 40:
		main.step(0.02)
		await get_tree().process_frame

func bodies() -> void:
	await to(PIER.x, PIER.y, PIER.x, PIER.y + 9.0)
	var L := []
	var n := 0
	for k: String in Fishes.ORDER:
		for rough in [false]:
			var m := MeshInstance3D.new()
			m.mesh = FishShape.mesh(k, rough)
			m.material_override = Fish._fish_mat(k)
			main.add_child(m)
			var i := n % 5
			var j := n / 5
			m.global_transform = Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.25).scaled(Vector3.ONE * 0.62), Vector3(PIER.x + (i - 2) * 0.72, 3.15 - j * 0.42, PIER.y + 2.4))
			L.append(m)
			n += 1
	var cam: Camera3D = main.view.cam
	main.view.filmed = func(c: Camera3D) -> void: c.global_transform = Transform3D(Basis(), Vector3(PIER.x, 2.72, PIER.y + 4.75))
	main.hud.visible = false
	await pic("bodies_a")
	main.view.filmed = func(c: Camera3D) -> void: c.global_transform = Transform3D(Basis(Vector3.UP, 0.0) * Basis(Vector3.RIGHT, -0.62), Vector3(PIER.x, 4.45, PIER.y + 4.55))
	await pic("bodies_b")
	for m: MeshInstance3D in L: m.queue_free()
	var r := MeshInstance3D.new()
	r.mesh = FishShape.rod()
	r.material_override = main.things.mats.held
	main.add_child(r)
	r.global_transform = Transform3D(Basis(Vector3.BACK, -1.45), Vector3(PIER.x - 1.1, 2.75, PIER.y + 2.4))
	var b := MeshInstance3D.new()
	b.mesh = FishShape.bob()
	b.material_override = main.things.mats.held
	main.add_child(b)
	b.global_transform = Transform3D(Basis().scaled(Vector3.ONE * 3.0), Vector3(PIER.x, 2.2, PIER.y + 2.4))
	main.view.filmed = func(c: Camera3D) -> void: c.global_transform = Transform3D(Basis(), Vector3(PIER.x, 2.6, PIER.y + 4.4))
	await pic("bodies_rod")
	main.view.filmed = Callable()

## Where he fishes in the tests: [x, z, looks to x, z], or a lake's or the river's water to be stood at.
const PLACES := {"pier": [857.25, 736.2, 866.25, 741.2], "saltvik": [51.75, -391.4, 56.0, -383.0], "dagnysnes": [497.25, 191.6, 502.0, 199.0], "torstensdal": [624.6, 129.0, 617.7, 122.0],
	"lake": [729.29, -14.3], "bog": [948.16, 18.32], "tarn": [315.49, 36.69], "home": [86.25, 320.04], "river": ["river", 0.45], "mouth": ["river", 0.985]}

## He stands at the shore of a water, with it before him and nothing between.
func place(name_: String) -> bool:
	var P: Array = PLACES[name_]
	Fish.stop()
	if P.size() == 4:
		await to(P[0], P[1], P[2], P[3])
		return true
	var c := Vector2.ZERO
	if P[0] is String:
		var R: Array = Land._water.filter(func(q: Dictionary) -> bool: return q.k == "river" and q.pts.size() > 60)[0].pts
		var q: Variant = R[int(P[1] * (R.size() - 1))]
		c = Vector2(q[0], q[1])
	else: c = Vector2(P[0], P[1])
	for i in 48:
		var a := i * 2.39996
		var d := Vector2(sin(a), cos(a))
		var r := 1.0
		while r < 60.0 and Waves.depth(c.x + d.x * r, c.y + d.y * r) > 0.05: r += 0.25
		var s := c + d * (r + 0.7)
		if r >= 60.0 or r < 1.5 or not Wild._open(s.x, s.y, 0.8) or Land.fresh(s.x, s.y) != null: continue
		var w := s - d * 6.0
		if not Shoals.wet(w.x, w.y, 0.4): continue
		await to(s.x, s.y, w.x, w.y)
		if not h().swim and Fish._where(h(), Fish.SHORT) != null: return true
	say("!! no place at " + name_)
	return false

## One cast from first to last, for looking at.
func look_at_it(name_: String, kind: String, cm: float, o := {}) -> void:
	await rod()
	Fish.next = {"kind": kind, "cm": cm, "in": 4.0}
	var v = main.view
	v.pitch = o.get("pitch", 0.16)
	button(MOUSE_BUTTON_LEFT, true)
	if Fish.state() == null: say("no cast: one %s, fixed %s, ground %s, swim %s, deck %.2f, p %s, hand %s" % [h().one, h().fixed, h().ground, h().swim, h().deck, h().p, Play.hand_kind()])
	await secs(o.get("hold", 0.7))
	await pic(name_ + "_1wind")
	button(MOUSE_BUTTON_LEFT, false)
	await until(func(): return Fish.state() == null or Fish.state().s == "fly" and Fish.state().t > 0.33, 3.0)
	await pic(name_ + "_2fly")
	await until(func(): return Fish.state() == null or Fish.state().s == "wait" and Fish.state().t > 2.4, 4.0)
	await pic(name_ + "_3wait")
	await until(func(): return Fish.state() == null or Fish.state().bite > 0.0, 14.0)
	await secs(0.25)
	await pic(name_ + "_4bite")
	click()
	button(MOUSE_BUTTON_LEFT, true)
	await secs(0.15)
	await pic(name_ + "_5strike")
	await until(func(): return Fish.state() == null or Fish.state().s != "play" or Fish.state().mood == "run" and Fish.state().mt > 0.45, 4.0)
	await pic(name_ + "_6run")
	if Fish.state() and Fish.state().s == "play":
		var st: Dictionary = Fish.state()
		var right := Vector2(-cos(v.yaw), sin(v.yaw))
		var k := KEY_A if Vector2(sin(st.yaw), cos(st.yaw)).dot(right) > 0.0 else KEY_D
		key(k)
		await secs(0.35)
		await pic(name_ + "_7lean")
		await until(func(): return Fish.state() == null or Fish.state().s != "play" or Fish.state().mood == "comes", 4.0)
		key(k, false)
		await secs(0.4)
		await pic(name_ + "_8draw")
	await until(func(): return Fish.state() == null or Fish.state().s != "play", 40.0)
	button(MOUSE_BUTTON_LEFT, false)
	await secs(0.22)
	await pic(name_ + "_9lift")
	await secs(1.0)
	await pic(name_ + "_10up")
	await until(func(): return Fish.state() == null, 5.0)
	say("%s: %s, %s" % [name_, Fish.last, bag()])

## Ten pictures of one leading, as far apart as `every`, from the first moment of a run: he is let go so long, then the rod is leaned against it, then he is drawn. The whole picture each time, at its full size.
func strip() -> void:
	var kind: String = main.args.get("kind", "pike")
	if main.args.has("sky"): Sky3.set_kind(main.args.sky)
	await place(main.args.get("at", "pier"))
	await rod()
	main.view.pitch = 0.16
	if not await till_bite(kind, float(main.args.get("cm", "74")), 1.5, 0.9): return want(false, "nothing bit")
	click()
	button(MOUSE_BUTTON_LEFT, true)
	var first := func() -> bool: return Fish.state() == null or Fish.state().s != "play" or Fish.state().mood in ["run", "hang", "tug", "stuck"]
	await until(first, 12.0)
	var k := 0
	var every := float(main.args.get("every", "0.24"))
	for i in 10:
		if Fish.state() == null or Fish.state().s != "play": break
		var st: Dictionary = Fish.state()
		say("%d: %s, load %.2f, bent %.2f, side %+.2f, lean %+.1f, wake %.2f, flash %.2f, off %.1f" % [i, st.mood, st.load, Fish.it._bend.length(), Vector2(sin(st.yaw), cos(st.yaw)).dot(Vector2(-cos(main.view.yaw), sin(main.view.yaw))), st.lean, st.one.wake, st.one.flash, st.d])
		await pic("strip_%d" % i)
		if i == 2 and st.mood == "run":
			k = KEY_A if Vector2(sin(st.yaw), cos(st.yaw)).dot(Vector2(-cos(main.view.yaw), sin(main.view.yaw))) > 0.0 else KEY_D
			key(k)
		if k and st.mood in ["turned", "comes"]:
			key(k, false)
			k = 0
		await secs(every)
	if k: key(k, false)
	button(MOUSE_BUTTON_LEFT, false)

func look_() -> void:
	var kind: String = main.args.get("kind", "pike")
	var cm := float(main.args.get("cm", "62"))
	if main.args.has("sky"): Sky3.set_kind(main.args.sky)
	await place(main.args.get("at", "pier"))
	await look_at_it("look", kind, cm)
	if main.args.has("again"): await look_at_it("sit", kind, cm)

## Casts and waits for the bite, by the button; false if nothing came of it.
func till_bite(kind := "", cm := 0.0, in_ := 1.2, hold := 0.5) -> bool:
	if kind: Fish.next = {"kind": kind, "in": in_}.merged({"cm": cm} if cm else {})
	button(MOUSE_BUTTON_LEFT, true)
	await secs(hold)
	button(MOUSE_BUTTON_LEFT, false)
	if not await until(func(): return Fish.state() == null or Fish.state().s == "wait", 4.0) or Fish.state() == null: return false
	return await until(func(): return Fish.state() == null or Fish.state().bite > 0.0, 20.0) and Fish.state() != null

const LEANS := {-1: KEY_A, 1: KEY_D}

## Brings it in as so good a player does. late: seconds behind what he sees; wrong: how often he leans the wrong way; draws: how much of the time he holds the button. Gives back how long it took, under nought if it was lost.
func bring_in(late: float, wrong: float, draws: float, lean := true) -> float:
	var seen := []      # what he has seen, and acts on so much later
	var down := false
	var on := 0
	var t := 0.0
	var runs := -1
	var side_wrong := false
	button(MOUSE_BUTTON_LEFT, true)
	if draws <= 0.0: button(MOUSE_BUTTON_LEFT, false)
	else: down = true
	while Fish.state() != null and Fish.state().s == "play" and t < (30.0 if draws <= 0.0 else 90.0):
		var st: Dictionary = Fish.state()
		var right := Vector2(-cos(main.view.yaw), sin(main.view.yaw))
		var side: float = Vector2(sin(st.yaw), cos(st.yaw)).dot(right)
		seen.append([t, st.mood, side, st.runs])
		while seen.size() > 1 and seen[1][0] <= t - late: seen.pop_front()
		var q: Array = seen[0]
		if q[3] != runs:
			runs = q[3]
			side_wrong = randf() < wrong
		var to := 0
		if lean and q[1] == "run" and q[0] <= t - late: to = (-1 if q[2] > 0.0 else 1) * (-1 if side_wrong else 1)
		if to != on:
			if on: key(LEANS[on], false)
			if to: key(LEANS[to])
			on = to
		if draws > 0.0 and draws < 1.0:
			var hold := fposmod(t, 2.0) < 2.0 * draws
			if hold != down:
				button(MOUSE_BUTTON_LEFT, hold)
				down = hold
		await step()
		t += F
	if on: key(LEANS[on], false)
	button(MOUSE_BUTTON_LEFT, false)
	return t if Fish.state() != null and Fish.state().s == "up" else -t

func bring() -> void:
	await to(PIER.x, PIER.y, PIER.x + 9.0, PIER.y + 5.0)
	await rod()
	var N := int(main.args.get("n", "5"))
	var only: String = main.args.get("only", "")
	for k: String in Fishes.ORDER:
		if only and not k in only.split(","): continue
		var K: Dictionary = Fishes.KIND[k]
		var row := []
		for who in ["good", "clumsy", "nothing"]:
			var T := []
			var lost := 0
			for i in N:
				var cm: float = lerpf(K.cm[0], K.cm[1], 0.12 + 0.6 * i / maxf(1.0, N - 1.0))
				if not await till_bite(k, cm):
					want(false, "%s: nothing bit" % k)
					continue
				click()
				var t: float = await {"good": bring_in.bind(0.2, 0.0, 1.0), "clumsy": bring_in.bind(0.4, 0.5, 0.75), "nothing": bring_in.bind(0.0, 0.0, 0.0, false)}[who].call()
				if t >= 0.0: T.append(t)
				elif t > (-29.0 if who == "nothing" else -89.0): lost += 1
				if who == "nothing" and t < -29.0: Fish.stop()
				await until(func(): return Fish.state() == null, 6.0)
			T.sort()
			row.append("%s %s (%s to %s), lost %d" % [who, "-" if T.is_empty() else "%.1f s" % T[T.size() / 2], "-" if T.is_empty() else "%.1f" % T[0], "-" if T.is_empty() else "%.1f" % T[-1], lost])
			if who == "nothing": want(lost == 0 or K.fight in ["rush", "leaps", "zigzag", "weight"], "%s is not lost by doing nothing, unless it runs" % k)
			if who != "nothing": want(lost == 0, "%s comes in for a %s player" % [k, who])
		say("%-10s %s" % [k, "   ".join(row)])

## A hundred casts at ten waters: how long he waits, how long it takes, what bit.
func waters() -> void:
	var N := int(main.args.get("n", "10"))
	var W := []
	var B := []
	for p: String in PLACES:
		if main.args.get("only", p) != p: continue
		if not await place(p): continue
		await rod()
		var got := {}
		var waits := []
		var fights := []
		for i in N:
			Play.S.day.t = [5.0, 8.0, 11.0, 13.0, 16.0, 18.5, 20.0, 21.5, 23.5, 2.0][i % 10]
			button(MOUSE_BUTTON_LEFT)
			await secs(randf_range(0.1, 1.2))
			button(MOUSE_BUTTON_LEFT, false)
			if not await until(func(): return Fish.state() == null or Fish.state().s == "wait", 4.0) or Fish.state() == null:
				want(false, "%s: a cast that came to nothing" % p)
				await secs(1.0)
				continue
			var t0 := secs_played
			await until(func(): return Fish.state() == null or Fish.state().bite > 0.0, 25.0)
			if not want(Fish.state() != null and Fish.state().bite > 0.0, "%s: a bite" % p if Fish.state() == null or Fish.state().bite <= 0.0 else ""): continue
			waits.append(secs_played - t0)
			click()
			var kind: String = Fish.state().under.kind
			var t := await bring_in(0.3, 0.2, 0.9)
			if t > 0.0: fights.append(t)
			else: want(false, "%s: %s lost after %.1f" % [p, kind, -t])
			got[kind] = got.get(kind, 0) + 1
			await until(func(): return Fish.state() == null, 6.0)
			await secs(0.3)
		W.append_array(waits)
		B.append_array(fights)
		say("%-12s %-8s waits %s  fights %s  %s" % [p, Fishes.water(h().p.x + sin(h().yaw) * 7.0, h().p.z + cos(h().yaw) * 7.0), _row(waits), _row(fights), got])
	say("all: %d bites, waits %s, fights %s" % [W.size(), _row(W), _row(B)])

func _row(L: Array) -> String:
	if L.is_empty(): return "-"
	var q := L.duplicate()
	q.sort()
	return "%.1f (%.1f to %.1f)" % [q[q.size() / 2], q[0], q[-1]]

## Nothing ever holds him: from any key, in any part of it, to his feet moving.
func frees() -> void:
	await place("pier")
	Play.S.did["blow"] = 1
	var worst := 0.0
	for part: String in ["wind", "fly", "wait", "sits", "play", "up", "up_sits"]:
		for k: String in ["w", "a", "d", "s", "space", "q", "right"]:
			if part == "play" and k in ["w", "a", "d"]: continue      # they lead the fish
			await tp(PIER.x, PIER.y - 3.0, PIER.x + 9.0, PIER.y + 2.0)
			Fish.stop()
			Fish._spot = {}
			await rod()
			if part in ["sits", "up_sits"]: Fish._spot = {"x": h().p.x, "z": h().p.z, "n": 3, "at": Fish._clock}
			Fish.next = {"kind": "perch", "cm": 24.0, "in": 1.6 if part in ["play", "up", "up_sits"] else 9.0}
			button(MOUSE_BUTTON_LEFT)
			await secs(0.5)
			if part != "wind": button(MOUSE_BUTTON_LEFT, false)
			if part == "fly": await until(func(): return Fish.state() and Fish.state().s == "fly", 2.0)
			if part in ["wait", "sits"]: await secs(2.6)
			if part in ["play", "up", "up_sits"]:
				await until(func(): return Fish.state() and Fish.state().bite > 0.0, 12.0)
				click()
				await step(2)
				if part != "play":
					await bring_in(0.2, 0.0, 1.0)
					await secs(0.7)
				else: await secs(0.4)
			if (part == "sits" or part == "up_sits") and not Fish.sits(): want(false, "he does not sit for " + part)
			var p0: Vector3 = h().p
			var code: int = {"w": KEY_W, "a": KEY_A, "s": KEY_S, "d": KEY_D, "space": KEY_SPACE, "q": KEY_Q}.get(k, 0)
			var t := 0.0
			if code: key(code)
			else: button(MOUSE_BUTTON_RIGHT)
			while t < 1.5:
				await step()
				t += F
				if k == "right" and Fish.state() == null and not Fish.sits() and h().fixed == null: break
				if k != "right" and (h().p.distance_to(p0) > 0.04 or h().speed > 1.0): break
			if code: key(code, false)
			else: button(MOUSE_BUTTON_RIGHT, false)
			button(MOUSE_BUTTON_LEFT, false)
			worst = maxf(worst, t)
			if t > 0.25 or main.args.has("all"): want(t <= 0.25, "%s, %s: %.2f s" % [part, k, t])
			await secs(0.6)
	say("the longest from a key to his feet moving: %.2f s" % worst)
	want(worst <= 0.25, "nothing holds him")

## Through the ice: a hole beside him, and the same as at any water.
func hole() -> void:
	await place("lake")
	Play.S.season = "winter"
	Sky3.set_season("winter", true)
	await until(func(): return Ice._job < 0, 8.0)
	Ice.settle()
	await secs(0.5)
	var x: float = h().p.x + sin(h().yaw) * 5.0
	var z: float = h().p.z + cos(h().yaw) * 5.0
	await tp(x, z, x + sin(h().yaw) * 5.0, z + cos(h().yaw) * 5.0)
	want(Ice.at(h().p.x, h().p.z) > 0.2 and not h().swim, "he stands on the ice of a lake, %.2f" % Ice.at(h().p.x, h().p.z))
	Ice.cut(h().p.x + sin(main.view.yaw) * 1.3, h().p.z + cos(main.view.yaw) * 1.3)
	await rod()
	await until(func(): return h().one.is_empty(), 4.0)      # the ice came under him in the water: he gets up first
	for i in int(main.args.get("n", "4")):
		var t0 := secs_played
		want(await till_bite("", 0.0, 0.0, 0.2), "a bite in the hole")
		if Fish.state() == null: continue
		var kind: String = Fish.state().under.kind
		if i == 1: await pic("hole_bite", {"dist": 3.6, "pitch": 0.3, "yaw": 0.7})
		click()
		var t1 := secs_played
		if i == 1:
			button(MOUSE_BUTTON_LEFT)
			await secs(0.8)
			await pic("hole_play", {"dist": 3.6, "pitch": 0.3, "yaw": 0.7})
		var t := await bring_in(0.3, 0.2, 0.9)
		want(t > 0.0, "%s through the hole: waited %.1f, brought in %.1f" % [kind, t1 - t0, t])
		if i == 1:
			await secs(0.9)
			await pic("hole_up", {"dist": 3.6, "pitch": 0.2, "yaw": 2.6})
		await until(func(): return Fish.state() == null, 6.0)
		await secs(1.1)      # what is won is looked for once a second
		if t > 0.0: want(Play.S.did.has("caught:ice") and Feats.won("ice"), "and it counts as one through the ice")

## As at his desk: the game goes by its own frames and the true clock, and what is pressed comes in where a keyboard's and a mouse's presses do. Not with --fixed-fps.
var _live := false
var _due := 0          ## when the next step of a sixtieth is over, in millionths
var _slow := 0
var _frames := 0

func _real() -> void:
	_due += int(F * 1e6)
	while Time.get_ticks_usec() < _due:
		var a := Time.get_ticks_usec()
		await get_tree().process_frame
		_frames += 1
		if Time.get_ticks_usec() - a > 25000: _slow += 1
	secs_played += F

func key(c: int, on := true) -> void:
	if not _live: return super.key(c, on)
	var e := InputEventKey.new()
	e.physical_keycode = c
	e.keycode = c
	e.pressed = on
	Input.parse_input_event(e)

func button(b: int, on := true, at := Vector2(-1, -1)) -> void:
	if not _live: return super.button(b, on, at)
	var e := InputEventMouseButton.new()
	e.button_index = b
	e.pressed = on
	Input.parse_input_event(e)

func live() -> void:
	await to(PIER.x, PIER.y, PIER.x + 9.0, PIER.y + 5.0)
	await rod()
	_live = true
	main.by_hand = false
	_due = Time.get_ticks_usec()
	for q: Array in [["perch", 24.0], ["pike", 64.0], ["cod", 60.0], ["garfish", 66.0], ["eel", 70.0]]:
		if not want(await till_bite(q[0], q[1]), "%s: a bite" % q[0]): continue
		await secs(0.25)
		click()
		await secs(0.1)      # what comes in through Input is there the frame after
		want(Fish.state() != null and Fish.state().s == "play", "%s is on the hook" % q[0])
		var t := await bring_in(0.25, 0.25, 1.0)
		want(t > 0.0, "%s of %d cm: %.1f s by the true clock" % [q[0], q[1], absf(t)])
		await until(func(): return Fish.state() == null, 6.0)
		await secs(0.5)
	# from the seat to his feet: a step to the side with the rod out
	await till_bite("perch", 20.0, 6.0)
	var p: Vector3 = h().p
	key(KEY_S)
	var a := Time.get_ticks_usec()
	while Vector2(h().p.x - p.x, h().p.z - p.z).length() < 0.02 and Time.get_ticks_usec() - a < 2000000: await get_tree().process_frame
	var took := (Time.get_ticks_usec() - a) / 1e6
	key(KEY_S, false)
	want(took < 0.25, "from the key to his feet moving %.3f s" % took)
	say("%d frames in %.0f s, %d of them over 25 ms" % [_frames, secs_played, _slow])
	_live = false
	main.by_hand = true

## What it costs, in thousandths of a second: far from water, by it, and with a fish on.
func cost() -> void:
	var f := func(n: int) -> float:
		var t := 0
		for i in n:
			var a := Time.get_ticks_usec()
			Fish.tick(1.0 / 120.0)
			t += Time.get_ticks_usec() - a
			if i % 8 == 0: await step()
		return t / 1000.0 / n
	await tp(60.0, 4.0, 60.0, 20.0)
	await secs(1.0)
	say("in the wood: %.3f ms" % await f.call(400))
	await place("pier")
	await rod()
	await secs(4.0)
	say("at the jetty, %d fish: %.3f ms" % [Shoals.all.size(), await f.call(400)])
	await till_bite("pike", 80.0, 1.5)
	say("waiting: %.3f ms" % await f.call(60))
	click()
	await secs(0.3)
	if Fish.state(): say("with him on, %s: %.3f ms" % [Fish.state().s, await f.call(60)])
	Fish.stop()
	# and those of the quest: the two on the bench, and she before her reeds
	var g := func(c: Callable) -> float:
		var t := 0
		for i in 300:
			var a := Time.get_ticks_usec()
			c.call(1.0 / 120.0)
			t += Time.get_ticks_usec() - a
			if i % 8 == 0: await step()
		return t / 300000.0
	for d: String in ["talk:gamli:gudrun", "talk:nanna:gudrun", "talk:ketil:gudrun", "talk:gamli:hook", "talk:ketil:hook"]: Play.did(d)
	Play.S.fishing.lesson = "done"
	Play.S.fishing.gudrun = "let-go"
	await to(700.0, 600.0, 700.0, 700.0)
	await hour(19.0)
	await secs(2.0)
	await place("pier")
	await secs(4.0)
	say("Gamli%s, the bench: %.3f ms; Gudrun far off: %.3f ms" % [" and Ketil" if Company.with_him() else "", await g.call(Gamli.tick), await g.call(Gudrun.tick)])

## What there is by the water at a place, for whoever lays something there.
func probe() -> void:
	await place("pier")
	for f: Dictionary in Village.fires: if absf(f.z - 700.0) < 60.0 and absf(f.x - 857.0) < 80.0: print("fire ", f)
	for f: Dictionary in Village.seats: if absf(f.z - 700.0) < 60.0 and absf(f.x - 857.0) < 80.0: print("seat ", f)
	for p: Dictionary in Village.places: if int(p.i) in [2, 5]: print(p)
	for n: String in Things.kinds:
		for i in Things.count(n):
			var a := Things.index(n, i) * 16
			var p := Vector2(Things.raw[a + 9], Things.raw[a + 11])
			if absf(p.x - 857.0) < 40.0 and absf(p.y - 700.0) < 45.0 and (n in ["pot", "cauldron", "fireRing", "logSeat", "bench", "barrel", "crate"] or "oat" in n or "fire" in n.to_lower() or "pot" in n.to_lower()): print(n, " %.2f %.2f %.2f" % [p.x, Things.raw[a + 10], p.y])
	for z in range(732, 748, 1):
		var s := ""
		for x in range(856, 876, 1): s += "%6.2f" % Waves.depth(x, z)
		print("z%d x856.. %s" % [z, s])
	for z in range(380, 424, 3):
		var s := ""
		for x in range(640, 690, 3): s += "%6.1f%s" % [Waves.depth(x, z), "f" if Land.fresh(x, z) != null else " "]
		print("z%d x640.. %s" % [z, s])
	for n in 8: print("day ", n + 1, " early %.2f late %.2f" % [Weather.calm(n + 1, 6.0), Weather.calm(n + 1, 20.5)])

# ---------------------------------------------------------------- the quest

var _line := ""

## Beside what a bot's step does: what is said meanwhile is written down.
var _passing := 0      ## steps in which somebody says something in passing, and in which one of these stands beside a line of Gamli's
var _both := 0

func step(n := 1) -> void:
	for i in n:
		if _live: await _real()
		else: await super.step()
		_passing += 1 if Murmurs.who != null else 0
		_both += 1 if Murmurs.who != null and UiSays.who != null else 0
		var x: String = "" if UiSays._q.is_empty() else str(UiSays._q[0].x)
		if x != _line and x: say("      %s: \"%s\"" % [UiSays._q[0].who.n if UiSays._q[0].who else "(himself)", x])
		_line = x

func hour(t: float) -> void:
	Play.S.day.t = t
	main.step(0.02)

## Up to somebody, wherever he is, and a word with him.
func speak(who: String) -> Array:
	var q: Folk.Soul = Folk.by_name(who)
	if q == null:
		say("!! nobody is called " + who)
		return []
	for go in 6:
		if dist(q.x, q.z) > 25.0:
			await to(q.x + 3.0, q.z + 3.0, q.x, q.z)
			await secs(0.5)
		if q.sits or q.st == "stay": await tp(q.x + sin(q.yaw + 2.6) * 1.3, q.z + cos(q.yaw + 2.6) * 1.3, q.x, q.z)
		else: await tp(q.x + sin(q.yaw) * 1.4, q.z + cos(q.yaw) * 1.4, q.x, q.z)
		await secs(0.4)
		if label() == "Talk" and Play.what().get("who") == q: break
		await secs(1.0)
	say("%s:" % who)
	var L := await talk()
	UI.shut()
	return L

func goal(id: String, s: String) -> void: want(Quests._state(id) == s, "%s is %s" % [id, s if s else "not begun"] + ("" if Quests._state(id) == s else ", but " + Quests._state(id)))

## One fish as a player of his kind lands it; gives back its kind, or "".
func one(late: float, wrong: float) -> String:
	var had := int(Play.S.did.get("caught:fish", 0))
	if not await till_bite():
		await until(func(): return Fish.state() == null, 3.0)
		return ""
	var kind: String = Fish.state().under.kind
	await secs(late)
	var t := await bring_in(late, wrong, 1.0 if late < 0.3 else 0.8)
	if t < 0.0: say("   %s: lost after %.1f s" % [kind, -t])
	else: say("   %s, %.0f cm: %.1f s" % [kind, Fish.state().cm, t])
	await until(func(): return Fish.state() == null, 5.0)
	return kind if int(Play.S.did.get("caught:fish", 0)) > had else ""

func quest() -> void:
	var save: String = main.args.get("save", "new")
	var how: String = main.args.get("how", "let-go")
	var good: bool = main.args.get("player", "good") == "good"
	var late := 0.2 if good else 0.45
	var wrong := 0.0 if good else 0.5
	var only: Array = Array(str(main.args.get("only", "lesson,three,truths,reeds,hooks,evening")).split(","))
	if out: DirAccess.make_dir_recursive_absolute(out)
	h().one = {}
	Quests.behind(1)
	for q: Dictionary in Quests.all(): if int(q.chapter) == 1 and not q.id in ["quest.fish", "quest.gudrun"]: Play.S.quests[q.id] = {"s": "done", "shown": [], "day": 1}
	Play.did("talk:jorunn:greet")
	Play.S.quests.erase("quest.fish")
	Play.S.quests.erase("quest.gudrun")
	match save:
		"begun":      # as a save from before the lesson was a lesson: he has been taught, and has no fish yet
			Play.S.c1.gamli = 2
			for d: String in ["talk:gamli:meet", "made:rod", "talk:gamli:lesson"]: Play.did(d)
			Play.S.quests["quest.fish"] = {"s": "open", "shown": [], "day": 1}
			Play.S.fishing.erase("lesson")
			Play.give("rod", 1)
		"done":
			Play.S.c1.gamli = 2
			for d: String in ["talk:gamli:meet", "made:rod", "talk:gamli:lesson", "caught:fish"]: Play.did(d)
			Play.S.held.fish = 1
			Play.S.quests["quest.fish"] = {"s": "done", "shown": [], "day": 1}
			Play.S.fishing.erase("lesson")
			Play.give("rod", 1)
	Quests.look(true)
	await hour(10.0)
	if save != "done" and "lesson" in only: await _lesson(save, late, wrong)
	elif save != "done": 
		Gamli.stage()
		Play.S.fishing.lesson = "done"
		Play.S.quests["quest.fish"] = {"s": "done", "shown": [], "day": 1}
		for d: String in ["talk:gamli:meet", "made:rod", "talk:gamli:lesson", "caught:pike", "talk:gamli:soup"]: Play.did(d)
		if Play.count("rod") < 1: Play.give("rod", 1)
	else:
		want(Gamli.stage() == "done", "an old save in which his quest is done has the lesson behind it")
		goal("quest.fish", "done")
	if "three" in only: await _three(late, wrong)
	elif Fishes.kinds() < 3: for k: String in ["perch", "herring", "cod"]: Play.S.fish[k] = {"n": 1, "cm": 30.0, "at": "Tangholm", "day": 1, "t": 12.0, "season": "summer"}
	if "truths" in only: await _truths()
	else: for d: String in ["talk:gamli:gudrun", "talk:nanna:gudrun", "talk:ketil:gudrun"]: Play.did(d)
	Quests.look(true)
	if "reeds" in only: await _reeds(late, wrong, how)
	elif "hooks" in only or "evening" in only: Gudrun.choose(how)
	if "hooks" in only: await _hooks()
	elif "evening" in only:
		for d: String in ["talk:gamli:hook", "talk:ketil:hook"]: Play.did(d)
		Quests.look(true)
	if "evening" in only: await _evening_()
	if "winter" in only: await _winter_()
	say("in passing: %.0f s of talk about him; beside a line of Gamli's or Ketil's: %.2f s" % [_passing * F, _both * F])
	want(_both * F < 0.1, "the two never speak over one another")

func _lesson(save: String, late: float, wrong: float) -> void:
	goal("quest.fish", "open")
	var t0 := secs_played
	if save == "new":
		await speak("Gamli")
		goal("quest.fish", "open")
		want(Gamli.stage() == "rod", "he has the word on hazel")
		await speak("Gamli")
		Play.give("wood", 6)
		Play.give("fiber", 6)
		await make("rod")
		await speak("Gamli")
	want(Gamli.stage() == "sit", "he is to sit down: " + Gamli.stage())
	await rod()
	await to(PIER.x, PIER.y, PIER.x + 6.0, PIER.y + 1.5)
	await until(func(): return Gamli.sits(), 20.0)
	want(Gamli.sits(), "Gamli sits on his bench with his rod")
	await pic("q_sit", {"dist": 5.0, "pitch": 0.2})
	await secs(3.0)
	var told := secs_played
	button(MOUSE_BUTTON_LEFT, true)
	await secs(0.6)
	button(MOUSE_BUTTON_LEFT, false)
	if not await until(func(): return Fish.state() != null and Fish.state().bite > 0.0, 12.0): return say("!! no bite: " + str(Fish.state()))
	say("the first bite after %.1f s: %s" % [secs_played - told, Fish.state().under.kind])
	want(Fish.state().under.kind == "perch", "it is a perch")
	await secs(late)
	await pic("q_bite")
	await bring_in(late, wrong, 1.0)
	await pic("q_perch")
	await until(func(): return Fish.state() == null, 5.0)
	want(Gamli.stage() == "turn", "the pike is next: " + Gamli.stage())
	await secs(6.0)
	for n in 8:
		var k := await one(late, wrong)
		say("   fish %d: %s" % [n + 2, k if k else "nothing"])
		await secs(4.0)
		if Gamli.stage() == "soup": break
	want(Gamli.stage() == "soup", "the small pike is up")
	await secs(12.0)
	Fish.stop()
	await tp(853.0, 700.0, 855.4, 689.5)
	for i in 80: await secs(0.5)
	var q := Gamli.him()
	say("he is at %.1f, %.1f, %s, sits %s" % [q.x, q.z, q.st, q.sits])
	await speak("Gamli")
	want(Play.S.held.has("l_soup") and Play.count("fishSoup") > 0, "the soup and how it is made")
	goal("quest.fish", "done")
	await pic("q_soup", {"dist": 4.0, "pitch": 0.2})
	say("the lesson took %.1f minutes" % ((secs_played - t0) / 60.0))

func _three(late: float, wrong: float) -> void:
	await rod()
	await to(PIER.x, PIER.y, PIER.x + 6.0, PIER.y + 1.5)
	var n := 0
	while Fishes.kinds() < 3 and n < 14:
		n += 1
		await one(late, wrong)
		await secs(0.5)
	want(Fishes.kinds() >= 3, "%d kinds in %d casts" % [Fishes.kinds(), n])

func _truths() -> void:
	Quests.look()
	say("marks: " + str(Quests.marks().map(func(m): return [m.get("q").n if m and m.get("q") is Folk.Soul else "", m.get("done", false)])))
	await speak("Gamli")
	want(Play.S.did.has("talk:gamli:gudrun"), "he has told of her")
	goal("quest.gudrun", "open")
	await speak("Gamli")
	await hour(11.0)
	await speak("Nanna")
	want(Play.S.did.has("talk:nanna:gudrun"), "Nanna has said when")
	await speak("Ketil")
	want(Play.S.did.has("talk:ketil:gudrun"), "Ketil has said with what")
	await speak("Ketil")
	await speak("Gamli")

## Four pictures out of her fight, one of them in the air.
func shots() -> void:
	var n := 0
	var last := -9.0
	while Fish.state() and Fish.state().s == "wait": await get_tree().process_frame
	while Fish.state() and Fish.state().s == "play" and n < 6:
		await get_tree().process_frame
		if Fish.state() and Fish.state().s == "play" and (secs_played - last > 4.0 or Fish.state().mood == "leap" and secs_played - last > 1.0):
			last = secs_played
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg("%s/q_fight%d_%s.jpg" % [out, n, Fish.state().mood if Fish.state() else ""], 0.9)
			n += 1

## Before her reeds.
func _by_her() -> void:
	await to(651.5, 399.0, Gudrun.HOME.x, Gudrun.HOME.y)
	await rod()

func _reeds(late: float, wrong: float, how: String) -> void:
	await hour(12.5)
	Sky3.set_kind("wind")
	await _by_her()
	await tp(652.6, 398.5, Gudrun.HOME.x, Gudrun.HOME.y)
	await secs(2.0)
	await pic("q_reeds_noon")
	say("he stands at %.1f, %.2f, %.1f; still %s; her %s" % [h().p.x, h().p.y, h().p.z, Gudrun.still(), Gudrun.her])
	for i in Play.S.slots.size(): if Play.S.slots[i] and Play.S.slots[i].it == "fish": Play.S.slots[i] = null
	if await till_bite(): say("   without a perch: %s bites" % Fish.state().under.kind)
	await secs(0.2)
	await bring_in(0.2, 0.0, 1.0)
	await until(func(): return Fish.state() == null, 5.0)
	say("   fish in the bag: %d" % Play.count("fish"))
	Play.give("fish", 2)
	if await till_bite(): say("   with one, in the wind: %s, %s" % [Fish.state().under.kind, Fish.state().has("great")])
	want(Fish.state() == null or not Fish.state().has("great"), "she does not come in the wind")
	Fish.stop()
	Sky3.set_kind("clear")
	await hour(20.4)
	var t := 0.0
	while not Gudrun.still() and t < 60.0:
		await secs(1.0)
		t += 1.0
	want(Gudrun.still(), "it is still %.0f s after" % t)
	await until(func(): return Gudrun.her != null, 5.0)
	await secs(4.0)
	say("she is %s" % ("there, %.0f m off, %.2f deep" % [Gudrun.her.p.distance_to(Vector2(h().p.x, h().p.z)), Gudrun.her.deep] if Gudrun.her else "not there"))
	if Gudrun.her: look(Gudrun.her.p.x, Gudrun.her.p.y)
	await secs(1.0)
	await pic("q_gudrun")
	var goes := 0
	while goes < 6 and not Gudrun.over():
		goes += 1
		if Gudrun.her: look(Gudrun.her.p.x, Gudrun.her.p.y)
		if not await till_bite():
			say("   cast %d: nothing" % goes)
			await secs(1.0)
			continue
		say("   cast %d: %s, %s" % [goes, Fish.state().under.kind, "she" if Fish.state().has("great") else "not she"])
		await secs(late)
		var great: bool = Fish.state().has("great")
		if out: shots()
		var b := await bring_in(late, wrong, 1.0 if late < 0.3 else 0.8)
		say("   %.1f s with it on: %s" % [absf(b), "up" if b > 0.0 else "gone"])
		if great and b > 0.0: break
		await until(func(): return Fish.state() == null, 5.0)
		await secs(2.0)
	await secs(1.2)
	await pic("q_up", {"dist": 4.0})
	await secs(3.0)
	say("what E does: " + label())
	want(Gudrun.asks(), "she is his to decide about")
	if how == "kept":
		button(MOUSE_BUTTON_WHEEL_DOWN)
		button(MOUSE_BUTTON_WHEEL_DOWN, false)
		await step(3)
	say("what E does: " + label())
	await pic("q_choice")
	tap(KEY_E)
	await step(5)
	want(Gudrun.result() == how, "what becomes of her: " + Gudrun.result())
	want(Play.count("hookNotch") == 1 and Play.count("hookTwist") == 1, "both hooks in the bag")
	await secs(2.0)
	await pic("q_after")
	await secs(8.0)
	say("the bag: " + bag())

## Her reeds and she in them, for looking at.
func patch_() -> void:
	for d: String in ["talk:gamli:gudrun", "talk:nanna:gudrun", "talk:ketil:gudrun"]: Play.did(d)
	Sky3.set_kind("clear")
	await hour(20.4)
	await _by_her()
	look(Gudrun.HOME.x, Gudrun.HOME.y)
	await secs(4.0)
	await until(func(): return Gudrun.her != null, 9.0)
	await secs(5.0)
	await pic("p_all")
	await pic("p_steep", {"pitch": 0.5, "dist": 7.0})
	for i in 3:
		await secs(5.0)
		say("she is at %s, yaw %.2f, v %.2f, deep %.2f" % [Gudrun.her.p, Gudrun.her.yaw, Gudrun.her.v, Gudrun.her.deep])
		await pic("p_go%d" % i, {"pitch": 0.3})
	await hour(12.0)
	await secs(4.0)
	await pic("p_noon")

func depths() -> void:
	for q: Dictionary in Land._water:
		if q.k != "river": continue
		print("RIV ", q.pts.size(), " w ", q.w)
		for p: Array in q.pts.slice(-14): print("RIV    %.1f %.1f  water %.2f half %.1f v %.2f bed %.2f" % [p[0], p[1], p[2], p[3], p[4], Land.height(p[0], p[1])])
	await _by_her()
	for z in range(380, 424, 2): print("%4d " % z, " ".join(range(646, 700, 2).map(func(x): return "%5.1f" % Waves.depth(x, z))))

## Every clump of reeds and every bush within r of a place.
func clumps(x: float, z: float, r: float) -> Array:
	var L := []
	for n: String in Things.kinds:
		if not (n.begins_with("reeds") or n.begins_with("bush")): continue
		for i in Things.count(n):
			var o := Things.xf(Things.index(n, i)).origin
			if Vector2(o.x - x, o.z - z).length() < r: L.append(Vector2(o.x, o.z))
	return L

## What he holds up is seen from any side: he stands in the thick of the reeds, at hers and in a common bed, and is looked at from four sides, with what stands between left standing (a) and given way (b).
func shows() -> void:
	Sky3.set_kind("clear")
	await hour(float(main.args.get("hour", "19.6")))
	var beds := [["hers", Gudrun.HOME, "pike", Gudrun.CM]]
	var far := Vector2.INF      # the thickest bed that is not hers
	var most := 0
	var all_ := clumps(60.0, 200.0, 420.0)
	for c: Vector2 in all_:
		var n := all_.filter(func(o: Vector2) -> bool: return o.distance_to(c) < 5.0).size()
		if c.distance_to(Gudrun.HOME) > 60.0 and n > most and Waves.depth(c.x, c.y) > 0.05:
			most = n
			far = c
	say("a common bed at %.1f, %.1f with %d clumps" % [far.x, far.y, most])
	beds.append(["bed", far, "pike", 78.0])
	for b: Array in beds:
		var m: Vector2 = b[1]
		await to(m.x + 20.0, m.y, m.x, m.y)
		# there where most of them stand round him and he still has his feet on the ground
		var best := Vector2.INF
		var got := -1
		var L := clumps(m.x, m.y, 22.0)
		for i in 400:
			var p := m + Vector2.from_angle(i * 2.39996) * sqrt(i) * 0.75
			if Waves.depth(p.x, p.y) > 0.75: continue
			var n := L.filter(func(o: Vector2) -> bool: return o.distance_to(p) < 3.4).size()
			if L.any(func(o: Vector2) -> bool: return o.distance_to(p) < 0.55): n = 0
			if n > got:
				got = n
				best = p
		await tp(best.x, best.y, m.x, m.y)
		await rod()
		say("%s: he stands at %.1f, %.1f, %d clumps within 3.4 m" % [b[0], best.x, best.y, got])
		var w: Variant = null
		for i in 24:      # wherever there is water for a float
			look(h().p.x + sin(i * 0.262) * 6.0, h().p.z + cos(i * 0.262) * 6.0)
			await secs(0.2)
			w = Fish._where(h(), Fish.SHORT)
			if w != null: break
		if not want(w != null, "water before him"): continue
		if not want(await till_bite(b[2], b[3], 1.2, 0.05), "a bite"): continue
		click()
		await step(4)
		if b[0] == "hers":
			Fish._st.great = true
			if main.args.has("sit"): Fish._sit_down(h())
			await secs(0.6)
		Fish._land(Fish._mouth(0.0))
		await secs(1.5)
		var t: float = Fish._st.t
		var eye0: float = main.view.yaw
		for i in 4:
			main.view.yaw = eye0 + i * PI / 2.0 + 0.3
			await secs(1.2 if b[0] == "hers" else 0.4)
			if b[0] != "hers": Fish._st.t = t
			var e: Vector3 = main.view.cam.global_position
			var a := Vector2(e.x, e.z)
			var z := Vector2(h().p.x, h().p.z)
			var between := L.filter(func(o: Vector2) -> bool: return Geometry2D.get_closest_point_to_segment(o, a, z).distance_to(o) < 1.0).size()
			say("   eye %d: %d clumps between" % [i, between])
			await pic("s_%s%d_b" % [b[0], i])
			var was := Fish._shown
			RenderingServer.global_shader_parameter_set("uShow", Vector4.ZERO)
			var tick_ := main.by_hand
			await get_tree().process_frame
			await RenderingServer.frame_post_draw
			if out: get_viewport().get_texture().get_image().save_jpg("%s/s_%s%d_a.jpg" % [out, b[0], i], 0.9)
			main.by_hand = tick_
			Fish._shown = was
		Fish.stop()
		await secs(0.8)
		want(Fish._shown == 0.0, "and they stand there again")

## Her fight alone, n times.
func great() -> void:
	for d: String in ["talk:gamli:gudrun", "talk:nanna:gudrun", "talk:ketil:gudrun"]: Play.did(d)
	Play.S.fishing.lesson = "done"
	Sky3.set_kind("clear")
	await hour(20.4)
	await _by_her()
	for good: bool in [true, false]:
		var L := []
		for i in int(main.args.get("n", "4")):
			await hour(20.4)
			await until(func(): return Gudrun.her != null, 9.0)
			await secs(3.0)
			Fish.bait = "perch"
			Play.give("fish", 1)
			if Gudrun.her: look(Gudrun.her.p.x, Gudrun.her.p.y)
			if not await till_bite() or not Fish.state().has("great"):
				say("   not she: %s" % str(Fish.state() != null))
				Fish.stop()
				continue
			var runs := 0
			await secs(0.2 if good else 0.45)
			L.append(snappedf(await bring_in(0.2 if good else 0.45, 0.0 if good else 0.5, 1.0 if good else 0.8), 0.1))
			if Fish.state(): runs = 1
			Fish._st = {}      # not yet: he gives her back without a word
			Fish.stop()
			Gudrun.her = null
			for o: Shoals.One in Shoals.all.duplicate(): if o.kind == "pike": Shoals.all.erase(o)
			await secs(1.0)
		say("%s: %s" % ["good" if good else "clumsy", str(L)])

## Lost by doing nothing at all, and she comes again the same evening.
func again() -> void:
	for d: String in ["talk:gamli:gudrun", "talk:nanna:gudrun", "talk:ketil:gudrun"]: Play.did(d)
	Play.S.fishing.lesson = "done"
	Sky3.set_kind("clear")
	await hour(20.2)
	await _by_her()
	for go in 2:
		want(await until(func(): return Gudrun.her != null, 30.0), "she is there" if go == 0 else "and there again, at %.1f o'clock" % Play.S.day.t)
		if Gudrun.her == null: return
		await secs(3.0)
		if Play.count("fish") < 1: Play.give("fish", 1)
		look(Gudrun.her.p.x, Gudrun.her.p.y)
		var t0 := secs_played
		if not want(await till_bite() and Fish.state().has("great"), "she takes it after %.0f s" % (secs_played - t0)): return
		click()
		if go == 0:
			var t := await bring_in(0.0, 0.0, 0.0, false)
			want(t < 0.0 and t > -29.0, "left alone she is gone after %.1f s" % -t)
			want(not Gudrun.over() and Play.count("hookNotch") == 0, "and nothing is settled")
			await until(func(): return Fish.state() == null, 5.0)
		else: want(await bring_in(0.2, 0.0, 1.0) > 0.0, "and this time she is up")

func _hooks() -> void:
	await hour(11.0)
	goal("quest.gudrun", "open")
	say("marks: " + str(Quests.marks().map(func(m): return [m.get("q").n if m and m.get("q") is Folk.Soul else "", m.get("done", false)])))
	await speak("Gamli")
	want(Play.S.did.has("talk:gamli:hook") and Play.count("hookNotch") == 0, "Gamli has his hook")
	say("marks: " + str(Quests.marks().map(func(m): return [m.get("q").n if m and m.get("q") is Folk.Soul else "", m.get("done", false)])))
	await speak("Ketil")
	want(Play.S.did.has("talk:ketil:hook") and Play.count("hookTwist") == 0, "Ketil has his")
	await secs(1.5)
	goal("quest.gudrun", "done")
	await secs(1.5)
	want(Gudrun.hair(), "the line of horsehair")

func _evening_() -> void:
	await to(600.0, 700.0, 700.0, 700.0)
	await hour(18.8)
	Sky3.set_kind("clear")
	await secs(3.0)
	if Company.feast_due():
		await to(853.0, 730.0, 853.0, 760.0)
		await secs(2.0)
		await to(853.0, 697.0, 855.4, 689.5)
		await secs(6.0)
		say("who is here: %s" % str(Company._who.map(func(g): return [g.q.n, snappedf(g.q.x, 0.1), snappedf(g.q.z, 0.1), g.q.fig.visible])))
		await pic("q_feast", {"dist": 6.0, "pitch": 0.25})
		want(Play.S.fishing.feast == "been", "the feast")
		await to(600.0, 700.0, 700.0, 700.0)
		Play.S.day.n += 1
		await hour(18.8)
		await secs(3.0)
	await to(857.0, 700.0, 857.0, 660.0)
	await secs(2.0)
	await rod()
	if main.args.has("waits"):      # he sits there when Ketil comes on foot, and still when he goes home
		await hour(17.6)
		await to(PIER.x, PIER.y, PIER.x + 6.0, PIER.y + 0.5)
		await until(func(): return Gamli.sits(), 90.0)
		say("Gamli sits: %s" % Gamli.sits())
		await hour(18.1)
		await until(func(): return Company.with_him(), 10.0)
		for i in 5:
			var g: Dictionary = Company._who[0] if Company._who else {}
			if g: say("   Ketil %.1f, %.1f, %.2f %s" % [g.q.x, g.q.z, g.q.y, g.get("way", "sits")])
			if main.args.has("see") and g: await seen_(g.q, "q_comes%d" % i)
			await secs(7.0)
	else: await to(PIER.x, PIER.y, PIER.x + 6.0, PIER.y + 0.5)
	await secs(4.0)
	say("Gamli %s, sits %s; with him: %s" % [Gamli._where, Gamli.sits(), Company._who.map(func(g): return g.q.n)])
	want(Company.with_him() and Company._who.size() == 1, "Ketil sits beside him")
	await pic("q_bench", {"dist": 5.0, "pitch": 0.2})
	click()
	for i in 6:
		var had := Company._pair
		for j in 80:
			await secs(0.5)
			if had != Company._pair and had >= 0:
				had = -1
				if i < 4: await pic("q_talk%d" % i, {"dist": 5.0, "pitch": 0.15})
		if Fish.state() == null: click()
	await pic("q_bench_late", {"dist": 6.0, "pitch": 0.15})
	await speak("Ketil")
	await speak("Gamli")
	if main.args.has("waits"):
		await to(PIER.x, PIER.y, PIER.x + 6.0, PIER.y + 0.5)
		await hour(21.7)
		for i in 5:
			await secs(6.0)
			var g: Dictionary = Company._who[0] if Company._who else {}
			say("   Ketil %s" % ("%.1f, %.1f %s" % [g.q.x, g.q.z, g.get("way", "sits")] if g else "is gone"))

## Another eye at somebody, from before him.
func seen_(q: Folk.Soul, name_: String) -> void:
	main.view.filmed = func(c: Camera3D) -> void: c.look_at_from_position(Vector3(q.x + 3.2, q.y + 1.7, q.z + 3.0), Vector3(q.x, q.y + 1.0, q.z))
	await pic(name_)
	main.view.filmed = Callable()

## In winter they sit at two holes in the ice off the jetty.
func _winter_() -> void:
	for d: String in ["talk:gamli:hook", "talk:ketil:hook"]: Play.did(d)
	if not Gudrun.over(): Gudrun.choose("let-go")
	Quests.look(true)
	await to(600.0, 700.0, 700.0, 700.0)
	Play.S.season = "winter"
	Sky3.set_season("winter", true)
	await until(func(): return Ice._job < 0, 8.0)
	Ice.settle()
	await hour(18.4)
	Sky3.set_kind("clear")
	await secs(2.0)
	await rod()
	say("ice where he sits %.2f" % Ice.at(Gamli.ICE.x, Gamli.ICE.y))
	await to(857.0, 690.0, 857.0, 650.0)
	await secs(2.0)
	await to(Gamli.ICE.x - 3.0, Gamli.ICE.y + 1.4, Gamli.ICE.x + 2.0, Gamli.ICE.y + 1.2)
	await until(func(): return Gamli.sits(), 12.0)
	await secs(3.0)
	say("Gamli %s, sits %s, at %.1f, %.1f; with him %s; the holes %s" % [Gamli._where, Gamli.sits(), Gamli.him().x, Gamli.him().z, Company._who.map(func(g): return g.q.n), str(Ice.holes.size()) if "holes" in Ice else "?"])
	want(Gamli._where == "ice" and Gamli.sits(), "he sits at a hole in the ice")
	want(Company.with_him(), "and Ketil at the other")
	await pic("w_ice", {"dist": 5.0, "pitch": 0.25})
	await secs(20.0)
	await seen_(Gamli.him(), "w_ice2")
	want(Ice.holes.size() == 2, "his two holes and no more: %d" % Ice.holes.size())
	Ice.morning()      # as when one has slept: the frost has closed them
	await secs(1.5)
	want(Ice.holes.size() == 2, "and open again after a night: %d" % Ice.holes.size())
	var had := Play.count("fish")
	Ice.cut(h().p.x + sin(h().yaw) * 1.4, h().p.z + cos(h().yaw) * 1.4)
	for i in 3: await one(0.25, 0.0)
	want(Play.count("fish") > had, "%d fish through a hole beside them" % (Play.count("fish") - had))
	await speak("Gamli")
