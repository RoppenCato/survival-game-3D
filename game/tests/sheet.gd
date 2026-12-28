class_name Sheet
extends Bot
## For looking at figures along time in the game itself: steps of a 60th, the eye where it is wanted, and sheets of pictures, the middle of each.
## A script of its own beside this one extends it and has play():   sh tools/run.sh bot=hero_moves out=C:/folder [only=name,name]

const S := 1.0 / 60.0

var eye: Variant = null          ## null: the game's own; else [how far round him, how far off, how high]
var mark: Callable = func(): return [Vector3(main.hero.p.x, main.hero.drawn, main.hero.p.z), main.hero.yaw]   ## what it looks at: [place, yaw]
var cell := 400
var lens := 62.0

## A flat floor of its own high in the air, where nothing is in the way: gives back its height. The hero sits at its edge.
func stage(at: Vector3, r := 14.0) -> float:
	var m := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = r
	c.bottom_radius = r
	c.height = 0.2
	c.radial_segments = 64
	m.mesh = c
	var g := StandardMaterial3D.new()
	g.albedo_color = Color("b9a077")
	m.material_override = g
	m.position = at - Vector3(0, 0.1, 0)
	main.add_child(m)
	return at.y

func on(name_: String) -> bool:
	return not main.args.has("only") or name_ in str(main.args.only).split(",")

func ticks(n: int) -> void:
	for i in n:
		main.step(S)
		secs_played += S

func _aim() -> void:
	main.free_eye = eye != null
	if eye == null: return
	var m: Array = mark.call()
	var a: float = m[1] + eye[0]
	main.cam.fov = lens
	main.cam.look_at_from_position(m[0] + Vector3(sin(a) * eye[1], eye[2], cos(a) * eye[1]), m[0] + Vector3(0, eye[3] if eye.size() > 3 else 0.95, 0))
	Fig.look_from(main.cam.global_transform)
	RenderingServer.global_shader_parameter_set("uHero", main.hero.p)

func picture() -> Image:
	_aim()
	for i in 2: await RenderingServer.frame_post_draw
	return get_viewport().get_texture().get_image()

## n pictures, `gap` sixtieths apart.
func strip(name_: String, n: int, gap: int, across := 5) -> void:
	var sheet: Image
	for i in n:
		_aim()
		ticks(gap)
		var m := await picture()
		var s := mini(m.get_height(), m.get_width())
		m = m.get_region(Rect2i((m.get_width() - s) / 2, 0, s, s))
		m.resize(cell, cell, Image.INTERPOLATE_LANCZOS)
		if sheet == null: sheet = Image.create_empty(cell * mini(n, across), cell * ceili(n / float(across)), false, m.get_format())
		sheet.blit_rect(m, Rect2i(0, 0, cell, cell), Vector2i(i % across * cell, i / across * cell))
	sheet.save_png("%s/%s.png" % [out, name_])

## The same with the whole picture, one under another: for a row of people. each: called before every sixtieth.
func rows(name_: String, n: int, gap: int, each := Callable()) -> void:
	var sheet: Image
	for i in n:
		for j in gap:
			if each.is_valid(): each.call(S)
			ticks(1)
		var m := await picture()
		if sheet == null: sheet = Image.create_empty(m.get_width(), m.get_height() * n, false, m.get_format())
		sheet.blit_rect(m, Rect2i(0, 0, m.get_width(), m.get_height()), Vector2i(0, m.get_height() * i))
	sheet.save_png("%s/%s.png" % [out, name_])

func snap(name_: String) -> void:
	(await picture()).save_png("%s/%s.png" % [out, name_])

func hold(k: String, v := 1.0) -> void: main.hands.k[k] = v

func set_at(x: float, z: float, yaw: float) -> void:
	main.hero.place(Vector3(x, main.hero.floor_at(x, z), z), yaw)
	main.view.yaw = yaw
	main.view.y = NAN
	ticks(30)
