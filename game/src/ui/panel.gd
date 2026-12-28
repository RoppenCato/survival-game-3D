class_name UiPanel
extends Control
## One of the boards that open over the picture. come(id) and go() are its opening and shutting, refresh() is called when what he carries has changed,
## tick(dt) each frame while it stands open. It takes the mouse everywhere, so that a press beside it does nothing to the world.

var dim := 0.30          ## how much the world behind steps back
var _in := 1.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	build()

func _draw() -> void:
	if dim > 0.0: draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.035, 0.025, dim))

func come(id: Variant = null) -> void:
	visible = true
	_in = 0.0
	modulate.a = 0.0
	enter(id)

func go() -> void:
	visible = false
	leave()

func tick(dt: float) -> void:
	if _in < 1.0:
		_in = minf(1.0, _in + dt * 11.0)
		modulate.a = _in
	step(dt)

func build() -> void: pass
func enter(_id: Variant) -> void: pass
func leave() -> void: pass
func refresh() -> void: pass
func step(_dt: float) -> void: pass

# ---- small helps for the boards ----

static func label(where: Node, text: String, kind := "", size_ := 0) -> Label:
	var l := Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if kind: l.theme_type_variation = kind
	if size_: l.add_theme_font_size_override("font_size", size_)
	where.add_child(l)
	return l

static func button(where: Node, text: String, pressed: Callable, kind := "") -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	if kind: b.theme_type_variation = kind
	b.pressed.connect(func():
		Snd.say("tap", 0.6)
		pressed.call())
	where.add_child(b)
	return b

## A row of chips of which one is in force: of is [[value, words], ...].
static func chips(where: Node, of: Array, now: Callable, choose: Callable) -> HFlowContainer:
	var row := HFlowContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("h_separation", 6)
	row.add_theme_constant_override("v_separation", 6)
	where.add_child(row)
	var show := func():
		for b in row.get_children(): b.set_pressed_no_signal(b.get_meta("v") == now.call())
	for q in of:
		var b := button(row, q[1], func():
			choose.call(q[0])
			show.call(), "Chip")
		b.toggle_mode = true
		b.set_meta("v", q[0])
	row.set_meta("show", show)
	show.call()
	return row

static func gap(where: Node, w: float, h: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(w, h)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	where.add_child(c)
	return c
