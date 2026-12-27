extends Node
## Pictures and measurements from the command line (tools/run.sh):
##   shot=C:/out.png [eye=x,y,z yaw=1 pitch=.1] [clock=11] [n=frames before it]
##   looks=name:x,y,z,yaw,pitch;name:... out=C:/folder     one picture each (tools/both.sh)
## yaw as the browser version counts it: he looks along (sin, cos).

var main: Node3D

func _ready() -> void:
	var a: Dictionary = main.args
	if not a.has("shot") and not a.has("looks"): return
	if a.has("clock"): main.sky.hour = float(a.clock)
	main.sky.pace = 0.0
	main.sky.tick(0.0, true)
	if a.has("looks"):
		for q in a.looks.split(";", false):
			var v: PackedStringArray = q.split(":")[1].split(",")
			look(float(v[0]), float(v[1]), float(v[2]), float(v[3]), float(v[4]))
			await snap("%s/%s_godot.png" % [a.out, q.split(":")[0]], 14)
	else:
		if a.has("eye"):
			var e: PackedStringArray = a.eye.split(",")
			look(float(e[0]), float(e[1]), float(e[2]), float(a.get("yaw", "0")), float(a.get("pitch", "0")))
		await snap(a.shot, int(a.get("n", "20")))
	get_tree().quit()

func look(x: float, y: float, z: float, yaw: float, pitch: float) -> void:
	main.free_eye = true
	main.cam.global_transform = Transform3D(Basis.from_euler(Vector3(-pitch, yaw + PI, 0)), Vector3(x, y, z))
	RenderingServer.global_shader_parameter_set("uHero", Vector3(x, Land.height(x, z), z))

func snap(f: String, n: int) -> void:
	for i in n: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(f)
