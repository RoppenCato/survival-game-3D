class_name Vessel
extends Node3D
## A ship as she is seen: hull, stems, shields, mast, a sail that fills and shivers, ropes that follow it, oars, the streamer that shows the wind. The same one stands half built on the slip,
## lies by a pier and sails (Ship), and anybody else may have one: Vessel.of("snekke", {"sail_a": "black"}). She is placed as any node; `lay` says how far she is built, `rig` how her sail stands.

const FAR := 85.0                 ## from here on a plainer shape does
const SLACK := 26.0               ## from here on the ropes by the sail are left out
const TOP := Vector3(0.0, 1.255, 4.372)      ## where the old karve's stem ended: the carved heads are made to that place (tools/sculpt/karve_looks.py)
const RAW := Vector3(0.50, 0.345, 0.185)
const OAR := 3.9                  ## how far out of its hole an oar's blade ends

var kind := "karve"
var M: Dictionary
var K: Dictionary
var laid := 9.0                   ## how far she is built, in Keels.STEPS and parts of one
var parts := {}
var oars: Array[Node3D] = []
var mat: ShaderMaterial
var cloth: ShaderMaterial
var flag: ShaderMaterial
var mast: Vector3
var high: float                   ## how high the yard hangs over the mast's foot
var big := 1.0                    ## her stems' and steering oar's size beside the small karve's
var long := 1.0                   ## her oars' length beside the longest
var _ink := PackedVector3Array()
var _near := true
var _beat := 0.0
var _shapes := {}
var busy := false                 ## an oar is on its way out or in
var _pulled: Array[float] = []    ## each oar: 0 laid in along her, 1 out in its hole

static func of(kind_: String, look := {}) -> Vessel:
	var s := Vessel.new()
	s._make(kind_)
	var l: Dictionary = Keels.LOOK.duplicate()
	l.merge(look, true)
	s.wear(l)
	return s

func _make(kind_: String) -> void:
	kind = kind_ if Keels.KIND.has(kind_) else "karve"
	M = Keels.marks(kind)
	K = Keels.KIND[kind]
	mast = Keels.v(M.mast)
	high = M.sail + M.foot
	big = M.stemk
	long = 0.62 if kind == "faering" else clampf(0.80 + M.L / 90.0, 0.86, 1.08)
	mat = Data.shader("thing", "", ["SHIP", "INK 1."])
	_part("hull", "ship_%sHull" % kind)
	_part("shields", "ship_%sShields" % kind)
	_part("mast", "ship_%sMast" % kind)
	_part("yard", "ship_%sYard" % kind).position = mast + Vector3(0, high, 0.12 * big)
	_part("steer", "shipSteer").position = Keels.v(M.oar)
	parts.steer.scale = Vector3.ONE * big
	for end in 2:
		var stem := Node3D.new()
		stem.position = Keels.v(M.stem[end])
		stem.rotation.y = PI * end
		stem.scale = Vector3.ONE * big * (1.0 if end == 0 else 0.86)
		add_child(stem)
		var n := "head" if end == 0 else "tail"
		_part(n, "stemCurl", stem).position = -TOP
		parts[n].material_override = Main.it.things.mats.held if Main.it and Main.it.things else Data.shader("thing", "", ["GRAIN .25", "INK 1."])
	_sail()
	for i in 5: _part("rope%d" % i, "shipLine")
	for q: Dictionary in M.oars:
		var o := MeshInstance3D.new()
		o.mesh = Data.mesh("shipOar", 0)
		o.material_override = mat
		o.scale = Vector3(1, 1, long)
		add_child(o)
		oars.append(o)
		_pulled.append(0.0)
	add_child(_lid())
	oars_at(-1.0, 0.0)
	rig(0.0, 0.0, 0.0, 0.0)

func _part(n: String, shape: String, on: Node3D = self) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = Data.mesh(shape, 0)
	m.material_override = mat
	m.extra_cull_margin = 2.0
	on.add_child(m)
	parts[n] = m
	_shapes[n] = shape
	return m

func _shape(n: String, shape: String) -> void:
	_shapes[n] = shape
	parts[n].mesh = Data.mesh(shape, 0 if _near else 1)

static var _nets := {}
static func _net(nx: int, ny: int) -> ArrayMesh:
	var k := nx * 1000 + ny
	if _nets.has(k): return _nets[k]
	var p := PackedVector3Array()
	var uv := PackedVector2Array()
	var ix := PackedInt32Array()
	for j in ny + 1:
		for i in nx + 1:
			uv.append(Vector2(i / float(nx), j / float(ny)))
			p.append(Vector3(i / float(nx) - 0.5, -j / float(ny), 0))
	for j in ny:
		for i in nx:
			var a := j * (nx + 1) + i
			ix.append_array([a, a + 1, a + nx + 2, a, a + nx + 2, a + nx + 1])
	var A := []
	A.resize(Mesh.ARRAY_MAX)
	A[Mesh.ARRAY_VERTEX] = p
	A[Mesh.ARRAY_TEX_UV] = uv
	A[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
	_nets[k] = m
	return m

func _sail() -> void:
	cloth = Data.shader("sail", "cull_disabled", [])
	cloth.set_shader_parameter("cut", Vector4(M.yard, M.yard * 1.06, M.sail, 0.10 * M.masth / 9.0))
	cloth.set_shader_parameter("cloths", roundf(M.yard * 2.0 / 0.62))
	var s := MeshInstance3D.new()
	s.mesh = _net(28, 20)
	s.material_override = cloth
	s.custom_aabb = AABB(Vector3(-M.yard * 1.1, -M.sail * 1.05, -M.sail * 0.2), Vector3(M.yard * 2.2, M.sail * 1.1, M.sail * 0.6))
	add_child(s)
	parts.sail = s
	# what is not let down lies rolled along the yard
	var r := MeshInstance3D.new()
	r.mesh = Data.mesh("shipRoll", 0)
	r.material_override = Data.shader("thing", "", ["GRAIN .25", "INK 1."])
	add_child(r)
	parts.roll = r
	flag = Data.shader("sail", "cull_disabled", ["FLAG"])
	flag.set_shader_parameter("cut", Vector4(0.62 * big + 0.35, 0.16 * big + 0.05, 1, 0))
	var f := MeshInstance3D.new()
	f.mesh = _net(14, 2)
	f.material_override = flag
	f.position = mast + Vector3(0, M.masth + 0.10, 0)
	f.custom_aabb = AABB(Vector3(-1, -2, -1), Vector3(2, 3, 3))
	f.top_level = false
	add_child(f)
	parts.flag = f

## No sea is seen inside her: this lies across her from rail to rail and only says how near it is, before the sea is drawn.
func _lid() -> MeshInstance3D:
	var p := PackedVector3Array()
	var S: Array = M.side
	var rows := [[Keels.v(M.stem[1]), 0.0]]
	for q: Array in S: rows.append([Vector3(0, q[3] - 0.03, q[0]), maxf(0.0, q[2] - 0.035)])
	rows.append([Keels.v(M.stem[0]), 0.0])
	for i in rows.size() - 1:
		var a: Vector3 = rows[i][0]
		var b: Vector3 = rows[i + 1][0]
		var wa := Vector3(rows[i][1], 0, 0)
		var wb := Vector3(rows[i + 1][1], 0, 0)
		p.append_array([a - wa, b - wb, b + wb, a - wa, b + wb, a + wa])
	var A := []
	A.resize(Mesh.ARRAY_MAX)
	A[Mesh.ARRAY_VERTEX] = p
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
	var g := MeshInstance3D.new()
	g.mesh = m
	g.material_override = ShaderMaterial.new()
	g.material_override.shader = preload("res://shaders/boat_lid.gdshader")
	g.material_override.render_priority = -60      # after the sky, before the sea (-50)
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parts.lid = g
	return g

# ---------------------------------------------------------------- what she wears, and how far she is built

func wear(l: Dictionary) -> void:
	var tar := Keels.ink(Keels.TAR[l.tar].c)
	var trim: Vector3 = tar * 0.82 if l.trim == "none" else Keels.ink(Keels.TRIM[l.trim].c)
	var a := Keels.ink(Keels.PAINT[l.paint_a].c)
	var b := Keels.ink(Keels.PAINT[l.paint_b].c)
	_ink = PackedVector3Array([Vector3.ONE, tar, trim, Vector3.ONE, a, b])
	_shape("head", Keels.HEAD[l.head].m)
	parts.shields.set_meta("worn", l.rail == "shields")
	var ca := Color(Keels.CLOTH[l.sail_a].c as String)
	var cb := Color(Keels.CLOTH[l.sail_a if l.pattern == "plain" else l.sail_b].c as String)
	for m: ShaderMaterial in [cloth, flag]:
		m.set_shader_parameter("ca", ca)
		m.set_shader_parameter("cb", cb)
	cloth.set_shader_parameter("pat", Keels.PATTERN.keys().find(l.pattern))
	var q := ca.srgb_to_linear().lerp(cb.srgb_to_linear(), 0.25)
	parts.roll.set_instance_shader_parameter("tint", Vector4(q.r, q.g, q.b, 1))
	lay(laid)

## What she is fitted out with (Keels.FIT): it stands on her deck, and is seen as soon as it is chosen.
func fit(k: String) -> void:
	if parts.has("fit"):
		parts.fit.queue_free()
		parts.erase("fit")
	if not ResourceLoader.exists("res://shapes/ship_%sFit_%s.0.res" % [kind, k]): return
	_part("fit", "ship_%sFit_%s" % [kind, k])
	parts.fit.visible = laid >= 6.4

## Until she is tarred she stands in the pale of fresh wood.
func _inks() -> void:
	var q := _ink.duplicate()
	var k := smoothstep(6.0, 6.5, laid)
	for i in [1, 2]: q[i] = RAW.lerp(q[i], k)
	mat.set_shader_parameter("inks", q)

## So far she is built: whole numbers are Keels.STEPS done, what is over them the step under way.
func lay(n: float) -> void:
	laid = n
	mat.set_shader_parameter("laid", n)
	var rigged := n >= 5.6
	for k in ["yard", "sail", "roll", "rope0", "rope1", "rope2", "rope3", "rope4", "flag"]: parts[k].visible = rigged
	parts.mast.visible = n >= 5.0
	parts.steer.visible = n >= 5.4
	parts.head.visible = n >= 0.9
	parts.tail.visible = n >= 0.8
	parts.shields.visible = n >= 6.4 and parts.shields.get_meta("worn", true)
	parts.lid.visible = n >= 7.0
	if parts.has("fit"): parts.fit.visible = n >= 6.4
	_inks()
	for o in oars: o.visible = n >= 6.8 and _near

# ---------------------------------------------------------------- sail, ropes and oars

## The sail let down so far (0 to 1), filled so much, the yard braced round by so much, the steering oar turned by so much; `shiver`: the wind is not in it.
func rig(hung: float, full: float, boom: float, steer: float, shiver := 0.0) -> void:
	parts.steer.rotation.y = steer
	if laid < 5.6: return
	var turn := Basis(Vector3.UP, boom)
	var y: MeshInstance3D = parts.yard
	y.basis = turn
	var s: MeshInstance3D = parts.sail
	var up := hung >= 0.03
	s.visible = up
	s.transform = Transform3D(turn, y.position + turn * Vector3(0, -0.07 * big, 0.06 * big))
	cloth.set_shader_parameter("hung", hung)
	cloth.set_shader_parameter("full", full)
	cloth.set_shader_parameter("shiver", shiver)
	var r: MeshInstance3D = parts.roll
	r.visible = hung < 0.97
	var thick: float = (0.05 + 0.017 * M.sail) * sqrt(maxf(0.03, 1.0 - hung * 0.97))
	r.transform = Transform3D(turn, y.position + turn * Vector3(0, -0.05 * big - thick, 0.04)) * Transform3D(Basis.from_scale(Vector3(M.yard * 0.985, thick, thick)), Vector3.ZERO)
	# the sheets from the sail's lower corners aft, and the braces from the yard's ends
	for i in 2:
		var side := 1.0 if i == 0 else -1.0
		var corner: Vector3 = s.transform * Vector3(side * M.yard * 1.06, -M.sail * hung, 0) if up else y.position + turn * Vector3(side * M.yard * 0.55, -0.1, 0)
		var sheet: MeshInstance3D = parts["rope%d" % i]
		sheet.visible = up and _near
		_line(sheet, corner, Keels.v(M.cleats[i]), 0.010 + 0.004 * big)
		_line(parts["rope%d" % (i + 2)], y.position + turn * Vector3(side * M.yard * 1.03, -0.05, 0), Keels.v(M.cleats[i + 2]), 0.008 + 0.003 * big)
	_line(parts.rope4, mast + Vector3(0, M.masth * 0.94, 0), y.position + Vector3(0, 0.05, 0), 0.016 * big)

func _line(m: MeshInstance3D, a: Vector3, b: Vector3, r: float) -> void:
	var d := b - a
	var l := d.length()
	if l < 0.01: return
	var z := d / l
	var x := Vector3.UP.cross(z)
	x = Vector3.RIGHT if x.length() < 0.01 else x.normalized()
	m.transform = Transform3D(Basis(x * r, z.cross(x) * r, z * l), a)

## Her oars: ph where in the stroke they are, 0 to 1 (under 0: laid in along her); hand: how many are pulled, from midships out; dt so that they come out and go in softly.
## Gives nothing; where each one's loom is a rower asks `grip`.
func oars_at(ph: float, dt: float, pulled := PackedInt32Array(), rows := 1.0) -> void:
	busy = false
	for i in oars.size():
		var on := ph >= 0.0 and i in pulled
		busy = busy or _pulled[i] > 0.0
		_pulled[i] = move_toward(_pulled[i], 1.0 if on else 0.0, dt / 0.9) if dt > 0.0 else (1.0 if on else 0.0)
		var k := smoothstep(0.0, 1.0, _pulled[i])
		var T := _laid_in(i) if k < 1.0 else Transform3D()
		if k > 0.0: T = T.interpolate_with(_pull(i, maxf(ph, 0.0), rows), k)
		oars[i].transform = T.scaled_local(Vector3(1, 1, long))

const PULL := [0.08, 0.55]        ## the part of a stroke when the blades are in the water (the same as the rowing boat's: Boat.PULL)

func _pull(i: int, ph: float, rows: float) -> Transform3D:
	var q: Dictionary = M.oars[i]
	var p := Keels.v(q.port)
	var under := ph > PULL[0] and ph < PULL[1]
	var u: float = (ph - PULL[0]) / (PULL[1] - PULL[0]) if under else fposmod(ph - PULL[1], 1.0) / (1.0 - PULL[1] + PULL[0])
	var sweep := lerpf(-0.42, 0.46, smoothstep(0.0, 1.0, u if under else 1.0 - u)) * rows
	var down := asin(clampf((p.y + 0.24) / (OAR * long * 0.93), 0.0, 0.6))
	var lift := down - (0.0 if under else 0.16 * sin(PI * minf(1.0, u * 1.02)) + 0.05) * rows - (1.0 - rows) * 0.12
	return Transform3D(Basis.from_euler(Vector3(lift, q.side * (PI / 2.0 + sweep), 0.0)), p)

## Two heaps of them along the middle, on each side of the mast.
func _laid_in(i: int) -> Transform3D:
	var side: float = M.oars[i].side
	var j := i / 2
	var len_ := OAR * long + 1.0
	var row := j % 5
	var heap := j / 5
	var z0: float = clampf((-0.30 if kind != "skeid" else -0.42) * M.L * 0.5 + heap * 0.35, -M.L * 0.36, 0.0)
	var x: float = side * ((0.30 if kind != "faering" else 0.42) + row * 0.075)
	var deck: float = Keels.side(M, z0 + len_ * 0.5)[3]
	return Transform3D(Basis.from_euler(Vector3(0.0, side * 0.012 * (row - 2), PI / 2.0)), Vector3(x, deck + (0.05 if kind != "faering" else 0.36) + heap * 0.055, z0 + long))

## Where a hand is on the oar i, so far out along its loom from its end (0, 0.24), and the way the loom goes there: in her own measure.
func grip(i: int, from_end: float) -> Array:
	var T := oars[i].transform.orthonormalized()
	return [T * Vector3(0, 0, -(1.0 - from_end) * long), -T.basis.z]

# ---------------------------------------------------------------- each frame

## far: how far off the eye is; wind: the wind over her, in the world.
func tick(dt: float, far: float, wind := Vector2.ZERO) -> void:
	_beat += dt * (0.7 + 0.5 * wind.length())
	cloth.set_shader_parameter("beat", _beat)
	if far < 160.0 and laid >= 5.6:
		flag.set_shader_parameter("beat", _beat)
		flag.set_shader_parameter("blow", clampf(wind.length(), 0.1, 1.25))
		if wind.length() > 0.02: parts.flag.global_basis = Basis(Vector3.UP, atan2(wind.x, wind.y))
	parts.flag.visible = laid >= 5.6 and far < 160.0
	var near_ := far < (FAR + 8.0 if _near else FAR)
	if near_ == _near: return
	_near = near_
	for n: String in _shapes: parts[n].mesh = Data.mesh(_shapes[n], 0 if _near else 1)
	for i in 5: parts["rope%d" % i].visible = _near and laid >= 5.6
	for o in oars: o.visible = _near and laid >= 6.8

# ---------------------------------------------------------------- how she sounds (docs/state/boats.md, for the Sound Director)

const OLD := {"ship.keel": "lay", "ship.adze": "chop", "ship.rivet": "tap", "ship.plank": "lay", "ship.mast": "fall", "ship.brush": "rustle", "ship.ready": "lay", "ship.slide": "creak", "ship.launch": "splash",
	"ship.sail": "sfill", "ship.furl": "sflap", "ship.luff": "sflap", "ship.crack": "sfill", "ship.stroke": "oars", "ship.shipoars": "lay", "ship.creak": "creak", "ship.spray": "splash", "ship.beach": "land",
	"ship.knock": "land", "ship.shove": "shove"}

## A sound of hers by its name, or what stands in for it until it has a recording. where: a place in the world, or nothing for what he hears at his own feet.
static func say(n: String, v := 1.0, rate := 1.0, where: Variant = null) -> void:
	var m := n
	if Snd.it and Snd.it._entry("sounds", n).is_empty(): m = OLD.get(n, "")
	if m == "": return
	if where == null: Snd.say(m, v, rate)
	else: Snd.at(m, where, v, rate)
