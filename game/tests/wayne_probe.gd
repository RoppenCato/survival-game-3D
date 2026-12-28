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
