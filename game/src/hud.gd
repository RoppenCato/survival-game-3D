class_name Hud
extends Control
## What stands on the glass: his health and strength, the foe's over his head, the wood he has, a few bare keys at the start.

var him: Hero
var foes: Array
var trees: Trees
var cam: Camera3D
var font := FontFile.new()
var italic := FontFile.new()
var age := 0.0
var shown_hp := 100.0
var shown_st := 100.0
var paused := true
var fps := false
var first := true
var ms := 0.0
const INK := Color(0.13, 0.09, 0.07, 0.86)
const BONE := Color("f1e6cf")

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	font.data = FileAccess.get_file_as_bytes(Data.DIR + "alegreya-latin.woff2")
	italic.data = FileAccess.get_file_as_bytes(Data.DIR + "alegreya-italic-latin.woff2")

func _process(dt: float) -> void:
	if not paused: age += dt
	shown_hp = lerpf(shown_hp, him.hp, 1.0 - exp(-10.0 * dt))
	shown_st = lerpf(shown_st, him.st, 1.0 - exp(-16.0 * dt))
	ms = lerpf(ms, dt * 1000.0, 0.05)
	queue_redraw()

func _text(s: String, at: Vector2, size_: int, a := 1.0, f: Font = null, mid := false) -> void:
	if f == null: f = font
	var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size_).x
	if mid: at.x -= w / 2
	draw_string_outline(f, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size_, int(size_ * 0.22), Color(INK, a * 0.75))
	draw_string(f, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size_, Color(BONE, a))

func _bar(r: Rect2, u: float, c: Color, a := 1.0) -> void:
	draw_rect(r.grow(2.5), Color(INK, 0.80 * a))
	draw_rect(r, Color(0.05, 0.04, 0.035, 0.45 * a))
	draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(u, 0.0, 1.0), r.size.y)), Color(c, a))
	draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(u, 0.0, 1.0), r.size.y * 0.35)), Color(1, 1, 1, 0.14 * a))

func _draw() -> void:
	var S := size
	var k := clampf(S.y / 1080.0, 0.7, 2.0)
	if him.flash > 0.0:   # hurt: the edges darken red, nothing shakes
		for i in 14:
			var g := i * 9.0 * k
			draw_rect(Rect2(Vector2(g, g), S - Vector2(g, g) * 2.0), Color(0.55, 0.08, 0.05, him.flash * 0.10 * (1.0 - i / 14.0)), false, 9.0 * k)
	var w := 300.0 * k
	var x := S.x / 2 - w / 2
	var y := S.y - 62.0 * k
	_bar(Rect2(x, y, w, 13.0 * k), shown_hp / 100.0, Color("a8332a"))
	_bar(Rect2(x + w * 0.1, y + 20.0 * k, w * 0.8, 7.0 * k), shown_st / 100.0, Color("cfa445") if not him.winded else Color("7d6b4a"))
	if trees.wood > 0: _text("Wood  %d" % trees.wood, Vector2(S.x - 150.0 * k, S.y - 46.0 * k), int(26 * k))
	for f: Foe in foes:
		if f.awake() and f.d < 30.0 and f.hp < Foe.HP or f.awake() and f.d < 12.0:
			var at: Vector3 = f.global_position + Vector3(0, 2.15, 0)
			if not cam.is_position_behind(at):
				var q := cam.unproject_position(at)
				_bar(Rect2(q.x - 42.0 * k, q.y, 84.0 * k, 7.0 * k), f.hp / Foe.HP, Color("a8332a"))
	if him.down and him.one.get("name", "") == "death" and him.one.t > 1.8: _text("R  rise", Vector2(S.x / 2, S.y * 0.62), int(34 * k), 1.0, null, true)
	var a := clampf(26.0 - age, 0.0, 1.0)
	if not paused and a > 0.0:
		var L := ["W A S D  walk", "Shift  sprint", "Space  jump", "Q  dodge", "Left mouse  strike", "Right mouse  guard", "1  sword and shield    2  axe    3  bare hands"]
		for i in L.size(): _text(L[i], Vector2(34.0 * k, S.y - (L.size() - i) * 32.0 * k - 16.0 * k), int(24 * k), a)
	if paused:
		draw_rect(Rect2(Vector2.ZERO, S), Color(0.06, 0.05, 0.05, 0.28))
		_text("Skargard", Vector2(S.x / 2, S.y * 0.40), int(110 * k), 1.0, null, true)
		_text("Click to begin" if first else "Click to go on", Vector2(S.x / 2, S.y * 0.40 + 70.0 * k), int(34 * k), 1.0, italic, true)
		_text("F11  full screen      M  sound      F8  quit", Vector2(S.x / 2, S.y - 110.0 * k), int(24 * k), 0.9, null, true)
	if fps: _text("%d fps   %.1f ms" % [Engine.get_frames_per_second(), ms], Vector2(20, 36), 24)
