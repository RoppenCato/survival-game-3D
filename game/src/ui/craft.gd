class_name UiCraft
extends UiPanel
## What a craftsman at his home is at (src/crafts.gd): at the left what he has in hand, each with how far it has come and when it is ready, and under it what one can leave with him; at the right the page of the
## one chosen, with what he takes for it and the button. What he says stands below, beside his face. Laid out as Old Aslak's store (store.gd): a press chooses, a second on the same leaves it.

const W := 1120.0
const H := 760.0
const TILE := Vector2(156, 142)
const COLS := 4

var who := ""
var said := ""
var _on := ""
var _over := ""
var _from := 0                ## the first row of what one can leave, when there is more than fits
var _show: UiSlate
var _go: Button
var _board := Rect2()
var _shelf := Rect2()
var _page := Rect2()
var _pop := 0.0
var _t := 0.0

func build() -> void:
	dim = 0.22
	_show = UiSlate.on(self, _paint)
	_go = Button.new()
	_go.focus_mode = Control.FOCUS_NONE
	_go.pressed.connect(_take)
	add_child(_go)

func enter(id: Variant) -> void:
	who = str(id)
	_from = 0
	_on = ""
	if said == "": said = Crafts.words(who).home[0]
	refresh()

func _entry(id: String) -> Dictionary:
	for e: Dictionary in Crafts.offers(who): if e.id == id: return e
	return {}

func refresh() -> void:
	if who == "": return
	var L := Crafts.offers(who)
	if _entry(_on).is_empty(): _on = L[0].id if L else ""
	_from = clampi(_from, 0, maxi(0, ceili(L.size() / float(COLS)) - _rows()))
	_board = Rect2(roundf((size.x - W) / 2.0), roundf((size.y - H) / 2.0) + 8.0, W, H)
	_shelf = Rect2(_board.position + Vector2(28, 40), Vector2(COLS * TILE.x + 20.0, H - 40.0 - 108.0))
	_page = Rect2(Vector2(_shelf.end.x + 18.0, _shelf.position.y), Vector2(_board.end.x - 28.0 - _shelf.end.x - 18.0, _shelf.size.y))
	var e := _entry(_on)
	_go.visible = not e.is_empty() and e.state != "full"
	_go.disabled = e.get("state", "") != "can"
	_go.text = "Leave it with him"
	_go.size = Vector2(216, 54)
	_go.position = Vector2(_page.get_center().x - 108.0, _page.end.y - 70.0)
	_show.queue_redraw()

func _notification(w: int) -> void:
	if w == NOTIFICATION_RESIZED and visible and _show: refresh()

const FIRST := 36.0
const SECOND := 36.0 + 158.0 + 40.0
func _rows() -> int: return 2
func _tile(i: int, below: bool) -> Rect2:
	return Rect2(_shelf.position + Vector2(10.0 + (i % COLS) * TILE.x, (SECOND if below else FIRST) + (i / COLS) * TILE.y), TILE)

func _shown() -> Array: return Crafts.offers(who).slice(_from * COLS, (_from + _rows()) * COLS)

func _find(m: Vector2) -> String:
	var L := _shown()
	for i in L.size(): if _tile(i, true).grow(-3.0).has_point(m): return L[i].id
	return ""

func step(dt: float) -> void:
	_t += dt
	if _t > 1.0:      # what he has in hand goes on while one looks
		_t = 0.0
		refresh()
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
	if e and Rect2(_page.get_center().x - 58.0, _page.position.y + 18.0, 116, 116).has_point(UI.at): UI.it.tip.show_for(UiBag.about(e.it))

func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed): return
	if e.button_index in [MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_UP]:
		_from += 1 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1
		refresh()
		return
	if e.button_index != MOUSE_BUTTON_LEFT: return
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
	if e.is_empty() or not Crafts.order(who, e):
		Snd.say("block", 0.2)
		return
	_pop = 1.0
	if UI.is_open() == "craft": refresh()

const PRICE := 92.0
func _cost(i: int, n: int) -> Vector2: return Vector2(_page.get_center().x - n * PRICE / 2.0 + i * PRICE, _page.end.y - 176.0)

## What a beast is shown as: the meat it gives most of.
static func _icon_of(w: Dictionary) -> String:
	return {"boar": "boarMeat", "deer": "venison", "reindeer": "venison", "wolf": "wolfPelt"}.get(w.beast, "meat") if w.has("beast") else w.it

static func _name_of(w: Dictionary) -> String: return UiLook.first_up(str(w.beast)) if w.has("beast") else Play.ITEM[w.it].n

func _paint(c: Control) -> void:
	if who == "": return
	UiLook.board(c, _board)
	var o := _board.position
	var W_ := Crafts.words(who)
	var title := "%s, your %s" % [W_.name, W_.calling]
	var nw := UiLook.wide(title, 26, UiLook.bold) + 60.0
	UiLook.nine(c, "plaque", Rect2(o.x + W / 2.0 - nw / 2.0, o.y - 21.0, nw, 48.0))
	UiLook.write(c, title, Vector2(o.x + W / 2.0, o.y + 11.5), 26, UiLook.GOLD, UiLook.bold, 0.5)
	UiLook.nine(c, "well", _shelf)
	var hand := Crafts.work(who)
	UiLook.write(c, "In hand", _shelf.position + Vector2(18, 26), 21, UiLook.DIM, UiLook.italic)
	if who == "butcher":
		UiLook.write(c, "%d of %d beasts" % [Crafts.beasts().size(), Crafts.holds()], Vector2(_shelf.end.x - 18.0, _shelf.position.y + 26.0), 19, UiLook.DIM, UiLook.italic, 1.0)
	if hand.is_empty(): UiLook.write(c, "Nothing. Carry a beast to his table" if who == "butcher" else "Nothing just now", Vector2(_shelf.get_center().x, _shelf.position.y + FIRST + 70.0), 19, UiLook.DIM, UiLook.italic, 0.5)
	var many := hand.size()
	var wide := minf(TILE.x, (_shelf.size.x - 20.0) / maxf(1.0, many))
	for i in many: _work(c, Rect2(_shelf.position + Vector2(10.0 + i * wide, FIRST), Vector2(wide, TILE.y)), hand[i])
	UiLook.write(c, "Leave with him", _shelf.position + Vector2(18, SECOND - 8.0), 21, UiLook.DIM, UiLook.italic)
	var all := Crafts.offers(who)
	var L := _shown()
	for i in L.size(): _ware(c, _tile(i, true), L[i])
	if all.is_empty(): UiLook.write(c, "Beasts, for now. He'll learn more" if who == "butcher" else "You carry nothing he can better", Vector2(_shelf.get_center().x, _shelf.position.y + SECOND + 90.0), 19, UiLook.DIM, UiLook.italic, 0.5)
	if all.size() > _rows() * COLS:
		UiLook.write(c, "%d to %d of %d" % [_from * COLS + 1, _from * COLS + L.size(), all.size()], Vector2(_shelf.end.x - 18.0, _shelf.position.y + SECOND - 8.0), 19, UiLook.DIM, UiLook.italic, 1.0)
	var at := Vector2(_shelf.position.x + 18.0, _shelf.end.y - 62.0)      # what lies ready, and how he stands
	var out := Crafts.s(who).out as Dictionary
	var words := "He puts what is ready in the chest beside him" if Crafts.chest(who) else "He has no chest: he keeps what is ready until he has one"
	if out and Crafts.chest(who): words = "His chest is full: he keeps the rest until there is room"
	UiLook.write(c, words, at + Vector2(0, 46), 19, UiLook.DIM, UiLook.italic)
	if who == "butcher": UiLook.write(c, "He gets %s times as much out of a beast as a table" % {2.0: "two", 2.5: "two and a half", 3.0: "three"}[Crafts.times()], at + Vector2(0, 20), 19, UiLook.DIM, UiLook.italic)
	_leaf(c, _entry(_on))
	var strip := Rect2(o.x + 28.0, _board.end.y - 92.0, W - 56.0, 72.0)
	UiLook.box_on(c.get_canvas_item(), strip, "vellum", "plate", false)
	var face := UI.face(W_.name)
	if face: UiLook.picture(c, face, strip.position + Vector2(50, 32), 92.0)
	UiLook.write(c, said, Vector2(strip.get_center().x + 30.0, strip.get_center().y + 7.5), 22, UiLook.INK, UiLook.italic, 0.5)

func _work(c: Control, r: Rect2, w: Dictionary) -> void:
	var mid := Vector2(r.get_center().x, r.position.y + 46.0)
	var part := Crafts.part(w)
	UiLook.nine(c, "slot", Rect2(mid - Vector2(38, 38), Vector2(76, 76)))
	UiLook.draw_icon(c, _icon_of(w), mid, 58.0)
	if int(w.get("n", 1)) > 1: UiLook.write(c, str(int(w.n)), mid + Vector2(33, 32), 19, UiLook.BRIGHT, UiLook.bold, 1.0, 2.0)
	var bar := Rect2(mid.x - 38.0, mid.y + 43.0, 76.0, 7.0)
	c.draw_rect(bar, Color("1d130d"))
	c.draw_rect(Rect2(bar.position, Vector2(bar.size.x * part, bar.size.y)), UiLook.GOLD)
	UiLook.write(c, _name_of(w), Vector2(mid.x, r.position.y + 112.0), 17, UiLook.BRIGHT, UiLook.medium, 0.5)
	var L := UiStore._lines(Crafts.when(float(w.to)), r.size.x - 4.0, 16, UiLook.italic)
	for i in mini(2, L.size()): UiLook.write(c, L[i], Vector2(mid.x, r.position.y + 130.0 + i * 16.0), 16, UiLook.DIM, UiLook.italic, 0.5)

func _ware(c: Control, r: Rect2, e: Dictionary) -> void:
	var dim_ := 0.55 if e.state != "can" else 1.0
	var mid := Vector2(r.get_center().x, r.position.y + 48.0)
	UiLook.nine(c, "slot", Rect2(mid - Vector2(42, 42), Vector2(84, 84)), Color(1, 1, 1, 0.6 + 0.4 * dim_))
	if e.id == _on: UiLook.put(c, "slot_now", mid, 84.0 / 58.0)
	elif e.id == _over: UiLook.put(c, "slot_now", mid, 84.0 / 58.0, 0.0, Color(1, 1, 1, 0.45))
	UiLook.draw_icon(c, e.it, mid, 66.0, Color(1, 1, 1, dim_))
	if int(e.n) > 1: UiLook.write(c, str(int(e.n)), mid + Vector2(37, 36), 20, UiLook.BRIGHT, UiLook.bold, 1.0, 2.0)
	var L := UiStore._lines(e.title, TILE.x - 12.0, 17)
	for i in L.size(): UiLook.write(c, L[i], Vector2(mid.x, r.position.y + 108.0 + i * 19.0), 17, Color(UiLook.GOLD if e.id == _on else UiLook.BRIGHT, 0.45 + 0.55 * dim_), UiLook.medium, 0.5)

## What he does with it, in a line or two.
static func _does(e: Dictionary) -> String:
	if not e.has("hone"): return "From your bag, and ready in about a day."
	var worn: bool = Play.ITEM[e.it].has("gear")
	if int(e.hone) == 2: return "Tempered: it keeps off a fifth more, for good." if worn else "Tempered: it bites a fifth harder, for good."
	return "Doubled: it keeps off a tenth more, for good." if worn else "Whetted: it bites a tenth harder, for good."

func _leaf(c: Control, e: Dictionary) -> void:
	UiLook.box_on(c.get_canvas_item(), _page, "vellum", "plate", false)
	if e.is_empty(): return
	var x := _page.get_center().x
	var y := _page.position.y
	UiLook.nine(c, "slot", Rect2(x - 58.0, y + 18.0, 116, 116))
	UiLook.draw_icon(c, e.it, Vector2(x, y + 76.0), 92.0 * (1.0 + 0.12 * _pop))
	if int(e.n) > 1: UiLook.write(c, str(int(e.n)), Vector2(x + 50.0, y + 126.0), 24, UiLook.BRIGHT, UiLook.bold, 1.0, 2.0)
	y += 164.0
	for s: String in UiStore._lines(e.title, _page.size.x - 40.0, 25, UiLook.bold):
		UiLook.write(c, s, Vector2(x, y), 25, UiLook.INK, UiLook.bold, 0.5)
		y += 28.0
	for s: String in UiStore._lines(_does(e), _page.size.x - 48.0, 19, UiLook.italic):
		UiLook.write(c, s, Vector2(x, y), 19, UiLook.SOFT, UiLook.italic, 0.5)
		y += 23.0
	UiLook.write(c, "He needs", Vector2(x, _page.end.y - 186.0), 18, UiLook.SOFT, UiLook.italic, 0.5)
	var i := 0
	for k: String in e.c:
		var at := _cost(i, e.c.size())
		var got := Play.count(k)
		UiLook.draw_icon(c, k, at + Vector2(PRICE / 2.0, 26), 46.0)
		UiLook.write(c, "%d/%d" % [mini(got, 999), int(e.c[k])], at + Vector2(PRICE / 2.0, 70), 20, UiLook.INK if got >= int(e.c[k]) else Color("a8321f"), UiLook.bold, 0.5)
		i += 1
	if e.state == "full": UiLook.write(c, "He has his hands full", Vector2(x, _page.end.y - 40.0), 20, UiLook.INK, UiLook.italic, 0.5)
