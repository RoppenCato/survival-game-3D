class_name UiArrows
extends Control
## The arrows at the sides of a row he builds with the button held (rows.gd): a slender head as of an arrow, bone where the row can go on and gold where he goes, with a line of ink round it, so that it is seen on snow, by
## night and before bright wood. Drawn on the glass, but none is there that something stands before, and it is faint where he stands before it himself.

const INK := Color(0.13, 0.08, 0.05)
const BONE := Color(0.96, 0.88, 0.68)
const GOLD := Color(1.0, 0.76, 0.22)
const OUT := 0.34          ## so far out from the edge it stands, in metres,
const LONG := 0.62         ## and so long it is

static var it: UiArrows

var _a := []               ## [the foot of it on the glass, its point, how far lit, how clear]
var _clear := {}           ## which way and where -> how clear it is by now

## Every frame he builds: arrows as Rows.arrows gives them.
static func show_all(L: Array, dt: float) -> void:
	if it == null or not is_instance_valid(it) or not it.is_inside_tree():
		if UI.it == null or L.is_empty(): return
		it = UiArrows.new()
		it.mouse_filter = Control.MOUSE_FILTER_IGNORE
		it.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		UI.it.add_child(it)
		UI.it.move_child(it, 0)
	if L.is_empty() and it._a.is_empty(): return
	it._see(L, dt)
	it.queue_redraw()

static func any() -> bool: return it != null and is_instance_valid(it) and not it._a.is_empty()

func _see(L: Array, dt: float) -> void:
	_a = []
	var cam: Camera3D = Main.it.cam
	var o := cam.global_position
	var been := _clear
	_clear = {}
	for q: Array in L:
		var from: Vector3 = q[0] + q[1] * OUT
		var tip: Vector3 = from + q[1] * LONG
		var key := "%s %s" % [(q[0] as Vector3).snapped(Vector3.ONE * 0.1), (q[1] as Vector3).snapped(Vector3.ONE * 0.1)]
		var c: float = move_toward(been.get(key, 0.0), _seen(o, (from + tip) / 2.0), dt / 0.08)
		_clear[key] = c
		if c <= 0.0 or cam.is_position_behind(from) or cam.is_position_behind(tip): continue
		var one := size.y / (2.0 * tan(deg_to_rad(cam.fov) / 2.0)) / maxf(o.distance_to(from), 1.0)      # a metre there on the glass
		var a := cam.unproject_position(from)
		var b := cam.unproject_position(tip)
		var long := clampf(one * LONG, 40.0, 90.0) * size.y / 1440.0 if size.y > 0.0 else 50.0
		var way := (b - a).normalized() if a.distance_to(b) > 2.0 else Vector2.UP
		_a.append([a, way, maxf(long * 0.72, minf(a.distance_to(b), long)), long, q[2], c])

## How clear it is: not at all where something he has built, or the ground, stands before that place, and faint where he does himself.
static func _seen(o: Vector3, at: Vector3) -> float:
	var d := at - o
	var far := d.length()
	d /= far
	for p in Build.near((o.x + at.x) / 2.0, (o.z + at.z) / 2.0, far / 2.0 + 1.5): if Build.ray(p, o, d, 0.5, far - 0.12, 0.0) < far - 0.12: return 0.0
	for i in 4: if Land.height(o.x + d.x * far * (i + 1) / 5.0, o.z + d.z * far * (i + 1) / 5.0) > o.y + d.y * far * (i + 1) / 5.0 + 0.1: return 0.0
	var him: Vector3 = Main.it.hero.p
	var t := Vector2(him.x - o.x, him.z - o.z).dot(Vector2(d.x, d.z)) / maxf(0.01, Vector2(d.x, d.z).length_squared())      # where the look goes by his back
	var by := o + d * t
	return 0.25 if t > 0.0 and t < far and Vector2(by.x - him.x, by.z - him.z).length() < 0.42 and by.y > him.y - 0.1 and by.y < him.y + 1.95 else 1.0

func _draw() -> void:
	for q: Array in _a:
		var lit: float = q[4]
		var long: float = q[2] * (1.0 + 0.16 * lit)
		var wide: float = q[3] * (0.40 + 0.05 * lit)
		var way: Vector2 = q[1]
		var n := way.orthogonal()
		var a: Vector2 = q[0]
		var tip := a + way * long
		var clear: float = q[5]
		# a head with two barbs drawn back, and a short shaft in it
		var P := PackedVector2Array([tip, a + way * long * 0.30 + n * wide, a + way * long * 0.46 + n * wide * 0.16, a + n * wide * 0.13, a - n * wide * 0.13, a + way * long * 0.46 - n * wide * 0.16, a + way * long * 0.30 - n * wide])
		var ring := P.duplicate()
		ring.append(P[0])
		ring.append(P[1])
		var tone := BONE.lerp(GOLD, lit)
		draw_polyline(ring, Color(INK, 0.90 * clear), maxf(q[3] * 0.10, 4.0), true)
		draw_colored_polygon(P, Color(tone, (0.90 + 0.10 * lit) * clear))
		draw_polyline(ring, Color(tone, clear), 1.2, true)
