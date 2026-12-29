class_name UiMenu
extends UiPanel
## Esc: the world stands still. On the left the ways out of it, on the right what can be set (settings.gd, whose board it is).

var settings: UiSettings

func build() -> void:
	dim = 0.42
	settings = UiSettings.new()
	add_child(settings)
	for q in [["Go on", func(): UI.shut(), 60], ["Start screen", _to_start, 50], ["Quit", _quit, 50]]:
		var b := button(settings.left, q[0], q[1])
		b.custom_minimum_size = Vector2(200, q[2])
		if q[2] == 60:
			b.add_theme_font_size_override("font_size", 26)
			gap(settings.left, 0, 16)
	var l := label(settings.left, "Both save your game", "Small")
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

func enter(_id: Variant) -> void:
	settings.who = str(Play.S.get("name", ""))
	settings.under = "Day %d" % int(Play.S.day.n) if settings.who else ""
	settings.stand(size)
	settings.come()

func leave() -> void: settings.done()

func _notification(w: int) -> void:
	if w == NOTIFICATION_RESIZED and settings: settings.stand(size)

func _to_start() -> void:
	Play.save()
	Grounds.over()
	UI.leave_for(func(): Main.it.get_tree().reload_current_scene())

func _quit() -> void:
	Play.save()
	Grounds.over()
	settings.done()
	Main.it.get_tree().quit()
