extends Bot
## Pieces of film for the trailer (Robin, 2026-12-30: "a 1 min video trailer of the game so far ... Like the start at the beach and going to Arnors house, traveling across the sea, raiding a village, raiding a castle, crawling in the cave").
## Each shot is a run of its own, written by Godot's own movie writer with the sound in it, and nobody hears it: sh tools/film/shot.sh <shot> <folder> [arguments]
## It begins with `cut` seconds of getting ready; what they are stands in <folder>/<shot>.cut, and tools/film/cut.py lays the pieces together.

var keys: Array = []          ## the eye's way: [second, from, to, lens]
var t := 0.0
var free := false             ## the eye is ours

func play() -> void:
	hud(false)
	await call("shot_" + str(main.args.get("only", "beach")))

## Nothing of the glass in a film, unless it is asked for.
func hud(on: bool) -> void: main.hud.visible = on

## From here on the piece is meant to be seen: tools/film/cut.py leaves off what was before.
func begin() -> void:
	print("FILM: from %.3f" % (Engine.get_process_frames() * T))
func over() -> void:
	print("FILM: to %.3f" % (Engine.get_process_frames() * T))

const T := 1.0 / 60.0

## `long` seconds, a frame of the film for each step of the game; `beside` is called with the time before each.
func run(long: float, beside := Callable()) -> void:
	t = 0.0
	while t < long - 0.0001:
		if beside.is_valid(): beside.call(t)
		main.step(T)
		secs_played += T
		await get_tree().process_frame
		t += T

## Getting ready, as fast as it goes: nothing of it is drawn.
func ready_(s: float) -> void:
	await secs(s)

## The eye goes along `way` ([second, from, to, lens]) by itself until something else is said; the times count from now.
func eye(way: Array) -> void:
	keys = way
	_t0 = secs_played
	main.view.filmed = _see
func behind() -> void: main.view.filmed = Callable()
var _t0 := 0.0

func _see(c: Camera3D) -> void:
	var s := secs_played - _t0
	var n := keys.size()
	var i := 0
	while i < n - 2 and s > keys[i + 1][0]: i += 1
	var a: Array = keys[i]
	var b: Array = keys[mini(i + 1, n - 1)]
	var k := clampf((s - a[0]) / maxf(0.001, b[0] - a[0]), 0.0, 1.0)
	if n == 2: k = k * k * (3.0 - 2.0 * k) if ease_ else k
	var p0: Array = keys[maxi(i - 1, 0)]
	var p3: Array = keys[mini(i + 2, n - 1)]
	var u: Vector3 = (_on(a[1]) as Vector3).cubic_interpolate(_on(b[1]), _on(p0[1]), _on(p3[1]), k)
	c.global_position = u
	c.look_at((_on(a[2]) as Vector3).cubic_interpolate(_on(b[2]), _on(p0[2]), _on(p3[2]), k))
	c.fov = lerpf(a[3] if a.size() > 3 else 48.0, b[3] if b.size() > 3 else 48.0, k)
var ease_ := false

## A place, or a callable that says where it is now (what goes along with him).
func _on(p: Variant) -> Vector3:
	if p is Callable: return p.call()
	return p
## So far to his right, over him, and before him.
func him(right: float, up: float, ahead: float) -> Callable:
	return func() -> Vector3:
		var q: Hero = h()
		var f := Vector3(sin(q.yaw), 0, cos(q.yaw))
		return q.p + f * ahead + Vector3(-f.z, 0, f.x) * right + Vector3(0, up, 0)

func at(x: float, z: float, up: float) -> Vector3: return Vector3(x, maxf(0.0, Land.height(x, z)) + up, z)

## He goes through these places by his own legs: called each frame (run's `beside`). `how`: "" a run, "sprint", "walk".
func goes(way: Array, how := "") -> Callable:
	var at_ := [0]
	return func(_t: float) -> void:
		var i: int = at_[0]
		if i >= way.size():
			_hold({})
			return
		var d := Vector2(way[i].x - h().p.x, way[i].y - h().p.z)
		if d.length() < 1.0:
			at_[0] = i + 1
			return
		main.view.yaw = lerp_angle(main.view.yaw, atan2(d.x, d.y), 0.12)
		main.hands.walk_on = how == "walk"
		_hold({KEY_W: true, KEY_SHIFT: how == "sprint"})
var _down := {}
func _hold(want_: Dictionary) -> void:
	for k: int in [KEY_W, KEY_SHIFT]:
		var on: bool = want_.get(k, false)
		if _down.get(k, false) != on: key(k, on)
		_down[k] = on

## The day at this hour, clear unless it is said.
func sky(hour: float, kind := "clear") -> void:
	Play.S.day.t = hour
	Weather.set_kind(kind)

## He as he is a good way into the game.
func dressed(gear := {}, hand := "ironSword") -> void:
	Play.S.gear = Starts.GEAR.duplicate()
	Play.S.gear.merge(gear, true)
	Play.S.slots.fill(null)
	Play.S.slots[0] = {"it": hand, "n": 1}
	Play.S.hand = 0
	Play.S.away = false
	Play.wear()

# ---------------------------------------------------------------- the shots

## He lies by the wreck, gets up, and goes up from the shore.
func shot_beach() -> void:
	Play.S.seen.erase("woke")
	sky(18.4)
	await ready_(0.4)
	var w: Vector3 = h().p
	eye([[0.0, at(w.x + 8.0, w.z - 5.0, 0.9), w + Vector3(0, 0.5, 0), 40.0], [7.0, at(w.x + 4.6, w.z - 3.6, 1.4), w + Vector3(0, 1.0, 0), 44.0]])
	begin()
	await run(7.0)
	over()

## Up through the wood toward the farm, the eye going before him.
func shot_path() -> void:
	Play.S.seen.woke = 1
	sky(17.6)
	var L: Array = Data.home().get("paths", [])
	print("paths ", L.size())
	await tp(float(main.args.get("x", "-60")), float(main.args.get("z", "40")), 0.0, 24.0)
	await ready_(3.0)
	eye([[0.0, him(1.6, 1.1, 5.0), him(0.0, 1.2, 0.0), 46.0], [5.0, him(-1.8, 1.4, 4.0), him(0.0, 1.3, 0.0), 46.0]])
	begin()
	await run(5.0, goes([Vector2(0, 30)]))
	over()

## The farm in the evening sun: he comes into the yard, and Arnor works at his wall.
func _farm(hour: float) -> void:
	Play.S.seen.woke = 1
	Play.S.q = "house"
	Play.S.mend = []
	Play.did("talk:arnor:meet")
	HisWall.settle()
	sky(hour)
func shot_home() -> void:
	_farm(float(main.args.get("hour", "18.8")))
	await tp(-25.0, 33.5, -8.0, 28.0)
	await ready_(3.0)
	eye([[0.0, at(-22.5, 36.5, 1.7), at(-9.0, 26.0, 2.6), 46.0], [6.0, at(-15.5, 33.5, 1.9), at(-4.5, 25.0, 2.0), 42.0]])
	begin()
	await run(6.0, goes([Vector2(-14.0, 30.0), Vector2(-7.5, 27.4)]))
	over()
func shot_arnor() -> void:
	_farm(float(main.args.get("hour", "18.8")))
	await tp(-14.0, 30.0, -8.0, 28.0)
	await ready_(3.0)
	eye([[0.0, at(-1.6, 27.6, 1.5), at(-4.4, 24.8, 1.35), 40.0], [5.0, at(-3.0, 28.0, 1.55), at(-4.4, 24.8, 1.35), 38.0]])
	begin()
	await run(5.0)
	over()

## Under sail with all hands: from close over the water beside her, then from above.
func _ship(kind: String, yaw: float, look_ := {}) -> Ship.Craft:
	dressed()
	Play.S.did["seen:brynjasmark"] = 1
	Play.S.c1.sailed = 1
	var o := _open(yaw)
	var r := Fleet.add(kind, look_)
	r.laid = Keels.DONE
	r.merge({"x": o.x, "z": o.y, "yaw": yaw}, true)
	var c: Ship.Craft = Ship.it._out(r)
	Ship.hand(c)
	await tp(o.x, o.y)
	Ship.crew(Crew.folk(Ship.seats().size(), main))
	Ship.set_at(c, o.x, o.y, yaw)
	Ship.helm(2)
	await ready_(5.0)
	print("ship at %.0f, %.0f going %.1f sail %d men %d, land %.0f m off" % [c.x, c.z, c.v, c.sail, c.men(), -Land.coast(c.x, c.z)])
	return c
## Water with 200 m of way in it and land in sight beyond: where such a ship can go straight on for the length of a scene.
func _open(yaw: float) -> Vector2:
	var u := Vector2(sin(yaw), cos(yaw))
	var best := Vector2.ZERO
	var least := 1e9
	for i in range(-500, 1100, 25):
		for k in range(-600, 900, 25):
			var p := Vector2(i, k)
			var near := 1e9
			for q in range(-20, 200, 20): near = minf(near, -Land.coast(p.x + u.x * q, p.y + u.y * q))
			var off := absf(near - float(main.args.get("off", "70")))
			if off < least:
				least = off
				best = p
	return best
const LOOK := {"sail_a": "red", "pattern": "stripes", "sail_b": "bone", "head": "dragon", "tar": "dark", "trim": "yellow", "paint_a": "red", "paint_b": "yellow"}
func of(c: Ship.Craft, right: float, up: float, ahead: float) -> Callable:
	return func() -> Vector3:
		var f := Vector3(sin(c.yaw), 0, cos(c.yaw))
		return Vector3(c.x, 0, c.z) + f * ahead + Vector3(-f.z, 0, f.x) * right + Vector3(0, up, 0)
func shot_sea() -> void:
	sky(19.6)
	var c: Ship.Craft = await _ship(main.args.get("ship", "snekke"), float(main.args.get("way", "0.2")), LOOK)
	eye([[0.0, of(c, -15.0, 1.5, 17.0), of(c, 0.0, 3.6, 3.0), 50.0], [7.0, of(c, -12.0, 2.2, 3.0), of(c, 0.0, 4.2, 3.0), 54.0]])
	begin()
	await run(7.0)
	over()
func shot_seahigh() -> void:
	sky(19.0)
	var c: Ship.Craft = await _ship(main.args.get("ship", "snekke"), float(main.args.get("way", "0.2")), LOOK)
	eye([[0.0, of(c, -26.0, 13.0, -34.0), of(c, 0.0, 2.0, 12.0), 46.0], [7.0, of(c, -12.0, 8.0, -26.0), of(c, 0.0, 3.0, 20.0), 46.0]])
	begin()
	await run(7.0)
	over()

## The cave: bent through the crack by a torch, and over the abyss.
func _cave(x: float, z: float, lx: float, lz: float) -> void:
	dressed({}, "ironSword")
	Play.give("torch", 3, true)
	await tp(Cave.MOUTH.out.x, Cave.MOUTH.out.z)
	Cave.enter()
	await until(func(): return Cave.inside() and UI.fading == null, 8.0)
	Play.S.torch_on = true
	Play.wear()
	for b in Beasts.list: if b.d < 200.0: b.p.x += 900.0
	await tp(Cave.AT.x + x, Cave.AT.z + z, Cave.AT.x + lx, Cave.AT.z + lz)
	await ready_(2.0)
func shot_crack() -> void:
	await _cave(-14.0, 86.0, -18.5, 80.0)
	eye([[0.0, him(0.15, 0.95, 2.6), him(0.0, 1.0, 0.0), 58.0], [6.0, him(-0.1, 0.9, 2.2), him(0.0, 1.0, 0.0), 58.0]])
	begin()
	var A: Vector3 = Cave.AT
	await run(7.0, goes([Vector2(A.x - 18.5, A.z + 80.0), Vector2(A.x - 20.0, A.z + 73.0), Vector2(A.x - 23.0, A.z + 69.0)], "walk"))
	over()
func shot_bridge() -> void:
	await _cave(44.0, 97.0, 30.0, 97.0)
	var A: Vector3 = Cave.AT
	eye([[0.0, A + Vector3(22.0, -15.4, 107.5), him(0.0, 0.8, 0.0), 54.0], [8.0, A + Vector3(35.0, -11.5, 106.0), him(0.0, 0.4, 0.0), 54.0]])
	begin()
	await run(8.0, goes([Vector2(A.x + 41.0, A.z + 97.0), Vector2(A.x + 30.0, A.z + 97.0), Vector2(A.x + 17.0, A.z + 97.0)], "walk" if main.args.has("walk") else ""))
	over()

## The rite of the village, with its own eye.
func shot_rite() -> void:
	Play.S.q = "done"
	Quests.skip_chapter(0)
	Play.S.seen.woke = 1
	Play.S.seen.builds = 1
	Play.S.c1 = {"blot": 2, "v0": 1}
	Play.S.day = {"n": 6, "t": 18.0}
	Play.wear()
	var a: Dictionary = Ch1.altar()
	await tp(a.x, a.z + 6.0, a.x, a.z)
	var b = Beasts.make("wolf", a.x, a.z, {"once": true})
	b.hp = 0
	b.st = "dead"
	Ch1._lay_wolf(b)
	await ready_(1.5)
	Ch1.dusk()
	await until(func(): return Rite.on(), 5.0)
	await until(func(): return Rite.t >= float(main.args.get("from", "0")), 200.0)
	begin()
	await run(float(main.args.get("long", "12")))
	over()

