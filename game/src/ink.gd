class_name Ink
extends CompositorEffect
## The finished picture: soft shade in the hollows, sun shafts through the trees, the ink line where the depth breaks, a little warmth, paper grain. Three compute shaders (shaders/ink_*.glsl).

var sun := Vector3.ZERO       ## where the sun is on the screen, and how strong his shafts are
var sun_col := Vector3.ONE
var night := 0.0
var near := 0.12
var far := 2600.0
var foc := 1.66
var ink := 1.0
var fog := 0.0                 ## how thick the air is: a line drowns in it with its thing
var soft := 1.0
var ring := Vector4.ZERO     ## the bright ring of a parry: where on the screen, how far out, how broad: no line is drawn over it (src/edge.gd)
var veils: Array[Vector4] = [Vector4.ZERO, Vector4.ZERO, Vector4.ZERO]      ## clouds of dust before things: where on the screen, how broad, how far off; the lines of what stands behind one sink in it (src/dust.gd)
var veiled := Vector3.ZERO     ## how thick each of them is
var noise: Texture2D
var rd: RenderingDevice
var pipes := {}
var point: RID
var linear: RID
var wrap: RID

func _init() -> void:
	effect_callback_type = EFFECT_CALLBACK_TYPE_POST_TRANSPARENT
	access_resolved_color = true
	access_resolved_depth = true
	needs_normal_roughness = true
	rd = RenderingServer.get_rendering_device()
	if not rd: return
	for n in ["a", "r", "m"]:
		var src := RDShaderSource.new()
		src.source_compute = FileAccess.get_file_as_string("res://shaders/ink_%s.glsl" % n).replace("#[compute]", "")
		var sp := rd.shader_compile_spirv_from_source(src)
		if sp.compile_error_compute: push_error(sp.compile_error_compute)
		var s := rd.shader_create_from_spirv(sp)
		pipes[n] = [s, rd.compute_pipeline_create(s)]
	point = _sampler(RenderingDevice.SAMPLER_FILTER_NEAREST, RenderingDevice.SAMPLER_REPEAT_MODE_CLAMP_TO_EDGE)
	linear = _sampler(RenderingDevice.SAMPLER_FILTER_LINEAR, RenderingDevice.SAMPLER_REPEAT_MODE_CLAMP_TO_EDGE)
	wrap = _sampler(RenderingDevice.SAMPLER_FILTER_LINEAR, RenderingDevice.SAMPLER_REPEAT_MODE_REPEAT)

func _sampler(f: int, r: int) -> RID:
	var s := RDSamplerState.new()
	s.min_filter = f
	s.mag_filter = f
	s.repeat_u = r
	s.repeat_v = r
	return rd.sampler_create(s)

func _tex(i: int, s: RID, t: RID) -> RDUniform:
	var u := RDUniform.new()
	u.uniform_type = RenderingDevice.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE
	u.binding = i
	u.add_id(s)
	u.add_id(t)
	return u

func _img(i: int, t: RID) -> RDUniform:
	var u := RDUniform.new()
	u.uniform_type = RenderingDevice.UNIFORM_TYPE_IMAGE
	u.binding = i
	u.add_id(t)
	return u

func _run(n: String, uniforms: Array, push: PackedFloat32Array, w: int, h: int) -> void:
	var b := push.to_byte_array()
	var l := rd.compute_list_begin()
	rd.compute_list_bind_compute_pipeline(l, pipes[n][1])
	rd.compute_list_bind_uniform_set(l, UniformSetCacheRD.get_cache(pipes[n][0], 0, uniforms), 0)
	rd.compute_list_set_push_constant(l, b, b.size())
	rd.compute_list_dispatch(l, (w + 7) / 8, (h + 7) / 8, 1)
	rd.compute_list_end()

func _render_callback(_type: int, data: RenderData) -> void:
	var bufs := data.get_render_scene_buffers() as RenderSceneBuffersRD
	if not bufs or pipes.is_empty() or not noise: return
	var sz := bufs.get_internal_size()
	if sz.x < 8: return
	var h := Vector2i((sz.x + 1) / 2, (sz.y + 1) / 2)
	var q := Vector2i((h.x + 1) / 2, (h.y + 1) / 2)
	var use := RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT | RenderingDevice.TEXTURE_USAGE_STORAGE_BIT
	var ta := bufs.create_texture("ink", "a", RenderingDevice.DATA_FORMAT_R16G16B16A16_SFLOAT, use, RenderingDevice.TEXTURE_SAMPLES_1, h, 1, 1, true, false)
	var tr := bufs.create_texture("ink", "r", RenderingDevice.DATA_FORMAT_R16G16B16A16_SFLOAT, use, RenderingDevice.TEXTURE_SAMPLES_1, q, 1, 1, true, false)
	var col := bufs.get_color_layer(0, false)
	var dep := bufs.get_depth_layer(0, false)
	var nr := bufs.get_texture("forward_clustered", "normal_roughness")
	var asp := float(sz.x) / sz.y
	_run("a", [_tex(0, point, dep), _img(1, ta)], PackedFloat32Array([h.x, h.y, near, far, sun.x, sun.y, sun.z, 0.0, asp, foc / 2.0, 0.0, 0.0]), h.x, h.y)
	_run("r", [_tex(0, linear, ta), _img(1, tr)], PackedFloat32Array([q.x, q.y, near, far, sun.x, sun.y, sun.z, 0.0, asp, foc, 0.0, 0.0]), q.x, q.y)
	_run("m", [_img(0, col), _tex(1, point, dep), _tex(2, point, nr), _tex(3, linear, ta), _tex(4, linear, tr), _tex(5, wrap, RenderingServer.texture_get_rd_texture(noise.get_rid()))],
		PackedFloat32Array([sz.x, sz.y, near, far, sun_col.x, sun_col.y, sun_col.z, fog, maxf(1.0, sz.y / 900.0), night + (2.0 if Sky3.under else 0.0), ink, soft, ring.x, ring.y, ring.z, ring.w,
			veils[0].x, veils[0].y, veils[0].z, veils[0].w, veils[1].x, veils[1].y, veils[1].z, veils[1].w, veils[2].x, veils[2].y, veils[2].z, veils[2].w, veiled.x, veiled.y, veiled.z, 0.0]), sz.x, sz.y)
