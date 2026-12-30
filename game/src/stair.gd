class_name Stair
extends Cave
## The Stair: the caves under Skuggaby (docs/state/north.md; Robin, 2026-11-24 and 12-28: "trolls so big they are seen walking in the depths beside the cave paths", "look scary and creepy as crazy in the
## caves"). Carved as home water's cave is (assets/world/cave_north.json), its own things here: the ice hall with what is shut up in it and its answer; the copper; who lives in it; the ledge over the abyss and
## the very old one who walks down there; the lamps that swing when he sets a foot down; the barred door at the trolls' own stair. Every number is mine. All places are the cave's own metres.

## Where the sleeping bats of the gallery go when they are woken: on into the dark.
const BATS: Array[Vector3] = [Vector3(-13, -17, 74), Vector3(-9, -20, 84), Vector3(-3, -21, 93), Vector3(5, -19.5, 101), Vector3(12, -20.4, 105)]
const ICE := Vector3(66, 88, 21)                  ## the hall of ice: x, z, how wide; and the one with copper in its walls
const ORE := Vector3(37, 62, 18)
## Who holds it. The crawlers one at a time, each out of the hearing of the next (Wayne, QA: three at once had him in 24 seconds): in the lair, at the way out of it, and beyond the gallery.
## Kind, x, z, what is kept of it when it is dead, how many days until another has come (-1: never), more.
const HELD := [["brute", 41.5, 116.0, "brute", -1, {"home": 3.0, "leash": 26.0, "see": 15.0}], ["crawler", 3.0, 101.5, "c0", 4, {"roof": true, "home": 3.0, "leash": 34.0, "see": 10.0}], ["crawler", -7.0, 88.0, "c1", 4, {"roof": true, "home": 2.0, "leash": 26.0, "see": 8.0}],
	["crawler", -20.0, 60.0, "c2", 4, {"roof": true, "home": 2.0, "leash": 20.0, "see": 8.0}], ["jutul", -13.0, 78.0, "jutul", -1, {"home": 1.0, "leash": 40.0, "see": 14.0}]]
## What is shut up in the ice: figure, movement, how far on in it, x, z, how it looks out, how large, how high its foot is over the floor there.
const SHUT := [["bear", "rear", 0.55, 78.6, 80.4, 4.1, 1.0, 0.5], ["wolf", "run", 0.3, 55.2, 79.6, 1.3, 1.05, 1.1], ["man", "reel", 0.45, 62.0, 100.6, 3.3, 1.0, 0.35]]
const LAMPS := [Vector3(-26.9, -24.6, 47.0), Vector3(-26.7, -25.4, 28.0), Vector3(-26.6, -26.0, 12.0)]      ## hung on the wall along the ledge by somebody, at some time
const GATE := Vector3(-21.35, 0, 28.05)            ## where the trolls' own stair comes up into the Warm Hall, in its narrow
const GATE_TURN := 1.065                           ## which way one looks who comes up through it

var shut_mat: ShaderMaterial
var ice_mat: ShaderMaterial
var ore := []                                      ## [{g, L}]: the lumps that show in each vein
var hung := []                                     ## the lamps of the ledge: {n, light, a, v}
var gate: Node3D
var gate_wall := []
var _told := {}
var _call := []                                    ## [[when, name, where, how loud, how high]]: what the ice still owes him
var _clock := 0.0
var _slow := 0.0

func _entered() -> void: pass                      # "seen:stair" comes with the place itself (ch2.gd)

static func mem() -> Dictionary: return Play.S.get_or_add("c2", {}).get_or_add("stair", {})

func _kept() -> Dictionary: return mem().get_or_add("shr", {})

# ---------------------------------------------------------------- made when he first goes in

func ice() -> Vector4: return Vector4(AT.x + ICE.x, AT.z + ICE.y, ICE.z, 0)

func _fill() -> void:
	rock_mat.set_shader_parameter("ice", ice())
	rock_mat.set_shader_parameter("ore", Vector4(AT.x + ORE.x, AT.z + ORE.y, ORE.z, 0))
	_mushrooms()
	_in_the_ice()
	_copper()
	_hang()
	_make_gate()

## Blocks of old ice against the walls of the hall, and in each something that was in the wrong place: seen as a dark shape until the torch is close.
func _in_the_ice() -> void:
	shut_mat = ShaderMaterial.new()
	shut_mat.shader = load("res://shaders/shut_in.gdshader")
	ice_mat = ShaderMaterial.new()
	ice_mat.shader = load("res://shaders/ice_block.gdshader")
	ice_mat.render_priority = 2
	for i in SHUT.size():
		var q: Array = SHUT[i]
		var f := Fig.person({"wear": ["head_m2", "head_m2_hair", "tunicB", "trousers", "boots", "arms", "cloak"]}) if q[0] == "man" else Fig.beast(q[0])
		room.add_child(f)
		var g := height(AT.x + q[3], AT.z + q[4]) - AT.y
		f.position = Vector3(q[3], g + q[7], q[4])
		f.rotation.y = q[5]
		f.scale = Vector3.ONE * q[6]
		var clip: String = q[1] if f.has_clip(q[1]) else f.clips()[0]
		f.play_at(clip, q[2], 0.0)
		f.low.mix(clip, 0.0, 1.0, 1000.0)
		f.sample()
		f.write()
		for n: String in f.parts:
			(f.parts[n] as MeshInstance3D).material_override = shut_mat
			(f.parts[n] as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var b := MeshInstance3D.new()
		b.mesh = _block(Vector3(3.4, 3.6, 2.6) if q[0] == "bear" else Vector3(3.2, 2.9, 2.5) if q[0] == "wolf" else Vector3(2.3, 2.9, 2.0), i)
		b.material_override = ice_mat
		b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		b.position = Vector3(q[3], g - 0.4, q[4])
		b.rotation.y = q[5]
		room.add_child(b)
		walls.append_array(_round(AT.x + q[3], AT.z + q[4], 1.55 if q[0] != "man" else 1.15, AT.y + g))

## A block as ice breaks: flat faces, none like the next, broad at its foot.
func _block(size: Vector3, own: int) -> ArrayMesh:
	var R := RandomNumberGenerator.new()
	R.seed = 70 + own
	const N := 9
	const H := 5
	var P := []
	for j in H:
		var t := float(j) / (H - 1)
		for i in N:
			var a := TAU * i / N + R.randf_range(-0.14, 0.14)
			var r := lerpf(1.12, 0.52, pow(t, 1.7)) * R.randf_range(0.86, 1.10)
			P.append(Vector3(cos(a) * r * size.x * 0.5, t * size.y * R.randf_range(0.94, 1.05), sin(a) * r * size.z * 0.5))
	P.append(Vector3(R.randf_range(-0.2, 0.2), size.y * 1.08, 0))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for j in H - 1:
		for i in N:
			var a := j * N + i
			var b := j * N + (i + 1) % N
			for k: int in [a, a + N, b, b, a + N, b + N]: st.add_vertex(P[k])
	for i in N:
		for k: int in [(H - 1) * N + i, H * N, (H - 1) * N + (i + 1) % N]: st.add_vertex(P[k])
	st.generate_normals()
	return st.commit()

static func _round(x: float, z: float, r: float, y: float) -> Array:
	var o := []
	for i in 8: o.append([x + cos(TAU * i / 8.0) * r, z + sin(TAU * i / 8.0) * r, x + cos(TAU * (i + 1) / 8.0) * r, z + sin(TAU * (i + 1) / 8.0) * r, 0.05, y + 3.0, y - 1.0, false])
	return o

## The veins are great stones half in the wall (north_hall.py lays them, Gather and Quarry break them); here is the copper that shows on them.
func _copper() -> void:
	for id: int in Gather.by_id:
		var g: Dictionary = Gather.by_id[id]
		if g.get("pay") != "copperOre": continue
		var R := RandomNumberGenerator.new()
		R.seed = id
		var L := []
		var mid := Vector3(ORE.x + AT.x - g.x, 0, ORE.y + AT.z - g.z).normalized()
		for i in 9:
			var a := atan2(mid.x, mid.z) + R.randf_range(-1.2, 1.2)
			var h: float = g.size * R.randf_range(0.12, 0.75)
			var from := Vector3(g.x + sin(a) * 4.0, g.y + h, g.z + cos(a) * 4.0)
			var into: Transform3D = g.thing.at.affine_inverse()
			var hit := Quarry._ray(g.thing.name, into * from, (into.basis * Vector3(-sin(a), -0.05, -cos(a))).normalized())
			if hit.is_empty(): continue
			var m := Main.it.things.one("copperOre")
			room.add_child(m)
			m.position = g.thing.at * hit.position - AT
			m.basis = Basis(Vector3(R.randf() - 0.5, R.randf() - 0.5, R.randf() - 0.5).normalized(), R.randf() * TAU).scaled(Vector3.ONE * R.randf_range(1.5, 3.0))
			L.append(m)
		ore.append({"g": g, "L": L})

# ---------------------------------------------------------------- the lamps along the ledge

func _hang() -> void:
	for at: Vector3 in LAMPS:
		var n := Node3D.new()                      # the peg it hangs on: it swings about that
		room.add_child(n)
		n.position = at + Vector3(0, 0.55, 0)
		var m := Main.it.things.one("lanternWall")
		n.add_child(m)
		m.rotation.y = -PI / 2.0
		var f := Flame.make(0.11)
		m.add_child(f)
		f.position = Vector3(0, -0.33, 0.215)
		var l := OmniLight3D.new()
		l.light_color = Color("ff9f52")
		l.light_energy = 0.0
		l.omni_range = 13.0
		l.omni_attenuation = 1.3
		l.light_specular = 0.3
		n.add_child(l)
		l.position = Vector3(-0.45, -0.3, 0)
		hung.append({"n": n, "l": l, "a": 0.0, "v": 0.0})

func _swing_lamps(dt: float, p: Vector3) -> void:
	for q: Dictionary in hung:
		q.v += (-q.a * 9.0 - q.v * 0.55) * dt
		q.a += q.v * dt
		(q.n as Node3D).rotation = Vector3(q.a * 0.6, 0, q.a)
		var far := p.distance_to((q.n as Node3D).global_position)
		(q.l as OmniLight3D).visible = far < 70.0
		(q.l as OmniLight3D).light_energy = 1.1 * (0.92 + 0.08 * sin(_clock * 7.3 + q.n.position.z)) * smoothstep(70.0, 50.0, far)

# ---------------------------------------------------------------- the trolls' own stair, barred from the hall

func _make_gate() -> void:
	gate = Node3D.new()
	room.add_child(gate)
	var y := height(AT.x + GATE.x, AT.z + GATE.z) - AT.y
	gate.position = Vector3(GATE.x, y - 0.42, GATE.z)      # the floor falls away to both sides of its middle
	var leaf := Main.it.things.one("bLeaf_1")
	gate.add_child(leaf)
	var b := leaf.mesh.get_aabb()
	var k := Vector3(3.7 / maxf(0.1, b.size.x), 4.1 / maxf(0.1, b.size.y), 1.6)
	leaf.scale = k
	leaf.position = Vector3(-b.get_center().x * k.x, -b.position.y * k.y - 0.1, 0)
	var bar := Main.it.things.one("hBeam_1")
	gate.add_child(bar)
	var c := bar.mesh.get_aabb()
	var long := maxf(c.size.x, maxf(c.size.y, c.size.z))
	bar.rotation = Vector3(0, PI / 2.0 if c.size.z == long else 0.0, PI / 2.0 if c.size.y == long else 0.0)
	bar.scale = Vector3.ONE * (3.6 / long)
	bar.position = Vector3(0, 1.65, -0.28)
	gate.set_meta("bar", bar)
	var s := Vector2(cos(GATE_TURN), -sin(GATE_TURN)) * 2.2
	gate_wall = [AT.x + GATE.x - s.x, AT.z + GATE.z - s.y, AT.x + GATE.x + s.x, AT.z + GATE.z + s.y, 0.14, AT.y + y + 4.2, AT.y + y - 1.0, false]
	_set_gate()

func _set_gate() -> void:
	var open: bool = mem().has("open")
	(gate.get_meta("bar") as Node3D).visible = not open
	gate.rotation.y = GATE_TURN + (1.45 if open else 0.0)      # it goes up against the wall, on the hall's side
	if open:
		var at := Vector3(GATE.x, gate.position.y, GATE.z) + Vector3(cos(GATE_TURN), 0, -sin(GATE_TURN)) * -1.55 + Vector3(sin(GATE_TURN), 0, cos(GATE_TURN)) * 1.6
		gate.position = Vector3(at.x, gate.position.y, at.z)
		if _on: Things.drop_wall(gate_wall)

func _go(on: bool) -> void:
	super(on)
	if mem().has("open"): return
	if on: Things.add_wall(gate_wall)
	else: Things.drop_wall(gate_wall)

func _lift() -> void:
	mem().open = 1
	Snd.at("bar_door", gate.global_position, 1.0, 0.85)
	Snd.at("creak", gate.global_position, 0.9, 0.6)
	_set_gate()
	Play.save()

# ---------------------------------------------------------------- who holds it

func _settle() -> void:
	var dead: Dictionary = mem().get_or_add("dead", {})
	for q: Array in HELD:
		if not Beasts.KIND.has(q[0]): continue      # not made yet
		if dead.has(q[3]) and (q[4] < 0 or int(Play.S.day.n) - int(dead[q[3]]) < q[4]): continue
		var o: Dictionary = q[5].duplicate()
		o.merge({"once": true, "cave": true, "den": [[AT.x + q[1], AT.z + q[2]]]})
		wolves.append({"b": Beasts.make(q[0], AT.x + q[1], AT.z + q[2], o), "i": q[3], "told": false})
	_told = {}
	_call = []

func _slain(q: Dictionary) -> void: mem().get_or_add("dead", {})[q.i] = int(Play.S.day.n)

# ---------------------------------------------------------------- each frame

func _more(dt: float, p: Vector3, torch: Vector4) -> void:
	_clock += dt
	ice_mat.set_shader_parameter("torch", torch)
	shut_mat.set_shader_parameter("torch", torch)
	_swing_lamps(dt, p)
	Neighbour.tick(self, dt, p)
	for q: Array in _call.duplicate():
		if q[0] > _clock: continue
		_call.erase(q)
		Snd.at(q[1], q[2], q[3], q[4])
	_slow -= dt
	if _slow < 0.0:
		_slow = 0.4
		for q: Dictionary in ore:
			for m: Node3D in q.L: m.visible = not q.g.off

func _traces(dt: float, p: Vector3) -> void:
	if tell > 0.0:
		tell -= dt
		if tell <= 0.0 and Play.talk == null: UI.speech(null)
		return
	var L := Text.lines("line.cave.north")
	var x := p.x - AT.x
	var z := p.z - AT.z
	if Vector2(x - 36.0, z - 61.0).length() < 8.0: _think("red", L[0])
	elif Vector2(x - 13.5, z - 106.5).length() < 2.6: _think("hands", L[1])
	elif Vector2(x + 24.0, z - 60.0).length() < 3.5: _think("third", L[2])
	elif Neighbour.he != null and is_instance_valid(Neighbour.he) and Neighbour.he.mode != "ledge" and hung.any(func(q): return absf(q.v) > 0.1): _think("sways", Text.lines("line.cave.neighbour")[0])      # somebody goes by far below
	elif mem().get("tr", {}).has("sways") and Neighbour.he != null and is_instance_valid(Neighbour.he) and Neighbour.he.mode != "ledge": _think("below", Text.lines("line.cave.neighbour")[1])

## A thought of his, once in a game.
func _think(key: String, line: String) -> void:
	var said: Dictionary = mem().get_or_add("tr", {})
	if said.has(key) or tell > 0.0 or Play.talk != null or not UI.said.is_empty(): return
	said[key] = 1
	UI.speech("", line)
	tell = 5.2

# ---------------------------------------------------------------- what E does

func _what(add: Callable, p: Vector3) -> void:
	var x := p.x - AT.x
	var z := p.z - AT.z
	if Vector2(x - ICE.x + 2.0, z - ICE.y + 1.0).length() < 4.5 and _call.is_empty(): add.call("Call out", p.x + sin(Main.it.hero.yaw), p.y + 1.9, p.z + cos(Main.it.hero.yaw), 1.2, _shout)
	if not mem().has("open") and Vector2(x - GATE.x, z - GATE.z).length() < 2.8:
		var at := gate.global_position + Vector3(0, 1.7, 0)
		if (x - GATE.x) * sin(GATE_TURN) + (z - GATE.z) * cos(GATE_TURN) < 0.0: add.call("Lift the bar", at.x, at.y, at.z, 0.2, _lift)
		else: add.call("Open", at.x, at.y, at.z, 0.4, func():
			Snd.at("block", at, 0.8, 0.7)
			UI.note("Barred from the other side"))

## Say something there, and the wall says it back. Later (Lorne, LD's words of the Ice Hall): twice as he said it, lower each time. And the first time, when it has long been quiet, once more, from behind him, and not as he said it.
func _shout() -> void:
	var h: Hero = Main.it.hero
	var mid := AT + Vector3(ICE.x, -10.0, ICE.y)
	Snd.at("shout_order", h.p + Vector3(0, 1.6, 0), 0.8)
	_call = [[_clock + 2.4, "shout_order", mid + Vector3(12, 0, -8), 0.75, 0.86], [_clock + 5.0, "shout_order", mid + Vector3(-12, 2, 9), 0.5, 0.68]]
	if mem().has("answered"): return
	mem().answered = 1
	_call.append([_clock + 12.5, "shout_order", h.p - Vector3(sin(h.yaw), -1.2, cos(h.yaw)) * 5.0, 0.55, 0.42])
	Play.later(9.5, func(): Snd.quiet(0.25, 4.0))
