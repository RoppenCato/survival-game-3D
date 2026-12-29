class_name UiYard
extends UiPanel
## The board of the building ground (yard.gd), on Esc: go on building, the hour of the day, take all of it away (asked once), settings, the start screen.

const W := 640.0
const H := 404.0
const L := 44.0

var _show: UiSlate
var _hours: Control
var _go: Button
var _away: Button
var _rest: Array[Button] = []
var _sure := false

func build() -> void:
	dim = 0.30
	_show = UiSlate.on(self, _paint)
	_hours = chips(self, Yard.HOURS, func() -> Variant: return Yard.hour, func(v: Variant) -> void: Yard.hour = v)
	_go = button(self, "Build", go_at_it)
	_go.add_theme_font_size_override("font_size", 28)
	_away = button(self, "", _clear)
	for q: Array in [["Settings", func() -> void: UI.open("menu")], ["Start screen", _to_start]]: _rest.append(button(self, q[0], q[1]))

func enter(_id: Variant) -> void:
	_sure = false
	_lay_out()
	refresh()

func leave() -> void: _sure = false

func _notification(w: int) -> void:
	if w == NOTIFICATION_RESIZED and _go: _lay_out()

func _at() -> Vector2: return ((size - Vector2(W, H)) / 2.0).round()

func _lay_out() -> void:
	var o := _at()
	_hours.position = o + Vector2(L, 84)
	_hours.size = Vector2(W - 2.0 * L, 44)
	_away.position = o + Vector2(L, 196)
	_away.size = Vector2(W - 2.0 * L, 50)
	_rest[1].position = o + Vector2(L, H - 94)
	_rest[1].size = Vector2(160, 50)
	_rest[0].position = o + Vector2(L + 172, H - 94)
	_rest[0].size = Vector2(130, 50)
	_go.position = o + Vector2(W - L - 220, H - 100)
	_go.size = Vector2(220, 62)
	_show.queue_redraw()

func refresh() -> void:
	_hours.get_meta("show").call()
	var n := Build.parts.size()
	_away.disabled = n == 0
	_away.text = "Nothing stands yet" if n == 0 else "For good? All %d pieces" % n if _sure and n > 1 else "For good?" if _sure else "Take it all away"
	_show.queue_redraw()

func go_at_it() -> void:
	UI.shut(true)
	if Main.it.hands.build or Main.it.hero.swim or Main.it.hero.fixed != null: return
	Main.it.building(true, "floor" if Build.parts.is_empty() else Builder.k)

func _clear() -> void:
	if _sure: Yard.clear()
	_sure = not _sure
	refresh()

func _to_start() -> void:
	Grounds.over()
	UI.leave_for(func() -> void: Main.it.get_tree().reload_current_scene())

func _paint(c: Control) -> void:
	var o := _at()
	UiLook.board(c, Rect2(o, Vector2(W, H)))
	var w := UiLook.wide("The building ground", 26, UiLook.bold) + 56.0
	UiLook.nine(c, "plaque", Rect2(o.x + W / 2.0 - w / 2.0, o.y - 20.0, w, 46.0))
	UiLook.write(c, "The building ground", Vector2(o.x + W / 2.0, o.y + 12.0), 26, UiLook.GOLD, UiLook.bold, 0.5)
	UiLook.write(c, "The hour", o + Vector2(L, 72), 18, UiLook.OCHRE, UiLook.bold)
	UiLook.write(c, "What stands here", o + Vector2(L, 184), 18, UiLook.OCHRE, UiLook.bold)
	c.draw_line(o + Vector2(L, 276), o + Vector2(W - L, 276), Color(1.0, 0.88, 0.66, 0.14), 1.0)
