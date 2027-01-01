class_name Main
extends Node3D
## Sets the game up, turns the keys and the mouse into what his hands do, and calls every part in its turn once a frame (`step`).
## For pictures and tests: Godot ... --path game -- shot=C:/x.png at=x,z yaw=1 pitch=.15 dist=5.6 clock=11 (see src/shot.gd)

const KEYS := {KEY_W: "w", KEY_UP: "w", KEY_S: "s", KEY_DOWN: "s", KEY_A: "a", KEY_LEFT: "a", KEY_D: "d", KEY_RIGHT: "d", KEY_SHIFT: "shift"}

var came_in := 0                 ## how many ms it took until the world stood
static var pending := {}  ## the game to go on with after the world is set up anew: {slot, name, chapter}, or {slot, save, from, way}: out of another water (crossing.gd)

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
var bits := Bits.new()
var edge := Edge.new()
var view := View.new()
var hud: Hud:             ## the interface makes it
	get: return UI.it.hud if UI.it else null
var snd := Snd.new()
var by_hand := false      ## a test moves time itself
var hands := Hands.new()
var smith := Smith.new()  ## Arnor
var butcher: Butcher = null      ## and the butcher at his home
var wake := Vector3.ZERO  ## where he first wakes, by the wreck
var gale := 0.0           ## the storm of the rite, 0 to 1
var clock := 0.0          ## seconds since the world was set up
var _again := 0.0

func _ready() -> void:
	it = self
	Fight.table()
	var t0 := Time.get_ticks_msec()
	for a in OS.get_cmdline_user_args():
		var i := a.find("=")
		args[a.substr(0, i) if i > 0 else a] = a.substr(i + 1) if i > 0 else "1"
	# the window is made so that a test does not take the keyboard from what else is going on (project.godot, no_focus); played, it does
	if not args.has("quiet"):
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, false)
		DisplayServer.window_move_to_foreground()
	Grounds.kind = pending.get("ground", args.get("ground", ""))
	_choose()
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
	Grounds.dress()
	add_child(houses)
	houses.start()
	var small := Small.new()
	add_child(small)
	small.start()
	add_child(sea)
	sea.start()
	sky.sea_mat = sea.material_override
	Deep.start()
	Ice.start()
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
	cam.fov = View.WIDE
	cam.near = 0.12
	cam.far = 2600.0
	add_child(cam)
	cam.make_current()
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	snd.mute = args.has("mute") or args.has("shot") or args.has("looks") or args.has("play") or args.has("bot") and not args.has("film")      # film=1: the sound goes into the film (--write-movie --audio-driver Dummy) and to nobody's ears
	add_child(snd)
	add_child(bits)
	bits.start(things)
	add_child(edge)
	edge.start()
	Build.start(self)
	var woke: Array = Data.home().lands[0].wake      # by the wreck: x, z and which way he faces
	add_child(hero)
	hero.start(things, Vector3(woke[0], 0, woke[1]))
	hero.yaw = woke[2]
	things.ask(hero.p.x, hero.p.z)
	view.cam = cam
	view.yaw = hero.yaw
	wake = hero.p
	Beasts.start()
	Fight.start()
	var glass := CanvasLayer.new()
	add_child(glass)
	_parts(glass)
	Report.start()
	if args.has("full"): DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	came_in = Time.get_ticks_msec() - t0
	print("ready in ", came_in, " ms")
	var shot: Node = load("res://src/shot.gd").new()
	shot.main = self
	add_child(shot)
	if args.has("bot"):
		var play_: GDScript = load("res://tests/%s.gd" % args.bot)
		if play_ and play_.can_instantiate(): add_child(play_.new())
		else:      # one that does not parse would leave the game standing until its time was up
			print("!! tests/%s.gd cannot be read\nBOT: 1 faults, never begun" % args.bot)
			get_tree().quit(1)

## Before anything of the world is made: whose game it is, and in which water he stands.
func _choose() -> void:
	Play.keep = not (args.has("quiet") or args.has("bot"))   # a run by script (tools/run.sh) never reads or writes the player's own saves
	if pending.has("arena") or Grounds.kind: Play.keep = false      # before any saved game is read
	if args.has("chapter") and pending.is_empty() and not Play.keep: pending = {"slot": 0, "name": "Bjarke", "chapter": int(args.chapter)}      # tools/run.sh chapter=2 ...
	var w: String = args.get("water", Waters.HOME)
	var world_ := str(args.get("world", ""))      # tools/run.sh world=7: home water made out of that number
	if pending.has("arena") or pending.has("chapter") or Grounds.kind:
		w = Grounds.water()
		world_ = pending.get("world", world_)
	elif not args.has("arena"):
		var launch := pending.is_empty()      # just started: the start screen is what he sees
		Play.slot = pending.get("slot", _last_slot())
		if not pending.has("save") and (Play.keep or Play.trial):
			var d = Play.read(Play.slot)
			if d and Worlds.there(str(d.get("world", ""))):
				if Play.keep: Play.keep_copy(Play.slot)
				pending.save = d      # never another world under his feet than the one he left
		if pending.has("save"):
			w = pending.save.get("water", Waters.HOME)
			world_ = str(pending.save.get("world", ""))
		if launch and pending: pending.launch = true
	Waters.stand(w, world_)
	Crossing.start()

func light_up() -> void:
	Fig.look_from(cam.global_transform, cam.fov)
	RenderingServer.global_shader_parameter_set("uEye", cam.global_position)
	if is_instance_valid(Small.it): Small.it.look(cam.global_position)
	var d: Vector3 = cam.global_basis.inverse() * (sky.now.sunDir as Vector3)
	var f := 1.0 / tan(deg_to_rad(cam.fov) / 2.0)
	var sz := get_viewport().get_visible_rect().size
	var z := maxf(1e-3, -d.z)
	ink.sun = Vector3(d.x / z * f / (sz.x / sz.y) * 0.5 + 0.5, 0.5 - d.y / z * f * 0.5, sky.now.rays * minf(1.0, (-d.z - 0.05) * 2.2) if d.z < -0.05 else 0.0)
	ink.sun_col = sky.now.sunCol
	ink.night = sky.now.night
	ink.fog = 0.050 * sky.now.mist_.x + 3.2 * maxf(0.0, sky.now.fogD - 0.0024)
	ink.foc = f
	Dust.veil(ink, cam)

func _parts(glass: CanvasLayer) -> void:
	Play.start()
	Heights.start()
	Gather.start(self)
	Builder.start(self)
	var from := pending
	pending = {}
	Arena.here = false
	if from.has("chapter"):
		Play.slot = from.slot
		Play.S.name = from.name
		if from.chapter == 1: Play.chapter_one()
		if from.chapter == 2: Starts.chapter_two()
	elif from.has("save"): Play.take_over(from.save)
	Play.S.water = Waters.now
	Play.S.world = Waters.world
	if Waters.at_home():
		add_child(smith)
		smith.start()
		butcher = Butcher.new()
		add_child(butcher)
		butcher.start()
	else:
		smith.free()
		smith = null
	for part in [Village, AslaksYard, Gudrun, Gamli, Folk, Boat, Ship, Fish, Cave, Paint]: part.start()
	Rite.start()
	Ch1.start(self)
	Runes.start()
	Sights.start()
	Supper.start()
	Lying.start()
	Keeps.start()
	Crafts.start()
	Rest.start()
	Ears.start()
	Frost.start()
	Cap.start()
	Glow.start()
	Cold.start()
	Raid.start()
	RaidSite.start()
	RaidSite.raise_walls()
	Hird.start()
	UI.start(glass)
	if Pace.on(): Pace.start()
	if args.has("arena"):
		Arena.from_args(args)
		return
	if Grounds.on():
		Grounds.begin()
		return
	if from.has("arena"):
		Play.S.day.t = 11.0
		Arena.start()
		UI.open("arena")
		return
	Wayside.start()      # after all else that sets things down, and before the beasts look for room
	Beasts.settle()
	Play.settle()
	if from.get("chapter") == 2: Starts.home()
	if from.has("way"): Crossing.arrive(from)
	if from and not from.has("launch") or args.has("bot"): set_out(from.has("chapter"))
	elif Play.keep and not args.has("go"): UI.open("title")

## The start screen is gone and the game is his. The first time he comes to himself by the wreck, slowly, and is told three keys and no more.
func set_out(new := false) -> void:
	UI.shut(true)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if Play.keep else Input.MOUSE_MODE_VISIBLE
	if Play.S.seen.has("woke"):
		if new: Play.later(3.0, func(): UI.keys([["E", "use, take, talk"], ["Tab", "bag"], ["M", "map"], ["L", "book"], ["H", "a hint for the quest"]], 14.0))      # begun at a later chapter: nobody has told him these
		return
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
		if d and d.get("when", 0.0) > when and Worlds.there(str(d.get("world", ""))):
			when = d.when
			best = n
	return best

## What stands in the three places: null, or {slot, name, day, chapter, when, played}.
func saves() -> Array:
	return [1, 2, 3].map(func(n):
		var d = Play.read(n)
		return null if d == null else {"slot": n, "name": d.name, "day": int(d.day.n), "chapter": 2 if d.get("c1", {}).get("sailed") else 1 if d.q in ["east", "done"] else 0, "when": d.when, "world": str(d.get("world", "")), "lost": not Worlds.there(str(d.get("world", ""))), "played": d.played})

func load_game(n: int) -> void:
	pending = {"slot": n}
	get_tree().reload_current_scene()

## In the world of the game he had last, unless he asks for another (Robin, 2027-01-01: "I think we should keep this world ... New worlds should be a choice").
func new_game(n: int, name_: String, chapter := 0, world_ := Worlds.ALWAYS) -> void:
	Play.forget(n)
	pending = {"slot": n, "name": name_, "chapter": chapter, "world": world_}
	get_tree().reload_current_scene()

## A world of its own for the arena; nothing of it is saved.
func arena() -> void:
	pending = {"arena": true}
	get_tree().reload_current_scene()

## A ground of its own to try something out on (grounds.gd): "build".
func ground(which: String) -> void:
	pending = {"ground": which}
	get_tree().reload_current_scene()

# ---- what the parts ask of it ----

## A panel, the board of pieces or a fade is over the picture: he stands idle.
func busy() -> bool:
	return UI.is_open() != "" or Builder.board_open() or UI.fading != null or view.shows != null

## The bag stands open and he goes about all the same (Robin, 2026-12-28); his hands are busy with it.
func roams() -> bool:
	return UI.is_open() == "bag" and UI.fading == null and view.shows == null and not Builder.board_open()

func nearer(yes: bool) -> void:
	view.want = clampf(view.want * (0.88 if yes else 1.13), 1.2, 17.0)

func building(on: bool, kind := "") -> void:
	if on != hands.build or on and kind: Builder.open(on, kind)

## The storm of the rite, from 0 to 1.
func storm(k: float) -> void:
	gale = k

## Open ground: no wall within an arm's length, and nothing solid.
func clear(x: float, z: float) -> bool:
	for q in Things.near(x, z):
		if Vector2(q[0] - x, q[1] - z).length() < q[2] + 0.4: return false
	for w in Things.walls_near(x, z):     # where he falls may be far from where he wakes
		var a := Vector2(w[0], w[1])
		var d := Vector2(w[2], w[3]) - a
		var u := clampf((Vector2(x, z) - a).dot(d) / maxf(0.01, d.length_squared()), 0.0, 1.0)
		if Vector2(x, z).distance_to(a + d * u) < w[4] + 0.4: return false
	return true

# ---- the keys and the mouse ----

## Nothing is saved from the start screen: the world behind it is the last game's, or nobody's.
func _save_and_go() -> void:
	if UI.is_open() != "title": Play.save()
	Grounds.over()

func _notification(w: int) -> void:
	if w == NOTIFICATION_WM_CLOSE_REQUEST and it == self: _save_and_go()      # the window's cross, Alt and F4
	if w != NOTIFICATION_APPLICATION_FOCUS_OUT or it != self or not Play.keep: return
	hands.drop()
	Fight.let_go()
	if UI.is_open() == "" and not Builder.board_open(): UI.open("menu")

func _unhandled_input(e: InputEvent) -> void:
	Report.key(e)
	if e is InputEventMouseMotion and not busy():
		view.look(UI.aimed(e.screen_relative))
	elif e is InputEventMouseButton: _button(e)
	elif e is InputEventKey: _pressed(e)

func _button(e: InputEventMouseButton) -> void:
	if Rite.key(e): return
	if busy():
		if not e.pressed: Fight.let_go()     # let go while the picture is dark is let go
		return
	if hands.build and Builder.input(e): return
	match e.button_index:
		MOUSE_BUTTON_LEFT:
			hands.lmb = e.pressed
			Fight.press(e.pressed)
		MOUSE_BUTTON_RIGHT:
			hands.rmb = e.pressed
			Fight.guard(e.pressed)
		MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN:
			var up := e.button_index == MOUSE_BUTTON_WHEEL_UP
			if hud.hint and hud.hint.has("rows"):      # what stands in the prompt by a bed; a notch comes pressed and let go, and is one step
				if e.pressed: Rest.turn(-1 if up else 1)
			else: nearer(up)

const PANEL_KEYS := {"bag": [KEY_TAB, KEY_E], "map": [KEY_M, KEY_E], "book": [KEY_L, KEY_E], "shop": [KEY_E, KEY_TAB], "store": [KEY_E, KEY_TAB], "ship": [KEY_E, KEY_TAB]}
const OPENS := {KEY_TAB: "bag", KEY_M: "map", KEY_L: "book"}

func _pressed(e: InputEventKey) -> void:
	var c := e.physical_keycode
	if c == KEY_N and e.pressed:      # whatever is open, and over a picture that is held
		if not e.echo: Report.turn()
		return
	if Rite.key(e): return
	if KEYS.has(c):
		hands.k[KEYS[c]] = 1.0 if e.pressed and (not busy() or roams()) else 0.0
		if e.pressed and KEYS[c] in ["w", "s"]:
			hands.auto = false
			if not e.echo and not busy() and Play.S.aboard == 3: Ship.trim(1 if KEYS[c] == "w" else -1)
		return
	if c == KEY_E:
		hands.use = e.pressed and not busy()
		if not e.pressed and _held_on: _let_go_of_e()
	if c == KEY_SPACE: hands.held = e.pressed and (not busy() or roams())
	if not e.pressed or e.echo: return
	match c:
		KEY_F11:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
			return
		KEY_F3:
			hud.fps = not hud.fps
			return
		KEY_F8:
			_save_and_go()
			get_tree().quit()
			return
	var panel := UI.is_open()
	if panel == "title": return
	if panel:
		if c in [KEY_ENTER, KEY_KP_ENTER] and panel == "arena": UI.it.panels.arena.go_at_it()
		elif c in [KEY_ENTER, KEY_KP_ENTER, KEY_F] and panel == "yard": UI.it.panels.yard.go_at_it()
		elif c == KEY_TAB and panel == "bag" and UI.it.panels.bag.alone: UI.it.panels.bag.all_of_it()
		elif panel == "runes" and c in [KEY_ESCAPE, KEY_E, KEY_TAB]: UI.it.panels.runes.back()      # one line and one if: an if inside it takes the elifs below for its own
		elif c == KEY_ESCAPE or c in PANEL_KEYS.get(panel, []): UI.shut()
		elif c == KEY_B and panel in ["bag", "map", "book"]:      # straight to the building
			UI.shut()
			_to_build()
		elif OPENS.has(c) and not panel in ["menu", "end", "arena", "yard", "raid"]: UI.open(OPENS[c])
		elif roams():
			match c:
				KEY_SPACE: hands.jump = true
				KEY_X: hands.walk_on = not hands.walk_on
				KEY_C: hands.sneak_on = not hands.sneak_on
		return
	if UI.fading != null: return
	if hands.build and Builder.input(e): return
	_deed(c)

## A key of his own: what he does with it.
func _deed(c: int) -> void:
	match c:
		KEY_ESCAPE:
			UI.open("arena" if Arena.here and not args.has("arena") else Grounds.part.BOARD if Grounds.on() else "menu")
		KEY_SPACE:
			hands.jump = true
		KEY_X:
			hands.walk_on = not hands.walk_on
		KEY_C: hands.sneak_on = not hands.sneak_on
	if hero.down: return
	if OPENS.has(c):
		UI.open(OPENS[c])
		return
	match c:
		KEY_E: use()
		KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6:
			if not UiRaidHud.pick(c - KEY_1): Play.use(c - KEY_1)
		KEY_G: UiRaidHud.turn()
		KEY_7: UiRaidHud.pick(6)
		KEY_Q: Fight.dash()
		KEY_ENTER: Arena.again()
		KEY_H: _hint()
		KEY_R: _put_away()
		KEY_V: Play.next_arrows()
		KEY_T: _torch()
		KEY_B: _to_build()

func _to_build() -> void:
	if not Cave.inside() and (Play.at("house") >= 0 or Grounds.gratis()) and not hero.down and not hero.get("fixed") and not hero.get("heavy"): building(true)

## E: what the prompt says. Held, he goes on gathering as he walks (Robin, 2026-12-28: instant).
func use() -> void:
	var a = Play.what()
	if a == null: return
	if a.has("hold") and hands.use:      # two things in one key: held it is the other
		_held_on = a
		holds = 0.0
	else: a.go.call()

var _held_on := {}
var holds := 0.0      ## how far a held E has come, 0 to 1, for the ring round it (Hud._prompt)
func _let_go_of_e() -> void:
	var a := _held_on
	_held_on = {}
	holds = 0.0
	if not busy(): a.go.call()

func _holding(dt: float) -> void:
	if _held_on.is_empty(): return
	if busy(): _held_on = {}
	holds = 0.0 if _held_on.is_empty() else holds + dt / Butchery.HOLD
	if holds < 1.0: return
	var a := _held_on
	_held_on = {}
	holds = 0.0
	a.hold.call()

## H: a hint for the quest he tracked last, or the story's, said once in the picture; it stays in the log.
func _hint() -> void:
	var id := Quests.followed()
	var h: String = Quests.hint(id) if id else ""
	if h: UI.note(h)
	elif id: UI.note("No more hints. The log keeps them")

func _put_away() -> void:
	Play.S.away = not Play.S.away
	Fight.let_go()
	Snd.say("draw", 0.35)
	Play.wear()
	UI.dirty()

func _torch() -> void:
	if BeltLamp.pressed(): return
	if Play.S.torch_on: Play.S.torch_on = false
	elif Play.count("torch"):
		var k = Play.hand_kind_of(Play.in_hand())
		if k in ["bow", "rod"] or k in Arms.TWO:      # it takes both his hands: away with it, or the torch would burn where nobody sees it
			Play.S.away = true
			Fight.let_go()
		Play.S.torch_on = true
	else: UI.note("No torch")
	Play.wear()

# ---- each frame ----

func _process(dt: float) -> void:
	if Pace.on(): Pace.tick(dt)
	if by_hand: return
	Rite.owed += maxf(0.0, dt - 0.05)
	step(minf(dt, 0.05))

func step(real: float) -> void:
	clock += real
	_frame(real)
	Land.tick(real, cam.global_position.x, cam.global_position.z)
	things.tick(cam.global_position)
	Report.tick(real)

func _frame(real: float) -> void:
	var still: bool = UI.is_open() in ["menu", "title", "arena", "yard", "raid"]
	var dt := 0.0 if still else Fight.flow(real)   # a blow that lands holds the breath an instant
	if busy() and not roams(): hands.drop()
	_hour(real)
	Fight.tick(dt, real)
	Boat.tick(dt)
	Ch1.tick(dt)
	Ch2.tick(dt)
	Keeps.tick(dt)
	Crafts.tick(dt)
	Rest.tick(dt)
	Rite.tick(dt)
	Runes.tick(dt)
	Supper.tick(dt)
	Lying.tick(dt)
	Ears.tick(dt)
	Cave.tick(dt)
	Ship.tick(dt)
	Fish.tick(dt)
	hero.tick(dt)
	Deep.tick(dt)
	Fight.after(dt, real)
	if not free_eye:
		view.tick(real, hero, Fight.near)
		RenderingServer.global_shader_parameter_set("uHero", hero.p)
	if hands.build and (hero.fixed != null or hero.heavy or Cave.inside()): building(false)     # aboard, abed, under the ground or with a beast on his back
	if hands.build and not Builder.board_open(): Builder.aim(real)
	Paint.tick(real)
	Build.tick(real, hero.p.x, hero.p.y, hero.p.z)
	Lights.tick(real)
	Cap.tick(dt)
	Cold.tick(real)
	Heights.tick(dt)
	Sights.tick(dt)
	HisWall.tick(real)
	if smith: smith.tick(real)
	if butcher: butcher.tick(real)
	Village.tick(real, hero.p.x, hero.p.z)
	AslaksYard.tick(real)
	Folk.tick(dt, hero)
	Wayside.tick(dt, hero)
	Gamli.tick(dt)
	Gudrun.tick(dt)
	Pets.tick(dt, hero)
	Beasts.tick(dt)
	Arena.tick(dt)
	Grounds.tick(dt)
	RaidSite.tick(dt)
	Hird.tick(dt)
	Gather.tick(dt)
	bits.tick(real, hero.p)
	Glow.tick(real)
	Brush.tick(dt, hero.p)
	if not still:
		_gather_on(real)
		_holding(real)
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
