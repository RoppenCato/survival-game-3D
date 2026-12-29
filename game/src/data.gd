class_name Data
## What the exporter took out of the browser version (tools/export): squeezed files in data/, read once at the start.

const DIR := "res://data/"

## What is a water's own (Waters.OWN: its lands, things, houses, people) is read from where Waters.path says; the rest is the same for all of them.
static func _at(name: String) -> String: return Waters.path(name) if Waters.is_own(name) else DIR + name

static func json(name: String) -> Variant:
	return JSON.parse_string(FileAccess.get_file_as_string(_at(name)))

## A squeezed file. Its last four bytes say how large it is within.
static func bytes(name: String) -> PackedByteArray: return unpack(_at(name))

static func unpack(path: String) -> PackedByteArray:
	var b := FileAccess.get_file_as_bytes(path + ".gz")
	return b.decompress(b.decode_u32(b.size() - 4), FileAccess.COMPRESSION_GZIP) if b.size() > 18 else PackedByteArray()

static func info(name: String) -> Dictionary:
	return JSON.parse_string(bytes(name).get_string_from_utf8())

static func picture(name: String, w: int, h: int, format: Image.Format, mip := true) -> ImageTexture:
	var im := Image.create_from_data(w, h, false, format, bytes(name))
	if mip:
		im.generate_mipmaps()
	return ImageTexture.create_from_image(im)

## The painted sheets of detail, one over the other.
static func sheets(name: String, n: int, layers: int) -> Texture2DArray:
	var b := bytes(name)
	var size := n * n * 4
	var ims: Array[Image] = []
	for i in layers:
		var im := Image.create_from_data(n, n, false, Image.FORMAT_RGBA8, b.slice(i * size, (i + 1) * size))
		im.generate_mipmaps()
		ims.append(im)
	var t := Texture2DArray.new()
	t.create_from_images(ims)
	return t

const COLOUR := Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT

## One shape out of a file of raw numbers: s tells where its points, normals, colours and corners lie.
static func shape(b: PackedByteArray, s: Dictionary) -> ArrayMesh:
	var n := int(s.nv)
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = b.slice(int(s.p), int(s.p) + n * 12).to_vector3_array()
	a[Mesh.ARRAY_NORMAL] = b.slice(int(s.n), int(s.n) + n * 12).to_vector3_array()
	a[Mesh.ARRAY_CUSTOM0] = b.slice(int(s.c), int(s.c) + n * 4)
	a[Mesh.ARRAY_INDEX] = b.slice(int(s.i), int(s.i) + int(s.ni) * 4).to_int32_array()
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, COLOUR)
	return m

## A shader put together from one file and what is switched on in it.
static var _shaders := {}
static func shader(file: String, modes: String, defines: Array, more := "") -> ShaderMaterial:
	var code := "shader_type spatial;\nrender_mode ambient_light_disabled, specular_disabled%s;\n" % (", " + modes if modes else "") + more
	for d in defines:
		code += "#define " + d + "\n"
	code += "#include \"res://shaders/%s.gdshaderinc\"\n" % file
	if not _shaders.has(code):
		var s := Shader.new()
		s.code = code
		_shaders[code] = s
	var m := ShaderMaterial.new()
	m.shader = _shaders[code]
	return m

## Where everything is in the water that stands (tools/export/home.js, tools/world/; docs/building-in-godot.md, "The data of home water"; docs/state/waters.md).
static var _home := {}
static func home() -> Dictionary:
	if _home.is_empty(): _home = info("home.json")
	return _home

## Another water is to stand: what was read of the last one is let go.
static func forget() -> void: _home = {}

## The rules of the pieces he builds with, which are the same in every water: pieces, piece_vars, piece_list, bones (tools/world/make.py takes them out of home water's file).
static var _rules := {}
static func rules() -> Dictionary:
	if _rules.is_empty(): _rules = info("rules.json")
	return _rules

static var _items := {}
static func items() -> Dictionary:
	if _items.is_empty():
		_items = info("home/items.json")
		Arms.lay_over(_items)
		Keels.lay_over(_items)
	return _items

## A shape out of game/shapes, loaded when first asked for: lod 0 near, 1 further off, "far" for a tree far away.
static var _shapes := {}
static var _list := {}
static func shapes() -> Dictionary:
	if _list.is_empty(): _list = json("home/shapes.json")
	return _list

static func mesh(name: String, lod: Variant = 0) -> ArrayMesh:
	var k := "%s.%s" % [name, lod]
	if not _shapes.has(k):
		var f := "res://shapes/%s.res" % k
		if not ResourceLoader.exists(f): f = "res://shapes/%s.0.res" % name
		_shapes[k] = load(f) if ResourceLoader.exists(f) else null
	return _shapes[k]
