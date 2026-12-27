class_name Data
## What the exporter took out of the browser version (tools/export): squeezed files in data/, read once at the start.

const DIR := "res://data/"
static var _index: Dictionary = {}

static func json(name: String) -> Variant:
	return JSON.parse_string(FileAccess.get_file_as_string(DIR + name))

static func bytes(name: String) -> PackedByteArray:
	if _index.is_empty():
		_index = json("index.json")
	return FileAccess.get_file_as_bytes(DIR + name + ".gz").decompress(int(_index[name]), FileAccess.COMPRESSION_GZIP)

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
static func shader(file: String, modes: String, defines: Array) -> ShaderMaterial:
	var code := "shader_type spatial;\nrender_mode ambient_light_disabled, specular_disabled%s;\n" % (", " + modes if modes else "")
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
