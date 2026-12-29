class_name RuneUtility
extends RefCounted
## What the runes of utility do (their list, their words and their numbers: Runes.DEF): the Seal's Way (his slide on Q, Hero.tick asks `slide`), the Hare's Leap (once more in the air), the Raven's Cloak (gliding while
## Space is held), the Cat's Hush (`creep`, `hush`) and Ár (`lasts`: how long a meal is at work in him). All of them are there all the time; none of them has a wait.

static var _dash := {}            ## the slide under way, as it was given its body
static var _leapt := false        ## the hare has leapt since he stood last
static var _glide := {}           ## {act, spread}: he hangs under his cloak
static var _wings: Node3D
static var _crept := false

static func start() -> void:
	_dash = {}
	_leapt = false
	_glide = {}
	_wings = null
	_crept = false

## Once a frame, before the hero's own.
static func tick(dt: float) -> void:
	var h: Hero = Main.it.hero
	var I: Hands = Main.it.hands
	if h.ground or h.swim or h.fixed != null: _leapt = false
	if dt <= 0.0: return
	_slides(h, dt)
	if I.jump and not h.ground and not h.swim and h.fixed == null: _leaps(h)
	_glides(h, I, dt)
	var creeps: bool = I.sneak_on and h.speed > 0.4 and Runes.on("catFoot")
	if creeps and not _crept: RuneFx.sound("catFoot", h.p, [])
	_crept = creeps or _crept and I.sneak_on

## Whether he hangs under the raven's cloak.
static func glides() -> bool: return not _glide.is_empty()

# ---------------------------------------------------------------- the Seal's Way

## How many times as fast and as far his slide takes him (Hero.tick, as it begins).
static func slide() -> float: return Runes.num("seal", "k") if Runes.on("seal") else 1.0

static var SLIDES := Body.track([
	[0.00, {"h": [0, -0.52, -0.16], "hr": [-34, -16, 6], "c": [-22, -26, 8], "fL": [0.06, 0.72, 10, -30, 0.10], "fR": [-0.20, 0.10, -40, 20, 0], "R": {"p": [-0.48, 0.62, -0.22], "y": [-0.60, 0.30, -0.70], "x": [0.2, 0.9, 0.2], "e": [-0.8, -0.2, -0.6]}, "L": {"p": [0.40, 0.92, 0.22], "y": [0.3, 0.9, 0.2], "x": [-0.9, 0.2, 0.2], "e": [0.7, -0.5, -0.4]}, "hd": [14, 12]}],
	[0.80, {"h": [0, -0.54, -0.14], "hr": [-36, -18, 6], "c": [-24, -28, 8]}],
	[1.00, {"h": [0, -0.24, 0.0], "hr": [-20, 8, 0], "c": [-14, 16, 0], "fL": [0.13, 0.30, 4, 0, 0], "R": {"p": [-0.36, 0.96, 0.16], "y": [0, 0.4, 0.9]}, "L": {"p": [0.26, 1.02, 0.28]}, "hd": [0, 0]}]])

static func _slides(h: Hero, dt: float) -> void:
	if h.dash.is_empty() or float(h.dash.get("k", 1.0)) <= 1.0:
		_dash = {}
		return
	var u := Vector3(h.dash.x, 0, h.dash.z)
	if not is_same(_dash, h.dash):
		_dash = h.dash
		RuneFx.sound("seal.slide", h.p, [["dash", 1.2, 0.75], ["land", 0.7, 0.8]])
		if not h.dash.hop: h.act("idle", {"track": SLIDES, "dur": Hero.DASH_T + 0.16, "hit": 2.0, "slow": 0.0, "k": 46.0, "kick": true})
	for i in 2: if randf() < dt * 45.0: Bits.cloud(h.p + u * randf_range(-0.2, 0.4), u * 2.0 + Vector3(randf_range(-1, 1), 0.4, randf_range(-1, 1)), 0.7)

# ---------------------------------------------------------------- the Hare's Leap

static func _leaps(h: Hero) -> void:
	if _leapt or not Runes.on("hare") or h.down or h.heavy or h.one.has("blow") or h.is_("root"): return
	if not Fight.tire(Runes.num("hare", "breath")): return
	_leapt = true
	Main.it.hands.jump = false
	var u := _meant(h)
	if u != Vector3.ZERO:
		var fast := maxf(Hero.MOVE.run, Vector2(h.v.x, h.v.z).length())
		h.v.x = u.x * fast
		h.v.z = u.z * fast
	h.v.y = Runes.num("hare", "up")
	h.still = false
	h.jumped = true
	h.air = 0.0
	h._arc = 0.0
	h.lead = -h.lead
	Dust.puff(h.p, Vector3(0, -1.0, 0), 1.1)
	RuneFx.ring(h.p, 0.95, 0.28, 0.0)
	RuneFx.sound("hare", h.p, [["jump", 1.3, 0.8]])

## The way the keys point, or none.
static func _meant(h: Hero) -> Vector3:
	var I: Hands = Main.it.hands
	var fwd := (1.0 if I.k.w or I.auto else 0.0) - (1.0 if I.k.s else 0.0)
	var side := (1.0 if I.k.d else 0.0) - (1.0 if I.k.a else 0.0)
	var eye: float = Main.it.view.yaw
	return (Vector3(sin(eye), 0, cos(eye)) * fwd + Vector3(-cos(eye), 0, sin(eye)) * side).normalized()

# ---------------------------------------------------------------- the Raven's Cloak

static var GLIDES := Body.track([
	[0.0, {"h": [0, 0.0, -0.05], "hr": [0, 46, 0], "c": [0, 52, 0], "fL": [0.10, -0.62, 0, 60, 0.42], "fR": [-0.12, -0.74, 0, 64, 0.34], "R": {"p": [-0.70, 1.34, 0.10], "y": [-0.80, 0.10, -0.55], "x": [0.5, 0.1, -0.8], "e": [-0.4, -0.2, -0.9]}, "L": {"p": [0.70, 1.34, 0.10], "y": [0.8, 0.1, -0.5], "x": [-0.5, 0.1, -0.8], "e": [0.4, -0.2, -0.9]}, "hd": [0, -34]}],
	[0.5, {"h": [0, 0.02, -0.05], "hr": [3, 44, 0], "R": {"p": [-0.70, 1.40, 0.08]}, "L": {"p": [0.70, 1.40, 0.08]}}],
	[1.0, {"h": [0, 0.0, -0.05], "hr": [0, 46, 0], "R": {"p": [-0.70, 1.34, 0.10]}, "L": {"p": [0.70, 1.34, 0.10]}}]])

## Held as he begins to fall, the wind takes the cloak and carries him the way he looks; looking down he goes faster and sinks faster. Let go, struck, or with a blow of his own he falls.
static func _glides(h: Hero, I: Hands, dt: float) -> void:
	if _glide.is_empty():
		if not I.held or not Runes.on("raven") or h.ground or h.swim or h.v.y > 0.6 or h.down or h.heavy or h.fixed != null or not h.one.is_empty() or Fight.rmb: return
		if h.p.y - h.floor_at(h.p.x, h.p.z) < 0.7: return
		_glide = {"act": {}, "spread": 0.15}
		_wings = _raven_wings()
		h.fig.add_child(_wings)
		RuneFx.sound("raven", h.p, [["swish_great", 1.0, 0.7], ["gust", 0.8, 1.2]])
	if not I.held or not Runes.on("raven") or h.ground or h.swim or h.down or h.fixed != null or Fight._want > 0.0 or Fight.rmb or not _glide.act.is_empty() and not is_same(h.one, _glide.act) and not h.one.is_empty(): return _lets_go(h)
	if h.one.is_empty():
		h.act("idle", {"track": GLIDES, "dur": 1.6, "hit": 2.0, "k": 12.0, "kick": true, "glides": true})
		_glide.act = h.one
	if h.one.t > 1.5: h.one.t = 0.1
	_glide.spread = move_toward(_glide.spread, 1.0, dt * 4.5)
	var down := clampf(Main.it.view.pitch - 0.12, 0.0, 0.9)      # how far he looks down
	var a := lerp_angle(atan2(h.v.x, h.v.z) if Vector2(h.v.x, h.v.z).length() > 0.5 else h.yaw, _landward(h.p, Main.it.view.yaw), 1.0 - exp(-3.2 * dt))
	var now := lerpf(Vector2(h.v.x, h.v.z).length(), Runes.num("raven", "fast") + 6.0 * down, 1.0 - exp(-2.0 * dt))
	h.v.x = sin(a) * now
	h.v.z = cos(a) * now
	h.v.y = lerpf(h.v.y, -Runes.num("raven", "sink") - 8.0 * down, 1.0 - exp(-6.0 * dt)) + Hero.MOVE.g * dt
	h.still = false
	_wings.rotation.z = lerpf(_wings.rotation.z, clampf(-angle_difference(h.yaw, a) * 14.0, -0.5, 0.5), 1.0 - exp(-6.0 * dt))
	h.yaw = a
	h.turn_to = a
	h._arc = 0.6
	_wings.scale = Vector3(maxf(0.05, _glide.spread), 1.0, 1.0)

static func _lets_go(h: Hero) -> void:
	if is_instance_valid(_wings): _wings.queue_free()
	_wings = null
	h.turn_to = null
	if is_same(h.one, _glide.act): h.one = {}
	_glide = {}

## The way nearest to the one he means that does not take him out over the open sea: no further out than a swimmer goes (Hero), and without a wall of air there.
static func _landward(p: Vector3, yaw: float) -> float:
	if Cave.inside(): return yaw
	for i in 32:
		var a := yaw + (i + 1) / 2 * 0.2 * (1.0 if i % 2 else -1.0)
		var ok := true
		for far: float in [4.0, 9.0]:
			var q := p + Vector3(sin(a), 0, cos(a)) * far
			if Land.coast(q.x, q.z) < -9.0 and not Frost.far(q.x, q.z):
				ok = false
				break
		if ok: return a
	return yaw + PI

## Two black wings of feathers off his shoulders, x to his left.
static var _wing_mesh: ArrayMesh
static func _raven_wings() -> MeshInstance3D:
	if _wing_mesh == null:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for s: float in [-1.0, 1.0]:
			for i in 9:      # the feathers, from the hand's long ones in to the shoulder's short
				var u := i / 8.0
				var root := Vector3(s * lerpf(1.02, 0.16, u), lerpf(1.42, 1.40, u) + 0.10 * sin(u * PI), lerpf(-0.02, -0.14, u))
				var out := Vector3(s * lerpf(1.0, 0.10, pow(u, 0.7)), lerpf(0.05, -0.10, u), lerpf(-0.72, -1.0, u)).normalized()
				var long := lerpf(1.05, 0.72, u) * (1.0 - 0.10 * (i % 2))
				var side := out.cross(Vector3.UP).normalized() * 0.115
				var tip := root + out * long
				var mid := root + out * long * 0.72
				var sheen := randf_range(0.5, 1.0)
				for q: Array in [[root - side, -1, 0], [mid - side * 1.1, -1, 0.72], [root + side, 1, 0], [root + side, 1, 0], [mid - side * 1.1, -1, 0.72], [mid + side * 1.1, 1, 0.72], [mid - side * 1.1, -1, 0.72], [tip, 0, 1], [mid + side * 1.1, 1, 0.72]]:
					st.set_color(Color(sheen, 0, 0))
					st.set_uv(Vector2(q[1], q[2]))
					st.set_normal(Vector3.UP)
					st.add_vertex(q[0])
			var a := Vector3(s * 0.14, 1.44, -0.10)      # the arm of the wing, over their roots
			var b := Vector3(s * 0.62, 1.60, -0.02)
			var e := Vector3(s * 1.10, 1.44, 0.02)
			for q: Vector3 in [a, b, a + Vector3(0, -0.02, -0.30), b, b + Vector3(0, -0.02, -0.34), a + Vector3(0, -0.02, -0.30), b, e, b + Vector3(0, -0.02, -0.34), e, e + Vector3(0, -0.02, -0.26), b + Vector3(0, -0.02, -0.34)]:
				st.set_color(Color(0.9, 0, 0))
				st.set_uv(Vector2(0.45, 0.5))
				st.set_normal(Vector3.UP)
				st.add_vertex(q)
		_wing_mesh = st.commit()
	var m := MeshInstance3D.new()
	m.mesh = _wing_mesh
	m.material_override = RuneFx.mat("rune_wing", 0)
	return m

# ---------------------------------------------------------------- the Cat's Hush, and Ár

## How fast he creeps (Hero.tick), and how far off it is heard (Beasts).
static func creep(pace: float) -> float: return Runes.num("catFoot", "pace") if Runes.on("catFoot") else pace
static func hush(far: float) -> float: return far * Runes.num("catFoot", "hear") if Runes.on("catFoot") else far

## How long what he eats now is at work in him (Play._eat).
static func lasts(secs: float) -> float: return secs * (Runes.num("ar", "k") if Runes.on("ar") else 1.0)
