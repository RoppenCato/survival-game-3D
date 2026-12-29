class_name UiPlates
extends RefCounted
## The book's pictures: faces, beasts, and the places as the map shows them. They are read on another thread the first time they are asked for, so that opening the book costs no frame; until one is there its field stays bare.
## A place's picture is cut out of the map beforehand (tools/ui/places.sh) and laid down through ui/shader/place.gdshader, which leaves bare what he has not seen: his own map says that (UiChart.texture), and for a water he
## is not in what he kept of it (Play.S.places), spread out once, also on another thread.

const DIR := "res://ui/place/"
const SHAPE := Vector2(444, 262)       ## of a place's picture

static var _got := {}                  ## {path: its texture, or null where there is none}
static var _due := {}
static var _at := {}                   ## places.json: {place: [water, x, z, how wide, sign]}
static var _of := {}                   ## {place: its material}
static var _corner := {}               ## {water: where what he has seen of it begins, and how wide it is}
static var _fog := {}                  ## {water: [the text it was made of, the texture]}
static var _job := {}                  ## {water: [the task, the text, [the bytes]]}

## The picture, or null while it is not there yet. poll() tells when more have come.
static func of(path: String) -> Texture2D:
	if _got.has(path): return _got[path]
	if not _due.has(path):
		if not ResourceLoader.exists(path):
			_got[path] = null
			return null
		_due[path] = true
		ResourceLoader.load_threaded_request(path, "Texture2D")
	return null

## At once, for what comes on the glass while he plays: a small picture.
static func now(path: String) -> Texture2D:
	if not _got.has(path): _got[path] = load(path) if ResourceLoader.exists(path) else null
	return _got[path]

## Once a frame while the book stands open: true when something has come since the last time.
static func poll() -> bool:
	var fresh := false
	for path: String in _due.keys():
		var s := ResourceLoader.load_threaded_get_status(path)
		if s == ResourceLoader.THREAD_LOAD_IN_PROGRESS: continue
		_got[path] = ResourceLoader.load_threaded_get(path) if s == ResourceLoader.THREAD_LOAD_LOADED else null
		_due.erase(path)
		fresh = true
	for w: String in _job.keys():
		var j: Array = _job[w]
		if not WorkerThreadPool.is_task_completed(j[0]): continue
		WorkerThreadPool.wait_for_task_completion(j[0])
		_fog[w] = [j[1], ImageTexture.create_from_image(Image.create_from_data(UiChart.SQUARES, UiChart.SQUARES, false, Image.FORMAT_R8, j[2][0]))]
		_job.erase(w)
		fresh = true
	return fresh

static func busy() -> bool: return not _due.is_empty() or not _job.is_empty()

static func where(place: String) -> Array:
	if _at.is_empty(): _at = JSON.parse_string(FileAccess.get_file_as_string(DIR + "places.json"))
	return _at.get(place, [])

## What he has seen of a water: a picture of the squares, or null while it is being made out.
static func _seen(w: String) -> Texture2D:
	if w == Waters.now: return UiChart.texture()
	var text := str(Play.S.places.get(w, {}).get("fog", "")).get_slice("|", 0)
	if _fog.has(w) and _fog[w][0] == text: return _fog[w][1]
	if not _job.has(w):
		var o := [PackedByteArray()]
		_job[w] = [WorkerThreadPool.add_task(func() -> void: o[0] = UiChart.spread(text)), text, o]
	return null

## What a place's picture is laid down with. Asked again whenever it is drawn anew: the fog may have come since.
static func material(place: String) -> ShaderMaterial:
	var a := where(place)
	if a.is_empty(): return null
	var m: ShaderMaterial = _of.get(place)
	if m == null:
		m = ShaderMaterial.new()
		m.shader = load("res://ui/shader/place.gdshader")
		m.set_shader_parameter("paper", UiLook.pic("vellum"))
		var wide := float(a[3])
		var high := wide * SHAPE.y / SHAPE.x
		m.set_shader_parameter("at", Vector4(a[1] - wide / 2.0, a[2] - high / 2.0, wide, high))
		_of[place] = m
	var s := _seen(a[0])
	m.set_shader_parameter("seen", s)
	if not _corner.has(a[0]): _corner[a[0]] = Waters.about(a[0]).seen
	var c: Array = _corner[a[0]]
	m.set_shader_parameter("seen_at", Vector3(c[0], c[1], c[2]) if s else Vector3(1e7, 1e7, 1.0))
	return m

## A place's picture as a piece of the glass, to be moved and shown by whoever has it.
static func map(where_: Node, r: Rect2) -> TextureRect:
	var t := TextureRect.new()
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	where_.add_child(t)
	t.position = r.position
	t.size = r.size
	return t

static func lay(t: TextureRect, place: String) -> void:
	t.texture = of(DIR + place + ".webp") if where(place) else null
	t.material = material(place)
	t.visible = t.texture != null

## The part of a picture that fills a field, from its middle, or from so far down (0 its top, 1 its foot).
static func part(t: Texture2D, r: Vector2, down := 0.5) -> Rect2:
	var s := t.get_size()
	var k := minf(s.x / r.x, s.y / r.y)
	var q := r * k
	return Rect2(Vector2((s.x - q.x) / 2.0, (s.y - q.y) * down), q)

const WHOLE := ["thorgunna", "hogni", "ormr"]      ## no face: her stone, his adze, the ship he comes in

## A face in a field: the head and the shoulders, on a thin green wash.
static func face(c: CanvasItem, t: Texture2D, r: Rect2, near := 0.70, tint := Color.WHITE) -> void:
	UiLook.tile_on(c.get_canvas_item(), "vellum", r, Color(0.80, 0.86, 0.76) * tint)
	if t == null: return
	var s := t.get_size()
	var w := s.x * near
	var q := Vector2(w, w * r.size.y / r.size.x)
	if q.y > s.y * 0.97: q *= s.y * 0.97 / q.y
	c.draw_texture_rect_region(t, r, Rect2(Vector2((s.x - q.x) / 2.0, s.y * 0.03), q), tint)
