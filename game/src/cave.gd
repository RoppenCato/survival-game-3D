class_name Cave
extends Node3D
## The old cave under the mountain, the wolves' now (Robin, 2026-10-26 and 29: no trolls in chapter 1, but their traces; the wolves one or two at a time; Hogni and his adze deep in).
## Big and scary is the aim (Robin, 2026-12-28: "the cave didnt feel big and scary"): some 300 m of it, tight before it is great, and darker than his torch can fill.
## One piece of rock, carved and lit beforehand (assets/world/cave.json says how, tools/world/cave.sh makes it): the way in, a crack where he goes bent, a dark hall, a second
## crack, a great hall of pillars about a still pool with the old bed off it, the deep with its fall and an old rope bridge over an abyss, a last long crack, and the hall where the crooked oak
## grows in the light: the one place where the mountain is open (Robin, 2026-12-30), and the way out. It lies by itself far to the east (Land.UNDER) and is entered through a dark moment. The lay-out and every number are mine. What moves in it (water, mist, bats) is
## src/cave_life.gd; the bridge, the black water and what draws back before his light are src/cave_deep.gd; what lies, hangs and grows in it src/cave_dress.gd; its small beasts src/cave_small.gd.

static var AT := Vector3(2700, 42, 0)     ## where the place one comes in lies in the world: so high that the black water at the bottom of the abyss (42 m down; in the north 62) lies as the sea does, and he swims in it
const SKY := 0.065                        ## so much nearer the sky stands while he is under there, or it lay beyond what the eye sees of it (FAR) and was black in the opening over the oak
const FAR := 170.0                        ## how far the eye sees in it: what is above ground is drawn no more
const ROCK_EDGE := -3.9                   ## the mouth, seen from within: the eye goes no further
## Who holds it: one in the first hall, two by the pool, one on the old bed, two over the bridge; in the oak's hall it is still.
const HOLD := [[10.0, 51.5], [70.0, 46.0], [63.5, 49.5], [63.5, 24.5], [8.5, 92.5], [5.5, 100.0]]
const ELSEWHERE := 1 << 17                ## and of the rock that is nowhere near the pool: its mirror does without
const SHORE := Vector2(29.0, 119.0)       ## where he comes out of the black water: the water plays on the pale rock over it, and he sees from where he fell which way to swim
const SHORE_WIDE := 9.0
const HIS := 2                            ## the layer of what is on him
const PACKS := [[1, 2], [4, 5]]
const BACK := 1                           ## days until another wolf has taken a dead one's place: every morning (Robin, 2026-12-30: "Wolves need to respawn inside the cave every morning"); four before
const REGROW := 2                         ## and until the mushrooms have come again
const PACE := 0.78                        ## of what he runs in the open: the stone is wet
const BENT := 1.9                         ## where the roof is lower than this he goes bent
static var ABYSS := -20.0                 ## under this it is the bottom of the abyss and the way up from it

static var it: Cave
static var MOUTH: Dictionary = {}
static var SUN := Vector3.UP              ## the sun falls in at a slant that suits the hole
static var day := 1.0                     ## how bright the day outside is, 0.1 to 1

static var _on := false
static var _file := "res://data/cave.res"
static var _res: Resource                 ## what the exporter made of it, once it is read
static var _asked := false
static var _plain := {}
static var _high := PackedFloat32Array()  ## the floor
static var _wide := PackedFloat32Array()  ## how far a place lies from the floor's edge
static var _clear := PackedByteArray()    ## how high the roof is over the floor, 0 to 5 m
static var _bits := PackedByteArray()     ## which cells are rock
static var _n := Vector3i.ZERO
static var _cell := 1.0
static var _corner := Vector3.ZERO
static var _fx := 0.0
static var _fz := 0.0
static var _fs := 1.0
static var _fw := 0
static var _fh := 0
static var _bridge := {}                  ## the rope bridge: {x0, x1, z, w, y0, y1, sag}
static var _under_it := false             ## he is under the bridge, down in the abyss: it is no floor of his
static var _stooped := false

var room: Node3D                          ## all of it that is seen
var life: CaveLife
var deep: CaveDeep
var dress: CaveDress
var small: CaveSmall
var dressed: Node3D                       ## all that src/cave_dress.gd has laid
var rock_mat: ShaderMaterial
var marks: Array[ShaderMaterial] = []
var view: SubViewport                     ## the day outside, as it is seen back out of the mouth
var mushrooms := []                       ## {i, x, z, m}
var wolves := []                          ## {b, i, told}
var _day := -1                            ## the day they were last set out
const NEW := 30.0                         ## and so far from him at the least a new one comes when a morning breaks while he is inside
var walls := []
var oak_solid := []
var _leaves: Array[MeshInstance3D] = []   ## the oak and what grows round the opening over it
var _leaf := Color.WHITE
var man: Fig                              ## Hogni
var adze: MeshInstance3D
var beads: MeshInstance3D                 ## the amber necklace, till he has it
var _glint: MeshInstance3D                ## a gleam in its silver when his light comes near, now and then
var traces := []                          ## [x, z, how near]
var eye := 1.0                            ## how far his eyes have got used to the dark
var tell := 0.0
var _armed := true
var _grid: AStarGrid2D
var _ways := {}
var _room: PackedFloat32Array      ## metres a beast has round it at each point of the floor: to the rock, and to the stones and pillars that stand there
var _mid: PackedInt32Array         ## in each square of the grid the point with the most of it
var _was := {}
var _look_him := 0.0

# ---------------------------------------------------------------- set up, and what the others ask

static func start() -> void:
	MOUTH = Data.home().get("mouth", {})
	_on = false
	if _file != Waters.path("cave.res"):      # another water's rock
		_file = Waters.path("cave.res")
		_res = null
		_asked = false
		_plain = {}
		_bridge = {}
		_clear = PackedByteArray()
		_fw = 0
	it = null
	if MOUTH.is_empty(): return      # no cave in this water
	AT.y = Waters.it.get("cave_high", 42.0)
	ABYSS = 22.0 - AT.y
	it = Cave.new() if Waters.at_home() else Stair.new()
	Main.it.add_child(it)
	it._begin()

static func inside() -> bool: return _on

static func height(x: float, z: float) -> float:
	return (AT.y + _read(_high, x, z) if _under_it else stands(x, z)) if _fw else AT.y

## The same for one who is not where he is: a wolf on the bridge stays on it when he has gone over the edge.
static func stands(x: float, z: float) -> float:
	return maxf(AT.y + _read(_high, x, z), deck(x, z))

## How high the boards of the bridge lie there; -INF beside it.
static func deck(x: float, z: float) -> float:
	if _bridge.is_empty(): return -INF
	var t: float = (x - AT.x - _bridge.x0) / (_bridge.x1 - _bridge.x0)
	if t < 0.0 or t > 1.0 or absf(z - AT.z - _bridge.z) > _bridge.w: return -INF
	return AT.y + lerpf(_bridge.y0, _bridge.y1, t) - _bridge.sag * 4.0 * t * (1.0 - t)

static func on_bridge(p: Vector3) -> bool: return _on and absf(p.y - deck(p.x, p.z)) < 0.4

## Whether he is in one of the halls: so high over him the roof is out of reach of any measure kept.
static func great(p: Vector3) -> bool:
	if not _on or _clear.is_empty(): return false
	return _clear[clampi(roundi((p.z - AT.z - _fz) / _fs), 0, _fh - 1) * _fw + clampi(roundi((p.x - AT.x - _fx) / _fs), 0, _fw - 1)] > 250

## Whether he must go bent there: under a low roof, or a step before one.
static func low(p: Vector3, yaw: float) -> bool:
	if not _on or _clear.is_empty():
		_stooped = false
		return false
	var least := 5.0
	for t: float in [0.0, 0.45, -0.3]:
		var i := clampi(roundi((p.x + sin(yaw) * t - AT.x - _fx) / _fs), 0, _fw - 1)
		var j := clampi(roundi((p.z + cos(yaw) * t - AT.z - _fz) / _fs), 0, _fh - 1)
		if _wide[j * _fw + i] > 0.0: least = minf(least, _clear[j * _fw + i] / 51.0)
	_stooped = least < BENT + (0.15 if _stooped else 0.0)
	return _stooped

## Metres of dry floor round him, as the land's: enough for all that asks whether he stands in water.
static func coast(x: float, z: float) -> float:
	return 12.0 if _wide_at(x, z) > 0.3 else 2.9

static func _wide_at(x: float, z: float) -> float:
	return _read(_wide, x, z) if _fw else -1.0

static func _read(A: PackedFloat32Array, x: float, z: float) -> float:
	if A.is_empty(): return 0.0      # nobody has been under there yet
	var u := clampf((x - AT.x - _fx) / _fs, 0.0, _fw - 1.001)
	var v := clampf((z - AT.z - _fz) / _fs, 0.0, _fh - 1.001)
	var i := int(u)
	var j := int(v)
	var a := u - i
	var b := v - j
	var k := j * _fw + i
	return (A[k] * (1.0 - a) + A[k + 1] * a) * (1.0 - b) + (A[k + _fw] * (1.0 - a) + A[k + _fw + 1] * a) * b

static func rock(x: float, y: float, z: float) -> bool:
	if z - AT.z < ROCK_EDGE: return true
	var i := roundi((x - AT.x - _corner.x) / _cell)
	var j := roundi((y - AT.y - _corner.y) / _cell)
	var k := roundi((z - AT.z - _corner.z) / _cell)
	if i < 0 or j < 0 or k < 0 or i >= _n.x or j >= _n.y or k >= _n.z: return true
	var o := i + j * _n.x + k * _n.x * _n.y
	return (_bits[o >> 3] >> (o & 7)) & 1 == 1

## How far from a place the eye gets that way with a hand's breadth to spare.
static func reach(from: Vector3, out: Vector3, far: float, hand := 0.40) -> float:
	var side := Vector3(-out.z, 0, out.x).normalized()
	var t := 0.25
	while t < far:
		var a := from + out * t
		var k := minf(hand, t * 0.5)
		for q: Vector3 in [Vector3.ZERO, Vector3(0, k, 0), Vector3(0, -k, 0), side * k, side * -k, out * k * 0.6]:
			if rock(a.x + q.x, a.y + q.y, a.z + q.z): return maxf(0.45, t - 0.22)
		t += 0.10
	return far

## The way through it, from just within the mouth to the oak.
static func path() -> Array:
	_have()
	return _plain.path.filter(func(q): return q[1] > 0.5).map(func(q): return {"x": AT.x + q[0], "z": AT.z + q[1]})

static func hogni() -> Dictionary:
	_have()
	return {"x": AT.x + _plain.hogni.x, "z": AT.z + _plain.hogni.z, "yaw": _plain.hogni.yaw}

static func oak() -> Dictionary:
	_have()
	return {"x": AT.x + _plain.oak.x, "z": AT.z + _plain.oak.z}

## Which way a wolf goes to him that cannot go straight, or to where it lives: a yaw, or null if the way is open or there is none.
## climbs: it goes on the rock itself, over all that stands on the floor.
static func way(x: float, z: float, to: Variant = null, climbs := false) -> Variant:
	if not _on: return null
	var p: Vector3 = Main.it.hero.p
	var from := Vector2(x, z)
	var end: Vector2 = to if to is Vector2 else Vector2(p.x, p.z)
	if climbs and it._grid.is_point_solid(it._square(x, z)): return null
	return null if it._open_to(from, end, 0.0 if climbs else 0.8, BRUSHES, climbs) else it._way(from, end, climbs)

## Floor a wolf goes on: not the bottom of the abyss, nor where the rock or a stone is nearer than it is wide.
const FITS := 0.40         ## by the floor's own measure: Foe._go keeps it 0.5 from the line where the floor ends and 0.46 from what stands there
const BRUSHES := 0.32      ## a line past a corner this near is as good as open: it slides along
static func _firm(x: float, z: float, least := BRUSHES) -> bool:
	return _read(it._room, x, z) > least and (deck(x, z) > -INF or _read(_high, x, z) > ABYSS)

## Whether it can go straight there, but for the last `short` of the way: he stands where it could not.
func _open_to(a: Vector2, b: Vector2, short := 0.0, least := BRUSHES, climbs := false) -> bool:
	var far := a.distance_to(b)
	var t := 0.3
	while t < far - short:
		var q := a.lerp(b, t / far)
		if climbs:
			if deck(q.x, q.y) == -INF and (_wide_at(q.x, q.y) < 0.25 or _read(_high, q.x, q.y) < ABYSS): return false
		elif not _firm(q.x, q.y, least): return false
		t += 0.25
	return true

func _way(from: Vector2, to: Vector2, climbs := false) -> Variant:
	var a := _nearest(from)
	var b := _nearest(to)
	if a == b: return null
	var k := [a, b]
	if not _ways.has(k): _ways[k] = _grid.get_id_path(a, b, true).slice(0, 8)
	var L: Array = _ways[k]
	# the farthest of the next squares it can go straight to; never one behind a corner, against which it then ran on the spot
	for i in range(L.size() - 1, -1, -1):
		var q := _middle(L[i])
		if q.distance_to(from) < 0.15: return null
		if i == 0 or _open_to(from, q, 0.0, BRUSHES, climbs): return atan2(q.x - from.x, q.y - from.y)
	return null

## The square it goes from or to: the one it is in, or the nearest a beast has room in.
func _nearest(p: Vector2) -> Vector2i:
	var a := _square(p.x, p.y)
	if not _grid.is_point_solid(a): return a
	var best := a
	var m := INF
	for j in range(-3, 4):
		for i in range(-3, 4):
			var q := a + Vector2i(i, j)
			if not _grid.is_in_boundsv(q) or _grid.is_point_solid(q): continue
			var l := _middle(q).distance_squared_to(p)
			if l < m and _open_to(p, _middle(q), 0.0, 0.0):      # none on the other side of the rock
				m = l
				best = q
	return best

func _middle(q: Vector2i) -> Vector2:
	var k := _mid[q.y * (_fw / 2) + q.x]
	return Vector2(AT.x + _fx + (k % _fw) * _fs, AT.z + _fz + (k / _fw) * _fs)

func _square(x: float, z: float) -> Vector2i:
	return Vector2i(clampi(int((x - AT.x - _fx) / _fs / 2.0), 0, _fw / 2 - 1), clampi(int((z - AT.z - _fz) / _fs / 2.0), 0, _fh / 2 - 1))

# ---------------------------------------------------------------- above the ground: its mouth

func _begin() -> void:
	life = CaveLife.new()
	deep = CaveDeep.new()
	var dark := MeshInstance3D.new()
	var q := BoxMesh.new()
	q.size = Vector3(4.4, 8.0, 3.4)      # it reaches over all that its shader darkens (3.75 up): lower, the dark ended in a straight edge under the lintel
	dark.mesh = q
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/cave_mouth.gdshader")
	dark.material_override = m
	dark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dark.position = Things.thing("caveMouth", 0).at.origin
	dark.visibility_range_end = 400.0
	add_child(dark)

## Read from the disk in a thread when he comes near its mouth.
static func _ask() -> void:
	if _asked or _res: return
	_asked = true
	ResourceLoader.load_threaded_request(_file)

static func _have() -> void:
	if _res: return
	_ask()
	_res = ResourceLoader.load_threaded_get(_file)
	_plain = _res.get_meta("plain")
	_high = _res.get_meta("height")
	_wide = _res.get_meta("way")
	_clear = _res.get_meta("clear")
	_bits = _res.get_meta("bits")
	_bridge = _plain.bridge
	var F: Dictionary = _plain.floor
	_fx = F.x
	_fz = F.z
	_fs = F.s
	_fw = int(F.w)
	_fh = int(F.h)
	var C: Dictionary = _plain.cells
	_n = Vector3i(int(C.n[0]), int(C.n[1]), int(C.n[2]))
	_cell = C.h
	_corner = Vector3(C.o[0], C.o[1], C.o[2])
	SUN = Vector3(_plain.sun[0], _plain.sun[1], _plain.sun[2]).normalized()

# ---------------------------------------------------------------- in and out

static func enter() -> void:
	if _on or UI.fading != null: return
	it._armed = false
	it._look_out()
	UI.fade(func() -> void:
		it._make()
		it._go(true)
		it._stand(AT.x + 0.2, AT.z + 1.2, 0.0)
		Main.it.view.pitch = 0.10
		Snd.say("drip", 2.0)
		it._entered(), 0.9)

static func leave(now := false) -> void:
	if not _on: return
	if now:
		it._go(false)
		return
	if UI.fading != null: return
	UI.fade(func() -> void:
		it._go(false)
		var o: Dictionary = MOUTH.out
		it._stand(o.x, o.z, o.yaw)
		Play.save(), 0.6)

## He has just come in.
func _entered() -> void: Play.did("seen:cave")

func _stand(x: float, z: float, yaw: float) -> void:
	var h: Hero = Main.it.hero
	h.p = Vector3(x, Land.height(x, z), z)
	h.drawn = h.p.y
	h.v = Vector3.ZERO
	h.yaw = yaw
	Main.it.view.yaw = yaw
	Main.it.view.y = NAN

## The day outside, taken while it still is round him.
func _look_out() -> void:
	if view == null:
		view = SubViewport.new()
		view.size = Vector2i(768, 640)
		view.msaa_3d = Viewport.MSAA_4X
		var c := Camera3D.new()
		c.fov = 74.0
		c.near = 0.3
		c.far = 2600.0
		c.compositor = Compositor.new()       # the picture is taken without the drawn line: that comes when it is seen
		view.add_child(c)
		add_child(view)
	var o: Dictionary = MOUTH.out
	(view.get_child(0) as Camera3D).global_transform = Transform3D(Basis.from_euler(Vector3(-0.02, float(o.yaw) + PI, 0)), Vector3(o.x, Land.height(o.x, o.z) + 1.9, o.z + 0.6))
	view.render_target_update_mode = SubViewport.UPDATE_ONCE

## What of the world above is put away while he is under it, and what of the cave is there only then.
func _go(on: bool) -> void:
	if _on == on: return
	_on = on
	var main := Main.it
	room.visible = on
	Sky3.under = on
	main.things.show_all(not on)
	main.sea.visible = not on
	main.cam.far = FAR if on else 2600.0
	main.ink.far = main.cam.far
	if not on: main.sky.dome.transform = Transform3D.IDENTITY
	if _open_air():      # the pool's picture leaves out the rock far from it, and through those gaps a cloud shone up out of the water
		for m: GeometryInstance3D in [main.sky.dome] + main.sky.clouds.find_children("*", "GeometryInstance3D", true, false): m.layers = ELSEWHERE if on else 1
	Snd.place("cave", on)
	for w: Array in walls:
		if on: Things.add_wall(w)
		else: Things.drop_wall(w)
	if not oak_solid.is_empty():
		if on: Things.solid(oak_solid)
		else: Things.drop_solid(oak_solid)
	dress.stop(on)
	if on and _grid == null: _squares()      # when all that stands in it is there
	_lamp(main.hero, on)
	if on:
		eye = 0.0 if day > 0.5 else 0.6
		_settle()
	else:
		life.quiet()
		deep.quiet()
		small.quiet()
		RenderingServer.global_shader_parameter_set("uCvK", Vector2(0, 1))
		Snd.around({"cave": ""})
		for q: Dictionary in wolves:
			if Beasts.list.has(q.b) and not q.b.held: Beasts.gone(q.b)
		wolves = []

## The torch throws shadows in the dark; not his own, which would lie over half of what he looks at. It reaches the walls of a passage and not those of a hall: there it ends in the black (Robin,
## 2026-12-28: big and scary). 26 m until then.
func _lamp(h: Hero, on: bool) -> void:
	var l := h.lamp
	if on:
		_was = {"c": l.light_color, "r": l.omni_range, "a": l.omni_attenuation, "s": l.shadow_enabled, "k": l.light_specular}
		l.light_color = Color("ffb87c")
		l.omni_range = 15.0
		l.omni_attenuation = 1.25
		l.shadow_enabled = true
		l.light_specular = 0.5
		l.shadow_bias = 0.06
		l.shadow_normal_bias = 1.5
		l.shadow_caster_mask = 0xFFFFFFFF & ~HIS
	else:
		l.light_color = _was.c
		l.omni_range = _was.r
		l.omni_attenuation = _was.a
		l.shadow_enabled = _was.s
		l.light_specular = _was.k
		l.shadow_caster_mask = 0xFFFFFFFF
	_his_own(h, on)

## All that is on him, by itself on a layer the torch throws no shadow of. What he takes in hand later is found within half a second.
func _his_own(h: Hero, on: bool) -> void:
	for m: GeometryInstance3D in h.fig.find_children("*", "GeometryInstance3D", true, false): m.layers = HIS if on else 1

## The light of the hour as it is under the rock (src/sky.gd asks for it before it hands it on): the sun only where it falls in by the oak, all else out of the picture worked out beforehand.
static func shade(now: Dictionary) -> void:
	var n: float = now.night
	day = 0.10 + 0.90 * (1.0 - n)
	var c := Color("b4c8ff" if n > 0.6 else "fff0cf").srgb_to_linear()
	now.d = SUN
	now.sunDir = SUN
	now.sun = Vector3(c.r, c.g, c.b) * 7.0 * maxf(0.03, 1.0 - n)
	var up := Color("a9b6c4").srgb_to_linear()
	var down := Color("8a8078").srgb_to_linear()
	now.hs = Vector3(up.r, up.g, up.b) * 0.03
	now.hg = Vector3(down.r, down.g, down.b) * 0.03
	var air := Color("070a0e").srgb_to_linear()
	now.fogC = Vector3(air.r, air.g, air.b)
	for k: String in ["skyTop", "skyHor", "cloud", "belt"]: now[k] *= lerpf(1.0, Sky3.DARK.far, n)      # the sky over the opening is as dark as it is outside (Sky3._darken)
	now.fogD = 0.011
	now.bounce = Vector3.ZERO
	now.rays = 0.0

# ---------------------------------------------------------------- made when he first goes in

func _make() -> void:
	if room: return
	_have()
	room = Node3D.new()
	room.visible = false
	room.position = AT
	add_child(room)
	_light_map()
	rock_mat = ShaderMaterial.new()
	rock_mat.shader = load("res://shaders/cave_rock.gdshader")
	var p: Dictionary = _plain.pool
	rock_mat.set_shader_parameter("pool", Vector4(AT.x + p.x, AT.y + p.y, AT.z + p.z, (p.rx + p.rz) / 2.0))
	for k in ["kinds", "lies"]: rock_mat.set_shader_parameter(k, ImageTexture.create_from_image(_res.get_meta(k)))
	rock_mat.set_shader_parameter("plan", Vector4(AT.x + _corner.x, AT.z + _corner.z, _n.x * _cell, _n.z * _cell))
	rock_mat.set_shader_parameter("under", AT.y)
	rock_mat.set_shader_parameter("open", open(1))
	if Waters.at_home(): rock_mat.set_shader_parameter("ashore", ashore())
	var by := AABB(Vector3(_plain.pool.x - 21.0, _plain.pool.y - 1.0, _plain.pool.z - 21.0), Vector3(42, 30, 38))
	for m: ArrayMesh in _res.get_meta("rock"):
		var mi := _part(m, rock_mat, true)
		if not m.get_aabb().intersects(by): mi.layers = ELSEWHERE
	var stone := Data.shader("thing", "", ["GRAIN .25", "INK .8"])
	_part(_res.get_meta("hard"), stone, true)
	_part(_res.get_meta("small"), stone, false).layers = ELSEWHERE
	_part(_res.get_meta("thin"), Data.shader("thing", "cull_disabled", ["SWAY .10", "GRAIN .15", "INK .7"]), true)
	for k in ["claw", "runes", "print", "hand", "drawn", "scratch", "soot"]:
		var mat := ShaderMaterial.new()
		mat.shader = load("res://shaders/cave_mark.gdshader")
		mat.set_shader_parameter("mark", ImageTexture.create_from_image(_res.get_meta(k + "_picture")))
		_part(_res.get_meta(k), mat, false)
		marks.append(mat)
	_mouth_within()
	_fill()
	_edge()
	dress = CaveDress.new()
	dressed = dress.make(room, _res)
	_beads()
	life.make(room, _plain)
	deep.make(room, _plain)
	small = CaveSmall.new()
	small.make(room, _plain, _res, life)

## Where the ice shines on the rock beside it (x, z, how wide): only in the north (stair.gd).
func ice() -> Vector4: return Vector4.ZERO

## Whether the sky is seen from in there: over the oak at home, nowhere in the north (stair.gd).
func _open_air() -> bool: return Waters.at_home()

## Whether day comes in at one of the four places where it may (cave.json): 1 the pool, 2 the black water. The mountain is whole over both; what the water throws up on the rock is his torch's.
static func open(i: int) -> float: return 0.0 if _plain.holes[i].n == "none" else 1.0

static func ashore() -> Vector4: return Vector4(AT.x + SHORE.x, AT.y + _plain.water.y + 1.0, AT.z + SHORE.y, SHORE_WIDE)

## What is this cave's own; the other waters' put their own in its place (stair.gd).
func _fill() -> void:
	_green()
	_over_him()
	_bent_oak()
	_dead_man()
	_mushrooms()
	_bones()

func _part(m: Mesh, mat: Material, casts: bool) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.material_override = mat
	if not casts: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	room.add_child(mi)
	return mi

## The daylight worked out beforehand, as two pictures in depth.
func _light_map() -> void:
	var L: Dictionary = _plain.light
	var S: Dictionary = _plain.sunlit
	var put := func(k: String, v: Variant) -> void: RenderingServer.global_shader_parameter_set(k, v)
	var a := ImageTexture3D.new()
	var ims: Array[Image] = []
	ims.assign(_res.get_meta("light"))
	a.create(Image.FORMAT_RGBA8, int(L.n[0]), int(L.n[1]), int(L.n[2]), false, ims)
	var b := ImageTexture3D.new()
	var ims2: Array[Image] = []
	ims2.assign(_res.get_meta("sunlit"))
	b.create(Image.FORMAT_R8, int(S.n[0]), int(S.n[1]), int(S.n[2]), false, ims2)
	Main.it.keep.append_array([a, b])
	put.call("uCv", a)
	put.call("uCvS", b)
	put.call("uCvA", AT + _corner)
	put.call("uCvB", Vector3(L.n[0], L.n[1], L.n[2]) * float(L.s))
	put.call("uCvC", Vector3(S.n[0], S.n[1], S.n[2]) * float(S.s))

func _mouth_within() -> void:
	var q := QuadMesh.new()
	q.size = Vector2(9.0, 7.5)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/cave_day.gdshader")
	mat.set_shader_parameter("view", view.get_texture() if view else null)
	_part(q, mat, false).position = Vector3(0, 2.6, -4.5)

## A thing that stands in it: its foot at the floor, or at y.
func _one(n: String, x: float, z: float, size := 1.0, yaw := 0.0, y := NAN) -> MeshInstance3D:
	if not Things.has(n): return null
	var m := Main.it.things.one(n)
	m.position = Vector3(x, height(AT.x + x, AT.z + z) - AT.y if is_nan(y) else y, z)
	m.rotation.y = yaw
	m.scale = Vector3.ONE * size
	room.add_child(m)
	return m

## Ferns and small green things where the day reaches.
func _green() -> void:
	var L: Array = _plain.fern
	for i in L.size():
		var q: Array = L[i]
		var n := "flower_%d" % (i % 3) if i % 7 == 3 else "tallGrass_%d" % (1 + i % 3) if i % 5 == 1 else "fern_%d" % (1 + i % 3)
		_one(n, q[0], q[2], q[3] * (1.05 if n.begins_with("fern") else 0.9), i * 2.4, q[1] - 0.05)

## And round the opening over the oak, where he sees them from below against the sky.
func _over_him() -> void:
	for q: Array in _plain.get("rim", []):
		var m := _one(["tallGrass_%d", "fern_%d", "birch_%d"][int(q[5])] % (1 + absi(int(q[0] * 7.0)) % 3), q[0], q[2], q[4], q[3] * 3.0, q[1] - 0.06)
		if m and q[5] < 2: m.basis = Basis(Vector3(-sin(q[3]), 0, cos(q[3])), 0.45) * m.basis      # they lean in over it
		if not m: continue
		m.layers = ELSEWHERE
		_leaves.append(m)

## The great bones by the old bed and along the way.
func _bones() -> void:
	var b: Dictionary = _plain.bed
	for q: Array in [["bones_1", b.x - 4.4, b.z + 2.4, 1.7], ["bones_2", b.x - 3.0, b.z + 4.4, 1.9], ["bones_2", b.x + 3.4, b.z + 4.0, 1.4], ["bones_2", 68.4, 76.6, 1.8],
			["bones_1", 68.2, 81.4, 1.6], ["bones_1", 4.2, 95.6, 1.3], ["bones_2", 12.5, 58.5, 1.1]]:
		_one(q[0], q[1], q[2], q[3], q[1] * 3.0)
	traces = [[b.x, b.z, 5.0], [69.1, 78.6, 3.2], [b.x, b.z, 4.8], [67.6, 63.4, 2.4], [-4.9, 90.5, 3.0], [-2.8, 54.4, 3.5]]      # the last two: the red figures, and Hogni's fire while nobody has found him

## By night the leaves up there are blue-grey as those of the woods are, not the green they have by day.
func _by_night() -> void:
	var c := Color.WHITE.lerp(Color(0.40, 0.55, 0.86), clampf((1.0 - day) / 0.9, 0.0, 1.0))
	if c.is_equal_approx(_leaf): return
	_leaf = c
	for m in _leaves: m.set_instance_shader_parameter("tint", Vector4(c.r, c.g, c.b, 1.0))

## An oak of the woods bent twice, as it felt its way up to the day.
func _bent_oak() -> void:
	const TALL := 10.6
	var o: Dictionary = _plain.oak
	var a := Data.mesh("oak_2").surface_get_arrays(0)
	var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var top := 0.0
	for v in V: top = maxf(top, v.y)
	var k := TALL / top
	var bent := func(v: Vector3) -> Vector3:
		var h := maxf(0.0, v.y * k)
		var t := h / TALL
		var out := Vector3(2.5 * sin(minf(1.0, t * 1.7) * 3.14) * (1.0 - t * 0.55) + 2.9 * t * t, v.y * k, -1.5 * sin(minf(1.0, t * 1.25) * 3.14) - 2.0 * t * t)
		return out + Vector3(v.x, 0, v.z) * 0.92 * k
	for i in V.size(): V[i] = bent.call(V[i])
	a[Mesh.ARRAY_VERTEX] = V
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Data.mesh("oak_2").surface_get_format(0) & ~Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
	var tree := _part(m, Main.it.things.mats.tree, true)
	tree.position = Vector3(o.x, o.y - 0.35, o.z)
	_leaves.append(tree)
	oak_solid = [AT.x + o.x, AT.z + o.z, 0.62, AT.y + o.y + 6.0, -99.0, "cave", 0]

## Hogni, sitting with his back to the rock, his face to what he had come for.
func _dead_man() -> void:
	var q: Dictionary = _plain.hogni
	man = Fig.person({"wear": ["head_m2", "head_m2_hair", "tunicB", "tunicB_trim", "trousers", "boots", "arms", "cloak", "cloak_trim"],
		"tint": {"head_m2": Color(0.70, 0.86, 0.92), "arms": Color(0.68, 0.83, 0.88), "head_m2_hair": Color(0.62, 0.74, 0.86), "tunicB": Color("6a6152"), "cloak": Color("57504a"), "trousers": Color("5f584c")}})
	room.add_child(man)
	man.position = Vector3(q.x, q.y - 0.42, q.z)
	man.rotation.y = q.yaw
	man.play_at("sit", 0.01, 0.0)
	man.low.mix("sit", 0.0, 1.0, 1000.0)   # not by man.tick: that leaves one who is out of sight as he was, and the room is still hidden here
	man.sample()
	man.write()
	var head := man.sk.find_bone("Head")
	if head >= 0: man.sk.set_bone_pose_rotation(head, man.sk.get_bone_pose_rotation(head) * Quaternion(Vector3.RIGHT, 0.5))
	_lay_cloak(man.sk)
	if Play.S.c1.get("adze"): return
	var s := sin(float(q.yaw))
	var c := cos(float(q.yaw))
	adze = _one("adze", q.x + c * 0.62 + s * 0.35, q.z - s * 0.62 + c * 0.35, 1.0, q.yaw + 1.2)
	if adze:
		adze.position.y += 0.05
		adze.rotation.z = 1.5

## The necklace somebody's mother threw here (the small quest "Lost on purpose"; Robin, 2026-12-29: "Find the lost necklace in the cave * You keep the necklace"): at the edge of the pool in the second hall, three
## steps off the way to Hogni, by the prints of bare feet, caught on a stone there. Until 2026-12-30 it lay on the shore of the black water under the rope bridge (Robin: "I couldnt find the necklace in the cave"). Asked for or not, it lies there.
const BEADS := Vector2(66.0, 64.4)
const CAUGHT := 0.86             ## how high on that stone

func _beads() -> void:
	if not Waters.at_home(): return
	var foot := height(AT.x + BEADS.x, AT.z + BEADS.y) - AT.y
	var T: PackedFloat32Array = _res.get_meta("lay")["cave_mite_2"].slice(0, 16)      # the stone: one more like those that stand about, a little higher
	for q: Array in [[0, 1.1], [1, 0.0], [2, 0.0], [3, BEADS.x], [4, 0.0], [5, 1.12], [6, 0.0], [7, foot], [8, 0.0], [9, 0.0], [10, 1.1], [11, BEADS.y]]: T[q[0]] = q[1]
	dress._kind(dressed, "cave_mite_2", T)
	dress.solids.append([AT.x + BEADS.x, AT.z + BEADS.y, 0.32, AT.y + foot - 0.5, AT.y + foot + 1.1, "cave", 0])
	if Play.S.did.has("seen:necklace"): return
	beads = _one("necklace", BEADS.x, BEADS.y, 1.6)
	if beads == null: return
	# round it, lower on the side he comes by
	var out := Vector3(6.0, 0.0, -4.4).normalized()
	var lie := deg_to_rad(28.0)
	var up := (-out * cos(lie) + Vector3.UP * sin(lie)).normalized()
	var front := (out * sin(lie) + Vector3.UP * cos(lie)).normalized()
	beads.basis = Basis(up.cross(front), up, front) * Basis.from_scale(Vector3.ONE * 1.6)
	beads.position = Vector3(BEADS.x, foot + CAUGHT, BEADS.y) - beads.basis * Vector3(0.0, 0.087, 0.0)
	_glint = MeshInstance3D.new()
	var m := QuadMesh.new()
	m.size = Vector2(0.36, 0.36)
	_glint.mesh = m
	var g := GradientTexture2D.new()      # a small star, only as light catches metal
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.5)
	g.fill_to = Vector2(1.0, 0.5)
	g.gradient = Gradient.new()
	g.gradient.offsets = PackedFloat32Array([0.0, 0.10, 0.34, 1.0])
	g.gradient.colors = PackedColorArray([Color(1, 0.96, 0.84, 1), Color(1, 0.90, 0.66, 0.5), Color(1, 0.8, 0.5, 0.08), Color(1, 0.8, 0.5, 0)])
	var s := StandardMaterial3D.new()
	s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	s.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	s.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	s.billboard_keep_scale = true
	s.albedo_texture = g
	_glint.material_override = s
	_glint.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	room.add_child(_glint)
	_glint.position = beads.basis * Vector3(0.0, -0.05, 0.02) + beads.position + out * 0.10
	_glint.visible = false

## Every fifth second or so, for the third of one; for him who has been asked to find it, every other.
func _gleam(torch: Vector4) -> void:
	if beads == null or not beads.visible: return
	var u := fmod(Main.it.sky.time, 2.1 if Tasks.state("necklace") == "open" else 4.7) / 0.42
	var near := torch.w > 0.0 and Vector2(torch.x - AT.x - BEADS.x, torch.z - AT.z - BEADS.y).length() < 26.0
	_glint.visible = near and u < 1.0
	if _glint.visible: _glint.scale = Vector3.ONE * maxf(0.05, sin(PI * u))

func _take_beads() -> void:
	if not Play.room("amberNecklace"): return
	Play.converse("", Text.lines("line.cave.necklace"), func() -> void:
		if Play.S.did.has("seen:necklace") or not Play.room("amberNecklace"): return
		beads.visible = false
		_glint.visible = false
		Play.did("seen:necklace")
		Play.give("amberNecklace")
		Snd.say("take", 0.7, 1.2)
		Play.save())

## His cloak does not swing any more: down over his bent back, and the hem out on the ground behind him.
static func _lay_cloak(sk: Skeleton3D) -> void:
	for side: String in ["L", "M", "C", "R"]:
		for i in 3:
			var b := sk.find_bone("cape%s%d" % [side, i + 1])
			if b < 0: break
			var next := sk.find_bone("cape%s%d" % [side, i + 2]) if i < 2 else -1
			var along: Vector3 = sk.get_bone_rest(next).origin if next >= 0 else sk.get_bone_rest(b).origin
			var now := sk.get_bone_global_pose(b).basis.get_rotation_quaternion()
			var lies: Vector3 = [Vector3(0, -1.0, -0.30), Vector3(0, -1.0, -0.42), Vector3(0, -0.34, -1.0)][i].normalized()
			var over := sk.get_bone_global_pose(sk.get_bone_parent(b)).basis.get_rotation_quaternion()
			sk.set_bone_pose_rotation(b, (over.inverse() * Quaternion((now * along).normalized(), lies) * now).normalized())

## Which mushrooms he has picked, and when.
func _kept() -> Dictionary: return Play.S.c1.get_or_add("shr", {})

func _mushrooms() -> void:
	var gone := _kept()
	var L: Array = _plain.mushroom
	for i in L.size():
		var q: Array = L[i]
		var g := Node3D.new()
		room.add_child(g)
		var parts := [_one("caveMush_%d" % (1 + i % 2), q[0], q[2], 1.35, i * 1.7, q[1] - 0.02)]
		for k in 2:
			var a := i * 2.4 + k * 2.6
			parts.append(_one("caveMush_%d" % (1 + (i + k) % 2), q[0] + cos(a) * 0.5, q[2] + sin(a) * 0.5, 0.55 + 0.12 * (i % 3), a))
		for m: Node in parts:
			if m: m.reparent(g, false)
		g.visible = not gone.has(str(i))
		mushrooms.append({"i": i, "x": AT.x + q[0], "z": AT.z + q[2], "m": g})

## What stops him: the line where the floor ends.
func _edge() -> void:
	var E: PackedFloat32Array = _res.get_meta("edge")
	for i in range(0, E.size(), 5): walls.append([AT.x + E[i], AT.z + E[i + 1], AT.x + E[i + 2], AT.z + E[i + 3], 0.05, AT.y + 99.0, AT.y + E[i + 4], false])
	# the hand ropes of the bridge: they hold him, unless he leaps over
	const PARTS := 10
	for i in PARTS if not _bridge.is_empty() else 0:
		var a := lerpf(_bridge.x0, _bridge.x1, float(i) / PARTS)
		var b := lerpf(_bridge.x0, _bridge.x1, float(i + 1) / PARTS)
		var y := deck(AT.x + (a + b) / 2.0, AT.z + _bridge.z)
		for side: float in [-1.0, 1.0]:
			var z: float = AT.z + _bridge.z + side * (_bridge.w + 0.22)
			walls.append([AT.x + a, z, AT.x + b, z, 0.05, y + 1.25, y - 0.5, false])

## What stands from a to b, so thick to each side and from one height to the other, leaves less room round it.
func _takes_room(a: Vector2, b: Vector2, r: float, top: float, bottom: float) -> void:
	var o := Vector2(AT.x + _fx, AT.z + _fz)
	a = (a - o) / _fs
	b = (b - o) / _fs
	r /= _fs
	var far := r + 0.8 / _fs
	for j in range(maxi(0, floori(minf(a.y, b.y) - far)), mini(_fh, ceili(maxf(a.y, b.y) + far) + 1)):
		for i in range(maxi(0, floori(minf(a.x, b.x) - far)), mini(_fw, ceili(maxf(a.x, b.x) + far) + 1)):
			var k := j * _fw + i
			if _room[k] <= 0.0: continue
			var y := stands(o.x + i * _fs, o.y + j * _fs)
			if y > top or y + 0.93 < bottom: continue      # it goes over that one, or under it
			var q := Vector2(i, j)
			_room[k] = minf(_room[k], (q.distance_to(Geometry2D.get_closest_point_to_segment(q, a, b)) - r) * _fs)

## The squares a wolf can go over, of half a metre: those with room for its body between the rock and what stands on the floor. Without the stones it ran on the spot against one, and he
## and it stood an hour at either side of it.
func _squares() -> void:
	_room = _wide.duplicate()
	if not _bridge.is_empty():
		for j in range(floori((_bridge.z - _bridge.w - _fz) / _fs), ceili((_bridge.z + _bridge.w - _fz) / _fs) + 1):
			for i in range(floori((_bridge.x0 - _fx) / _fs), ceili((_bridge.x1 - _fx) / _fs) + 1):
				if deck(AT.x + _fx + i * _fs, AT.z + _fz + j * _fs) == -INF: continue
				_room[j * _fw + i] = 1.0
	for q: Array in Things.solids:
		if q[0] > Land.UNDER: _takes_room(Vector2(q[0], q[1]), Vector2(q[0], q[1]), q[2], q[3] - 0.3, q[4])
	for w: Array in walls:      # the ice, and the ropes of the bridge; the line where the floor ends is in the floor's own measure
		if w[5] < AT.y + 90.0: _takes_room(Vector2(w[0], w[1]), Vector2(w[2], w[3]), 0.05, w[5] - 0.2, w[6])
	_grid = AStarGrid2D.new()
	_grid.region = Rect2i(0, 0, _fw / 2, _fh / 2)
	_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_grid.update()
	_mid.resize((_fw / 2) * (_fh / 2))
	for j in _fh / 2:
		for i in _fw / 2:
			var k := j * 2 * _fw + i * 2
			var best := k
			for n: int in [k + 1, k + _fw, k + _fw + 1]: if _room[n] > _room[best]: best = n
			_mid[j * (_fw / 2) + i] = best
			if _room[best] < FITS or _high[best] < ABYSS and deck(AT.x + _fx + (best % _fw) * _fs, AT.z + _fz + (best / _fw) * _fs) == -INF: _grid.set_point_solid(Vector2i(i, j))

# ---------------------------------------------------------------- the wolves

func _settle() -> void:
	var dead: Dictionary = Play.S.c1.get_or_add("wolves", {})
	_day = int(Play.S.day.n)
	wolves = wolves.filter(func(q: Dictionary) -> bool: return is_instance_valid(q.b))      # one that has lain long enough is gone
	for i in HOLD.size():
		if wolves.any(func(q: Dictionary) -> bool: return q.i == i and (q.b.alive or Beasts.list.has(q.b) and q.b.d < NEW)): continue
		if wolves and Vector2(Main.it.hero.p.x - AT.x - HOLD[i][0], Main.it.hero.p.z - AT.z - HOLD[i][1]).length() < NEW: continue      # none stands up before his eyes
		if dead.has(str(i)) and int(Play.S.day.n) - int(dead[str(i)]) < BACK: continue
		var x: float = AT.x + HOLD[i][0]
		var z: float = AT.z + HOLD[i][1]
		var b := Beasts.make("wolf", x, z, {"once": true, "home": 2.5, "leash": 30.0, "see": 9.0, "cave": true, "den": [[x, z]]})
		wolves = wolves.filter(func(q: Dictionary) -> bool: return q.i != i)
		wolves.append({"b": b, "i": i, "told": false})
	for P: Array in PACKS:
		var L := wolves.filter(func(q): return P.has(q.i)).map(func(q): return q.b)
		for b: Foe in L: b.pack = L

# ---------------------------------------------------------------- each frame

static func tick(dt: float) -> void:
	if it: it._tick(dt)

func _tick(dt: float) -> void:
	var h: Hero = Main.it.hero
	var p := h.p
	if not _on:
		var d := Vector2(p.x - MOUTH.x, p.z - MOUTH.z).length()
		if d < 90.0: _ask()
		if d > 4.0: _armed = true
		elif _armed and d < 1.0 and p.z < MOUTH.z - 0.25 and not Play.S.aboard: enter()
		return
	eye = minf(1.0, eye + dt / 3.2)
	if _bridge.is_empty(): _under_it = false
	elif _under_it: _under_it = p.y < AT.y + minf(_bridge.y0, _bridge.y1) - _bridge.sag - 0.6
	else: _under_it = p.y < maxf(deck(p.x, p.z), AT.y + minf(_bridge.y0, _bridge.y1) - _bridge.sag) - 1.0
	RenderingServer.global_shader_parameter_set("uCvK", Vector2(day, 0.30 + 0.70 * eye * eye * (3.0 - 2.0 * eye)))
	var torch := Vector4(h.lamp.global_position.x, h.lamp.global_position.y, h.lamp.global_position.z, BeltLamp.light(h))
	rock_mat.set_shader_parameter("torch", torch)
	for m in marks: m.set_shader_parameter("torch", torch)
	for m in dress.mats: m.set_shader_parameter("torch", torch)
	Snd.around({"cave": "troll", "trees": 0.0, "shore": 0.0, "night": 0.0, "dusk": 0.0, "fire": 0.0, "torch": h.torch_on, "wind": 0.0, "brook": 0.0, "aboard": false, "sail": 0.0, "fells": 0.0})
	_by_night()
	if _open_air(): Main.it.sky.dome.transform = Transform3D(Basis.from_scale(Vector3.ONE * SKY), Main.it.cam.global_position * (1.0 - SKY))
	_ways.clear()
	_look_him -= dt
	if _look_him < 0.0:
		_look_him = 0.5
		_his_own(h, true)
	life.tick(dt, h, torch, day)
	deep.tick(dt, h, torch)
	small.tick(dt, h, torch)
	for q: Dictionary in wolves:
		if not q.told and not q.b.alive:
			q.told = true
			_slain(q)
	if _day >= 0 and int(Play.S.day.n) != _day: _settle()      # morning has come while he is in there
	_traces(dt, p)
	_gleam(torch)
	_more(dt, p, torch)
	if p.z < AT.z - 1.6: leave()

func _slain(q: Dictionary) -> void: Play.S.c1.wolves[str(q.i)] = int(Play.S.day.n)

## What else goes on in it, in the other waters' caves.
func _more(_dt: float, _p: Vector3, _torch: Vector4) -> void: pass

## Each trace says its own line, once.
func _traces(dt: float, p: Vector3) -> void:
	if tell > 0.0:
		tell -= dt
		if tell <= 0.0 and Play.talk == null: UI.speech(null)
		return
	var seen: Dictionary = Play.S.c1.get_or_add("tr", {})
	for i in traces.size():
		var t: Array = traces[i]
		if seen.has(str(i)) or i == 2 and not seen.has("0") or i == 5 and Play.S.c1.get("adze") or Play.talk != null or not UI.said.is_empty(): continue
		if Vector2(p.x - AT.x - t[0], p.z - AT.z - t[1]).length() > t[2]: continue
		seen[str(i)] = 1
		UI.speech("", Text.lines("line.cave.traces")[i])
		tell = 5.2
		return

# ---------------------------------------------------------------- what E does in it

static func what(add: Callable, p: Vector3) -> void:
	if not _on: return
	var near := func(x: float, z: float) -> float: return Vector2(p.x - x, p.z - z).length()
	if near.call(AT.x, AT.z - 1.5) < 3.2: add.call("Go out", AT.x, AT.y + 1.6, AT.z - 2.0, 0.4, func(): leave())
	it._what(add, p)
	for q: Dictionary in it.mushrooms:
		if q.m.visible and near.call(q.x, q.z) < 1.7: add.call("Pick the mushrooms", q.x, height(q.x, q.z) + 0.6, q.z, 0.3, it._pick.bind(q))
	if not Waters.at_home(): return
	var H := hogni()
	if not Play.S.c1.get("adze") and near.call(H.x, H.z) < 2.6: add.call("Look closer", H.x, height(H.x, H.z) + 1.3, H.z, -0.6, it._found)
	if it.beads and it.beads.visible and near.call(AT.x + BEADS.x, AT.z + BEADS.y) < 2.0:
		add.call("Pick up the necklace", AT.x + BEADS.x, height(AT.x + BEADS.x, AT.z + BEADS.y) + 1.2, AT.z + BEADS.y, -0.3, it._take_beads)
	var O := oak()
	if Play.S.c1.get("adze") and near.call(O.x, O.z) < 2.6: add.call("Climb out by the oak", O.x, height(O.x, O.z) + 1.7, O.z, 0.2, func(): leave())

func _what(_add: Callable, _p: Vector3) -> void: pass

func _pick(q: Dictionary) -> void:
	if not Play.room("mushroom"): return
	_kept()[str(q.i)] = int(Play.S.day.n)
	q.m.visible = false
	Snd.say("cut", 0.4)
	Bits.it.to_him("caveMush_1", Vector3(q.x, height(q.x, q.z) + 0.2, q.z), func(): Play.give("mushroom", 2))

func _found() -> void:
	Play.converse("", Text.lines("line.hogni.found"), func() -> void:
		if not Play.room("adze"): return
		Play.give("adze", 1)
		Play.S.c1.adze = 1
		Play.S.c1.aslak = 2
		if adze: adze.visible = false
		Play.save()
		UI.dirty())

static func regrow() -> void:
	if it == null: return
	var gone := it._kept()
	for k: String in gone.keys():
		if int(Play.S.day.n) - int(gone[k]) < REGROW: continue
		gone.erase(k)
		for q: Dictionary in it.mushrooms:
			if str(q.i) == k: q.m.visible = true

# ---------------------------------------------------------------- for the maps

## Its floor as a sheet: way holds n.x by n.y places, step metres apart from corner (x, z on), each how far in from the floor's edge it lies, under nought in the rock.
## null until the cave has been read.
## The abyss is no floor on them, but the bridge over it is.
static func chart() -> Variant:
	if _fw == 0: return null
	var W := _wide.duplicate()
	for k in W.size():
		if _high[k] < ABYSS: W[k] = 0.4 if deck(AT.x + _fx + k % _fw * _fs, AT.z + _fz + k / _fw * _fs) > -INF else -0.6
	# no more of the rock round it than a sheet needs
	var a := Vector2i(_fw, _fh)
	var b := Vector2i.ZERO
	for k in W.size():
		if W[k] <= 0.0: continue
		a = a.min(Vector2i(k % _fw, k / _fw))
		b = b.max(Vector2i(k % _fw, k / _fw))
	a = (a - Vector2i(12, 12)).max(Vector2i.ZERO)
	b = (b + Vector2i(13, 13)).min(Vector2i(_fw, _fh))
	var cut := PackedFloat32Array()
	for j in range(a.y, b.y): cut.append_array(W.slice(j * _fw + a.x, j * _fw + b.x))
	return {"corner": Vector2(AT.x + _fx + a.x * _fs, AT.z + _fz + a.y * _fs), "step": _fs, "n": b - a, "way": cut}
