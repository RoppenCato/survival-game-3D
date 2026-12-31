extends Bot
## The point he holds a piece by (Q), looked at: what is in his hand beside what stands, held by one of its corners, on bright boards, dark logs, stone, thatch, by day, in low sun, by night and on snow, and from 4, 8 and 14 m off.
##   W=3440 H=1440 GODOT="--fixed-fps 60" T=170 sh tools/run.sh ground=build bot=points_look out=C:/folder most=160 [with=wall,logs,stoneT,roof,floorP,post,beam,...] [when=day,low,night,snow] [far=8] [i=0,1] [run=1: every frame of the light on its way from one corner to the next]

## A piece: what stands when he holds it, where it would go, and which of its points he has it by.
const WITH := {
	"wall": [[["wall", -2, 0, 0], ["wall", 0, 0, 0]], Vector3(1.0, 2.9, 0.0), 6], "logs": [[["logs", -2, 0, 0], ["logs", 0, 0, 0]], Vector3(1.0, 2.9, 0.0), 6], "stoneT": [[["stoneT", -2, 0, 0], ["stoneT", 0, 0, 0]], Vector3(1.0, 2.9, 0.0), 6],
	"daub": [[["daub", -2, 0, 0], ["daub", 0, 0, 0]], Vector3(1.0, 0.0, 0.0), 0], "window": [[["logs", -2, 0, 0], ["logs", 0, 0, 0]], Vector3(1.0, 2.9, 0.0), 6],
	"roof": [[["wall", -2, 0, 0], ["wall", 0, 0, 0], ["roof", -2, 2.9, -1], ["roof", 0, 2.9, -1]], Vector3(1.0, 2.9, 0.0), 0], "roofT": [[["wall", -2, 0, 0], ["wall", 0, 0, 0], ["roofT", -2, 2.9, -1], ["roofT", 0, 2.9, -1]], Vector3(1.0, 2.9, 0.0), 0],
	"gable": [[["wall", -2, 0, 0], ["wall", 0, 0, 0]], Vector3(1.0, 2.9, 0.0), 0], "floorP": [[["floorP", -2, 0.9, 0], ["floorP", 0, 0.9, 0]], Vector3(1.0, 0.9, 1.0), 0], "floor": [[["floor", -2, 0.1, 0], ["floor", 0, 0.1, 0]], Vector3(1.0, 0.1, 1.0), 0],
	"found": [[["found", -2, 0.3, 0], ["found", 0, 0.3, 0]], Vector3(1.0, 0.3, 1.0), 0], "post": [[["wall", -2, 0, 0], ["wall", 0, 0, 0]], Vector3(1.0, 2.9, 0.0), 2], "beam": [[["wall", -2, 0, 0], ["wall", 0, 0, 0]], Vector3(1.0, 2.9, 0.0), 0],
	"rake": [[["wall", -2, 0, 0], ["wall", 0, 0, 0]], Vector3(1.0, 2.9, 0.0), 0], "ridge": [[["wall", -2, 0, 0], ["wall", 0, 0, 0]], Vector3(1.0, 2.9, 0.0), 0], "stair": [[["floorP", 0, 1.5, 0]], Vector3(1.0, 1.5, 1.0), 3], "fence": [[["fence", -2, 0, 0], ["fence", 0, 0, 0]], Vector3(1.0, 0.0, 0.0), 0],
	"skirt": [[["floorP", 0, 1.2, 0]], Vector3(1.0, 1.2, 1.0), 2], "chest": [[["floor", 0, 0.1, 0]], Vector3(1.0, 0.1, 1.0), 1], "table": [[["floor", 0, 0.1, 0]], Vector3(1.0, 0.1, 1.0), 1], "pier": [[["floorP", 0, 0.9, 0]], Vector3(1.0, 0.9, 1.0), 0]}
const HOUR := {"day": 12.0, "low": 19.3, "night": 23.5, "snow": 12.0}

var c := Vector3.ZERO

func see(to: Vector3) -> void:
	for i in 14:
		var d := (to - main.cam.global_position).normalized()
		var w := -main.cam.global_basis.z
		main.view.yaw += angle_difference(atan2(w.x, w.z), atan2(d.x, d.z))
		main.view.pitch = clampf(main.view.pitch + asin(w.y) - asin(d.y), -1.2, 1.3)
		await step(2)

## All of it stands, the piece is in his hand, and he has the eye so far off, a little to one side.
func before(k: String, far: float) -> Vector3:
	Build.clear()
	for q: Array in WITH[k][0]: Build.place(q[0], c.x + q[1], c.y + q[2], c.z + q[3])
	for p in Build.parts: p.pop = 1.0
	var to: Vector3 = c + WITH[k][1]
	var v = main.view
	v.want = minf(5.9, far - 1.6)
	v.dist = v.want
	v.got = v.want
	var off: float = far - v.want
	await tp(to.x + 0.35 * off, to.z + 0.94 * off, to.x, to.z)
	Points.auto()
	Builder.choose(k)
	await see(to + (Vector3(-0.25, -0.30, 0.09) if to.y > c.y + 2.0 else Vector3(0.22, -0.18, 0)))      # not into the sky
	return to

func play() -> void:
	c = Grounds.spot(0.0, 26.0)
	main.building(true, "wall")
	for when: String in main.args.get("when", "day").split(","):
		if when == "snow": Sky3.set_season("winter", true)
		Yard.hour = HOUR[when]
		await secs(0.4)
		for k: String in main.args.get("with", ",".join(WITH.keys())).split(","):
			for f: String in str(main.args.get("far", "8")).split(","):
				await before(k, float(f))
				tap(KEY_Q)
				await step(4)
				for i: String in str(main.args.get("i", WITH[k][2])).split(","):
					Points.pick = int(i)
					await step(24)
					await pic("%s_%s_%s_%s" % [when, k, f, i])
					say("%s %s %s: held by %s, to %s" % [when, k, f, Builder.label(k), Points.goes])
				if main.args.has("run"):
					tap(KEY_Q)
					for n in 14:
						await pic("run_%s_%02d" % [k, n])
						await step(1)
