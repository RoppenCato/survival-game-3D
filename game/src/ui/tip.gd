class_name UiTip
extends Control
## The small card by the pointer: what a thing is and does. Whoever wants one says so each frame the pointer is over it (show_for).

var showing := {}            ## what it says, for the tests; empty when it is away
var _what: Variant = null
var _asked := false
var _t := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 20
	visible = false

## what: {name, sub, rows and now: see UiFacts, lines: [[text, colour]], rare: a green frame and the word (Robin, 2026-12-30: "Rare material should have a green frame around its tooltip and say rare")}.
func show_for(what: Dictionary) -> void:
	_asked = true
	showing = what
	if _what == null or _what != what:
		if _what == null: _t = 0.0
		_what = what
		queue_redraw()

func hide_now() -> void:
	_what = null
	showing = {}
	visible = false

func tick(dt: float) -> void:
	if not _asked:
		if visible: hide_now()
		_what = null
		return
	_asked = false
	_t += dt
	visible = _t > 0.10
	var s := _size()
	var m := UI.at
	var room := get_parent_control().size
	position = Vector2(minf(m.x + 20.0, room.x - s.x - 8.0), clampf(m.y + 18.0, 8.0, room.y - s.y - 8.0))
	if m.x + 20.0 + s.x > room.x - 8.0: position.x = m.x - s.x - 14.0
	if _what.get("still"): position = Vector2(28.0, (room.y - s.y) / 2.0)      # of no pointer's: the bed he lies in

const PAD := 14.0
const RARE := Color("2f7d38")          ## the green of it on vellum; on dark wood RARE_LIT
const RARE_LIT := Color("7fd07a")
const WIDE := 330.0          ## its own words are broken when they are longer

func _sub() -> Array:
	return UiMini._broken(_what.sub, WIDE, 17, UiLook.italic) if _what.get("sub") else []

func _size() -> Vector2:
	if _what == null: return Vector2.ZERO
	var w := UiLook.wide(_what.name, 22, UiLook.bold)
	var h := 32.0
	if _what.get("rare"):
		w = maxf(w, UiLook.wide("Rare", 18, UiLook.bold))
		h += 21.0
	for l: String in _sub():
		w = maxf(w, UiLook.wide(l, 17, UiLook.italic))
		h += 21.0
	if _what.get("rows"):
		var C := UiFacts.columns(_what)
		w = maxf(w, C[0] + C[1] + 40.0 + (C[2] + 18.0 if _what.now else 0.0))
		h += UiFacts.high(_what) + 6.0
	for l in _what.get("lines", []):
		w = maxf(w, UiLook.wide(l[0], 18))
		h += 23.0
	return Vector2(w + PAD * 2.0, h + PAD + 2.0)

func _draw() -> void:
	if _what == null: return
	var r := Rect2(Vector2.ZERO, _size())
	UiLook.box_on(get_canvas_item(), r, "vellum", "card", true)
	var y := 32.0
	if _what.get("rare"):
		draw_rect(r.grow(1.0), Color("1c3a1e"), false, 5.0)
		draw_rect(r.grow(0.5), Color("4fa552"), false, 2.6)
	UiLook.write(self, _what.name, Vector2(PAD, y), 22, RARE if _what.get("rare") else UiLook.INK, UiLook.bold)
	if _what.get("rare"):
		y += 21.0
		UiLook.write(self, "Rare", Vector2(PAD, y), 18, RARE, UiLook.bold)
	for l: String in _sub():
		y += 21.0
		UiLook.write(self, l, Vector2(PAD, y), 17, UiLook.SOFT, UiLook.italic)
	if _what.get("rows"):
		UiFacts.draw(self, _what, PAD, y + 6.0, r.size.x - PAD * 2.0)
		y += UiFacts.high(_what) + 6.0
	for l in _what.get("lines", []):
		y += 23.0
		UiLook.write(self, l[0], Vector2(PAD, y), 18, l[1] if l.size() > 1 else UiLook.INK, UiLook.medium)
