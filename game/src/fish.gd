class_name Fish
extends Node3D
## Fishing (Robin, 2026-12-31: "create a great, relaxing, fun way of fishing"; for the flat game: the catching is to be "live in the game", "guiding it in the water somehow"). Everything is seen on the water, on
## the rod and on the line, and heard; there is no gauge. One cast: the left button held draws the rod back, let go it flies to where he looks; a shadow comes, noses, goes, comes again; the float goes
## under, the left button strikes; then he is LED: he swims there, and one sees which way his head points. Left held (or W) draws him in when he comes, A and D lean the rod to the left and right of the
## picture: against his run it turns him. Whoever only holds the button gets him too, later. The line never breaks, the rod never wears, no bait is lost; he is lost only to one who does nothing.
## From the second cast on the same spot he sits down. Any step, the right button or a dash and he is up and free at once. The design: docs/fishing.md; how it stands: docs/state/fishing.md.
## Which fish and when: src/fishes.gd; how they live in the water: src/shoals.gd; how his body does it: src/angler.gd; the bodies and the rod: src/fish_shape.gd.

const DRAW := 2.6            ## metres a second he comes in with his head this way,
const ACROSS := 0.4          ## and lying across
const OUT := 2.0             ## and goes out in a run
const OPEN := 1.4            ## so long the float stays under
const LAND := 2.4            ## so near he is lifted out
const SHORT := 5.5           ## a cast: a short press,
const LONG := 12.5           ## held as long as it helps (WIND),
const HAIR := 3.5            ## and so much further with Gamli's line of horsehair
const WIND := 1.2
const LOST := 6.0            ## so far past the cast, for a second and a half, and he is gone
const TURNS := 0.5           ## so long a lean against him takes to turn him

## How each kind fights: every: seconds between what it does, what: that; runs: how long it goes, how far from straight out; tame: so small (cm) that it does not run yet.
const FIGHT := {
	"light": {"every": [1.6, 2.8], "what": "tug"},
	"tugs": {"every": [0.7, 1.5], "what": "tug"},
	"weight": {"every": [2.2, 3.4], "what": "hang", "tame": 74.0, "runs": [0.9, 1.3], "out": [0.5, 0.9]},
	"rush": {"every": [1.5, 2.5], "what": "run", "runs": [1.0, 1.8], "out": [0.75, 1.25], "then": "hang"},
	"bottom": {"every": [2.0, 3.2], "what": "stuck"},
	"leaps": {"every": [1.7, 2.6], "what": "run", "runs": [1.0, 1.7], "out": [0.6, 1.15], "then": "leap"},
	"zigzag": {"every": [0.7, 1.4], "what": "run", "runs": [0.55, 0.9], "out": [0.95, 1.35]}}

static var it: Fish
static var _st := {}         ## what goes on: s (wind, cast, fly, wait, play, up), t, x, z where the float is, hx, hz where he stands, and what each part needs; empty when he does not fish
static var seat := {}        ## he sits: {kind: "sit" or "edge", yaw, t}; is h.fixed
static var next := {}        ## the next bite is told beforehand (Gamli): {kind, in: seconds, cm}
static var bait := ""        ## what is on the hook beside a shred of meat: "perch" ...
static var last := {}        ## what he had last: {kind, cm, new}
static var _spot := {}       ## how often he has cast from here: {x, z, n, at}
static var _held := {}       ## keys that led the fish and are still down when it is over: they do not send him off
static var _asked := false   ## the button went down before the last act was over
static var _calm := 0.0      ## how long neither mouse nor key has been touched while he waits
static var near := 0.0       ## 0 to 1: the eye stands beside him and a little higher, so that his own back does not hide the float (view.gd)
static var low := 0.0        ## 0 to 1: he sits, and the eye goes down with him
static var glide := 0.0      ## 0 to 1: so far the eye has drifted out over the water (view.gd)
static var _clock := 0.0

const AT := 40               ## points of the line
const ON_ROD := 9            ## of which so many run down the rod to his left hand

var _bob := MeshInstance3D.new()
var _line := MeshInstance3D.new()
var _catch := MeshInstance3D.new()     ## the fish in his hands,
var _lies := MeshInstance3D.new()      ## and the rod beside him meanwhile
var _rod_mat: ShaderMaterial
var _line_mat: ShaderMaterial
var _pts := PackedVector4Array()
var _was := PackedVector3Array()
var _bend := Vector3.ZERO      ## how far the tip is drawn aside, in the rod's own measure
var _bent_v := Vector3.ZERO
var _fresh_line := true
var _bob_v := 0.0
var _bob_y := 0.0

static func start() -> void:
	_st = {}
	seat = {}
	next = {}
	bait = ""
	_spot = {}
	_held = {}
	_asked = false
	glide = 0.0
	near = 0.0
	low = 0.0
	Data._shapes["rod.0"] = FishShape.rod()      # whoever has a rod in his hand has this one
	it = Fish.new()
	it.name = "Fishing"
	Main.it.add_child(it)
	it._make()
	Shoals.start()

func _make() -> void:
	_rod_mat = Data.shader("thing", "", ["GRAIN .25", "INK 1.", "BENDS"])
	_bob.mesh = FishShape.bob()
	_bob.material_override = Main.it.things.mats.held
	_lies.mesh = FishShape.rod()
	_lies.material_override = Main.it.things.mats.held
	_catch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_line.mesh = thread(AT)
	_line_mat = ShaderMaterial.new()
	_line_mat.shader = load("res://shaders/fishline.gdshader")
	_line_mat.render_priority = 3
	_line.material_override = _line_mat
	_line.custom_aabb = AABB(Vector3.ONE * -1e4, Vector3.ONE * 2e4)
	_line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_pts.resize(AT)
	_was.resize(AT)
	for n: Node3D in [_bob, _line, _catch, _lies]:
		add_child(n)
		n.visible = false

## A strip through so many points, for the line (shaders/fishline.gdshader puts them where they are).
static func thread(n: int) -> ArrayMesh:
	var P := PackedVector3Array()
	var U := PackedVector2Array()
	var I := PackedInt32Array()
	for i in n:
		for s: float in [-1.0, 1.0]:
			P.append(Vector3.ZERO)
			U.append(Vector2(i, s))
	for i in n - 1: I.append_array([i * 2, i * 2 + 1, i * 2 + 2, i * 2 + 1, i * 2 + 3, i * 2 + 2])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = P
	a[Mesh.ARRAY_TEX_UV] = U
	a[Mesh.ARRAY_INDEX] = I
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return m

static func _fish_mat(kind: String) -> ShaderMaterial:
	return Data.shader("fish", "cull_disabled, skip_vertex_transform", ["INK .15"] + (["FLAT"] if kind in Shoals.FLAT else ["WAVE 8.5"] if kind == "eel" else []))

# ---------------------------------------------------------------- what others ask

## What goes on, or null.
static func state() -> Variant: return null if _st.is_empty() else _st

## The keys that walk are the rod's now (hero.gd); and one still down when the fish is up sends him nowhere before it has been let go.
static func takes() -> bool: return _st.get("s", "") == "play" or not _held.is_empty()
static func sits() -> bool: return not seat.is_empty()
## He waits at the water: health and breath mend as by a fire (play.gd), if nothing hunts him.
static func rests() -> bool: return _st.get("s", "") in ["wait", "up"] or sits()

## At once free: whatever he fished for is let go, and he stands.
static func stop() -> void:
	if _st and _st.has("one") and _st.one: _let(_st.one)
	_st = {}
	if it:
		for n: Node3D in [it._bob, it._line, it._catch, it._lies]: n.visible = false
		it._rod_mat.set_shader_parameter("bends", Vector3.ZERO)
		it._bend = Vector3.ZERO
		_rod_seen(true)
	_rise()

static func _let(o: Shoals.One) -> void:
	o.held = false
	if o.st == "led":
		o.st = "stand"
		o.home = o.p
		if Main.it.hero: Shoals.scare(o, Vector2(Main.it.hero.p.x, Main.it.hero.p.z))

## The right button: the line comes home (Robin, 2026-10-25: "if you press mouse2 you cancel fishing").
static func drop() -> void:
	if _st:
		Snd.say("fcast", 0.45, 1.3)
		stop()
	elif seat: _rise()

static func _rise() -> void:
	if seat.is_empty(): return
	seat = {}
	var h: Hero = Main.it.hero
	if h.fixed is Dictionary and h.fixed.has("fishes"):
		h.fixed = null
		h.stance = null
		h.drawn = h.p.y

static func _rod_seen(on: bool) -> void:
	var rod: Variant = Main.it.hero.held.get("R")
	if is_instance_valid(rod) and Play.hand_kind() == "rod": rod.visible = on

# ---------------------------------------------------------------- the button

## The left button, down or up; true if it was his rod that heard it.
static func press(on: bool) -> bool:
	if Play.hand_kind() != "rod":
		if _st or seat: stop()
		return false
	var h: Hero = Main.it.hero
	match _st.get("s", ""):
		"":
			if on and _can(h): _wind(h)
		"wind": if not on: _st.go = true
		"wait":
			if on:
				if _st.bite > 0.0: _hook(h)
				elif _st.at - _st.t < 0.30: _st.soon = true      # a breath too early is not too early
		"play":
			_st.pull = on
			if on and _st.mood == "turned" and _st.mt < 0.38 and not _st.has("spurt"): _st.spurt = 0.45      # just as he turns: he comes two metres of himself
		"up":
			if on and _st.t > 0.5 and not _st.has("great"):
				_bag()
				_wind(h)
	return true

static func _can(h: Hero) -> bool:
	return (h.fixed == null or h.fixed is Dictionary and h.fixed.has("fishes")) and not h.swim and not h.down and h.one.is_empty() and not h.heavy and h.dash.is_empty() and h.ground and not Main.it.hands.build and not UI.is_open()

## The rod goes back, and as long as he holds it there the cast grows.
static func _wind(h: Hero) -> void:
	var to: Variant = Frost.hole(h.p, Main.it.view.yaw)
	var hole := to != null
	if not hole and _where(h, SHORT) == null and _where(h, LONG) == null:
		Gamli.sees("dry")
		UI.note("Cut a hole first: an axe will do" if Ice.over() else "There is no water there")
		return
	_st = {"s": "wind", "t": 0.0, "x": 0.0, "z": 0.0, "hx": h.p.x, "hz": h.p.z, "bite": 0.0, "pull": false, "run": 0, "hole": hole, "far": 0.0}
	if hole:
		_st.x = to.x
		_st.z = to.y
	Snd.say("swish", 0.25, 0.7)
	Gamli.sees("wind", _st)

static func far_most() -> float: return LONG + (HAIR if Gudrun.hair() else 0.0)

## Where the float comes down: the way he looks, as far as he drew the rod back, no further than the water he looks at; a little before a fish that is seen there. null: no water.
static func _where(h: Hero, far: float) -> Variant:
	var view: View = Main.it.view
	var yaw := view.yaw
	var at := Vector2.INF
	var c := view.cam.global_position
	var d := -view.cam.global_basis.z
	if d.y < -0.05:      # the middle of the picture lies on the water there
		var s := (Waves.level(h.p.x + sin(yaw) * 6.0, h.p.z + cos(yaw) * 6.0) - c.y) / d.y
		var q := Vector2(c.x + d.x * s, c.z + d.z * s) - Vector2(h.p.x, h.p.z)
		if s > 0.0 and q.dot(Vector2(sin(yaw), cos(yaw))) > 3.0: far = minf(far, maxf(3.6, q.length()))
	for turn: float in [0.0, 0.2, -0.2, 0.45, -0.45, 0.75, -0.75]:
		for r: float in [far, far * 0.85, far * 1.2, far * 0.7, far * 1.45, far * 0.55, far * 1.8]:
			if r < 3.2 or r > far_most() + 1.0: continue
			var x := h.p.x + sin(yaw + turn) * r
			var z := h.p.z + cos(yaw + turn) * r
			if Shoals.wet(x, z, 0.40) and absf(Waves.level(x, z) - h.p.y) < 4.0 and _clear(h, x, z):
				at = Vector2(x, z)
				break
		if at != Vector2.INF: break
	if at == Vector2.INF: return null
	var o := Shoals.nearest(at.x, at.y, 2.2)
	if o:
		var a := o.p + Vector2(sin(o.yaw), cos(o.yaw)) * (0.5 + o.long * 0.6)
		if Shoals.wet(a.x, a.y, 0.4): at = a
	return at

## Nothing stands between him and there: a house on the jetty, the land.
static func _clear(h: Hero, x: float, z: float) -> bool:
	for i in range(1, 6):
		var u := i / 6.0
		if Land.height(lerpf(h.p.x, x, u), lerpf(h.p.z, z, u)) > maxf(h.p.y, 0.0) + 1.4: return false
	return true

# ---------------------------------------------------------------- each frame

static func tick(dt: float) -> void:
	Shoals.tick(dt)
	if dt <= 0.0: return
	if _shown > 0.0 or _st.get("s", "") == "up": _shows(dt)
	_clock += dt
	var h: Hero = Main.it.hero
	var I: Hands = Main.it.hands
	for k: String in _held.keys(): if not I.k.get(k, false): _held.erase(k)
	if _st.is_empty() and seat.is_empty():
		if glide > 0.0: glide = maxf(0.0, glide - dt * 2.5)
		if near > 0.0: near = maxf(0.0, near - dt * 1.4)
		if low > 0.0: low = maxf(0.0, low - dt * 2.5)
		return
	if _st: _st.t += dt
	var s: String = _st.get("s", "")
	# whatever sends him elsewhere sends him at once
	var walks: bool = (I.k.w or I.k.a or I.k.s or I.k.d or I.auto) and not takes()
	var gone: bool = Play.hand_kind() != "rod" or h.down or h.swim or h.want_dash or I.jump or not h.dash.is_empty() or UI.is_open() or not h.one.is_empty() and h.one.name != "fish" or not (h.fixed == null or h.fixed is Dictionary and h.fixed.has("fishes"))
	if s == "play" and I.k.s: gone = true
	if walks and (seat or s in ["fly", "wait", "up"]): gone = true
	if seat and Vector2(h.p.x - seat.p.x, h.p.z - seat.p.z).length() > 1.2: gone = true      # something has set him down elsewhere
	if s != "" and s != "wind" and Vector2(h.p.x - _st.hx, h.p.z - _st.hz).length() > 1.2: gone = true
	if gone:
		if s == "up": _bag()
		stop()
		return
	var o := {"seat": seat.get("kind", ""), "t": _clock}
	var what := "wait"
	match s:
		"wind": what = _winds(dt, h, o)
		"cast": what = _casts(h, o)
		"fly": what = _flies(dt, h, o)
		"wait": what = _waits(dt, h, o)
		"play": what = _plays(dt, h, o)
		"up": what = _holds(dt, h, o)
	if _st.is_empty() and seat.is_empty(): return
	if seat and _st: o.turn = angle_difference(h.yaw, atan2(_st.x - h.p.x, _st.z - h.p.z))
	var q := Angler.at(what, o)
	h.stance = q.pose
	h.reach = {"R": q.R, "L": q.L}
	if seat: _sit(dt, h)
	it._draws(dt, h)
	_eye(dt, I)

static var _shown := 0.0      ## 0 to 1: so far what hides the fish he holds up has given way

## While he holds one up the reeds and bushes between the eye and it give way (shaders/thing.gdshaderinc, uShow), and close again after.
static func _shows(dt: float) -> void:
	var up: bool = _st.get("s", "") == "up"
	_shown = minf(1.0, _shown + dt * 3.2) if up else maxf(0.0, _shown - dt * 1.8)
	var at: Vector3 = Main.it.hero.p
	RenderingServer.global_shader_parameter_set("uShow", Vector4(at.x, at.z, maxf(0.3, _st.long * 0.5) if up else _half, _shown))
	if up: _half = maxf(0.3, _st.long * 0.5)

static var _half := 0.3

# ---------------------------------------------------------------- the cast

static func _winds(dt: float, h: Hero, o: Dictionary) -> String:
	_st.far = minf(1.0, _st.far + dt / WIND)
	var yaw: float = Main.it.view.yaw if not _st.hole else atan2(_st.x - h.p.x, _st.z - h.p.z)
	_face(dt, h, yaw, 14.0)
	o.u = clampf(_st.t / 0.22, 0.0, 1.0)
	if _st.hole:
		if _st.t > 0.12: _fling(h)
		return "wait"
	if _st.has("go") and _st.t > 0.24 or _st.t > 6.0: _fling(h)
	return "wind"

static func _fling(h: Hero) -> void:
	var k := smoothstep(0.12, 1.0, _st.far)
	var to: Variant = Vector2(_st.x, _st.z) if _st.hole else _where(h, lerpf(SHORT, far_most(), k))
	if to == null:
		UI.note("There is no water there")
		stop()
		return
	_st.merge({"s": "cast", "t": 0.0, "x": to.x, "z": to.y, "hx": h.p.x, "hz": h.p.z}, true)
	bait = ""
	Gamli.sees("cast", _st)
	Snd.say("fcast", 1.2, randf_range(0.94, 1.06) - 0.06 * k)

static func _casts(h: Hero, _o: Dictionary) -> String:
	_face(1.0 / 60.0, h, atan2(_st.x - h.p.x, _st.z - h.p.z), 20.0)
	if _st.t > (0.02 if _st.hole else 0.13):
		_st.s = "fly"
		_st.t = 0.0
		_st.from = tip()
		var d := Vector2(_st.x - h.p.x, _st.z - h.p.z).length()
		_st.dur = 0.25 if _st.hole else 0.34 + d * 0.036
		_st.high = 0.0 if _st.hole else 0.5 + d * 0.13
	return "wait" if _st.hole else "fling"

static func _path(u: float) -> Vector3:
	var y := Waves.level(_st.x, _st.z)
	return (_st.from as Vector3).lerp(Vector3(_st.x, y, _st.z), 1.0 - pow(1.0 - u, 1.25)) + Vector3(0, 4.0 * _st.high * u * (1.0 - u), 0)

static func _flies(_dt: float, h: Hero, _o: Dictionary) -> String:
	var u := minf(1.0, _st.t / _st.dur)
	it._bob.global_position = _path(u)
	if u >= 1.0:
		var far := Vector2(_st.x - h.p.x, _st.z - h.p.z).length()
		var y := Waves.level(_st.x, _st.z)
		_st.merge({"s": "wait", "t": 0.0, "far": far, "leg": 0}, true)
		_wait_for(false)
		_reminds(1, [["Left mouse", "when the float goes under"]])
		Gamli.sees("wait", _st)
		Snd.at("plop", Vector3(_st.x, y, _st.z), 1.0 + far * 0.04, randf_range(0.82, 1.22))
		Bits.it.ring(_st.x, _st.z, randf_range(0.6, 0.85), 0.9, 1.6)
		if not _st.hole:
			Bits.it.ring(_st.x, _st.z, 0.35, 0.8, 0.9)
			Bits.burst("drop", Vector3(_st.x, y, _st.z), 6, 0.0, 0.5)
		it._bob_v = -1.2
		var at := Vector2(h.p.x, h.p.z)
		if _spot and at.distance_to(Vector2(_spot.x, _spot.z)) < 1.8 and _clock - _spot.at < 90.0: _spot.n += 1
		else: _spot = {"x": h.p.x, "z": h.p.z, "n": 1}
		_spot.at = _clock
	return "fling" if _st.t < 0.18 or _st.s == "fly" and u < 0.6 else "wait"

# ---------------------------------------------------------------- the wait

## Who takes it, and when: one that is seen near the float, else one that comes up out of the deep.
static func _wait_for(again: bool) -> void:
	var h: Hero = Main.it.hero
	var t: float = Play.S.day.t
	var secs := randf_range(4.0, 8.5) if Fishes.good(t) else randf_range(5.0, 12.0)
	if Feats.won("fish"): secs *= 0.5
	if again: secs = randf_range(2.0, 4.6)
	var one: Variant = _st.get("one")
	if one == null:
		var kind: String = next.get("kind", "")
		if next.has("in"): secs = next["in"]
		var W := Fishes.who(Fishes.water(_st.x, _st.z, _st.hole), t, Sky3.season, Sky3.now.get("rain", 0.0), Sky3.now.get("wind", 1.0), bait, Fishes.near_name(_st.x, _st.z))
		if next.has("one"): one = next.one
		elif kind == "": one = Shoals.nearest(_st.x, _st.z, 6.0, W) if not _st.hole and not bait else null
		if one == null:
			if kind == "": kind = Fishes.pick(W)
			if not _st.hole:
				var a := atan2(_st.x - h.p.x, _st.z - h.p.z) + randf_range(-1.5, 1.5)
				var at := Vector2(_st.x, _st.z)
				for r: float in [3.6, 2.6, 1.8, 1.0]:
					var q := at + Vector2(sin(a), cos(a)) * r
					if Shoals.wet(q.x, q.y, 0.35):
						at = q
						break
				one = Shoals.put(kind, at, next.get("cm", Fishes.size(kind)))
				one.yaw = atan2(_st.x - at.x, _st.z - at.y) + randf_range(-0.6, 0.6)
			else: _st.under = {"kind": kind, "cm": next.get("cm", Fishes.size(kind))}
		elif next.has("cm") and not next.has("one"): one.cm = next.cm
		if next.has("great"): _st.great = true
		next = {}
	elif one.goes: one.goes = false
	_st.one = one
	if one:
		one.st = "led"
		one.lead = null
		one.turns = 4.0
		_st.under = {"kind": one.kind, "cm": one.cm}
	_st.t = 0.0
	_st.at = secs
	_st.bite = 0.0
	_st.nod = 0.0
	_st.leg = 0
	_st.legs = clampi(int(secs / 1.9), 1, 4)
	_st.leg_at = 0.0
	_st.erase("soon")

static func _waits(dt: float, h: Hero, _o: Dictionary) -> String:
	var one: Shoals.One = _st.get("one")
	var at := Vector2(_st.x, _st.z)
	_face(dt, h, atan2(_st.x - h.p.x, _st.z - h.p.z), 4.0)
	if _spot.n >= 2 and seat.is_empty() and _st.t > 0.45 and _st.bite <= 0.0 and h.wet < 0.12 and h.fixed == null and h.on == null and absf(h.hill) < 0.8: _sit_down(h)
	if _st.bite > 0.0:
		_st.bite -= dt
		if one:      # off with it
			one.to = at + _st.off * 3.0
			one.fast = 1.1
			_st.x += _st.off.x * dt * 0.35
			_st.z += _st.off.y * dt * 0.35
		if _st.bite <= 0.0:
			_wait_for(true)      # the same one, soon again
			Gamli.sees("missed", _st)
			Bits.it.ring(_st.x, _st.z, 0.45, 0.8, 1.2)
			Snd.at("plop", Vector3(_st.x, Waves.level(_st.x, _st.z), _st.z), 0.6, 1.35)
		return "wait"
	var left: float = _st.at - _st.t
	_st.nod = maxf(0.0, _st.nod - dt)
	# he comes, turns, noses, goes, comes again
	if _st.t > _st.leg_at and left > 1.0:
		_st.leg += 1
		_st.leg_at = _st.t + clampf(_st.at / (_st.legs * 2.0), 0.7, 2.2) * randf_range(0.8, 1.2)
		if one:
			var a := randf() * TAU
			if _st.leg % 2 == 1:      # in, to just before it
				one.to = at - (at - one.p).normalized() * (0.16 + one.long * 0.5)
				one.fast = randf_range(0.55, 0.95)
				if one.kind not in Shoals.FLAT: one.deep_to = clampf(randf_range(0.16, 0.34), 0.1, one.ground * 0.6)
			else:
				one.to = at + Vector2.from_angle(a) * randf_range(0.9, 1.7)
				if not Shoals.wet(one.to.x, one.to.y, 0.3): one.to = at
				one.fast = randf_range(0.35, 0.7)
	var there: bool = one == null or one.p.distance_to(at) < 0.40 + one.long * 0.5
	if there and _st.nod <= 0.0 and left > 0.55 and _st.leg % 2 == 1 and _st.get("nosed") != _st.leg and _st.t > 1.0:      # a small nod
		_st.nosed = _st.leg
		_st.nod = 0.26
		Gamli.sees("nod", _st)
		it._bob_v -= randf_range(0.35, 0.55)
		Bits.it.ring(_st.x, _st.z, 0.32, 0.8, 0.9)
		Snd.at("drip", Vector3(_st.x, 0, _st.z), 0.75, randf_range(0.9, 1.15))
	if left < 1.0 and one:      # now he means it
		one.to = at
		one.fast = 1.7
	if left <= 0.0:
		if one and one.p.distance_to(at) > 0.9 + one.long * 0.5 and left > -1.2: return "wait"      # not before he is there
		_st.bite = OPEN
		var a: float = (at - (one.p if one else at - Vector2(sin(h.yaw), cos(h.yaw)))).angle() + randf_range(-0.7, 0.7)
		_st.off = Vector2.from_angle(a)
		it._bob_v = -3.0
		Snd.at("floatunder", Vector3(_st.x, Waves.level(_st.x, _st.z), _st.z), 1.8, clampf(1.18 - float(_st.under.cm) / 260.0, 0.7, 1.12))
		Bits.it.ring(_st.x, _st.z, 0.75, 0.9, 1.7)
		Bits.it.ring(_st.x, _st.z, 0.40, 0.9, 1.0)
		Gamli.sees("bite", _st)
		if _st.has("soon"): _hook(h)
	return "wait"

# ---------------------------------------------------------------- the fight

static func _hook(h: Hero) -> void:
	var one: Shoals.One = _st.get("one")
	var K := Fishes.one(_st.under.kind)
	FishShape.ahead(_st.under.kind)
	var p := one.p if one else Vector2(_st.x, _st.z)
	var d := 7.0 if _st.hole else p.distance_to(Vector2(h.p.x, h.p.z))
	_st.merge({"s": "play", "t": 0.0, "bite": 0.0, "pull": true, "p": p, "yaw": one.yaw if one else h.yaw, "d": d, "d0": maxf(d, _st.far), "mood": "comes", "mt": 0.0, "mood_for": randf_range(0.8, 1.3), "turned": 0.0, "runs": 0,
		"lean": 0.0, "load": 0.8, "reel": 0.0, "gone": 0.0, "K": K, "F": FIGHT[K.fight], "way": 1.0 if randf() < 0.5 else -1.0, "clack": 0.0, "strike": 0.24, "heavy": float(K.heavy) * _by_size(K, _st.under.cm), "air": 0.0, "v": 0.0, "hum": 0.0}, true)
	if K.fight == "bottom": _mood("stuck")
	if _st.has("great"): _st.merge(Gudrun.FIGHT, true)
	if one:
		one.held = true
		one.turns = 6.0
	Snd.at("bite", Vector3(p.x, 0, p.y), 1.2)
	Snd.at("splash", Vector3(p.x, 0, p.y), 0.55 + float(_st.under.cm) / 160.0, randf_range(0.95, 1.2))
	if not _st.hole: Bits.splash(p.x, p.y, 0.45 + float(_st.under.cm) / 120.0)
	Play.did("hooked:" + str(_st.under.kind))
	_reminds(2, [["Left mouse", "draws him in"], ["A + D", "lean the rod against his run"]])

## The bare keys, once: at his first wait and with his first fish on (CLAUDE.md, "Guidance is subtle otherwise").
static func _reminds(n: int, keys: Array) -> void:
	if int(Play.S.fishing.get("keys", 0)) >= n: return
	Play.S.fishing.keys = n
	UI.keys(keys, 13)

## A great one comes slower than a small one of its kind.
static func _by_size(K: Dictionary, cm: float) -> float: return lerpf(1.12, 0.74, clampf((cm - float(K.cm[0])) / (float(K.cm[1]) - float(K.cm[0])), 0.0, 1.0))

static func _mood(m: String) -> void:
	var F: Dictionary = _st.F
	_st.mood = m
	_st.mt = 0.0
	_st.erase("spurt")
	var tired := maxf(0.45, 1.0 - (0.05 if _st.has("great") else 0.14) * _st.runs) if _st.get("idle", 0.0) < 6.0 else 1.2
	match m:
		"comes": _st.mood_for = randf_range(F.every[0], F.every[1]) * (1.0 + 0.18 * _st.runs)
		"turned": _st.mood_for = randf_range(1.1, 1.8)
		"tug": _st.mood_for = randf_range(0.26, 0.42)
		"hang": _st.mood_for = randf_range(0.7, 1.2) * tired
		"stuck": _st.mood_for = randf_range(0.75, 1.1) * tired
		"leap":
			_st.mood_for = 0.85
			_st.air = 0.0
		"run":
			_st.mood_for = randf_range(F.runs[0], F.runs[1]) * tired
			_st.way = -_st.way if randf() < 0.75 else _st.way
			_st.away = _st.way * randf_range(F.out[0], F.out[1])
			_st.turned = 0.0
			_st.runs += 1
			Gamli.sees("run", _st)

static func _plays(dt: float, h: Hero, o: Dictionary) -> String:
	var I: Hands = Main.it.hands
	var one: Shoals.One = _st.get("one")
	var me := Vector2(h.p.x, h.p.z)
	var pull: bool = _st.pull or I.k.w
	var K: Dictionary = _st.K
	var F: Dictionary = _st.F
	var eye: float = Main.it.view.yaw
	var right := Vector2(-cos(eye), sin(eye))      # to the right of the picture
	_st.strike -= dt
	_st.lean = lerpf(_st.lean, (1.0 if I.k.d else 0.0) - (1.0 if I.k.a else 0.0), 1.0 - exp(-14.0 * dt))
	var p: Vector2 = _st.p
	var from := (p - me) if not _st.hole else Vector2(_st.x, _st.z) - me
	var away := from.normalized() if from.length() > 0.1 else Vector2(sin(h.yaw), cos(h.yaw))
	_st.mt += dt
	if pull: _st.idle = 0.0
	else: _st.idle = _st.get("idle", 0.0) + dt
	# ---- what he does
	if F.what == "run" and _st.d < 4.4 and _st.mood in ["comes", "turned"] and (_st.runs < Gudrun.RUNS if _st.has("great") else not _st.has("saw")):      # he sees who holds the line, and goes once more; she does it until she has no more in her
		_st.saw = true
		_mood("run")
	if _st.mt > _st.mood_for:
		match _st.mood:
			"comes":
				var w: String = F.what
				if F.has("tame") and _st.under.cm > F.tame and randf() < 0.5: w = "run"
				if w == "run" and _st.runs >= (9 if _st.has("great") else 5 if K.fight == "zigzag" else 4) and _st.idle < 6.0: w = "tug"      # tired: but not of one who does nothing
				_mood(w)
			"run": _mood("leap" if _st.has("great") and _st.runs in [3, 6] else F.then if F.has("then") and randf() < 0.75 else "comes")
			_: _mood("comes")
		if _st.mood in ["run", "tug", "hang"]:
			var big: float = clampf(_st.under.cm / 90.0, 0.25, 1.2)
			if not _st.hole and _st.mood != "hang":
				Bits.splash(p.x, p.y, 0.30 + 0.45 * big)
				Snd.at("splash", Vector3(p.x, 0, p.y), 0.25 + 0.6 * big, randf_range(0.95, 1.25))
	var m: String = _st.mood
	_st.run = 1 if m == "run" else 0
	# ---- the rod against his run turns his head
	var head := Vector2(sin(_st.yaw), cos(_st.yaw))
	var side := head.dot(right)      # over nought: he swims to the right of the picture
	var lean: float = _st.lean
	if m == "run":
		var against: bool = absf(lean) > 0.35 and (absf(side) < 0.28 or lean * side < 0.0)
		_st.against = against
		_st.turned = minf(1.0, _st.turned + dt / _st.get("stiff", TURNS) * absf(lean)) if against else maxf(0.0, _st.turned - dt * 0.5)
		if _st.turned >= 1.0:
			_mood("turned")
			m = "turned"
			if not _st.hole:
				Bits.splash(p.x, p.y, 0.4)
				Bits.it.ring(p.x, p.y, 0.8, 0.9, 1.3)
			Snd.at("splash", Vector3(p.x, 0, p.y), 0.5, 1.15)
			Play.did("turned:fish")
			Gamli.sees("turned", _st)
	# ---- where his head goes, and he
	var in_ := atan2(-away.x, -away.y)
	var out := atan2(away.x, away.y)
	var want := in_ + 0.35 * sin(_st.t * 2.1 + _st.d0)
	var turns := 3.6
	var v := Vector2.ZERO
	var draws := 0.0
	var load_ := 0.25
	match m:
		"run":
			want = out + _st.away
			turns = 7.0
			var k := lerpf(1.0, 0.45, _st.turned)
			v = head * OUT * k * smoothstep(0.0, 0.18, _st.mt)
			load_ = 0.95
			if _st.hole: _st.d += OUT * 0.5 * k * dt
		"tug":
			want = in_ + _st.way * 1.7
			turns = 11.0
			v = Vector2(sin(want), cos(want)) * 0.7
			if _st.d > _st.d0 + 2.0: v -= away * 0.5
			load_ = 0.75
		"hang":
			want = out + _st.way * 1.35
			turns = 5.0
			draws = 0.30
			load_ = 1.0 if pull else 0.6
		"stuck":
			want = out + _st.way * 0.8
			turns = 5.0
			load_ = 1.0 if pull else 0.35
			if not pull: _st.mt = maxf(0.0, _st.mt - dt * 1.4)      # only a long, even pull lifts him
		"leap":
			want = out + _st.way * 1.5
			load_ = 0.15
			_st.air += dt
			v = Vector2(sin(want), cos(want)) * 1.6
			draws = 0.0
		"turned":
			turns = 8.0
			draws = 1.12
			load_ = 0.62 if pull else 0.3
		_:
			draws = lerpf(ACROSS / DRAW, 1.0, smoothstep(-0.1, 0.75, head.dot(-away)))
			load_ = 0.58 if pull else 0.2
	_st.yaw = lerp_angle(_st.yaw, want, 1.0 - exp(-turns * dt))
	if pull: v += -away * DRAW * draws * _st.heavy
	elif m in ["comes", "turned", "hang"] and (_st.d < _st.d0 + 2.0 or F.what == "run" and _st.idle > 6.0): v += away * 0.45      # let be, he drifts out again
	if _st.get("spurt", 0.0) > 0.0:
		_st.spurt -= dt
		v += -away * 2.0 / 0.45 * (1.0 if pull else 0.4)
	_st.load = lerpf(_st.load, load_, 1.0 - exp(-9.0 * dt))
	_st.v = v.length()
	if _st.hole:
		_st.d += v.dot(away) * dt
		p = Vector2(_st.x, _st.z)
	else:
		var to := p + v * dt
		if Shoals.wet(to.x, to.y, 0.22): p = to
		elif v.dot(away) < 0.0 and me.distance_to(p) < 9.0:
			if _st.has("great") and _st.runs < Gudrun.RUNS: _mood("run")      # she feels the bottom under her, and goes
			else: _st.d = 0.0      # he is drawn up on the shallows
		else:      # along the shore instead
			var a: Vector2 = Vector2(-away.y, away.x) * _st.way
			if Shoals.wet(p.x + a.x * dt, p.y + a.y * dt, 0.2): p += a * v.length() * 0.6 * dt
			else: _st.way = -_st.way
			if m == "run": _st.away = -_st.away
		if _st.d > 0.0: _st.d = p.distance_to(me)
		_st.x = p.x
		_st.z = p.y
	_st.p = p
	_st.reel += maxf(0.0, -v.dot(away)) * dt
	# ---- the body in the water
	if one:
		var was := one.yaw
		one.p = p
		one.yaw = _st.yaw
		one.bend = lerpf(one.bend, clampf(angle_difference(was, _st.yaw) / maxf(dt, 1e-3) * 0.12, -0.6, 0.6), 1.0 - exp(-10.0 * dt))
		one.v = maxf(_st.v, 2.4 if m in ["run", "tug"] else 1.4 if m == "hang" else 0.5)
		one.wake = lerpf(one.wake, 1.0 if m == "run" else 0.8 if m in ["tug", "turned"] else 0.5 if pull else 0.25, 1.0 - exp(-6.0 * dt))
		one.flash = maxf(one.flash * exp(-3.4 * dt), smoothstep(1.4, 4.5, absf(angle_difference(was, _st.yaw)) / maxf(dt, 1e-3)))      # his flank, as he turns
		one.deep_to = -0.55 * sin(PI * clampf(_st.air / 0.7, 0.0, 1.0)) if m == "leap" else minf(one.ground - 0.05, 0.75) if m == "stuck" else 0.42 if m == "hang" else 0.16 + one.long * 0.05
		if m == "leap": one.deep = one.deep_to
		one.dark = 1.0
	if m == "leap" and _st.air - dt <= 0.0 or m == "leap" and _st.air >= 0.7 and _st.air - dt < 0.7:
		Bits.splash(p.x, p.y, 1.0)
		Snd.at("splash", Vector3(p.x, 0, p.y), 1.0, 0.95)
	if randf() < dt * (8.0 if m in ["run", "tug"] else 2.6) and not (m == "stuck"): Bits.it.ring(_st.x, _st.z, 0.35 + 0.3 * randf(), 0.7, 1.0)
	# ---- his arms and his back
	var a_ := atan2(from.x, from.y)
	_face(dt, h, a_, 5.0)
	var lw := right * lean
	var own := Vector2(lw.x * cos(h.yaw) - lw.y * sin(h.yaw), lw.x * sin(h.yaw) + lw.y * cos(h.yaw))
	o.merge({"pull": 1.0 if pull else 0.0, "load": _st.load, "lean": own, "reel": _st.reel})
	h.look = Vector3(_st.x, 0.0, _st.z)
	_sounds(dt, pull, m)
	# ---- lost, or landed
	_st.gone = _st.gone + dt if _st.d > _st.d0 + LOST * (1.6 if _st.has("great") else 1.0) else 0.0
	if _st.gone > 1.5:
		Snd.at("splash", Vector3(_st.x, 0, _st.z), 0.8, 0.9)
		UI.note("She got away" if _st.get("kind") == "pike" else "He got away")      # the pike is "she" everywhere (studios/lore/fishing.md)
		Play.did("lost:fish")
		Gamli.sees("lost", _st)
		_after()
		stop_line()
		return "wait"
	if _st.d < LAND and _st.has("great") and _st.runs < Gudrun.RUNS and _st.mood != "run": _mood("run")
	elif _st.d < LAND and not (_st.has("great") and _st.runs < Gudrun.RUNS): _land(Vector3(_st.x, Waves.level(_st.x, _st.z), _st.z))
	return "strike" if _st.get("strike", 0.0) > 0.0 else "play"

static func _sounds(dt: float, pull: bool, m: String) -> void:
	_st.clack -= dt * (1.0 if pull and m in ["comes", "turned"] else 0.0)
	if _st.clack < 0.0:
		_st.clack = 0.44
		Snd.say("reel", 0.55, randf_range(0.92, 1.08))
	_st.hum = lerpf(_st.hum, smoothstep(0.55, 1.0, _st.load) * (1.0 if m in ["run", "hang", "stuck"] else 0.35), 1.0 - exp(-8.0 * dt))
	Snd.bed("linehum", _st.hum * 0.5)

## The keys that led him are still down.
static func _after() -> void:
	var I: Hands = Main.it.hands
	for k: String in ["w", "a", "s", "d"]: if I.k.get(k, false): _held[k] = true

## The line is in, and he stays where he is: sitting, if he sat.
static func stop_line() -> void:
	var s := seat
	seat = {}
	stop()
	seat = s

static func _land(at: Vector3) -> void:
	var one: Shoals.One = _st.get("one")
	if one:
		one.held = false
		one.goes = true
		one.grow = 0.0
		Shoals.all.erase(one)
	_after()
	var great: bool = _st.has("great")
	var kind: String = _st.under.kind
	var cm: float = _st.under.cm
	var new := Fishes.note(kind, cm, at.x, at.z)
	last = {"kind": kind, "cm": cm, "new": new}
	Snd.say("fland", 1.2, clampf(1.15 - cm / 250.0, 0.8, 1.1))
	Snd.at("splash", at, 0.7)
	if not _st.hole: Bits.splash(at.x, at.z, 0.5 + cm / 140.0)
	if great and seat: _rise()      # for her he gets to his feet: sitting he cannot turn, and she was seen past his shoulder, end on
	_st = {"s": "up", "t": 0.0, "x": at.x, "z": at.z, "hx": Main.it.hero.p.x, "hz": Main.it.hero.p.z, "bite": 0.0, "pull": false, "run": 0, "hole": _st.hole, "kind": kind, "cm": cm, "from": at, "new": new, "long": cm / 100.0 * lerpf(1.25, 1.0, clampf((cm - 20.0) / 60.0, 0.0, 1.0))}
	if great: _st.great = true
	it._catch.mesh = FishShape.mesh(kind)
	it._catch.material_override = _fish_mat(kind)
	Caught.show(kind, cm, "" if great else new, Gudrun.NAME if great else "")
	Gamli.sees("up", _st)

# ---------------------------------------------------------------- held up

const HOLD := 2.5
static func _holds(dt: float, h: Hero, o: Dictionary) -> String:
	var t: float = _st.t
	o.big = _st.long
	var eye := atan2(Main.it.view.cam.global_position.x - h.p.x, Main.it.view.cam.global_position.z - h.p.z)
	var hers: bool = _st.has("great")
	if seat.is_empty() and (t < 2.2 or hers):      # half round to the one who looks on; with her nearly the whole way, and after him if he goes round
		var out := atan2(_st.x - h.p.x, _st.z - h.p.z)
		var most := 2.7 if hers else 1.95
		_face(dt, h, out + clampf(angle_difference(out, eye), -most, most), 6.5 if t < 2.2 else 3.0)
	o.aim = clampf(angle_difference(h.yaw, eye), -1.0, 1.0)
	if t > HOLD and not hers:      # her he holds until he has made up his mind
		_bag()
		stop_line()
		return "wait"
	h.look = null
	return "strike" if t < 0.30 else "up"

## Into the bag: one to four, by its size.
static func _bag() -> void:
	if _st.get("s", "") != "up" or _st.has("bagged"): return
	_st.bagged = true
	if _st.has("great"): return Gudrun.laid_down()      # what becomes of her is his to say
	var n := Fishes.many(Fishes.kilos(_st.kind, _st.cm))
	if _st.kind == "herring": n = 2      # they come two on a line, one on the hook and one on the feather over it
	Play.give("fish", n)
	Play.did("caught:fish")
	Play.did("caught:" + str(_st.kind))
	if _st.hole: Play.did("caught:ice")
	Play.save()

# ---------------------------------------------------------------- how he stands and sits

static func _face(dt: float, h: Hero, yaw: float, k: float) -> void:
	if seat:
		var to: float = seat.yaw0 + clampf(angle_difference(seat.yaw0, yaw), -0.45, 0.45)
		seat.yaw = lerp_angle(seat.yaw, to, 1.0 - exp(-minf(k, 6.0) * dt))
		return
	h.yaw = lerp_angle(h.yaw, yaw, 1.0 - exp(-k * dt))

static func _sit_down(h: Hero) -> void:
	var on := Angler.seat_at(h.p.x, h.p.z, h.p.y, h.yaw, func(x: float, z: float) -> float: return h.floor_at(x, z))
	seat = {"kind": on.kind, "yaw": h.yaw, "yaw0": on.yaw, "t": 0.0, "p": h.p, "from": h.p, "to": h.p + Vector3(sin(on.yaw), 0, cos(on.yaw)) * on.on}
	Snd.say("sit_down", 0.8)
	_sit(0.0, h)

static func _sit(dt: float, h: Hero) -> void:
	seat.t += dt
	seat.p = (seat.from as Vector3).lerp(seat.to, smoothstep(0.0, 0.45, seat.t))      # down, and forward to the edge if there is one
	h.fixed = {"x": seat.p.x, "y": seat.p.y, "z": seat.p.z, "yaw": seat.yaw, "clip": "idle", "arms": true, "fishes": true, "feet": Angler.EDGE if seat.kind == "edge" else Vector3.ZERO}

## The eye goes a little nearer the water while he waits, as long as nothing is touched, and home the instant anything is; it never turns. view.gd lays it on.
static func _eye(dt: float, I: Hands) -> void:
	var touched: bool = absf(Main.it.view.rate) > 0.02 or I.k.values().any(func(q: Variant) -> bool: return q is bool and q)
	near = minf(1.0, near + dt * 1.1)
	low = move_toward(low, 1.0 if seat else 0.0, dt * 1.1)
	_calm = 0.0 if touched or _st.get("s", "") != "wait" else _calm + dt
	if _calm > 1.2 and seat and UI.choices.get("glides", true): glide = minf(1.0, glide + dt / 7.0)
	elif _st.get("s", "") != "wait" or touched: glide = maxf(0.0, glide - dt * 1.6)

# ---------------------------------------------------------------- what is drawn: the rod, the float, the line, the catch

## The rod's end, as it bends now.
static func tip() -> Vector3:
	var rod: Variant = Main.it.hero.held.get("R")
	return (rod as Node3D).global_transform * FishShape.bent(FishShape.ROD, it._bend) if is_instance_valid(rod) else Main.it.hero.p + Vector3(0, 2.4, 0)

func _draws(dt: float, h: Hero) -> void:
	var s: String = _st.get("s", "")
	var rod: Variant = h.held.get("R")
	if not is_instance_valid(rod): return
	if rod.material_override != _rod_mat: rod.material_override = _rod_mat
	var out: bool = s in ["fly", "wait", "play"]
	var y := Waves.level(_st.x, _st.z) if s else 0.0
	# ---- the float
	var under: bool = s == "wait" and _st.bite > 0.0
	_bob.visible = s in ["fly", "wait"]
	if s == "wait":
		var rest := -0.34 if under else 0.0
		_bob_v += (rest - _bob_y) * 90.0 * dt - _bob_v * (9.0 if not under else 13.0) * dt
		_bob_y += _bob_v * dt
		var lie := sin(_clock * 1.7) * 0.05
		_bob.global_transform = Transform3D(Basis(Vector3(1, 0, 0.4).normalized(), 0.10 + lie + (0.5 if under else 0.0)), Vector3(_st.x, y + _bob_y, _st.z))
	elif s == "fly":
		var u: float = clampf(_st.t / _st.dur, 0.0, 1.0)
		_bob.global_basis = Basis(Vector3(1, 0, 0.3).normalized(), u * 9.0)
		_bob_y = 0.0
	# ---- the rod: drawn toward what pulls at its end
	var T := (rod as Node3D).global_transform
	var to := Vector3.ZERO
	var much := 0.0
	if s == "play":
		var at := _mouth(y)
		to = (at - tip()).normalized()
		# the rod is the gauge: a perch nods its tip, a pike at a run takes it down to a quarter circle, a cod's weight holds it low
		var strong := FishShape.pulls(Fishes.kilos(_st.under.kind, _st.under.cm))
		var nods := sin(_clock * 23.0) * (0.34 if _st.mood == "tug" else 0.10 if _st.mood == "run" else 0.05 if _st.mood == "hang" else 0.0)
		much = 1.62 * strong * clampf(_st.load + nods, 0.0, 1.2)
	elif s == "wait" and under:
		to = (_bob.global_position - tip()).normalized()
		much = 0.42
	elif s == "wind":
		to = Vector3(sin(h.yaw), 0.2, cos(h.yaw))
		much = 0.14
	elif s in ["cast", "fly"] and _st.t < 0.3:
		to = Vector3(sin(h.yaw), -0.3, cos(h.yaw)) * (-1.0 if s == "cast" else 1.0)
		much = 0.62 if s == "cast" else 0.34 * cos(_st.t * 26.0) * exp(-_st.t * 7.0)
	var want := FishShape.bends(T, to, absf(much)) * signf(much) if much != 0.0 else Vector3.ZERO
	_bent_v += ((want - _bend) * 240.0 - _bent_v * (17.0 if want.length() >= _bend.length() else 11.0)) * minf(dt, 0.02)      # let go it springs straight, and past it, and back
	_bend += _bent_v * minf(dt, 0.02)
	_rod_mat.set_shader_parameter("bends", _bend)
	# ---- the catch, and the rod laid down for it
	_catch.visible = s == "up"
	_lies.visible = false
	if s == "up": _lift(dt, h)
	else: _rod_seen(true)
	# ---- the line
	_line.visible = out or s == "up" and _st.t < 0.34
	if _line.visible: _lay(dt, s, y)
	else: _fresh_line = true

static func _mouth(y: float) -> Vector3:
	if _st.hole: return Vector3(_st.x, y, _st.z)
	var one: Shoals.One = _st.one
	var n := one.long * 0.48
	return Vector3(one.p.x + sin(one.yaw) * n, y - one.deep, one.p.y + cos(one.yaw) * n)

func _lift(dt: float, h: Hero) -> void:
	var t: float = _st.t
	var L := (h.fig.place("L") as Node3D).global_position
	var R := (h.fig.place("R") as Node3D).global_position
	var long: float = _st.long
	var k := smoothstep(0.0, 1.0, clampf(t / 0.42, 0.0, 1.0))
	var mid := (L + R) * 0.5 + Vector3(0, 0.035 + long * 0.045, 0)
	var way := (R - L).normalized() if R.distance_to(L) > 0.05 else Vector3(cos(h.yaw), 0, -sin(h.yaw))
	var up := Vector3.UP
	var K: Dictionary = FishShape.KIND[_st.kind]
	if K.has("flat"):      # a flat one stands on its rim in his palms, its marked side to the one who looks on
		var eye: Vector3 = Main.it.view.cam.global_position - mid
		up = (Vector3(eye.x, 0, eye.z).normalized() + Vector3(0, 0.38, 0)).normalized()
		up = (up - way * up.dot(way)).normalized()
		mid.y += long * FishShape.along(K.wide, 0.25) * 0.52
	var held_ := Basis(up.cross(-way).normalized(), up, -way).orthonormalized()
	var hangs := Basis(Vector3(cos(h.yaw), 0, -sin(h.yaw)), Vector3(sin(h.yaw), 0, cos(h.yaw)), Vector3(0, 1, 0)).orthonormalized()      # head up on the line
	var q := hangs.get_rotation_quaternion().slerp(held_.get_rotation_quaternion(), smoothstep(0.35, 1.0, k))
	var at := (_st.from as Vector3).lerp(mid, k) + Vector3(0, 0.75 * sin(PI * k) * (1.0 - 0.3 * k), 0)
	var hers: bool = _st.has("great")
	var out := 0.0 if hers else smoothstep(2.15, HOLD, t)      # and down into the bag
	at += Vector3(0, -0.55 * out, 0) + Vector3(-sin(h.yaw), 0, -cos(h.yaw)) * 0.25 * out
	_catch.global_transform = Transform3D(Basis(q).scaled_local(Vector3.ONE * long * (1.0 - 0.8 * out)), at)
	var live := exp(-maxf(0.0, t - 0.3) * 0.9)
	_catch.set_instance_shader_parameter("beats", Vector3(0.10 + 1.2 * live * absf(sin(t * 2.6)), 17.0, 0.28 * sin(t * 1.7) * live))
	if t < 0.34 or t > 2.3 and not hers:
		_rod_seen(true)
		return
	_rod_seen(false)      # it lies beside him meanwhile
	_lies.visible = true
	var yaw := atan2(_st.x - h.p.x, _st.z - h.p.z)
	var f := Vector3(sin(yaw), 0, cos(yaw))
	var r := Vector3(-cos(yaw), 0, sin(yaw))
	var a := h.p + r * 0.42 + f * 0.05
	a.y = h.floor_at(a.x, a.z) + 0.02
	var b := a + f * 0.55
	b.y = maxf(h.floor_at(b.x, b.z), a.y - 0.25) + 0.02
	var y_ := (b - a).normalized()
	var x_ := y_.cross(Vector3.UP).normalized()
	_lies.global_transform = Transform3D(Basis(x_, y_, x_.cross(y_)), a + y_ * 0.1)

## The line: down the rod to his left hand, and from its end out to the float or the fish. Flung, it follows the way the float has flown and sinks; at rest it hangs and then lies on the water; with a fish on it is straight.
func _lay(dt: float, s: String, y: float) -> void:
	var rod: Node3D = Main.it.hero.held.R
	var T := rod.global_transform
	var left: Vector3 = (Main.it.hero.fig.place("L") as Node3D).global_position
	var own := T.affine_inverse() * left
	var y0 := clampf(own.y, 0.12, 0.9)
	for i in ON_ROD:
		var u := i / float(ON_ROD - 1)
		var q := T * (FishShape.bent(lerpf(y0, FishShape.ROD, u), _bend) + Vector3(0, 0, FishShape.thick(lerpf(y0, FishShape.ROD, u)) + 0.003))
		if i == 0: q = left
		_pts[i] = Vector4(q.x, q.y, q.z, 0.85)
	var from := tip()
	var n := AT - ON_ROD
	var end := _bob.global_position + Vector3(0, 0.02, 0) if s != "play" else _mouth(y)
	if s == "up": end = _catch.global_transform * Vector3(0, 0, 0.48)
	var slack := 0.0
	if s == "wait": slack = 0.10 if _st.bite > 0.0 else 0.85
	elif s == "play": slack = 1.0 - smoothstep(0.16, 0.42, _st.load)      # taut while he pulls or is drawn; it hangs only when he turns, leaps, or is let be
	var far := from.distance_to(end)
	var k := 1.0 if _fresh_line or s == "play" and slack < 0.4 else 1.0 - exp(-(60.0 if s != "wait" else 14.0 if _st.bite > 0.0 else 5.5) * dt)
	for i in n:
		var u := (i + 1.0) / n
		var q: Vector3
		if s == "fly":
			var U: float = clampf(_st.t / _st.dur, 0.0, 1.0)
			q = _path(U * u) + (from - (_st.from as Vector3)) * (1.0 - u) - Vector3(0, 2.6 * pow(U * (1.0 - u), 2.0) * u * 1.6, 0)
		else:
			q = from.lerp(end, u) - Vector3(0, 4.0 * u * (1.0 - u) * slack * far * 0.13, 0)
			if s == "wait" and _st.bite <= 0.0: q += Vector3(cos(h_yaw()), 0, -sin(h_yaw())) * sin(u * PI) * 0.10 * sin(_clock * 0.6 + u * 3.0) * u
		var w := 0.9
		var lv := y if not s == "fly" else y
		if q.y < lv + 0.012 and s != "up":
			if s == "play" or s == "wait" and _st.bite > 0.0: w = 0.9 * (1.0 - smoothstep(0.0, 0.5, lv - q.y))      # it goes under there
			else: q.y = Waves.level(q.x, q.z) + 0.012
		if not _fresh_line and u < 1.0: q = _was[i].lerp(q, lerpf(1.0, k, smoothstep(0.0, 0.12, minf(u, 1.0 - u))))
		_was[i] = q
		_pts[ON_ROD + i] = Vector4(q.x, q.y, q.z, w)
	_fresh_line = false
	_line_mat.set_shader_parameter("at", _pts)

static func h_yaw() -> float: return Main.it.hero.yaw
