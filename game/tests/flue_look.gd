extends "res://tests/flue_test.gd"
## Fires set in a house, and looked at: GODOT="--fixed-fps 60" W=3440 H=1440 T=170 sh tools/run.sh ground=build bot=flue_look only=hall8 "fires=hearth:3,0,-3,0;fireC:-3.45,0,2,1.57" "near=out:14,1.7,9,0,4,0/in:..." clock=11 out=C:/folder
## An eye's height is over the ground there; from 100 up, over the floor by what is past the hundred. season=winter: snow.

func play() -> void:
	main.building(false)
	main.hud.visible = false
	if main.args.has("season"):
		Play.S.season = str(main.args.season)
		Sky3.set_season(str(main.args.season), true)
	var name_ := str(main.args.get("only", "hall8"))
	build(name_)
	if str(main.args.get("own", "1")) == "0": rows = rows.filter(func(r: Row) -> bool: return not r.k in Hearths.HOT)
	await tp(O.x + 30.0, O.z + 30.0, O.x, O.z)
	stand_all()
	for f: String in str(main.args.get("fires", "")).split(";", false):
		var q := Array(f.get_slice(":", 1).split(",")).map(func(t: String) -> float: return float(t))
		var p := Build.place(f.get_slice(":", 0), O.x + q[0], O.y + q[1], O.z + q[2], q[3] if q.size() > 3 else 0.0)
		if p == null: say("!! nothing holds %s" % f)
		else: p.pop = 1.0
	settled()
	for p: Build.Piece in Flues.ways: for w: Flues.Way in Flues.ways[p]: say("%s at %s: %s %s" % [p.k, (p.at - O).snapped(Vector3.ONE * 0.01), ["air", "out", "SHUT"][w.kind], Array(w.legs).map(func(l: Vector3) -> Vector3: return (l - O).snapped(Vector3.ONE * 0.01))])
	if main.args.has("cook"):      # a pot or a spit over each: cook=pot,spit,...
		var i := 0
		var how := str(main.args.cook).split(",")
		for f: Dictionary in Play.fires():
			if not str(f.id).begins_with("h"): continue
			Play.S.cook[f.id] = {"q": [{"it": Cooking.POT[0] if how[i % how.size()] == "pot" else "roastBoar", "of": 5, "n": 1, "got": 0, "c": {}}], "t": 0.0}
			i += 1
	Yard.hour = float(main.args.get("clock", 11))
	h().place(O + Vector3(0, 0, 40), 0.0)
	main.free_eye = true
	await step(30)
	await secs(float(main.args.get("wait", 3)))
	RenderingServer.global_shader_parameter_set("uHero", O + Vector3(0, 90, 40))
	for w: String in str(main.args.near).split("/"):
		var q := Array(w.get_slice(":", 1).split(",")).map(func(t: String) -> float: return float(t))
		var o := O + Vector3(q[0], q[1], q[2])
		o.y = O.y + q[1] - 100.0 if q[1] > 50.0 else maxf(Land.height(o.x, o.z), 0.0) + q[1]
		main.cam.look_at_from_position(o, O + Vector3(q[3], q[4], q[5]))
		await step(20)
		main.cam.look_at_from_position(o, O + Vector3(q[3], q[4], q[5]))
		if main.args.has("ms"): await _ms(w.get_slice(":", 0))
		else: await pic("%s_%s" % [name_, w.get_slice(":", 0)])

## ms=1: what the chimneys cost the card at each eye, drawn and not in turn, six times (whatever else is on the card is on it for both).
func _ms(eye: String) -> void:
	var V := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(V, true)
	var N: Array = []
	for p in Build.parts: if p.k in Hearths.HOT: N.append_array(p.trim)
	var t := [0.0, 0.0]
	var draws := [0, 0]
	for go in 12:
		for n: RID in N: RenderingServer.instance_set_visible(n, go % 2 == 0)
		await step(12)
		for i in 40:
			await step(1)
			t[go % 2] += RenderingServer.viewport_get_measured_render_time_gpu(V) / 240.0
		draws[go % 2] = RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	for n: RID in N: RenderingServer.instance_set_visible(n, true)
	say("%s: the card %.2f ms with the chimneys, %.2f without; %d and %d draws; %d parts" % [eye, t[0], t[1], draws[0], draws[1], N.size()])
