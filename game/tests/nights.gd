extends Bot
## How dark the nights are (Robin, 2026-12-28: "It needs to be darker at night, to encourage using light sources"): pictures of the same places in the dark, by torch and by fire, and how bright the ground is there by how far off it lies,
## from 0 to 100 as the screen shows it. The old night was 24 near him and 25 at 10 to 18 m, against 33 at noon. What it may be stands in play().
##   W=1720 H=720 T=90 sh tools/run.sh bot=nights out=C:/folder [only=meadow,torch,...] [hud=1] [nights=0.2]

const MEADOW := [-152.0, -56.0, 0.0]
const SCENES := {
	"noon": {"at": MEADOW, "hour": 12.0}, "meadow": {"at": MEADOW}, "new": {"at": MEADOW, "day": 5}, "overcast": {"at": MEADOW, "kind": "overcast"}, "storm": {"at": MEADOW, "kind": "storm"}, "winter": {"at": MEADOW, "season": "winter"},
	"shore": {"shore": true}, "wood": {"at": [62.0, 4.0, -1.4]}, "torch": {"at": [62.0, 4.0, -1.4], "torch": true},
	"wolf": {"at": MEADOW, "foe": "wolf", "torch": true}, "man": {"at": MEADOW, "foe": "sword", "torch": true}, "dark_wolf": {"at": MEADOW, "foe": "wolf", "day": 5},
	"fire": {"fire": true}, "village": {"village": true}, "windows": {"at": [382.0, 58.0, 0.1]}, "yard": {"at": [476.0, 113.0, 0.75]}, "hall": {"hall": true}, "bag": {"at": MEADOW, "bag": true, "day": 5}}
const RINGS := ["to 3 m", "3 to 6", "6 to 10", "10 to 18", "18 to 40", "further"]

var ground := {}      ## scene: how bright the ground is in each ring
var skies := {}
var seen := {}        ## scene: how far the foe at 6 m stands out from what is behind it

func play() -> void:
	Play.chapter_one()
	if main.args.has("nights"): UI.choices.nights = float(main.args.nights)      # not saved: a run by script never writes the settings
	var only: String = main.args.get("only", "")
	for k: String in SCENES:
		if only and not k in only.split(","): continue
		await _scene(k, SCENES[k])
	if only: return
	var G := ground
	want(G.meadow[1] < G.noon[1] * 0.55, "a clear night with a full moon is hardly half as light as noon (%.0f and %.0f)" % [G.meadow[1], G.noon[1]])
	want(G.new[3] < G.new[1] * 0.85 and G.new[1] > 5.0, "with no moon he sees the ground before him, and little of what is further off (%.0f and %.0f)" % [G.new[1], G.new[3]])
	want(G.storm[1] < G.new[1] and G.storm[1] > 3.5, "a storm is darker still, and not black (%.0f)" % G.storm[1])
	want(G.overcast[1] < G.meadow[1], "clouds make it darker (%.0f)" % G.overcast[1])
	want(G.winter[1] > G.meadow[1] * 1.2 and G.winter[1] < 30.0, "snow makes it lighter (%.0f)" % G.winter[1])
	want(skies.meadow > G.meadow[4], "the sky is lighter than the land under it (%.0f and %.0f)" % [skies.meadow, G.meadow[4]])
	want(G.torch[1] > G.wood[1] * 2.0 and G.torch[2] > G.wood[2] * 1.7, "a torch is worth it: %.0f at 3 to 6 m where it was %.0f, %.0f at 6 to 10 where it was %.0f" % [G.torch[1], G.wood[1], G.torch[2], G.wood[2]])
	for k in ["wolf", "man"]: want(seen[k] > 5.0, "the %s six metres off stands out by the torch (%.1f)" % [k, seen[k]])
	await _evening()

## From before sunset until the night is there: no step in it, and never lighter again.
func _evening() -> void:
	Sky3.set_season("summer", true)
	Sky3.set_kind("clear")
	await tp(MEADOW[0], MEADOW[1], MEADOW[0], MEADOW[1] + 9.0)
	var row := ""
	var was := -1.0
	var leap := 0.0
	var back := 0.0
	var least := 100.0
	var i := 0
	while i <= 30:
		var t := 20.0 + i * 0.1
		Sky3.to(t, 1)
		main.step(0.001)
		_ground("dusk", await _picture())
		var l: float = ground.dusk[1]
		if was >= 0.0:
			leap = maxf(leap, absf(l - was))
			if t > 20.95: least = minf(least, l)
			back = maxf(back, l - least)
		was = l
		if i % 3 == 0: row += "%.1f: %.0f  " % [t, l]
		i += 1
	say("the evening, the ground at 3 to 6 m by the hour: " + row)
	want(leap < 3.0, "it goes dark softly (%.1f in six minutes of the clock at the most)" % leap)
	want(back < 3.0, "and is not light again when the moon takes over (%.1f)" % back)

func _picture() -> Image:
	for i in 3: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	return get_viewport().get_texture().get_image()

func _scene(name_: String, o: Dictionary) -> void:
	Sky3.set_season(o.get("season", "summer"), true)
	Sky3.set_kind(o.get("kind", "clear"))
	Play.S.day = {"n": o.get("day", 1), "t": o.get("hour", 23.7)}
	Sky3.to(Play.S.day.t, Play.S.day.n)
	for b: Foe in Beasts.list.duplicate(): Beasts.gone(b)
	var at: Array = o.get("at", [0.0, 0.0, 0.0])
	if o.has("fire"):
		var f: Dictionary = Things.fire
		at = [f.x + 9.0, f.z + 11.0, atan2(-9.0, -11.0)]
	elif o.has("village"):
		var v: Dictionary = Data.home().v_places[0]
		at = [v.x + 16.0, v.z + 16.0, atan2(-1.0, -1.0)]
	elif o.has("hall"):
		var f: Dictionary = Village.fires.filter(func(q: Dictionary) -> bool: return not q.get("big") and q.size > 0.5)[0]
		at = [f.x + 1.6, f.z + 2.2, atan2(-1.6, -2.2)]
	elif o.has("shore"):
		var z := 0.0
		while Land.coast(-100.0 - z, 0.0) > 6.0: z += 1.0
		at = [-100.0 - z, 0.0, -PI / 2.0]
	Play.S.torch_on = false
	Play.wear()
	await tp(at[0], at[1], at[0] + sin(at[2]) * 9.0, at[1] + cos(at[2]) * 9.0)
	main.view.pitch = 0.16
	if o.has("torch"):
		Play.give("torch", 1, true)
		Play.S.torch_on = true
		Play.wear()
	await secs(3.0)
	for b: Foe in Beasts.list.duplicate(): Beasts.gone(b)
	UI.it.hud.visible = main.args.has("hud") or o.has("bag")
	if o.has("bag"):
		UI.open("bag")
		await secs(1.5)
	Play.S.hp = 100.0
	Sky3.to(o.get("hour", 23.7), o.get("day", 1))
	if o.has("foe"):
		var f := Beasts.make(o.foe, h().p.x + sin(at[2] - 0.12) * 6.0, h().p.z + cos(at[2] - 0.12) * 6.0)
		f.yaw = at[2] + PI
		for i in 6: main.step(1.0 / 60.0)
		var with := await _picture()
		if out: with.save_png("%s/%s.png" % [out, name_])
		f.visible = false
		_foe(name_, f, with, await _picture())
		_ground(name_, with)
		Beasts.gone(f)
	else:
		main.step(0.001)
		var m := await _picture()
		if out: m.save_png("%s/%s.png" % [out, name_])
		_ground(name_, m)
	if o.has("bag"): UI.shut(true)
	var t := ""
	for i in 6: t += "%s %.0f, " % [RINGS[i], ground[name_][i]]
	say("%-10s the ground %s the sky %.0f%s" % [name_, t, skies[name_], ", the foe stands out by %.1f" % seen[name_] if seen.has(name_) else ""])

static func _light(c: Color) -> float: return (c.r * 0.30 + c.g * 0.59 + c.b * 0.11) * 100.0

## How much the picture changes where the foe stands when it is taken away.
func _foe(name_: String, f: Foe, a: Image, b: Image) -> void:
	var k := a.get_width() / get_viewport().get_visible_rect().size.x
	var foot: Vector2 = main.cam.unproject_position(f.p) * k
	var top: Vector2 = main.cam.unproject_position(f.p + Vector3(0, f.K.tall, 0)) * k
	var tall := foot.y - top.y
	var sum := 0.0
	var n := 0
	for y in range(int(top.y), int(foot.y)):
		for x in range(int(foot.x - tall * 0.5), int(foot.x + tall * 0.5)):
			if x < 0 or y < 0 or x >= a.get_width() or y >= a.get_height(): continue
			var p := a.get_pixel(x, y)
			var q := b.get_pixel(x, y)
			var d := maxf(absf(p.r - q.r), maxf(absf(p.g - q.g), absf(p.b - q.b))) * 100.0
			if d < 1.5: continue      # it is not there
			sum += d
			n += 1
	seen[name_] = sum / maxf(1.0, n) if n > 30 else 0.0

func _ground(name_: String, m: Image) -> void:
	var cam: Camera3D = main.cam
	var him: Vector3 = h().p
	var k := get_viewport().get_visible_rect().size.x / m.get_width()
	var sum := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
	var n := [0, 0, 0, 0, 0, 0]
	var sky := 0.0
	var ns := 0
	for y in range(0, m.get_height(), 6):
		for x in range(m.get_width() / 5, m.get_width() * 4 / 5, 6):
			if absf(float(x) / m.get_width() - 0.5) < 0.05: continue      # himself
			var ray := cam.project_ray_normal(Vector2(x, y) * k)
			if ray.y > 0.22:
				sky += _light(m.get_pixel(x, y))
				ns += 1
			if ray.y > -0.01: continue
			var g := cam.global_position + ray * ((him.y - cam.global_position.y) / ray.y)
			var d := Vector2(g.x - him.x, g.z - him.z).length()
			var i := 0 if d < 3.0 else 1 if d < 6.0 else 2 if d < 10.0 else 3 if d < 18.0 else 4 if d < 40.0 else 5
			sum[i] += _light(m.get_pixel(x, y))
			n[i] += 1
	ground[name_] = range(6).map(func(i: int) -> float: return sum[i] / maxf(1.0, n[i]))
	skies[name_] = sky / maxf(1.0, ns)
