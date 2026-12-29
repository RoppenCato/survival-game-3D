class_name UiMenu
extends UiPanel
## Esc: the world stands still. On the left the ways out of it, on the right what can be set.

const W := 1040.0
const H := 720.0

var settings: UiSettings
var _show: UiSlate
var _left: VBoxContainer

func build() -> void:
	dim = 0.42
	_show = UiSlate.on(self, _paint)
	_left = VBoxContainer.new()
	_left.add_theme_constant_override("separation", 10)
	add_child(_left)
	for q in [["Go on", func(): UI.shut()], ["Start screen", _to_start], ["Quit", _quit]]:
		var b := button(_left, q[0], q[1])
		b.custom_minimum_size = Vector2(210, 54)
	settings = UiSettings.new()
	add_child(settings)

func enter(_id: Variant) -> void:
	_lay_out()
	settings.come()

func leave() -> void: settings.done()

func _lay_out() -> void:
	var o := ((size - Vector2(W, H)) / 2.0).round()
	_left.position = o + Vector2(36, 44)
	settings.position = o + Vector2(294, 40)
	settings.size = Vector2(W - 294.0 - 36.0, H - 76.0)

func _notification(w: int) -> void:
	if w == NOTIFICATION_RESIZED and settings: _lay_out()

func _paint(c: Control) -> void:
	var o := ((size - Vector2(W, H)) / 2.0).round()
	UiLook.board(c, Rect2(o, Vector2(W, H)))
	c.draw_line(o + Vector2(270, 34), o + Vector2(270, H - 34), Color(0, 0, 0, 0.4), 2.0)
	c.draw_line(o + Vector2(271.5, 34), o + Vector2(271.5, H - 34), Color(1.0, 0.88, 0.66, 0.12), 1.0)
	var S: Dictionary = Play.S
	if S.get("name"):
		UiLook.write(c, S.name, o + Vector2(141, H - 92), 26, UiLook.GOLD, UiLook.bold, 0.5)
		UiLook.write(c, "Day %d" % int(S.day.n), o + Vector2(141, H - 64), 19, UiLook.DIM, UiLook.italic, 0.5)

func _to_start() -> void:
	Play.save()
	Grounds.over()
	UI.leave_for(func(): Main.it.get_tree().reload_current_scene())

func _quit() -> void:
	Play.save()
	Grounds.over()
	settings.done()
	Main.it.get_tree().quit()
