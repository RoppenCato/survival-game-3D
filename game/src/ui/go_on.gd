class_name UiGoOn
extends RefCounted
## Low at the right of the glass, only while a scene is shown to him and he has pressed something: how he goes on. The ring round the key fills as he holds it.

const STAYS := 2.6

static var _a := 0.0
static var _u := 0.0

## dt, how long ago he pressed something, how far he has held it (0 to 1), and whether there is anything to go on from.
static func tick(on: UiSlate, dt: float, ago: float, held: float, there: bool) -> void:
	var was := _a
	_a = move_toward(_a, 1.0 if there and (ago < STAYS or held > 0.0) else 0.0, dt * (6.0 if there else 9.0))
	on.visible = _a > 0.0
	if _a > 0.0 and (was != _a or _u != held): on.queue_redraw()
	_u = held

static func paint(c: Control) -> void:
	const WORDS := "Hold to go on"
	var w := UiLook.wide(WORDS, 21, UiLook.medium) + 66.0
	var at := Vector2(c.size.x - w - 34.0, c.size.y - 54.0)
	c.modulate.a = _a
	c.draw_style_box(Main.it.hud._pill, Rect2(at.x, at.y - 20.0, w, 40.0))
	var k := at + Vector2(25.0, 0)
	UiLook.key(c, "E", k)
	if _u > 0.0: c.draw_arc(k, 19.0, -PI / 2.0, -PI / 2.0 + TAU * minf(1.0, _u), 32, UiLook.GOLD, 3.4, true)
	UiLook.write(c, WORDS, at + Vector2(49.0, 7.0), 21, UiLook.BRIGHT, UiLook.medium)
