class_name RuneMarks
extends RefCounted
## The four marks a rune can leave on a foe, and that others bite harder on (docs/runes-rework.md, "marks for the combinations"; which and how is mine, 2026-12-29):
##   dazed      he sways, goes slowly, and his shield does not come up
##   bleeding   he loses blood, and leaves it on the ground
##   afraid     he gives way, his shield sinks, he strikes at nobody
##   burning    he burns (Foe.fire, as with the torch)
## Who lays which and who bites on which stands with the runes (Runes.DEF, lays and bites). Each is seen on his body and as a small painted sign over his head (`draw`, called by the HUD).

const ALL := ["dazed", "bleeding", "afraid", "burning"]
const SECS := {"dazed": 7.0, "bleeding": 8.0, "afraid": 5.0, "burning": 5.0}
const BLEEDS := 3.0             ## health a second

static func has(b: Foe, mark: String) -> bool:
	return b.fire > 0.0 if mark == "burning" else b.marks.get(mark, 0.0) > 0.0

static func lay(b: Foe, mark: String, secs := 0.0) -> void:
	if not is_instance_valid(b) or not b.alive or b.K.has("tame"): return
	if secs <= 0.0: secs = SECS[mark]
	var boss: bool = b.K.has("boss")
	if mark == "burning":
		b.burn(secs)
		return
	var fresh := not has(b, mark)
	b.marks[mark] = maxf(b.marks.get(mark, 0.0), secs * (0.5 if boss else 1.0))
	if fresh: b.marks["new_" + mark] = 0.35
	match mark:
		"afraid":
			b.up = 0.0
			if boss: b.stagger(0.8)
			elif b.K.has("atk"):
				b.st = "scared"
				b.t = b.marks[mark] * 0.75
				b.a = {}
				b.one = {}
			elif b.k == "boar": b.stagger(1.2)
			if b.k == "deer": b.flee(Main.it.hero.p)
		"dazed":
			b.up = 0.0
			b.no_up = maxf(b.no_up, b.marks[mark])
	b.grudge = maxf(b.grudge, 12.0)

static func clear(b: Foe, mark: String) -> void:
	if mark == "burning": b.fire = 0.0
	else: b.marks.erase(mark)

## Once a frame for one who has any (Foe.tick).
static func tick(b: Foe, dt: float) -> void:
	for m: String in b.marks.keys():
		b.marks[m] -= dt
		if b.marks[m] <= 0.0: b.marks.erase(m)
	if not b.alive: return
	if b.marks.has("bleeding"):
		b.hp -= BLEEDS * dt
		if randf() < dt * 5.0:
			var at := b.p + Vector3(randf_range(-0.15, 0.15), b.K.tall * randf_range(0.45, 0.7), randf_range(-0.15, 0.15))
			Bits.burst("blood", at, 2, 0.06, 0.35)
		if b.hp <= 0.0:
			b.by_him = true
			b._die(Vector3(sin(b.yaw), 0, cos(b.yaw)), 0.5)
			return
	if b.marks.has("dazed"):
		b.v = minf(b.v, b.K.get("trot", b.K.run * 0.45) * 0.55)
		b.no_up = maxf(b.no_up, 0.2)
		b.cd = maxf(b.cd, 0.35) if b.st == "close" and randf() < 0.5 else b.cd      # he comes to his blows late
		var t: float = Main.it.sky.time * 3.1 + b.hx
		b._rock_v += Vector2(sin(t) * 1.5, cos(t * 0.83) * 2.3) * dt * 4.0
	if b.marks.has("afraid"): b.no_up = maxf(b.no_up, 0.2)

# ---------------------------------------------------------------- how they are drawn

const INK := Color("1d120b")
const PAINT := {"dazed": Color("f0e3c4"), "bleeding": Color("c0322a"), "afraid": Color("d9d3c0"), "burning": Color("e8862c")}

## Over the heads of those who have any. seen(p): where a place of the world is on the glass, or null.
static func draw(c: CanvasItem, seen: Callable) -> void:
	for b: Foe in Beasts.list:
		if not b.alive or b.d > 24.0 or b.marks.is_empty() and b.fire <= 0.0: continue
		var l := ALL.filter(func(m: String) -> bool: return has(b, m))
		if l.is_empty(): continue
		var at: Variant = seen.call(b.p + Vector3(0, float(b.K.get("top", b.K.tall)) + 0.62, 0))
		if at == null: continue
		var s := clampf(1.25 - b.d * 0.028, 0.72, 1.15)
		for i in l.size():
			var m: String = l[i]
			var left: float = b.fire if m == "burning" else b.marks[m]
			var pop: float = 1.0 + b.marks.get("new_" + m, 0.0) * 1.6
			sign_of(c, m, at + Vector2((i - (l.size() - 1) / 2.0) * 30.0 * s, 0), s * pop, minf(1.0, left / 0.8), Main.it.sky.time)

## One mark's sign, about its middle, some 26 units high: a painted shape in an ink line.
static func sign_of(c: CanvasItem, m: String, at: Vector2, s := 1.0, a := 1.0, t := 0.0) -> void:
	var line := PackedVector2Array()
	var col := Color(PAINT[m], a)
	var ink := Color(INK, a)
	match m:
		"bleeding":      # a drop
			for i in 25:
				var u := i / 24.0 * TAU
				var r := 7.2 * s
				var p := Vector2(sin(u) * r * (0.5 - 0.5 * cos(u * 0.5) ** 6 + 0.5), -cos(u) * r)
				if cos(u) > 0.0: p = Vector2(p.x * (1.0 - cos(u) * 0.92), -cos(u) * r * 1.75)
				line.append(at + p + Vector2(0, 3.0 * s))
			_shape(c, line, col, ink, s)
			c.draw_arc(at + Vector2(0, 4.0 * s), 4.0 * s, 0.35 * PI, 0.8 * PI, 8, Color(1, 0.8, 0.7, 0.75 * a), 1.6 * s)
		"burning":       # a flame
			var f := [Vector2(0, -13), Vector2(2.6, -8), Vector2(6.6, -5), Vector2(8.6, 1), Vector2(7.2, 7), Vector2(3, 10), Vector2(-3, 10), Vector2(-7.4, 7), Vector2(-8.4, 1), Vector2(-5.4, -3), Vector2(-4.4, -7.5), Vector2(-2.2, -5)]
			for i in f.size(): line.append(at + (f[i] + Vector2(sin(t * 9.0 + i) * 0.7, 0)) * s)
			_shape(c, line, col, ink, s)
			var core := PackedVector2Array()
			for q: Vector2 in [Vector2(0.4, -3), Vector2(3.6, 3), Vector2(2.4, 7.4), Vector2(-2.6, 7.4), Vector2(-3.8, 3.4)]: core.append(at + q * s)
			c.draw_colored_polygon(core, Color(1.0, 0.83, 0.42, a))
		"dazed":         # a whirl
			for i in 34:
				var u := i / 33.0
				line.append(at + Vector2.from_angle(u * TAU * 2.1 + t * 4.0) * (1.0 + 10.0 * u) * s)
			c.draw_polyline(line, ink, 6.4 * s, true)
			c.draw_polyline(line, col, 2.9 * s, true)
		"afraid":        # an eye stretched open
			for i in 25:
				var u := i / 24.0 * TAU
				line.append(at + Vector2(cos(u) * 11.0, sin(u) * 8.2 * (1.0 - 0.25 * absf(cos(u)))) * s)
			_shape(c, line, col, ink, s)
			c.draw_circle(at + Vector2(sin(t * 11.0) * 1.1, 0.4) * s, 3.0 * s, ink, true, -1.0, true)
			for q: float in [-0.7, 0.0, 0.7]: c.draw_line(at + Vector2(sin(q) * 10.0, -cos(q) * 10.5) * s, at + Vector2(sin(q) * 14.0, -cos(q) * 14.5) * s, ink, 2.4 * s, true)

static func _shape(c: CanvasItem, l: PackedVector2Array, col: Color, ink: Color, s: float) -> void:
	var round_ := l.duplicate()
	round_.append(l[0])
	c.draw_polyline(round_, ink, 5.6 * s, true)
	c.draw_colored_polygon(l, col)
