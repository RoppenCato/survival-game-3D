extends Node3D
## Sets the piece up: the starter island as the exporter took it out of the browser version, the hero on the wreck's shore, one swordsman in the wood.
## For pictures and tests: Godot ... --path game -- shot=C:/x.png at=x,z yaw=1 pitch=.15 dist=5.6 clock=11 (see src/shot.gd)

var info: Dictionary
var args := {}
var sky := Sky3.new()
var things := Things.new()
var sea := Sea.new()
var ink: Ink
var cam := Camera3D.new()
var keep := []
var free_eye := false

func _ready() -> void:
	var t0 := Time.get_ticks_msec()
	for a in OS.get_cmdline_user_args():
		var i := a.find("=")
		args[a.substr(0, i) if i > 0 else a] = a.substr(i + 1) if i > 0 else "1"
	info = Data.info("info.json")
	var noise := Data.picture("tex_noise.bin", 256, 256, Image.FORMAT_RGBA8)
	var sheets := Data.sheets("tex_sheets.bin", 1024, 7)
	keep = [noise, sheets]
	RenderingServer.global_shader_parameter_set("uN", noise)
	RenderingServer.global_shader_parameter_set("uSh", sheets)
	Land.start(info, self)
	add_child(sky)
	sky.start(info)
	add_child(things)
	things.start(info)
	var small := Small.new()
	add_child(small)
	small.start()
	add_child(sea)
	sea.start()
	sky.sea_mat = sea.material_override
	ink = Ink.new()
	ink.noise = noise
	var comp := Compositor.new()
	comp.compositor_effects = [ink]
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color.BLACK
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var we := WorldEnvironment.new()
	we.environment = env
	we.compositor = comp
	add_child(we)
	cam.fov = 62.0
	cam.near = 0.12
	cam.far = 2600.0
	add_child(cam)
	cam.make_current()
	print("ready in ", Time.get_ticks_msec() - t0, " ms")
	var shot: Node = load("res://src/shot.gd").new()
	shot.main = self
	add_child(shot)

func light_up() -> void:
	RenderingServer.global_shader_parameter_set("uEye", cam.global_position)
	var d: Vector3 = cam.global_basis.inverse() * (sky.now.sunDir as Vector3)
	var f := 1.0 / tan(deg_to_rad(cam.fov) / 2.0)
	var sz := get_viewport().get_visible_rect().size
	var z := maxf(1e-3, -d.z)
	ink.sun = Vector3(d.x / z * f / (sz.x / sz.y) * 0.5 + 0.5, 0.5 - d.y / z * f * 0.5, sky.now.rays * minf(1.0, (-d.z - 0.05) * 2.2) if d.z < -0.05 else 0.0)
	ink.sun_col = sky.now.sunCol
	ink.night = sky.now.night
	ink.foc = f

func _process(dt: float) -> void:
	sky.tick(dt)
	Sea.time = sky.time
	light_up()
