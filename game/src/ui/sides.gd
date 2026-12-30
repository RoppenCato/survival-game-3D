class_name UiSides
extends Control
## Who is with him and whom he fights, over their heads (Robin, 2026-12-29: "It needs to be easier to see which hirdmen are with you and who you are fighting against"). Two signs, told apart by their shape before their
## colour: his men have a small round shield, painted as his own is and as those on their arms are, in a ring of their yellow that is as long as their health; those who hold him (Melee) have a spearhead of iron and
## red that points down at them, with what is left of them over it, and the one his next blow goes to stands out with his name. Those who wait round him have a small dull point. Nobody else has anything: no thrall, no woman
## at her door. They stand on the glass, so night and smoke take nothing of them, and no two lie on each other. On the small map: his men as yellow rounds, those who hold him as red points.
## Nothing here is a rule of play; all of it follows Raid.men, Fellow.crew and Melee. Called once a frame by UiRaidHud.tick.

const YELLOW := Color("e2b64a")
const RED := Color("b8392c")
const DARK := Color("20130b")
const PALE := Color("f3e6c4")
const FAR := 45.0

static var it: UiSides
static var shown: Array = []      ## what stands now, for the tests: {b, side, r: its place on the glass, mark, text: where his name stands, if it does}

var _at := {}                     ## a body's instance id: {a: how much it stands, up: how far it was lifted over another, name: how much of its name, seen}
var _clock := 0.0

static func start() -> void: shown = []

## Whether this one has a sign here, so that the glass need not say it twice (hud.gd).
static func has(b: Foe) -> bool: return Raid.here != "" and (b.brain is RaidMen or b.brain is Fellow)

static func tick(real: float) -> void:
	if it == null or not is_instance_valid(it):
		if UI.it == null or Raid.here == "" and Fellow.crew.is_empty(): return
		it = UiSides.new()
		it.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		it.mouse_filter = Control.MOUSE_FILTER_IGNORE
		UI.it.hud.add_child(it)
		UI.it.hud.move_child(it, 0)
	it._clock = minf(real, 0.1)
	it.queue_redraw()

## At home and on the road in peace nothing hangs over anybody's head.
static func _wanted() -> bool: return Raid.here != "" or Fellow.crew.any(func(f: Fellow) -> bool: return f.foe != null)

func _draw() -> void:
	shown = []
	if UI.is_open() != "" and UI.is_open() != "bag" or Main.it.view.shows != null or not _wanted():
		_at.clear()
		return
	var h: Hero = Main.it.hero
	var cam: Camera3D = Main.it.cam
	var mark: Variant = Fight.target(1.0) if Melee.holds.size() else null
	var L := []
	if Raid.here != "" and not h.down:
		for m: RaidMen in Raid.men:
			if not m.b.alive or m.mood != "roused" or not m.on_hero(): continue
			var k := "holds" if m.role == "holds" else "ring" if m.role == "ring" else "shoots" if m.b.K.has("shoots") and m.b.st == "wind" else ""
			if k == "" or m.b.td > (FAR if k == "shoots" else 16.0): continue
			L.append([m.b, k, is_same(m.b, mark), 0.0 if k == "holds" else 40.0])
	for f: Fellow in Fellow.crew:
		if is_instance_valid(f.b) and (f.b.alive or f.mood == "down"): L.append([f.b, "ours", false, 10.0])
	for q: Array in L:
		q[3] += q[0].p.distance_to(h.p)
		q.append(cam.global_position.distance_to(q[0].p))
	L.sort_custom(func(a: Array, b: Array) -> bool: return a[3] < b[3])
	var taken: Array[Rect2] = []
	var live := {}
	var names := 0
	for q: Array in L:
		var b: Foe = q[0]
		var id := b.get_instance_id()
		var p: Vector3 = b.position + Vector3(0, 0.75 if not b.alive or b.brain is Fellow and b.brain.mood == "down" else (2.12 if b.K.has("boss") else 2.02) * b.scale.y, 0)
		if q[4] > FAR + 6.0 or cam.is_position_behind(p): continue
		var s := cam.unproject_position(p)
		if not Rect2(Vector2(20, 20), size - Vector2(40, 130)).has_point(s): continue
		var w: Dictionary = _at.get_or_add(id, {"a": 0.0, "up": 0.0, "name": 0.0, "hid": false, "ask": 0.0})
		live[id] = true
		w.ask -= _clock
		if w.ask <= 0.0:      # not each of them every frame
			w.ask = 0.25
			w.hid = _hidden(b, cam)
		var hid: bool = w.hid
		var full := 1.0 - smoothstep(FAR - 8.0, FAR + 6.0, q[4])
		if hid and q[1] != "holds": full *= 0.0 if q[1] != "ours" else 0.45 if b.d > 12.0 else 1.0
		w.a = move_toward(w.a, full, _clock * (14.0 if q[1] == "holds" else 7.0))
		var k := clampf(11.0 / maxf(1.0, q[4]), 0.66, 1.0) * (1.2 if q[1] == "holds" else 1.0)
		var big := Vector2(34, 34) if q[1] == "ours" else Vector2(26, 34) if q[1] == "holds" else Vector2(16, 18)
		var r := Rect2(s - Vector2(big.x / 2.0, big.y) * k, big * k)
		if q[1] == "holds": r = Rect2(s.x - 46.0 * k, r.position.y - 16.0 * k, 92.0 * k, r.size.y + 16.0 * k)      # with what is left of him over it
		# no two on each other: the later one is lifted over the other, and left out if that does not do
		var up := 0.0
		var free := true
		for turn in 3:
			var hit := false
			for t: Rect2 in taken:
				if not t.intersects(Rect2(r.position - Vector2(0, up), r.size)): continue
				hit = true
				up = maxf(up, r.end.y - t.position.y + 2.0)
			if not hit: break
			free = turn < 2
		if not free or up > 74.0: w.a = move_toward(w.a, 0.0, _clock * 10.0)
		w.up = lerpf(w.up, minf(up, 74.0), 1.0 - exp(-12.0 * _clock))
		if w.a <= 0.02: continue
		r.position.y -= up
		taken.append(r)
		s.y -= w.up
		shown.append({"b": b, "side": q[1], "r": r, "mark": q[2]})
		var near: float = s.distance_to(size / 2.0 + Vector2(0, -20))
		var says: bool = names < 2 and (q[2] or q[1] == "ours" and not hid and (near < 90.0 and q[4] < 26.0))
		w.name = move_toward(w.name, 1.0 if says else 0.0, _clock * 6.0)
		if says:
			names += 1
			var wide := UiLook.wide(_name(b), 20, UiLook.bold)
			shown[-1].text = Rect2(s.x - wide / 2.0, r.position.y - 26.0, wide, 26.0)
		match q[1]:
			"ours": _ours(b, s, k, w)
			"holds": _holds(b, s, k, w, q[2])
			_: _point(s - Vector2(0, 0), 0.52 * k, w.a * (0.62 if q[1] == "ring" else 0.95), false)
	for id: int in _at.keys(): if not live.has(id): _at.erase(id)

## Behind a house, from the eye.
func _hidden(b: Foe, cam: Camera3D) -> bool:
	var e := cam.global_position
	return Houses.between(e.x, e.z, b.p.x, b.p.z, b.p.y)

func _name(b: Foe) -> String:
	var n: Variant = b.brain.get("name_")
	return n if n else str(b.K.n)

func _ours(b: Foe, s: Vector2, k: float, w: Dictionary) -> void:
	var c := s - Vector2(0, 17.0 * k)
	var down: bool = b.brain.mood == "down"
	var u := 0.0 if down else clampf(b.hp / b.most, 0.0, 1.0)
	var a: float = w.a
	draw_circle(c, 16.5 * k, Color(DARK, 0.92 * a), true, -1.0, true)
	if u > 0.0: draw_arc(c, 14.2 * k, -PI / 2.0, -PI / 2.0 + TAU * u, 40, Color(YELLOW if u > 0.35 else Color("e8703f"), a), 3.6 * k, true)
	UiLook.picture(self, UiLook.icon(Fellow.board()), c, 25.0 * k, Color(1, 1, 1, a) if not down else Color(0.45, 0.42, 0.40, a))
	if down: for x: float in [-1.0, 1.0]: draw_line(c + Vector2(-8 * x, -8) * k, c + Vector2(8 * x, 8) * k, Color(PALE, a), 3.0 * k, true)
	if w.name > 0.02: UiLook.write(self, _name(b), s - Vector2(0, 41.0 * k), 20, Color(PALE, w.name * a), UiLook.bold, 0.5, 2.6)

func _holds(b: Foe, s: Vector2, k: float, w: Dictionary, mark: bool) -> void:
	var a: float = w.a
	_point(s, (1.0 if mark else 0.82) * k, a, mark)
	var wide := (92.0 if b.K.has("boss") else 66.0) * k
	var r := Rect2(s.x - wide / 2.0, s.y - 46.0 * k, wide, 9.0)
	draw_rect(r.grow(1.6), Color(DARK, 0.92 * a))
	draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(b.hp / b.most, 0.0, 1.0), r.size.y)), Color(RED.lightened(0.12), a))
	if mark: draw_rect(r.grow(2.6), Color(PALE, 0.75 * a), false, 1.4)
	if w.name > 0.02: UiLook.write(self, _name(b), r.position + Vector2(wide / 2.0, -7), 19, Color(PALE, w.name * a), UiLook.bold, 0.5, 2.6)

## The spearhead: its point at s.
func _point(s: Vector2, k: float, a: float, mark: bool) -> void:
	var at := func(L: Array) -> PackedVector2Array: return PackedVector2Array(L.map(func(q: Array) -> Vector2: return s + Vector2(q[0], q[1]) * k))
	var out: PackedVector2Array = at.call([[0, 0], [-11, -20], [-7, -27], [-3, -27], [-3, -34], [3, -34], [3, -27], [7, -27], [11, -20], [0, 0]])
	draw_colored_polygon(at.call([[0, 3], [-14, -20], [-9, -30], [-6, -30], [-6, -37], [6, -37], [6, -30], [9, -30], [14, -20]]), Color(DARK, 0.92 * a))
	draw_colored_polygon(at.call([[0, 0], [-11, -20], [-7, -27], [-3, -27], [-3, -34], [3, -34], [3, -27], [7, -27], [11, -20]]), Color(RED, a))
	draw_colored_polygon(at.call([[0, -2], [0, -26], [6, -26], [9.5, -20]]), Color(RED.darkened(0.28), a))
	draw_polyline(out, Color(PALE, a * (1.0 if mark else 0.55)), 1.8 if mark else 1.2, true)

## On the small map (ui/mini.gd): `spot` gives where something stands from its middle, in pixels; r: how far out it shows.
static func on_map(c: Control, m: Vector2, spot: Callable, r: float) -> void:
	if not _wanted(): return
	for q: RaidMen in Melee.holds + Melee.ring:
		if not is_instance_valid(q.b): continue
		var s: Vector2 = spot.call(Vector2(q.b.p.x, q.b.p.z))
		if s.length() > r: continue
		var k := 1.0 if q.role == "holds" else 0.7
		for g: Array in [[7.4 * k, DARK], [5.0 * k, RED.lightened(0.1)]]: c.draw_colored_polygon(PackedVector2Array([m + s + Vector2(0, g[0]), m + s + Vector2(-g[0] * 0.9, -g[0] * 0.75), m + s + Vector2(g[0] * 0.9, -g[0] * 0.75)]), g[1])
	for f: Fellow in Fellow.crew:
		if not is_instance_valid(f.b): continue
		var s: Vector2 = spot.call(f.here()).limit_length(r)
		c.draw_circle(m + s, 6.0, DARK, true, -1.0, true)
		c.draw_circle(m + s, 4.2, YELLOW if f.mood != "down" else Color("8c7a5a"), true, -1.0, true)
