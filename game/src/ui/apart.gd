class_name UiApart
extends Control
## Whether he will take a thing apart, and what of it he has back (Robin, 2026-12-30: "You should be able to disasbmle any bag/weapon/armor to get half the cost back"): the small board beside the thing, asked every
## time, for it cannot be undone. What comes back: Crafting.gives_back. The button is the bag's (src/ui/bag.gd).

const WIDE := 262.0
const ROW := 34.0
const PAD := 16.0
const HIGH := 172.0

var of := {}              ## {k: which list (bag, chest, gear, peg), i, it}
var _over := -1

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	z_index = 5
	size = Vector2(WIDE, HIGH)
	mouse_exited.connect(func() -> void:
		_over = -1
		queue_redraw())

## by: the place it lies in, on the same screen; the board stands over it, or beside it where there is no room.
func about(k: String, i: Variant, it: String, by: Rect2) -> void:
	of = {"k": k, "i": i, "it": it}
	visible = true
	_over = -1
	var glass := (get_parent() as Control).size
	size.x = maxf(WIDE, UiLook.wide(Play.ITEM[it].n, 22, UiLook.bold) + PAD * 2.0 + 58.0)
	var y := by.position.y - size.y - 8.0
	position = Vector2(clampf(by.get_center().x - size.x / 2.0, 8.0, glass.x - size.x - 8.0), y if y > 8.0 else minf(by.end.y + 8.0, glass.y - size.y - 8.0))
	Snd.say("tap", 0.5)
	queue_redraw()

func shut() -> void:
	visible = false
	of = {}

func row(i: int) -> Rect2: return Rect2(PAD - 5.0, HIGH - PAD - ROW * (2 - i) + 3.0, size.x - 2.0 * PAD + 10.0, ROW)

func _at(p: Vector2) -> int:
	for i in 2: if row(i).has_point(p): return i
	return -1

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		_over = _at(e.position)
		queue_redraw()
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var i := _at(e.position)
		if i < 0: return
		var q := of
		shut()
		if i == 0: Crafting.apart(q.k, q.i, q.it)
		else: Snd.say("tap", 0.4, 0.9)

func _draw() -> void:
	if of.is_empty(): return
	UiLook.box_on(get_canvas_item(), Rect2(Vector2.ZERO, size), "wood", "board", true)
	UiLook.draw_icon(self, of.it, Vector2(PAD + 18.0, 34.0), 40.0)
	UiLook.write(self, Play.ITEM[of.it].n, Vector2(PAD + 46.0, 31.0), 22, UiLook.BRIGHT, UiLook.bold)
	UiLook.write(self, "You get back", Vector2(PAD + 46.0, 50.0), 16, UiLook.DIM, UiLook.italic)
	var got := Crafting.gives_back(of.it)
	var i := 0
	for k: String in got:
		var at := Vector2(PAD + 20.0 + i * 50.0, 80.0)
		UiLook.draw_icon(self, k, at, 34.0)
		UiLook.write(self, str(got[k]), at + Vector2(20, 15), 17, UiLook.BRIGHT, UiLook.bold, 1.0, 2.0)
		i += 1
	for j in 2:
		var r := row(j)
		if j == _over: UiLook.nine(self, "row_over", r)
		UiLook.write(self, ["Take it apart", "Keep it"][j], Vector2(r.position.x + 14.0, r.get_center().y + 6.0), 19, UiLook.CREAM if j == _over else UiLook.BRIGHT if j == 0 else UiLook.DIM, UiLook.medium)
