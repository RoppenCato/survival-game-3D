extends "res://tests/play0.gd"
## Wayne, QA: one honest road from a new game, as somebody plays who has never seen it: nothing given, nowhere jumped to, keys and mouse only, looking about,
## going wrong, into walls and water; a picture of what is on the screen every few seconds. In legs, each going on from where the last one saved:
##   sh tools/play.sh wayne wake C:/folder [every=4] [frame=3]      wake up roof boar bow deer night cross eve
## The saves are user://trial_saves/201.save and on (the leg's own number), never the player's.

const LEGS := ["wake", "up", "house", "roof", "boar", "bow", "deer", "night", "cross", "eve"]
const SLOT := 200

static var opened := false

var every := 4.0          ## seconds of play between two pictures; 0: none by themselves
var frame := 3            ## how many steps of 1/30 s are drawn as one frame
var _next := 0.0
var _count := 0
var _shooting := false

func play() -> void:
	every = float(main.args.get("every", "4"))
	frame = int(main.args.get("frame", "3"))
	var leg: String = main.args.get("only", "wake")
	var i := LEGS.find(leg)
	Play.trial = true
	if i > 0 and not opened:
		opened = true
		main.load_game(SLOT + i)
		return
	Play.slot = SLOT + LEGS.size() + 1 + i     # what the game saves of itself on the way does not spoil the leg's own beginning
	say("== %s, day %s, %.1f, step %s" % [leg, Play.S.day.n, Play.S.day.t, Play.S.q])
	await call("leg_" + leg)
	Play.slot = SLOT + i + 1
	Play.save()
	say("saved %d: %s; quests %s; did %s" % [Play.slot, bag(), _open(), Play.S.did.keys()])

# ---- time, with a picture of what he sees every few seconds ----

func step(n := 1) -> void:
	for i in n:
		main.step(F)
		secs_played += F
		_n += 1
		if _n % frame == 0: await get_tree().process_frame
		if every > 0.0 and secs_played >= _next and not _shooting:
			_next = secs_played + every
			await eye()

## The screen as it is, whole.
func eye(name_ := "") -> void:
	_shooting = true
	_count += 1
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/%03d_%s%s.jpg" % [out, _count, "%02d-%02d" % [int(secs_played / 60.0), int(secs_played) % 60], "_" + name_ if name_ else ""], 0.9)
	_shooting = false

## The head turned slowly, as with the mouse.
func turn(by: float, s := 1.5) -> void:
	for i in roundi(s / F):
		main.view.yaw += by / (s / F)
		await step()

func tilt(to: float, s := 0.6) -> void:
	var was: float = main.view.pitch
	for i in roundi(s / F):
		main.view.pitch = lerpf(was, to, (i + 1) / (s / F))
		await step()

## Runs the way he looks for so long, whatever is there.
func run(s: float, keys := [KEY_W]) -> void:
	for k in keys: key(k)
	await secs(s)
	for k in keys: key(k, false)

## Straight at a place as somebody goes who sees only the arrow on the small map: takes what the prompt offers on the way, slides along what stops him.
func toward(x: float, z: float, r := 3.0, most := 60.0, take := true) -> bool:
	var t := 0.0
	var was: Vector3 = h().p
	key(KEY_W)
	while dist(x, z) > r and t < most:
		var want_ := atan2(x - h().p.x, z - h().p.z)
		main.view.yaw = lerp_angle(main.view.yaw, want_, 0.12)
		if take and Play.what() and Play.what().has("g"): tap(KEY_E)
		await step()
		t += F
		if fmod(t, 0.8) < F:
			if (h().p - was).length() < 0.8:
				say("   stopped at %.1f, %.1f by something; prompt %s" % [h().p.x, h().p.z, label()])
				await eye("stopped")
				var s := KEY_A if randf() < 0.5 else KEY_D
				key(s)
				if randf() < 0.5: tap(KEY_SPACE)
				await secs(0.7 + randf() * 0.6)
				key(s, false)
			was = h().p
	key(KEY_W, false)
	await step(2)
	return dist(x, z) <= r

func panel(k: int, name_: String) -> void:
	tap(k)
	await secs(0.6)
	await eye(name_)
	tap(k)
	await secs(0.3)

# ---- the legs ----

func leg_wake() -> void:
	await secs(9.0)
	await turn(TAU, 7.0)
	await tilt(-0.35)
	await turn(1.0, 1.0)
	await tilt(0.16)
	say("the first prompt: " + label())
	for i in 4:
		tap(KEY_E)
		await secs(0.5)
	await eye("plank")
	tap(KEY_H)
	await secs(1.0)
	await eye("hint")
	await secs(3.0)
	await panel(KEY_TAB, "bag")
	await panel(KEY_L, "book")
	await panel(KEY_M, "map")
	# along the beach, into the water, out again
	main.view.yaw = atan2(80.0 - h().p.x, 0.0 - h().p.z)
	await run(3.0)
	await run(2.0, [KEY_W, KEY_SHIFT])
	tap(KEY_SPACE)
	await run(6.0)
	await eye("swim")
	await tilt(0.5)
	await run(2.0)
	await tilt(-0.1)
	await run(1.0, [KEY_S])
	await tilt(0.16)
	await toward(main.wake.x, main.wake.z, 6.0, 30.0)
	await secs(1.0)

func leg_up() -> void:
	# up the bank straight at the mark
	await toward(main.smith.x, main.smith.z, 4.0, 90.0)
	await eye("arnor")
	await secs(1.0)
	await _arnor()
	await secs(2.0)
	await eye("after")
	await panel(KEY_L, "book")
	await panel(KEY_TAB, "bag")
	say("the bag: %s; can make %s" % [bag(), Play.known().filter(func(r): return Play.can(r.c)).map(func(r): return r.it)])
	tap(KEY_H)
	await secs(2.0)
	await eye("hint")
	# round the steading
	for q in [[0, 33], [9, 24], [0, 14], [-12, 18], [-14, 30]]: await toward(q[0], q[1], 1.5, 15.0)
	await secs(1.0)

func leg_house() -> void:
	if not Play.count("stoneAxe"):
		if Play.count("wood") < 3: await gather("wood", 6, ["branch", "wreck", "drift"])
		await gather("stone", 5, ["loose"])
		await make("stoneAxe")
		await make("stonePick")
		if Play.count("wood") < 4: await gather("wood", 4, ["branch", "wreck", "drift"])
		await make("woodSword")
	await wood(18)
	await eye("felled")
	await gather("fiber", 24, ["grass", "bush"])
	await _walls()

func _walls() -> void:
	for r in 8:
		var l: Array = Houses.mends.filter(func(m): return not m.on)
		if l.is_empty(): break
		l.sort_custom(func(a, b): return dist(a.x, a.z) < dist(b.x, b.z))
		var m: Dictionary = l[0]
		await _stock(2, 0)
		await go(m.x + m.out[0] * 2.0, m.z + m.out[1] * 2.0, 0.7, 45.0)
		look(m.x, m.z)
		await step(4)
		await eye("gap")
		if not await use("Mend the wall"): say("!! no prompt at gap %d but %s" % [m.i, label()])
		await secs(0.6)
		await eye("held")
		await _see(m.x, m.y + 1.3, m.z)
		click()
		await secs(0.5)
		if r == 0: await eye("mended")
		if main.hands.build: tap(KEY_B)
		await step(3)

func leg_roof() -> void:
	await _walls()
	await _roof()
	want(Play.mended_all(), "the house is whole")
	await toward(0, 34, 1.5, 20.0)
	look(0, 24)
	await secs(1.0)
	await go(0.75, 26.5, 0.8, 15.0)
	await turn(TAU, 5.0)
	await _arnor()
	await secs(1.0)

func leg_boar() -> void:
	await panel(KEY_L, "book")
	await _hunt_boar()
	await _roast("boarMeat")
	await _arnor()
	await secs(2.0)

func leg_bow() -> void:
	await _bow()
	await secs(1.0)
	await panel(KEY_TAB, "bag")
	await panel(KEY_L, "book")

func leg_deer() -> void:
	await _hunt_deer()
	await _roast("venison")

func leg_night() -> void:
	await _arnor()
	await secs(3.0)
	await go(main.smith.x - 3.0, main.smith.z + 1.5, 1.2, 20.0)
	look(main.smith.x, main.smith.z)
	await secs(2.0)
	if label().begins_with("Sit"): await use("Sit")
	await secs(4.0)
	await turn(TAU, 6.0)
	await toward(20, 10, 2.0, 20.0)
	await toward(0, 33, 2.0, 20.0)
	await _sleep()

func leg_cross() -> void:
	await go(0, 33, 2.0, 20.0)
	await _arnor()
	await _cross()
	await _to_village()

## The first evening on the big island: the village, what is said there, then out of it into the dark with a torch that he may light too late.
func leg_eve() -> void:
	await panel(KEY_L, "book")
	await panel(KEY_M, "map")
	for who in ["Old Aslak", "Hallveig", "Gorm"]:
		var q = Folk.by_name(who)
		if q == null: continue
		await toward(q.x, q.z, 2.0, 60.0, false)
		look(q.x, q.z)
		await step(6)
		if label() == "Talk":
			await eye("meets")
			await talk()
		else: say("   %s: %.1f m, %s" % [who, dist(q.x, q.z), label()])
	await turn(TAU, 6.0)
	await panel(KEY_L, "book")
	await toward(h().p.x - 60.0, h().p.z + 60.0, 4.0, 40.0)
	await secs(4.0)
	await panel(KEY_TAB, "bag")
