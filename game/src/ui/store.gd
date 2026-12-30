class_name UiStore
extends UiPanel
## Old Aslak's store (src/aslaks_store.gd), laid out as a merchant's: at the left his shelves, his craft or what he makes for a ship, and what he trades; at the right the page of the thing chosen, large, with
## what he takes for it and how much of that one has, and the button. What he says stands below, beside his face. A press chooses, a second press on the same takes it.

const W := 1120.0
const H := 640.0
const TILE := Vector2(156, 148)
const COLS := 4

var said := ""
var _on := ""                 ## the one whose page lies open
var _over := ""
var _show: UiSlate
var _go: Button
var _board := Rect2()
var _shelf := Rect2()
var _page := Rect2()
var _pop := 0.0

func build() -> void:
	dim = 0.22
	_show = UiSlate.on(self, _paint)
	_go = Button.new()
	_go.focus_mode = Control.FOCUS_NONE
	_go.pressed.connect(_take)
	add_child(_go)

func enter(_id: Variant) -> void:
	_open_first()
	refresh()

## The craft lies open while he has not learnt it, else what the ship is made of.
func _open_first() -> void:
	if not _entry(_on).is_empty(): return
	_on = (AslaksStore.lessons()[0] if not Play.S.held.has("l_ship") else AslaksStore.wares()[0]).id

func _all() -> Array: return AslaksStore.lessons() + AslaksStore.wares()
func _entry(id: String) -> Dictionary:
	for e: Dictionary in _all(): if e.id == id: return e
	return {}

func refresh() -> void:
	_board = Rect2(roundf((size.x - W) / 2.0), roundf((size.y - H) / 2.0) + 8.0, W, H)
	_shelf = Rect2(_board.position + Vector2(28, 40), Vector2(COLS * TILE.x + 20.0, H - 40.0 - 108.0))
	_page = Rect2(Vector2(_shelf.end.x + 18.0, _shelf.position.y), Vector2(_board.end.x - 28.0 - _shelf.end.x - 18.0, _shelf.size.y))
	var e := _entry(_on)
	_go.visible = not e.is_empty() and e.state in ["can", "poor"]
	_go.disabled = e.get("state", "") != "can"
	_go.text = "Learn" if e.get("id", "") == "l_ship" else "Buy" if e.has("q") else "Trade"
	_go.size = Vector2(196, 54)
	_go.position = Vector2(_page.get_center().x - 98.0, _page.end.y - 74.0)
	_show.queue_redraw()

func _notification(w: int) -> void:
	if w == NOTIFICATION_RESIZED and visible and _show: refresh()

const FIRST := 34.0           ## under the heading
const SECOND := 34.0 + 148.0 * 2.0 + 34.0
func _tile(i: int, wares: bool) -> Rect2:
	return Rect2(_shelf.position + Vector2(10.0 + (i % COLS) * TILE.x, (SECOND if wares else FIRST) + (i / COLS) * TILE.y), TILE)

func _find(m: Vector2) -> String:
	for wares: bool in [false, true]:
		var L := AslaksStore.wares() if wares else AslaksStore.lessons()
		for i in L.size(): if _tile(i, wares).grow(-3.0).has_point(m): return L[i].id
	return ""

func step(dt: float) -> void:
	var now := _find(UI.at)
	if now != _over:
		_over = now
		_show.queue_redraw()
	if _pop > 0.0:
		_pop = maxf(0.0, _pop - dt * 4.0)
		_show.queue_redraw()
	var e := _entry(_on)
	var i := 0
	for k: String in e.get("c", {}):
		if Rect2(_cost(i, e.c.size()), Vector2(PRICE, 74)).has_point(UI.at): UI.it.tip.show_for(UiBag.about(k))
		i += 1

func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT): return
	var id := _find(UI.at)
	if id == "":
		if not _board.grow(16.0).has_point(UI.at): UI.shut()
		return
	if id == _on: _take()
	else:
		_on = id
		Snd.say("click", 0.4)
		refresh()

func _take() -> void:
	var e := _entry(_on)
	if e.is_empty(): return
	var x := AslaksStore.take(e)
	if x == "":
		Snd.say("block", 0.2)
		return
	said = x
	_pop = 1.0
	_open_first()
	UI.dirty()
	if UI.is_open() == "store": refresh()

const PRICE := 92.0
func _cost(i: int, n: int) -> Vector2: return Vector2(_page.get_center().x - n * PRICE / 2.0 + i * PRICE, _page.end.y - 188.0)

func _paint(c: Control) -> void:
	UiLook.board(c, _board)
	var o := _board.position
	var name_ := "Old Aslak, shipbuilder"
	var nw := UiLook.wide(name_, 26, UiLook.bold) + 60.0
	UiLook.nine(c, "plaque", Rect2(o.x + W / 2.0 - nw / 2.0, o.y - 21.0, nw, 48.0))
	UiLook.write(c, name_, Vector2(o.x + W / 2.0, o.y + 11.5), 26, UiLook.GOLD, UiLook.bold, 0.5)
	UiLook.nine(c, "well", _shelf)
	UiLook.write(c, "For your ship" if Play.S.held.has("l_ship") else "What he teaches", _shelf.position + Vector2(18, 26), 21, UiLook.DIM, UiLook.italic)
	UiLook.write(c, "What he trades", _shelf.position + Vector2(18, SECOND - 8.0), 21, UiLook.DIM, UiLook.italic)
	var L := AslaksStore.lessons()
	for i in L.size(): _ware(c, _tile(i, false), L[i])
	if L.is_empty(): UiLook.write(c, "You've bought all he has for her", Vector2(_shelf.get_center().x, _shelf.position.y + SECOND * 0.5), 19, UiLook.DIM, UiLook.italic, 0.5)
	L = AslaksStore.wares()
	for i in L.size(): _ware(c, _tile(i, true), L[i])
	_leaf(c, _entry(_on))
	var strip := Rect2(o.x + 28.0, _board.end.y - 92.0, W - 56.0, 72.0)
	UiLook.box_on(c.get_canvas_item(), strip, "vellum", "plate", false)
	var face := UI.face("Old Aslak")
	if face: UiLook.picture(c, face, strip.position + Vector2(50, 32), 92.0)
	UiLook.write(c, said if said else "Things for things. Looking is free.", Vector2(strip.get_center().x + 30.0, strip.get_center().y + 7.5), 22, UiLook.INK, UiLook.italic, 0.5)

func _ware(c: Control, r: Rect2, e: Dictionary) -> void:
	var dim_ := 0.42 if e.state == "waits" else 1.0
	var mid := Vector2(r.get_center().x, r.position.y + 50.0)
	UiLook.nine(c, "slot", Rect2(mid - Vector2(42, 42), Vector2(84, 84)), Color(1, 1, 1, 0.6 + 0.4 * dim_))
	if e.id == _on: UiLook.put(c, "slot_now", mid, 84.0 / 58.0)
	elif e.id == _over: UiLook.put(c, "slot_now", mid, 84.0 / 58.0, 0.0, Color(1, 1, 1, 0.45))
	_icon(c, e, mid, 66.0, Color(1, 1, 1, dim_))
	if e.has("lot"): UiLook.write(c, str(int(e.lot)), mid + Vector2(37, 36), 20, UiLook.BRIGHT, UiLook.bold, 1.0, 2.0)
	var L := _lines(e.n, TILE.x - 12.0, 17)
	for i in L.size(): UiLook.write(c, L[i], Vector2(mid.x, r.position.y + 111.0 + i * 19.0), 17, Color(UiLook.GOLD if e.id == _on else UiLook.BRIGHT, 0.45 + 0.55 * dim_), UiLook.medium, 0.5)

static func done(c: Control, at: Vector2, k := 1.0) -> void:
	var p := PackedVector2Array([at + Vector2(-11, 0) * k, at + Vector2(-3, 9) * k, at + Vector2(13, -11) * k])
	c.draw_polyline(p, Color("231711"), 9.0 * k, true)
	c.draw_polyline(p, UiLook.GOLD, 4.5 * k, true)

static func _icon(c: Control, e: Dictionary, at: Vector2, w: float, tint: Color) -> void:
	if e.get("look", {}): UiShip.picture(c, e.look, at, w, tint)
	else: UiLook.draw_icon(c, e.it if e.has("it") else e.pic, at, w, tint)

## Words in as many lines as they need.
static func _lines(s: String, w: float, px: int, f: Font = null) -> Array:
	if f == null: f = UiLook.medium
	var o := [""]
	for word: String in s.split(" "):
		var t: String = (o[-1] + " " + word).strip_edges()
		if o[-1] != "" and UiLook.wide(t, px, f) > w: o.append(word)
		else: o[-1] = t
	return o

## The page of the one chosen.
func _leaf(c: Control, e: Dictionary) -> void:
	UiLook.box_on(c.get_canvas_item(), _page, "vellum", "plate", false)
	if e.is_empty(): return
	var x := _page.get_center().x
	var y := _page.position.y
	UiLook.nine(c, "slot", Rect2(x - 58.0, y + 22.0, 116, 116))
	_icon(c, e, Vector2(x, y + 80.0), 92.0 * (1.0 + 0.12 * _pop), Color.WHITE)
	if e.has("lot"): UiLook.write(c, str(int(e.lot)), Vector2(x + 50.0, y + 130.0), 24, UiLook.BRIGHT, UiLook.bold, 1.0, 2.0)
	y += 172.0
	for s: String in _lines(e.n, _page.size.x - 40.0, 25, UiLook.bold):
		UiLook.write(c, s, Vector2(x, y), 25, UiLook.INK, UiLook.bold, 0.5)
		y += 28.0
	y += 4.0
	for s: String in _lines(e.t, _page.size.x - 48.0, 19, UiLook.italic):
		UiLook.write(c, s, Vector2(x, y), 19, UiLook.SOFT, UiLook.italic, 0.5)
		y += 24.0
	UiLook.write(c, "He takes", Vector2(x, _page.end.y - 200.0), 18, UiLook.SOFT, UiLook.italic, 0.5)
	var i := 0
	for k: String in e.c:
		var at := _cost(i, e.c.size())
		var got := Play.count(k)
		UiLook.draw_icon(c, k, at + Vector2(PRICE / 2.0, 26), 48.0)
		UiLook.write(c, "%d/%d" % [mini(got, 999), int(e.c[k])], at + Vector2(PRICE / 2.0, 70), 20, UiLook.INK if got >= int(e.c[k]) else Color("a8321f"), UiLook.bold, 0.5)
		i += 1
	if e.state == "waits":
		var L := _lines(e.why, _page.size.x - 48.0, 19, UiLook.italic)
		for j in L.size(): UiLook.write(c, L[j], Vector2(x, _page.end.y - 56.0 + j * 23.0), 19, UiLook.INK, UiLook.italic, 0.5)
