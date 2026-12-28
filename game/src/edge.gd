class_name Edge
extends Node3D
## What is seen of a blow: the pale sweep the blade leaves in the air, and the mark where it strikes. Both short.

const N := 40
const LIFE := 0.16
static var it: Edge
var mine: Strip
var others: Array[Strip] = []      ## for the blades of those he fights: two strike at a time, and one may still be fading
var stars := []
var glows := []        ## the soft glow on what is about to strike him: {m, mat, by, n: frames since it was asked for}
var marks := []        ## the other marks: {m, mat, t, life, kind}, each kept to be used again

## The sweep of one blade: a strip of forty steps which the shader lays along where the blade has been.
class Strip:
	extends MeshInstance3D
	var S := []                  ## [near end, far end, age]
	var life := LIFE
	var mat := ShaderMaterial.new()
	var was: Variant = null      ## the blow it belongs to
	var by: Foe = null

	func _init(over: int) -> void:
		mat.shader = load("res://shaders/ribbon.gdshader")
		mat.render_priority = over
		material_override = mat
		visible = false
		cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		custom_aabb = AABB(Vector3.ONE * -1e4, Vector3.ONE * 2e4)

	## on: the blow whose blade is cutting now, or null; a, b: the blade's two ends.
	func go(dt: float, on: Variant, a := Vector3.ZERO, b := Vector3.ZERO) -> void:
		for s in S: s[2] += dt
		if on != null and dt > 0.0:
			if not is_same(was, on): S.clear()
			was = on
			S.append([a, b, 0.0])
		while S.size() and S[0][2] > life: S.pop_front()
		while S.size() > N: S.pop_front()
		visible = S.size() > 2
		if not visible: return
		var A := PackedVector4Array()
		var B := PackedVector4Array()
		for q in S:
			A.append(Vector4(q[0].x, q[0].y, q[0].z, 1.0 - q[2] / life))
			B.append(Vector4(q[1].x, q[1].y, q[1].z, 0))
		mat.set_shader_parameter("uA", A)
		mat.set_shader_parameter("uB", B)
		mat.set_shader_parameter("uC", S.size())

func start() -> void:
	it = self
	var v := PackedVector3Array()
	var ix := PackedInt32Array()
	for i in N:
		v.append(Vector3(i / (N - 1.0), 0, 0))
		v.append(Vector3(i / (N - 1.0), 1, 0))
		if i: ix.append_array([i * 2 - 2, i * 2 - 1, i * 2, i * 2, i * 2 - 1, i * 2 + 1])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_INDEX] = ix
	var m2 := ArrayMesh.new()
	m2.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	mine = Strip.new(10)
	mine.mesh = m2
	add_child(mine)
	others = []
	for i in 3:
		var o := Strip.new(9)
		o.mesh = m2
		o.life = 0.11
		o.mat.set_shader_parameter("dull", 1.0)
		o.mat.set_shader_parameter("wide", 0.10)
		add_child(o)
		others.append(o)
	for i in 4:
		var m := MeshInstance3D.new()
		var q := QuadMesh.new()
		m.mesh = q
		var t := ShaderMaterial.new()
		t.shader = load("res://shaders/star.gdshader")
		t.render_priority = 11
		m.material_override = t
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.visible = false
		m.extra_cull_margin = 2.0
		add_child(m)
		stars.append({"m": m, "t": 9.0, "life": 0.12, "mat": t})
	for i in 4:      # what glows as it is about to strike him
		var g := MeshInstance3D.new()
		g.mesh = QuadMesh.new()
		var t := ShaderMaterial.new()
		t.shader = load("res://shaders/ripe.gdshader")
		t.render_priority = 9
		g.material_override = t
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.visible = false
		g.extra_cull_margin = 2.0
		add_child(g)
		glows.append({"m": g, "mat": t, "by": null, "n": 9})
	for q in [["gash", 5], ["clash", 2], ["star", 3], ["gleam", 1]]:
		for i: int in q[1]:
			var m := MeshInstance3D.new()
			m.mesh = QuadMesh.new()
			var t := ShaderMaterial.new()
			t.shader = load("res://shaders/%s.gdshader" % q[0])
			t.render_priority = 12
			m.material_override = t
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			m.visible = false
			m.extra_cull_margin = 3.0
			add_child(m)
			marks.append({"m": m, "mat": t, "t": 9.0, "life": 0.1, "kind": q[0]})

## What strikes him in a moment glows softly there; k: how near that is. Asked for anew each frame.
static func ripe(b: Foe, at: Vector3, k: float) -> void:
	if it == null: return
	var g: Dictionary = {}
	for q: Dictionary in it.glows:
		if is_same(q.by, b) or g.is_empty() and q.by == null: g = q
		if is_same(q.by, b): break
	if g.is_empty(): return
	g.by = b
	g.n = 0
	g.m.position = at
	g.m.visible = true
	g.mat.set_shader_parameter("k", k)
	g.mat.set_shader_parameter("size", 0.22 + 0.10 * k + (0.10 if b.K.has("boss") else 0.0))

static var _rim_mat: ShaderMaterial
static func rim() -> ShaderMaterial:
	if _rim_mat == null:
		_rim_mat = ShaderMaterial.new()
		_rim_mat.shader = load("res://shaders/ripe_rim.gdshader")
		_rim_mat.render_priority = 8
	return _rim_mat

static func _mark(kind: String, at: Vector3, life: float, o: Dictionary) -> void:
	if it == null: return
	var b: Dictionary = {}
	for s: Dictionary in it.marks:
		if s.kind == kind and (b.is_empty() or s.t > b.t): b = s
	b.t = 0.0
	b.life = life
	b.m.position = at
	b.mat.set_shader_parameter("t", 0.0)
	for k: String in o: b.mat.set_shader_parameter(k, o[k])
	b.m.visible = true

## The way the blade went through what it struck: `along` its way in the world, drawn across the place.
static func gash(at: Vector3, along: Vector3, big := 0.0) -> void:
	var B := Main.it.cam.global_basis
	_mark("gash", at, 0.17 if big > 0.0 else 0.12, {"turn": atan2(along.dot(B.y), along.dot(B.x)), "size": 0.54 if big > 0.0 else 0.42})

## Iron on iron: a parry.
static func clash(at: Vector3, size := 0.78) -> void:
	_mark("clash", at, 0.30, {"s": randf() * TAU, "size": size})

## The sun caught an instant in a blade drawn back: a blow is coming.
static func glint(at: Vector3, heavy := false) -> void:
	_mark("star", at, 0.24 if heavy else 0.17, {"s": 0.4, "big": 1.0 if heavy else 0.0})

## His own blade, wound up all the way: a small gleam at its point.
static func gleam(at: Vector3) -> void:
	_mark("gleam", at, 0.26, {"size": 0.26})

static func strike(at: Vector3, big := 0.0) -> void:
	var b: Dictionary = it.stars[0]
	for s in it.stars:
		if s.t > b.t: b = s
	b.t = 0.0
	b.life = 0.17 if big > 0.0 else 0.12
	b.m.position = at
	b.mat.set_shader_parameter("s", randf() * TAU)
	b.mat.set_shader_parameter("big", big)
	b.mat.set_shader_parameter("t", 0.0)
	b.m.visible = true

## Where the parry's ring is on the screen, as clash.gdshader opens it, so that the ink draws no line over it.
func _clear_ink() -> void:
	var ink: Ink = Main.it.ink
	ink.ring = Vector4.ZERO
	var cam := Main.it.cam
	for s in marks:
		if s.kind != "clash" or not s.m.visible or cam.is_position_behind(s.m.position): continue
		var o := 1.0 - pow(1.0 - minf(1.0, s.t / s.life * 1.15), 3.0)
		var wide := it.get_viewport().get_visible_rect().size
		var at := cam.unproject_position(s.m.position) / wide
		var far := maxf(0.6, -(cam.global_transform.affine_inverse() * (s.m.position as Vector3)).z - 0.5)
		var m: float = s.mat.get_shader_parameter("size") * ink.foc * 0.5 / far
		ink.ring = Vector4(at.x, at.y, lerpf(0.10, 0.82, o) * m, lerpf(0.13, 0.045, o) * m)

## on: the blow whose blade is cutting now, or null; g: the hand; near, far: the blade's two ends along it.
func tick(dt: float, real: float, on: Variant, g: Node3D, near: float, far: float) -> void:
	for s in stars:
		if s.m.visible:
			s.t += real
			s.mat.set_shader_parameter("t", s.t / s.life)
			if s.t > s.life: s.m.visible = false
	for s in marks:
		if s.m.visible:
			s.t += real
			s.mat.set_shader_parameter("t", s.t / s.life)
			if s.t > s.life: s.m.visible = false
	for q in glows:
		q.n += 1
		if q.n > 2 and q.by != null:
			q.by = null
			q.m.visible = false
	_clear_ink()
	var X := g.global_transform
	if on != null: mine.mat.set_shader_parameter("wide", 0.30 if on.get("end") else 0.20)
	mine.go(dt, on, X * Vector3(0, near, 0), X * Vector3(0, far, 0))

## The blades of those he fights, thinner and duller than his own, and only while they can hurt: after they have moved.
func foes(dt: float) -> void:
	for o in others:
		var b := o.by if is_instance_valid(o.by) else null
		var ends := b.cutting() if b else []
		if ends: o.go(dt, b.a, ends[0], ends[1])
		else:
			o.go(dt, null)
			if o.S.is_empty(): o.by = null

## One of them has begun to cut.
static func cut_by(b: Foe) -> void:
	if it == null: return
	var free: Strip = null
	for o in it.others:
		if o.by == b: return
		if o.by == null and free == null: free = o
	if free: free.by = b
