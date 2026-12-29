class_name UiEnd
extends UiPanel
## The end of a chapter, which is never called that: he has sailed out into deeper water; or ("home") he comes home from both seas with everything done that carries the second one (Ch2.over).

var _show: UiSlate
var _back: Button
var _on: Button
var _of := ""

func build() -> void:
	dim = 0.35
	_show = UiSlate.on(self, _paint)
	_back = button(self, "Back to home water", func(): UI.shut())
	_on = button(self, "Sail on", func():
		Ship.onward = true
		UI.shut())

func enter(id: Variant) -> void:
	_of = str(id) if id else ""
	_back.text = "Stay a while" if _of == "home" else "Back to home water"
	_show.queue_redraw()

func _paint(c: Control) -> void:
	var words: String = Text.file("ui").get("card.karve.line", "She floats. The west wind is waiting.")
	for q in Quests.all():      # what the book says when it is done, not what it said before the ship was begun
		if q.id == "quest.sail-out": words = q.get("more", q.line)
	if _of == "home": words = Text.file("ui").get("card.home.line", "")      # LORE? (Lorne, LD)
	var r := Rect2(((size - Vector2(680, 380)) / 2.0).round(), Vector2(680, 380))
	UiLook.board(c, r)
	UiLook.box_on(c.get_canvas_item(), r.grow(-28.0), "vellum", "card", false)
	var m := r.get_center().x
	UiLook.put(c, "sign_home" if _of == "home" else "sign_ship", Vector2(m, r.position.y + 98), 2.4)
	UiLook.write(c, Text.file("ui").get("card.home", "") if _of == "home" else "Into deeper water", Vector2(m, r.position.y + 184), 40, UiLook.INK, UiLook.bold, 0.5)
	c.draw_multiline_string(UiLook.italic, Vector2(r.position.x + 70, r.position.y + 226), words, HORIZONTAL_ALIGNMENT_CENTER, 540, 23, -1, UiLook.SOFT)
	_on.visible = _of == "" and Ship.at() != null and Crossing.next(Ship.at().x, Ship.at().z, Ship.at().yaw) != ""      # another water lies that way
	_back.position = Vector2(m - (278 if _on.visible else 130), r.end.y - 92)
	_back.size = Vector2(260, 52)
	_on.position = Vector2(m + 18, r.end.y - 92)
	_on.size = Vector2(260, 52)
