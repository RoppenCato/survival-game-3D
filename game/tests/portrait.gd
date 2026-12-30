extends Bot
## Himself on the board of what he wears is always the same plain likeness of him, whatever he is about out there and whatever the light (Robin, 2026-12-30):
##   GODOT="--fixed-fps 60" W=3440 H=1440 sh tools/run.sh bot=portrait out=C:/folder [pic=1] [only=stands,rows,swims,sits,wolf,torch,blow,down,night,storm,snow,cave,wears,turns]
## Each opens Tab in the midst of it and looks at the bones, at what hangs on him and at the picture itself.

const PARTS := ["stands", "rows", "swims", "sits", "wolf", "torch", "blow", "down", "night", "storm", "snow", "cave", "wears", "turns"]
const BONES := ["Head", "Hips", "LeftFoot", "RightFoot", "LeftHand", "RightHand", "Spine2"]
var ref := {}
var ref_light := []
var home := Vector3.ZERO

func man() -> UiFigure: return UI.it.panels.bag.man

func play() -> void:
	main.sky.pace = 0.0
	Sky3.to(11.0)
	Sky3.set_kind("clear")
	home = h().p
	Play.S.gear = {"tunic": "tunic", "trousers": "trousers", "shoes": "shoes", "shield": "shield"}
	Play.S.slots[0] = {"it": "woodSword", "n": 1}
	Play.S.slots[1] = {"it": "stoneAxe", "n": 1}
	Play.S.slots[2] = {"it": "torch", "n": 1}
	Play.S.hand = 0
	Play.wear()
	await secs(0.3)
	await first()
	await looks("stands")
	for q: String in main.args.get("only", ",".join(PARTS)).split(","): if q != "stands": await call("_" + q)

## Tab in the midst of it: he stands there as he stood at first, in the same light.
func looks(what: String, same := true) -> void:
	UI.open("bag")
	await secs(0.35)
	var p: UiBag = UI.it.panels.bag
	if p.page != "Gear":
		p.turn_to("Gear")
		await secs(0.2)
	want(UI.is_open() == "bag" and p.man.visible, "%s: his board is open" % what)
	var P := man().plain
	var now := {}
	for b: String in BONES: now[b] = P.fig.bone(b).origin
	await _drawn()
	var img := man().view.get_texture().get_image()
	var light := _light_of(img)
	if ref.is_empty():
		ref = now
		ref_light = light
	var off := 0.0
	for b: String in BONES: off = maxf(off, (now[b] - ref[b]).length())
	want(now.Head.y > 1.5 and absf(now.LeftFoot.y - now.RightFoot.y) < 0.05 and now.LeftFoot.y < 0.2, "%s: he stands on both his feet, his head at %.2f m" % [what, now.Head.y])
	want(off < 0.08, "%s: as he always stands there, no bone more than %.1f cm from it" % [what, off * 100.0])
	want(not P.in_hand.has("R") and not P.in_hand.has("L") and P.flame == null and not P.torch_on, "%s: nothing in his hands: %s" % [what, P.in_hand])
	if same:
		var d := 0.0
		for i in 4: d = maxf(d, absf(light[i] - ref_light[i]))
		want(d < 0.012, "%s: in the same light, %.4f from it: %.3f %.3f %.3f, and he fills %.3f of the picture" % [what, d, light[0], light[1], light[2], light[3]])
	if out and main.args.has("pic"):
		img.save_png(out + "/man_%s.png" % what)
		await pic("tab_" + what)
	UI.shut()
	await secs(0.2)

func _drawn() -> void:
	for i in 2: await get_tree().process_frame
	await RenderingServer.frame_post_draw

## The first time the board opens he is there in the first picture of it, and it does not halt the game.
func first() -> void:
	for i in 30: await get_tree().process_frame
	var usual := 0
	for i in 20:
		var t := Time.get_ticks_usec()
		await get_tree().process_frame
		usual = maxi(usual, Time.get_ticks_usec() - t)
	var l := []
	var t0 := Time.get_ticks_usec()
	UI.open("bag")
	l.append((Time.get_ticks_usec() - t0) / 1000.0)
	for i in 4:
		t0 = Time.get_ticks_usec()
		await RenderingServer.frame_post_draw
		l.append((Time.get_ticks_usec() - t0) / 1000.0)
		if i == 0:
			var q := _light_of(man().view.get_texture().get_image())
			want(q[3] > 0.15 and q[3] < 0.35, "in the very first picture of the board he stands there: he fills %.3f of it, %.2f %.2f %.2f" % [q[3], q[0], q[1], q[2]])
	say("opened the first time: %.1f ms by itself, then pictures of %s ms (before it %.1f at the most)" % [l[0], l.slice(1).map(func(q: float) -> float: return snappedf(q, 0.1)), usual / 1000.0])
	UI.shut()
	await secs(0.2)

## The mean colour of him, and how much of the picture he fills.
func _light_of(img: Image) -> Array:
	var c := Vector3.ZERO
	var n := 0
	var all := 0
	for y in range(0, img.get_height(), 3): for x in range(0, img.get_width(), 3):
		var q := img.get_pixel(x, y)
		all += 1
		if q.a < 0.5: continue
		n += 1
		c += Vector3(q.r, q.g, q.b)
	c /= maxf(1.0, n)
	return [c.x, c.y, c.z, float(n) / all]

func _back() -> void:
	h().fixed = null
	h().one = {}
	h().down = false
	h().place(home, 1.0)
	await secs(0.4)

func _rows() -> void:
	Play.S.q = "done"
	Boat.start_over()
	var b := Boat.at()
	h().place(Vector3(b.x + 1.0, 0, b.z + 1.0), 0.0)
	await secs(0.2)
	Boat.board()
	await secs(1.2)
	main.hands.k.w = 1.0
	await secs(2.0)
	want(h().fixed != null and h().fixed.clip == "row", "he rows")
	await looks("rows")
	main.hands.k.w = 0.0
	Play.S.aboard = 0
	await _back()

func _swims() -> void:
	var a: Array = [-60.0, 0.0]
	for r in range(20, 200, 4):      # the nearest deep water
		var hit := false
		for i in 24:
			var x := home.x + cos(i * TAU / 24.0) * r
			var z := home.z + sin(i * TAU / 24.0) * r
			if Land.height(x, z) < -2.5:
				a = [x, z]
				hit = true
				break
		if hit: break
	h().p = Vector3(a[0], -0.6, a[1])
	main.hands.k.w = 1.0
	await until(func() -> bool: return h().swim, 4.0)
	await secs(1.0)
	want(h().swim, "he swims")
	await looks("swims")
	main.hands.k.w = 0.0
	await _back()

func _sits() -> void:
	h().fixed = {"x": h().p.x, "y": h().p.y, "z": h().p.z, "yaw": 0.0, "clip": "sit", "rate": 0.5, "k": 9.0}
	await secs(0.8)
	await looks("sits")
	await _back()

func _wolf() -> void:
	var b: Foe = Arena.put("wolf", h().p.x, h().p.z - 2.0)
	b.hp = 0.0
	b.alive = false
	b.st = "dead"
	b.one = {"n": "death", "t": 0.0, "d": 0.75}
	b.d = 2.0
	b._fall(h().p, 1.0)
	await secs(1.0)
	Fight._load = b
	b.held = true
	Borne.take(b)
	Fight._burden(true)
	Play.wear()
	await secs(0.6)
	want(Fight.carrying() == b, "a wolf on his shoulders")
	await looks("wolf")
	Fight.set_down()
	await secs(0.3)
	Beasts.spent(b)
	await _back()

func _torch() -> void:
	Sky3.to(23.5)
	Play.S.torch_on = true
	Play.wear()
	await secs(0.6)
	want(h().torch_on, "a torch burns in his hand, at night")
	await looks("torch")
	Play.S.torch_on = false
	Play.wear()
	Sky3.to(11.0)

func _blow() -> void:
	Fight.press(true)
	await secs(0.05)
	Fight.press(false)
	await secs(0.1)
	main.hands.jump = true
	await secs(0.12)
	await looks("blow")
	await _back()

func _down() -> void:
	h().down = true
	h().one = {"name": "death", "t": 0.0, "dur": 1.2, "from": 0.0, "to": 1.0, "hit": 0.5, "k": 20.0, "stay": true, "root": true}
	await secs(1.0)
	await looks("down")
	await _back()

func _night() -> void:
	Sky3.to(0.5)
	await secs(0.4)
	await looks("night")
	Sky3.to(11.0)

func _storm() -> void:
	Sky3.set_kind("storm")
	await secs(1.5)
	await looks("storm")
	Sky3.set_kind("clear")

func _snow() -> void:
	Sky3.set_season("winter", true)
	Sky3.set_kind("snow")
	await secs(1.5)
	await looks("snow")
	Sky3.set_season("summer", true)
	Sky3.set_kind("clear")

func _cave() -> void:
	var o: Dictionary = Cave.MOUTH.out
	await tp(o.x, o.z)
	await until(func() -> bool: return Cave._res != null, 6.0)
	Cave.enter()
	await secs(0.5)
	var q := Cave.hogni()
	h().p = Vector3(q.x + 1.0, Cave.height(q.x + 1.0, q.z), q.z)
	await secs(3.0)      # the dark on the way in has lifted
	want(Cave.inside(), "in the cave")
	await looks("cave")
	Cave.leave()
	await secs(3.0)
	await _back()

## What he puts on, dyes and hangs on himself is seen on him at once.
func _wears() -> void:
	var sets := {"wolf": {"tunic": "wolfTunic", "trousers": "trousers", "shoes": "shoes", "hood": "wolfHood", "cloak": "wolfCloak", "shield": "shield", "quiver": "quiver"}, "rags": {},
		"mail": {"tunic": "mailShirt", "trousers": "trousers", "shoes": "shoes", "cloak": "woolCloak", "shield": "shield"}}
	for k: String in sets:
		Play.S.gear = sets[k]
		if k == "mail": Play.S.slots[0] = {"it": "ironSword", "n": 1}
		Play.wear()
		await secs(0.2)
		await looks("wears_" + k, false)
		var P := man().plain
		var seen := func(f: Fig) -> Array: return f.parts.keys().filter(func(n: String) -> bool: return f.parts[n].visible and not n in ["armL", "armR", "looseL", "looseR", "fistL", "fistR", "loop", "baldric"])
		want(P.wear == h().wear and seen.call(P.fig) == seen.call(h().fig), "%s: the same clothes on both: %s" % [k, seen.call(P.fig)])
		var bare := []
		for n in P.find_children("*", "GeometryInstance3D", true, false): if n.visible and n.material_override and not n.material_override.has_meta("plain"): bare.append(n.name)
		want(bare.is_empty(), "%s: all of it in his own light: %s" % [k, bare])

## Held and drawn aside he turns with the pointer, on the spot, the light still from the upper left.
func _turns() -> void:
	Play.S.gear = {"tunic": "wolfTunic", "trousers": "trousers", "shoes": "shoes", "cloak": "wolfCloak", "shield": "shield", "quiver": "quiver"}
	Play.wear()
	UI.open("bag")
	await secs(0.4)
	var m := man()
	var at: Vector2 = m.get_global_rect().get_center()
	var was := m.turn
	for i in 13:
		var e: InputEventMouse = InputEventMouseMotion.new() if i % 12 else InputEventMouseButton.new()
		e.position = at + Vector2(i * 14.0, 0)
		e.global_position = e.position
		if e is InputEventMouseButton:
			e.button_index = MOUSE_BUTTON_LEFT
			e.pressed = i == 0
		else: e.relative = Vector2(14, 0)
		get_viewport().push_input(e, true)
		await secs(0.02)
	await secs(1.2)
	want(absf(m.turn - was) > 1.2, "drawn aside he turns: %.2f" % (m.turn - was))
	await _drawn()
	var L := _light_of(m.view.get_texture().get_image())
	want(L[0] > 0.25 and L[3] > 0.12, "and is as well lit from there: %.3f %.3f %.3f" % [L[0], L[1], L[2]])
	if out and main.args.has("pic"): await pic("tab_turned")
	UI.shut()
