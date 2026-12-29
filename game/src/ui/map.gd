class_name UiMap
extends UiPanel
## M: the map. The wheel makes it larger about the mouse, the left button drags it, the right button sets one of his own marks and takes it away again;
## the marks lie in the frame below, the rose brings him back to where he stands.

const MARKS := ["flag", "cross", "star", "skull", "anchor", "house", "tent", "fish", "chest", "eye"]
const NEAREST := 7.0         ## units to a metre
const EDGE := 34.0           ## from the glass to the board
const FRAME := 17.0
const FOOT := 62.0
var HEART: Vector2:                   ## the middle of the water, and how far from it the map goes (waters.gd)
	get: return Vector2(Waters.it.heart[0], Waters.it.heart[1])
var REACH: Vector2:
	get: return Vector2(Waters.it.reach[0], Waters.it.reach[1])

var paper: UiChart.Paper
var mid := Vector2.ZERO
var zoom := 3.0
var _want := 3.0
var _hold := Vector2.ZERO            ## the place of the world that stays under _hold_at while it grows
var _hold_at := Vector2.ZERO
var _to: Variant = null              ## a place it glides to
var _drag := false
var _mark := "flag"
var _frame: UiSlate
var _over: UiSlate
var _heads: UiSlate
var _edge: UiSlate
var _marks: Array[Button] = []
var _rose: Button
var _first := true
var _under := false                  ## it is the cave's map, not the islands'
var _realm: UiRealm                  ## all the waters at once, when he has drawn it out past the edge
var _all := false

func build() -> void:
	dim = 0.45
	_frame = UiSlate.on(self, _paint_frame)
	paper = UiChart.Paper.new()
	paper.mouse_filter = Control.MOUSE_FILTER_STOP
	paper.gui_input.connect(_on_paper)
	add_child(paper)
	_over = UiSlate.on(paper, _paint_over)
	_realm = UiRealm.new()
	_realm.visible = false
	paper.add_child(_realm)
	for m in MARKS:
		var b := button(self, "", func():
			_mark = m
			_press_marks(), "Chip")
		b.toggle_mode = true
		b.set_meta("m", m)
		_marks.append(b)
	_edge = UiSlate.on(paper, _paint_edge)
	_rose = button(self, "", func(): _to = UiChart.here(), "Bare")
	_heads = UiSlate.on(self, _paint_heads)
	_press_marks()
	resized.connect(_lay_out)
	_lay_out()

func _press_marks() -> void:
	for b in _marks: b.set_pressed_no_signal(b.get_meta("m") == _mark)

func _lay_out() -> void:
	var r := Rect2(Vector2(EDGE + FRAME, EDGE + FRAME - 6.0), size - Vector2((EDGE + FRAME) * 2.0, EDGE * 2.0 + FRAME - 6.0 + FOOT))
	paper.position = r.position
	paper.size = r.size
	var w := MARKS.size() * 50.0
	for i in _marks.size():
		_marks[i].position = Vector2(roundf(size.x / 2.0 - w / 2.0 + i * 50.0), r.end.y + 9.0)
		_marks[i].size = Vector2(44, 44)
	_rose.position = Vector2(r.end.x - 176.0, r.position.y + 36.0)
	_rose.size = Vector2(130, 140)

func enter(_id: Variant) -> void:
	_lay_out()
	mid = UiChart.here()
	_shown = _id if _id is String else ""      # opened from the log to see where a quest leads
	var goal := Whither.of(_shown)
	if _first or _under != Cave.inside(): zoom = 0.0 if Cave.inside() else 3.4
	_first = false
	_under = Cave.inside()
	if zoom == 0.0: zoom = _least()
	_rose.visible = not _under
	for b in _marks: b.visible = not _under
	_want = zoom
	_to = null
	_drag = false
	_whole(false)
	UiChart.anew()
	if goal and not _under: _both(Vector2(goal.x, goal.z), goal.get("r", 0.0))
	_aim()

## Opened to see where a quest leads: he and the whole ring round the place, both in the picture, with air about them for the words.
func _both(p: Vector2, r := 0.0) -> void:
	var h := UiChart.here()
	var off := (p - h).abs()
	mid = (p + h) / 2.0
	zoom = clampf(minf((paper.size.x - 300.0) / maxf(off.x + r * 2.0, 1.0), (paper.size.y - 320.0) / maxf(off.y + r * 2.0, 1.0)), _least(), 3.4)
	_want = zoom

## All the waters he knows of, or the one he is in.
func _whole(on: bool) -> void:
	if _all == on: return
	_all = on
	_realm.visible = on
	paper.clear(on)
	_over.visible = not on
	if on: _realm.open(paper.size)
	_rose.visible = not on and not _under
	for b in _marks: b.visible = not on and not _under
	_heads.queue_redraw()

func _least() -> float:
	if _under: return minf(paper.size.x / (UiChart.cave_size().x + 30.0), (paper.size.y - 110.0) / (UiChart.cave_size().y + 12.0))
	return minf(paper.size.x / (REACH.x * 2.0), paper.size.y / (REACH.y * 2.0))

func step(dt: float) -> void:
	if absf(zoom - _want) > 0.0005 * _want:
		zoom = exp(lerpf(log(zoom), log(_want), 1.0 - exp(-13.0 * dt)))
		if _to == null: mid = _hold - (_hold_at - paper.size / 2.0) / zoom
	if _to != null:
		mid = mid.lerp(_to, 1.0 - exp(-9.0 * dt))
		if mid.distance_to(_to) < 0.1: _to = null
	_aim()
	_tell()

func _aim() -> void:
	var half := paper.size / 2.0 / zoom
	var heart := HEART
	var reach := REACH
	if _under:
		heart = UiChart.cave_corner() + UiChart.cave_size() / 2.0 - Vector2(0, 92.0 / zoom)      # clear of the name over it
		reach = UiChart.cave_size() / 2.0 + half * 0.5
	mid.x = clampf(mid.x, heart.x - maxf(0.0, reach.x - half.x), heart.x + maxf(0.0, reach.x - half.x))
	mid.y = clampf(mid.y, heart.y - maxf(0.0, reach.y - half.y), heart.y + maxf(0.0, reach.y - half.y))
	paper.aim(mid, zoom)
	_over.queue_redraw()
	_heads.queue_redraw()

# ---- the mouse ----

func _on_paper(e: InputEvent) -> void:
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_LEFT: _drag = e.pressed
		if not e.pressed: return
		if e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			if _all:
				if e.button_index == MOUSE_BUTTON_WHEEL_UP: _whole(false)
				return
			if e.button_index == MOUSE_BUTTON_WHEEL_DOWN and not _under and _want <= _least() * 1.001 and Waters.known().size() > 1:
				_whole(true)
				return
			_hold_at = e.position
			_hold = paper.world(e.position)
			_to = null
			_want = clampf(_want * (1.22 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.22), _least(), NEAREST * (3.0 if _under else 1.0))
		elif e.button_index == MOUSE_BUTTON_RIGHT and not _all: _pin(e.position)
		elif _all: _whole(false)      # pressed anywhere it is the water he is in again
	elif e is InputEventMouseMotion:
		if _drag:
			_to = null
			mid -= e.relative / zoom
			_hold_at = e.position
			_hold = paper.world(e.position)

func _pin(at: Vector2) -> void:
	if _under: return
	for q in Play.S.pins:
		if paper.spot(Vector2(q.x, q.z)).distance_to(at) < 20.0:
			Play.S.pins.erase(q)
			Snd.say("tap", 0.5, 0.8)
			return
	var w := paper.world(at)
	Play.S.pins.append({"k": _mark, "x": snappedf(w.x, 0.1), "z": snappedf(w.y, 0.1)})
	Snd.say("lay", 0.6)

# ---- drawn ----

func _paint_frame(c: Control) -> void:
	var r := Rect2(EDGE, EDGE - 6.0, size.x - EDGE * 2.0, size.y - EDGE * 2.0 + 6.0)
	UiLook.board(c, r)
	UiLook.shade_on(c.get_canvas_item(), Rect2(paper.position, paper.size))

## The paper's edge: the World Serpent round all there is, with his tail in his mouth at the foot of it. As many windings go along a side as there is room for.
func _paint_edge(c: Control) -> void:
	var t := UiLook.pic("wyrm")
	var s := UiLook.spec("wyrm")
	var a: float = s.slice
	var b: float = s.band
	var w: float = s.w
	var two: float = s.wind * 2.0
	var r := paper.size
	for q in [[0.0, 0.0, 0.0, 0.0], [r.x - a, 0.0, w - a, 0.0], [0.0, r.y - a, 0.0, w - a], [r.x - a, r.y - a, w - a, w - a]]: c.draw_texture_rect_region(t, Rect2(q[0], q[1], a, a), Rect2(q[2], q[3], a, a) )
	for i in 2:      # along the head and the foot, and along the sides
		var long := r[i] - a * 2.0
		var n := maxi(1, roundi(long / two))
		for k in n:
			for far in 2:
				var at := Rect2(a + long * k / n, (r.y - b) * far, long / n, b) if i == 0 else Rect2((r.x - b) * far, a + long * k / n, b, long / n)
				c.draw_texture_rect_region(t, at, Rect2(a, (w - b) * far, two, b) if i == 0 else Rect2((w - b) * far, a, b, two))
		if i == 0:
			var m := UiLook.measure("wyrm_head")
			UiLook.lay(c, "wyrm_head", Rect2(a + long * (n / 2) / n, r.y - b / 2.0 - m.y / 2.0, long / n, m.y))

func _paint_heads(c: Control) -> void:
	var r := Rect2(paper.position, paper.size)
	var dark := Color("1f130c")
	c.draw_rect(r.grow(1.5), dark, false, 3.0)
	for i in 7: c.draw_rect(r.grow(-0.5 - i), Color(0.10, 0.06, 0.03, 0.26 * pow(1.0 - i / 7.0, 1.6)), false, 1.0)
	for q in [[r.position, 0.0], [Vector2(r.end.x, r.position.y), PI / 2.0], [r.end, PI], [Vector2(r.position.x, r.end.y), -PI / 2.0]]:
		c.draw_set_transform(q[0], q[1])
		UiLook.lay(c, "iron", Rect2(-15, -15, 60, 60))
	c.draw_set_transform(Vector2.ZERO)
	if not _under and not _all: UiLook.put(c, "rose", _rose.position + _rose.size / 2.0, 1.0, 0.0, Color(1, 1, 1, 1.0 if _rose.is_hovered() else 0.88))
	for q in [] if _under or _all else _marks: UiLook.put(c, "mark_" + q.get_meta("m"), q.position + q.size / 2.0, 0.92)
	# the island he looks at, and the season
	var name_ := ""
	var isle = null if _under else UiChart.isle_at(mid.x, mid.y)
	if _under: name_ = "Under the mountain"
	if zoom > 1.1 and isle and UiChart.seen(isle.x, isle.z): name_ = isle.name
	if name_ == "" or _all: name_ = "Skargard" if Waters.at_home() or _all else Waters.title()
	name_ = name_.to_upper()
	var w := maxf(200.0, UiLook.spaced_width(name_, 34, 7.0, UiLook.bold) + 84.0)
	var b := Rect2(roundf(size.x / 2.0 - w / 2.0), r.position.y + 14.0, w, 82.0)
	UiLook.box_on(c.get_canvas_item(), b, "vellum", "plate", true)
	var m := b.get_center().x
	UiLook.spaced(c, name_, Vector2(m, b.position.y + 41.0), 34, 7.0, UiLook.INK, UiLook.bold)
	c.draw_line(Vector2(m - w * 0.36, b.position.y + 50.5), Vector2(m + w * 0.36, b.position.y + 50.5), Color(UiLook.INK, 0.55), 1.2)
	var season: String = Text.file("ui").get("season." + Waters.season(Play.S.get("season", "summer")), "Summer")
	UiLook.write(c, "%s, day %d" % [season, int(Play.S.day.n)], Vector2(m, b.position.y + 71.0), 19, UiLook.SOFT, UiLook.italic, 0.5)

func _paint_over(c: Control) -> void:
	_grounds = []
	if _under: UiLook.put(c, "sign_cave", paper.spot(UiChart.way_out()), 1.2)
	else:
		var L := UiAreas.tracked()
		if _shown and not Quests.tracked().has(_shown): L.append(UiAreas._one(_shown, 0))
		for q: Dictionary in L: for a: Dictionary in q.areas: _ground(c, q, a)
		UiSigns.draw(c, paper, UiSigns.living(), zoom)
		for g: Dictionary in _grounds: _boss(c, g)
	var h := UiChart.here()
	var at := paper.spot(h)
	var way := UiChart.heading()
	UiLook.put(c, "hero", at, 1.25, atan2(way.x, -way.y))

var _shown := ""                     ## a quest looked up in the log, tracked or not
var _grounds: Array = []             ## what is drawn of the quests' ground: {id, n, ready, line, at, r, over}

## Never so small that it cannot be seen or pointed at.
func _ground(c: Control, q: Dictionary, a: Dictionary) -> void:
	var at := paper.spot(Vector2(a.x, a.z))
	var b := a.duplicate()
	b.r = maxf(a.r, 25.0 / zoom)
	var line := PackedVector2Array()
	for p in UiAreas.outline(b, q.id): line.append(paper.spot(p))
	var g := {"id": q.id, "n": q.n, "ready": q.ready, "line": line, "at": at, "r": b.r * zoom, "x": a.x, "z": a.z}
	_grounds.append(g)
	if Rect2(Vector2.ZERO, paper.size).grow(g.r).has_point(at): UiAreas.wash(c, line, a.known, _over_it.has(q.id))

func _boss(c: Control, g: Dictionary) -> void:
	var inside := Rect2(Vector2.ZERO, paper.size).grow(-40.0)
	if g.ready and UiSigns.waits_at(g.at): return
	if not inside.grow(g.r).has_point(g.at):
		var m := inside.get_center()
		var d: Vector2 = g.at - m
		UiSigns.beyond(c, m + d * minf(inside.size.x / 2.0 / maxf(1.0, absf(d.x)), inside.size.y / 2.0 / maxf(1.0, absf(d.y))), d.normalized(), g.n, g.ready)
		return
	if g.n == 0: UiLook.write(c, UiLog.page(g.id).title, g.at + Vector2(0, g.r + 23.0), 21, Color("8a5a10"), UiLook.bold_italic, 0.5, 3.4, UiSigns.HALO)
	else:
		var at: Vector2 = g.at
		for off: Vector2 in [Vector2.ZERO, Vector2(0, 34), Vector2(34, 0), Vector2(-34, 0), Vector2(0, -44)]:      # never over somebody's mark
			var r := Rect2(g.at + off - Vector2(15, 15), Vector2(30, 30))
			if off != Vector2.ZERO and off.length() > g.r + 6.0 or UiSigns.hits.any(func(h: Array) -> bool: return h[0].intersects(r)): continue
			at = g.at + off
			break
		UiAreas.boss(c, at, g.n, g.ready)

var _over_it: Array = []             ## the quests whose ground the pointer is on

## A card by the pointer: who asks for something, or what the quest is whose ground this is and what it needs (Robin, 2026-12-29).
func _tell() -> void:
	_over_it = []
	if _all or _under or _drag or UI.it == null: return
	var p := UI.at - paper.position
	if not Rect2(Vector2.ZERO, paper.size).has_point(p): return
	for h: Array in UiSigns.hits:
		if h[0].has_point(p):
			UI.it.tip.show_for(h[1])
			return
	for g: Dictionary in _grounds: if not _over_it.has(g.id) and Geometry2D.is_point_in_polygon(p, g.line): _over_it.append(g.id)
	if _over_it: UI.it.tip.show_for(UiAreas.card(_over_it))
