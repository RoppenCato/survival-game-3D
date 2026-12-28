class_name UiBox
extends StyleBox
## The back of a board, a card or a button: a tile (oak or vellum) and over it a frame of nine pieces, with its shadow under it if it stands by itself.

@export var tile := ""
@export var frame := ""
@export var shadow := false
@export var tint := Color.WHITE

func _draw(item: RID, r: Rect2) -> void:
	UiLook.box_on(item, r, tile, frame, shadow, tint)
