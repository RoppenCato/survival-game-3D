extends Node
## A test's window goes beyond the edge of the screen before anything else is made, so that it never stands in Robin's way (2026-12-28: "keep it minimized so it doesnt block my view"). Minimized it
## would not be drawn at all, and the pictures would be empty. `--position` cannot do it: Godot draws a window asked for outside the screen back into it. So tools/run.sh opens it as small as
## a window can be, in the lowest right corner, and here, half a second later, it goes out of sight and gets its size (`size=1600x900`). SEE=1 sh tools/run.sh ... leaves it in sight.

const AWAY := Vector2i(-12000, -12000)

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if not "quiet=1" in args or DisplayServer.get_name() == "headless": return
	if OS.get_environment("SEE") == "": DisplayServer.window_set_position(AWAY)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)      # with a frame round it Windows would not let it be as high as the screen
	for a in args:
		if a.begins_with("size="):
			var s := a.substr(5).split("x")
			DisplayServer.window_set_size(Vector2i(int(s[0]), int(s[1])))
