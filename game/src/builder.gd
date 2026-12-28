class_name Builder
extends Node3D
## Not written yet (Glenn): the piece in hand, the board of pieces, and what the mouse does with them (reference/browser3d/src/main.js, "bd").

static func start(_into = null): pass
static func open(on: bool, _kind := ""): Main.it.hands.build = on
static func input(_e: InputEvent) -> bool: return false
static func aim(_dt := 0.0): pass
static func board_open() -> bool: return false
