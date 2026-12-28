class_name Main
extends Node3D
## Sets the piece up: the starter island as the exporter took it out of the browser version, the hero on the wreck's shore, one swordsman in the wood.
## For pictures and tests: Godot ... --path game -- shot=C:/x.png at=x,z yaw=1 pitch=.15 dist=5.6 clock=11 (see src/shot.gd)

static var it: Main
var info: Dictionary
var args := {}
var sky := Sky3.new()
var things := Things.new()
var houses := Houses.new()
var sea := Sea.new()
var ink: Ink
var cam := Camera3D.new()
var keep := []
var free_eye := false
var hero := Hero.new()
var foes: Array[Foe] = []
var trees := Trees.new()
var bits := Bits.new()
var edge := Edge.new()
var view := View.new()
var hud := Hud.new()
var snd := Snd.new()
var by_hand := false      ## a test moves time itself

func _ready() -> void:
	it = self
	var t0 := Time.get_ticks_msec()
	for a in OS.get_cmdline_user_args():
		var i := a.find("=")
		args[a.substr(0, i) if i > 0 else a] = a.substr(i + 1) if i > 0 else "1"
	# the window is made so that a test does not take the keyboard from what else is going on (project.godot, no_focus); played, it does
	if not args.has("quiet"):
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, false)
		DisplayServer.window_move_to_foreground()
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
	things.start()
	add_child(houses)
	houses.start()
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
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	snd.mute = args.has("mute") or args.has("shot") or args.has("looks") or args.has("play")
	add_child(snd)
	add_child(bits)
	bits.start(things)
	add_child(edge)
	edge.start()
	add_child(trees)
	trees.start(info, things)
	var figs := Data.info("figs.json")
	add_child(hero)
	hero.start(things, Vector3(figs.start[0], 0, figs.start[2]))
	hero.trees = trees
	hero.view = view
	trees.him = hero
	things.ask(hero.p.x, hero.p.z)
	view.cam = cam
	view.yaw = hero.yaw
	var man := Foe.new()
	add_child(man)
	man.start(things, hero, _clearing())
	foes.append(man)
	hero.foes = foes
	trees.foes = foes
	hud.him = hero
	hud.foes = foes
	hud.trees = trees
	hud.cam = cam
	var glass := CanvasLayer.new()
	add_child(glass)
	glass.add_child(hud)
	if args.has("full"): DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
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

## Open ground in the wood, some thirty metres in from the wreck, where the man walks about.
func _clearing() -> Vector3:
	var best := Vector3(55, 0, 0)
	var m := -1e9
	for i in 4000:
		var x := 40.0 + (i % 80) * 0.5
		var z := -22.0 + (i / 80) * 0.9
		var d := Vector2(x - hero.p.x, z - hero.p.z).length()
		if d < 27.0 or d > 38.0 or Land.coast(x, z) < 8.0: continue
		var gap := 6.0
		for q in Things.near(x, z): gap = minf(gap, Vector2(q[0] - x, q[1] - z).length() - q[2])
		var steep := 1.0 - Land.normal(x, z).y
		var k := gap - steep * 20.0 - absf(d - 32.0) * 0.1
		if k > m:
			m = k
			best = Vector3(x, 0, z)
	return best

func begin(on: bool) -> void:
	hud.paused = not on
	if on: hud.first = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if on else Input.MOUSE_MODE_VISIBLE
	if not on:
		hero.lmb = false
		hero.rmb = false

func _notification(w: int) -> void:
	if w == NOTIFICATION_APPLICATION_FOCUS_OUT and not hud.first and not args.has("play"): begin(false)

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and not hud.paused:
		view.look(e.screen_relative)
	elif e is InputEventMouseButton:
		if hud.paused:
			if e.pressed and e.button_index == MOUSE_BUTTON_LEFT: begin(true)
			return
		match e.button_index:
			MOUSE_BUTTON_LEFT: hero.press(e.pressed)
			MOUSE_BUTTON_RIGHT: hero.guard(e.pressed)
			MOUSE_BUTTON_WHEEL_UP: view.want = clampf(view.want * 0.88, 1.2, 17.0)
			MOUSE_BUTTON_WHEEL_DOWN: view.want = clampf(view.want * 1.13, 1.2, 17.0)
	elif e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_ESCAPE: begin(false)
			KEY_F11: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
			KEY_F3: hud.fps = not hud.fps
			KEY_F8: get_tree().quit()
			KEY_M:
				snd.loud = 0.0 if snd.loud > 0.0 else 0.8
			KEY_SPACE: hero.want_jump = 0.12
			KEY_Q: hero.dodge()
			KEY_X: hero.walk_on = not hero.walk_on
			KEY_R: hero.rise()
			KEY_1: hero.take("sword")
			KEY_2: hero.take("axe")
			KEY_3: hero.take("fist")

func _process(dt: float) -> void:
	if not by_hand: step(minf(dt, 0.05))

func step(real: float) -> void:
	sky.tick(real)
	Sea.time = sky.time
	var dt := real
	if hero.pause > 0.0:   # a blow that lands holds the breath an instant
		hero.pause -= real
		dt *= 0.03
	if hud.paused and hud.first: dt = real
	hero.tick(dt)
	for f in foes: f.tick(dt)
	trees.tick(dt)
	bits.tick(dt, hero.p)
	Brush.tick(dt, hero.p)
	var m: MeshInstance3D = hero.held.get("R")
	var o: Variant = null
	var far := 0.0
	if m:
		far = m.mesh.get_aabb().end.y
		var T: float = hero.one.dur * hero.one.hit if hero.one.has("blow") else 0.0
		if hero.one.has("blow") and hero.one.name != "chop" and hero.one.t > T - 0.085 and hero.one.t < T + 0.10: o = hero.one
	hero.fig.sk.force_update_transform()
	edge.tick(dt, real, o, hero.fig.grip.R, far * 0.42, far * 1.02)
	var foe: Foe = null
	for f in foes:
		if f.awake() and f.d < 12.0: foe = f
	if not free_eye:
		view.tick(real, hero, foe)
		RenderingServer.global_shader_parameter_set("uHero", hero.p)
	snd.tick(Land.coast(hero.p.x, hero.p.z), 0.5 + 0.5 * sin(sky.time * 1.366), sky.now.night)
	things.tick(cam.global_position)
	light_up()
