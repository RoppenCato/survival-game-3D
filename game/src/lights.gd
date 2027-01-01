class_name Lights
extends Node3D
## Light that is not the sky's. Two things:
## The map of daylight under roofs: round the hero lies a small map of how much of the sky each spot sees, all of it in the open, and under a roof what runs in
## through doors, windows and gaps from square to square, stopped by the walls. The shaders read it (roomAt in common.gdshaderinc), so a room is bright at its door
## and dark in its corners, in the houses that stand and in what he builds himself.
## And the lamps: every fire there is may throw light, the nearest ones get one of a few real lamps; the two nearest throw shadows too.

const N := 112                    ## squares a side
const CELL := 0.5
const SIDE := N * CELL
const SWEEPS := 14                ## how many times the light is let run on
const LAMPS := 14
const SHADOWS := 2

const FIRE := Color("ffa462")      ## redder than it was: on grass it went a sharp yellow
const HEARTH := Color("ffb878")
const OIL := Color("ffc994")

static var it: Lights
static var sources: Array[Source] = []

class Source:
	var at: Vector3
	var col := HEARTH
	var e := 1.0                  ## how strong
	var day := 1.0                ## how much of it is left in full daylight
	var reach := 9.0
	var fall := 1.35              ## how fast it dies away: the great fires in the open carry further
	var under := true             ## under a roof
	var pane := false             ## what falls out of a window: it throws no shadows
	var still := false            ## daylight, which does not flicker
	var his := false              ## of a hearth or a torch the player has laid
	var on := true
	var beat := randf() * 9.0     ## no two flicker alike
	var far := 0.0
	var bare := false             ## in a lantern's own housing, which would shade all of it: it throws no shadows
	var early := 0.0              ## how early of an evening it is lit (0 to 1): the inn's and the workshops' first (_panes)
	var lead := 0.0               ## taken so many metres nearer than it is when the lamps are given out: a street's lamp goes before the window behind it

class Lamp:
	var o := OmniLight3D.new()
	var s: Source = null
	var k := 0.0                  ## fades in and out as it goes from one fire to the next

var _brand: Source
var _lantern: Source
var _day: Source                 ## what comes in through Arnor's open door
var _sill: Source                ## and at the door of the store, byre or smithy nearest him: they have no windows
var _sill_of: Variant = null
var _built := -1
var _lamps: Array[Lamp] = []
var _wait := 0.0
var _choose := 0.0
var _tex: ImageTexture
var _px := PackedFloat32Array()
var _corner := Vector2(-1e4, -1e4)
var _from := Vector3(1e9, 0, 0)
var _key := ""
var _task := -1
var _got: Array = []              ## what the worker has made: [corner, the picture]

static func tick(real: float) -> void:
	if it == null or not is_instance_valid(it):
		it = Lights.new()
		Main.it.add_child(it)
		it._begin()
	it._map(real)
	it._light(real)

func _begin() -> void:
	_px = _open_sky()
	_tex = ImageTexture.create_from_image(Image.create_from_data(N, N, false, Image.FORMAT_RGBAF, _px.to_byte_array()))
	RenderingServer.global_shader_parameter_set("uRoom", _tex)
	RenderingServer.global_shader_parameter_set("uRoomAt", Vector3(-1e4, -1e4, SIDE))
	_sources()
	_open_roofs()
	for i in LAMPS:
		var l := Lamp.new()
		l.o.shadow_enabled = false
		l.o.omni_attenuation = 1.35
		l.o.light_energy = 0.0
		l.o.visible = false
		l.o.shadow_bias = 0.06
		l.o.shadow_normal_bias = 1.0
		l.o.shadow_blur = 1.6
		add_child(l.o)
		_lamps.append(l)

func _exit_tree() -> void:
	if _task >= 0: WorkerThreadPool.wait_for_task_completion(_task)
	_task = -1

# ---------------------------------------------------------------- the lamps

static func source(at: Vector3, e: float, reach: float, col := HEARTH, day := 1.0) -> Source:
	var s := Source.new()
	s.at = at
	s.e = e
	s.reach = reach
	s.col = col
	s.day = 1.0 if at.x > Land.UNDER and not Waters.at_home() else day      # no day comes into the north's cave
	s.under = Houses.room_at(at.x, at.z) != null
	sources.append(s)
	return s

static func drop(s: Source) -> void:
	s.on = false
	sources.erase(s)

func _sources() -> void:
	sources = []
	if Waters.at_home():
		var y: Dictionary = Things.fire
		source(Vector3(y.x, y.y + 0.9, y.z), 7.0, 29.0, FIRE, 0.12).fall = 1.08
		source(Vector3(0, 4.5, 12), 1.0, 9.0).under = true
	for f: Dictionary in Village.fires:
		if f.get("big"): source(Vector3(f.x, f.y + 0.95, f.z), 7.0, 29.0, FIRE, 0.12).fall = 1.08
		else: source(Vector3(f.x, f.y + f.high + 0.55, f.z), f.get("e", 1.5 if f.size > 0.5 else 1.0), f.get("reach", 9.5), HEARTH, 0.75)
	for i in Things.count("lanternWall"):
		var l: Transform3D = Things.thing("lanternWall", i).at
		if not Things.thing("lanternWall", i).shown: continue
		source(l * Vector3(0, -0.2, 0.5), 1.6, 11.0, OIL, Waters.it.get("lamps", 0.0))      # the north burns them by day too
	_panes()
	_brand = source(Vector3(-2.75, 5.35, 24.2), 2.2, 13.0, HEARTH, 0.8)
	_lantern = source(Village.LANTERN + Vector3(0, -0.2, -0.5), 1.2, 9.0, OIL, 0.8)
	_day = source(Vector3(0.6, 4.9, 27.7), 1.5, 10.0, Color("fff0d8"), 1.0)
	_sill = source(Vector3.ZERO, 1.3, 6.5, Color("fff0d8"), 1.0)
	_sill_of = null
	for s: Source in [_day, _sill]: s.still = true
	for s: Source in [_brand, _lantern, _day, _sill]:
		s.under = true
		s.on = false
	for f: Dictionary in Village.lamps:
		var s := source(Vector3(f.x, f.y + 0.10, f.z), f.get("e", 0.55), f.get("reach", 6.0), FIRE if f.get("size", 0.0) > 0.4 else HEARTH if f.get("warm") else OIL, 0.0 if f.get("night") else 0.7)
		if f.has("under"): s.under = f.under
		if f.get("night"): s.lead = 16.0
		s.early = f.get("early", 0.0)
		s.bare = f.get("night", 0.0) > 0.0 and f.get("size", 0.0) <= 0.4
	for f: Dictionary in Data.home().get("panes", []):      # the windows of the houses that come whole shine by themselves (tools/world/buildings.py, of_kit); here is their light on the ground
		var s := source(Vector3(f.x + sin(f.a) * 1.6, f.y - 0.45, f.z + cos(f.a) * 1.6), 0.8, 7.0, OIL, 0.0)
		s.under = false
		s.pane = true
		s.early = f.get("early", 0.0)

## Of an evening a skin is hung in the windows of the houses folk live in, and the hearth shines through it: warm squares seen from far off, each with its own light on the ground before it (mine).
## Not all at once: early (0 to 1) is how long before dark, and how long into the morning, it shines; a town's maker says it house by house (dressing.py), the villages' windows by where they are.
func _panes() -> void:
	var at: Array[Transform3D] = []
	var early := PackedFloat32Array()
	for k in ["bWindow_1", "bWindow_2"]:
		for i in Things.count(k):
			var t: Transform3D = Things.thing(k, i).at
			var inside := t * Vector3(0, 1.6, -0.8)
			var r: Variant = Houses.room_at(inside.x, inside.z)
			if r == null or r.get("lot") and r.lot.get("ruin"): continue
			at.append(t)
			early.append(_when(t.origin.x, t.origin.z))
			before_window(t).early = early[-1]
	var told: bool = Data.home().get("lit", []).any(func(f: Dictionary) -> bool: return f.has("early"))
	for f: Dictionary in Data.home().get("lit", []):        # and those of the houses that are one shape: {x, y, z: its middle, a, w, h}
		var b := Basis(Vector3.UP, f.a).scaled_local(Vector3(f.w / 0.94, f.h / 0.78, 1.0))
		at.append(Transform3D(b, Vector3(f.x, f.y, f.z) - b * Vector3(0, 1.61, -0.05)))      # 3 cm out from the middle of the wall: in the shape for afar a dark plane stands there, and from 40 m every window was unlit
		early.append(f.get("early", 0.0) if told else _when(f.x, f.z))
	add_child(window_panes(at, early))

## How far a window that is lit so early (0 to 1) has come by now. shaders/pane.gdshader has the same sum.
static func dusk(early: float, night: float) -> float:
	var from := 0.003 + 0.30 * pow(1.0 - early, 1.8)
	return smoothstep(from, from * 1.25 + 0.009, night)

## A third of a village's windows are lit by half past seven, the last ones at nightfall.
static func _when(x: float, z: float) -> float: return 0.45 + 0.5 * fposmod(x * 0.377 + z * 0.713, 1.0)

## Windows that shine at night, seen from outside; and the light that falls out of one on the ground before it (hearths.gd has them for what he builds).
static func window_panes(at: Array[Transform3D], early := PackedFloat32Array()) -> MultiMeshInstance3D:
	var q := QuadMesh.new()
	q.size = Vector2(0.94, 0.78)
	q.center_offset = Vector3(0, 1.61, -0.02)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = q
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/pane.gdshader")
	n.material_override = m
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lay_panes(n, at, early)
	return n

static func lay_panes(n: MultiMeshInstance3D, at: Array[Transform3D], early := PackedFloat32Array()) -> void:
	n.multimesh.instance_count = at.size()
	for i in at.size():
		n.multimesh.set_instance_transform(i, at[i])
		n.multimesh.set_instance_custom_data(i, Color(early[i] if i < early.size() else 0.5, 0.0, 0.0))

static func before_window(t: Transform3D) -> Source:
	var s := source(t * Vector3(0, 1.15, 2.1), 1.0, 9.0, OIL, 0.0)
	s.under = false
	s.pane = true
	return s

## The hearths and torches he has laid himself, looked through again when something has been built or taken.
func _his() -> void:
	if Build.version == _built: return
	_built = Build.version
	for s: Source in sources.duplicate():
		if s.his: drop(s)
	for f: Dictionary in Build.fires():
		var s := source(Vector3(f.x, f.y + f.at + f.size * 0.6, f.z), 1.5 if f.hearth or f.lamp else 1.2, 12.0 if f.lamp else 9.5, HEARTH if f.hearth else OIL if f.lamp else FIRE, 0.0 if f.lamp else 0.6)
		s.bare = f.lamp      # its own housing would shade all of it
		s.his = true
		s.under = Build.ceiling(f.x, f.z, f.y + 0.4) < 1e8 or Houses.room_at(f.x, f.z) != null
	Forge.lights()

func _light(real: float) -> void:
	var eye: Vector3 = Main.it.hero.p if not Main.it.free_eye else Main.it.cam.global_position
	_choose -= real
	if _choose <= 0.0:
		_choose = 0.25
		_his()
		_brand.on = Village.it._brand != null and Village.it._brand.visible
		_lantern.on = _brand.on
		_day.on = Houses.rooms.has(Houses.arnors) and Main.it.sky.now.night < 0.9
		_day.e = 1.5 * (1.0 - Main.it.sky.now.night)
		_at_door(eye)
		_pick(eye)
	var night: float = Main.it.sky.now.night
	var t: float = Main.it.clock
	for l in _lamps:
		var s := l.s
		if s == null: continue
		l.k = move_toward(l.k, 1.0 if s.on and s.far < 1e8 else 0.0, real * 2.5)
		if l.k <= 0.0 and not (s.on and s.far < 1e8):
			l.s = null
			l.o.visible = false
			continue
		var a := t * 6.0 + s.beat
		var beat := 1.0 if s.still else 0.90 + 0.10 * sin(a * 1.7) * sin(a * 0.93 + 1.0) + 0.05 * sin(a * 3.1)
		l.o.light_energy = s.e * lerpf(s.day, 1.0, night if s.early == 0.0 else maxf(night, 0.45 * dusk(s.early, night))) * beat * l.k
		l.o.visible = l.o.light_energy > 0.002      # a lantern by day costs the card nothing
		l.o.position = s.at + Vector3(sin(a * 0.71) * 0.02, sin(a * 1.13) * 0.025, cos(a * 0.83) * 0.02)

## By day the light falls in at the door, warm on the floor and the walls about it. It goes to the next house when it has gone out at the last.
func _at_door(eye: Vector3) -> void:
	var best: Variant = null
	var least := 8.0
	for r: Dictionary in Houses.rooms:
		if absf(r.x0 - eye.x) > 24.0 or absf(r.z0 - eye.z) > 24.0 or r.get("lot") == null or r.lot.get("win") or not r.lot.get("door"): continue
		var d := Vector2(r.lot.door.x - eye.x, r.lot.door.z - eye.z).length()
		if d < least:
			least = d
			best = r
	if best != null and best != _sill_of and _lamps.all(func(l): return l.s != _sill):
		_sill_of = best
		var o: Dictionary = best.lot.door
		_sill.at = Vector3(lerpf(o.x, (best.x0 + best.x1) / 2.0, 0.25), o.y + 1.75, o.z - 0.75)
		if best.has("a"):
			var q := Houses.into(best, o.x, o.z)
			q = Houses.out_of(best, lerpf(q.x, (best.x0 + best.x1) / 2.0, 0.25), q.y - 0.75)
			_sill.at = Vector3(q.x, o.y + 1.75, q.y)
	_sill.on = best != null and best == _sill_of and Main.it.sky.now.night < 0.9
	_sill.e = 1.9 * (1.0 - Main.it.sky.now.night)

## The nearest fires get the lamps; one that has a lamp keeps it while it is among them.
func _pick(eye: Vector3) -> void:
	var near: Array[Source] = []
	for s in sources:
		s.far = 1e9 if not s.on or s.day <= 0.0 and Main.it.sky.now.night <= 0.0 else maxf(0.0, s.at.distance_to(eye) - maxf(s.lead, 6.0 if s.e > 2.0 else 0.0))      # what burns by night only takes no lamp by day
		if s.far < (45.0 if s.pane else 75.0): near.append(s)
	near.sort_custom(func(a: Source, b: Source) -> bool: return a.far < b.far)
	for i in range(LAMPS, near.size()): near[i].far = 1e9
	for s in sources:
		if s.far >= (45.0 if s.pane else 75.0): s.far = 1e9
	near.resize(mini(near.size(), LAMPS))
	var has := {}
	for l in _lamps:
		if l.s: has[l.s] = true
	for s in near:
		if has.has(s): continue
		for l in _lamps:
			if l.s == null:
				l.s = s
				l.k = 0.0
				l.o.visible = true
				l.o.light_color = s.col
				l.o.omni_range = s.reach
				l.o.omni_attenuation = s.fall
				l.o.position = s.at
				break
	var by := near.filter(func(s: Source) -> bool: return not s.pane and not s.bare).slice(0, SHADOWS)
	for l in _lamps:
		if l.s == null: continue
		var shade: bool = l.s in by and l.s.far < 22.0
		if l.o.shadow_enabled != shade: l.o.shadow_enabled = shade
		l.o.light_specular = 0.5 if shade else 0.0 if l.s.under else 0.25    # how the shaders are told where it stands (lampAt)

# ---------------------------------------------------------------- the daylight under the roofs

static func _open_sky() -> PackedFloat32Array:
	var p := PackedFloat32Array()
	p.resize(N * N * 4)
	for i in N * N:
		p[i * 4] = 1.0
		p[i * 4 + 1] = -99.0
		p[i * 4 + 3] = -99.0
	return p

## Laid again when he has gone some way, and when a wall, a door or a roof has changed.
func _map(real: float) -> void:
	if _task >= 0:
		if not WorkerThreadPool.is_task_completed(_task): return
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
		_px = _got[1]
		_corner = _got[0]
		_tex.update(Image.create_from_data(N, N, false, Image.FORMAT_RGBAF, _px.to_byte_array()))
		RenderingServer.global_shader_parameter_set("uRoomAt", Vector3(_corner.x, _corner.y, SIDE))
	_wait -= real
	if _wait > 0.0: return
	_wait = 0.15
	var h: Vector3 = Main.it.hero.p if not Main.it.free_eye else Main.it.cam.global_position - Vector3(0, 1.4, 0)
	var shut := []
	for d in Village.doors:
		if absf(d.x - h.x) < SIDE / 2.0 and absf(d.z - h.z) < SIDE / 2.0 and not Village.lets_in(d): shut.append(d)
	var pieces := Build.pieces
	var key := "%d %d %d %d %s" % [Things.walls.size(), Houses.rooms.size(), Build.version, shut.size(), hash(shut.map(func(d: Village.Door) -> int: return d.n))]
	if key == _key and Vector2(h.x - _from.x, h.z - _from.z).length() < 7.0 and absf(h.y - _from.y) < 1.6: return
	_key = key
	_from = h
	var corner := Vector2(floorf(h.x / CELL) - N / 2, floorf(h.z / CELL) - N / 2) * CELL
	var rooms := []
	for r: Dictionary in Houses.rooms:
		var b := Houses.box(r)
		if b.end.x > corner.x and b.position.x < corner.x + SIDE and b.end.y > corner.y and b.position.y < corner.y + SIDE: rooms.append(r)
	var walls := Things.walls.duplicate()
	for d: Village.Door in shut: walls.append([d.x - 0.55 * cos(d.a), d.z + 0.55 * sin(d.a), d.x + 0.55 * cos(d.a), d.z - 0.55 * sin(d.a), 0.1, d.y + 2.2, d.y - 0.5, 0])
	var open := []
	for d in Village.doors:
		if absf(d.x - h.x) < SIDE / 2.0 - 2.0 and absf(d.z - h.z) < SIDE / 2.0 - 2.0 and Village.lets_in(d): open.append([d.x, d.z, d.a])
	var tops := _his_roofs(pieces, h, corner)
	var over := _covers.filter(func(c: Array) -> bool: return c[0].origin.x > corner.x and c[0].origin.x < corner.x + SIDE and c[0].origin.z > corner.y and c[0].origin.z < corner.y + SIDE)
	_task = WorkerThreadPool.add_task(func() -> void: _got = [corner, _under(_lay(h.y, corner, rooms, walls, tops, open), corner, over)], false, "the light under the roofs")

## Every stall, awning and open shed of this water: [where it stands, its table out of data/home/covers.json].
var _covers := []
static var _tables := {}
func _open_roofs() -> void:
	if _tables.is_empty(): _tables = Data.json("home/covers.json")
	for n: String in _tables:
		for i in Things.count(n): _covers.append([Things.xf(Things.index(n, i)), _tables[n]])

## Under a roof without walls it neither rains nor snows, but it is as light as before: how high such a roof is stands in the fourth place of a square, falling away over the squares round it as what drives in under its edge.
static func _under(out: PackedFloat32Array, corner: Vector2, covers: Array) -> PackedFloat32Array:
	const EDGE := 1.5
	for c: Array in covers:
		var at: Transform3D = c[0]
		var back := at.affine_inverse()
		var T: Array = c[1]
		var nx := int(T[2])
		var nz: int = T[3].size() / nx
		var mine := {}
		var mid := at * Vector3(T[0] + nx * 0.125, 0.0, T[1] + nz * 0.125)
		var r := Vector2(nx, nz).length() * 0.125 * at.basis.x.length()
		for j in range(maxi(1, floori((mid.z - r - corner.y) / CELL)), mini(N - 1, ceili((mid.z + r - corner.y) / CELL))):
			for i in range(maxi(1, floori((mid.x - r - corner.x) / CELL)), mini(N - 1, ceili((mid.x + r - corner.x) / CELL))):
				var p := back * Vector3(corner.x + (i + 0.5) * CELL, at.origin.y, corner.y + (j + 0.5) * CELL)
				var a := floori((p.x - T[0]) / 0.25)
				var b := floori((p.z - T[1]) / 0.25)
				if a < 0 or b < 0 or a >= nx or b >= nz or T[3][b * nx + a] <= -9999: continue
				mine[j * N + i] = at.origin.y + T[3][b * nx + a] * 0.01 * at.basis.y.length()
		for q: int in mine:
			out[q * 4 + 3] = maxf(out[q * 4 + 3], mine[q])
			for s: int in [-1, 1, -N, N, -N - 1, 1 - N, N - 1, N + 1]:
				if not mine.has(q + s): out[(q + s) * 4 + 3] = maxf(out[(q + s) * 4 + 3], mine[q] - EDGE)
	return out

## The squares under a roof he has laid himself: {square: how high the roof is}.
func _his_roofs(pieces: Array, h: Vector3, corner: Vector2) -> Dictionary:
	var tops := {}
	for p in pieces:
		if not (p.k as String).begins_with("roof") and not (p.k as String).begins_with("floor") and not (p.k as String).begins_with("found") and not (p.k as String).begins_with("ridge"): continue
		if p.y <= h.y + 1.5 or absf(p.x - h.x) > SIDE / 2.0 - 2.0 or absf(p.z - h.z) > SIDE / 2.0 - 2.0: continue
		var ci := floori((p.x - corner.x) / CELL)
		var cj := floori((p.z - corner.y) / CELL)
		for j in range(cj - 3, cj + 4):
			for i in range(ci - 3, ci + 4):
				var q := j * N + i
				if tops.has(q): continue
				var y: float = Build.ceiling(corner.x + (i + 0.5) * CELL, corner.y + (j + 0.5) * CELL, h.y + 0.4)
				if y < 1e8: tops[q] = y
	return tops

## Made by a worker: the light runs from square to square, back and forth over the map, a little less with each step; a wall between two squares lets nothing through.
static func _lay(y: float, corner: Vector2, rooms: Array, walls: Array, tops: Dictionary, open := []) -> PackedFloat32Array:
	var out := _open_sky()
	var top := {}
	for r: Dictionary in rooms:
		var b := Houses.box(r)
		for j in range(maxi(1, floori((b.position.y - corner.y) / CELL)), mini(N - 1, ceili((b.end.y - corner.y) / CELL))):
			for i in range(maxi(1, floori((b.position.x - corner.x) / CELL)), mini(N - 1, ceili((b.end.x - corner.x) / CELL))):
				var p := Houses.into(r, corner.x + (i + 0.5) * CELL, corner.y + (j + 0.5) * CELL)
				if p.x > r.x0 and p.x < r.x1 and p.y > r.z0 and p.y < r.z1: top[j * N + i] = Houses.roof_of(r, p)
	for q: int in tops:
		if q >= N and q < N * (N - 1): top[q] = tops[q]
	if top.is_empty(): return out
	var wx := PackedByteArray()          # whether the light goes from a square to the next one in x; and in z
	wx.resize(N * N)
	wx.fill(1)
	var wz := wx.duplicate()
	for w: Array in walls:
		if w[6] > y + 1.2 or w[5] < y + 1.2: continue
		var dx: float = w[2] - w[0]
		var dz: float = w[3] - w[1]
		var n := maxi(1, ceili(sqrt(dx * dx + dz * dz) / 0.12))
		for s in n + 1:
			var x: float = (w[0] + dx * s / n - corner.x) / CELL - 0.5
			var z: float = (w[1] + dz * s / n - corner.y) / CELL - 0.5
			if absf(dx) >= absf(dz) * 0.4:
				var a := roundi(x)
				var b := floori(z)
				if a >= 0 and a < N and b >= 0 and b < N: wz[b * N + a] = 0
			if absf(dz) >= absf(dx) * 0.4:
				var a := floori(x)
				var b := roundi(z)
				if a >= 0 and a < N and b >= 0 and b < N: wx[b * N + a] = 0
	# A wall that stands askew closes squares on both sides of its line, and its own doorway with them: the daylight came in at some doors and not at others. So an open door opens its squares again, whatever way it is turned.
	for d: Array in open:
		var way := Vector2(sin(d[2]), cos(d[2]))
		for u: float in [-0.4, -0.2, 0.0, 0.2, 0.4]:
			var was := Vector2i(-1, -1)
			for s in 19:
				var p := (Vector2(d[0], d[1]) + Vector2(way.y, -way.x) * u + way * (0.9 - s * 0.1) - corner) / CELL
				var q := Vector2i(p.floor())
				if q.x < 1 or q.y < 1 or q.x >= N - 1 or q.y >= N - 1: continue
				if was.x >= 0 and q.x != was.x: wx[was.y * N + mini(q.x, was.x)] = 1
				if was.x >= 0 and q.y != was.y: wz[mini(q.y, was.y) * N + q.x] = 1
				was = q
	var l := PackedFloat32Array()
	l.resize(N * N)
	l.fill(1.0)
	var list := PackedInt32Array(top.keys())
	list.sort()
	for i in list: l[i] = 0.0
	var back := list.duplicate()
	back.reverse()
	for k in SWEEPS:
		for i in (list if k % 2 == 0 else back):
			var sum := 0.0
			var n := 0
			if wx[i - 1]:
				sum += l[i - 1]
				n += 1
			if wx[i]:
				sum += l[i + 1]
				n += 1
			if wz[i - N]:
				sum += l[i - N]
				n += 1
			if wz[i]:
				sum += l[i + N]
				n += 1
			l[i] = 0.955 * (sum + (4 - n) * l[i]) / 4.0
	for i in list:
		out[i * 4] = l[i]
		out[i * 4 + 1] = top[i]
		out[i * 4 + 2] = 1.0
		for q in [i - 1, i + 1, i - N, i + N, i - N - 1, i - N + 1, i + N - 1, i + N + 1]:   # the edge squares know the roof's height too, for the picture is smoothed
			if q >= 0 and q < N * N and not top.has(q): out[q * 4 + 1] = maxf(out[q * 4 + 1], top[i])
	return out

## How much of the sky a place sees.
static func at(x: float, z: float) -> float:
	if it == null or not is_instance_valid(it): return 1.0
	var i := floori((x - it._corner.x) / CELL)
	var j := floori((z - it._corner.y) / CELL)
	return 1.0 if i < 0 or j < 0 or i >= N or j >= N else it._px[(j * N + i) * 4]
