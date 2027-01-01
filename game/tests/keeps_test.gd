extends "res://tests/play1.gd"
## What chapter 2's quests leave him with (src/keeps.gd):   sh tools/run.sh bot=keeps_test [out=C:/folder]

func end(id: String) -> void: Play.S.quests["quest." + id] = {"s": "done"}

func snap(name_: String) -> void:
	if main.args.get("out", "") == "": return
	for i in 3:
		main.step(F)
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/%s.jpg" % [main.args.out, name_], 0.9)

func play() -> void:
	Starts.chapter_two()
	Starts.home()
	await step(5)
	# the keys
	var d: Variant = Keeps.his_door()
	if not want(d != null, "his house has a door"): return
	await secs(1.0)
	want(Keeps._hung == null, "no keys hang there yet")
	end("keys")
	await secs(1.0)
	want(is_instance_valid(Keeps._hung), "Thorgunna's keys hang by it")
	var k: Vector3 = Keeps._hung.global_position
	want(Vector2(k.x - d.x, k.z - d.z).length() < 1.0 and absf(k.y - d.y - 1.5) < 0.3, "at a hand's height: %.2f from the door, %.2f up" % [Vector2(k.x - d.x, k.z - d.z).length(), k.y - d.y])
	var out_: Vector3 = d.X.basis.z.normalized()
	await tp(d.x + out_.x * 4.4, d.z + out_.z * 4.4, d.x, d.z)
	await secs(0.6)
	await go(d.x + out_.x * 1.0, d.z + out_.z * 1.0, 0.3, 6.0)
	await snap("keys")
	if not d.open: await use("Open")
	await secs(0.8)
	want(await go(d.x - out_.x * 1.2, d.z - out_.z * 1.2, 0.4, 6.0) and h().p.y > d.y - 0.2, "over the doorstep and in: %.2f" % (h().p.y - d.y))
	var bed: Variant = Play.pieces("bed")[0]
	Play.S.hp = 20.0
	Play.sleep({"x": bed.x, "y": bed.y, "z": bed.z, "a": bed.a})
	await until(func(): return UI.fading == null and h().fixed == null, 12.0)
	want("keys" in Rested.round_bed(bed).has, "they are one thing more where he sleeps: %s" % [Rested.round_bed(bed)])
	want(not Rested.round_bed(bed).fire or "keys" in Play.S.buffs.get("rested", {}).get("has", []), "and he rests the longer for them: %s" % [Play.S.buffs])
	# the seat, tried by the steading's fire, for home water has no Warm Hall
	Waters.it.marks = {"warmhall": [Things.fire.x, Things.fire.z, 5, 0]}
	await tp(Things.fire.x + 1.6, Things.fire.z + 1.2, Things.fire.x, Things.fire.z)
	want(label() != "Sit by the fire", "nobody has asked him to sit there yet (%s)" % label())
	end("north")
	await secs(0.4)
	want(label() == "Sit by the fire", "now he may: %s" % label())
	var was: Vector3 = h().p
	await use("Sit by the fire")
	await secs(2.0)
	want(Keeps.sits() and h().fixed != null, "he sits")
	await snap("seat")
	await secs(3.0)
	want(Play.S.buffs.get("rested", {}).get("at") == "warmhall" and Play.S.buffs.rested.t > Keeps.SEAT - 10.0 and Play.max_st() == Meals.ST, "the fire is in him: %s" % [Play.S.buffs])
	main.hands.k.w = true
	await secs(0.5)
	main.hands.k.w = false
	await secs(0.3)
	want(not Keeps.sits() and h().fixed == null and h().p.distance_to(was) < 4.0, "and up again when he wants to go")
	# the trolls' copper
	want(not Trade.wares("oddny").has("copperOre"), "Oddny has no copper for him before the apple")
	Play.did("gave:apple:mosa")
	want(Trade.wares("oddny").has("copperOre"), "and has it after")
	# Alfric's ships
	Waters.it.marks = {"alfric2": [h().p.x + 12.0, h().p.z, 6, 0]}
	var here := Waters.now
	Waters.now = "south"
	want(Keeps.clues().is_empty(), "nobody has told him where they lie")
	Play.did("talk:alfric:told")
	want(Keeps.clues().size() == 1, "now the map knows")
	Keeps._cargo(h().p)
	want(Lying._list().any(func(q): return q.its.get("silver", 0) == 26), "and there it lies")
	Waters.now = here
	await _lamp()
	await _forge()
	await _over()

## Skuggaby's lamp on his own wall: only after the bell, the first for nothing, down with its wall.
func _lamp() -> void:
	want(not Builder.may("copperLamp"), "no copper lamp before the bell")
	Play.did("gave:bell:grima")
	want(Builder.may("copperLamp") and Builder.price("copperLamp").is_empty(), "after it one is his: %s" % Builder.price("copperLamp"))
	var bed: Variant = Play.pieces("bed")[0]
	await tp(bed.x, bed.z)
	await _hour(23.0)
	var walls: Array = Build.parts.filter(func(p: Build.Piece) -> bool: return p.k in ["wall", "daub"] and Vector2(p.x - h().p.x, p.z - h().p.z).length() < 6.0)
	if not want(walls.size() > 0, "%d walls about him" % walls.size()): return
	var hung := false
	for w: Build.Piece in walls:
		var mid: Vector3 = w.X * Vector3(0, 1.8, 0)
		var out_: Vector3 = w.X.basis.z * (1.0 if (w.inv * h().p).z > 0.0 else -1.0)
		var o: Vector3 = mid + out_ * 2.2 + Vector3(0, 0.1, 0)
		var at := Build.look(o, (mid - o).normalized(), Vector3(o.x, w.y, o.z))
		var g := Build.aim("copperLamp", at, o, (mid - o).normalized(), Vector3(o.x, w.y, o.z))
		if g.h <= 0.0: continue
		var p := Build.place("copperLamp", g.x, g.y, g.z, g.a)
		if not want(p != null and p.h > 0.0, "it hangs %.2f m up" % (g.y - w.y)): return
		var out2: Vector3 = p.X.basis.z
		want(out2.dot(out_) > 0.9, "and out into the room")
		want(Build.fires().any(func(f): return Vector2(f.x - p.x, f.z - p.z).length() < 0.4 and f.size < 0.2), "it burns")
		want(Builder.price("copperLamp").size() == 2 and Builder.price("copperLamp", 1).is_empty(), "the next costs copper")
		await tp(o.x + out_.x * 0.6, o.z + out_.z * 0.6, mid.x, mid.z)
		await secs(1.0)
		await snap("lamp")
		var row := Build.row(p)
		want(row[0] == "copperLamp", "and is kept in the save: %s" % [row])
		Build.take(w)
		await secs(1.5)
		want(Play.pieces("copperLamp").is_empty(), "with the wall it comes down")
		hung = true
		break
	want(hung, "there was a wall to hang it on")
	var none := Build.aim("copperLamp", Build.look(h().p + Vector3(0, 1.6, 0), Vector3(0, -0.9, 0.4).normalized(), h().p), h().p + Vector3(0, 1.6, 0), Vector3(0, -0.9, 0.4).normalized(), h().p)
	want(none.h <= 0.0, "on the floor it does not stand")

## Arnor at the hero's anvil by day, once copper has been spoken of; off it in the evening.
func _forge() -> void:
	var s: Dictionary = Ch1.land()
	Play.S.c1.arnor = 3
	Play.S.c1.arnor_at = [s.x + 5.0, s.z + 5.0]
	var f: Variant = Village.free_spot(s.x, s.z, 2.2, 4.0, 18.0)
	if not want(f != null, "room for a smithy"): return
	Build.place("smithHearth", f.x, f.y, f.z, 0.0)
	Build.place("anvil", f.x, Land.height(f.x, f.z + 1.6), f.z + 1.6, 0.0)
	await _hour(10.0)
	Play.place_arnor(true)
	want(main.smith.at == "home", "before the copper he stands about: %s" % main.smith.at)
	Play.did("talk:arnor:copper")
	Play.place_arnor(true)
	want(main.smith.at == "forge" and Vector2(main.smith.x - f.x, main.smith.z - f.z - 1.6).length() < 1.0, "then he stands at the anvil: %s" % main.smith.at)
	await tp(f.x + 6.5, f.z + 1.0, f.x, f.z + 1.2)
	await secs(2.0)
	await snap("forge")
	want(Smithy.helped(), "and helps")
	await _hour(21.0)
	Play.place_arnor(true)
	want(main.smith.at == "home", "of an evening he has done: %s" % main.smith.at)

## Everything that carries the chapter is done, and he comes home: the card, once.
func _over() -> void:
	want(not Ch2.over(), "it is not over yet")
	for q: Dictionary in Quests.all(): if int(q.chapter) == 2 and q.main: Play.S.quests[q.id] = {"s": "done"}
	want(Ch2.over(), "now it is")
	var s: Dictionary = Ch1.land()
	await tp(s.x + 3.0, s.z + 3.0)
	want(await until(func(): return UI.is_open() == "end", 8.0), "the card stands")
	await secs(1.0)
	await snap("over")
	UI.shut()
	await secs(4.0)
	want(UI.is_open() == "" and not Ch2.over() and not Play.S.aboard, "and does not come again")
