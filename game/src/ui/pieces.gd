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
	_small = []
	_looks = {}

static func ready() -> bool: return _inked != null

## Set up all of them and draw the sheet once.
static func bake() -> void:
	if ready() or Build.LIST.is_empty(): return
	var kinds: Array = Build.LIST.filter(func(k): return Decor.tile_of(k) == k and not Decor.has(k) and Build.shape_of(k) != null).map(func(k): return [k, 0]) + Skirts.FORMS.slice(1) + Decor.forms()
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
	else: _put(c, "%s %d" % Builder.form(k) if Decor.has(k) or k == Skirts.TILE else k + " 0", at, w, tint)      # a decoration, and a panel, as he last chose it

static func _put(c: CanvasItem, form: String, at: Vector2, w: float, tint: Color) -> void:
	if ready() and _at.has(form): _cut(c, _inked, _at[form], ACROSS, _cell, at, w, tint)

static func _cut(c: CanvasItem, from: SubViewport, i: int, across: int, cell_: float, at: Vector2, w: float, tint: Color) -> void:
	RenderingServer.canvas_item_add_texture_rect_region(c.get_canvas_item(), Rect2(at - Vector2(w, w) / 2.0, Vector2(w, w)), from.get_texture().get_rid(), Rect2(i % across * cell_, i / across * cell_, cell_, cell_), tint)

# ---- the looks of a wall, a window, a gate: a smaller sheet, each picture made when it is first wanted ----

const MANY := Vector2i(12, 14)      ## more than there are

static var _small: Array = []       ## the shapes in their light, the same with their ink line, how large a place is
static var _looks := {}             ## a look as Looks.row says it -> its place on the sheet
static var _last_made := -1

## The picture of a look about a point. False: it is yet to be made, one each frame.
static func _look(c: CanvasItem, e: Array, at: Vector2, w: float, tint: Color) -> bool:
	if not _looks.has(e):
		if _last_made == Engine.get_process_frames(): return false
		_last_made = Engine.get_process_frames()
		if _small.is_empty() or _looks.size() >= MANY.x * MANY.y:
			if _small: _small[1].queue_free()
			_looks = {}
			var big := cell(FORM)
			_small = sheet(MANY.x, MANY.y, big) + [big]
		var i := _looks.size()
		_looks[e] = i
		var turn := Basis(Vector3.RIGHT, 0.30) * Basis(Vector3.UP, _yaw(e[0]) + (PI if e[3] else 0.0))
		var mesh := _of_look(e)
		var box := _seen(mesh.get_aabb(), turn)
		stand(_small[0], mesh, turn, box, 0.90 / maxf(box.size.x, box.size.y), Vector2(i % MANY.x, i / MANY.x))
		for v: SubViewport in [_small[0], _small[1]]: v.render_target_update_mode = SubViewport.UPDATE_ONCE
	_cut(c, _small[1], _looks[e], MANY.x, _small[2], at, w, tint)
	return true

## Its shape, by itself.
static func _of_look(e: Array) -> ArrayMesh:
	if e[0] == "gate": return Gate.shape(e[2], e[1])
	if Skirts.knows(e[0]): return Skirts.shape(e[0], e[1])
	var p := Build.make(e[0], 0.0, 0.0, 0.0, 0.0, Sorts.cut(e[4]) if e[4] else null)
	p.v = e[1]
	p.skin = e[2]
	return Build.mesh_of(p)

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

## Whether the forms of the piece in his hand stand over its name, when there is more than one: those of a decoration, or the looks of a wall, a window, a gate.
static func row_up() -> bool:
	if not Builder.on or Builder.is_open or Builder.wreck or not Builder.may(Builder.k): return false
	if Decor.has(Builder.k): return not Moved.on() and Decor.known(Builder.k).size() > 1
	if Builder.is_brush(Builder.k): return true
	return Builder.looks.size() > 0 and Builder.looks[1].size() > 1

## So much higher stands what has its place right over the bar of six: over a piece's name, and over its forms.
static func over() -> float: return (54.0 if Builder.on else 0.0) + (50.0 if row_up() else 0.0)

## All the forms he knows of the tile in his hand, small, over its name: the one he has is lit, those the wheel goes through where he looks are clear, and what belongs somewhere else is faint.
static func _forms(c: Control, mid: Vector2) -> void:
	var L := Decor.known(Builder.k)
	var now := Builder.form(Builder.k)
	var here: Array = Builder.ghost.kinds if Builder.ghost != null else []
	var lit := -1
	for i in L.size(): if L[i][0] == now[0] and (L[i][1] == now[1] or not L[i][0] in Faces.KINDS): lit = i
	_pockets(c, mid, L.size(), lit, func(i: int, at: Vector2) -> void:
		var goes: bool = i == lit or here.any(func(e: Array) -> bool: return e[0] == L[i][0] and (e[1] == L[i][1] or e[1] < 0 or not e[0] in Faces.KINDS))
		_pocket(c, at, goes)
		_put(c, "%s %d" % L[i], at + Vector2(0, 1), FORM * 0.90, Color(1, 1, 1, 1.0 if goes else 0.28)))

## All there is of what he has in hand (sorts.gd), each as it would stand there and as he would see it from where he is. The one it is now is lit.
static func _sorts(c: Control, mid: Vector2) -> void:
	var L: Array = Builder.looks[1]
	_pockets(c, mid, L.size(), Builder.looks[0], func(i: int, at: Vector2) -> void:
		_pocket(c, at, true)
		if not _look(c, L[i], at + Vector2(0, 1), FORM * 0.92, Color.WHITE): _next_frame(c))

## The brushes for the ground.
static func _brushes(c: Control, mid: Vector2) -> void:
	var L := Sorts.of("earth")
	_pockets(c, mid, L.size(), L.find(Builder.k), func(i: int, at: Vector2) -> void:
		_pocket(c, at, true)
		_earth(c, L[i], at + Vector2(0, 2), FORM * 0.92, Color.WHITE))

## Drawn once more in the next frame. (Deferred, it would come round again and again within this one, and the game would stand still meanwhile.)
static func _next_frame(c: Control) -> void:
	var f := c.get_tree().process_frame
	if not f.is_connected(c.queue_redraw): f.connect(c.queue_redraw, CONNECT_ONE_SHOT)

static func _pocket(c: Control, at: Vector2, clear: bool) -> void: UiLook.put(c, "pocket", at, FORM / UiLook.measure("pocket").x * 1.03, 0.0, Color(1, 1, 1, 1.0 if clear else 0.72))

static func _pockets(c: Control, mid: Vector2, n: int, lit: int, one: Callable) -> void:
	var r := Rect2(mid - Vector2(n * FORM, FORM) / 2.0, Vector2(n * FORM, FORM))
	UiLook.nine(c, "shadow", r.grow(18.0), Color(1, 1, 1, 0.55))
	for i in n: one.call(i, r.position + Vector2((i + 0.5) * FORM, FORM / 2.0))
	if lit >= 0: UiLook.put(c, "pocket_now", r.position + Vector2((lit + 0.5) * FORM, FORM / 2.0), FORM / 58.0)

const QUIET := 15         ## how large the letters of the quiet row are

## The keys that do something for the piece in his hand, and nothing else, small under the bar of six (settings, "Keys while building"). X stands lit while the piece lies freely.
static func _quiet(c: Control, size: Vector2) -> void:
	if Builder.is_open or Builder.wreck: return
	var L: Array = Builder.keys() if UI.choices.keys else [["X", "free", true]] if Builder.freely else []
	if L.is_empty(): return
	var wide := -26.0
	for q: Array in L: wide += UiLook.wide(q[0], QUIET, UiLook.bold) + 7.0 + UiLook.wide(q[1], QUIET, UiLook.medium) + 26.0
	var x := (size.x - wide) / 2.0
	var y := 0.0
	for q: Array in L:
		var kw := UiLook.wide(q[0], QUIET, UiLook.bold)
		var ww := UiLook.wide(q[1], QUIET, UiLook.medium)
		if q[2]: UiLook.nine(c, "key", Rect2(x - 9.0, size.y - 25.5, kw + ww + 25.0, 25.0))
		y = size.y - (9.0 if q[2] else 6.5)      # (on the key's face, over its lower edge)
		UiLook.write(c, q[0], Vector2(x, y), QUIET, UiLook.INK if q[2] else Color(UiLook.GOLD, 0.92), UiLook.bold, 0.0, 0.0 if q[2] else 2.6)
		UiLook.write(c, q[1], Vector2(x + kw + 7.0, y), QUIET, UiLook.INK if q[2] else Color(UiLook.CREAM, 0.92), UiLook.bold if q[2] else UiLook.medium, 0.0, 0.0 if q[2] else 2.6)
		x += kw + 7.0 + ww + 26.0

static func belt_at(size: Vector2, i: int) -> Vector2:
	return Vector2(size.x / 2.0 + (i - 2.5) * STEP, size.y - (37.0 if UI.choices.keys else 27.0) - CELL / 2.0)

## A piece's picture in a place of the bar: in the size he has it there.
static func _belted(c: Control, k: String, part: int, at: Vector2, tint: Color) -> void:
	if part == Sorts.WHOLE or Decor.has(k) or Builder.is_brush(k): put(c, k, at, CELL * 0.92, tint)
	elif not _look(c, [k, 0, "", false, part], at, CELL * 0.92, tint): _next_frame(c)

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
		var now: bool = i == Builder.slot and k == Builder.k and not Builder.wreck
		if may: _belted(c, k, Builder.size_of(i), at + Vector2(0, 2), Color.WHITE if Play.can(Builder.price(k, 0, -1, Builder.size_of(i))) else Color(1, 1, 1, 0.45))
		if now and may and not Moved.on(): UiLook.put(c, "pocket_now", at, CELL / 58.0)
		UiLook.write(c, str(i + 1), at + Vector2(-CELL / 2.0 + 5.5, -CELL / 2.0 + 15.0), 14, Color(UiLook.GOLD if now else UiLook.DIM, 0.95), UiLook.bold, 0.0, 1.5)
		var since: int = Time.get_ticks_msec() - int(Builder.fresh_in.get(i, -9999))
		if since < 450:      # just put there
			c.draw_rect(Rect2(at - Vector2(CELL, CELL) / 2.0, Vector2(CELL, CELL)).grow(-1.0), Color(UiLook.GOLD, 1.0 - since / 450.0), false, 3.0)
			_next_frame(c)
	if (Moved.on() or Builder.slot < 0 and Builder.may(Builder.k)) and not Builder.wreck:
		var at := belt_at(size, 0) - Vector2(STEP + 30.0, 0)
		var r := Rect2(at - Vector2(CELL, CELL) / 2.0, Vector2(CELL, CELL))
		UiLook.nine(c, "shadow", r.grow(14.0), Color(1, 1, 1, 0.6))
		UiLook.put(c, "pocket", at, CELL / UiLook.measure("pocket").x * 1.06)
		_belted(c, Builder.k, Builder.part, at + Vector2(0, 2), Color.WHITE if Play.can(Builder.price(Builder.k)) else Color(1, 1, 1, 0.45))
		UiLook.put(c, "pocket_now", at, CELL / 58.0)
	var y := plate.position.y - 20.0
	var cost := Builder.back() if Builder.wreck else Builder.price(Builder.k)
	var name := Builder.goes() if Builder.wreck else Builder.label(Builder.k)
	var nw := UiLook.wide(name, 22, UiLook.bold)
	var pw := Hud.price(c, cost, Vector2.ZERO, true, Builder.wreck) + 20.0 if cost else 0.0
	var x := size.x / 2.0 - (nw + pw) / 2.0
	UiLook.write(c, name, Vector2(x, y + 7.0), 22, Color("ff9a7c") if Builder.wreck else UiLook.BRIGHT, UiLook.bold, 0.0, 2.6)
	var lit := UiPoints.word_lit()
	if lit > 0.0 and ", by its " in name:      # the point he has just come to with Q, lit for a moment as its corner is
		var by := name.find(", by its ") + 9
		var on := Vector2(x + UiLook.wide(name.left(by), 22, UiLook.bold), y + 7.0)
		UiLook.write(c, name.substr(by), on, 22, Color(1.0, 0.76, 0.34, lit), UiLook.bold, 0.0, 6.0, Color(1.0, 0.62, 0.16, 0.30))
		UiLook.write(c, name.substr(by), on, 22, Color(1.0, 0.80, 0.42, lit), UiLook.bold, 0.0, 2.6)
		_next_frame(c)
	if cost: Hud.price(c, cost, Vector2(x + nw + 20.0 + (pw - 20.0) / 2.0, y), false, Builder.wreck)
	var brush := Builder.is_brush(Builder.k)
	if row_up():
		if Decor.has(Builder.k): _forms(c, Vector2(size.x / 2.0, y - 44.0))
		elif brush: _brushes(c, Vector2(size.x / 2.0, y - 44.0))
		else: _sorts(c, Vector2(size.x / 2.0, y - 44.0))
	_quiet(c, size)
	if not keys and not Builder.wreck: return
	var rows := []
	if Builder.wreck: rows = [["Left mouse", "Take it down"], ["Z", "Undo"], ["F", "Build again"], ["Right mouse", "Pieces"], ["B", "Done"]]
	elif Moved.on(): rows = [["Left mouse", "Set it down"], ["G", "Put it back"]]
	elif Builder.is_open: rows = [["Left mouse", "Take it"], ["Wheel", "Another kind"], ["1 to 6", "Put it there"], ["Right mouse", "Shut"]]
	else:      # what the wheel does stands in the quiet row under the bar
		rows = [["Right mouse", "Pieces"], ["V", "The same"], ["Z", "Undo"], ["F", "Take down"], ["G", "Move"]]
		if not brush and not Decor.has(Builder.k): rows.append(["Q", "Next point"])
		rows.append(["B", "Done"])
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
