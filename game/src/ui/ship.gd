class_name UiShip
extends UiPanel
## What the karve wears (Ship.looks): every colour, pattern and stem head at once, in sections, on a board at the right. The eye goes out to her and her sail is
## let down while it stands open. The pointer over a tile shows it on her at once, a press keeps it. Held beside the board, the pointer goes round her.

const PAD := 30.0
const TOP := 64.0
const HEAD := 25.0               ## a section's words, and the room under its tiles
const UNDER := 13.0
const GAP := 6.0
const W := 8 * 48.0 + 7 * GAP + PAD * 2.0
const SIZE := {"sail_a": Vector2(48, 44), "sail_b": Vector2(48, 44), "pattern": Vector2(80.4, 74), "rail": Vector2(96, 36), "paint_a": Vector2(48, 48), "paint_b": Vector2(48, 48), "head": Vector2(102, 82)}
const FAR := 160.0               ## from further off than this he cannot see her
const ACROSS := 5                ## the pictures: the sails' patterns, and under them the stem heads

var _rows: Array = []
var _tiles := {}                 ## row's id: {choice's id: Button}
var _hold: Control               ## the board and what is on it, made smaller where the glass is low
var _plate: UiSlate
var _heads := {}                 ## row's id: where its words stand
var _high := 0.0
var _over := []                  ## [row, choice] under the pointer
var _tried := {}                 ## what is seen on her now
var _shake := 0.0                ## he pressed what he does not know: the reason lights up
var _sheet: Array = []
var _cloth := {}                 ## pattern: the two meshes on the sheet
var _spin := 0.0                 ## how he has turned the eye round her, and drawn it nearer
var _near := 1.0
var _from := 0.0
var _down := 0.0                 ## how far her sail is let down for him to see it
var _held := false
var _here := false               ## she lies where he can see her

func build() -> void:
	dim = 0.0
	_hold = Control.new()
	_hold.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hold)
	_plate = UiSlate.on(_hold, _paint)
	resized.connect(func(): if visible: _lay())
	gui_input.connect(_on_glass)

func enter(_id: Variant) -> void:
	var b = Ship.at()
	var h = Main.it.hero
	_here = b != null and Vector2(b.x - h.p.x, b.z - h.p.z).length() < FAR
	if not _here:
		UI.note("She lies by another shore")
		UI.shut.call_deferred(true)
		return
	_over = []
	_spin = 0.0
	_near = 1.0
	_held = false
	_down = b.hung
	_from = _best(b)
	_bake()
	refresh()

func leave() -> void:
	_over = []
	if _here: Ship.dress({})
	Main.it.view.shows = null

func refresh() -> void:
	_rows = Ship.looks()
	for r: Dictionary in _rows:
		if not _tiles.has(r.id):
			_tiles[r.id] = {}
			for q: Dictionary in r.of: _tiles[r.id][q.id] = _tile(r.id, q.id)
	_lay()
	_show()

func _tile(row: String, k: String) -> Button:
	var chip: bool = row == "rail"
	var b := button(_hold, _choice(row, k).n if chip else "", _keep.bind(row, k), "Chip" if chip else "Bare")
	b.toggle_mode = chip
	b.name = "%s_%s" % [row, k]
	b.size = SIZE[row]
	if not chip: b.draw.connect(_paint_tile.bind(b, row, k))
	b.mouse_entered.connect(func():
		Snd.say("tap", 0.14, 1.5)
		_over = [row, k]
		_show())
	b.mouse_exited.connect(func():
		if _over == [row, k]:
			_over = []
			_show())
	return b

## What a row's choice is: {id, n, c, now, ok, why}.
func _choice(row: String, k: String) -> Dictionary:
	for r: Dictionary in _rows: if r.id == row: for q: Dictionary in r.of: if q.id == k: return q
	return {}

## The tiles in their places. A row that has no say in what she wears is left out, and those under it move up.
func _lay() -> void:
	var y := TOP
	var full := TOP
	for r: Dictionary in _rows:
		var s: Vector2 = SIZE[r.id]
		var tall := HEAD + s.y + UNDER
		full += tall
		if r.on: _heads[r.id] = Vector2(PAD + 1.0, y + 17.0)
		else: _heads.erase(r.id)
		var x := PAD
		for k: String in _tiles[r.id]:
			_tiles[r.id][k].visible = r.on
			_tiles[r.id][k].position = Vector2(x, y + HEAD).round()
			x += s.x + GAP
		if r.on: y += tall
	_high = y + 12.0
	var k := minf(1.0, (size.y - 28.0) / (full + 12.0))
	_hold.scale = Vector2(k, k)
	_hold.position = Vector2(size.x - W * k - maxf(26.0, size.x * 0.025), maxf(14.0, (size.y - (full + 12.0) * k) / 2.0)).round()
	_hold.size = Vector2(W, full)

func _keep(row: String, k: String) -> void:
	if not _choice(row, k).ok:
		_shake = 1.0
		Snd.say("block", 0.3)
		return
	Snd.say("lay", 0.5)
	Ship.dress({row: k})
	refresh()

## She is seen in what she wears and in what the pointer is over.
func _show() -> void:
	var l := {}
	if _over: l[_over[0]] = _over[1]
	Ship.dress(l, false)
	_tried = Ship.look()
	_tried.merge(l, true)
	_dye()
	_plate.queue_redraw()
	for r in _tiles: for k in _tiles[r]: _tiles[r][k].queue_redraw()
	for k in _tiles.rail: _tiles.rail[k].set_pressed_no_signal(_choice("rail", k).now)

# ---- the eye ----

## The side of her the eye goes to: ahead of her and to one side, over water, with nothing in between and the sun on her.
func _best(b: Hull) -> float:
	var best := -1e9
	var to := 0.0
	var h = Main.it.hero
	for a: float in [0.85, -0.85, 0.55, -0.55, 1.25, -1.25, 1.9, -1.9]:
		var way := b.yaw + a
		var good := -absf(absf(a) - 0.85)
		for d: float in [6.0, 9.0, 12.0]:
			var p := Vector2(b.x + sin(way) * d, b.z + cos(way) * d)
			if Land.height(p.x, p.y) > 0.4: good -= 1.5
			for t: Array in Things.near(p.x, p.y): if Vector2(t[0], t[1]).distance_to(p) < t[2] + 1.2: good -= 1.0
		good += 0.7 * Vector2(sin(way), cos(way)).dot(Vector2(Sky3.now.sunDir.x, Sky3.now.sunDir.z))
		good += 0.25 * Vector2(sin(way), cos(way)).dot(Vector2(h.p.x - b.x, h.p.z - b.z).normalized())
		if good > best:
			best = good
			to = way
	return to

func step(dt: float) -> void:
	var b = Ship.at()
	if b == null or not _here: return
	if _shake > 0.0:
		_shake = maxf(0.0, _shake - dt * 1.6)
		_plate.queue_redraw()
	# her sail comes down, a little of the wind in it, and is braced towards the eye
	_down = minf(1.12, _down + dt * 0.7)
	b.hung = _down
	b.full = Hero.toward(b.full, 0.55, 1.5, dt)
	b.boom = Hero.toward(b.boom, 0.42 * signf(wrapf(_from - b.yaw, -PI, PI)), 1.2, dt)
	# she stands in the middle of what the board leaves free, as large as it has room for
	var free := _hold.position.x
	var half := size.y / 2.0 / tan(deg_to_rad(Main.it.cam.fov / 2.0))
	var far := clampf(half * 9.4 / minf(free - 40.0, size.y * 0.98), 10.5, 19.0)
	Main.it.view.shows = {"at": Vector3(b.x, 2.75, b.z), "yaw": _from + _spin, "pitch": 0.13, "far": far * _near, "aside": atan((size.x - free) / 2.0 / half)}

func _on_glass(e: InputEvent) -> void:
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_LEFT: _held = e.pressed
		elif e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_UP: _near = maxf(0.62, _near * 0.93)
		elif e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_DOWN: _near = minf(1.35, _near * 1.07)
	elif e is InputEventMouseMotion and _held: _spin = clampf(_spin - e.relative.x * 0.005, -1.3, 1.3)

# ---- the pictures ----

## Every pattern as the sail itself and every head as itself, set up before an eye of their own; the cloth is dyed anew when she is.
func _bake() -> void:
	if _sheet: return
	_sheet = UiPieces.sheet(ACROSS, 2, UiPieces.cell(96.0))
	var i := 0
	for k: String in Ship.PATTERN:
		var turn := Basis(Vector3.RIGHT, 0.05) * Basis(Vector3.UP, 0.30)
		var a: Mesh = Data.mesh("sail%sA" % Ship.PATTERN[k].m)
		var b: Mesh = Data.mesh("sail%sB" % Ship.PATTERN[k].m)
		var box := UiPieces._seen(a.get_aabb().merge(b.get_aabb()), turn)
		var s := 0.92 / box.size.x
		_cloth[k] = [UiPieces.stand(_sheet[0], a, turn, box, s, Vector2(i, 0)), UiPieces.stand(_sheet[0], b, turn, box, s, Vector2(i, 0))]
		i += 1
	i = 0
	for k: String in Ship.HEAD:
		var turn := Basis(Vector3.RIGHT, 0.10) * Basis(Vector3.UP, 1.05)
		var m: Mesh = Data.mesh(Ship.HEAD[k].m)
		var box := UiPieces._seen(m.get_aabb(), turn)
		UiPieces.stand(_sheet[0], m, turn, box, 0.94 / box.size.y, Vector2(i, 1))
		i += 1

func _dye() -> void:
	if not _sheet: return
	for k: String in _cloth:
		for i in 2:
			var c := Color(Ship.SAIL[_tried.sail_a if i == 0 or k == "plain" else _tried.sail_b].c as String).srgb_to_linear()
			_cloth[k][i].set_instance_shader_parameter("tint", Vector4(c.r, c.g, c.b, 1.0))
	for v: SubViewport in _sheet: v.render_target_update_mode = SubViewport.UPDATE_ONCE

# ---- drawing ----

func _paint(c: Control) -> void:
	UiLook.board(c, Rect2(0, 0, W, _high))
	UiLook.write(c, "Her looks", Vector2(W / 2.0, 46.0), 28, UiLook.CREAM, UiLook.bold, 0.5)
	for r: Dictionary in _rows:
		if not _heads.has(r.id): continue
		var at: Vector2 = _heads[r.id]
		UiLook.write(c, r.n, at, 17, UiLook.OCHRE, UiLook.bold)
		# what is under the pointer, or what she wears; and why not
		var on: bool = _over and _over[0] == r.id
		for q: Dictionary in r.of:
			if not (q.id == _over[1] if on else q.now): continue
			var x := UiLook.wide(r.n, 17, UiLook.bold) + 12.0
			if r.id != "rail": UiLook.write(c, q.n, at + Vector2(x, 0), 16, UiLook.BRIGHT if on else UiLook.DIM, UiLook.medium)
			if not q.ok: UiLook.write(c, q.why, Vector2(W - PAD, at.y), 15, UiLook.DIM.lerp(UiLook.SHORT, _shake), UiLook.italic, 1.0)

func _paint_tile(b: Button, row: String, k: String) -> void:
	var q := _choice(row, k)
	if q.is_empty(): return
	var r := Rect2(Vector2.ZERO, SIZE[row])
	var over := b.is_hovered()
	var ink := Color(1, 1, 1, 1.0 if q.ok else 0.66 if over else 0.42)
	UiLook.nine(b, "slot", r, Color(1.35, 1.28, 1.15) if over else Color.WHITE if q.ok else Color(1, 1, 1, 0.6))
	match row:
		"sail_a", "sail_b": _swatch(b, r.grow(-6.0), Color(q.c as String), ink.a)
		"paint_a", "paint_b": _shield(b, r.get_center(), 17.5, Color(q.c as String), ink.a)
		"pattern": _of_sheet(b, Vector2(Ship.PATTERN.keys().find(k), 0), r.get_center(), 74.0, ink)
		"head": _of_sheet(b, Vector2(Ship.HEAD.keys().find(k), 1), r.get_center(), 78.0, ink)
	if q.now: b.draw_rect(r.grow(-1.5), UiLook.GOLD, false, 2.4)

func _of_sheet(c: CanvasItem, place: Vector2, at: Vector2, w: float, tint: Color) -> void:
	var cell: float = _sheet[1].size.x / float(ACROSS)
	c.draw_texture_rect_region(_sheet[1].get_texture(), Rect2(at - Vector2(w, w) / 2.0, Vector2(w, w)), Rect2(place * cell, Vector2(cell, cell)), tint)

## A piece of cloth in its colour, two soft folds in it.
func _swatch(c: CanvasItem, r: Rect2, colour: Color, a: float) -> void:
	c.draw_rect(r, Color(colour, a))
	for i in 2:
		var x := r.position.x + r.size.x * (0.30 + 0.38 * i)
		for j in 4:
			c.draw_rect(Rect2(x - 1.0 - j, r.position.y, 2.0 + j * 2.0, r.size.y), Color(0.10, 0.06, 0.08, 0.055 * a))
			c.draw_rect(Rect2(x + 5.0 - j * 0.5, r.position.y, 1.0 + j, r.size.y), Color(1.0, 0.95, 0.82, 0.05 * a))
	c.draw_rect(r, Color(UiLook.EDGE, 0.85 * a), false, 1.6)

## A round shield in its colour, its rim and its boss.
func _shield(c: CanvasItem, at: Vector2, w: float, colour: Color, a: float) -> void:
	c.draw_circle(at, w + 1.2, Color(UiLook.EDGE, a), true, -1.0, true)
	c.draw_circle(at, w - 0.6, Color(colour, a), true, -1.0, true)
	for i in range(-1, 2):
		var h := sqrt(w * w - pow(i * w * 0.5, 2.0)) - 1.0
		c.draw_line(at + Vector2(i * w * 0.5, -h), at + Vector2(i * w * 0.5, h), Color(0.08, 0.05, 0.05, 0.22 * a), 1.2, true)
	c.draw_arc(at, w - 1.6, 0.0, TAU, 40, Color(0.46, 0.33, 0.21, a), 2.4, true)
	c.draw_arc(at, w - 5.0, PI * 1.05, PI * 1.6, 14, Color(1.0, 0.95, 0.82, 0.30 * a), 2.0, true)
	c.draw_circle(at, 5.6, Color(UiLook.EDGE, a), true, -1.0, true)
	c.draw_circle(at, 4.4, Color(0.50, 0.49, 0.47, a), true, -1.0, true)
	c.draw_circle(at + Vector2(-1.2, -1.4), 1.6, Color(0.86, 0.84, 0.78, a), true, -1.0, true)
