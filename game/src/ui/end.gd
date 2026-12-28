class_name UiEnd
extends UiPanel
## The end of what there is: he has sailed out into deeper water.

var _show: UiSlate
var _back: Button

func build() -> void:
	dim = 0.35
	_show = UiSlate.on(self, _paint)
	_back = button(self, "Back to home water", func(): UI.shut())

func enter(_id: Variant) -> void: _show.queue_redraw()

func _paint(c: Control) -> void:
	var q: Dictionary = Quests._quest("quest.aslak.boat") if Quests.all().any(func(x): return x.id == "quest.aslak.boat") else {}
	var words: String = Text.file("ui").get("card.karve.line", "She floats. The west wind is waiting.") if q.is_empty() else q.line
	var r := Rect2(((size - Vector2(680, 380)) / 2.0).round(), Vector2(680, 380))
	UiLook.board(c, r)
	UiLook.box_on(c.get_canvas_item(), r.grow(-28.0), "vellum", "card", false)
	var m := r.get_center().x
	UiLook.put(c, "sign_ship", Vector2(m, r.position.y + 98), 2.4)
	UiLook.write(c, "Into deeper water", Vector2(m, r.position.y + 184), 40, UiLook.INK, UiLook.bold, 0.5)
	c.draw_multiline_string(UiLook.italic, Vector2(r.position.x + 70, r.position.y + 226), words, HORIZONTAL_ALIGNMENT_CENTER, 540, 23, -1, UiLook.SOFT)
	_back.position = Vector2(m - 130, r.end.y - 92)
	_back.size = Vector2(260, 52)
