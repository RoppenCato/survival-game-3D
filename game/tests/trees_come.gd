extends Bot
## Whether what he comes towards is there when he comes: he goes along a way in the computer's own time (a step for every picture, as when Robin plays), and after each stretch it is counted how many
## trees within TREES metres still stand there as the shape for far away, how long the row of what is to be made is and what it waits for.
##   W=3440 H=1440 T=59 sh tools/run.sh bot=trees_come out=C:/folder way=300,150/395,98 [pace=9] [face=415,50] [load=1]     load=1: the place at the end is come to as by an opened save
## At the end and a second, three and six later a picture.

const TREES := 120.0

func play() -> void:
	if Waters.at_home(): Play.chapter_one()
	Sky3.hour = float(main.args.get("clock", "11"))
	Sky3.pace = 0.0
	var way: Array = []
	for q: String in (main.args.get("way", "300,150/395,98") as String).split("/"): way.append(Vector2(float(q.get_slice(",", 0)), float(q.get_slice(",", 1))))
	var face: Vector2 = way[-1] + Vector2(20, -48)
	if main.args.has("face"): face = Vector2(float(main.args.face.get_slice(",", 0)), float(main.args.face.get_slice(",", 1)))
	var pace := float(main.args.get("pace", "9"))
	await tp(way[0].x, way[0].y, way[1].x, way[1].y)
	await _go(1.5)
	_tell("he sets out")
	for i in way.size() - 1:
		var a: Vector2 = way[i]
		var b: Vector2 = way[i + 1]
		if main.args.has("load"):
			await tp(b.x, b.y)
			continue
		var s := 0.0
		while s < a.distance_to(b):
			var p := a.lerp(b, s / a.distance_to(b))
			_stand(p, b)
			s += pace * await _frame()
		_tell("%d,%d" % [b.x, b.y])
	_stand(way[-1], face)
	var t := 0.0
	for upto: float in [0.1, 1.0, 3.0, 6.0]:
		await _go(upto - t)
		t = upto
		var n := _tell("%.0f s there" % upto)
		if upto > 2.9: want(n == 0, "%d trees within %d m stand as the shape for far away %.0f s after he came" % [n, TREES, upto])
		await _shot("t%d" % roundi(upto))

func _stand(p: Vector2, to: Vector2) -> void:
	h().p = Vector3(p.x, maxf(Land.height(p.x, p.y), 0.0), p.y)
	h().drawn = h().p.y
	h().v = Vector3.ZERO
	h().yaw = atan2(to.x - p.x, to.y - p.y)
	main.view.yaw = h().yaw

var _was := 0
func _frame() -> float:
	await get_tree().process_frame
	var now := Time.get_ticks_usec()
	var dt := clampf((now - _was) / 1e6, 0.001, 0.1)
	_was = now
	main.step(dt)
	secs_played += dt
	return dt

func _go(s: float) -> void:
	_was = Time.get_ticks_usec()
	while s > 0.0: s -= await _frame()

func _shot(n: String) -> void:
	if out == "": return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, n])

## How many trees near by are still the shape for far away, and what the row stands at.
func _tell(what: String) -> int:
	var T: Things = main.things
	var e: Vector3 = main.cam.global_position
	var far := 0
	var near := 0
	for g in Things.kind_of.size():
		var k: Things.Kind = Things._list[Things.kind_of[g]]
		if not k.tree or Things.off[g] != 0: continue
		if Vector2(Things.raw[g * 16 + 9] - e.x, Things.raw[g * 16 + 11] - e.z).length() > TREES: continue
		if T.rids.has(g): near += 1
		else: far += 1
	var wait := ""
	if T._todo.size():
		var w: Array = T._todo[-1]
		if w[2] and w[3] < w[0].items[w[1]].size():
			var k: Things.Kind = Things._list[Things.kind_of[w[0].items[w[1]][w[3]]]]
			wait = ", next %s%s" % [k.name, "" if k.ready else " whose shape is not here"]
	say("%s: %d trees made, %d not; %d squares to do%s; %d shapes on their way" % [what, near, far, T._todo.size(), wait, T._asked.size()])
	return far
