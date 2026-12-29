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
	want(Play.S.buffs.has("thorgunnaKeys") and Play.max_hp() == 115.0, "he wakes the better for them: %.0f" % Play.max_hp())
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
	want(Play.S.buffs.has("warmHall") and Play.max_st() == 135.0, "the fire is in him: breath %.0f" % Play.max_st())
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
