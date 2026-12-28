class_name UiShop
extends UiPanel
## Somebody's trade: a row for each thing, with what it takes and what he has of it, and a button. What she says to it stands below.

const W := 800.0
const ROW := 96.0
const TOP := 34.0

var _title := ""
var _sub := ""
var _deal: Callable
var _said := ""
var _rows: Array = []
var _buttons: Array[Button] = []
var _show: UiSlate
var _over := -1
var _board := Rect2()

func build() -> void:
	dim = 0.18
	_show = UiSlate.on(self, _paint)

func deal(title: String, sub: String, rows: Callable) -> void:
	_title = title
	_sub = sub
	_deal = rows
	_said = ""
	if visible: refresh()

func enter(_id: Variant) -> void: refresh()

func refresh() -> void:
	if not _deal.is_valid(): return
	_rows = _deal.call()
	while _buttons.size() < _rows.size():
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(_press.bind(_buttons.size()))
		add_child(b)
		_buttons.append(b)
	var h := _rows.size() * ROW + 116.0
	_board = Rect2(roundf((size.x - W) / 2.0), roundf((size.y - h) / 2.0), W, h)
	for i in _buttons.size():
		var b := _buttons[i]
		b.visible = i < _rows.size()
		if not b.visible: continue
		var r: Dictionary = _rows[i]
		b.text = r.get("label", "Swap")
		b.disabled = not r.ok
		b.position = _board.position + Vector2(W - 168.0, TOP + i * ROW + 20.0)
		b.size = Vector2(134, 50)
		b.visible = r.get("why", "") == ""
	_show.queue_redraw()

func _notification(w: int) -> void:
	if w == NOTIFICATION_RESIZED and visible and _show: refresh()

func _press(i: int) -> void:
	var x = _rows[i].go.call()
	if x: _said = str(x)
	if UI.is_open() == "shop": refresh()

func step(_dt: float) -> void:
	var m := get_local_mouse_position()
	for i in _rows.size():
		var r: Dictionary = _rows[i]
		if Rect2(_board.position + Vector2(30, TOP + i * ROW), Vector2(70, 70)).has_point(m) and r.has("it"):
			UI.it.tip.show_for(UiBag.about(r.it))
			return
		var x := _board.position.x + 122.0
		for k in r.c:
			if Rect2(x - 4.0, _board.position.y + TOP + i * ROW + 38.0, 60.0, 44.0).has_point(m):
				UI.it.tip.show_for(UiBag.about(k))
				return
			x += 40.0 + UiLook.wide("%d/%d" % [mini(Play.count(k), 999), int(r.c[k])], 20, UiLook.bold) + 18.0

func _paint(c: Control) -> void:
	if _rows.is_empty(): return
	UiLook.board(c, _board)
	var o := _board.position
	var nw := UiLook.wide(_title, 24, UiLook.bold) + 48.0
	UiLook.nine(c, "plaque", Rect2(o.x + W / 2.0 - nw / 2.0, o.y - 19.0, nw, 44.0))
	UiLook.write(c, _title, Vector2(o.x + W / 2.0, o.y + 11.0), 24, UiLook.GOLD, UiLook.bold, 0.5)
	for i in _rows.size():
		var r: Dictionary = _rows[i]
		var y := o.y + TOP + i * ROW
		UiLook.nine(c, "well", Rect2(o.x + 24.0, y - 4.0, W - 48.0, ROW - 6.0))
		var pic: String = r.it if r.has("it") else r.get("pic", "wood")
		UiLook.nine(c, "slot", Rect2(o.x + 34.0, y + 6.0, 70, 70))
		UiLook.draw_icon(c, pic, Vector2(o.x + 69.0, y + 41.0), 56.0)
		if r.get("n", 1) > 1: UiLook.write(c, str(int(r.n)), Vector2(o.x + 99.0, y + 70.0), 19, UiLook.BRIGHT, UiLook.bold, 1.0, 2.0)
		var name_: String = Play.ITEM[r.it].n if r.has("it") else r.name
		UiLook.write(c, name_, Vector2(o.x + 122.0, y + 30.0), 23, UiLook.BRIGHT, UiLook.medium)
		if r.get("text"): UiLook.write(c, r.text, Vector2(o.x + 134.0 + UiLook.wide(name_, 23, UiLook.medium), y + 30.0), 18, UiLook.DIM, UiLook.italic)
		var x := o.x + 122.0
		for k in r.c:
			var got := Play.count(k)
			var words := "%d/%d" % [mini(got, 999), int(r.c[k])]
			UiLook.draw_icon(c, k, Vector2(x + 16.0, y + 58.0), 36.0)
			UiLook.write(c, words, Vector2(x + 38.0, y + 65.0), 20, UiLook.BRIGHT if got >= r.c[k] else UiLook.SHORT, UiLook.bold)
			x += 40.0 + UiLook.wide(words, 20, UiLook.bold) + 18.0
		if r.get("why"): UiLook.write(c, r.why, Vector2(o.x + W - 40.0, y + 58.0), 19, UiLook.DIM, UiLook.italic, 1.0)
	var y := o.y + TOP + _rows.size() * ROW
	var words := _said if _said else _sub
	if words:
		UiLook.box_on(c.get_canvas_item(), Rect2(o.x + 24.0, y + 1.0, W - 48.0, 56.0), "vellum", "plate", false)
		UiLook.write(c, words, Vector2(o.x + W / 2.0, y + 36.0), 21, UiLook.INK, UiLook.italic, 0.5)
