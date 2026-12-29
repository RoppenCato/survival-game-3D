class_name RuneCairn
extends RefCounted
## The cairn on Vardey (Lorne, LD's quest.cairn: "A rune that nobody else has"): he lifts its top stone down and turns it over, there is a sign under it, he gives it his blood, a gust goes out and the
## northern lights come down to it, and the rune is his. Then he lays the stone back. Small and still: one man, one stone, no storm (the rite is another thing: rite.gd). Mine, 2026-12-29.
## It stands wherever the mark `vardey.cairn` is (Waters.it.marks); the cairn itself is the water's own, as high as a man, and only its top stone is from here.

const ID := "raven"             ## the rune that lies in it: one lifts off from there (one who has it from before finds another)
const MARK := "vardey.cairn"
const TALL := 0.50              ## the stone, from the ground when it stands
const REACH := 2.3
const N := 64                   ## points along the band of northern lights that comes down to it, as in shaders/rune_lights.gdshader
const LIGHT := Color(0.42, 0.90, 0.58)      ## what it throws on him and on the land, softly
static var _mesh: ArrayMesh

static var _st := ""            ## where the stone is: "" on the cairn, "hands", "down" his to wake, "drinks", "his" to be laid back
static var _m: MeshInstance3D
static var _at := Vector3.ZERO  ## the top of the cairn, in its middle
static var _u := Vector3.BACK   ## from the cairn toward him, as he took it
static var _was: Transform3D    ## where the stone was as his hands began with it
static var _t := 0.0
static var _clk := 0.0

static func start() -> void:
	_st = ""
	_m = null
	_t = 0.0

static func _mark() -> Array: return Waters.it.get("marks", {}).get(MARK, [])

static func _done() -> bool: return Play.S.did.has("rune:world")

static func tick(dt: float) -> void:
	_t -= dt
	if _t > 0.0: return
	_t = 0.5
	var k := _mark()
	if k.is_empty(): return
	var h: Hero = Main.it.hero
	var far := Vector2(h.p.x - k[0], h.p.z - k[1]).length()
	if far > 110.0:
		if is_instance_valid(_m): _m.queue_free()
		_m = null
		_st = ""
		return
	if not is_instance_valid(_m): _put(k)
	elif far > 24.0 and _st in ["down", "his"]: _back()      # he went from it: it lies where it lay

## The stone on the top of the cairn, its sign down against the others.
static func _put(k: Array) -> void:
	var g := Land.height(k[0], k[1])
	var top := Tops.floor_at(k[0], k[1], g + 6.0, 0.0)
	_at = Vector3(k[0], top if top > g + 0.8 and top < g + 2.2 else g + 1.7, k[1])
	_u = Vector3(0, 0, 1)
	_m = Rite.stand("rune_%s_off" % ID, TALL, Vector3.ZERO, Vector3.ZERO)
	_m.transform = _lies()
	_st = ""
	Rite._bare()      # "No snow on it. There's snow on everything else."

static func _face(up: float, turn: float) -> Basis: return Basis(Vector3.UP, atan2(_u.x, _u.z) + turn) * Basis(Vector3.RIGHT, up)

## Its middle at a place, turned so.
static func _by_middle(B: Basis, at: Vector3) -> Transform3D:
	var k: float = _m.scale.x if is_instance_valid(_m) and _m.scale.x > 0.0 else 0.3
	var box: AABB = _m.mesh.get_aabb()
	return Transform3D(B * Basis.from_scale(Vector3.ONE * k), at - B * (box.get_center() * k))

static func _lies() -> Transform3D: return _by_middle(_face(PI / 2.0, 0.35), _at + Vector3(0, 0.055, 0))

## Against the foot of the cairn, its sign toward him.
static func _stands() -> Transform3D:
	var side := Vector3(_u.z, 0, -_u.x)
	var p := _at + _u * 0.74 + side * 0.52      # to his right, where he is not in the way of seeing it
	p.y = Land.height(p.x, p.z) + 0.24
	return _by_middle(_face(-0.26, 0.10), p)

static func _back() -> void:
	_st = ""
	if is_instance_valid(_m): _m.transform = _lies()

# ---------------------------------------------------------------- what he does there

static func what(add: Callable, p: Vector3) -> void:
	if not is_instance_valid(_m) or Fight.carrying() != null or Fight.near != null: return      # (not with somebody after him)
	var far := Vector2(p.x - _at.x, p.z - _at.z).length()
	if far > REACH: return
	match _st:
		"": if not _done(): add.call("Lift the top stone", _at.x, _at.y + 0.35, _at.z, -0.6, _lift)
		"down": add.call("Give it your blood", _m.position.x, _m.position.y + 0.75, _m.position.z, -0.6, _bleed)
		"his": add.call("Lay the stone back", _m.position.x, _m.position.y + 0.75, _m.position.z, -0.6, _lay_back)

## Both hands up to the top of the cairn, the stone in to his breast, and down on one knee with it.
static var LIFTS := Body.track([
	[0.00, {"h": [0, -0.03, 0], "hr": [0, 3, 0], "c": [0, 5, 0], "fL": [0.14, 0.12, 8, 0], "fR": [-0.14, -0.10, -14, 0], "R": {"p": [-0.24, 1.10, 0.30], "e": [-0.6, -0.7, -0.4]}, "L": {"p": [0.24, 1.10, 0.30], "e": [0.6, -0.7, -0.4]}, "hd": [0, -12]}],
	[0.20, {"h": [0, 0.01, 0.07], "hr": [0, 6, 0], "c": [0, 8, 0], "fR": [-0.14, -0.14, -14, 16], "R": {"p": [-0.17, 1.70, 0.60], "e": [-0.8, -0.5, -0.1]}, "L": {"p": [0.17, 1.70, 0.60], "e": [0.8, -0.5, -0.1]}, "hd": [0, -20]}],
	[0.32, {"h": [0, 0.01, 0.05], "hr": [0, 2, 0], "c": [0, -2, 0], "R": {"p": [-0.17, 1.76, 0.52]}, "L": {"p": [0.17, 1.76, 0.52]}}],
	[0.54, {"h": [0, -0.06, -0.03], "hr": [0, 4, 0], "c": [0, -4, 0], "fR": [-0.15, -0.16, -16, 4], "R": {"p": [-0.17, 1.22, 0.38], "e": [-0.7, -0.7, -0.3]}, "L": {"p": [0.17, 1.22, 0.38], "e": [0.7, -0.7, -0.3]}, "hd": [0, 22]}],
	[0.64, {"h": [0, -0.07, -0.03], "hr": [0, 6, 0], "c": [0, 0, 0], "R": {"p": [-0.17, 1.18, 0.40]}, "L": {"p": [0.17, 1.18, 0.40]}, "hd": [0, 30]}],
	[0.86, {"h": [0, -0.52, -0.08], "hr": [0, 32, 0], "c": [-26, 56, 0], "fL": [0.15, 0.26, 6, 0], "fR": [-0.15, -0.28, -18, 50], "R": {"p": [-0.52, 0.32, 0.42]}, "L": {"p": [-0.20, 0.32, 0.56]}, "hd": [-14, 14]}],
	[1.00, {"h": [0, -0.48, -0.08], "hr": [0, 28, 0], "c": [-10, 44, 0], "R": {"p": [-0.36, 0.56, 0.36]}, "L": {"p": [0.06, 0.56, 0.44]}, "hd": [-10, 10]}]])
static var LAYS := Body.track([
	[0.00, {"h": [0, -0.44, -0.06], "hr": [0, 28, 0], "c": [-16, 50, 0], "fL": [0.15, 0.26, 6, 0], "fR": [-0.15, -0.28, -18, 50], "R": {"p": [-0.48, 0.40, 0.36], "e": [-0.7, -0.7, -0.3]}, "L": {"p": [-0.14, 0.40, 0.50], "e": [0.7, -0.7, -0.3]}, "hd": [-12, 14]}],
	[0.16, {"h": [0, -0.52, -0.08], "hr": [0, 32, 0], "c": [-26, 56, 0], "R": {"p": [-0.52, 0.32, 0.42]}, "L": {"p": [-0.20, 0.32, 0.56]}}],
	[0.46, {"h": [0, -0.06, -0.03], "hr": [0, 4, 0], "c": [0, -4, 0], "hd": [0, 14], "fL": [0.14, 0.14, 8, 0], "fR": [-0.15, -0.16, -16, 4], "R": {"p": [-0.17, 1.22, 0.38]}, "L": {"p": [0.17, 1.22, 0.38]}}],
	[0.70, {"h": [0, 0.01, 0.05], "hr": [0, 2, 0], "c": [0, -2, 0], "fR": [-0.14, -0.14, -14, 16], "R": {"p": [-0.17, 1.76, 0.52], "e": [-0.8, -0.5, -0.1]}, "L": {"p": [0.17, 1.76, 0.52], "e": [0.8, -0.5, -0.1]}, "hd": [0, -20]}],
	[0.82, {"h": [0, 0.01, 0.07], "hr": [0, 6, 0], "c": [0, 8, 0], "R": {"p": [-0.17, 1.70, 0.60]}, "L": {"p": [0.17, 1.70, 0.60]}}],
	[1.00, {"h": [0, -0.03, 0], "hr": [0, 3, 0], "c": [0, 4, 0], "fR": [-0.14, -0.10, -14, 0], "R": {"p": [-0.26, 1.00, 0.24], "e": [-0.6, -0.7, -0.4]}, "L": {"p": [0.26, 1.00, 0.24], "e": [0.6, -0.7, -0.4]}, "hd": [0, -8]}]])

## He stands so far from the middle of it, and turns to it.
static func _stand_by(h: Hero, out: float, secs: float) -> void:
	h.turn_to = atan2(-_u.x, -_u.z)
	var to := _at + _u * out
	h.step = {"x": (to.x - h.p.x) / secs, "z": (to.z - h.p.z) / secs, "t": secs}

static func _middle(h: Hero) -> Vector3: return (h.fig.bone("RightHand").origin + h.fig.bone("LeftHand").origin) / 2.0

static func _busy(h: Hero) -> bool: return h.down or h.fixed != null or not h.one.is_empty() or Fight.near != null

static func _lift() -> void:
	var h: Hero = Main.it.hero
	if _busy(h): return
	_u = Vector3(h.p.x - _at.x, 0, h.p.z - _at.z).normalized()
	if _u == Vector3.ZERO: _u = Vector3.BACK
	_was = _m.transform
	_st = "hands"
	for q: String in ["R", "L"]: h.give(q, null)      # both his hands are needed
	var long := 3.2
	var act := h.act("idle", {"track": LIFTS, "dur": long, "hit": 0.2, "root": true, "k": 16.0, "on": func() -> void: Snd.say(Fight._either("stone_lift", "stone"), 0.9, 1.1)})
	_stand_by(h, 1.02, 0.35)
	Play.later(long * 0.58, func() -> void: if _st == "hands": _stand_by(h, 1.40, 0.45))
	_carried(h, act, long, 0.20, 0.86, _stands, func() -> void:
		_st = "down"
		Snd.say("stone", 0.9, 0.85)
		Bits.cloud(_m.position, Vector3.ZERO, 0.6)
		h.turn_to = null
		Play.wear())

## The stone goes with his hands from `a` to `b` of the act, from where it was to where it is to be.
static func _carried(h: Hero, act: Dictionary, long: float, a: float, b: float, to: Callable, end: Callable) -> void:
	var S := {"done": false}
	RuneFx.add(Node3D.new(), long * b + 0.1, func(_n: Node3D, w: float, _dt: float) -> void:
		if S.done or not is_instance_valid(_m): return
		var u := w * (long * b + 0.1) / long
		if not is_same(h.one, act) and u < b - 0.04:      # something struck it out of his hands
			S.done = true
			h.turn_to = null
			Play.wear()
			if _st == "hands": _back()
			return
		var goal: Transform3D = to.call()
		if u >= b:
			S.done = true
			_m.transform = goal
			end.call()
			return
		if u < a: return
		var k := (u - a) / (b - a)
		var hold := _by_middle(_was.basis.orthonormalized().slerp(goal.basis.orthonormalized(), smoothstep(0.12, 0.62, k)), _middle(h) + Vector3(0, 0.03, 0) - _u * 0.05)
		_m.transform = _was.interpolate_with(hold, smoothstep(0.0, 0.14, k)).interpolate_with(goal, smoothstep(0.84, 1.0, k)))

static func _bleed() -> void:
	var h: Hero = Main.it.hero
	if _busy(h): return
	if Fight.hp() <= Runes.COST + 1.0: return UI.note("You have no blood to spare")
	h.turn_to = atan2(_m.position.x - h.p.x, _m.position.z - h.p.z)
	_st = "drinks"
	h.act("pickup", {"from": 0.07, "to": 0.46, "dur": 1.2, "hit": 0.5, "root": true, "on": func() -> void:
		Fight.heal_to(Fight.hp() - Runes.COST)
		Snd.say("drip", 6.0)
		Bits.burst("blood", _m.position + Vector3(0, 0.45, 0) + _u * 0.1, 10, 0.15, 0.6)
		_wakes()})

## The blood runs into the sign; a breath of nothing; then the gust, and the lights come down to the stone, stand on it, and go into him.
static func _wakes() -> void:
	var h: Hero = Main.it.hero
	var S := {"gust": false, "his": false, "sky": null, "lamp": Lights.source(_m.position + _u * 0.4 + Vector3(0, 1.0, 0), 0.0, 9.0, LIGHT, 0.2)}
	_clk = 0.0
	Snd.say(Fight._either("rune_fill", "drip"), 2.0)
	RuneFx.add(Node3D.new(), 8.4, func(_n: Node3D, w: float, dt: float) -> void:
		_clk += dt
		S.lamp.e = 1.1 * smoothstep(3.0, 4.2, _clk) * (1.0 - smoothstep(5.8, 8.0, _clk))
		if w >= 1.0: Lights.drop(S.lamp)
		if not is_instance_valid(_m): return
		var mat := _m.material_override as ShaderMaterial
		var red := smoothstep(0.1, 1.7, _clk)
		if mat:
			mat.set_shader_parameter("fill", red)
			mat.set_shader_parameter("band", smoothstep(0.9, 2.2, _clk))
			mat.set_shader_parameter("look", smoothstep(1.6, 2.4, _clk) * (1.0 - smoothstep(6.0, 8.0, _clk)))
			mat.set_shader_parameter("beat", _clk * 3.4)
		if _clk > 2.3 and not S.gust:
			S.gust = true
			h.turn_to = null
			_gust()
			S.sky = _strip()
			(S.sky.material_override as ShaderMaterial).set_shader_parameter("ends", 0.0)
		_flare(smoothstep(2.3, 3.6, _clk) * (1.0 - smoothstep(5.6, 8.2, _clk)))
		if S.sky != null and is_instance_valid(S.sky):
			_sky(S.sky, h)
			if _clk > 7.9: S.sky.queue_free()
		if _clk > 4.6 and not S.his:
			S.his = true
			_st = "his"
			Snd.say(Fight._either("rune_take", "wake"), 3.0)
			var id := ID
			if Runes.has(ID): for q: String in Runes.DEF: if not Runes.has(q) and not Runes.DEF[q].has("world"): id = q
			Runes.learn(id)
			UI.card(Runes.called(id), Runes.does(id))
			Play.did("rune:world")
			Play.save())

static func _gust() -> void:
	var at := _m.position
	RuneFx.sound("cairn", at, [["gust", 1.4, 0.9], ["gust", 1.0, 1.3]])
	RuneFx.ring(Vector3(at.x, at.y + 0.1, at.z), 9.0, 0.9)
	var cold: bool = Bits.under(at) == "snow"
	for i in 26:
		var a := i / 26.0 * TAU
		var w := Vector3(sin(a), 0, cos(a))
		var q := at + w * randf_range(0.8, 2.6)
		q.y = Land.height(q.x, q.z) + 0.1
		Dust.puff(q, w * randf_range(3.0, 5.5) + Vector3(0, 0.5, 0), randf_range(0.7, 1.3), cold)
		if i % 3 == 0 and not cold: Bits.burst("leaf", q, 2, 0.3, 1.2, w * 3.0)

## The lights as they come down: a band out of the north over him, its front on the stone, at the end drawn in to his breast.
static func _sky(m: MeshInstance3D, h: Hero) -> void:
	var t := _clk - 2.3
	var down := 1.0 - smoothstep(0.0, 1.5, t)                   # how far up it still ends
	var gone := smoothstep(3.0, 5.4, t)                          # and how much of it has run out at its foot
	var foot := (_m.position + Vector3(0, 0.55, 0)).lerp(h.p + Vector3(0, 1.25, 0), smoothstep(2.6, 3.4, t))
	var l := []
	for i in N:
		var s := lerpf(down, 1.0, pow(i / float(N - 1), 1.5))
		var sway := (sin(s * 5.2 + _clk * 0.5) * 13.0 + sin(s * 11.0 - _clk * 0.8) * 4.0) * smoothstep(0.0, 0.35, s)
		var at := foot + Vector3(sway, 62.0 * pow(s, 0.82), -95.0 * pow(s, 1.25))
		var on := foot + Vector3((sin((s + 0.01) * 5.2 + _clk * 0.5) * 13.0 + sin((s + 0.01) * 11.0 - _clk * 0.8) * 4.0) * smoothstep(0.0, 0.35, s + 0.01), 0, -95.0 * pow(s + 0.01, 1.25))
		l.append([at, -s * 110.0 - gone * 30.0, atan2(on.x - at.x, on.z - at.z), lerpf(0.16, 5.5, pow(s, 0.8))])
	_draw(m, l, _clk, smoothstep(0.0, 0.4, t) * (1.0 - gone) * 0.95)

## The band: one strip of fixed points, moved by its shader.
static func _strip() -> MeshInstance3D:
	if _mesh == null:
		var p := PackedVector3Array()
		var uv := PackedVector2Array()
		var ix := PackedInt32Array()
		for i in N:
			for j in 4:      # the foot of the left curtain, the band's two edges, the foot of the right one
				p.append(Vector3.ZERO)
				uv.append(Vector2(i, j))
			if i: for j in 3: ix.append_array([i * 4 - 4 + j, i * 4 - 3 + j, i * 4 + j, i * 4 - 3 + j, i * 4 + 1 + j, i * 4 + j])
		_mesh = RuneFx._made(p, uv, ix)
	var m := RuneFx._bare(_mesh, RuneFx.mat("rune_lights", 5))
	m.custom_aabb = AABB(Vector3.ONE * -1e4, Vector3.ONE * 2e4)
	RuneFx.it.add_child(m)
	return m

## l: [[where, how far along, which way it goes, how many times as wide], ...], the front first.
static func _draw(m: MeshInstance3D, l: Array, clk: float, k: float) -> void:
	var a := PackedVector4Array()
	var b := PackedVector4Array()
	for i in N:
		var q: Array = l[mini(i, l.size() - 1)]
		var w: float = q[3] if q.size() > 3 else 1.0
		a.append(Vector4(q[0].x, q[0].y, q[0].z, q[1]))
		b.append(Vector4(cos(q[2]) * w, -sin(q[2]) * w, w, 0))
	var mat: ShaderMaterial = m.material_override
	mat.set_shader_parameter("pts", a)
	mat.set_shader_parameter("sides", b)
	mat.set_shader_parameter("clk", clk)
	mat.set_shader_parameter("k", k)
	mat.set_shader_parameter("night", Sky3.now.night)

## The sky's own northern lights flare up with them, where a water has them on such a night (src/aurora.gd, Roy's; asked by its path, for it is not in every version yet).
static func _flare(k: float) -> void:
	if k <= 0.0 or not ResourceLoader.exists("res://src/aurora.gd") or Sky3.now.night < 0.5: return
	var A: Variant = load("res://src/aurora.gd")
	if A.it != null and is_instance_valid(A.it): A.it._on = maxf(A.it._on, k * 1.6)

static func _lay_back() -> void:
	var h: Hero = Main.it.hero
	if _busy(h): return
	_u = Vector3(h.p.x - _at.x, 0, h.p.z - _at.z).normalized() if Vector2(h.p.x - _at.x, h.p.z - _at.z).length() > 0.3 else _u
	_was = _m.transform
	_st = "hands"
	for q: String in ["R", "L"]: h.give(q, null)      # both his hands are needed
	var long := 3.0
	var act := h.act("idle", {"track": LAYS, "dur": long, "hit": 0.18, "root": true, "k": 16.0, "on": func() -> void: Snd.say(Fight._either("stone_lift", "stone"), 0.8, 1.15)})
	_stand_by(h, 1.36, 0.3)
	Play.later(long * 0.40, func() -> void: if _st == "hands": _stand_by(h, 1.02, 0.5))
	_carried(h, act, long, 0.16, 0.82, _lies, func() -> void:
		_st = ""
		Snd.say("stone", 0.8, 1.0)
		h.turn_to = null
		Play.wear())
