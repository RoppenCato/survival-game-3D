extends Bot
## Up every wooden stair of a castle to the walk on its wall, and leaning on every rail there and on the stairs: none may let him through (2026-12-31, Lloyd: a stair's handrail held him at its top alone, and the walk's rail had its opening beside the stair's head).
##   GODOT="--fixed-fps 60" sh tools/run.sh water=castles bot=rails_test [ring=4,42,60: only what stands round a place]

const LONG := 6.0
var ring := PackedFloat64Array([0, 0, 1e6])

func play() -> void:
	if main.args.has("ring"): ring = str(main.args.ring).split_floats(",")
	var raw := Data.bytes("things.bin").to_float32_array()
	var stairs := 0
	var tried := 0
	var stuck := []
	var fell := []
	for n: String in Data.home().things:
		var stair := n.begins_with("city_wardStairWood")
		if not stair and not n.begins_with("city_walkRail"): continue
		var bend := deg_to_rad(30.0 if n.contains("Out30") else -30.0 if n.contains("In30") else 0.0)
		var up := 1 if n.contains("StepR") else -1 if n.contains("StepL") else 0          # where the walk climbs a step
		var a: Array = Data.home().things[n]
		for i: int in range(a[0], a[0] + a[1]):
			var r := raw.slice(i * 16, i * 16 + 12)
			var q := Transform3D(Vector3(r[0], r[1], r[2]), Vector3(r[3], r[4], r[5]), Vector3(r[6], r[7], r[8]), Vector3(r[9], r[10], r[11]))
			if Vector2(q.origin.x - ring[0], q.origin.z - ring[1]).length() > ring[2]: continue
			if stair:
				stairs += 1
				var p := _on(q, bend, 4.6, 0.3, -3.55)
				await tp(p.x, p.z)
				for s: Vector2 in [Vector2(3.4, -3.55), Vector2(0.0, -3.55), Vector2(-2.9, -3.5), Vector2(-2.8, -2.2), Vector2(0.0, -2.2), Vector2(2.2, -2.1), Vector2(2.2, 0.0)]:
					p = _on(q, bend, s.x, 0.0, s.y)
					await go(p.x, p.z, 0.3, 4.0)
				if h().p.y < q.origin.y + 9.6: stuck.append("%s at %s: he comes to %s" % [n, q.origin.snappedf(0.1), h().p.snappedf(0.1)])
			# along the piece, how high there, and how far in he starts: the walk is level, a flight climbs from one landing to the next
			for s: Array in ([[-1.6, 6.5, -2.2], [-0.4, 7.8, -2.2], [0.8, 9.0, -2.2], [1.6, 1.8, -3.5], [0.2, 2.9, -3.5], [-1.4, 4.2, -3.5]] if stair else [[0.0, 0.0, 0.0], [0.5, 0.0, 0.0]] if n.contains("End") else [[-2.4 * up, 0.0, 0.0], [-0.8 * up, 0.8, 0.0], [0.6 * up, 1.5, 0.0], [2.4 * up, 1.5, 0.0]] if up else [[-2.4, 0.0, 0.0], [-0.6, 0.0, 0.0], [1.0, 0.0, 0.0], [2.4, 0.0, 0.0]]):
				if not stair and n.contains("RailUp") and s[0] > 1.5: continue          # there the stair comes up
				var p := _on(q, bend, s[0], s[1], s[2])
				var out := _on(q, bend, s[0], s[1], s[2] - 5.0)
				await tp(p.x, p.z, out.x, out.z)
				h().p = p + Vector3(0, 0.35, 0)
				h().v = Vector3.ZERO
				await step(12)
				var y: float = h().p.y
				if absf(y - p.y) > 1.3: continue          # nothing to stand on
				tried += 1
				await go(out.x, out.z, 0.3, 1.2)
				var far := Vector2(h().p.x - p.x, h().p.z - p.z).dot(Vector2(out.x - p.x, out.z - p.z).normalized())          # down the steps along the rail he may go, not out over it
				if far > (1.3 if stair else 2.0): fell.append("%s at %s: from %s to %s" % [n, str(s), p.snappedf(0.1), h().p.snappedf(0.1)])
	want(stairs > 0 and stuck.is_empty(), "he comes up all %d stairs and out on the walk %s" % [stairs, str(stuck.slice(0, 6))])
	want(tried > 0 and fell.is_empty(), "no rail lets him through, of %d places tried (%d) %s" % [tried, fell.size(), str(fell.slice(0, 6))])

## A spot of a length of wall, bent as it is: u along it, y over its foot, v out of it.
func _on(q: Transform3D, bend: float, u: float, y: float, v: float) -> Vector3:
	if bend == 0.0: return q * Vector3(u, y, v)
	var r := LONG / bend
	return q * Vector3(sin(u / r) * (r + v), y, cos(u / r) * (r + v) - r)
