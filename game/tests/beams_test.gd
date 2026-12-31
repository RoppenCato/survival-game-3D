extends "res://tests/beams_look.gd"
## The round timbers laid by looking and pressing, from outside, on the three houses of beams_look: a post at each corner, beams along the foot and the top of the walls, one along each edge of the gables. How many come
## right at the first look; that they bear, that he can stand on one, that a press with F takes one away, that a save keeps them, and that a corner without a post has one of itself.
##   T=290 GODOT="--fixed-fps 60 --headless" LIGHT=1 sh tools/run.sh ground=build bot=beams_test most=270 [only=plank,low,log]

var plan: Array = []
var asked := false

func play() -> void:
	for part: String in str(main.args.get("only", "plank,low,log")).split(","):
		Build.clear()
		Builder._deeds = []
		O = Grounds.spot(0.0, 10.0) + Vector3(0, 0.25, 0)
		plan = []
		asked = true
		call("_" + part)
		asked = false
		await _of_themselves(part)
		await _lay_all(part)
		await _kept(part)

## The house itself is laid by its numbers, its timbers are only noted down.
func put(k: String, x: float, y: float, z: float, a := 0.0, v := -1) -> Build.Piece:
	if asked and Timbers.knows(k):
		plan.append([k, O + Vector3(x, y, z), a])
		return null
	return super(k, x, y, z, a, v)

func _of_themselves(part: String) -> void:
	await step(4)
	var n := 0
	for q in Build.parts: if q.K.fam == "W": for e: int in [q.ends.x, q.ends.y]: if e & 3 == Joinery.ROUND: n += 1
	want(n == 0 if part == "log" else n >= 4, "%s: %d corners have a round post of themselves" % [part, n])      # in the house of logs its windows at the corners are of logs too (opening.gd), and logs cross

func see(to: Vector3) -> void:
	for i in 40:
		await step()
		var c: Vector3 = main.cam.global_position
		var d: Vector3 = -main.cam.global_basis.z
		var w := (to - c).normalized()
		var dy := wrapf(atan2(w.x, w.z) - atan2(d.x, d.z), -PI, PI)
		var dp := asin(w.y) - asin(d.y)
		main.view.yaw += dy * 0.8
		main.view.pitch = clampf(main.view.pitch - dp * 0.8, -1.05, 1.45)
		if absf(dy) < 0.003 and absf(dp) < 0.003: break
	await step(3)

func right(q: Array) -> bool:
	var g := Builder.ghost
	return g != null and Builder.state == "good" and g.k == q[0] and g.at().distance_to(q[1]) < 0.05 and absf(sin((g.a - q[2]) * Build.KIND[q[0]].alike / 2.0)) < 0.05

func _lay_all(part: String) -> void:
	if not main.hands.build: main.building(true, "post")
	var middle := Vector3.ZERO
	for q: Array in plan: middle += q[1] / plan.size()
	var count := {}
	for q: Array in plan:
		var K: Build.Kind = Build.KIND[q[0]]
		var X := Transform3D(Basis(Vector3.UP, q[2]), q[1])
		var foot: bool = K.fam == "B" and q[1].y < O.y + 1.0
		var name_: String = "foot" if foot else "top" if K.fam == "B" else "gable" if K.fam == "K" else "post"
		if not count.has(name_): count[name_] = [0, 0, 0]
		var out := Vector3(q[1].x - middle.x, 0, q[1].z - middle.z)
		if K.fam != "P": out = X.basis.z * signf(X.basis.z.dot(out))
		out = out.normalized()
		var how := 0
		for t: float in [0.4, 0.7, 0.2]:
			var at := X * K.s[0].lerp(K.s[1], t)
			at.y += Timbers.DY[Timbers.SILL if foot else Timbers.UNDER] * 0.5
			var s := at + out.rotated(Vector3.UP, 0.25) * 4.6
			h().place(Vector3(s.x, Land.height(s.x, s.z), s.z), atan2(-out.x, -out.z))
			main.view.y = NAN
			Builder.choose("rake" if K.fam == "K" else q[0])
			await see(at)
			how += 1
			if right(q): break
			if main.args.has("why"): say("   %s %s at %s: look %d took %s" % [name_, q[0], (q[1] - O).snapped(Vector3.ONE * 0.01), how, _took()])
		if right(q):
			count[name_][0 if how == 1 else 1] += 1
			var n := Build.parts.size()
			click()
			await step(6)
			if Build.parts.size() != n + 1: want(false, "%s pressed and laid" % name_)
		else:
			count[name_][2] += 1
			super.put(q[0], q[1].x - O.x, q[1].y - O.y, q[1].z - O.z, q[2])
	for n: String in count: want(count[n][2] == 0, "%s, %s: %d at the first look, %d at a second, %d never" % [part, n, count[n][0], count[n][1], count[n][2]])
	main.building(false)

func _took() -> String:
	var g := Builder.ghost
	return "%s at %s turned %.2f held %s %s: %s" % [g.k, (g.at() - O).snapped(Vector3.ONE * 0.01), g.a, g.held, Builder.state, Builder.why] if g else "nothing"

func _kept(part: String) -> void:
	var before := []
	for q in Build.parts: if Timbers.knows(q.k): before.append([q.k, q.at, q.v, q.lie])
	var L: Array = JSON.parse_string(JSON.stringify(Build.save()))
	var n := Build.parts.size()
	Build.clear()
	Build.load_saved(L)
	await step(4)
	var same := 0
	for was: Array in before:
		for q in Build.parts:
			if q.k != was[0] or q.at.distance_to(was[1]) > 0.02: continue
			if was[2] == q.v and range(7).all(func(i: int) -> bool: return absf(was[3][i] - q.lie[i]) < 0.02): same += 1
			else: say("   %s at %s: %s %s, was %s" % [q.k, (q.at - O).snapped(Vector3.ONE * 0.01), q.v, q.lie, was])
	want(Build.parts.size() == n and same == before.size(), "%s: %d of %d pieces after a save and a load, %d of %d timbers lie as they lay" % [part, Build.parts.size(), n, same, before.size()])
