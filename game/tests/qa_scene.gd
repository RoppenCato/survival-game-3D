extends Bot
## The great scene as he sees it, from the word with Hallveig to the stone, and at his own altar: frame by frame, at an even and at an uneven pace (single frames of a tenth and a quarter of a second), each frame
## asked what Robin saw go wrong in it (2026-12-29: "There was fire spawned in the air, scenes kept skipping weirdly. The one holding the ritual had a questionmark during"):
##   does every flame lie in a bowl or hang on a torch in somebody's hand; does the eye leap; does the scene's clock keep pace; is there a sign, a name, a map or news on the glass; is anybody moved at once; does the light jump.
##   sh tools/play.sh qa_scene village C:/folder beat=even|uneven
##   parts: village, own, brief, mash (he presses everything), goon (E held), pause (Esc in it), places (the altar on a slope, in a wood, by walls, on a floor, in the snow), twice, saved
##   film=0.5 a picture every half second, W=3440 H=1440; still=1 without looking for faults;  more: season=winter sky=rain hour=21 beast=wolf ground=x,z turn=1.2

func play() -> void:
	_uneven = str(main.args.get("beat", "even")) == "uneven"
	_r.seed = int(main.args.get("seed", "7"))
	for p in str(main.args.get("only", "village")).split(","):
		say("== %s, %s" % [p, "uneven" if _uneven else "even"])
		await call("_" + p)

# ---- time, as a computer has it that does other things as well ----

var _uneven := false
var _r := RandomNumberGenerator.new()
var _film := 0.0
var _shots := 0
var _name := ""

func _frame() -> float:
	if not _uneven: return 1.0 / 30.0
	var u := _r.randf()
	return 0.25 if u < 0.004 else 0.10 if u < 0.03 else _r.randf_range(0.020, 0.046)

## One frame, as Main._process has it.
func _one() -> void:
	var dt := _frame()
	Rite.owed += maxf(0.0, dt - 0.05)
	main.step(minf(dt, 0.05))
	secs_played += dt
	_n += 1
	_watch(dt)
	var every := float(main.args.get("film", "0"))
	if every > 0.0:
		_film -= dt
		if _film <= 0.0:
			_film += every
			var n := "%s/%s%04d_%s.jpg" % [out, _name, _shots, ("%05.1f" % maxf(0.0, Rite.t if Rite.took == null or Rite.village() else 100.0 + Rite.since)).replace(".", "_") if Rite.on() else "off"]
			_shots += 1
			await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg(n, 0.9)
	if _n % 12 == 0: await get_tree().process_frame

func _go(s: float) -> void:
	var end := secs_played + s
	while secs_played < end: await _one()

func _till(c: Callable, most := 90.0) -> bool:
	var end := secs_played + most
	while secs_played < end:
		if c.call(): return true
		await _one()
	return c.call()

# ---- what is asked of every frame ----

var _looking := false
var _bad := {}                ## what went wrong: how often, and the first time
var _was := {}
var _count := {}
var _turns: Array = []        ## the turns as they came: [name, when]

func _wrong(what_: String, how: String) -> void:
	if not _bad.has(what_): _bad[what_] = [0, "%.2f s (%s): %s" % [Rite.t, "%.2f after" % Rite.since if Rite.took != null else "before", how]]
	_bad[what_][0] += 1

func _look_out() -> void:
	_looking = not main.args.has("still")
	_bad = {}
	_was = {}
	_turns = []
	_count = {"frames": 0, "flames": 0, "led": 0, "fast": 0.0, "turn": 0.0}

func _verdict(which: String) -> void:
	_looking = false
	for k: String in _bad: say("!! not so: %s: %s, %d times, first at %s" % [which, k, _bad[k][0], _bad[k][1]])
	say("   %s: %d frames, %d of them led, flames looked at %d; the eye at most %.1f m and %.2f rad a second; a torch %.2f m from his head who bears it" % [which, _count.frames, _count.led, _count.flames, _count.fast, _count.turn, _count.get("near", 9.0)])
	want(_bad.is_empty(), which + ": nothing of what is looked for in any frame")

func _watch(dt: float) -> void:
	if not _looking or not Rite.on(): return
	_count.frames += 1
	var dark: bool = UI.it.cover.visible and UI.it.cover.color.a > 0.985
	_fires()
	_eye(dt, dark)
	_clock(dt)
	_glass()
	_people(dt, dark)
	_light(dt, dark)
	_ground()

## Every flame that belongs to the scene has something it burns on: a bowl right under it, or a torch in the hand of one who is seen.
func _fires() -> void:
	var l: Array = []
	for q: Array in Rite._fires + Rite._left_fires: if is_instance_valid(q[0]): l.append(q[0])
	for n: String in Rite._souls: if Rite._souls[n].has("flame") and is_instance_valid(Rite._souls[n].flame): l.append(Rite._souls[n].flame)
	for n: Node in Rite.it.get_children(): if n is MeshInstance3D and n.mesh == Flame._fire_mesh and not n in l: l.append(n)
	for f: MeshInstance3D in l:
		if not f.is_visible_in_tree() or f.is_queued_for_deletion(): continue
		_count.flames += 1
		var why := _borne(f)
		if why: _wrong("fire in the air", "%s at %.2v" % [why, f.global_position])
	for n: String in Rite._souls:      # and its light is where it is
		var o: Dictionary = Rite._souls[n]
		if Rite._village_on and Rite.t > 0.0 and o.has("flame") and not o.flame.visible: _wrong("a hand without its torch", "%s, %s" % [n, o.q.fig.held_n])
		if o.has("flame") and o.flame.is_visible_in_tree() and Rite.t > 0.0:      # nor at anybody's hair
			var head: Vector3 = o.q.fig.bone("Head").origin
			var off: float = (o.flame.global_position + Vector3(0, 0.1, 0)).distance_to(head + Vector3(0, 0.1, 0))
			_count.near = minf(_count.get("near", 9.0), off)
			if off < 0.4: _wrong("a flame at his own hair", "%s, %.2f m" % [n, off])
		if not UI.it.cover.visible and o.has("flame") and o.light.e > 0.0 and (not o.flame.is_visible_in_tree() or o.light.at.distance_to(o.flame.global_position) > 1.2): _wrong("a light without its flame", n)

func _borne(f: MeshInstance3D) -> String:
	var on := f.get_parent()
	var p := f.global_position
	if on is MeshInstance3D and on.mesh == Data.mesh("riteBowl"): return _in_bowl(p, on.global_position, on.global_transform.basis.get_scale().y)
	var fig := on.get_parent() if on else null
	if fig is Fig:
		if fig.held_n.get("R") != "torch": return "no torch in the hand of %s: %s" % [Folk.list.filter(func(q): return q.fig == fig).map(func(q): return [q.n, q.st, q.tool, q.spot.tool if q.spot else null, q.path.size(), q.pi]), fig.held_n]
		var m: MeshInstance3D = fig.held.R
		if not m.is_visible_in_tree(): return "the torch is not seen"
		var top := m.mesh.get_aabb()
		var tip := m.global_transform * Vector3(top.get_center().x, top.end.y - 0.05, top.get_center().z)
		return "" if tip.distance_to(p) < 0.12 else "%.2f m from the head of the torch" % tip.distance_to(p)
	if Rite.village():
		for q: Array in Rite.BOWLS:
			var b := Rite.by(Rite._a, q[0], q[1])
			if Vector2(b.x - p.x, b.z - p.z).length() < 0.3: return _in_bowl(p, b - Vector3(0, 0.02, 0), 1.0)
	return "nothing under it"

func _in_bowl(p: Vector3, foot: Vector3, k: float) -> String:
	var top: float = foot.y + Data.mesh("riteBowl").get_aabb().end.y * k
	if Vector2(p.x - foot.x, p.z - foot.z).length() > 0.12: return "beside its bowl"
	return "" if p.y < top + 0.02 and p.y > top - 0.30 * k else "%.2f m from its bowl's rim" % (p.y - top)

## The eye goes smoothly, but under the dark. Beyond these it is a cut.
const FAST := 11.0
const TURNS := 3.4
func _eye(dt: float, dark: bool) -> void:
	var c: Transform3D = main.cam.global_transform
	var led: bool = main.view.shows != null
	if led: _count.led += 1
	if _was.has("eye") and not dark and not _was.dark and (led or _was.led):
		var fast := (c.origin - _was.eye.origin as Vector3).length() / dt
		var turn: float = (-c.basis.z).angle_to(-_was.eye.basis.z) / dt
		_count.fast = maxf(_count.fast, fast)
		_count.turn = maxf(_count.turn, turn)
		if fast > FAST or turn > TURNS: _wrong("the eye leaps", "%.2f m, %.2f rad in %.0f ms" % [fast * dt, turn * dt, dt * 1000.0])
	if led and not dark:
		var under := c.origin.y - maxf(Land.height(c.origin.x, c.origin.z), 0.0)
		if under < 0.2: _wrong("the eye in the ground", "%.2f m" % under)
	_was.eye = c
	_was.led = led
	_was.dark = dark

## One line of time: as fast as the computer's own, and no turn before its hour, none twice, none late.
func _clock(dt: float) -> void:
	if _was.has("t") and not _jumps:
		var went: float = Rite.t - _was.t
		if absf(went - dt) > 0.012: _wrong("the clock", "it went %.0f ms in %.0f" % [went * 1000.0, dt * 1000.0])
	_was.t = Rite.t
	for k: String in Rite._said:
		if _was.get("said", {}).has(k): continue
		_turns.append([k, Rite.t])
		var due := NAN
		if k.begins_with("say "): due = Rite._plan.say[k.trim_prefix("say ")]
		elif k.begins_with("far "): due = Rite._plan.far[int(k.trim_prefix("far "))]
		if not is_nan(due) and absf(Rite.t - due) > dt + 0.06 and not _jumps: _wrong("a turn out of its hour", "%s at %.2f, not %.2f" % [k, Rite.t, due])
	_was.said = Rite._said.duplicate()

## While the scene has the glass: no sign, no name, no map, no belt, no news, and nobody speaks but those who hold it.
const ITS_OWN := ["Take ", "Lay your hand"]
func _glass() -> void:
	if not Rite.quiet():
		_was.quiet = 0.0
		return
	_was.quiet = _was.get("quiet", 0.0) + 1.0 / 30.0
	if not Quests.marks().is_empty(): _wrong("a sign over somebody", str(Quests.marks().map(func(m): return "%s %s" % [m.w, m.id])))
	if _was.quiet < 0.8: return
	var H: Hud = main.hud
	if UI.is_open() == "":
		for q: Array in [["his bars", H.bars], ["the belt", H.belt], ["the little map", H.mini], ["the quests he tracks", H.tracker], ["what he pinned up", H.slips]]:
			if q[1].visible and q[1].modulate.a > 0.02: _wrong("on the glass", q[0])
		if H.world.visible and H.hint and not ITS_OWN.any(func(w: String) -> bool: return str(H.hint.get("label", "")).begins_with(w)): _wrong("offered in the midst of it", str(H.hint.get("label")))
	if UI.said and not str(UI.said.get("who", "")) in ["Hallveig", "Arnor", ""]: _wrong("somebody else speaks", str(UI.said.who))
	for l: Array in [UI.quest_news, UI.made_news]: if l and l[0].age > 0.0: _wrong("news", str(l[0]))

## Nobody is anywhere else from one frame to the next.
func _people(dt: float, dark: bool) -> void:
	var now := {"he": h().p}
	for n: String in Rite._souls: now[n] = Vector3(Rite._souls[n].q.x, 0, Rite._souls[n].q.z)
	if _was.has("people") and not dark and not _was.dark_:
		for n: String in now: if _was.people.has(n):
			var d := Vector2(now[n].x - _was.people[n].x, now[n].z - _was.people[n].z).length()
			if d / dt > (9.0 if n == "he" else 3.4) and d > 0.12: _wrong("moved at once", "%s %.2f m" % [n, d])
	_was.people = now
	_was.dark_ = dark

func _light(dt: float, dark: bool) -> void:
	var c: Vector3 = main.sky.now.skyHor
	if _was.has("sky") and not dark and not _was.dark_sky and Bolt.light <= 0.0 and Bolt.dim <= 0.0 and _was.calm:
		var d := c.distance_to(_was.sky)
		if d > 0.02 + dt * 0.5: _wrong("the light leaps", "%.3f in %.0f ms" % [d, dt * 1000.0])
	_was.sky = c
	_was.dark_sky = dark
	_was.calm = Bolt.light <= 0.0 and Bolt.dim <= 0.0

## A stone that has come stands in the ground, level with it.
func _ground() -> void:
	for s in Rite.up:
		if s.u < 1.0 or s.gone: continue
		var off := absf(s.m.position.y - Land.height(s.at.x, s.at.z))
		if off > 0.03: _wrong("a stone out of the ground", "%.2f m" % off)

var _jumps := false           ## he has held E: the clock may go under the dark

# ---- his hands ----

func _press(c: int, s := 0.08) -> void:
	key(c)
	await _go(s)
	key(c, false)

func _run_to(x: float, z: float, r := 1.2, most := 14.0) -> void:
	key(KEY_W)
	var end := secs_played + most
	while secs_played < end and dist(x, z) > r:
		_turn_to(x, z)
		await _one()
		if main.args.has("say") and _n % 15 == 0: say("   %.1f m, %.2v, speed %.1f, yaw %.2f, w %s, one %s, busy %s, roams %s" % [dist(x, z), h().p, h().speed, main.view.yaw, main.hands.k.w, h().one.keys(), main.busy(), h().fixed])
	key(KEY_W, false)

func _turn_to(x: float, z: float) -> void:
	var off := angle_difference(main.view.yaw, atan2(x - h().p.x, z - h().p.z))
	main.view.look(Vector2(-clampf(off, -0.10, 0.10) / View.LOOK, 0))

# ---- a game to do it in ----

func _afresh() -> void:
	main.building(false)
	UI.shut()
	Play.hush()
	if Fight.carrying(): Fight.set_down()
	Fight.calm(true)
	for b in Beasts.list.duplicate(): if b.once and b != Ch1.old_man(): Beasts.gone(b)
	Rite.stop()
	Build.clear()
	Play.S = Play.fresh()
	Play.S.q = "done"
	Quests.skip_chapter(0)
	Play.S.seen.woke = 1
	Play.S.seen.builds = 1
	Play.S.season = main.args.get("season", "summer")
	Runes.start()
	Lying.start()
	h().down = false
	h().fixed = null
	h().one = {}
	Play.wear()

# ---- the village's ----

func _to_the_wait() -> bool:
	_afresh()
	Play.S.c1 = {"v0": 1}
	Play.S.day = {"n": 6, "t": float(main.args.get("hour", "15"))}
	var q: Variant = Folk.by_name("Hallveig")
	await tp(q.x + 6.0, q.z + 6.0, q.x, q.z)
	await secs(3.0)
	for i in 12:      # she goes about her day
		q = Folk.by_name("Hallveig")
		await tp(q.x + sin(q.yaw) * 1.6, q.z + cos(q.yaw) * 1.6, q.x, q.z)
		await secs(0.4)
		if label() == "Talk" and main.hud.hint.who == q: break
		await secs(4.0)
	await talk()
	var a: Dictionary = Ch1.altar()
	var far := Rite.by(a, 0.8, 13.0)
	await tp(far.x, far.z, a.x, a.z)
	var b = Ch1.pack(far.x, far.z, 1)[0]
	far = Rite.by(a, 0.6, 11.5)
	b.x = far.x
	b.z = far.z
	b.hurt(999.0, h().p, 1.0)
	await secs(2.0)
	await tp(b.x + 0.8, b.z + 0.6, b.x, b.z)
	if not await use("Take it up"): return want(false, "he takes the wolf up: " + label())
	await idle()
	var near := Rite.by(a, 0.5, 6.0)      # what lies about on the way there is not what is asked here
	await tp(near.x, near.z, a.x, a.z)
	await secs(0.5)
	await _run_to(a.x, a.z, 3.0)
	await _go(0.4)
	if not label().begins_with("Lay it"):
		for one in Folk.list: if one.d < 6.0: say("   %s at %.1f, %.1f, %.1f m off" % [one.who.n, one.x, one.z, one.d])
		await pic("altar")
	if not label().begins_with("Lay it"): return want(false, "he may lay it on the altar: %s, %.1f m from it, he stands at %.1v" % [label(), dist(a.x, a.z), h().p])
	await _press(KEY_E)
	while Play.talk:
		await _go(1.0)
		await _press(KEY_E)
	await _go(1.2)
	return want(label() == "Wait for dusk", "the wolf lies there, and he waits for dusk: " + label())

func _village() -> void:
	_name = "v"
	if not await _to_the_wait(): return
	_look_out()
	await _press(KEY_E)
	await _till(func(): return Rite.on(), 5.0)
	want(Rite._souls.size() >= 8, "%d of the village are there" % Rite._souls.size())
	await _go(1.0)
	for k in [1.0, -1.0]: if not Rite._has_room(Rite._plan.eye, 0.0, [k, 0.0, 0.0]): say("   side %.0f: %s" % [k, Rite.why])
	want(Rite._side == [1.0, 0.0, 0.0], "the eye goes the way that was laid out for it: %s" % [Rite._side])
	await _till(func(): return Rite.took != null and Rite.since > 5.6)
	want(label() == "Lay your hand on the stone" or main.view.shows == null, "he has his own eye again")
	want(_turns.map(func(q): return q[0]).filter(func(k): return k.begins_with("say ")) == Rite.PLAN.village.say.keys().map(func(k): return "say " + k), "every turn came, once, in its order")
	await _till(func(): return Rite.since > 10.5 or not Rite.on())
	want(main.hud.back == 1.0 and main.hud.mini.visible and main.hud.bars.visible, "the glass is his again")
	want(Quests.marks().any(func(m): return m.id == "The stone" and m.w == "?"), "and what waits for him now is the stone: %s" % [Quests.marks().map(func(m): return "%s %s" % [m.w, m.id])])
	await _till(func(): return not Rite.on(), 20.0)
	_verdict("the village's")
	await _stone_and_after()

func _stone_and_after() -> void:
	var s: Dictionary = Ch1._stone
	if s.is_empty(): return say("!! no stone stands by the altar")
	await _run_to(s.x, s.z, 1.7)
	await _go(0.4)
	want(label() == "Lay your hand on the stone", "the stone waits for his hand: " + label())
	await _press(KEY_E)
	while Play.talk:
		await _go(0.8)
		await _press(KEY_E)
	await _go(4.0)
	want(Play.S.runes.has("ar") and Play.S.c1.blot == 3, "what was in it is his")
	await _go(3.0)
	var torches := Rite._souls.values().filter(func(o): return o.has("flame"))
	await _till(func(): return Rite._souls.values().all(func(o): return not o.has("flame")), 95.0)
	want(Rite._souls.values().all(func(o): return not o.has("flame")), "the torches are put out by the fire (%d still burned)" % torches.size())
	Play.new_day(null)
	await _go(1.0)
	_nothing_left("in the morning")

func _nothing_left(when: String) -> void:
	want(Rite._left.is_empty() and Rite._left_fires.is_empty() and Rite._fires.is_empty() and main.view.shows == null and Rite.hush == 0.0 and main.gale < 0.01 and Clouds.away == 0.0, "%s nothing of it is left: %d things, %d fires, storm %.2f" % [when, Rite._left.size(), Rite._left_fires.size() + Rite._fires.size(), main.gale])

# ---- his own ----

func _altar_up(x: float, z: float, turn := 0.0) -> Dictionary:
	await tp(x - sin(turn) * 5.0, z - cos(turn) * 5.0, x, z)
	Build.place("altarO", x, Land.height(x, z), z, turn)
	await step(3)
	var a = Build.pieces.filter(func(q): return q.k == "altarO")
	if a.is_empty():
		want(false, "an altar stands at %.0f, %.0f" % [x, z])
		return {}
	return {"x": a[0].x, "y": a[0].y, "z": a[0].z, "a": a[0].a}

func _own() -> void: await _his("o", false)
func _brief() -> void: await _his("b", true)

func _his(name_: String, brief: bool) -> void:
	_name = name_
	_afresh()
	Play.S.c1 = {"blot": 4, "aslak": 3, "v0": 1, "arnor": 3}
	Play.S.day = {"n": 20, "t": float(main.args.get("hour", "16"))}
	if brief: _held_before()
	var at: PackedStringArray = str(main.args.get("ground", "-3,42")).split(",")
	var a := await _altar_up(float(at[0]), float(at[1]), float(main.args.get("turn", "0")))
	if a.is_empty(): return
	Build.place("hearth", a.x + 5.5, Land.height(a.x + 5.5, a.z), a.z, 0.0)
	await _lay(a, main.args.get("beast", "deer"))
	await _hold_it(brief)

func _lay(a: Dictionary, kind: String) -> void:
	await tp(a.x, a.z + 6.0, a.x, a.z)
	var b := Beasts.make(kind, h().p.x + 1.4, h().p.z, {"once": true})
	b.hurt(999.0, h().p, 0.2)
	await secs(3.0)
	await tp(b.p.x, b.p.z + 1.2, b.p.x, b.p.z)
	if not await use("Take it up"): return say("!! cannot take it up: " + label())
	await idle()
	await tp(a.x, a.z + 2.2, a.x, a.z)
	if not await use("Lay it on the altar"): say("!! not laid on the stones: " + label())
	await _go(1.0)

## He has held one before: the short scene, and two runes of his own.
func _held_before() -> void:
	for id: String in Runes.DEF.keys().slice(0, 2): Runes.learn(id)
	Play.S.did["rite:own"] = 1

func _hold_it(brief: bool, take := 1) -> String:
	if not want(label() == "Hold the blót", "he may hold it: " + label()): return ""
	_look_out()
	await _press(KEY_E)
	await _till(func(): return Rite.on(), 5.0)
	var plan: Dictionary = Rite.PLAN.brief if brief else Rite.PLAN.own
	want(Rite._plan == plan, "it is the %s one" % ("short" if brief else "long"))
	await _go(1.0)
	say("   round it %s; %d bowls, flames %d" % [Rite._side, Rite._own_bowls.size(), Rite._fires.size()])
	await _till(func(): return Rite.ready(), 50.0)
	await _go(1.0)
	want(main.view.shows == null, "the stones stand, and his eye is his own")
	var offered := Rite.up.map(func(q: Rite.Stone) -> String: return q.id)
	take = mini(take, Rite.up.size() - 1)
	var s: Rite.Stone = Rite.up[take]
	if take == 2:      # round the one that stands between
		var round_it := Rite.by(Rite._a, -4.4, 4.6)
		await _run_to(round_it.x, round_it.z, 0.8, 5.0)
	await _run_to(s.at.x + sin(s.yaw) * 1.2, s.at.z + cos(s.yaw) * 1.2, 0.6)
	for i in 40:
		_turn_to(s.at.x, s.at.z)
		await _one()
	want(label() == "Take " + Runes.called(s.id).replace("The ", "the "), "he may take it: " + label())
	await _press(KEY_E)
	await _go(0.3)
	want(Rite.took == s.id and Runes.has(s.id), "what he takes is what he gets, of %s: %s" % [offered, Rite.took])
	want(offered.all(func(id: String) -> bool: return id == s.id or not Runes.has(id)), "and none of the others")
	await _till(func(): return not Rite.on(), 40.0)
	_verdict("his own")
	want(main.hud.back == 1.0 and main.hud.mini.visible and h().fixed == null, "the glass is his again")
	await _run_to(Rite._a.x + 3.0, Rite._a.z + 14.0, 1.5, 6.0)
	_fires_after()
	return s.id

func _fires_after() -> void:
	_count.flames = 0
	_bad = {}
	_fires()
	want(_bad.is_empty() and _count.flames > 0, "the bowls burn on through the night, each with its fire in it: %d %s" % [_count.flames, _bad])

# ---- he presses everything ----

func _mash() -> void:
	_name = "m"
	if not await _to_the_wait(): return
	_look_out()
	await _press(KEY_E)
	await _till(func(): return Rite.on(), 5.0)
	var K := [KEY_W, KEY_A, KEY_S, KEY_D, KEY_SPACE, KEY_TAB, KEY_M, KEY_L, KEY_B, KEY_E, KEY_Q, KEY_R, KEY_T, KEY_C, KEY_X, KEY_1, KEY_4, KEY_F, KEY_SHIFT]
	var from: Vector3 = h().p
	key(KEY_W)
	while Rite.on() and Rite.took == null:
		var c: int = K[_r.randi() % K.size()]
		if c == KEY_E: await _press(c, 0.12)
		else: tap(c)
		click(MOUSE_BUTTON_LEFT if _r.randf() < 0.5 else MOUSE_BUTTON_RIGHT)
		button(MOUSE_BUTTON_WHEEL_UP)
		if UI.is_open() != "": _wrong("a board opens in it", UI.is_open())
		await _go(_r.randf_range(0.05, 0.6))
	key(KEY_W, false)
	want(h().p.distance_to(from) < 7.0 and Rite.took != null, "it went to its end")
	want(_count.led > 1200 or _uneven, "and was led all the way: %d frames" % _count.led)
	await _till(func(): return not Rite.on(), 30.0)
	_verdict("everything pressed")

# ---- E held ----

func _goon() -> void:
	if not await _to_the_wait(): return
	_look_out()
	await _press(KEY_E)
	await _till(func(): return Rite.t > 6.0, 12.0)
	want(not UiGoOn._a > 0.0, "nothing tells him of a way on before he has pressed something")
	tap(KEY_SPACE)
	await _go(0.3)
	want(UiGoOn._a > 0.9 and Rite.t < 7.5, "a key tells him how, and does nothing else")
	_jumps = true
	key(KEY_E)
	await _till(func(): return UI.fading != null, 3.0)
	key(KEY_E, false)
	await _till(func(): return Rite.took != null, 3.0)
	want(Rite.since >= 8.0 and Rite.since < 11.0 and Rite._souls.values().all(func(o): return o.q.st == "walk" or o.q.st == "stay"), "held, it goes on to the end of it: %.1f" % Rite.since)
	await _go(2.0)
	_jumps = false
	want(main.view.shows == null and not Ch1._stone.is_empty() and Play.S.c1.get("rite") == 1 and UI.said.is_empty(), "the stone stands written, and he is by it")
	want(Rite.up.size() == 2 and Rite.up[0].gone and Rite.up[1].u == 1.0, "one is broken, one stands")
	await _till(func(): return not Rite.on(), 20.0)
	_verdict("gone on with")
	await _stone_and_after()
	# and at his own: twice, up to the stones, and past the storm
	_afresh()
	Play.S.c1 = {"blot": 4, "aslak": 3, "v0": 1, "arnor": 3}
	Play.S.day = {"n": 20, "t": 16.0}
	var a := await _altar_up(-3, 42)
	Build.place("hearth", a.x + 5.5, Land.height(a.x + 5.5, a.z), a.z, 0.0)
	await _lay(a, "deer")
	_look_out()
	_jumps = true
	await _press(KEY_E)
	await _till(func(): return Rite.t > 3.0, 8.0)
	key(KEY_E)
	await _till(func(): return UI.fading != null, 3.0)
	key(KEY_E, false)
	await _till(func(): return Rite.ready(), 3.0)
	await _go(1.5)
	want(Rite.ready() and Rite.up.size() >= 2 and Rite.up.all(func(s): return s.u == 1.0 and s.fill > 0.9), "at his own it goes on to the stones, and no further: %s" % [Rite.up.map(func(s): return [s.u, s.fill])])
	want(Rite.took == null, "the held key takes none of them")
	var s: Rite.Stone = Rite.up[0]
	await tp(s.at.x + sin(s.yaw) * 1.3, s.at.z + cos(s.yaw) * 1.3, s.at.x, s.at.z)
	_was = {"said": Rite._said.duplicate()}      # set down there: no leap of the scene's
	await _go(0.3)
	await _press(KEY_E)
	await _go(0.8)
	key(KEY_E)
	await _till(func(): return UI.fading != null, 3.0)
	key(KEY_E, false)
	await _go(2.5)
	want(Runes.has(s.id) and Rite.since > 7.0 and Rite.up.filter(func(q): return q.gone).size() == Rite.up.size() - 1, "and past the storm: the others lie broken")
	await _till(func(): return not Rite.on(), 20.0)
	_jumps = false
	_verdict("his own, gone on with")

# ---- Esc ----

func _pause() -> void:
	if not await _to_the_wait(): return
	_look_out()
	await _press(KEY_E)
	for at: float in [3.0, 18.4, 36.0, 47.1]:
		await _till(func(): return Rite.t > at, 40.0)
		_looking = false
		tap(KEY_ESCAPE)
		var t := Rite.t
		await _go(2.0)
		want(UI.is_open() == "menu" and Rite.t == t, "Esc at %.0f: it stands still behind the menu" % at)
		tap(KEY_ESCAPE)
		_was = {"said": Rite._said.duplicate()}
		_looking = true
		await _go(0.5)
		want(UI.is_open() == "" and Rite.t > t and Rite.t < t + 0.8, "and goes on where it was: %.2f, %.2f" % [t, Rite.t])
	await _till(func(): return not Rite.on(), 60.0)
	_verdict("the menu opened in it")

# ---- wolves come in the middle of it ----

func _wolves() -> void:
	_afresh()
	Play.S.c1 = {"blot": 4, "aslak": 3, "v0": 1, "arnor": 3}
	Play.S.day = {"n": 20, "t": 21.0}
	_held_before()
	var a := await _altar_up(-3, 42)
	Build.place("hearth", a.x + 5.5, Land.height(a.x + 5.5, a.z), a.z, 0.0)
	await _lay(a, "wolf")
	_look_out()
	await _press(KEY_E)
	await _till(func(): return Rite.t > 2.0, 10.0)
	var pack := []
	for i in 3:
		var p := Rite.by(a, -6.0 + i * 6.0, 15.0)
		var b := Beasts.make("wolf", p.x, p.z, {"once": true})
		b.st = "hunt"
		pack.append(b)
	var hp: float = Play.S.hp
	var near := INF
	while not Rite.ready() and Rite.on():
		await _one()
		for b: Foe in pack: near = minf(near, dist(b.p.x, b.p.z))
	want(Play.S.hp >= hp, "three wolves come and none bites him while he is shown it: %.0f of %.0f, the nearest %.1f m" % [Play.S.hp, hp, near])
	want(not Fight.hunted(20.0), "nor is he hunted when he has his eye again")
	for b: Foe in pack: if is_instance_valid(b): Beasts.gone(b)
	await _go(3.0)
	Rite.take(Rite.up[0].id)
	await _till(func(): return not Rite.on(), 40.0)
	_verdict("wolves about")

# ---- wherever an altar of his can stand ----

func _places() -> void:
	var L := [["the open", -3.0, 42.0, 0.0, "", "summer", "deer"], ["the open, in the snow", -3.0, 42.0, 0.8, "", "winter", "wolf"], ["between his walls", -3.0, 42.0, 0.0, "walls", "autumn", "wolf"],
		["under the eaves of his roof", -3.0, 42.0, 0.0, "roof", "summer", "wolf"], ["on a floor", -3.0, 42.0, 0.0, "floor", "spring", "wolf"]]
	var slope := _find_ground(0.16, 0.30, false)
	if slope: L.append(["a slope", slope[0], slope[1], 0.6, "", "summer", "wolf"])
	var wood := _find_ground(0.0, 0.10, true)
	if wood: L.append(["a wood", wood[0], wood[1], 2.0, "", "autumn", "wolf"])
	for q: Array in L:
		say("-- " + q[0])
		_afresh()
		_name = str(q[0]).replace(" ", "_").replace(",", "") + "_"
		Play.S.season = q[5]
		Play.S.c1 = {"blot": 4, "aslak": 3, "v0": 1, "arnor": 3}
		Play.S.day = {"n": 20, "t": 16.0}
		_held_before()
		if q[4] == "floor": for i in 9: Build.place("floor", q[1] + (i % 3 - 1) * 2.0, Land.height(q[1], q[2]) + 0.25, q[2] + (i / 3 - 1) * 2.0, 0.0)
		var a := await _altar_up(q[1], q[2], q[3])
		if a.is_empty(): continue
		if q[4] in ["walls", "roof"]:
			for i in 4: Build.place("wall", a.x - 3.0 + i * 2.0, a.y, a.z - 2.4, 0.0)
			for i in 3: Build.place("wall", a.x + 4.2, a.y, a.z - 1.4 + i * 2.0, PI / 2.0)
			if q[4] == "walls": for i in 3: Build.place("wall", a.x - 4.2, a.y, a.z - 1.4 + i * 2.0, PI / 2.0)
			else: for i in 4: Build.place("roof", a.x - 3.0 + i * 2.0, a.y + 2.8, a.z - 1.6, 0.0)
		Build.place("hearth", a.x + sin(q[3] + 1.2) * 7.5, Land.height(a.x + sin(q[3] + 1.2) * 7.5, a.z + cos(q[3] + 1.2) * 7.5), a.z + cos(q[3] + 1.2) * 7.5, 0.0)
		await step(30)
		if Runes._fire_by(a) == false: Build.place("hearth", a.x - 7.0, Land.height(a.x - 7.0, a.z), a.z, 0.0)
		await _lay(a, q[6])
		if label() != "Hold the blót":
			say("!! not so: %s: he may not hold it: %s" % [q[0], label()])
			continue
		_look_out()
		await _press(KEY_E)
		await _till(func(): return Rite.on(), 5.0)
		await _till(func(): return Rite.ready(), 30.0)
		if Rite._side.is_empty(): for k in [1.0, -1.0]: if not Rite._has_room(Rite._plan.eye, 0.0, [k, 0.0, 0.0]): say("   side %.0f: %s" % [k, Rite.why])
		say("   round it %s, bowls %d, flames %d; the stones %s" % [Rite._side, Rite._own_bowls.size(), Rite._fires.size(), Rite.up.map(func(s): return "%.1f m off" % Rite._far(Rite._a, s.at))])
		for s in Rite.up:
			var d := INF
			for o in Rite.up: if o != s: d = minf(d, Vector2(o.at.x - s.at.x, o.at.z - s.at.z).length())
			if d < 1.2 or Build.near(s.at.x, s.at.z, 2.0).any(func(p): return not p.k in ["altarO", "floor"] and Vector2(p.x - s.at.x, p.z - s.at.z).length() < 0.6): say("!! not so: %s: a stone comes up in something, %.2f from the next" % [q[0], d])
		await _go(1.0)
		var s: Rite.Stone = Rite.up[-1]
		await tp(s.at.x + sin(s.yaw) * 1.3, s.at.z + cos(s.yaw) * 1.3, s.at.x, s.at.z)
		_was = {"said": Rite._said.duplicate()}
		await _go(0.3)
		want(label().begins_with("Take " + Runes.called(s.id).replace("The ", "the ")), "he may take the one he stands before: %s, %.1f m from it, %.1f from the next" % [label(), dist(s.at.x, s.at.z), dist(Rite.up[1].at.x, Rite.up[1].at.z)])
		await _press(KEY_E)
		await _till(func(): return Rite.took != null and Rite.since > 8.0, 12.0)
		want(Runes.has(s.id) and Rite.took == s.id, "it is his: %s, taken %s, of %s" % [s.id, Rite.took, Rite.up.map(func(o): return [o.id, "%.1v" % o.at])])
		_verdict(q[0])

## Open ground on the first islands with so much of a slope, or with trees all round it.
func _find_ground(from: float, to: float, wood: bool) -> Array:
	var r := RandomNumberGenerator.new()
	r.seed = 5
	for i in 4000:
		var x := r.randf_range(-160, 160)
		var z := r.randf_range(-140, 160)
		if Land.height(x, z) < 1.0 or not main.clear(x, z): continue
		var g := maxf(absf(Land.height(x + 4.0, z) - Land.height(x - 4.0, z)), absf(Land.height(x, z + 4.0) - Land.height(x, z - 4.0))) / 8.0
		if g < from or g > to: continue
		var trees := 0
		for u in 12: if not main.clear(x + sin(u * 0.52) * 5.0, z + cos(u * 0.52) * 5.0): trees += 1
		if wood and trees >= 3 or not wood and trees == 0: return [x, z]
	say("no such ground found")
	return []

# ---- twice in the same game, a season between ----

func _twice() -> void:
	_afresh()
	Play.S.c1 = {"blot": 4, "aslak": 3, "v0": 1, "arnor": 3}
	Play.S.day = {"n": 20, "t": 16.0}
	var a := await _altar_up(-3, 42)
	Build.place("hearth", a.x + 5.5, Land.height(a.x + 5.5, a.z), a.z, 0.0)
	var seasons: Array[String] = []
	var got := []
	for i in 4:
		await _lay(a, ["deer", "boar", "wolf", "deer"][i])
		var was: String = Play.S.season
		got.append(await _hold_it(i > 0, i % 3))
		Play.new_day(null)
		await _go(1.5)
		want(Play.S.season != was, "the season turns in the night: %s, then %s" % [was, Play.S.season])
		_nothing_left("in the morning")
		seasons.append(Play.S.season)
		for f in Rite._own_bowls: if not is_instance_valid(f[0]): say("!! a bowl is gone")
		Play.S.day = {"n": int(Play.S.day.n) + 9, "t": 16.0}
		await _go(0.5)
	want(seasons.size() == 4 and got.all(func(id): return Runes.has(id)), "round the whole year: %s, %s" % [seasons, got])

# ---- kept and opened again in the midst of it ----

static var _legs: Array = []       ## what is still to be kept and opened: [which, at what second of it, whether from the choice]
static var _kept: Array = []

func _saved() -> void:
	if _legs.is_empty() and _kept.is_empty(): _legs = [["v", 6.0, false], ["v", 30.0, false], ["v", 1.5, true], ["v", 10.0, true], ["o", 9.0, false], ["o", 33.8, false], ["o", 1.0, true], ["o", 9.0, true]]
	if _kept: await _opened()
	if _legs.is_empty(): return
	_kept = _legs.pop_front()
	say("-- kept %s %.1f s %s" % [{"v": "in the village's", "o": "in his own"}[_kept[0]], _kept[1], "after the stroke or the choice" if _kept[2] else "into it"])
	if _kept[0] == "v":
		if not await _to_the_wait(): return
	else:
		_afresh()
		Play.S.c1 = {"blot": 4, "aslak": 3, "v0": 1, "arnor": 3}
		Play.S.day = {"n": 20, "t": 16.0}
		var a := await _altar_up(-3, 42)
		Build.place("hearth", a.x + 5.5, Land.height(a.x + 5.5, a.z), a.z, 0.0)
		await _lay(a, "deer")
	await _press(KEY_E)
	await _till(func(): return Rite.on(), 5.0)
	if _kept[0] == "o" and _kept[2]:
		await _till(func(): return Rite.ready(), 50.0)
		Rite.take(Rite.up[1].id)
	await _till(func(): return (Rite.since if _kept[2] else Rite.t) > _kept[1] and (not _kept[2] or Rite.took != null), 80.0)
	Play.trial = true
	Play.slot = 73
	Play.save()
	Main.pending = {"slot": 73}
	get_tree().reload_current_scene()
	await _never

func _opened() -> void:
	await secs(2.0)
	var c: Dictionary = Play.S.c1
	want(not Rite.on() and main.view.shows == null and main.gale < 0.01 and Rite._fires.is_empty() and Rite._souls.is_empty() and main.hud.back == 1.0, "opened again: no storm, no fires, no torches, his own eye and his own glass")
	want(Quests.marks().size() > 0, "and the signs that are to be there")
	if _kept[0] == "v":
		var a: Dictionary = Ch1.altar()
		if _kept[2]:
			want(c.get("rite") == 1 and not Ch1._stone.is_empty(), "the stone stands written")
			await by_ar()
			await _go(0.4)
			want(label() == "Lay your hand on the stone", "and waits for his hand: " + label())
		else:
			want(c.get("blot") == 2 and Ch1._wolf != null, "the wolf lies on the altar")
			var p := Rite.by(a, 0.0, 2.4)
			await tp(p.x, p.z, a.x, a.z)
			await _go(0.4)
			want(label() == "Wait for dusk", "and he may wait for dusk: " + label())
	else:
		var a = Build.pieces.filter(func(q): return q.k == "altarO")[0]
		await tp(a.x, a.z + 2.2, a.x, a.z)
		await _go(0.4)
		if _kept[2]: want(not c.has("own") and Runes.known().size() == 1 and c.get("due") == 1 and not label().begins_with("Hold"), "the rune is his, and the season is to turn: " + label())
		else: want(c.has("own") and label() == "Hold the blót", "the beast lies there, and it can be held: " + label())
	_kept = []
