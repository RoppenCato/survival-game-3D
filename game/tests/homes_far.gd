extends "res://tests/homes_make.gd"
## A house of the villages as the player's own pieces, near and from afar, baked here and now, each before the same eye: from afar it is to look as the pieces do.
##   GODOT="--fixed-fps 60" W=3440 H=1440 T=170 L=300 sh tools/run.sh ground=build bot=homes_far only=long1,cot2 dist=28,45 [turn=35] [clock=19.5] [eye=1.7] [look=1.6] [ways=laid,near,far] out=C:/folder most=160
var ways: PackedStringArray
func play() -> void:
	main.building(false)
	main.hud.visible = false
	ways = str(main.args.get("ways", "laid,near,far")).split(",")
	Yard.hour = float(main.args.get("clock", 11.0))
	for q: Array in LIST:
		if not q[0] in str(main.args.get("only", "house1")).split(","): continue
		plan = Kinds.new()
		plan.make(q[0].rstrip("t") if q.size() > 4 else q[0], q[1], q[2], q[3], q[4] if q.size() > 4 else {})
		plan.id = q[0]
		for m: Node in _shown: m.queue_free()
		_shown = []
		await lay()
		if "laid" in ways: await eyes(q[0], "laid")
		main.args.bake = "none"
		bake()
		if Bake.Thatch.images: Things.it.mats.home.set_shader_parameter("sheets", Bake.Thatch.all())
		say("%d sheets" % Bake.Thatch.images.size())
		var both := {"near": near_, "far": whole}
		for w in ["near", "far"]:
			if not w in ways: continue
			Build.clear()
			for m: Node in _shown: m.queue_free()
			_shown = []
			_show_in(Bake.mesh(both[w]), Transform3D.IDENTITY, Vector3.ONE, "home")
			await eyes(q[0], w)

func eyes(n: String, w: String) -> void:
	for d: String in str(main.args.get("dist", "15,30,38,45,60,90")).split(","):
		var r := float(d)
		var a := deg_to_rad(float(main.args.get("turn", 35.0)))
		await from("%s_%s_%s" % [n, d, w], O + Vector3(sin(a) * r, float(main.args.get("eye", 2.4)), cos(a) * r), O + Vector3(0, float(main.args.get("look", 3.0)), 0))
