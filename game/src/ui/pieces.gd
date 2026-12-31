class_name UiPieces
extends RefCounted
## The pictures of what he can build, and the belt of six he holds while he builds. The pieces are set up before an eye of their own once, the first time
## he builds, all on one sheet; from then on a picture is a cut of that sheet.

const ACROSS := 10

static var _sheet: SubViewport          ## the pieces in their light,
static var _inked: SubViewport          ## and the same with their ink line
static var _cell := 192.0
static var _at := {}                    ## which place on the sheet: kind -> number
static var _mat: ShaderMaterial

static func start() -> void:
	_sheet = null
	_inked = null
	_at = {}

static func ready() -> bool: return _inked != null

## Set up all of them and draw the sheet once.
static func bake() -> void:
	if ready() or Build.LIST.is_empty(): return
	var kinds: Array = Build.LIST.filter(func(k): return Decor.tile_of(k) == k and not Decor.has(k) and Build.shape_of(k) != null).map(func(k): return [k, 0]) + Decor.forms()
	_cell = cell(104.0)
	var two := sheet(ACROSS, ceili(kinds.size() / float(ACROSS)), _cell)
	_sheet = two[0]
	_inked = two[1]
	for i in kinds.size():
		var k: String = kinds[i][0]
		var tile := Decor.tile_of(k)
		_at["%s %d" % kinds[i]] = i
		var turn := Basis(Vector3.RIGHT, 0.42) * Basis(Vector3.UP, _yaw(k))
		var mesh := Build.shape_of(k, kinds[i][1])
		var box := _seen(mesh.get_aabb(), turn)
		stand(_sheet, mesh, turn, box, minf(0.84 / maxf(box.size.x, box.size.y), 1.7 if Decor.has(tile) else 0.62), Vector2(i % ACROSS, i / ACROSS))

## So many of the screen's own points a picture of so many units takes.
static func cell(units: float) -> float:
	var w := UI.it.get_window()
	return clampf(roundf(minf(w.size.x / float(UI.WIDE), w.size.y / float(UI.HIGH)) * w.content_scale_factor * units), units, units * 2.5)

## A sheet for pictures of shapes, so many places across and down, each a metre before an eye of its own: [the shapes in their light, the same with their ink line].
static func sheet(across: int, down: int, big_: float) -> Array:
	var big := Vector2i(int(big_ * across), int(big_ * down))
	var bare_ := SubViewport.new()
	bare_.own_world_3d = true
	bare_.transparent_bg = true
	bare_.msaa_3d = Viewport.MSAA_4X
	bare_.positional_shadow_atlas_size = 0
	bare_.size = big
	bare_.render_target_update_mode = SubViewport.UPDATE_ONCE
	var eye := Camera3D.new()
	eye.projection = Camera3D.PROJECTION_ORTHOGONAL
	eye.keep_aspect = Camera3D.KEEP_WIDTH
	eye.size = across
	eye.position = Vector3(across / 2.0, -down / 2.0, 50.0)
	eye.near = 1.0
	eye.far = 100.0
	var bare := Environment.new()
	bare.background_mode = Environment.BG_CLEAR_COLOR
	bare.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	bare.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	eye.environment = bare
	eye.compositor = Compositor.new()
	bare_.add_child(eye)
	var inked := SubViewport.new()
	inked.transparent_bg = true
	inked.disable_3d = true
	inked.size = big
	inked.render_target_update_mode = SubViewport.UPDATE_ONCE
	var over := TextureRect.new()
	over.texture = bare_.get_texture()
	over.size = big
	var ink := ShaderMaterial.new()
	ink.shader = load("res://ui/shader/piece_ink.gdshader")
	ink.set_shader_parameter("wide", big_ / 88.0)
	over.material = ink
	inked.add_child(over)
	inked.add_child(bare_)
	UI.it.add_child(inked)
	return [bare_, inked]

## A shape set up in its place on a sheet: turned so, s times its size, the middle of box (see _seen) in the middle of the place.
static func stand(where: SubViewport, mesh: Mesh, turn: Basis, box: AABB, s: float, place: Vector2) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = load("res://ui/shader/piece.gdshader")
	m.material_override = _mat
	m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	m.transform = Transform3D(turn.scaled(Vector3(s, s, s)), Vector3(place.x + 0.5, -place.y - 0.5, 0.0) - box.get_center() * s)
	where.add_child(m)
	return m

## How a piece is turned to its picture: what is flat a little aslant, what is long nearly side on.
static func _yaw(k: String) -> float:
	if k in ["rug", "mat", "bearRug"]: return 0.5
	if Faces.knows(k) or k in ["wall", "daub", "logs", "half", "window", "door", "gate", "logBig", "elmW", "gable", "gableL", "stoneT", "stoneW", "fence", "wattle", "rail", "skirt", "skirtS"]: return -0.42
	if k == "leanTo": return PI - 1.15      # from behind, where the boughs are
	if k in ["stackA", "benchW", "dryF"]: return -0.35
	if k in ["bed", "bedC", "loom", "bench", "elmTable", "table"]: return 0.60
	return -0.62

## What of a box is seen when it is turned: its place across and up the picture.
static func _seen(b: AABB, turn: Basis) -> AABB:
	var o := AABB(turn * b.get_endpoint(0), Vector3.ZERO)
	for i in range(1, 8): o = o.expand(turn * b.get_endpoint(i))
	return o

## A piece's picture about a point, w wide.
static func put(c: CanvasItem, k: String, at: Vector2, w: float, tint := Color.WHITE) -> void:
	if Builder.is_brush(k): _earth(c, k, at, w, tint)
	else: _put(c, "%s %d" % Builder.form(k) if Decor.has(k) else k + " 0", at, w, tint)      # a decoration as he last chose it

static func _put(c: CanvasItem, form: String, at: Vector2, w: float, tint: Color) -> void:
	if not ready() or not _at.has(form): return
	var i: int = _at[form]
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

const FORM := 44.0        ## from one form to the next

## Whether the forms of the decoration in his hand stand over its name: when there is more than one.
static func row_up() -> bool: return Builder.on and not Builder.is_open and not Builder.wreck and not Moved.on() and Decor.has(Builder.k) and Decor.known(Builder.k).size() > 1

## So much higher stands what has its place right over the bar of six: over a piece's name, and over the forms of a decoration.
static func over() -> float: return (54.0 if Builder.on else 0.0) + (50.0 if row_up() else 0.0)

## All the forms he knows of the tile in his hand, small, over its name: the one he has is lit, those the wheel goes through where he looks are clear, and what belongs somewhere else is faint.
static func _forms(c: Control, mid: Vector2) -> void:
	var L := Decor.known(Builder.k)
	var now := Builder.form(Builder.k)
	var here: Array = Builder.ghost.kinds if Builder.ghost != null else []
	var r := Rect2(mid - Vector2(L.size() * FORM, FORM) / 2.0, Vector2(L.size() * FORM, FORM))
	UiLook.nine(c, "shadow", r.grow(18.0), Color(1, 1, 1, 0.55))
	for i in L.size():
		var at := r.position + Vector2((i + 0.5) * FORM, FORM / 2.0)
		var on: bool = L[i][0] == now[0] and (L[i][1] == now[1] or not L[i][0] in Faces.KINDS)
		var goes: bool = here.any(func(e: Array) -> bool: return e[0] == L[i][0] and (e[1] == L[i][1] or e[1] < 0 or not e[0] in Faces.KINDS))
		UiLook.put(c, "pocket", at, FORM / UiLook.measure("pocket").x * 1.03, 0.0, Color(1, 1, 1, 1.0 if on or goes else 0.72))
		_put(c, "%s %d" % L[i], at + Vector2(0, 1), FORM * 0.90, Color(1, 1, 1, 1.0 if on or goes else 0.28))
	for i in L.size():
		if L[i][0] == now[0] and (L[i][1] == now[1] or not L[i][0] in Faces.KINDS): UiLook.put(c, "pocket_now", r.position + Vector2((i + 0.5) * FORM, FORM / 2.0), FORM / 58.0)

static func belt_at(size: Vector2, i: int) -> Vector2:
	return Vector2(size.x / 2.0 + (i - 2.5) * STEP, size.y - 27.0 - CELL / 2.0)

## The six at his belt, the one in his hand marked, its name and price over them; the few keys beside them, small. A piece in his hand that is none of the six has a place of its own before them.
static func belt(c: Control, size: Vector2, keys: bool) -> void:
	var plate := Rect2(belt_at(size, 0) - Vector2.ONE * CELL / 2.0 - Hud.STRAP, UiLook.measure("belt_build"))      # the bag's belt, as while he plays (tools/ui/carve.py, belt6)
	UiLook.nine(c, "shadow", plate.grow(9.0), Color(1, 1, 1, 0.8))
	UiLook.lay(c, "belt_build", plate)
	var six := Builder.six()
	for i in 6:
		var k: String = six[i]
		var at := belt_at(size, i)
		var may := Builder.may(k)
		if may: put(c, k, at + Vector2(0, 2), CELL * 0.92, Color.WHITE if Play.can(Builder.price(k)) else Color(1, 1, 1, 0.45))
		if k == Builder.k and may and not Builder.wreck and not Moved.on(): UiLook.put(c, "pocket_now", at, CELL / 58.0)
		UiLook.write(c, str(i + 1), at + Vector2(-CELL / 2.0 + 5.5, -CELL / 2.0 + 15.0), 14, Color(UiLook.GOLD if k == Builder.k and not Builder.wreck else UiLook.DIM, 0.95), UiLook.bold, 0.0, 1.5)
		var since: int = Time.get_ticks_msec() - int(Builder.fresh_in.get(i, -9999))
		if since < 450:      # just put there
			c.draw_rect(Rect2(at - Vector2(CELL, CELL) / 2.0, Vector2(CELL, CELL)).grow(-1.0), Color(UiLook.GOLD, 1.0 - since / 450.0), false, 3.0)
			c.queue_redraw.call_deferred()
	if (Moved.on() or not Builder.k in six and Builder.may(Builder.k)) and not Builder.wreck:
		var at := belt_at(size, 0) - Vector2(STEP + 30.0, 0)
		var r := Rect2(at - Vector2(CELL, CELL) / 2.0, Vector2(CELL, CELL))
		UiLook.nine(c, "shadow", r.grow(14.0), Color(1, 1, 1, 0.6))
		UiLook.put(c, "pocket", at, CELL / UiLook.measure("pocket").x * 1.06)
		put(c, Builder.k, at + Vector2(0, 2), CELL * 0.92, Color.WHITE if Play.can(Builder.price(Builder.k)) else Color(1, 1, 1, 0.45))
		UiLook.put(c, "pocket_now", at, CELL / 58.0)
	var y := plate.position.y - 20.0
	var cost := Builder.back() if Builder.wreck else Builder.price(Builder.k)
	var name := Builder.goes() if Builder.wreck else Builder.label(Builder.k)
	var nw := UiLook.wide(name, 22, UiLook.bold)
	var pw := Hud.price(c, cost, Vector2.ZERO, true, Builder.wreck) + 20.0 if cost else 0.0
	var x := size.x / 2.0 - (nw + pw) / 2.0
	UiLook.write(c, name, Vector2(x, y + 7.0), 22, Color("ff9a7c") if Builder.wreck else UiLook.BRIGHT, UiLook.bold, 0.0, 2.6)
	if cost: Hud.price(c, cost, Vector2(x + nw + 20.0 + (pw - 20.0) / 2.0, y), false, Builder.wreck)
	if row_up(): _forms(c, Vector2(size.x / 2.0, y - 44.0))
	if not keys and not Builder.wreck: return
	var brush := Builder.is_brush(Builder.k)
	var rows := [["Right mouse", "Pieces"], ["Wheel", "Wider" if brush else "Turn"], ["Z", "Undo"], ["V", "The same"], ["F", "Take down"], ["B", "Done"]]
	if Builder.wreck: rows = [["Left mouse", "Take it down"], ["Z", "Undo"], ["F", "Build again"], ["Right mouse", "Pieces"], ["B", "Done"]]
	elif Moved.on(): rows = [["Left mouse", "Set it down"], ["Wheel", "Turn"], ["G", "Put it back"]]
	elif Builder.is_open: rows = [["Left mouse", "Take it"], ["1 to 6", "Put it there"], ["Right mouse", "Shut"]]
	elif not brush:
		if Decor.has(Builder.k): rows = [["Right mouse", "Pieces"], ["Wheel", "Another kind"], ["Alt + wheel", "Turn"], ["V", "The same"], ["Z", "Undo"], ["X", "Free"], ["Ctrl + wheel", "Higher, lower"], ["F", "Take down"], ["G", "Move"], ["B", "Done"]]
		else: rows.append_array([["Ctrl + wheel", "Higher, lower"], ["Q", "Next point"], ["X", "Free"], ["G", "Move"]])
		if Dress.can(Builder.k): rows.append(["Shift + wheel", "Out, in"])
	var side := plate.end.x + 34.0
	var most := 0.0
	for i in rows.size():
		if i % 3 == 0 and i:      # the next column stands clear of the widest of this one
			side += most + 18.0
			most = 0.0
		most = maxf(most, 0.80 * (maxf(UiLook.key(c, rows[i][0], Vector2.ZERO, 0.0, true), 27.0) + 2.0 + UiLook.wide(rows[i][1], 19, UiLook.medium)))
		var at := Vector2(side, plate.position.y + 14.0 + (i % 3) * 29.0)
		c.draw_set_transform(at, 0.0, Vector2(0.80, 0.80))
		var kw := UiLook.key(c, rows[i][0], Vector2.ZERO, 0.0, true)
		UiLook.key(c, rows[i][0], Vector2(maxf(kw, 27.0) / 2.0 - 8.0, 0), 0.92)
		UiLook.write(c, rows[i][1], Vector2(maxf(kw, 27.0) + 2.0, 6.0), 19, Color(UiLook.CREAM, 0.92), UiLook.medium, 0.0, 2.2)
	c.draw_set_transform(Vector2.ZERO)
