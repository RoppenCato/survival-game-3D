class_name RuneCombat
extends RefCounted
## What the runes of combat do (their list, their words and their numbers: Runes.DEF). fight.gd asks here in one line at each of his moves: `heavy` and `breaks` (the Stone-biter), `leapt` (the High Hand),
## `parried` (the Stone Guard), `bashed` (the War-cry), `nails` (the Nail), `fell` (the Raven-feeder); the Archer's Eye looks on by itself. A rune is spent only when it has done something to somebody.
## What it did is seen on whom it was done to: a whirl over the head of one who is stunned, an eye stretched open over one who gives way, a nail over one who is nailed down, and the long shaft through his foot.

static var _held: Array = []      ## those a rune has hold of: {b, what: "stun" | "afraid" | "nail", t: how long yet, all: how long in all, p, yaw}
static var _beads: MultiMeshInstance3D
static var _mark: MeshInstance3D
static var _aimed := 0.0

static func start() -> void:
	_held = []
	_beads = null
	_mark = null
	_aimed = 0.0

## Those near a place whom he may harm; a troll is not moved by a man's runes.
static func _near(at: Vector3, r: float) -> Array[Foe]:
	var l: Array[Foe] = []
	for b: Foe in Beasts.list:
		if not b.alive or b.team or b.wait > 0.0 or b.K.has("tame") or b is Troll or absf(b.p.y - at.y) > 4.0: continue
		if Vector2(b.p.x - at.x, b.p.z - at.z).length() - b.K.r < r: l.append(b)
	return l

static func _hold(b: Foe, what: String, secs: float) -> void:
	_held = _held.filter(func(q: Dictionary) -> bool: return q.b != b or q.what != what)
	_held.append({"b": b, "what": what, "t": secs, "all": secs, "p": b.p, "yaw": b.yaw})
	b.grudge = maxf(b.grudge, 12.0)

## Whether a rune has hold of him so, and for how long yet.
static func holds(b: Foe, what: String) -> float:
	for q: Dictionary in _held: if q.b == b and q.what == what: return q.t
	return 0.0

static func tick(dt: float) -> void:
	for i in range(_held.size() - 1, -1, -1):
		var q: Dictionary = _held[i]
		q.t -= dt
		if not is_instance_valid(q.b) or not q.b.alive or q.t <= 0.0:
			_held.remove_at(i)
			continue
		var b: Foe = q.b
		if q.what != "nail":      # (one nailed by the foot has his arms free, and his shield)
			b.up = 0.0
			b.no_up = maxf(b.no_up, q.t)
		match q.what:
			"stun":      # he sways where he stands, and does nothing
				_still(b, q)
				if b is Troll and not b.st in ["rest", "wind", "strike", "close"]: continue
				b.st = "rest"
				b.t = maxf(b.t, q.t)
				b.a = {}
				b.dazed = maxf(b.dazed, q.t)
				var clk: float = Main.it.sky.time * 7.0 + b.hx
				b._rock_v += Vector2(sin(clk) * 2.0, cos(clk * 0.83) * 3.0) * dt * 6.0
			"afraid":
				if b.k == "deer" or b.st == "rest" and b.t > 0.3: continue
				b.a = {}
				if b.K.has("atk"): b.st = "scared"
				else:
					b.st = "back"
					b.want = atan2(b.p.x - Main.it.hero.p.x, b.p.z - Main.it.hero.p.z)
				b.t = q.t
			"nail":
				_still(b, q)
				b.p = Vector3(q.p.x, b.p.y, q.p.z)
				b.push = Vector3.ZERO
				b.hop = 0.0
				if randf() < dt * 3.0: b._rock_v += Vector2(randf_range(-1.5, 1.5), randf_range(-1.5, 1.5))      # he pulls at it
	_shows_the_way(dt)

static func _still(b: Foe, q: Dictionary) -> void:
	b.v = 0.0
	b.sv = 0.0
	if b.k == "deer": b.yaw = q.yaw

# ---------------------------------------------------------------- the High Hand: a blow out of a leap stuns

## A blow out of a leap has bitten into him (Fight._bite). One such blow stuns all it goes through.
static func leapt(b: Foe, cut: Dictionary) -> void:
	if not b.alive or not cut.has("stuns") and not Runes.ready("height"): return
	if b.st != "rest": b.stagger(0.4)
	if b.st != "rest": return      # a troll too great to feel it
	if not cut.has("stuns"):
		cut.stuns = true
		Runes.spend("height")
		RuneFx.sound("height", b.p, [["thud", 1.4, 0.65]])
		RuneFx.ring(b.p, 1.9, 0.32, 0.15)
	_hold(b, "stun", minf(b.t, 0.75) + Runes.num("height", "secs"))      # any blow out of a leap makes him reel; when he would have stood again he is dazed for as long as the rune says
	Dust.puff(b.p, Vector3.ZERO, 1.1, Bits.under(b.p) == "snow")

# ---------------------------------------------------------------- the Stone-biter: a heavy blow through a raised shield

## His heavy blow begins (Fight._heavy).
static func heavy(cut: Dictionary) -> void:
	if Runes.ready("stoneBiter"): cut.breaks = true

## It comes to one of them, before the harm is done (Fight._bite): a shield in its way is struck aside.
static func breaks(b: Foe, cut: Dictionary, u: Vector3) -> void:
	if not cut.has("breaks") or not b.K.has("block") or not Foes.behind(b, Main.it.hero.p): return
	cut.erase("breaks")
	Runes.spend("stoneBiter")
	b.up = 0.0
	b.no_up = Foes.WAYS.no_guard
	b.push += u * 3.0
	var at := b.p - u * 0.5 + Vector3(0, 1.15, 0)
	Bits.burst("chip", at, 26, 0.35, 1.5, u * 1.6)
	Bits.burst("stone", at, 8, 0.3, 1.1, u * 1.2)
	Edge.clash(at, 1.0)
	Snd.at("shield_break", at, 1.3, 0.85)
	RuneFx.sound("stoneBiter", at, [["rock", 1.2, 0.7]])

# ---------------------------------------------------------------- the Stone Guard: a parry throws the others back

## He has thrown back the blow of `by` (Fight._parried): who else is near is flung off, and the two are alone.
static func parried(by: Foe) -> void:
	if not Runes.ready("stoneGuard"): return
	var h: Hero = Main.it.hero
	var far := Runes.num("stoneGuard", "far")
	var l := _near(h.p, far).filter(func(b: Foe) -> bool: return b != by)
	if not l.any(func(b: Foe) -> bool: return b.awake()): return
	Runes.spend("stoneGuard")
	RuneFx.sound("stoneGuard", h.p, [["thud", 1.4, 0.6], ["block", 1.0, 0.6]])
	RuneFx.ring(h.p, far, 0.42, 0.3)
	RuneFx.quake(h.p, 1.6)
	for b: Foe in l:
		b.push += Vector3(b.p.x - h.p.x, 0, b.p.z - h.p.z).normalized() * (5.0 if b.K.has("boss") else 13.0)
		b.stagger(1.1)
		b.hop = Foe.HOP
		b.hop_up = 0.25

# ---------------------------------------------------------------- the War-cry: a bash or a kick with a roar

## The push has come to its mark or to nothing (Fight._bash_lands); with nobody there to hear it he keeps his breath.
static func bashed() -> void:
	if not Runes.ready("cry"): return
	var h: Hero = Main.it.hero
	var far := Runes.num("cry", "far")
	var l := _near(h.p, far)
	if not l.any(func(b: Foe) -> bool: return b.awake()): return
	Runes.spend("cry")
	Raid.noise(h.p, "shout")
	RuneFx.sound("cry", h.p, [["bigpain", 1.4, 0.75], ["wolf", 0.9, 0.55]])
	RuneFx.ring(h.p, far, 0.55, 1.0)
	for b: Foe in l:
		if b.k == "deer": b.flee(h.p)
		b.one = {}
		_hold(b, "afraid", Runes.num("cry", "secs"))

# ---------------------------------------------------------------- the Nail: a shot or a throw that holds

## An arrow or what he threw has gone into one who lives (Fight._arrow_in, _thrown_in). u: the way it went.
static func nails(b: Foe, u: Vector3) -> void:
	if not b.alive or b is Troll or b.K.has("tame") or not Runes.ready("pin"): return
	Runes.spend("pin")
	var secs := Runes.num("pin", "secs")
	_hold(b, "nail", secs)
	RuneFx.sound("pin.in", b.p, [["stick_wood", 1.3, 0.8], ["thud", 0.8, 1.2]])
	Bits.burst("clod", b.p + Vector3(0, 0.1, 0), 8, 0.3, 0.9)
	# what holds him is seen: a long shaft through him and into the ground behind his heel
	var w := Vector3(u.x, 0, u.z).normalized()
	var m := Fight._thing(Fight.item("arrow").get("model", "arrow"))
	RuneFx.it.add_child(m)
	var from := b.p + Vector3(0, b.K.tall * 0.42, 0) - w * 0.30
	var foot := b.p + w * 0.55
	foot.y = RuneFx.ground(foot.x, foot.z, foot.y)
	var who: WeakRef = weakref(b)      # (the ring may take him away while it stands there)
	RuneFx.add(m, secs, func(n: Node3D, k: float, _dt: float) -> void:
		n.visible = who.get_ref() != null and who.get_ref().alive
		n.global_transform = Fight._shaft(foot, (foot - from).normalized())
		n.global_position = foot - (foot - from).normalized() * (0.75 if k < 0.97 else 0.9)
		n.scale = Vector3.ONE * 1.5)

# ---------------------------------------------------------------- the Raven-feeder: health from the fallen

## Somebody has died by his hand (Fight.killed): a few drops go from the one to the other.
static func fell(b: Foe) -> void:
	if not Runes.on("bloodlust") or b.K.has("tame") or Main.it.hero.down: return
	Fight.heal_to(minf(Play.max_hp(), Fight.hp() + Runes.num("bloodlust", "heal")))
	RuneFx.sound("bloodlust", Main.it.hero.p, [["drip", 2.0, 1.0]])
	for i in 6:
		var s := SphereMesh.new()
		s.radius = 0.045
		s.height = 0.11
		s.radial_segments = 8
		s.rings = 4
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("8e1f1a")
		mat.roughness = 0.35
		var from := b.p + Vector3(randf_range(-0.3, 0.3), randf_range(0.5, 1.0), randf_range(-0.3, 0.3))
		var late := i * 0.05
		RuneFx.add(RuneFx._bare(s, mat), 0.6 + late, func(n: Node3D, k: float, _dt: float) -> void:
			var u := clampf((k * (0.6 + late) - late) / 0.6, 0.0, 1.0)
			n.position = from.lerp(Main.it.hero.p + Vector3(0, 1.15, 0), u * u) + Vector3(0, sin(PI * u) * 0.7, 0)
			n.scale = Vector3.ONE * (1.0 - 0.5 * u))

# ---------------------------------------------------------------- the Archer's Eye: where it will come down

const BEADS := 18

## While he aims: a row of small beads along the way it would go, and a ring where it comes down.
static func _shows_the_way(dt: float) -> void:
	var h: Hero = Main.it.hero
	var k := Fight.hand_kind()
	var on: bool = Runes.on("archer") and h.fixed == null and (Fight.rmb and k == "bow" and Fight.draw > 0.15 and Fight.armed() or Fight.rmb and k == "cross" and Fight.cocked >= 1.0 or Fight.aiming())
	_aimed = move_toward(_aimed, 1.0 if on else 0.0, dt * 7.0)
	if _aimed <= 0.0:
		if _beads:
			_beads.visible = false
			_mark.visible = false
		return
	if _beads == null or not is_instance_valid(_beads):
		var s := SphereMesh.new()
		s.radius = 0.028
		s.height = 0.056
		s.radial_segments = 8
		s.rings = 4
		_beads = _many(BEADS, s, Color(1.0, 0.95, 0.80, 0.9), true)
		_mark = RuneFx._bare(RuneFx.arc(0.80, 1.0, TAU, 28), (_beads.material_override as StandardMaterial3D).duplicate())
		RuneFx.it.add_child(_mark)
	if not on: return
	var way := would_fly(h, k)
	var line: PackedVector3Array = way.line
	_beads.visible = line.size() > 2
	_mark.visible = _beads.visible
	if not _beads.visible: return
	var long := 0.0
	for i in range(1, line.size()): long += line[i].distance_to(line[i - 1])
	var gap := maxf(0.8, long / (BEADS + 1.0))
	var next := maxf(2.2, gap)
	var gone := 0.0
	var n := 0
	for i in range(1, line.size()):
		var l := line[i].distance_to(line[i - 1])
		while next <= gone + l and n < BEADS:
			var at := line[i - 1].lerp(line[i], (next - gone) / maxf(1e-4, l))
			var size := clampf(at.distance_to(Main.it.cam.global_position) * 0.055, 0.5, 2.2) * _aimed
			_beads.multimesh.set_instance_transform(n, Transform3D(Basis.from_scale(Vector3.ONE * size), at))
			n += 1
			next += gap
		gone += l
	for i in range(n, BEADS): _beads.multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))
	var end := line[line.size() - 1]
	var up: Vector3 = way.up
	var side := up.cross(Vector3.FORWARD if absf(up.z) < 0.9 else Vector3.RIGHT).normalized()
	var r := clampf(end.distance_to(Main.it.cam.global_position) * 0.022, 0.12, 0.6)
	_mark.global_transform = Transform3D(Basis(side, up, side.cross(up)).scaled(Vector3.ONE * r), end + up * 0.04)

static func _many(n: int, mesh: Mesh, col: Color, on_top := false) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = n
	var m := MultiMeshInstance3D.new()
	m.multimesh = mm
	var w := StandardMaterial3D.new()
	w.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	w.albedo_color = col
	w.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	w.cull_mode = BaseMaterial3D.CULL_DISABLED
	w.no_depth_test = on_top
	w.render_priority = 9
	m.material_override = w
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.custom_aabb = AABB(Vector3.ONE * -1e4, Vector3.ONE * 2e4)
	RuneFx.it.add_child(m)
	return m

## The way it would go if he let it go now: {line, up: how what it strikes looks}. The same sums as in fight.gd.
static func would_fly(h: Hero, k: String) -> Dictionary:
	var f := Vector3(sin(h.yaw), 0, cos(h.yaw))
	var p := h.p + f * 0.75 + Vector3(-f.z, 0, f.x) * 0.10 + Vector3(0, 1.45, 0)
	var Q: Dictionary = Fight.BOW if k == "bow" else Fight.CROSS if k == "cross" else Fight.THROW.get(k, Fight.BOW)
	var speed: float = Q.speed * ((0.55 + 0.45 * Fight.draw) if k == "bow" else 1.0)
	var sure: float = Q.sure * ((0.4 + 0.6 * Fight.draw) if k == "bow" else 1.0)
	var v := Flight.toward(p, Fight._throw_mark(Q) if Fight.THROW.has(k) else Flight.mark(h), speed, Q.drop, sure)
	var line := PackedVector3Array([p])
	var up := Vector3.UP
	for i in 90:
		var q := p + v * 0.035
		v.y -= Q.drop * 0.035
		var m: Variant = Beasts.met(p, q, 0.05)
		if m:
			line.append(p.lerp(q, m.t))
			up = -v.normalized()
			break
		var s := Flight.hits(p, q)
		if not s.is_empty():
			line.append(s.at)
			up = s.n
			break
		if q.y < Sea.over(q.x, q.z, -1.0) and Land.height(q.x, q.z) < -0.1:
			line.append(q)
			break
		line.append(q)
		p = q
	return {"line": line, "up": up}

# ---------------------------------------------------------------- over their heads

const INK := Color("1d120b")

## Drawn by the HUD over those a rune has hold of. seen(p): where a place of the world is on the glass, or null.
static func draw(c: CanvasItem, seen: Callable) -> void:
	for q: Dictionary in _held:
		if not is_instance_valid(q.b) or q.b.d > 24.0: continue
		var at: Variant = seen.call(q.b.p + Vector3(0, float(q.b.K.get("top", q.b.K.tall)) + 0.62, 0))
		if at == null: continue
		var s := clampf(1.25 - q.b.d * 0.028, 0.72, 1.15) * (1.0 + 0.5 * maxf(0.0, 1.0 - (q.all - q.t) / 0.18))
		{"stun": whirl, "afraid": eye, "nail": nail}[q.what].call(c, at, s, minf(1.0, q.t / 0.25), Main.it.sky.time)

## A painted whirl in an ink line: he does not know up from down.
static func whirl(c: CanvasItem, at: Vector2, s := 1.0, a := 1.0, t := 0.0) -> void:
	var line := PackedVector2Array()
	for i in 34:
		var u := i / 33.0
		line.append(at + Vector2.from_angle(u * TAU * 2.1 + t * 6.0) * (1.0 + 11.0 * u) * s)
	c.draw_polyline(line, Color(INK, a), 6.8 * s, true)
	c.draw_polyline(line, Color(0.94, 0.89, 0.77, a), 3.1 * s, true)

## A ship's nail driven through a plank: he does not get away.
static func nail(c: CanvasItem, at: Vector2, s := 1.0, a := 1.0, _t := 0.0) -> void:
	for q: Array in [[INK, 3.4], [Color(0.94, 0.89, 0.77), 0.0]]:
		var g: float = q[1]
		var col := Color(q[0], a)
		c.draw_colored_polygon(PackedVector2Array([at + Vector2(-2.2 - g * 0.6, -9) * s, at + Vector2(2.2 + g * 0.6, -9) * s, at + Vector2(1.6 + g * 0.6, 7) * s, at + Vector2(0, 13 + g) * s, at + Vector2(-1.6 - g * 0.6, 7) * s]), col)
		c.draw_line(at + Vector2(-6.5 - g * 0.5, -10) * s, at + Vector2(6.5 + g * 0.5, -10) * s, col, (3.4 + g) * s, true)
		c.draw_line(at + Vector2(-10 - g * 0.5, 3.5) * s, at + Vector2(10 + g * 0.5, 3.5) * s, col, (2.6 + g) * s, true)

## An eye stretched open: he is afraid.
static func eye(c: CanvasItem, at: Vector2, s := 1.0, a := 1.0, t := 0.0) -> void:
	var line := PackedVector2Array()
	for i in 25:
		var u := i / 24.0 * TAU
		line.append(at + Vector2(cos(u) * 11.0, sin(u) * 8.2 * (1.0 - 0.25 * absf(cos(u)))) * s)
	c.draw_polyline(line, Color(INK, a), 5.6 * s, true)
	c.draw_colored_polygon(line.slice(0, 24), Color(0.85, 0.83, 0.75, a))
	c.draw_circle(at + Vector2(sin(t * 11.0) * 1.1, 0.4) * s, 3.0 * s, Color(INK, a), true, -1.0, true)
	for q: float in [-0.7, 0.0, 0.7]: c.draw_line(at + Vector2(sin(q) * 10.0, -cos(q) * 10.5) * s, at + Vector2(sin(q) * 14.0, -cos(q) * 14.5) * s, Color(INK, a), 2.4 * s, true)
