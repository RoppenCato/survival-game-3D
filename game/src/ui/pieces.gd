class_name UiPieces
extends RefCounted
## The pictures of what he can build, and the belt of six he holds while he builds. The pieces are set up before an eye of their own once, the first time
## he builds, all on one sheet; from then on a picture is a cut of that sheet.

const ACROSS := 10

static var _sheet: SubViewport          ## the pieces in their light,
static var _inked: SubViewport          ## and the same with their ink line
static var _cell := 192.0
static var _at := {}                    ## which place on the sheet: kind -> number

static func start() -> void:
	_sheet = null
	_inked = null
	_at = {}

static func ready() -> bool: return _inked != null

## Set up all of them and draw the sheet once.
static func bake() -> void:
	if ready() or Build.LIST.is_empty(): return
	var w := UI.it.get_window()
	_cell = clampf(roundf(minf(w.size.x / float(UI.WIDE), w.size.y / float(UI.HIGH)) * w.content_scale_factor * 104.0), 104.0, 260.0)
	var kinds: Array = Build.LIST.filter(func(k): return Build.shape_of(k) != null)
	var down := ceili(kinds.size() / float(ACROSS))
	var big := Vector2i(int(_cell * ACROSS), int(_cell * down))
	_sheet = SubViewport.new()
	_sheet.own_world_3d = true
	_sheet.transparent_bg = true
	_sheet.msaa_3d = Viewport.MSAA_4X
	_sheet.positional_shadow_atlas_size = 0
	_sheet.size = big
	_sheet.render_target_update_mode = SubViewport.UPDATE_ONCE
	var eye := Camera3D.new()
	eye.projection = Camera3D.PROJECTION_ORTHOGONAL
	eye.keep_aspect = Camera3D.KEEP_WIDTH
	eye.size = ACROSS
	eye.position = Vector3(ACROSS / 2.0, -down / 2.0, 50.0)
	eye.near = 1.0
	eye.far = 100.0
	var bare := Environment.new()
	bare.background_mode = Environment.BG_CLEAR_COLOR
	bare.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	bare.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	eye.environment = bare
	eye.compositor = Compositor.new()
	_sheet.add_child(eye)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://ui/shader/piece.gdshader")
	for i in kinds.size():
		var k: String = kinds[i]
		_at[k] = i
		var m := MeshInstance3D.new()
		m.mesh = Build.shape_of(k)
		m.material_override = mat
		m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		var turn := Basis(Vector3.RIGHT, 0.42) * Basis(Vector3.UP, _yaw(k))
		var box := _seen(m.mesh.get_aabb(), turn)
		var s := minf(0.84 / maxf(box.size.x, box.size.y), 0.62)
		var mid := Vector3(i % ACROSS + 0.5, -(i / ACROSS) - 0.5, 0.0)
		m.transform = Transform3D(turn.scaled(Vector3(s, s, s)), mid - Vector3(box.get_center().x, box.get_center().y, box.get_center().z) * s)
		_sheet.add_child(m)
	_inked = SubViewport.new()
	_inked.transparent_bg = true
	_inked.disable_3d = true
	_inked.size = big
	_inked.render_target_update_mode = SubViewport.UPDATE_ONCE
	var over := TextureRect.new()
	over.texture = _sheet.get_texture()
	over.size = big
	var ink := ShaderMaterial.new()
	ink.shader = load("res://ui/shader/piece_ink.gdshader")
	ink.set_shader_parameter("wide", _cell / 88.0)
	over.material = ink
	_inked.add_child(over)
	_inked.add_child(_sheet)
	UI.it.add_child(_inked)

## How a piece is turned to its picture: what is flat a little aslant, what is long nearly side on.
static func _yaw(k: String) -> float:
	if k in ["wall", "daub", "logs", "half", "window", "door", "logBig", "elmW", "gable", "gableL", "stoneT", "stoneW", "fence", "wattle", "rail"]: return -0.42
	if k in ["bed", "loom", "bench", "elmTable", "table"]: return 0.60
	return -0.62

## What of a box is seen when it is turned: its place across and up the picture.
static func _seen(b: AABB, turn: Basis) -> AABB:
	var o := AABB(turn * b.get_endpoint(0), Vector3.ZERO)
	for i in range(1, 8): o = o.expand(turn * b.get_endpoint(i))
	return o

## A piece's picture about a point, w wide.
static func put(c: CanvasItem, k: String, at: Vector2, w: float, tint := Color.WHITE) -> void:
	if Builder.is_brush(k):
		_earth(c, k, at, w, tint)
		return
	if not ready() or not _at.has(k): return
	var i: int = _at[k]
	var r := Rect2(at - Vector2(w, w) / 2.0, Vector2(w, w))
	RenderingServer.canvas_item_add_texture_rect_region(c.get_canvas_item(), r, _inked.get_texture().get_rid(), Rect2(i % ACROSS * _cell, i / ACROSS * _cell, _cell, _cell), tint)

## A patch of ground: a ragged round of its colour with a few specks.
static func _earth(c: CanvasItem, k: String, at: Vector2, w: float, tint: Color) -> void:
	var own := Color(Paint.BRUSH[k].c)
	var p := PackedVector2Array()
	for i in 28:
		var a := i * TAU / 28.0
		var r := w * (0.37 + 0.028 * sin(a * 3.0 + hash(k) % 7) + 0.020 * sin(a * 7.0))
		p.append(at + Vector2(cos(a) * r, sin(a) * r * 0.64))
	c.draw_colored_polygon(p, own * tint)
	var low := PackedVector2Array()
	for i in 15: low.append(p[i] - Vector2(0, w * 0.025))
	c.draw_polyline(low, own.darkened(0.28) * tint, w * 0.05, true)
	for i in 11:
		var q := at + Vector2(sin(i * 2.4) * w * 0.25, cos(i * 3.7) * w * 0.14 - w * 0.03)
		c.draw_circle(q, w * (0.012 + 0.008 * (i % 3)), (own.lightened(0.28) if i % 2 else own.darkened(0.22)) * tint)
	p.append(p[0])
	c.draw_polyline(p, Color(0.12, 0.075, 0.05, tint.a), maxf(1.6, w * 0.026), true)

# ---- the belt ----

const CELL := 66.0
const STEP := 74.0

static func belt_at(size: Vector2, i: int) -> Vector2:
	return Vector2(size.x / 2.0 + (i - 2.5) * STEP, size.y - 27.0 - CELL / 2.0)

## The six at his belt, the one in his hand marked, its name and price over them; the few keys beside them, small.
static func belt(c: Control, size: Vector2, keys: bool) -> void:
	var a := belt_at(size, 0) - Vector2.ONE * (CELL / 2.0 + 9.0)
	var plate := Rect2(a, Vector2(STEP * 5.0 + CELL + 18.0, CELL + 18.0))
	UiLook.nine(c, "shadow", plate.grow(20.0), Color(1, 1, 1, 0.6))
	UiLook.nine(c, "plaque", plate)
	for i in 6:
		var k: String = Builder.belt[i]
		var at := belt_at(size, i)
		var may := Builder.may(k)
		UiLook.nine(c, "slot", Rect2(at - Vector2(CELL, CELL) / 2.0, Vector2(CELL, CELL)))
		if may: put(c, k, at + Vector2(0, 2), CELL * 0.92, Color.WHITE if Play.can(Builder.price(k)) else Color(1, 1, 1, 0.45))
		if k == Builder.k and may: UiLook.put(c, "slot_now", at, CELL / 58.0)
		UiLook.write(c, str(i + 1), at + Vector2(-CELL / 2.0 + 5.5, -CELL / 2.0 + 15.0), 14, Color(UiLook.GOLD if k == Builder.k else UiLook.DIM, 0.95), UiLook.bold, 0.0, 1.5)
	var y := plate.position.y - 20.0
	var cost := Builder.price(Builder.k)
	var name := Builder.label(Builder.k)
	var nw := UiLook.wide(name, 22, UiLook.bold)
	var pw := Hud.price(c, cost, Vector2.ZERO, true) + 20.0 if cost else 0.0
	var x := size.x / 2.0 - (nw + pw) / 2.0
	UiLook.write(c, name, Vector2(x, y + 7.0), 22, UiLook.BRIGHT, UiLook.bold, 0.0, 2.6)
	if cost: Hud.price(c, cost, Vector2(x + nw + 20.0 + (pw - 20.0) / 2.0, y))
	if not keys: return
	var rows := [["Right mouse", "Pieces"], ["Wheel", "Wider" if Builder.is_brush(Builder.k) else "Turn"], ["X", "Free"], ["Z", "Undo"], ["Del", "Take away"], ["B", "Done"]]
	for i in rows.size():
		var at := Vector2(plate.end.x + 34.0 + (i / 3) * 104.0, plate.position.y + 14.0 + (i % 3) * 29.0)
		c.draw_set_transform(at, 0.0, Vector2(0.80, 0.80))
		var kw := UiLook.key(c, rows[i][0], Vector2.ZERO, 0.0, true)
		UiLook.key(c, rows[i][0], Vector2(maxf(kw, 27.0) / 2.0 - 8.0, 0), 0.92)
		UiLook.write(c, rows[i][1], Vector2(maxf(kw, 27.0) + 2.0, 6.0), 19, Color(UiLook.CREAM, 0.92), UiLook.medium, 0.0, 2.2)
	c.draw_set_transform(Vector2.ZERO)
