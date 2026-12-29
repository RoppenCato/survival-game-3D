class_name UiSigns
extends RefCounted
## The signs and names on the map: the places, his boat, his home, what he was told of, his own marks. No name lies over another or over a sign.

const HALO := Color(0.96, 0.91, 0.77, 0.90)

const ISLE := Color("5a2a1c")      ## the islands stand in red-brown, as in an old book

static func living() -> Array: return UiChart.living()

static func draw(c: Control, paper: UiChart.Paper, his: Array, zoom: float) -> void:
	var taken: Array[Rect2] = []
	var inside := Rect2(Vector2.ZERO, paper.size).grow(-float(UiLook.spec("wyrm").band))      # within the frame
	var k := clampf(0.72 + zoom * 0.10, 0.76, 1.15)
	# his own things and what he was told of come first, and are never left out
	var tops := []
	var out := []      # a ! or ? beyond the picture's edge stands on the edge, as on the small map
	for q in his:
		var s := paper.spot(Vector2(q.x, q.z))
		if q.has("w") and not inside.grow(-4.0).has_point(s):
			var m := inside.get_center()
			var half := inside.size / 2.0 - Vector2(38, 40)
			var e := m + (s - m) * minf(half.x / maxf(1.0, absf(s.x - m.x)), half.y / maxf(1.0, absf(s.y - m.y)))
			if not out.any(func(o: Array) -> bool: return o[1].distance_to(e) < 30.0): out.append([q, e, (s - e).normalized()])
			taken.append(Rect2(e - Vector2(18, 20), Vector2(36, 40)))
			continue
		if not inside.grow(30.0).has_point(s) or q.has("ware") and zoom < 1.2: continue
		var big := UiLook.measure("mark_" + q.pin) * 0.9 if q.has("pin") else Vector2(26, 34) if q.has("w") else Vector2(30, 30) if q.has("ware") else UiLook.measure("sign_" + q.pic) * k
		var r := Rect2(s - Vector2(big.x / 2.0, big.y * (0.5 if q.has("pin") or q.has("w") or q.has("ware") else 0.8)), big)
		taken.append(r)
		tops.append([q, s, r])
	var shown := []
	for p in UiChart.places:
		if zoom < p.from or not UiChart.seen(p.x, p.z): continue
		var s := paper.spot(Vector2(p.x, p.z))
		if not inside.grow(60.0).has_point(s): continue
		var village: bool = p.rank >= 3 or p.pic == "ruin"
		var r := Rect2(s, Vector2.ZERO)
		if village and zoom > 1.35:       # near to, its houses stand there themselves
			r = Rect2(s - Vector2(26, 26) * minf(zoom, 2.4), Vector2(52, 44) * minf(zoom, 2.4))
		elif p.pic:
			var big := UiLook.measure("sign_" + p.pic) * k
			r = Rect2(s - Vector2(big.x / 2.0, big.y * 0.8), big)
			UiLook.put(c, "sign_" + p.pic, s - Vector2(0, big.y * 0.3), k)
			taken.append(r)
		shown.append([p, r])
	shown.sort_custom(func(a, b): return a[0].rank > b[0].rank)
	for q in shown:
		if q[0].name and (q[0].rank >= 3 or zoom > 0.62): _name(c, q[0].name, q[1], int((27 if q[0].rank >= 3 else 22) * clampf(0.80 + zoom * 0.10, 0.84, 1.10)), taken, inside)
	for t in tops:
		var q: Dictionary = t[0]
		if q.has("pin"): UiLook.put(c, "mark_" + q.pin, t[1], 0.9)
		elif q.has("w"): UiLook.write(c, q.w, t[1] + Vector2(0, 11), 36, Color("b8402c") if q.get("clue") else Color("e0a02c"), UiLook.bold, 0.5, 3.4, Color("fbf0d2") if q.get("clue") else Color("2a180c"))
		elif q.has("ware"):
			shop(c, q.ware, t[1], 14.0)
			_name(c, q.name, t[2], 19, taken, inside)
		else:
			UiLook.put(c, "sign_" + q.pic, t[1] - Vector2(0, t[2].size.y * 0.3), k)
			if q.name: _name(c, q.name, t[2], 23, taken, inside)
	for o in out:
		var d: Vector2 = o[2]
		var ink := Color("fbf0d2") if o[0].get("clue") else Color("2a180c")
		var fill := Color("b8402c") if o[0].get("clue") else Color("e0a02c")
		var tip: Vector2 = o[1] + d * 29.0
		var side := d.orthogonal() * 7.0
		c.draw_colored_polygon(PackedVector2Array([tip + d * 3.5, tip - d * 11.5 + side * 1.5, tip - d * 11.5 - side * 1.5]), ink)
		c.draw_colored_polygon(PackedVector2Array([tip, tip - d * 9.0 + side, tip - d * 9.0 - side]), fill)
		UiLook.write(c, o[0].w, o[1] + Vector2(0, 10), 32, fill, UiLook.bold, 0.5, 3.4, ink)
	_isles(c, paper, zoom, taken, inside)

## The place a quest leads to: a ring of gold with a dark edge, whole where he has been, in dashes where it is only somewhere there.
static func ring(c: Control, at: Vector2, r: float, whole: bool, k := 1.0) -> void:
	for q: Array in [[6.0 * k, Color("2a180c", 0.72)], [3.2 * k, Color("eeb23a")]]:
		if whole: c.draw_arc(at, r, 0.0, TAU, 56, q[1], q[0], true)
		else:
			var n := maxi(7, int(r * TAU / (24.0 * k)))
			for i in n: c.draw_arc(at, r, TAU * i / n, TAU * (i + 0.58) / n, 7, q[1], q[0], true)

static func lozenge(c: Control, at: Vector2, r: float) -> void:
	for q: Array in [[r + 2.6, Color("2a180c")], [r, Color("eeb23a")], [r * 0.45, Color("7a4a12")]]:
		c.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -q[0]), at + Vector2(q[0], 0), at + Vector2(0, q[0]), at + Vector2(-q[0], 0)]), q[1])

## A merchant's door: what he deals in, on a small disc of parchment.
static func shop(c: Control, ware: String, at: Vector2, r: float) -> void:
	c.draw_circle(at, r + 1.6, Color("2a180c"), true, -1.0, true)
	c.draw_circle(at, r, Color("efe0b8"), true, -1.0, true)
	UiLook.draw_icon(c, ware, at, r * 1.7)

## A name by its sign: under it, over it, or beside it, wherever there is room.
static func _name(c: Control, words: String, r: Rect2, big: int, taken: Array[Rect2], inside: Rect2) -> void:
	var w := UiLook.wide(words, big, UiLook.medium)
	var h := big * 0.92
	var m := r.get_center()
	for at in [Vector2(m.x - w / 2.0, r.end.y + 1.0), Vector2(m.x - w / 2.0, r.position.y - h - 2.0), Vector2(r.end.x + 4.0, m.y - h / 2.0), Vector2(r.position.x - w - 4.0, m.y - h / 2.0)]:
		var b := Rect2(at, Vector2(w, h))
		if not inside.encloses(b) or taken.any(func(o): return o.intersects(b)): continue
		taken.append(b.grow(1.0))
		UiLook.write(c, words, Vector2(at.x, at.y + h * 0.80), big, Color("2e2015"), UiLook.medium, 0.0, 3.8, HALO)
		return

## The islands' names over the land, in the map's spaced capitals, and the realm's own when all of it is seen.
static func _isles(c: Control, paper: UiChart.Paper, zoom: float, taken: Array[Rect2], inside: Rect2) -> void:
	var a := 1.0 - smoothstep(1.7, 2.3, zoom)
	if a > 0.02:
		for q in UiChart.isles:
			if q.name == "" or not UiChart.seen(q.x, q.z): continue
			if UiChart.places.any(func(p): return p.name == q.name): continue
			var words: String = q.name.to_upper()
			var big := int(20 + 8 * smoothstep(0.4, 1.6, zoom))
			var gap := big * 0.16
			var w := UiLook.spaced_width(words, big, gap, UiLook.bold)
			for f in [0.0, 0.5, -0.5, 1.25, -1.25] if q.r * zoom > w * 0.55 else [1.15, -1.15, 1.5, 0.0]:      # on it if it is large enough, else under it
				var s := paper.spot(Vector2(q.x, q.z + q.r * f))
				var b := Rect2(s - Vector2(w / 2.0, big * 0.7), Vector2(w, big))
				if not inside.encloses(b) or taken.any(func(o): return o.intersects(b)): continue
				taken.append(b)
				UiLook.spaced(c, words, s, big, gap, HALO, UiLook.bold, 3.6, HALO, 0.80 * a)
				UiLook.spaced(c, words, s, big, gap, Color(ISLE, a), UiLook.bold)
				break
