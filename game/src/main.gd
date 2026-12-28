class_name Main
extends Node3D
## Sets the game up, turns the keys and the mouse into what his hands do, and calls every part in its turn once a frame (`step`).
## For pictures and tests: Godot ... --path game -- shot=C:/x.png at=x,z yaw=1 pitch=.15 dist=5.6 clock=11 (see src/shot.gd)

const TRIAL := true       ## the trial piece's own hero, foe and trees, until Keith's and Ross's have landed
const KEYS := {KEY_W: "w", KEY_UP: "w", KEY_S: "s", KEY_DOWN: "s", KEY_A: "a", KEY_LEFT: "a", KEY_D: "d", KEY_RIGHT: "d", KEY_SHIFT: "shift"}

static var pending := {}  ## the game to go on with after the world is set up anew: {slot, name, chapter}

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
var hands := Hands.new()
var smith: Variant = null ## Arnor
var wake := Vector3.ZERO  ## where he first wakes, by the wreck
var gale := 0.0           ## the storm of the rite, 0 to 1
var clock := 0.0          ## seconds since the world was set up
var _again := 0.0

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
	snd.mute = args.has("mute") or args.has("shot") or args.has("looks") or args.has("play") or args.has("bot")
	add_child(snd)
	add_child(bits)
	bits.start(things)
	add_child(edge)
	edge.start()
	add_child(trees)
	trees.start(info, things)
	Build.start(self)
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
	wake = hero.p
	_parts(glass)
	if args.has("full"): DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	print("ready in ", Time.get_ticks_msec() - t0, " ms")
	var shot: Node = load("res://src/shot.gd").new()
	shot.main = self
	add_child(shot)
	if args.has("bot"): add_child(load("res://tests/%s.gd" % args.bot).new())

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

func _parts(glass: CanvasLayer) -> void:
	Play.start()
	Play.keep = not (args.has("play") or args.has("shot") or args.has("looks") or args.has("bot"))
	Gather.start(self)
	Builder.start(self)
	var from := pending
	pending = {}
	if from.has("chapter"):
		Play.slot = from.slot
		Play.S.name = from.name
		if from.chapter == 1: Play.chapter_one()
	else:
		Play.slot = from.get("slot", _last_slot())
		var d = Play.read(Play.slot) if Play.keep else null
		if d: Play.take_over(d)
	Ch1.start(self)
	Play.settle()
	UI.start(glass)
	if TRIAL: return
	if from or args.has("bot"): set_out()
	elif Play.keep and not args.has("go"): UI.open("title")

## The start screen is gone and the game is his. The first time he comes to himself by the wreck, slowly, and is told three keys and no more.
func set_out() -> void:
	UI.shut(true)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if Play.keep else Input.MOUSE_MODE_VISIBLE
	if Play.S.seen.has("woke"): return
	Play.S.seen.woke = 1
	view.yaw = hero.yaw
	view.pitch = 0.20
	Play.wake_at(hero.p.x, hero.p.z, null, true)
	Play.later(4.2, func(): UI.keys([["W A S D", "run"], ["Mouse", "look"], ["E", "pick up and use"]], 11.0))
	Quests.wait(5.2)

# ---- games: three to go on with ----

func _last_slot() -> int:
	var best := 1
	var when := 0.0
	for n in [1, 2, 3]:
		var d = Play.read(n)
		if d and d.get("when", 0.0) > when:
			when = d.when
			best = n
	return best

## What stands in the three places: null, or {slot, name, day, chapter, when, played}.
func saves() -> Array:
	return [1, 2, 3].map(func(n):
		var d = Play.read(n)
		return null if d == null else {"slot": n, "name": d.name, "day": int(d.day.n), "chapter": 1 if d.q in ["east", "done"] else 0, "when": d.when, "played": d.played})

func load_game(n: int) -> void:
	pending = {"slot": n}
	get_tree().reload_current_scene()

func new_game(n: int, name_: String, chapter := 0) -> void:
	Play.forget(n)
	pending = {"slot": n, "name": name_, "chapter": chapter}
	get_tree().reload_current_scene()

# ---- what the parts ask of it ----

## A panel, the board of pieces or a fade is over the picture: he stands idle.
func busy() -> bool:
	return UI.is_open() != "" or Builder.board_open() or UI.fading != null

func building(on: bool, kind := "") -> void:
	if on != hands.build or on and kind: Builder.open(on, kind)

## The storm of the rite, from 0 to 1.
func storm(k: float) -> void:
	gale = k

## Open ground: no wall within an arm's length, and nothing solid.
func clear(x: float, z: float) -> bool:
	for q in Things.near(x, z):
		if Vector2(q[0] - x, q[1] - z).length() < q[2] + 0.4: return false
	for w in Things.walls:
		var a := Vector2(w[0], w[1])
		var d := Vector2(w[2], w[3]) - a
		var u := clampf((Vector2(x, z) - a).dot(d) / maxf(0.01, d.length_squared()), 0.0, 1.0)
		if Vector2(x, z).distance_to(a + d * u) < w[4] + 0.4: return false
	return true

# ---- the keys and the mouse ----

func begin(on: bool) -> void:
	hud.paused = not on
	if on: hud.first = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if on else Input.MOUSE_MODE_VISIBLE
	if not on:
		hands.drop()
		hero.lmb = false
		hero.rmb = false

func _notification(w: int) -> void:
	if w == NOTIFICATION_APPLICATION_FOCUS_OUT and it == self and hud and not hud.first and not args.has("play") and not args.has("bot"): begin(false)

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and not hud.paused and not busy():
		view.look(e.screen_relative)
	elif e is InputEventMouseButton: _button(e)
	elif e is InputEventKey: _pressed(e)

func _button(e: InputEventMouseButton) -> void:
	if hud.paused:
		if e.pressed and e.button_index == MOUSE_BUTTON_LEFT: begin(true)
		return
	if busy(): return
	if hands.build and Builder.input(e): return
	match e.button_index:
		MOUSE_BUTTON_LEFT:
			hands.lmb = e.pressed
			if TRIAL: hero.press(e.pressed)
			else: Fight.press(e.pressed)
		MOUSE_BUTTON_RIGHT:
			hands.rmb = e.pressed
			if TRIAL: hero.guard(e.pressed)
			else: Fight.guard(e.pressed)
		MOUSE_BUTTON_WHEEL_UP: view.want = clampf(view.want * 0.88, 1.2, 17.0)
		MOUSE_BUTTON_WHEEL_DOWN: view.want = clampf(view.want * 1.13, 1.2, 17.0)

const PANEL_KEYS := {"bag": [KEY_TAB, KEY_E], "map": [KEY_M], "book": [KEY_L], "shop": [KEY_E, KEY_TAB]}
const OPENS := {KEY_TAB: "bag", KEY_M: "map", KEY_L: "book"}

func _pressed(e: InputEventKey) -> void:
	var c := e.physical_keycode
	if KEYS.has(c):
		hands.k[KEYS[c]] = 1.0 if e.pressed and not busy() else 0.0
		if e.pressed and KEYS[c] in ["w", "s"]: hands.auto = false
		return
	if c == KEY_E: hands.use = e.pressed and not busy()
	if not e.pressed or e.echo: return
	match c:
		KEY_F11:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
			return
		KEY_F3:
			hud.fps = not hud.fps
			return
		KEY_F8:
			Play.save()
			get_tree().quit()
			return
	var panel := UI.is_open()
	if panel == "title": return
	if panel:
		if c == KEY_ESCAPE or c in PANEL_KEYS.get(panel, []): UI.shut()
		elif OPENS.has(c) and panel != "menu": UI.open(OPENS[c])
		return
	if UI.fading != null: return
	if hands.build and Builder.input(e): return
	_deed(c)

## A key of his own: what he does with it.
func _deed(c: int) -> void:
	match c:
		KEY_ESCAPE:
			if TRIAL: begin(false)
			else: UI.open("menu")
		KEY_SPACE:
			hands.jump = true
			hero.want_jump = 0.12
		KEY_X:
			hands.walk_on = not hands.walk_on
			hero.walk_on = hands.walk_on
		KEY_C: hands.sneak_on = not hands.sneak_on
	if hero.down: return
	if OPENS.has(c):
		UI.open(OPENS[c])
		return
	match c:
		KEY_E: use()
		KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6:
			if TRIAL: hero.take(["sword", "axe", "fist"][mini(2, c - KEY_1)])
			else: Play.use(c - KEY_1)
		KEY_Q:
			if TRIAL: hero.dodge()
			else: Fight.dash()
		KEY_H: Quests.hint(Quests.followed())
		KEY_R: _put_away()
		KEY_T: _torch()
		KEY_B:
			if not Cave.inside() and Play.at("house") >= 0 and not hero.get("fixed") and not hero.get("heavy"): building(true)

## E: what the prompt says. Held, he goes on gathering as he walks (Robin, 2026-12-28: instant).
func use() -> void:
	var a = Play.what()
	if a: a.go.call()

func _put_away() -> void:
	if TRIAL:
		hero.rise()
		return
	Play.S.away = not Play.S.away
	Fight.let_go()
	Snd.say("draw", 0.35)
	Play.wear()
	UI.dirty()

func _torch() -> void:
	if Play.S.torch_on: Play.S.torch_on = false
	elif Play.count("torch"):
		Play.S.torch_on = true
		if Play.S.gear.get("shield"): UI.note("Both hands are full")
	else: UI.note("No torch")
	Play.wear()

# ---- each frame ----

func _process(dt: float) -> void:
	if not by_hand: step(minf(dt, 0.05))

func step(real: float) -> void:
	clock += real
	if TRIAL: _trial(real)
	else: _frame(real)
	things.tick(cam.global_position)

func _frame(real: float) -> void:
	var still: bool = UI.is_open() in ["menu", "title"]
	var dt := 0.0 if still else real * 0.03 if Fight.pause and Fight.pause > 0.0 else real   # a blow that lands holds the breath an instant
	if busy(): hands.drop()
	_hour(real)
	Fight.tick(dt, real)
	Boat.tick(dt)
	Ch1.tick(dt)
	Cave.tick(dt)
	Ship.tick(dt)
	Fish.tick(dt)
	hero.tick(dt)
	Fight.after(dt, real)
	if not free_eye:
		view.tick(real, hero, null)
		RenderingServer.global_shader_parameter_set("uHero", hero.p)
	if hands.build and not Builder.board_open(): Builder.aim(real)
	Paint.tick(real)
	Build.tick(real, hero.p.x, hero.p.y, hero.p.z)
	Lights.tick(real)
	if smith: smith.tick(real)
	Village.tick(real, hero.p.x, hero.p.z)
	Folk.tick(dt, hero)
	Beasts.tick(dt, hero)
	Gather.tick(dt)
	bits.tick(real, hero.p)
	Brush.tick(dt, hero.p)
	if not still:
		_gather_on(real)
		Play.tick(dt)
		Quests.tick(real)
	UI.tick(real)
	snd.tick(Land.coast(hero.p.x, hero.p.z), 0.5 + 0.5 * sin(sky.time * 1.366), sky.now.night)
	light_up()

## E held: one thing after another comes along, ten a second at most, and only what is gathered by hand.
func _gather_on(dt: float) -> void:
	_again -= dt
	if not hands.use or busy() or _again > 0.0: return
	var a = Play.what()
	if a and a.has("g"):
		_again = 0.10
		a.go.call()

func _hour(real: float) -> void:
	sky.hour = Play.S.day.t
	sky.tick(real)
	Sea.time = sky.time

## The trial piece as it was, one swordsman in the wood.
func _trial(real: float) -> void:
	sky.tick(real)
	Sea.time = sky.time
	var dt := real
	if hero.pause > 0.0:
		hero.pause -= real
		dt *= 0.03
	hero.tick(dt)
	for f in foes: f.tick(dt)
	trees.tick(dt)
	Build.tick(dt, hero.p.x, hero.p.y, hero.p.z)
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
	light_up()
