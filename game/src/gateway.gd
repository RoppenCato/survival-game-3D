class_name Gateway
extends RefCounted
## A gateway through a wall of stone is as wide as it looks. A wall is a line with a thickness and its ends are round: where a gate three metres wide stood between two ends of a wall three metres thick, they met in
## the middle and nobody but the town's own people came in (Vesterborg's south gate, Steinborg's east and west; tests/gates_test.gd, 2026-12-29).

## The walls of a water with each jamb squared: the round end is drawn back into the wall, and a flat face stands in its place.
static func squared(h: Dictionary) -> Array:
	if not h.has("gates"): return h.walls
	var o := []
	for w: Array in h.walls:
		var at: Variant = _jamb(w, h.gates) if w[4] > 1.0 else null
		if at == null: o.append(w)
		else: o.append_array(at)
	return o

static func _jamb(w: Array, gates: Array) -> Variant:
	for g: Dictionary in gates:
		var m := Vector2(g.x, g.z)
		if m.distance_to(Vector2(w[0], w[1])) > g.wide + 1.0 and m.distance_to(Vector2(w[2], w[3])) > g.wide + 1.0: continue
		var across := Vector2(cos(g.a), -sin(g.a))
		var out := Vector2(sin(g.a), cos(g.a))
		for e in 2:
			var a := Vector2(w[e * 2], w[e * 2 + 1])
			var b := Vector2(w[2 - e * 2], w[3 - e * 2])
			var x := (a - m).dot(across)
			var x2 := (b - m).dot(across)
			if absf(absf(x) - g.wide / 2.0) > 0.4 or absf((a - m).dot(out)) > 1.0 or x * x2 < 0.0 or absf(x2) <= absf(x): continue
			var s := signf(x)
			var r: float = w[4]
			var long := a.distance_to(b)
			var in_ := a + (b - a) / long * minf(long, r)
			var L := []
			if long > r + 0.05: L.append([in_.x, in_.y, b.x, b.y, r, w[5], w[6], w[7] if w.size() > 7 else 0.0])      # else the next stretch begins there and does as well
			var mid := (a - m).dot(out)
			var c := across * s * (absf(x) + THIN)
			var k := r - THIN
			var far := (in_ - m).dot(across)
			for q: Array in [[c + out * (mid - k), c + out * (mid + k)], [c + out * (mid - k), across * far + out * (mid - k)], [c + out * (mid + k), across * far + out * (mid + k)]]:
				L.append([m.x + q[0].x, m.y + q[0].y, m.x + q[1].x, m.y + q[1].y, THIN, w[5], w[6], w[7] if w.size() > 7 else 0.0])
			return L
	return null

const THIN := 0.2
