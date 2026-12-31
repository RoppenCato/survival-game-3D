class_name UiPoints
extends Control
## The point he holds the piece in his hand by (Q, src/points.gd), shown on the piece itself as if a lamp lay in that corner: the edges that meet there are lit, thick at the corner and drawn out thin, with a soft glow round them, and
## the wood beside it is lit too (Ghosts.light). It is seen through the piece. The corner it goes to on what stands is lit the same way, cooler and quieter. (Robin, 2026-12-31: "I need the markers of Q to change to look more clear
## and obvious, so you see which corner you are using, maybe a faint glow?"; how, mine. No dots: Robin, 2026-12-29, "highlight the corner somehow instead of those bullets".)
## When Q is pressed the light runs over to the next corner, so that the eye follows it, and for a moment thin marks show the other corners there are to go through. The words of it are lit as long (word_lit).
## And the cross in the middle of the glass, exactly where his look goes: small while he builds, larger and red when he takes down (F; Robin, 2026-12-29: "There needs to be some crosshair for the F destruction").

const INK := Color(0.13, 0.08, 0.05)
const THEIRS := Color(0.93, 0.88, 0.76)
const LONG := 0.32          ## metres of each edge that are lit,
const LEAST := 46.0         ## and no less than so many points of a picture 1440 high, however far off (but not over MOST metres)
const MOST := 0.52
const WIDE := 0.021         ## half as thick at the corner, in metres, and in points at the least and the most
const THIN := Vector2(2.7, 9.0)
const RUN := 0.12           ## seconds from one corner to the next
const SHOWN := 1.3          ## so long the others are to be seen after Q,
const FADES := 0.5          ## and so long they take to go
const WORD := 0.9           ## and the words are lit so long

static var it: UiPoints

## Every frame he builds: `m` as Points.marks gives them (its "at" is moved to where the light is just then); cross: 0 none, 1 he builds, 2 he takes down, 3 and there is something under it.
static func show_marks(m: Dictionary, cross := 0) -> void:
	if it == null or not is_instance_valid(it) or not it.is_inside_tree():
		if UI.it == null or m.is_empty() and cross == 0: return
		it = UiPoints.new()
		it.mouse_filter = Control.MOUSE_FILTER_IGNORE
		it.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		UI.it.add_child(it)
		UI.it.move_child(it, 0)
	if m.is_empty() and it._k == "" and cross == it._cross: return
	if cross != it._cross or it._others: it.queue_redraw()
	it._cross = cross
	it._light(m)

## How brightly the words for the point are lit just now, 0 to 1 (ui/pieces.gd).
static func word_lit() -> float: return 0.0 if it == null or not is_instance_valid(it) or it._k == "" else 1.0 - smoothstep(0.45, 1.0, it._since / WORD)

var _cross := 0
var _k := ""                ## the kind he holds by a point,
var _i := -1                ## which point,
var _at := Vector3.ZERO     ## where on it that is, in its own axes, and the edges lit there,
var _edges := []
var _from := Vector3.ZERO   ## and the one before
var _were := []
var _since := 9.0           ## since the last press of Q
var _then := 0.0
var _others := []           ## the edges of the other points, in its axes
var _X := Transform3D()
var _now: Lamp
var _goes: Lamp

## Some lit edges, drawn as one.
class Lamp extends Control:
	const ROOM := 20
	var m := ShaderMaterial.new()
	var seg := PackedVector4Array()
	var wide := PackedVector2Array()
	var box := Rect2()
	func _init(tone: Color, heart: Color, soft: float) -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		m.shader = ResourceLoader.load("res://shaders/corner.gdshader")
		m.set_shader_parameter("tone", tone)
		m.set_shader_parameter("heart", heart)
		m.set_shader_parameter("air", tone)
		m.set_shader_parameter("soft", soft)
		material = m
	func begin() -> void:
		seg.clear()
		wide.clear()
	func add(a: Vector2, b: Vector2, wa: float, wb: float) -> void:
		if seg.size() >= ROOM: return
		seg.append(Vector4(a.x, a.y, b.x, b.y))
		wide.append(Vector2(wa, wb))
	func done(lamp: Vector2, halo: float, much: float) -> void:
		visible = seg.size() > 0 and much > 0.0
		if not visible: return
		var r := Rect2(lamp, Vector2.ZERO)
		for q in seg: r = r.expand(Vector2(q.x, q.y)).expand(Vector2(q.z, q.w))
		r = r.grow(halo * 3.2)
		m.set_shader_parameter("many", seg.size())
		m.set_shader_parameter("lamp", lamp)
		m.set_shader_parameter("halo", halo)
		m.set_shader_parameter("much", much)
		m.set_shader_parameter("seg", seg)
		m.set_shader_parameter("wide", wide)
		if not r.is_equal_approx(box):
			box = r
			queue_redraw()
	func _draw() -> void: draw_rect(box, Color.WHITE)

## Points of the glass to a metre at a place in the world.
func _one(cam: Camera3D, w: Vector3) -> float: return size.y / (2.0 * tan(deg_to_rad(cam.fov) / 2.0)) / maxf((w - cam.global_position).dot(-cam.global_basis.z), 0.5)

## The lit part of some edges put on a lamp. X: how they stand in the world; much: how long and how thick against what is usual.
func _put(l: Lamp, cam: Camera3D, X: Transform3D, L: Array, one: float, long: float, thick: float) -> void:
	var w := clampf(one * WIDE, THIN.x, THIN.y) * thick
	var far := clampf(LEAST * size.y / 1440.0 / one, LONG, MOST) * long
	for q: Array in L:
		var a := X * (q[0] as Vector3)
		var b := X * ((q[0] as Vector3) + (q[1] as Vector3) * minf(q[2], far))
		if cam.is_position_behind(a) or cam.is_position_behind(b): continue
		if q[2] > far: l.add(cam.unproject_position(a), cam.unproject_position(b), w, w * 0.14)
		else: l.add(cam.unproject_position(a), cam.unproject_position(b), w * 0.56, w * 0.56)      # the short ones, through its thickness and round a post, are not so heavy

func _light(m: Dictionary) -> void:
	if _now == null:
		_goes = Lamp.new(Color(0.70, 0.82, 0.90), Color(0.95, 0.98, 1.0), 0.26)
		_now = Lamp.new(Color(1.0, 0.77, 0.36), Color(1.0, 0.97, 0.82), 0.40)
		for l: Lamp in [_goes, _now]: add_child(l)
	if m.is_empty():
		_k = ""
		_now.visible = false
		_goes.visible = false
		if _others: queue_redraw()
		_others = []
		return
	var cam := Main.it.cam
	var X: Transform3D = m.X
	var K: Build.Kind = m.K
	_X = X
	_since += clampf(Builder._clock - _then, 0.0, 0.1)
	_then = Builder._clock
	if K.k != _k or m.i != _i:
		var same: bool = K.k == _k
		_from = _at if same else Points.of(K)[m.i]
		_were = _edges if same else []
		_since = 0.0 if same else RUN * 0.5
		_k = K.k
		_i = m.i
		_others = []
		for j in Points.of(K).size(): if j != _i: _others.append_array(Points.edges(K, j, m.eye))
	_at = Points.of(K)[_i]
	_edges = m.edges
	if _since > SHOWN + FADES and _others:
		_others = []
		queue_redraw()
	# the way over: the old edges draw in, a light runs along, the new ones grow out of it
	var t := _since / RUN
	var here := _from.lerp(_at, _ease(t))
	var w := X * here
	m.at = w
	if cam.is_position_behind(w):
		_now.visible = false
		_goes.visible = false
		return
	var one := _one(cam, w)
	_now.begin()
	if t < 0.5 and _were: _put(_now, cam, X, _were, one, 1.0 - t * 2.0, 1.0)
	if t < 1.15 and _were:
		var tail := X * _from.lerp(_at, _ease(t - 0.45))
		if not cam.is_position_behind(tail): _now.add(cam.unproject_position(w), cam.unproject_position(tail), clampf(one * WIDE, THIN.x, THIN.y), 1.0)
	if t > 0.6: _put(_now, cam, X, _edges, one, minf(1.0, (t - 0.6) / 0.7), 1.0)
	var flare := 1.0 + 0.55 * clampf(1.0 - (t - 1.0) / 2.5, 0.0, 1.0)
	_now.done(cam.unproject_position(w if t < 1.0 else X * _middle(_edges)), clampf(one * 0.13, 15.0, 52.0) * flare, 1.0)
	_goes.begin()
	var T: Array = m.theirs
	if T:
		one = _one(cam, T[0][0])
		_put(_goes, cam, Transform3D(), T, one, 1.15, 0.72)
		_goes.done(cam.unproject_position(T[0][0]), clampf(one * 0.10, 12.0, 40.0), 0.85)
	else: _goes.visible = false

## The middle of the lit edges: the corner itself, or the middle of the ring round a log's end.
static func _middle(L: Array) -> Vector3:
	var o := Vector3.ZERO
	for q: Array in L: o += q[0]
	return o / L.size()

static func _ease(t: float) -> float: return smoothstep(0.0, 1.0, t)

const RED := Color(1.0, 0.50, 0.34)

## Four short strokes about an open middle, each pointed toward it as if cut with a knife.
func _aim() -> void:
	var c := size / 2.0
	var tear := _cross > 1
	var gap := 6.5 if tear else 4.5
	var long := 11.0 if tear else 6.0
	var wide := 2.3 if tear else 1.5
	var tone := (RED if tear else THEIRS)
	tone.a = 1.0 if _cross == 3 else 0.8 if tear else 0.72
	for i in 4:
		var d := Vector2.UP.rotated(i * PI / 2.0)
		var n := d.orthogonal()
		for q: Array in [[1.5, Color(INK, tone.a * 0.8)], [0.0, tone]]:
			var g: float = q[0]
			draw_colored_polygon(PackedVector2Array([c + d * (gap - g * 1.6), c + d * (gap + long * 0.6) + n * (wide + g), c + d * (gap + long + g), c + d * (gap + long * 0.6) - n * (wide + g)]), q[1])

## The other points he can hold it by: a thin short line along each edge that meets there.
func _show_others() -> void:
	var cam := Main.it.cam
	var a := (1.0 - smoothstep(SHOWN, SHOWN + FADES, _since)) * smoothstep(0.0, 0.08, _since)
	var L := PackedVector2Array()
	var far := clampf(13.0 * size.y / 1440.0 / _one(cam, _X * _at), 0.10, 0.17)
	for q: Array in _others:
		var from := _X * (q[0] as Vector3)
		var to := _X * ((q[0] as Vector3) + (q[1] as Vector3) * minf(q[2], far))
		if cam.is_position_behind(from) or cam.is_position_behind(to): continue
		L.append(cam.unproject_position(from))
		L.append(cam.unproject_position(to))
	if L.is_empty(): return
	draw_multiline(L, Color(INK, a * 0.5), 4.5, true)
	draw_multiline(L, Color(1.0, 0.90, 0.66, a * 0.85), 1.8, true)

func _draw() -> void:
	if _cross and Main.it: _aim()
	if _others and _k != "" and Main.it: _show_others()
