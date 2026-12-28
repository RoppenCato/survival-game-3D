class_name UiMap
extends UiPanel

func _draw() -> void:
	UiLook.board(self, Rect2((size - Vector2(900, 640)) / 2.0, Vector2(900, 640)))
	UiLook.write(self, "Map", Vector2(size.x / 2.0, 190), 30, UiLook.GOLD, UiLook.bold, 0.5)
