extends "res://tests/wayne.gd"
## Small looks into things (Wayne, QA):   sh tools/play.sh wayne_probe <what> C:/folder from=76
func play() -> void:
	every = 0.0
	frame = 1
	Play.trial = true
	if not opened and main.args.has("from"):
		opened = true
		main.load_game(int(main.args.from))
		return
	await call("p_" + main.args.get("only", "eye"))

func p_eye() -> void:
	var w: Dictionary = Things.benches[0]
	say("bench %s %s" % [w.x, w.z])
	for q in [[w.x, w.z - 1.2, 0.0], [0.0, 24.0, 0.0], [0.0, 24.0, PI / 2.0], [0.0, 24.0, PI], [2.5, 27.0, 0.6], [-2.5, 21.0, 2.0], [0.75, 27.6, 0.2]]:
		await tp(q[0], q[1])
		main.view.yaw = q[2]
		main.view.pitch = 0.16
		await secs(1.0)
		var v = main.view
		var out := Vector3(-sin(v.yaw) * cos(v.pitch), sin(v.pitch), -cos(v.yaw) * cos(v.pitch))
		say("at %.1f %.1f yaw %.1f: roof %s dist %.1f got %.1f free %.2f cam %s walls %d floor %.2f" % [q[0], q[1], q[2], Houses.roof_over(h().p.x, h().p.z), v.dist, v.got, v._free(Vector3(h().p.x, v.y, h().p.z), out, h()), main.cam.global_position, Things.walls_near(h().p.x, h().p.z).size(), h().p.y])
		await eye("eye")
	for w2 in Things.walls_near(0, 24): print(w2)

func p_here() -> void:
	for i in 4:
		var v = main.view
		var out := Vector3(-sin(v.yaw) * cos(v.pitch), sin(v.pitch), -cos(v.yaw) * cos(v.pitch))
		say("he %s yaw %.2f pitch %.2f: roof %s dist %.1f got %.1f free %.2f cam %s y %.2f round %.2f busy %s" % [h().p, v.yaw, v.pitch, Houses.roof_over(h().p.x, h().p.z), v.dist, v.got, v._free(Vector3(h().p.x, v.y, h().p.z), out, h()), main.cam.global_position, v.y, v.round_, Gather.at_work])
		await eye("here")
		await secs(1.0)
	for q in Things.walls_near(h().p.x, h().p.z): print("   ", q)

## The eye in and about the houses: every place he stands in the first evening, each looked at four ways round.
func p_indoors() -> void:
	Play.S.day.t = 14.0
	var L := [["bench", 2.0, 25.6, 3.1, 0.16], ["bed", -2.0, 21.4, -2.5, 0.16], ["door", 1.2, 27.4, 3.14, 0.16], ["doorin", 1.2, 25.9, 3.14, 0.16], ["doorout", 1.2, 29.6, 3.14, 0.16], ["corner", -2.9, 27.8, 0.8, 0.16], ["corner2", 2.9, 20.2, 2.2, 0.3], ["wall", 5.0, 24.0, -1.57, 0.16],
		["lane", 4.6, 21.0, 0.1, 0.16], ["long1", -2.2, 14.6, 3.0, 0.16], ["long2", 0.0, 9.0, 1.6, 0.16], ["long3", 2.5, 12.0, 0.0, 0.16]]
	for q in L:
		await tp(q[1], q[2])
		main.view.yaw = q[3]
		h().yaw = q[3]
		main.view.pitch = q[4]
		await secs(1.2)
		await eye(q[0])
		say("%s, %s, at %.1f %.1f: eye %s, %.1f m off" % [q[0], h().one.get("name", "-"), h().p.x, h().p.z, main.cam.global_position, main.cam.global_position.distance_to(h().p + Vector3(0, 1.6, 0))])

func p_sits() -> void:
	await tp(2.9, 20.2)
	main.view.yaw = 2.2
	h().yaw = 2.2
	for i in 8:
		say("one %s fixed %s ground %s p %s clip %s" % [h().one, h().fixed, h().ground, h().p, h().fig.get("clip")])
		await secs(0.25)
	await eye("sits")
	await run(1.0)
	await eye("walked")
	await go(0.0, 24.0, 0.5)
	await go(2.9, 20.2, 0.5, 8.0)
	await secs(2.0)
	say("one %s fixed %s ground %s p %s" % [h().one, h().fixed, h().ground, h().p])
	await eye("walked back")

## He looks up: from the meadow, bit by bit.
func p_up() -> void:
	Play.S.day.t = 14.0
	await tp(-20.0, 34.0)
	main.view.yaw = 1.2
	h().yaw = 1.2
	for q in [0.16, 0.0, -0.1, -0.2, -0.3, -0.45, -0.6, -0.8, -1.05]:
		main.view.pitch = q
		await secs(0.8)
		await eye("p%d" % roundi(q * 100))
		say("pitch %.2f: eye %.2f m off, %.2f over the ground" % [q, main.cam.global_position.distance_to(h().p + Vector3(0, 1.6, 0)), main.cam.global_position.y - Land.height(main.cam.global_position.x, main.cam.global_position.z)])
