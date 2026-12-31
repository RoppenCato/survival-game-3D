extends Bot
## The wheel turns a wall round and goes through its looks where it is held by what stands, the choice holds along the row, V takes it, R and a save (Robin, 2026-12-29).
##   GODOT="--fixed-fps 60" sh tools/run.sh ground=build bot=looks_test out=C:/folder [k=wall,window]

func see(to: Vector3) -> void:
	for i in 12:
		var d := (to - main.cam.global_position).normalized()
		var w := -main.cam.global_basis.z
		main.view.yaw += angle_difference(atan2(w.x, w.z), atan2(d.x, d.z))
		main.view.pitch = clampf(main.view.pitch + asin(w.y) - asin(d.y), -1.2, 1.3)
		await step()
	await step(8)

func notch(up := true, alt := false) -> void:
	for on in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_WHEEL_UP if up else MOUSE_BUTTON_WHEEL_DOWN
		e.pressed = on
		e.alt_pressed = alt
		get_viewport().push_input(e)
	await step(4)

func lay() -> Build.Piece:
	var n := Build.parts.size()
	click()
	await secs(0.35)
	return Build.parts[-1] if Build.parts.size() > n else null

## [which, whether its face looks in to him], as it is seen: the row stands along z = c.z - 1 and he on its floor.
func shown() -> Array: return [Looks._first(Builder.ghost.k, Builder.ghost.v), 1 if cos(Builder.ghost.a) > 0.0 else 0]

## Which look it has: walls of stone have three lays of each, by the place.
func first_(p: Build.Piece) -> int: return Looks._first(p.k, p.v)

func play() -> void:
	var c := Grounds.spot(0.0, 26.0)
	for k: String in main.args.get("k", "wall,half,daub,elmW,window,door,rail,stoneT,stoneW").split(","):
		await _one(k, c)

func _one(k: String, c: Vector3) -> void:
	Build.clear()
	Looks.chosen = {}
	for x in 5: for z in 2: Build.place("floor", c.x + x * 2, c.y + 0.2, c.z + z * 2)
	for p in Build.parts: p.pop = 1.0
	var edge := func(x: int) -> Vector3: return Vector3(c.x + x * 2, c.y + 0.2, c.z - 0.98)
	await tp(c.x, c.z + 2.6, c.x, c.z)
	main.building(true, k)
	await see(edge.call(0))
	if not want(Builder.ghost != null and Builder.ghost.held and Builder.state != "bad", "%s: held by the floor's edge" % k): return
	var L := Looks.all(k)
	var two: Array = Looks.TWO_FACES.get(k, [])
	var first := shown()
	want(not first[0] in two or first[1] == 0, "%s: of itself its better face looks out" % k)
	var seen := {}
	for i in L.size():
		var s := shown()
		seen[s if s[0] in two else [s[0]]] = true
		if i and main.args.has("out") and i < 3 and k in ["wall", "window"]: await pic("%s_%d" % [k, i])
		await notch()
	want(seen.size() == L.size(), "%s: the wheel shows each of its %d looks: %s" % [k, L.size(), seen.keys()])
	want(shown() == first or not first[0] in two and shown()[0] == first[0], "%s: and comes round to the first" % k)
	await notch(false)
	await notch()
	want(shown()[0] == first[0], "%s: one back and one on is the same" % k)
	# its better face turned in to him, or only the next of its kind where both are alike
	for i in L.size():
		await notch()
		if two.is_empty() or shown()[0] in two and shown()[1] == 1: break
	want(two.is_empty() or shown()[0] in two and shown()[1] == 1, "%s: its better face turned in: %s" % [k, shown()])
	var a := await lay()
	if not want(a != null, "%s: laid" % k): return
	for x in [1, 2]:
		await tp(c.x + x * 2, c.z + 2.6, c.x + x * 2, c.z)
		await see(edge.call(x))
		var b := await lay()
		want(b != null and first_(b) == first_(a) and (not a.v in two or cos(b.a - a.a) > 0.9), "%s: the next in the row has the same look" % k)
	tap(KEY_R)
	await tp(c.x + 6, c.z + 2.6, c.x + 6, c.z)
	await see(edge.call(3))
	want(not Looks.chosen.has(k), "%s: R forgets it" % k)
	var d := await lay()
	want(d != null and first_(d) == first_(a) and (not a.v in two or cos(d.a - a.a) > 0.9), "%s: and it still goes on as its neighbour does" % k)
	# another look by hand, and V on the first brings that one's back
	await notch()
	Looks.chosen[k] = [(first_(a) + (3 if k in Joinery.STONES else 1)) % Build.KIND[k].vars, 0]
	await tp(c.x, c.z + 2.6, c.x, c.z)
	await see(Vector3(a.x + (0.62 if k == "door" else 0.75), a.y + (0.4 if k in ["rail", "half"] else 0.55), a.z))
	tap(KEY_V)
	await step(4)
	want(Looks.chosen.get(k, []) == [first_(a), 0 if two.is_empty() else 1], "%s: V takes its look too: %s" % [k, Looks.chosen.get(k)])
	await tp(c.x + 8, c.z + 2.6, c.x + 8, c.z)
	await see(edge.call(4))
	want(shown()[0] == first_(a) and (not a.v in two or cos(Builder.ghost.a - a.a) > 0.9), "%s: and the next is as that one" % k)
	var was := Builder.ghost.a
	await notch(true, true)
	want(absf(angle_difference(Builder.ghost.a, was)) > 0.3, "%s: Alt and the wheel turn it where it stands: %.2f" % [k, angle_difference(Builder.ghost.a, was)])
	tap(KEY_R)
	var S := Build.save()
	var before: Array = Build.parts.map(func(p: Build.Piece) -> Array: return [p.k, p.v, snappedf(p.a, 0.01)])
	Build.clear()
	Build.load_saved(S)
	want(Build.parts.map(func(p: Build.Piece) -> Array: return [p.k, p.v, snappedf(p.a, 0.01)]) == before, "%s: saved and opened, all look as they did" % k)
