class_name RuneGifts
extends RefCounted
## The gifts of the body: what the runes of hand, foot, eye and heart do, always on (the list and the numbers: Runes.DEF). Hush, creep, guard, owed and berries are asked of runes.gd as before;
## here are those that have to see what happens: a blow that lands, a landing, tracks on the ground, what stands behind a wall, where an arrow will fall, the blow that should have felled him.

static var _ran := 9.0           ## seconds since he sprinted
static var _top := 0.0           ## the highest he has been since his feet left the ground
static var fell_by := 0.0        ## and so far below it he is, or was as he landed
static var _hits := {}           ## the Wolf's tooth: {foe's own number: [how many, when]}
static var _still := 0.0
static var _sees := 0.0          ## how much the Raven's sight sees now, 0 to 1
static var _seen := {}           ## {Fig: true} those who have its overlay
static var _seen_mat: ShaderMaterial
static var finds := []           ## what lies hidden near him: [{p, k}], for the HUD
static var _look_t := 0.0
static var _prints: MultiMeshInstance3D
static var _track_t := 0.0
static var _beads: MultiMeshInstance3D
static var _mark: MeshInstance3D
static var _aimed := 0.0
static var _met := {}

static func start() -> void:
	_ran = 9.0
	_hits = {}
	_seen = {}
	_met = {}
	finds = []
	_sees = 0.0
	_prints = null
	_trail = {}
	_beads = null
	_mark = null

static func _on(id: String) -> bool: return Runes.on(id)
static func _step(id: String) -> int: return Runes.step(id)

# ---------------------------------------------------------------- the hand

## A blow of his is about to land on b with dmg: how hard it lands. o: what Foe.hurt was told. held: a shield is in its way.
static func strikes(b: Foe, dmg: float, o: Dictionary) -> float:
	if o.has("rune") or Fight._cut.is_empty(): return dmg      # a rune's own harm, or an arrow
	var h: Hero = Main.it.hero
	var u := Vector3(b.p.x - h.p.x, 0, b.p.z - h.p.z).normalized()
	var boss: bool = RuneMoves._boss(b)
	if _on("running") and _ran < 0.55:
		dmg *= Runes.num("running", "k")
		b.push += u * (2.0 if boss else 6.5)
		if _step("running") > 0: RuneMarks.lay(b, "bleeding", 5.0)
		if _step("running") > 1: b.open = maxf(b.open, 0.8)
		Bits.cloud(h.p, u * 2.0, 0.9)
		RuneFx.sound("running", b.p, [["thud", 0.9, 1.2]])
		Runes.used("running")
	if _on("height"):
		var over := maxf(h.p.y - b.p.y, fell_by if not h.ground or h.one.has("leap") else 0.0)
		if over > 0.55:
			var grown := _step("height")
			dmg *= Runes.num("height", "k") + (minf(1.2, (over - 0.55) * 0.22) if grown > 0 else 0.0)
			var down: bool = not boss and (b.K.r < 0.6 or RuneMarks.has(b, "dazed"))
			var long := 2.4 if grown > 1 and RuneMarks.has(b, "dazed") else 1.3
			if down: RuneMoves.soon(0.0, _thrown_down.bind(b.get_instance_id(), long))
			RuneFx.quake(b.p, 1.2)
			RuneFx.sound("height", b.p, [["thud", 1.2, 0.7]])
			Runes.used("height")
	if _on("tooth"):
		var k := b.get_instance_id()
		var q: Array = _hits.get(k, [0, -9.0])
		q = [q[0] + 1 if Foes.clock - q[1] < 6.0 else 1, Foes.clock]
		if q[0] >= int(Runes.num("tooth", "n_")):
			q[0] = 0
			RuneMarks.lay(b, "bleeding", 13.0 if _step("tooth") > 1 else 8.0)
			Bits.burst("blood", b.p + Vector3(0, b.K.tall * 0.65, 0), 14, 0.1, 1.2, u * 2.0)
			RuneFx.sound("tooth", b.p, [["cut", 1.0, 1.2]])
			Runes.used("tooth")
		if _hits.size() > 40: _hits.clear()
		_hits[k] = q
	return dmg

static func _thrown_down(who: int, long: float) -> void:
	var b := instance_from_id(who) as Foe
	if b == null or not b.alive: return
	b.stagger(long)
	b.open = maxf(b.open, long)
	b.hop = 0.0
	b._rock_v += Vector2(5.0, 0.0)

## A foe has fallen by his hand.
static func fell(b: Foe = null) -> void:
	if not _on("bloodlust"): return
	var more := b != null and _step("bloodlust") > 0 and b.marks.has("bleeding")
	Fight.heal_to(minf(Play.max_hp(), Fight.hp() + Play.max_hp() * Runes.DEF.bloodlust.heal * (2.0 if more else 1.0)))
	if _step("bloodlust") > 1: Play.S.st = minf(Play.max_st(), Play.S.st + 40.0)
	Runes.used("bloodlust")
	Runes.tells("bloodlust", 0.5)

# ---------------------------------------------------------------- the heart

## A blow has landed on him; caught: on his shield.
static func struck(caught := false) -> void:
	if not _on("grudge") or caught and _step("grudge") < 2: return
	for place: String in Runes.MOVES: RuneMoves.fill(place, 2 if _step("grudge") > 0 and not caught else 1)
	Runes.used("grudge")
	Runes.tells("grudge", 1.0)

## Who strikes the Stone guard is thrown back, once it has grown.
static func caught(b: Foe) -> void:
	struck(true)
	if _on("stoneGuard") and _step("stoneGuard") > 1 and is_instance_valid(b) and not RuneMoves._boss(b):
		b.push -= Vector3(sin(b.yaw), 0, cos(b.yaw)) * 6.0
		b.bal_up(30.0)
		Runes.tells("stoneGuard", 0.4)

## He should have fallen of this blow. True: he does not, once a day.
static func unfallen() -> bool:
	if not _on("einherjar") or int(Play.S.blood.get("stood", 0)) == int(Play.S.day.n): return false
	Play.S.blood.stood = int(Play.S.day.n)
	var h: Hero = Main.it.hero
	Fight.heal_to(Play.max_hp() * Runes.num("einherjar", "heal"))
	Play.S.st = Play.max_st()
	Fight.hold(0.16)
	Fight.slow("last")
	RuneFx.quake(h.p, 3.0)
	RuneFx.ring(h.p, 6.5, 0.6, 0.6)
	RuneFx.sound("einherjar", h.p, [["bigpain", 1.0, 0.8], ["parry", 1.0, 0.7], ["thud", 1.4, 0.6]])
	for b: Foe in Beasts.list:
		if not b.alive or b.team or b.d > 6.5 or b.K.has("tame"): continue
		b.push += Vector3(b.p.x - h.p.x, 0, b.p.z - h.p.z).normalized() * (3.0 if RuneMoves._boss(b) else 11.0)
		RuneMarks.lay(b, "afraid", 6.0)
	if _step("einherjar") > 1: for place: String in Runes.MOVES: RuneMoves.fill(place, 99)
	UI.flash("parry")
	Runes.used("einherjar")
	return true

# ---------------------------------------------------------------- the foot

## How much faster (or less slowed) the ground lets him go.
static func pace() -> float:
	if not _on("ull"): return 1.0
	var h: Hero = Main.it.hero
	var k := 1.0
	if h.hill > 0.0: k /= 1.0 - 0.38 * smoothstep(0.85, Hero.STEEP, h.hill)
	elif h.hill < -0.12: k *= 1.0 + 0.42 * smoothstep(0.12, 0.7, -h.hill)
	if _slides(h): k *= 1.24 if _step("ull") > 0 else 1.12
	return k

static func _slides(h: Hero) -> bool: return h.ground and not h.swim and Bits.under(h.p) == "snow"

## His feet have come down; hard: how fast he fell.
static func landed(hard: float) -> void:
	var h: Hero = Main.it.hero
	fell_by = maxf(0.0, _top - h.p.y)
	if not _on("landing") or hard < 7.7 or fell_by < 1.75: return      # a leap on the flat is 1.4 m
	var grown := _step("landing")
	var r := minf(5.5, 1.9 + (fell_by - 1.7) * (0.45 if grown > 1 else 0.25))
	RuneFx.quake(h.p, r)
	RuneFx.ring(h.p, r, 0.35, 0.2)
	RuneFx.sound("landing", h.p, [["thud", 1.5, 0.65], ["rock", 0.6, 0.8]])
	var any := false
	for b in RuneMoves.foes(h.p, r, 1.6):
		any = true
		RuneMoves.hurt(b, Runes.DEF.landing.d * (1.0 + minf(1.5, fell_by * 0.2)), h.p, 1.8, "landing")
		if not b.alive: continue
		b.push += Vector3(b.p.x - h.p.x, 0, b.p.z - h.p.z).normalized() * (2.0 if RuneMoves._boss(b) else 8.0)
		if not RuneMoves._boss(b): b.stagger(0.8)
		if grown > 0: RuneMarks.lay(b, "dazed")
	if any:
		Fight.hold(0.09)
		Fight.nudge("last")
		Runes.used("landing")

# ---------------------------------------------------------------- once a frame

static func tick(dt: float) -> void:
	var h: Hero = Main.it.hero
	_ran = 0.0 if h.speed > Hero.SPRINTS and h.ground and h.one.is_empty() else _ran + dt
	if h.ground or h.swim:
		if h.ground and _top - h.p.y > 0.05 and not h.one.has("leap"): fell_by = maxf(0.0, fell_by - dt * 6.0)
		_top = h.p.y
	else:
		_top = maxf(_top, h.p.y)
		fell_by = maxf(0.0, _top - h.p.y)
	if _on("ull"):
		var hot := _slides(h) and h.speed > 1.0 or absf(h.hill) > 0.3 and h.speed > 1.0
		if hot: Runes.used("ull", h.speed * dt)
		if hot and h.speed > 3.0: Runes.tells("ull", 8.0)
		if _step("ull") > 1 and h.hill < -0.12 and h.speed > Hero.SPRINTS: Play.S.st = minf(Play.max_st(), Play.S.st + 14.0 * dt)
		if h.hill < -0.2 and h.speed > Hero.SPRINTS and randf() < dt * 9.0: Bits.cloud(h.p, -Vector3(h.v.x, 0, h.v.z) * 0.15, 0.45)
	_sight(h, dt)
	_tracks(h, dt)
	_knows(dt)
	_arc_of(h, dt)

# ---------------------------------------------------------------- the eye: through walls

static func _sight(h: Hero, dt: float) -> void:
	var on := _on("sight")
	_still = _still + dt if h.speed < 0.3 and h.ground else 0.0
	var to := 1.0 if on and (_still > 0.9 or _step("sight") > 1 and _sees > 0.0 and h.speed < Hero.RUNS) else 0.0
	var was := _sees
	_sees = move_toward(_sees, to, dt / (0.6 if to > 0.0 else 1.6))
	if was <= 0.0 and _sees <= 0.0:
		finds = []
		return
	if was <= 0.0:
		Runes.used("sight")
		RuneFx.sound("sight", h.p, [["rise", 0.25, 1.6]])
	if _seen_mat == null: _seen_mat = RuneFx.mat("rune_seen", 9)
	_seen_mat.set_shader_parameter("k", _sees)
	_look_t -= dt
	if _look_t > 0.0 and _sees > 0.0: return
	_look_t = 0.4
	var far := Runes.num("sight", "far")
	var now := {}
	if _sees > 0.0:
		for b: Foe in Beasts.list: if b.alive and b.d < far and b.fig != null: now[b.fig] = true
		for s: Folk.Soul in Folk.list: if s.fig != null and Vector2(s.x - h.p.x, s.z - h.p.z).length() < far: now[s.fig] = true
		var arnor: Smith = Main.it.smith
		if arnor and arnor.fig and arnor.fig.global_position.distance_to(h.p) < far: now[arnor.fig] = true
	for f: Variant in _seen.keys():
		if is_instance_valid(f) and not now.has(f): _over(f, null)
		if not now.has(f): _seen.erase(f)
	for f: Fig in now:
		if not _seen.has(f): _over(f, _seen_mat)
		_seen[f] = true
	finds = []
	if _sees <= 0.0: return
	for q: Dictionary in Play.S.get("lying", []):
		if q.has("x") and Vector2(q.x - h.p.x, q.z - h.p.z).length() < far: finds.append({"p": Vector3(q.x, q.y + 0.3, q.z), "k": "thing"})
	for b: Dictionary in Things.chests + Play.pieces("chest"):
		if Vector2(b.x - h.p.x, b.z - h.p.z).length() < far: finds.append({"p": Vector3(b.x, b.y + 0.5, b.z), "k": "chest"})
	for g: Dictionary in Gather.around(h.p.x, h.p.z, far * 0.7):
		if g.get("off", false) or not g.k in ["flint", "stone", "berry", "herb", "mushroom", "root"]: continue
		if finds.size() < 24: finds.append({"p": Vector3(g.x, Land.height(g.x, g.z) + 0.3, g.z), "k": "small"})

static func _over(f: Fig, m: Material) -> void:
	for q: Node in f.find_children("*", "MeshInstance3D", true, false):
		var i := q as MeshInstance3D
		if m == null and i.material_overlay == _seen_mat or m != null and i.material_overlay == null: i.material_overlay = m

## What the sight has found, on the glass: a small ring in ink where each thing lies.
static func draw(c: CanvasItem, seen: Callable) -> void:
	if _sees <= 0.0: return
	for q: Dictionary in finds:
		var at: Variant = seen.call(q.p)
		if at == null: continue
		var r := 9.0 if q.k == "chest" else 6.5 if q.k == "thing" else 3.5
		c.draw_arc(at, r, 0, TAU, 24, Color(RuneMarks.INK, 0.8 * _sees), 4.5, true)
		c.draw_arc(at, r, 0, TAU, 24, Color(UiLook.CREAM, 0.95 * _sees), 2.0, true)

# ---------------------------------------------------------------- beasts it was of use with: the Keen Eye shows one, the Hunter's stride is let go by one

static var _know_t := 0.0
static func _knows(dt: float) -> void:
	_know_t -= dt
	if _know_t > 0.0: return
	_know_t = 0.7
	for id: String in ["keenEye", "hunterStride"]:
		if not _on(id): continue
		var far := Runes.num("keenEye", "far") if id == "keenEye" else 14.0
		for b: Foe in Beasts.list:
			if not b.alive or b.K.has("man") or b.K.has("tame") or b.d > far or id == "hunterStride" and (b.k == "deer" or not Runes.spared(b)): continue
			var k := "%s%d" % [id, b.get_instance_id()]
			if _met.has(k): continue
			_met[k] = 1
			Runes.used(id)
			Runes.tells(id, 3.0)

# ---------------------------------------------------------------- the eye: tracks

const PRINTS := 26

static func _tracks(h: Hero, dt: float) -> void:
	_track_t -= dt
	if _track_t > 0.0: return
	_track_t = 0.25
	var on := _on("tracker") and h.ground and not h.swim and not Cave.inside() and not Arena.here
	if not on:
		if _prints: _prints.visible = false
		return
	if _prints == null or not is_instance_valid(_prints):
		_prints = _many(PRINTS, _hoof(), Color.WHITE)
		_prints.material_override = RuneFx.mat("rune_print", 1)
	var best: Foe = null
	var m := Runes.num("tracker", "far")
	for b: Foe in Beasts.list:
		if not b.alive or b.K.has("man") or b.K.has("tame") or not b.calm(): continue
		if _step("tracker") < 2 and not b.k in ["deer", "boar"]: continue
		var d := Vector2(b.p.x - h.p.x, b.p.z - h.p.z).length()      # (far off, a beast's own count of it stands still)
		if d < m:
			m = d
			best = b
	_prints.visible = best != null
	if best == null: return
	Runes.tells("tracker", 20.0)
	if m < 9.0:
		if not _met.has(best.get_instance_id()):
			_met[best.get_instance_id()] = 1
			Runes.used("tracker")
		_prints.visible = false
		return
	# a trail is laid once, from where he stands to the beast, and lies still as he follows it; another when the beast has gone on, or he has strayed from it
	var me := Vector2(h.p.x, h.p.z)
	var it_ := Vector2(best.p.x, best.p.z)
	if _trail.is_empty() or _trail.b != best.get_instance_id() or it_.distance_to(_trail.to) > 12.0 or absf((me - _trail.from).dot(_trail.side)) > 12.0:
		var w := it_ - me
		_trail = {"b": best.get_instance_id(), "from": me, "to": it_, "long": w.length(), "u": w.normalized(), "side": Vector2(w.y, -w.x).normalized(), "bend": best.hx}
	var u: Vector2 = _trail.u
	var side: Vector2 = _trail.side
	var mm := _prints.multimesh
	var at := int((me - _trail.from).dot(u) / 0.62)
	for i in PRINTS:
		var n := at + 3 + i
		var on_ := n * 0.62
		var q: Vector2 = _trail.from + u * on_ + side * (_winds(on_) + (0.13 if n % 2 else -0.13))
		var y := Land.height(q.x, q.y)
		if y < 0.05 or on_ > _trail.long - 1.0:
			mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))
			continue
		var up := Land.normal(q.x, q.y)
		var f2 := u + side * (_winds(on_ + 0.3) - _winds(on_ - 0.3)) / 0.6
		var f := Vector3(f2.x, 0, f2.y)
		f = (f - up * f.dot(up)).normalized()
		var k := 1.0 - 0.35 * smoothstep(0.6, 1.0, i / float(PRINTS))
		mm.set_instance_transform(i, Transform3D(Basis(f.cross(up) * -k, up, f * k), Vector3(q.x, y + 0.025, q.y)))

static var _trail := {}
## Never straight: a beast wanders.
static func _winds(on_: float) -> float:
	return (sin(on_ * 0.21 + _trail.bend) * 1.5 + sin(on_ * 0.53 + _trail.bend * 2.0) * 0.35) * smoothstep(0.0, 4.0, on_) * smoothstep(0.0, 6.0, _trail.long - on_)

## A cloven foot's mark, two halves, half as large again as a deer's: a pale edge and the ink in it.
static func _hoof() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for wide: float in [1.0, 0.0]:
		st.set_color(Color(0.95, 0.89, 0.72, 0.75) if wide > 0.0 else Color(0.12, 0.075, 0.045, 0.95))
		for s: float in [-1.0, 1.0]:
			var l := [Vector2(0.014, 0.100), Vector2(0.046, 0.055), Vector2(0.058, 0.0), Vector2(0.046, -0.058), Vector2(0.016, -0.072)]
			var mid := Vector2(0.036, 0.004)
			for i in l.size():
				for q: Vector2 in [mid, l[i], l[(i + 1) % l.size()]]:
					q += (q - mid).normalized() * 0.013 * wide if q != mid else Vector2.ZERO
					st.add_vertex(Vector3(q.x * s, 0.0, q.y) * 1.55)
	return st.commit()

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

# ---------------------------------------------------------------- the eye: where it will fall

const BEADS := 18

## While he aims: a row of small beads along the way it would go, and a ring where it comes down.
static func _arc_of(h: Hero, dt: float) -> void:
	var k := Fight.hand_kind()
	var on: bool = _on("archer") and h.fixed == null and (Fight.rmb and k == "bow" and Fight.draw > 0.15 and Fight.armed() or Fight.rmb and k == "cross" and Fight.cocked >= 1.0 or Fight.aiming())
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
	Runes.tells("archer", 4.0)
	if k == "bow" and _step("archer") > 1 and Fight.draw < 1.0: Fight.draw = minf(0.999, Fight.draw + dt * 0.45 / Fight.BOW.draw)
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

## How much of the unsureness of his hand is left (Flight.spread).
static func sway() -> float: return 0.45 if _on("archer") and _step("archer") > 0 else 1.0

## Something has left his hand or his bow.
static func shot() -> void: if _on("archer"): Runes.used("archer")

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
