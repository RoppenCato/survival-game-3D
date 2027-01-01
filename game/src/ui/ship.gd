class_name UiShip
extends UiPanel
## The yard's board, by the water: which ship, what she wears, what she is fitted out with, her name, what she takes, and his other ships, all at once on one board at the right. She lies on the
## water before his eyes as she will be, and changes as the pointer goes over a tile; a press keeps it. Held beside the board, the pointer goes round her.

const PAD := 28.0
const TOP := 74.0
const HEAD := 24.0               ## a section's words, and the room under its tiles
const UNDER := 11.0
const GAP := 6.0
const W := 8 * 48.0 + 7 * GAP + PAD * 2.0
const SIZE := {"kind": Vector2(66, 56), "sail_a": Vector2(48, 38), "sail_b": Vector2(48, 38), "pattern": Vector2(66, 60), "tar": Vector2(48, 38), "trim": Vector2(48, 38), "rail": Vector2(94, 36),
	"paint_a": Vector2(31, 34), "paint_b": Vector2(31, 34), "head": Vector2(102, 74), "fit": Vector2(102, 34)}
const PRICE := 22.0              ## under the fittings: what each takes
## The sections in lines, some of them side by side: [which, how far in it begins].
const LINES := [[["kind", 0.0]], [["sail_a", 0.0]], [["pattern", 0.0]], [["sail_b", 0.0]], [["tar", 0.0], ["rail", 232.0]], [["trim", 0.0]], [["paint_a", 0.0], ["paint_b", 220.0]], [["head", 0.0]], [["fit", 0.0]]]
const FAR := 160.0               ## from further off than this he cannot see her
const ACROSS := 6                ## the pictures: the sails' patterns, and under them the stem heads

var yard: Variant = null         ## the yard he stands at
var she := {}                    ## the ship on the board: one of his, or the one he thinks of
var plan := {}                   ## the one he thinks of: {kind, name, look, fit}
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
var _seen: Vessel                ## she as she will be, where none of his lies
var _place := {}
var _t := 0.0
var _name: LineEdit
var _dice: Button
var _go: Button
var _call: Button
var _apart: Button
var _fleet: HFlowContainer
var _costs := Vector2.ZERO
var _why := ""

func build() -> void:
	dim = 0.0
	_hold = Control.new()
	_hold.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hold)
	_plate = UiSlate.on(_hold, _paint)
	_name = LineEdit.new()
	_name.name = "ship_name"
	_name.max_length = 22
	_name.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name.placeholder_text = "Her name"
	_name.add_theme_font_size_override("font_size", 23)
	_name.add_theme_color_override("font_color", UiLook.BRIGHT)
	_name.add_theme_color_override("font_placeholder_color", Color(UiLook.DIM, 0.7))
	_name.text_changed.connect(func(t: String): _called(t))
	_name.text_submitted.connect(func(_x: String): _name.release_focus())
	_hold.add_child(_name)
	_dice = button(_hold, "", _roll, "Bare")
	_dice.name = "dice"
	_dice.draw.connect(_paint_dice)
	_go = button(_hold, "", _set_about)
	_go.name = "go"
	_call = button(_hold, "Call her here", _call_her)
	_call.name = "call"
	_apart = button(_hold, "Take her apart", _give_up, "Chip")
	_apart.name = "apart"
	_fleet = HFlowContainer.new()
	_fleet.add_theme_constant_override("h_separation", 6)
	_fleet.add_theme_constant_override("v_separation", 6)
	_hold.add_child(_fleet)
	resized.connect(func(): if visible: _lay())
	gui_input.connect(_on_glass)

func enter(id: Variant) -> void:
	var h = Main.it.hero
	yard = null
	for y: Build.Piece in Shipyard.yards():
		if id != null and y.id == id: yard = y
		elif id == null and yard == null and Vector2(y.x - h.p.x, y.z - h.p.z).length() < 12.0: yard = y
	var b = Ship.at()
	if yard == null and (b == null or Vector2(b.x - h.p.x, b.z - h.p.z).length() > FAR):
		UI.note("She lies by another shore")
		UI.shut.call_deferred(true)
		return
	_over = []
	_spin = 0.0
	_near = 1.0
	_held = false
	_down = 0.0
	_t = 0.0
	if plan.is_empty() or not Shipyard.known(plan.kind):
		var k := "karve" if Shipyard.known("karve") and Fleet.list().any(func(r: Dictionary) -> bool: return int(r.laid) > 0) else "faering"
		plan = {"kind": k, "name": Fleet.roll(k), "look": Fleet.first_look(k), "fit": "none", "fits": []}
	var at_ = Fleet.at_yard(yard) if yard != null else null
	_bake()
	_take(at_ if at_ else plan if yard != null and (b == null or Fleet.list().is_empty() or not _by(b)) else b.rec)

## Whether one of his lies close enough to the yard to be meant.
func _by(c: Ship.Craft) -> bool:
	return yard == null or Vector2(c.x - yard.x, c.z - yard.z).length() < 60.0

func leave() -> void:
	_over = []
	_name.release_focus()
	var c := _craft()
	if c: Ship.dress({}, false, c)
	if c: c.body.fit(c.fit())
	_unsee()
	Main.it.view.shows = null
	if she.has("id"): Play.save()
	if Shipyard.it: Shipyard.it.show_all()

## That ship is on the board now.
func _take(r: Dictionary) -> void:
	var was := _craft()
	if was: Ship.dress({}, false, was)
	she = r
	_over = []
	_name.text = str(r.name)
	_look_out()
	refresh()

## She who floats in this water, if it is one that does.
func _craft() -> Ship.Craft: return Ship.craft(int(she.id)) if she.get("id") else null

func _afloat() -> bool: return she.has("id") and int(she.laid) >= Keels.DONE

## Where she is looked at: where she lies if he can see her there, else by the yard, as she will be.
func _look_out() -> void:
	_unsee()
	var c := _craft()
	var h = Main.it.hero
	if c and Vector2(c.x - h.p.x, c.z - h.p.z).length() < FAR: _place = {"x": c.x, "z": c.z, "yaw": c.yaw, "c": c}
	else:
		_place = Shipyard.berth(yard, she.kind)
		_seen = Vessel.of(she.kind, Ship.look(she))
		_seen.fit(she.get("fit", "none"))
		Main.it.add_child(_seen)
	_from = _best(Vector3(_place.x, 0, _place.z), _place.yaw, Keels.marks(she.kind).L / 10.8)

func _unsee() -> void:
	if _seen: _seen.queue_free()
	_seen = null

func refresh() -> void:
	if she.is_empty(): return
	var look := Ship.look(she)
	_rows = [_kinds()] + Ship.looks(look) + [_fits()]
	for r: Dictionary in _rows:
		if not _tiles.has(r.id): _tiles[r.id] = {}
		for k in _tiles[r.id]: _tiles[r.id][k].set_meta("in", false)
		for q: Dictionary in r.of:
			if not _tiles[r.id].has(q.id): _tiles[r.id][q.id] = _tile(r.id, q.id)
			_tiles[r.id][q.id].set_meta("in", true)
	for q in _fleet.get_children():
		_fleet.remove_child(q)
		q.queue_free()
	var mine := Fleet.list().filter(func(r): return int(r.laid) > 0)
	if mine.size() > (1 if she.has("id") and yard != null and Fleet.at_yard(yard) == she else 0):
		if yard != null and Fleet.at_yard(yard) == null: _chip("A new ship", plan)
		for r: Dictionary in mine: _chip(str(r.name), r)
	_lay()
	_show()

func _chip(n: String, r: Dictionary) -> void:
	var b := button(_fleet, n, _take.bind(r), "Chip")
	b.toggle_mode = true
	b.set_pressed_no_signal(is_same(r, she))

## The ships there are to build, as a row of its own: while she stands on the blocks or floats it is what she is.
func _kinds() -> Dictionary:
	var l := Keels.ORDER.filter(func(k: String) -> bool: return Shipyard.known(k) or she.kind == k)
	return {"id": "kind", "n": "Ship", "on": true, "of": l.map(func(k: String) -> Dictionary:
		var why := Shipyard.no_room(yard, k) if (not she.has("id") or _idle() and she.kind != k) and yard != null else ""
		return {"id": k, "n": Keels.KIND[k].n, "c": "", "now": she.kind == k, "ok": why == "" and (not she.has("id") or she.kind == k or _idle()), "why": why})}

## Nothing is being built at this yard while one that floats is on the board: another kind pressed there is a new ship of that kind (Wayne, QA: a yard laid for the greater ship showed the one he has,
## and every other kind on it was dead).
func _idle() -> bool: return yard != null and _afloat() and Fleet.at_yard(yard) == null

func _fits() -> Dictionary:
	return {"id": "fit", "n": "Fitted out", "on": not Keels.SHORT.has(she.kind) or she.get("fit", "none") != "none", "of": Keels.FIT.keys().map(func(k: String) -> Dictionary:
		var c := _fit_cost(k)
		var ok: bool = not _afloat() or yard != null and Shipyard.can(c, yard) or c.is_empty()
		return {"id": k, "n": Keels.FIT[k].n, "c": "", "now": she.get("fit", "none") == k, "ok": ok, "why": "" if ok else _said(c)})}

## What a fitting costs her now: nothing when she has had it before; one that is not built yet pays for it with the last of her.
func _fit_cost(k: String) -> Dictionary:
	return {} if k == "none" or k in she.get("fits", []) or Grounds.gratis() else Keels.FIT[k].c

static func _said(c: Dictionary) -> String:
	var o := []
	for k: String in c: o.append("%d %s" % [c[k], str(Play.ITEM[k].n).to_lower()])
	return ", ".join(o)

func _tile(row: String, k: String) -> Button:
	var chip: bool = row in ["rail", "fit"]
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
	var y := TOP + 44.0
	_name.position = Vector2(PAD, 58.0)
	_name.size = Vector2(W - PAD * 2.0 - 54.0, 40.0)
	_dice.position = Vector2(W - PAD - 44.0, 57.0)
	_dice.size = Vector2(44, 42)
	_fleet.visible = _fleet.get_child_count() > 0
	if _fleet.visible:
		_fleet.position = Vector2(PAD, y)
		_fleet.size = Vector2(W - PAD * 2.0, 0)
		_fleet.queue_sort()
		y += maxf(36.0, _fleet.get_combined_minimum_size().y) + 10.0
	for l: Array in LINES:
		var tall := 0.0
		for q: Array in l:
			var r := {}
			for o: Dictionary in _rows: if o.id == q[0]: r = o
			if r.is_empty(): continue
			var s: Vector2 = SIZE[r.id]
			if r.on:
				_heads[r.id] = Vector2(PAD + q[1] + 1.0, y + 16.0)
				tall = maxf(tall, HEAD + s.y + UNDER + (PRICE if r.id == "fit" else 0.0))
			else: _heads.erase(r.id)
			var x: float = PAD + q[1]
			for k: String in _tiles[r.id]:
				var b: Button = _tiles[r.id][k]
				b.visible = r.on and b.get_meta("in")
				if not b.visible: continue
				b.position = Vector2(x, y + HEAD).round()
				b.size = s
				x += s.x + (GAP if s.x > 32.0 else 3.0)
		y += tall
	_costs = Vector2(PAD, y + 4.0)
	var next := _next()
	if not next.is_empty(): y += STEP * Keels.steps(she.kind).size() + 14.0 if Keels.SHORT.has(she.kind) else 62.0
	var c := _craft()
	_go.visible = not next.is_empty()
	_go.text = str(next.get("n", ""))
	_apart.visible = she.has("id") and not _afloat()
	_call.visible = _afloat() and yard != null and not (c and _by(c))
	if _go.visible or _call.visible:
		_go.position = Vector2(PAD, y + 6.0)
		_go.size = Vector2(W - PAD * 2.0 - (150.0 if _apart.visible else 0.0), 46)
		_apart.position = Vector2(W - PAD - 140.0, y + 10.0)
		_apart.size = Vector2(140, 38)
		_call.position = Vector2(PAD, y + 6.0)
		_call.size = Vector2(W - PAD * 2.0, 46)
		y += 56.0
	_high = y + 14.0
	var k := minf(1.0, (size.y - 28.0) / _high)
	_hold.scale = Vector2(k, k)
	_hold.position = Vector2(size.x - W * k - maxf(26.0, size.x * 0.025), maxf(14.0, (size.y - _high * k) / 2.0)).round()
	_hold.size = Vector2(W, _high)

## What is to be done to her next: {n: the button's words, c: what the whole of the rest takes, now: what the next step takes}.
func _next() -> Dictionary:
	if yard == null or _afloat(): return {}
	var laid := int(she.get("laid", 0))
	return {"n": Keels.step(she.kind, laid)[1], "c": Shipyard.whole(she, laid), "now": Shipyard.due(she)}

func _keep(row: String, k: String) -> void:
	var q := _choice(row, k)
	if row == "kind" and q.ok and _idle() and she.kind != k: _take(plan)
	if not q.ok or row == "kind" and she.has("id"):
		_shake = 1.0
		Snd.say("block", 0.3)
		return
	Snd.say("lay", 0.5)
	match row:
		"kind":
			var own: bool = _name.text == str(she.name) and str(she.name) in Fleet.pool(she.kind)
			she.kind = k
			if own: _called(Fleet.roll(k), true)
			_look_out()
		"fit":
			var c := _fit_cost(k)
			if _afloat():
				Shipyard.pay(c, yard)
				if k != "none" and not k in she.get("fits", []): she.fits = she.get("fits", []) + [k]
			she.fit = k
			_fit(k)
		_:
			var l := Ship.look(she)
			l[row] = k
			if row == "pattern" and k != "plain" and l.sail_a == l.sail_b:      # two colours are seen, or it is no pattern
				l.sail_b = _other(l.sail_a)
			she.look = l
			if _craft(): Ship.dress({}, true, _craft())
	refresh()

## Another colour of cloth than that one, of those he has.
static func _other(k: String) -> String:
	for o: String in Keels.CLOTH: if o != k and Keels.may("sail_b", o): return o
	return k

func _fit(k: String) -> void:
	if _seen: _seen.fit(k)
	elif _craft(): _craft().body.fit(k)

func _called(t: String, write := false) -> void:
	if she.has("id"): Fleet.call_her(she, t)
	elif t.strip_edges(): she.name = t.strip_edges()
	if write: _name.text = t
	for i in _fleet.get_child_count(): if (_fleet.get_child(i) as Button).button_pressed and she.has("id"): (_fleet.get_child(i) as Button).text = str(she.name)

func _roll() -> void:
	Snd.say("tap", 0.5, 0.8)
	_called(Fleet.roll(she.kind), true)

## The keel laid, or the next step: the board shuts and he sets about it.
func _set_about() -> void:
	var q := _next()
	if q.is_empty(): return
	if not Shipyard.can(q.now, yard):
		_shake = 1.0
		UI.lack(Shipyard.rest(q.now, yard))
		return
	var why := Shipyard.no_room(yard, she.kind) if int(she.get("laid", 0)) == 0 else ""
	if why:
		_shake = 1.0
		Snd.say("block", 0.3)
		_why = why
		return
	var y: Variant = yard
	if not she.has("id"):
		Shipyard.choose(y, plan.kind, plan.look, plan.name, plan.fit)
		plan = {}
	UI.shut()
	Shipyard.build(y)

func _give_up() -> void:
	Shipyard.give_up(yard)
	plan = {"kind": she.kind, "name": she.name, "look": she.look, "fit": she.get("fit", "none"), "fits": []}
	_take(plan)

func _call_her() -> void:
	if Shipyard.call_ship(she, yard): _take(she)

## She is seen in what she wears and in what the pointer is over.
func _show() -> void:
	_why = ""
	_tried = Ship.look(she)
	if _over and Keels.LOOK.has(_over[0]):
		_tried[_over[0]] = _over[1]
		if _tried.pattern != "plain" and _tried.sail_a == _tried.sail_b and _over[0] == "pattern": _tried.sail_b = _other(_tried.sail_a)
	var c := _craft()
	if _seen: _seen.wear(_tried)
	elif c: Ship.dress(_tried, false, c)
	_fit(_over[1] if _over and _over[0] == "fit" else she.get("fit", "none"))
	_dye()
	_plate.queue_redraw()
	for r in _tiles: for k in _tiles[r]: _tiles[r][k].queue_redraw()
	for r in ["rail", "fit"]: for k in _tiles[r]: _tiles[r][k].set_pressed_no_signal(_choice(r, k).get("now", false))

# ---- the eye ----

## The side of her the eye goes to: ahead of her and to one side, over water, with nothing in between and the sun on her.
func _best(at: Vector3, yaw: float, long: float) -> float:
	var best := -1e9
	var to := 0.0
	var h = Main.it.hero
	for a: float in [0.85, -0.85, 0.55, -0.55, 1.25, -1.25, 1.9, -1.9]:
		var way := yaw + a
		var good := -absf(absf(a) - 0.85)
		for d: float in [6.0, 9.0, 12.0]:
			var p := Vector2(at.x + sin(way) * d * long, at.z + cos(way) * d * long)
			if Land.height(p.x, p.y) > 0.4: good -= 1.5
			for t: Array in Things.near(p.x, p.y): if Vector2(t[0], t[1]).distance_to(p) < t[2] + 1.2: good -= 1.0
		good += 0.7 * Vector2(sin(way), cos(way)).dot(Vector2(Sky3.now.sunDir.x, Sky3.now.sunDir.z))
		good += 0.25 * Vector2(sin(way), cos(way)).dot(Vector2(h.p.x - at.x, h.p.z - at.z).normalized())
		if good > best:
			best = good
			to = way
	return to

func step(dt: float) -> void:
	if she.is_empty() or _place.is_empty(): return
	_t += dt
	if _shake > 0.0:
		_shake = maxf(0.0, _shake - dt * 1.6)
		_plate.queue_redraw()
	var M := Keels.marks(she.kind)
	# her sail comes down, a little of the wind in it, and is braced towards the eye
	_down = minf(1.12, _down + dt * 0.9)
	var boom: float = 0.42 * signf(wrapf(_from - float(_place.yaw), -PI, PI)) * smoothstep(0.0, 1.0, _t / 0.8)
	var c: Variant = _place.get("c")
	if c:
		c.hung = _down
		c.full = Hero.toward(c.full, 0.55, 1.5, dt)
		c.boom = Hero.toward(c.boom, boom, 3.0, dt)
	elif _seen:
		var y := Waves.level(_place.x, _place.z)
		_seen.transform = Transform3D(Basis.from_euler(Vector3(0.012 * sin(_t * 0.9), _place.yaw, 0.02 * sin(_t * 1.3 + 1.0))), Vector3(_place.x, y * 0.6, _place.z))
		_seen.rig(minf(1.0, _down), 0.6, boom, 0.0)
		_seen.tick(dt, 0.0, Sky3.now.get("blow", Vector2.ZERO))
		Sea.hull(_seen.transform, 0.0, Keels.hull(she.kind).half, Keels.hull(she.kind).fine)
	# she stands in the middle of what the board leaves free, as large as it has room for
	var free := _hold.position.x
	var half := size.y / 2.0 / tan(deg_to_rad(Main.it.cam.fov / 2.0))
	var high: float = M.masth + 2.6
	var far := maxf(half * high / (size.y * 0.90), half * M.L * 0.86 / maxf(200.0, free - 40.0))
	Main.it.view.shows = {"at": Vector3(_place.x, high * 0.40, _place.z), "yaw": _from + _spin, "pitch": 0.13, "far": far * _near + M.L * (0.12 + 0.24 * smoothstep(12.0, 24.0, M.L)), "aside": atan((size.x - free) / 2.0 / half)}

func _on_glass(e: InputEvent) -> void:
	if e is InputEventMouseButton:
		if e.pressed: _name.release_focus()
		if e.button_index == MOUSE_BUTTON_LEFT: _held = e.pressed
		elif e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_UP: _near = maxf(0.45, _near * 0.93)
		elif e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_DOWN: _near = minf(1.35, _near * 1.07)
	elif e is InputEventMouseMotion and _held: _spin = clampf(_spin - e.relative.x * 0.005, -1.6, 1.6)

# ---- the pictures ----

## Every pattern as the sail itself and every head as itself, set up before an eye of their own; the cloth is dyed anew when she is.
func _bake() -> void:
	if _sheet: return
	_sheet = UiPieces.sheet(ACROSS, 2, UiPieces.cell(96.0))
	var i := 0
	for k: String in Keels.PATTERN:
		var turn := Basis(Vector3.RIGHT, 0.05) * Basis(Vector3.UP, 0.30)
		var a: Mesh = Data.mesh("sail%sA" % PICTURE[k])
		var b: Mesh = Data.mesh("sail%sB" % PICTURE[k])
		var box := UiPieces._seen(a.get_aabb().merge(b.get_aabb()), turn)
		var s := 0.92 / box.size.x
		_cloth[k] = [UiPieces.stand(_sheet[0], a, turn, box, s, Vector2(i, 0)), UiPieces.stand(_sheet[0], b, turn, box, s, Vector2(i, 0))]
		i += 1
	i = 0
	for k: String in Keels.HEAD:
		var turn := Basis(Vector3.RIGHT, 0.10) * Basis(Vector3.UP, 1.05)
		var m: Mesh = Data.mesh(Keels.HEAD[k].m)
		var box := UiPieces._seen(m.get_aabb(), turn)
		UiPieces.stand(_sheet[0], m, turn, box, 0.94 / box.size.y, Vector2(i, 1))
		i += 1

const PICTURE := {"plain": "Stripes", "stripes": "Stripes", "checks": "Checks", "border": "Border", "lozenge": "Lozenge", "sun": "Sun"}

func _dye() -> void:
	if not _sheet: return
	var second: String = _tried.sail_b if _tried.sail_b != _tried.sail_a else _other(_tried.sail_a)      # a pattern is shown as it would be
	for k: String in _cloth:
		for i in 2:
			var c := Color(Keels.CLOTH[_tried.sail_a if i == 0 or k == "plain" else second].c as String).srgb_to_linear()
			_cloth[k][i].set_instance_shader_parameter("tint", Vector4(c.r, c.g, c.b, 1.0))
	for v: SubViewport in _sheet: v.render_target_update_mode = SubViewport.UPDATE_ONCE

# ---- drawing ----

func _paint(c: Control) -> void:
	UiLook.board(c, Rect2(0, 0, W, _high))
	UiLook.write(c, "The yard" if yard != null else "Her looks", Vector2(W / 2.0, 44.0), 28, UiLook.CREAM, UiLook.bold, 0.5)
	for r: Dictionary in _rows:
		if not _heads.has(r.id): continue
		var at: Vector2 = _heads[r.id]
		UiLook.write(c, r.n, at, 17, UiLook.OCHRE, UiLook.bold)
		# what is under the pointer, or what she wears; and why not
		var on: bool = _over and _over[0] == r.id
		for q: Dictionary in r.of:
			if not (q.id == _over[1] if on else q.now): continue
			var x := UiLook.wide(r.n, 17, UiLook.bold) + 12.0
			if r.id == "kind":
				UiLook.write(c, q.n, at + Vector2(x, 0), 17, UiLook.BRIGHT, UiLook.medium)
				if q.why: _at_right(c, q.why, at.y)
				else: UiLook.write(c, Keels.KIND[q.id].t, at + Vector2(x + UiLook.wide(q.n, 17, UiLook.medium) + 12.0, 0), 15, UiLook.DIM, UiLook.italic)
				continue
			if r.id == "fit":
				UiLook.write(c, Keels.FIT[q.id].t, at + Vector2(x, 0), 15, UiLook.BRIGHT if on else UiLook.DIM, UiLook.italic)
				_paint_prices(c, r, at.y)
				continue
			if r.id != "rail": UiLook.write(c, q.n, at + Vector2(x, 0), 16, UiLook.BRIGHT if on else UiLook.DIM, UiLook.medium)
			if not q.ok: _at_right(c, q.why, at.y)
	_paint_costs(c)

func _at_right(c: Control, w: String, y: float) -> void: UiLook.write(c, w, Vector2(W - PAD, y), 15, UiLook.DIM.lerp(UiLook.SHORT, _shake), UiLook.italic, 1.0)

## Under each fitting what it takes, in small; nothing under one she has had.
func _paint_prices(c: Control, r: Dictionary, y: float) -> void:
	for i in r.of.size():
		var cost := _fit_cost(r.of[i].id)
		var part: float = 34.0
		var x: float = PAD + i * (SIZE.fit.x + GAP) + SIZE.fit.x / 2.0 - part * (cost.size() - 1) / 2.0
		for k: String in cost:
			var short := yard != null and Shipyard.count(k, yard) < int(cost[k])
			UiLook.draw_icon(c, k, Vector2(x - 7.0, y + 8.0 + SIZE.fit.y + 11.0), 19.0)
			UiLook.write(c, str(int(cost[k])), Vector2(x + 5.0, y + 8.0 + SIZE.fit.y + 16.0), 14, UiLook.SHORT if short and _shake > 0.0 else UiLook.DIM, UiLook.medium)
			x += part


## What the whole of her still takes: what he has of each, and what it asks for. The next step's is bright.
func _paint_costs(c: Control) -> void:
	var q := _next()
	if q.is_empty(): return
	if Grounds.gratis():
		UiLook.write(c, "Everything is free here", _costs + Vector2(1, 34), 17, UiLook.DIM, UiLook.italic)
		return
	if Keels.SHORT.has(she.kind):
		_paint_steps(c)
		return
	var n: int = q.c.size()
	var wide := (W - PAD * 2.0) / maxi(n, 5)
	var i := 0
	for k: String in q.c:
		var at := _costs + Vector2(wide * (i + 0.5), 20.0)
		var has := Shipyard.count(k, yard)
		var now := int(q.now.get(k, 0))
		var short := has < now
		UiLook.draw_icon(c, k, at, 38.0, Color(1, 1, 1, 1.0 if now else 0.6))
		UiLook.write(c, "%d/%d" % [mini(has, 999), int(q.c[k])], at + Vector2(0, 36), 15, UiLook.SHORT if short else UiLook.BRIGHT if has >= int(q.c[k]) else UiLook.DIM, UiLook.medium, 0.5)
		i += 1

const STEP := 34.0

## The first ship's four steps, each with what it takes: those that stand are ticked, the next is bright and shows what he has of it.
func _paint_steps(c: Control) -> void:
	var laid := int(she.get("laid", 0))
	var from := 0
	var y := _costs.y
	for q: Array in Keels.steps(she.kind):
		var over := int(q[0]) <= laid
		var now := not over and from <= laid
		if now: c.draw_rect(Rect2(PAD - 8.0, y + 1.0, W - PAD * 2.0 + 16.0, STEP - 2.0), Color(UiLook.OCHRE, 0.13))
		UiLook.write(c, q[1], Vector2(PAD + 2.0, y + 23.0), 17, UiLook.BRIGHT if now else Color(UiLook.DIM, 0.6) if over else UiLook.DIM, UiLook.medium)
		if over: UiStore.done(c, Vector2(W - PAD - 14.0, y + 17.0), 0.75)
		else:
			var cost := Shipyard.whole(she, maxi(from, laid), int(q[0]))
			var x := W - PAD - 6.0
			var L := cost.keys()
			L.reverse()
			for k: String in L:
				var has := Shipyard.count(k, yard)
				var w := "%d/%d" % [mini(has, int(cost[k])), int(cost[k])] if now else str(int(cost[k]))
				UiLook.write(c, w, Vector2(x, y + 23.0), 16, UiLook.DIM if not now else UiLook.SHORT if has < int(cost[k]) else UiLook.BRIGHT, UiLook.medium, 1.0)
				x -= UiLook.wide(w, 16, UiLook.medium) + 17.0
				UiLook.draw_icon(c, k, Vector2(x, y + 17.0), 28.0, Color(1, 1, 1, 1.0 if now else 0.7))
				x -= 28.0
		from = int(q[0])
		y += STEP

func _paint_dice() -> void:
	var r := Rect2(Vector2(8, 7), Vector2(28, 28))
	var ink := UiLook.BRIGHT if _dice.is_hovered() else UiLook.CREAM
	_dice.draw_set_transform(Vector2(22, 21), 0.16, Vector2.ONE)
	_dice.draw_rect(Rect2(-r.size / 2.0, r.size), Color("d9c8a0") if _dice.is_hovered() else Color("c4b088"))
	_dice.draw_rect(Rect2(-r.size / 2.0, r.size), UiLook.EDGE, false, 2.0)
	for q: Vector2 in [Vector2(-7, -7), Vector2(7, -7), Vector2.ZERO, Vector2(-7, 7), Vector2(7, 7)]: _dice.draw_circle(q, 2.6, UiLook.EDGE, true, -1.0, true)
	_dice.draw_set_transform(Vector2.ZERO)
	if ink == UiLook.CREAM: return

func _paint_tile(b: Button, row: String, k: String) -> void:
	var q := _choice(row, k)
	if q.is_empty(): return
	var r := Rect2(Vector2.ZERO, SIZE[row])
	var over := b.is_hovered()
	var ink := Color(1, 1, 1, 1.0 if q.ok else 0.66 if over else 0.42)
	UiLook.nine(b, "slot", r, Color(1.35, 1.28, 1.15) if over else Color.WHITE if q.ok else Color(1, 1, 1, 0.6))
	match row:
		"kind": _ship(b, k, r.grow(-5.0), ink.a)
		"sail_a", "sail_b": _swatch(b, r.grow(-6.0), Color(q.c as String), ink.a)
		"tar": boards_of(b, r.grow(-6.0), Color(q.c as String), ink.a)
		"trim": boards_of(b, r.grow(-6.0), Color((q.c if q.c else Keels.TAR[_tried.tar].c) as String), ink.a)
		"paint_a", "paint_b": shield(b, r.get_center(), 12.5, Color(q.c as String), ink.a)
		"pattern": _of_sheet(b, Vector2(Keels.PATTERN.keys().find(k), 0), r.get_center(), 60.0, ink)
		"head": _of_sheet(b, Vector2(Keels.HEAD.keys().find(k), 1), r.get_center(), 70.0, ink)
	if q.now: b.draw_rect(r.grow(-1.5), UiLook.GOLD, false, 2.4)

static var _extras: Array = []
## What Old Aslak sells for her, as a picture (Keels.EXTRA): the sail or the stem itself, or her boards.
static func picture(c: CanvasItem, x: Dictionary, at: Vector2, w: float, tint := Color.WHITE) -> void:
	if x.has("boards"):
		if x.boards == "shields":
			for i in 3: shield(c, at + Vector2((i - 1) * w * 0.27, 0.0), w * 0.17, Color(Keels.PAINT["red" if i % 2 else "bone"].c as String) * Color(tint, 1.0), tint.a)
			return
		var col: String = Keels.TAR.black.c if x.boards == "tar" else Keels.PAINT[x.boards].c
		var r := Rect2(at - Vector2(w, w * 0.72) * 0.46, Vector2(w, w * 0.72) * 0.92)
		if x.boards == "tar": boards_of(c, r, Color(col) * Color(tint, 1.0), tint.a)
		else:
			boards_of(c, r, Color(Keels.TAR.pine.c as String) * Color(tint, 1.0), tint.a)
			boards_of(c, Rect2(r.position, Vector2(r.size.x, r.size.y / 3.0)), Color(col) * Color(tint, 1.0), tint.a, 1)
		return
	if not _extras or not is_instance_valid(_extras[0]): _bake_extras()
	var i := Keels.EXTRA.find(x)
	var cell: float = _extras[1].size.x / 6.0
	c.draw_texture_rect_region(_extras[1].get_texture(), Rect2(at - Vector2(w, w) / 2.0, Vector2(w, w)), Rect2(Vector2(i % 6, i / 6) * cell, Vector2(cell, cell)), tint)

static func _bake_extras() -> void:
	_extras = UiPieces.sheet(6, 3, UiPieces.cell(96.0))
	for i in Keels.EXTRA.size():
		var x: Dictionary = Keels.EXTRA[i]
		var at := Vector2(i % 6, i / 6)
		if x.has("stem"):
			var turn := Basis(Vector3.RIGHT, 0.10) * Basis(Vector3.UP, 1.05)
			var m: Mesh = Data.mesh(Keels.HEAD[x.stem].m)
			var box := UiPieces._seen(m.get_aabb(), turn)
			UiPieces.stand(_extras[0], m, turn, box, 0.94 / box.size.y, at)
		elif x.has("cloth"):
			var pattern: String = x.cloth if PICTURE.has(x.cloth) else "plain"
			var turn := Basis(Vector3.RIGHT, 0.05) * Basis(Vector3.UP, 0.30)
			var two := [Data.mesh("sail%sA" % PICTURE[pattern]), Data.mesh("sail%sB" % PICTURE[pattern])]
			var box := UiPieces._seen(two[0].get_aabb().merge(two[1].get_aabb()), turn)
			for j in 2:
				var c := Color(Keels.CLOTH[x.cloth if pattern == "plain" else "brown" if j == 0 else "bone"].c as String).srgb_to_linear()
				UiPieces.stand(_extras[0], two[j], turn, box, 0.92 / box.size.x, at).set_instance_shader_parameter("tint", Vector4(c.r, c.g, c.b, 1.0))
	for v: SubViewport in _extras: v.render_target_update_mode = SubViewport.UPDATE_ONCE

func _of_sheet(c: CanvasItem, place: Vector2, at: Vector2, w: float, tint: Color) -> void:
	var cell: float = _sheet[1].size.x / float(ACROSS)
	c.draw_texture_rect_region(_sheet[1].get_texture(), Rect2(at - Vector2(w, w) / 2.0, Vector2(w, w)), Rect2(place * cell, Vector2(cell, cell)), tint)

## A ship from her side, out of her own measures, on a strip of sea: the hull, the stems, the sail as he has dyed it, the shields. The small ones are drawn somewhat larger than they are beside the great.
func _ship(c: CanvasItem, kind: String, r: Rect2, a: float) -> void:
	var M := Keels.marks(kind)
	var s: float = r.size.x * 0.90 / M.L * pow(M.L / 25.6, 0.34)
	var sea := r.end.y - r.size.y * 0.20
	c.draw_rect(r, Color(Color("a9bcb8"), a))
	c.draw_rect(Rect2(r.position + Vector2(0, r.size.y * 0.42), Vector2(r.size.x, r.size.y * 0.40)), Color(Color("c3cbb9"), 0.55 * a))
	c.draw_rect(Rect2(r.position.x, sea, r.size.x, r.end.y - sea), Color(Color("4f7f88"), a))
	var o := Vector2(r.get_center().x, sea + 1.0)
	var at := func(z: float, y: float) -> Vector2: return o + Vector2(z * s, -y * s)
	var n: int = M.side.size()
	var hull := PackedVector2Array()
	for q: Array in M.side: hull.append(at.call(q[0], q[3]))
	for i in range(n - 1, -1, -1): hull.append(at.call(M.side[i][0], minf(maxf(M.side[i][5], -0.12), M.side[i][3] - 0.12)))
	var cloth := Color(Keels.CLOTH[_tried.get("sail_a", "red")].c as String)
	var other := Color(Keels.CLOTH[_tried.get("sail_b", "bone")].c as String) if _tried.get("pattern", "") != "plain" else cloth
	var top: float = M.mast[2] + M.foot + M.sail
	var w: float = M.yard * 0.92
	for i in 5:
		var x0 := lerpf(-w, w, i / 5.0)
		var x1 := lerpf(-w, w, (i + 1) / 5.0)
		c.draw_colored_polygon(PackedVector2Array([at.call(M.mast[1] + x0, top), at.call(M.mast[1] + x1, top), at.call(M.mast[1] + x1 * 1.08, top - M.sail), at.call(M.mast[1] + x0 * 1.08, top - M.sail)]), Color(cloth if i % 2 == 0 else other, a))
	c.draw_polyline(PackedVector2Array([at.call(M.mast[1] - w, top), at.call(M.mast[1] + w, top), at.call(M.mast[1] + w * 1.08, top - M.sail), at.call(M.mast[1] - w * 1.08, top - M.sail), at.call(M.mast[1] - w, top)]), Color(UiLook.EDGE, a * 0.9), 1.3, true)
	c.draw_line(at.call(M.mast[1], M.side[n / 2][3]), at.call(M.mast[1], top - M.sail), Color(UiLook.EDGE, a), 1.6, true)
	for e in 2:      # the stems
		var z: float = M.stem[e][1]
		var y: float = M.stem[e][2]
		var f := 1.0 if e == 0 else -1.0
		c.draw_polyline(PackedVector2Array([at.call(z - 0.25 * f, y - 0.25), at.call(z + 0.14 * f * M.stemk, y + 0.55 * M.stemk), at.call(z - 0.14 * f * M.stemk, y + 0.95 * M.stemk)]), Color(Color("33231a"), a), 2.4, true)
	c.draw_colored_polygon(hull, Color(Color(Keels.TAR[_tried.get("tar", "pine")].c as String), a))
	hull.append(hull[0])
	c.draw_polyline(hull, Color(UiLook.EDGE, a), 1.4, true)
	if _tried.get("rail", "") == "shields" and M.oars.size() > 4:
		var m := int(M.oars.size() / 2.0)
		for i in m:
			var z: float = lerpf(-0.27, 0.25, i / maxf(1.0, m - 1.0)) * M.L
			var y := 0.0
			for q in n - 1: if M.side[q][0] <= z and M.side[q + 1][0] >= z or M.side[q][0] >= z and M.side[q + 1][0] <= z: y = lerpf(M.side[q][3], M.side[q + 1][3], (z - M.side[q][0]) / (M.side[q + 1][0] - M.side[q][0]))
			c.draw_circle(at.call(z, y - 0.12), maxf(1.3, 0.42 * s), Color(Color(Keels.PAINT[_tried["paint_a" if i % 2 == 0 else "paint_b"]].c as String), a), true, -1.0, true)

## Two strakes of a hull in their colour, lapped.
static func boards_of(c: CanvasItem, r: Rect2, colour: Color, a: float, n := 3) -> void:
	c.draw_rect(r, Color(colour, a))
	for i in range(1, n):
		var y := r.position.y + r.size.y * i / n
		c.draw_line(Vector2(r.position.x, y), Vector2(r.end.x, y), Color(UiLook.EDGE, 0.7 * a), 1.5)
		c.draw_line(Vector2(r.position.x, y + 1.6), Vector2(r.end.x, y + 1.6), Color(1.0, 0.95, 0.82, 0.14 * a), 1.2)
		for x in 3: c.draw_circle(Vector2(r.position.x + r.size.x * (0.2 + 0.3 * x), y - 3.0), 1.2, Color(UiLook.EDGE, 0.6 * a), true, -1.0, true)
	c.draw_rect(r, Color(UiLook.EDGE, 0.85 * a), false, 1.6)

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
static func shield(c: CanvasItem, at: Vector2, w: float, colour: Color, a: float) -> void:
	c.draw_circle(at, w + 1.2, Color(UiLook.EDGE, a), true, -1.0, true)
	c.draw_circle(at, w - 0.6, Color(colour, a), true, -1.0, true)
	for i in range(-1, 2):
		var h := sqrt(w * w - pow(i * w * 0.5, 2.0)) - 1.0
		c.draw_line(at + Vector2(i * w * 0.5, -h), at + Vector2(i * w * 0.5, h), Color(0.08, 0.05, 0.05, 0.22 * a), 1.2, true)
	c.draw_arc(at, w - 1.6, 0.0, TAU, 40, Color(0.46, 0.33, 0.21, a), 2.4, true)
	c.draw_arc(at, w * 0.71, PI * 1.05, PI * 1.6, 14, Color(1.0, 0.95, 0.82, 0.30 * a), 2.0, true)
	c.draw_circle(at, w * 0.32, Color(UiLook.EDGE, a), true, -1.0, true)
	c.draw_circle(at, w * 0.25, Color(0.50, 0.49, 0.47, a), true, -1.0, true)
	c.draw_circle(at + Vector2(-0.07, -0.08) * w, w * 0.09, Color(0.86, 0.84, 0.78, a), true, -1.0, true)
