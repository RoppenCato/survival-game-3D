class_name UiMarket
extends UiPanel
## A merchant's board (chapter 2, src/trade.gd): at the left what lies on his, with its price; at the right what he carries himself, and under each thing what he is given for it. What the merchant does not
## want stands there dimly, without a price. A press buys or sells one lot, with Shift five. The words he says stand below; his silver is always in sight.

const W := 1150.0
const TILE := Vector2(134, 146)
const COLS := 4
const CELL := 60.0
const STEP := Vector2(66, 86)
const HEAD := 62.0
const FOOT := 74.0

var id := ""
var said := ""
var over := {}                ## {side: "his" | "mine", i, it}
var _show: UiSlate
var _board := Rect2()
var _left := Rect2()
var _right := Rect2()
var _pops := {}               ## what was just dealt in swells a little

func build() -> void:
	dim = 0.22
	_show = UiSlate.on(self, _paint)

func enter(who: Variant) -> void:
	id = str(who)
	said = ""
	over = {}
	_pops = {}
	refresh()

func leave() -> void:
	if said: Play.did("traded:" + id)

func refresh() -> void:
	if id == "": return
	var rows := maxi(3, ceili(wares().size() / float(COLS)))
	var h := HEAD + maxf(rows * TILE.y, 4 * STEP.y + 48.0) + FOOT + 38.0
	_board = Rect2(roundf((size.x - W) / 2.0), roundf((size.y - h) / 2.0) + 8.0, W, h)
	_left = Rect2(_board.position + Vector2(28, HEAD), Vector2(COLS * TILE.x + 24.0, h - HEAD - FOOT - 24.0))
	_right = Rect2(Vector2(_left.end.x + 20.0, _left.position.y), Vector2(_board.end.x - 28.0 - _left.end.x - 20.0, _left.size.y))
	_show.queue_redraw()

func _notification(w: int) -> void:
	if w == NOTIFICATION_RESIZED and visible and _show: refresh()

func wares() -> Array: return Trade.wares(id)

func tile(i: int) -> Rect2: return Rect2(_left.position + Vector2(12.0 + (i % COLS) * TILE.x, 8.0 + (i / COLS) * TILE.y), TILE)

func cell(i: int) -> Rect2:
	var x := _right.position.x + (_right.size.x - STEP.x * 6.0 + STEP.x - CELL) / 2.0
	return Rect2(x + (i % 6) * STEP.x, _right.position.y + 14.0 + (i / 6) * STEP.y, CELL, CELL)

## Which places of his are shown, in this order: his own bag as it is; with other bags hung on only the places something lies in, as many rows as there is room for, the wheel brings the rest.
var _row := 0
func _mine() -> Array:
	var o := range(Play.S.slots.size())
	if o.size() > Play.SLOTS: o = o.filter(func(i: int) -> bool: return Play.S.slots[i] != null)
	_row = clampi(_row, 0, maxi(0, ceili(o.size() / 6.0) - _rows()))
	return o.slice(_row * 6, (_row + _rows()) * 6)

func _rows() -> int: return maxi(4, floori((_right.size.y - 34.0) / STEP.y))

func _find(m: Vector2) -> Dictionary:
	var its := wares()
	for i in its.size(): if tile(i).grow(-3.0).has_point(m): return {"side": "his", "i": i, "it": its[i]}
	var shown := _mine()
	for j in shown.size():
		var i: int = shown[j]
		var s: Variant = Play.S.slots[i]
		if s and cell(j).grow_individual(2, 2, 2, 22).has_point(m): return {"side": "mine", "i": i, "it": s.it}
	return {}

func step(dt: float) -> void:
	var now := _find(UI.at)
	if now != over:
		over = now
		_show.queue_redraw()
	if over:
		var about: Dictionary = UiBag.about(over.it).duplicate()
		var wants: bool = over.side == "his" or Trade.wants(id, over.it)
		var n: int = Trade.lot_of(id, over.it) if over.side == "his" else Trade.offer(over.it).n if wants else 1
		if wants: about.lines = [["Shift: five at a time" if n == 1 else "%d at a time" % n, UiLook.SOFT]]
		UI.it.tip.show_for(about)
	for k: String in _pops.keys():
		_pops[k] = maxf(0.0, _pops[k] - dt * 5.0)
		if _pops[k] <= 0.0: _pops.erase(k)
		_show.queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		_row += -1 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1
		_row = maxi(0, _row)
		_show.queue_redraw()
		return
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT): return
	var q := _find(UI.at)
	if q.is_empty():
		if not _board.grow(16.0).has_point(UI.at): UI.shut()
		return
	press(q, 5 if UI.shift else 1)

## Bought or sold; and what is said to it.
func press(q: Dictionary, times := 1) -> void:
	var why := Trade.buy(id, q.it, times) if q.side == "his" else Trade.sell(id, q.it, times) if Trade.wants(id, q.it) else "no"
	match why:
		"":
			said = _words("buy" if q.side == "his" else "sell")
			_pops[q.side + q.it] = 1.0
			Snd.say(Fight._either("trade.silver", "take"), 0.7)
			Snd.say("lay", 0.4, 1.1)
		"poor", "full":
			said = _words(why)
			Snd.say("block", 0.25)
		"few":
			var o := Trade.offer(q.it)
			said = "He takes %d at a time." % o.n if not _her() else "She takes %d at a time." % o.n
			Snd.say("block", 0.2)
		"gone", "no": Snd.say("block", 0.15)
	UI.dirty()
	refresh()

func _her() -> bool: return Text.file("waters").get("people", []).any(func(p: Dictionary) -> bool: return p.get("id") == id and p.get("woman", false))

func _words(k: String) -> String: return str(Play.line("line.trade." + k)[0])

static func purse(c: CanvasItem, at: Vector2, n: int, size_ := 22, tint := UiLook.BRIGHT, right := false) -> float:
	var words := str(n)
	var w := UiLook.wide(words, size_, UiLook.bold) + size_ * 1.25
	var x := at.x - w if right else at.x - w / 2.0
	UiLook.draw_icon(c, "silver", Vector2(x + size_ * 0.5, at.y - size_ * 0.34), size_ * 1.25, Color(1, 1, 1, tint.a))
	UiLook.write(c, words, Vector2(x + size_ * 1.22, at.y), size_, tint, UiLook.bold)
	return w

func _paint(c: Control) -> void:
	if id == "": return
	UiLook.board(c, _board)
	var name_ := Trade.called(id)
	var o := _board.position
	var nw := UiLook.wide(name_, 26, UiLook.bold) + 56.0
	UiLook.nine(c, "plaque", Rect2(o.x + W / 2.0 - nw / 2.0, o.y - 21.0, nw, 48.0))
	UiLook.write(c, name_, Vector2(o.x + W / 2.0, o.y + 11.5), 26, UiLook.GOLD, UiLook.bold, 0.5)
	UiLook.write(c, Trade.who(id).sub, Vector2(_left.position.x + 6.0, _left.position.y - 13.0), 21, UiLook.DIM, UiLook.italic)
	UiLook.write(c, "What you carry", Vector2(_right.position.x + 6.0, _right.position.y - 13.0), 21, UiLook.DIM, UiLook.italic)
	purse(c, Vector2(_right.end.x - 8.0, _right.position.y - 13.0), Play.count("silver"), 27, UiLook.BRIGHT, true)
	UiLook.nine(c, "well", _left)
	UiLook.nine(c, "well", _right)
	var its := wares()
	for i in its.size(): _ware(c, tile(i), its[i])
	var shown := _mine()
	for j in shown.size(): _own(c, cell(j), Play.S.slots[shown[j]], shown[j])
	var all: int = Play.S.slots.filter(func(s: Variant) -> bool: return s != null).size() if Play.S.slots.size() > Play.SLOTS else 0
	if all > _rows() * 6: UiLook.write(c, "%d to %d of %d things, the wheel shows more" % [_row * 6 + 1, _row * 6 + shown.size(), all], Vector2(_right.get_center().x, _right.end.y - 9.0), 16, UiLook.DIM, UiLook.italic, 0.5)
	var strip := Rect2(o.x + 28.0, _board.end.y - FOOT - 6.0, W - 56.0, FOOT - 18.0)
	UiLook.box_on(c.get_canvas_item(), strip, "vellum", "plate", false)
	UiLook.write(c, said if said else "A press buys or sells. With Shift, five.", Vector2(strip.get_center().x, strip.position.y + strip.size.y / 2.0 + 7.5), 21, UiLook.INK if said else UiLook.SOFT, UiLook.italic, 0.5)

func _ware(c: Control, r: Rect2, it: String) -> void:
	var hot: bool = over.get("side") == "his" and over.get("it") == it
	var n := Trade.left(id, it)
	var cost := Trade.price_of(id, it)
	var rich: bool = Play.count("silver") >= cost
	var faint := 1.0 if n > 0 else 0.35
	var mid := Vector2(r.get_center().x, r.position.y + 47.0)
	UiLook.nine(c, "slot", Rect2(mid - Vector2(39, 39), Vector2(78, 78)), Color(1, 1, 1, 0.6 + 0.4 * faint))
	if hot and n > 0: UiLook.put(c, "slot_now", mid, 78.0 / 58.0)
	UiLook.draw_icon(c, it, mid, 62.0 * (1.0 + 0.16 * _pops.get("his" + it, 0.0)), Color(1, 1, 1, faint))
	var lot := mini(Trade.lot_of(id, it), maxi(1, n))
	if lot > 1: UiLook.write(c, str(lot), mid + Vector2(34, 33), 19, UiLook.BRIGHT, UiLook.bold, 1.0, 2.0)
	elif n > 1: UiLook.write(c, "x%d" % n, mid + Vector2(34, 33), 15, UiLook.DIM, UiLook.medium, 1.0, 2.0)
	var words: String = Play.ITEM[it].n
	var px := 17
	while UiLook.wide(words, px, UiLook.medium) > TILE.x - 6.0 and px > 12: px -= 1
	UiLook.write(c, words, Vector2(mid.x, r.position.y + 106.0), px, Color(UiLook.BRIGHT, 0.45 + 0.55 * faint), UiLook.medium, 0.5)
	if n > 0: purse(c, Vector2(mid.x, r.position.y + 130.0), cost, 20, UiLook.GOLD if rich else UiLook.SHORT)
	else: UiLook.write(c, "sold", Vector2(mid.x, r.position.y + 129.0), 18, UiLook.DIM, UiLook.italic, 0.5)

func _own(c: Control, r: Rect2, s: Variant, i: int) -> void:
	var wants: bool = s != null and Trade.wants(id, s.it)
	var mid := r.get_center()
	var pop: float = 1.0 + 0.12 * _pops.get("mine" + str(s.it) if s else "", 0.0)
	Hud.slot(c, mid, s, CELL * pop, "slot", Color.WHITE if s == null or wants or s.it == "silver" else Color(0.62, 0.56, 0.5, 0.5))
	if s == null: return
	if over.get("side") == "mine" and over.get("i") == i and wants: UiLook.put(c, "slot_now", mid, CELL / 58.0)
	if not wants: return
	var o := Trade.offer(s.it)
	purse(c, Vector2(mid.x, r.end.y + 18.0), int(o.s), 17, UiLook.GOLD if int(s.n) >= int(o.n) else UiLook.DIM)
