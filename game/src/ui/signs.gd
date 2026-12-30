class_name UiSigns
extends RefCounted
## The signs and names on the map: the places, his boat, his home, what he was told of, his own marks. No name lies over another or over a sign.

const HALO := Color(0.96, 0.91, 0.77, 0.90)

const ISLE := Color("5a2a1c")      ## the islands stand in red-brown, as in an old book

static func living() -> Array: return UiChart.living()

const CLOSE := 2.2                 ## from so near on each who asks stands where he is; farther off a village has one mark for all of them (Robin, 2026-12-29: "it should show as one exclamationmark")

static var hits: Array = []        ## [where on the paper, what the card says of it], for the pointer (map.gd)

static func draw(c: Control, paper: UiChart.Paper, his: Array, zoom: float) -> void:
	var taken: Array[Rect2] = []
	var inside := Rect2(Vector2.ZERO, paper.size).grow(-float(UiLook.spec("wyrm").band))      # within the frame
	var k := clampf(0.72 + zoom * 0.10, 0.76, 1.15)
	hits = []
	# his own things and what he was told of come first, and are never left out
	var tops := []
	for q in his:
		if q.has("w"): continue
		var s := paper.spot(Vector2(q.x, q.z))
		if not inside.grow(30.0).has_point(s) or q.has("ware") and zoom < 1.2: continue
		if q.has("news"): s = _perch(paper, s, zoom, k)
		var big := UiLook.measure("mark_" + q.pin) * 0.9 if q.has("pin") else Vector2(30, 30) if q.has("ware") else UiLook.measure("sign_" + q.pic) * k
		var r := Rect2(s - Vector2(big.x / 2.0, big.y * (0.5 if q.has("pin") or q.has("ware") or q.has("news") else 0.8)), big)
		taken.append(r)
		tops.append([q, s, r])
		if q.has("news"): hits.append([r, {"name": q.name if q.name else "Something out there", "sub": "You have been told of it." if q.name else "Seen from a high place. Nobody has told you what it is."}])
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
	var asks := _asks(his.filter(func(q: Dictionary) -> bool: return q.has("w")), paper, inside, zoom, shown)
	for q: Array in asks: taken.append(q[2])
	shown.sort_custom(func(a, b): return a[0].rank > b[0].rank)
	for q in shown:
		if q[0].name and (q[0].rank >= 3 or zoom > 0.62): _name(c, q[0].name, q[1], int((27 if q[0].rank >= 3 else 22) * clampf(0.80 + zoom * 0.10, 0.84, 1.10)), taken, inside)
	for t in tops:
		var q: Dictionary = t[0]
		if q.has("pin"): UiLook.put(c, "mark_" + q.pin, t[1], 0.9)
		elif q.has("news"): UiLook.put(c, "sign_news", t[1], k)
		elif q.has("ware"):
			shop(c, q.ware, t[1], 14.0)
			_name(c, q.name, t[2], 19, taken, inside)
		else:
			UiLook.put(c, "sign_" + q.pic, t[1] - Vector2(0, t[2].size.y * 0.3), k)
			if q.name: _name(c, q.name, t[2], 23, taken, inside)
	for q: Array in asks:
		UiLook.put(c, "quest_new" if q[0] == "!" else "quest_done", q[1], 0.92)
		var words := "has something to ask" if q[0] == "!" else "waits to hear from you"
		var who: Array = q[3]
		hits.append([q[2], {"name": who[0], "sub": words.capitalize().left(1) + words.substr(1) + "."} if who.size() == 1 else {"name": q[4] if q[4] else who[0], "lines": who.map(func(n: String) -> Array: return ["%s %s" % [n, words], UiLook.INK])}, q[0]])
	_isles(c, paper, zoom, taken, inside)

## Where the raven sits: on the roof of the sign that stands there, or it would hide it.
static func _perch(paper: UiChart.Paper, s: Vector2, zoom: float, k: float) -> Vector2:
	for p in UiChart.places:
		if p.pic == "" or zoom < p.from or not UiChart.seen(p.x, p.z) or (p.rank >= 3 or p.pic == "ruin") and zoom > 1.35: continue
		var at := paper.spot(Vector2(p.x, p.z))
		if at.distance_to(s) < 26.0 * k: return at - Vector2(-3.0, UiLook.measure("sign_" + p.pic).y * 0.8 + 2.0) * k
	return s

## Whether a ? stands there already: the quest's own mark is then not laid over it.
static func waits_at(at: Vector2) -> bool: return hits.any(func(h: Array) -> bool: return h.size() > 2 and h[2] == "?" and h[0].get_center().distance_to(at) < 46.0)

## The marks of those who ask or wait, as they stand on the paper: [! or ?, where, its place, their names, the village]. Far off all of a village have one of each kind over its sign.
static func _asks(L: Array, paper: UiChart.Paper, inside: Rect2, zoom: float, shown: Array) -> Array:
	var o := []
	var by := {}
	for q: Dictionary in L:
		var key: String = "%s%d" % [q.w, q.v] if zoom < CLOSE and q.v >= 0 else ""
		if key and by.has(key):
			by[key][3].append(q.who)
			continue
		var at := paper.spot(Vector2(q.x, q.z))
		var title := ""
		if key:
			for v: Dictionary in Village.places: if int(v.i) == q.v:
				at = paper.spot(Vector2(v.x, v.z)) - Vector2(0, 8)
				title = v.name
				for p: Array in shown: if p[0].name == v.name: at = Vector2(p[1].get_center().x, p[1].position.y - 10.0) if zoom <= 1.35 else p[1].get_center()
			if by.has(("?" if q.w == "!" else "!") + str(q.v)):      # both kinds: side by side
				var other: Array = by[("?" if q.w == "!" else "!") + str(q.v)]
				other[1].x -= 11.0
				at.x += 11.0
		else:
			var near := o.filter(func(a: Array) -> bool: return a[0] == q.w and a[4] == "" and a[1].distance_to(at) < 24.0)      # two who stand together
			if near:
				near[0][3].append(q.who)
				continue
		var one := [q.w, at, Rect2(), [q.who], title]
		if key: by[key] = one
		o.append(one)
	for a: Array in o: a[2] = Rect2(a[1] - Vector2(12, 18), Vector2(24, 36))
	return o.filter(func(a: Array) -> bool: return inside.grow(8.0).has_point(a[1]))

## Beyond the paper's edge, or the small map's: a point on a gilded boss with the quest's number, turned to where it lies.
static func beyond(c: Control, at: Vector2, d: Vector2, n: int, ready: bool, k := 1.0) -> void:
	var tip := at + d * 21.0 * k
	var side := d.orthogonal() * 7.0 * k
	c.draw_colored_polygon(PackedVector2Array([tip + d * 3.0 * k, tip - d * 11.0 * k + side * 1.5, tip - d * 11.0 * k - side * 1.5]), Color("2a180c"))
	c.draw_colored_polygon(PackedVector2Array([tip, tip - d * 9.0 * k + side, tip - d * 9.0 * k - side]), Color("eeb23a"))
	UiAreas.boss(c, at, n, ready, k)

## A merchant's door: what he deals in, on a small disc of parchment.
static func shop(c: Control, ware: String, at: Vector2, r: float) -> void:
	c.draw_circle(at, r + 1.6, Color("2a180c"), true, -1.0, true)
	c.draw_circle(at, r, Color("efe0b8"), true, -1.0, true)
	if ware.begins_with("sign_"): UiLook.put(c, ware, at, r * 1.9 / maxf(UiLook.measure(ware).x, UiLook.measure(ware).y))      # a trade that has a sign of its own
	else: UiLook.draw_icon(c, ware, at, r * 1.7)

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
