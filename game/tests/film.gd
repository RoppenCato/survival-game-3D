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

# ---------------------------------------------------------------- the shots

## He lies by the wreck, gets up, and goes up from the shore.
func shot_beach() -> void:
	Play.S.seen.erase("woke")
	Play.S.day.t = 7.2
	await ready_(1.0)
	var w: Vector3 = h().p
	eye([[0.0, at(w.x + 9.0, w.z - 5.0, 1.0), w + Vector3(0, 0.5, 0), 40.0], [6.0, at(w.x + 5.0, w.z - 4.0, 1.5), w + Vector3(0, 1.0, 0), 44.0]])
	begin()
	await run(6.0)
	over()
