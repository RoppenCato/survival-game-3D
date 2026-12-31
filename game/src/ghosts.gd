class_name Ghosts
extends Node3D
## The piece in his hand as it would stand (in its own colours, a little green; red where it would fall; pale where he lacks what it costs),
## and a breath of colour on the piece he looks at: how firmly it is held, green on the ground, through yellow, to red.
## Where it cannot stand: what is in its way (a wall, a beam's end, a rock, a chest) gets the warm rim of light that what he can use has (glow.gd), and where nothing would hold it thin lines hang from its corners down to where
## it would fall. Why, in words, he is told when he presses (why.gd).

var ghost := MeshInstance3D.new()
var half := MeshInstance3D.new()       ## the other slope of a piece that closes a roof (fit.gd)
var hint := MeshInstance3D.new()
var mat: ShaderMaterial
var mat_cut: ShaderMaterial            ## the same for what is cut to fit or stands on posts
var hint_mat: ShaderMaterial
var lines: Array[MeshInstance3D] = []
var line_mat: ShaderMaterial
var to: Snap.Ghost
var state := "good"
var key := ""
var at := Vector3.ZERO
var a := 0.0
var no := 0.0
var time := 0.0

func _ready() -> void:
	mat = ShaderMaterial.new()
	mat.shader = ResourceLoader.load("res://shaders/ghost.gdshader")
	mat.render_priority = 20
	mat_cut = ShaderMaterial.new()
	mat_cut.shader = Shader.new()
	mat_cut.shader.code = mat.shader.code.replace("shadows_disabled;", "shadows_disabled;\n#define CUT")
	mat_cut.render_priority = 20
	hint_mat = ShaderMaterial.new()
	hint_mat.shader = ResourceLoader.load("res://shaders/hint.gdshader")
	hint_mat.render_priority = 19
	for q in [[ghost, mat], [half, mat_cut], [hint, hint_mat]]:
		q[0].material_override = q[1]
		q[0].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		q[0].visible = false
		if q[0] != half: add_child(q[0])
	ghost.add_child(half)
	for i in 2:      # what goes, and what goes with it
		var m := hint_mat.duplicate()
		m.set_shader_parameter("tone", (hue(0.0) if i == 0 else Color("ffa23c")).srgb_to_linear())
		gone_mat.append(m)
	line_mat = hint_mat.duplicate()
	line_mat.set_shader_parameter("tone", hue(0.0).srgb_to_linear())
	line_mat.set_shader_parameter("much", 0.75)
	var rod := BoxMesh.new()
	rod.size = Vector3(0.022, 1.0, 0.022)
	for i in 4:
		var m := MeshInstance3D.new()
		m.mesh = rod
		m.material_override = line_mat
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.visible = false
		_cut(m, null)
		m.set_instance_shader_parameter("reach", Vector4(-1, -1, -1, -1))
		lines.append(m)
		add_child(m)

## How firmly a piece is held, as a colour.
static func hue(h: float) -> Color:
	if h <= 0.0: return Color("ff4a2c")
	return Color.from_ok_hsl(0.08 + 0.32 * h / 100.0, 0.75, 0.62)

func show_at(g: Snap.Ghost, how: String, sight: Snap.Sight) -> void:
	state = how
	var p: Build.Piece = sight.p if g != null and sight != null else null
	if g == null: _told = 0.0
	_in_way(Why.who if g != null and how == "bad" and Why.who else _of if _told > 0.0 else [])
	hint.visible = p != null and _way.is_empty()
	_hang(g)
	if hint.visible:
		_as_laid(hint, p, hint_mat)
		hint_mat.set_shader_parameter("tone", hue(100.0 if p.K.thing != "" else p.h).srgb_to_linear())
	Shipyard.show_where(g if g != null and g.k == "slip" else null, how, mat)
	_borne(Moved.along if g != null else [])
	if g == null:
		to = null
		key = ""
		ghost.visible = false
		return
	var K: Build.Kind = Build.KIND[g.k] if g.cut == null else Fit.kind(g.k, g.cut)
	var timber := Timbers.knows(g.k)
	var q: Build.Piece
	var panel := Skirts.knows(g.k)
	var face := Faces.knows(g.k)
	var treads := Treads.knows(g.k)
	if Joinery.knows(g.k) or timber or panel or face or treads:
		q = Build.make(g.k, g.x, g.y, g.z, g.a, g.cut)
		q.v = g.v
		q.loose = g.loose
		q.id = 1 << 40      # whatever stands is older
		q.rests = Build.rests_on_ground(q)
		q.out = g.out if g.h > 0.0 else 0
		Build.settle(q)
		if q.out:
			q.bay = Dress.bay(q, Build.near(g.x, g.z, 3.6))
			q.K = Dress.kind(q.K0, q.bay)
		if face:
			Faces.settle(q)
			K = q.K
		elif panel:
			if g.held or g.loose: Skirts.settle(q)
			else: q.deep = [1.25]
			q.ends = Skirts.meets(q, Build.near(g.x, g.z, 2.4))
		elif treads: pass
		elif not timber: q.ends = Build._ends(q)
		else:
			q.lie = Timbers.lie(q)
			q.lie[0] += 0.02      # seen even where a corner has a post of itself
	var name_ := Build.shape_name(g.k, g.v)
	if to == null or key == "" or not key.begins_with(Build.shape_name(g.k).trim_suffix("0")) or at.distance_to(g.at()) > 5.0:
		at = g.at()
		a = g.a
	key = name_
	if g.k == "slip":      # made for the ground it lies on, posts and all
		var on := "%.2f %.2f %.2f %.3f" % [g.x, g.y, g.z, g.a]
		if on != _slip: ghost.mesh = Shipyard.shape(g)
		_slip = on
	else:
		ghost.mesh = Build.mesh_of(q) if q != null else Fit.on_posts(g.v, g.cut) if g.k == "floorP" else Build.shape_of(g.k, g.v)
		_slip = ""
	to = g
	ghost.visible = true
	var c := hue(0.0 if how == "bad" else g.h)
	var much := 0.72 if how == "bad" else 0.0
	for m: ShaderMaterial in [mat, mat_cut]:
		m.set_shader_parameter("tone", c.srgb_to_linear())
		m.set_shader_parameter("much", much if much > 0.0 else 0.16)
		m.set_shader_parameter("pale", 1.0 if how == "dear" else 0.0)
	var cut: Fit.Cut = q.K.cut if q != null and q.out else g.cut
	ghost.material_override = mat_cut if Build.to_cut(g.k, cut) or g.k == "floorP" else mat
	_cut(ghost, cut, g.k)
	stretch = Fit.stretch(K) if q == null or q.out == 0 else _own(q)
	half.visible = K.corner == 3
	if half.visible:
		half.mesh = ghost.mesh
		half.transform = Fit.other_half(K)
		_cut(half, g.cut)
	var L: Eaves.Look
	if Eaves.knows(K):      # a roof is seen as it will lean out there
		var on := "%s %.3f %.3f %.3f %.3f %d" % [name_, g.x, g.y, g.z, g.a, Build.parts.size()] + (" %s" % g.cut.box() if g.cut != null else "")
		if on != _roof:
			q = Build.make(g.k, g.x, g.y, g.z, g.a, g.cut)
			q.v = g.v
			q.id = 1 << 40
			var R := Build.near(g.x, g.z, 3.6)
			var e := Eaves.ends(q, R)
			_look = Eaves.look(q, e, false, Eaves.unders(q, e, R))
		_roof = on
		L = _look
		if L.own != Vector4.ZERO: ghost.material_override = mat_cut
	if q != null and q.out: L = Dress.look(q, q.bay, [], true)
	_eaves(ghost, L, mat_cut, stretch)
	half.set_instance_shader_parameter("lean", L.half if L != null else Vector4.ZERO)
	if g.k == "floorP":
		var deep := Build.depths(Transform3D(Basis(Vector3.UP, g.a), g.at()), g.k, cut)
		ghost.set_instance_shader_parameter("reach", Vector4(deep[0], deep[1], deep[2], deep[3]))

## From a piece's own place to where its shape stands: drawn out over a gap, or a wall pushed aside.
static func _own(p: Build.Piece) -> Transform3D: return Transform3D(Basis.IDENTITY, Vector3(0, 0, Dress.out(p))) if p.out else Fit.stretch(p.K)

## A shape over a piece that stands, as it stands there: cut, bent, with what hangs on its eaves.
func _as_laid(m: MeshInstance3D, q: Build.Piece, how: Material) -> void:
	m.mesh = q.mesh if q.mesh else Build.shape_of(q.k, q.v)
	m.transform = q.face() * Fit.stretch(q.K)
	_cut(m, q.K.cut, q.k)
	_eaves(m, q.lean if q.eaves > 0 or q.lean_crest or q.unders.size() > 0 or q.K.fam == "W" else null, how, _own(q))
	m.set_instance_shader_parameter("reach", Vector4(q.deep[0], q.deep[1], q.deep[2], q.deep[3]) if q.k == "floorP" else Vector4(-1, -1, -1, -1))

# ---------------------------------------------------------------- what is in the way

const LIT := Color(1.0, 0.87, 0.55)           ## a warm light on it, paler than its rim (glow.gd) and never near the red of what F takes down,
const FILL := 0.10                            ## and no more than a breath,
const LIGHT := Vector2(0.62, 1.0)             ## so strong while it is in the way, and for a moment when he has pressed
const LONG := 2.0
const MOST := 6                               ## of what rests on a thing no more than these

var ways: Array = []                          ## each of them drawn five times: what the rim leaves free, its three breadths, and the breath of colour
var _way: Array = []                          ## what is lit now
var _way_at := -1                             ## and when it was laid out (Build.version)
var _of: Array = []                           ## what was in the way when he was told,
var _told := 0.0                              ## and how long it stays lit
var _strong := 0.0
var _fill: ShaderMaterial

func told(who: Array) -> void:
	_of = who
	_told = LONG if who else 0.0
	if who: _strong = LIGHT.y
	if who and to == null: _in_way(who)

## Nothing is done here while it is the same as before.
func _in_way(L: Array) -> void:
	if L.is_empty() and _way.is_empty() or L == _way and _way_at == Build.version: return
	if _way.is_empty() and _strong < LIGHT.x: _strong = 0.0
	_way = L
	_way_at = Build.version
	var n := 0
	for q: Variant in L:
		if n == MOST: break
		if q is Build.Piece and Build.of(q) == null or q is Bed.Lump and not Things.kinds.has(q.name): continue
		if n == ways.size(): ways.append(_five())
		for i in 5:
			var m: MeshInstance3D = ways[n][i]
			if q is Build.Piece:
				_as_laid(m, q, m.material_override)
				continue
			m.mesh = Data.mesh(q.name, 0) if q is Bed.Lump else q[0]
			m.transform = Things.xf(Things.index(q.name, q.no)) if q is Bed.Lump else q[1]
			_cut(m, null)
			_eaves(m, null, m.material_override, Transform3D.IDENTITY)
			m.set_instance_shader_parameter("reach", Vector4(-1, -1, -1, -1))
		n += 1
	for j in ways.size(): for m: MeshInstance3D in ways[j]: m.visible = j < n
	if n: _shine()

func _five() -> Array:
	if _fill == null:
		_fill = hint_mat.duplicate()
		_fill.set_shader_parameter("tone", LIT.srgb_to_linear())
	var o := []
	for how: Material in Glow._by("piece") + [_fill]:
		var m := MeshInstance3D.new()
		m.material_override = how
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		o.append(m)
		add_child(m)
	return o

func _shine() -> void:
	_fill.set_shader_parameter("much", FILL * _strong)
	for five: Array in ways:
		if not five[0].visible: return
		for i in 4:
			five[i].set_instance_shader_parameter("glow", _strong)
			for t: MeshInstance3D in _trims.get(five[i], []): if t.visible: t.set_instance_shader_parameter("glow", _strong)

var gone: Array[MeshInstance3D] = []          ## what he would take down (Builder.wreck), the piece itself first
var gone_mat: Array[ShaderMaterial] = []
const GONE := 60

func show_gone(p: Build.Piece, with: Array[Build.Piece]) -> void:
	var L: Array = [p] + with if p != null else []
	for i in mini(L.size(), GONE):
		if i == gone.size():
			var m := MeshInstance3D.new()
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			gone.append(m)
			add_child(m)
		var q: Build.Piece = L[i]
		var g := gone[i]
		g.material_override = gone_mat[mini(i, 1)]
		_as_laid(g, q, g.material_override)
	for i in gone.size(): gone[i].visible = i < L.size()

var _roof := ""                        ## where the roof in his hand was last seen to end (eaves.gd),
var _look: Eaves.Look                  ## and how it leans out there
var _trims := {}                       ## what hangs on each shape's eaves: the shape -> Array[MeshInstance3D]

## A roof's shape bends as the laid one does, with what hangs and stands at its ends.
func _eaves(m: MeshInstance3D, L: Eaves.Look, how: Material, S: Transform3D) -> void:
	m.set_instance_shader_parameter("lean", L.own if L != null else Vector4.ZERO)
	var T: Array = _trims.get_or_add(m, [])
	var n := L.more.size() if L != null else 0
	for i in n:
		if i == T.size():
			var one := MeshInstance3D.new()
			one.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			one.set_instance_shader_parameter("reach", Vector4(-1, -1, -1, -1))
			T.append(one)
			m.add_child(one)
		T[i].mesh = L.more[i][0]
		T[i].transform = S.affine_inverse() * (L.more[i][1] as Transform3D)
		T[i].material_override = how
		T[i].set_instance_shader_parameter("lean", L.more[i][2])
		T[i].set_instance_shader_parameter("cutBox", L.more[i][3])
		T[i].set_instance_shader_parameter("cutTop", L.more[i][4] if L.more[i].size() > 4 else Eaves.WHOLE)
	for i in T.size(): T[i].visible = i < n

var borne: Array[MeshInstance3D] = []         ## what goes along with a thing he has taken up (moved.gd), where it will be

func _borne(L: Array) -> void:
	for i in L.size():
		if i == borne.size():
			var m := MeshInstance3D.new()
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			m.material_override = mat
			_cut(m, null)
			m.set_instance_shader_parameter("reach", Vector4(-1, -1, -1, -1))
			borne.append(m)
			add_child(m)
		borne[i].mesh = L[i][0]
	for i in borne.size(): borne[i].visible = i < L.size()

## Nothing would hold it: a thin line from each of its lowest corners to where it would fall.
func _hang(g: Snap.Ghost) -> void:
	var L := PackedVector3Array()
	if g != null and g.h <= 0.0 and g.block == null and not g.taken:
		var K: Build.Kind = Build.KIND[g.k]
		var X := Transform3D(Basis(Vector3.UP, g.a), g.at())
		var low := 1e9
		for q in K.s: low = minf(low, q.y)
		for q in K.s:
			var w := X * q
			if q.y < low + 0.1 and L.size() < 4 and not L.has(w): L.append(w)
	for i in 4:
		var on := false
		if i < L.size():
			var to_ := maxf(Build.bed_at(L[i].x, L[i].z), Build.deck(L[i].x, L[i].z, L[i].y - 0.6))
			var long := L[i].y - to_
			on = long > 0.25
			if on: lines[i].transform = Transform3D(Basis.from_scale(Vector3(1, long, 1)), Vector3(L[i].x, to_ + long / 2.0, L[i].z))
		lines[i].visible = on

var stretch := Transform3D.IDENTITY
var _slip := ""                        ## the place of the slip its shape was last made for

## The corner he holds it by is lighter than the rest of it (points.gd); null: none.
func light(w: Variant) -> void:
	var v := Vector4(w.x, w.y, w.z, 1.0) if w != null else Vector4.ZERO
	if v == _lit: return
	_lit = v
	for m: ShaderMaterial in [mat, mat_cut]: m.set_shader_parameter("lit", v)

var _lit := Vector4.ZERO

static func _cut(m: MeshInstance3D, c: Fit.Cut, k := "") -> void:
	m.set_instance_shader_parameter("cutBox", c.box() if c != null and not Build.laid_out(k, c) and not Skirts.knows(k) else Vector4(-99, 99, -99, 99))
	m.set_instance_shader_parameter("cutTop", c.top if c != null else Vector4(99, 0, 99, 0))
	m.set_instance_shader_parameter("cutSide", Askew.card(k, c) if c != null and k != "" else Askew.NONE)

func _light_way(dt: float) -> void:
	_told -= dt
	if _told <= 0.0 and to == null: _in_way([])
	if _way.is_empty(): return
	var was := _strong
	_strong = move_toward(_strong, LIGHT.y if _told > LONG - 0.7 else LIGHT.x, dt * (6.0 if _strong < LIGHT.x else 1.2))
	if _strong != was: _shine()

func shake() -> void:
	no = 0.22

## The grass lies down under it (shaders/grass.gdshaderinc, uPlank): a floor in the high grass was hardly to be seen.
func _grass() -> void:
	var v := Vector4.ZERO
	if to != null and ghost.visible:
		var K: Build.Kind = Build.KIND[to.k]
		if (K.fam in ["F", "f"] or K.thing != "") and at.y - Land.height(at.x, at.z) < 0.7:
			v = Vector4(at.x, at.z, K.s[1].x if K.thing == "" else maxf(K.box_half[0].x, K.box_half[0].z), a)
	if v == _pressed: return
	_pressed = v
	RenderingServer.global_shader_parameter_set("uPlank", v)

var _pressed := Vector4(0, 0, 0, 1)

func tick(dt: float) -> void:
	time += dt
	if _way or _told > 0.0: _light_way(dt)
	if gone.size() and gone[0].visible: for i in 2: gone_mat[i].set_shader_parameter("much", (0.50 if i == 0 else 0.30) + 0.10 * sin(time * 5.0))
	_grass()
	if to == null: return
	var k := 1.0 - exp(-dt * 60.0) if to.held else 1.0
	at = at.lerp(to.at(), k)
	a += angle_difference(a, to.a) * k
	no = maxf(0.0, no - dt)
	var aside := Vector3(sin(no * 70.0) * no * 0.22, 0, 0) if no > 0.0 else Vector3.ZERO
	var s := 1.0 + 0.004 * sin(time * 5.0)
	var X := Transform3D(Basis(Vector3.UP, a) * Basis.from_scale(Vector3(s, s, s)), at + Basis(Vector3.UP, a) * aside)
	ghost.transform = X * stretch
	for i in borne.size(): if borne[i].visible: borne[i].transform = X * (Moved.along[i][1] as Transform3D)
