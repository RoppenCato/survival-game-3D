extends Bot
## The building ground (Robin, 2026-12-29): from the start screen onto it, what it is, every piece laid there for nothing, what he did undone, all of it taken away and brought back, and kept between visits
## in a file of its own; and back to the start screen.     sh tools/run.sh bot=yard_test out=C:/folder
## only=look: pictures of the island alone.

static var part := 0
static var had := []
static var painted := []

func play() -> void:
	part += 1
	match part:
		1:
			UI.open("title")
			await secs(1.0)
			await pic("title")
			await press_on("The building ground")
			await secs(6.0)
			say("!! still on the start screen")
		2: await _first()
		3: await _again()

func _first() -> void:
	want(Grounds.on() and Grounds.gratis() and not Play.keep, "the building ground, and no game of his is touched")
	want(main.hands.build, "he comes with the mallet in his hand")
	await secs(1.0)
	await pic("begun")
	main.building(false)
	await _eyes()
	if main.args.get("only") == "look": return

func _again() -> void: pass

## The island from here and there.
func _eyes() -> void:
	var o := Grounds.at
	want(Beasts.list.is_empty(), "no beast is there: %d" % Beasts.list.size())
	for q: Array in [["north", 0.0, 34.0, 0.0, -20.0, 0.2], ["rocks", -28.0, -8.0, -42.0, -34.0, 0.25], ["pond", 30.0, -28.0, 40.0, -48.0, 0.3], ["rough", 40.0, 10.0, 62.0, 6.0, 0.25], ["hill", 6.0, -34.0, -4.0, -62.0, 0.15], ["beach", 0.0, 90.0, 40.0, 110.0, 0.2], ["over", -4.0, -60.0, 10.0, 30.0, 0.35]]:
		await tp(o.x + q[1], o.y + q[2], o.x + q[3], o.y + q[4])
		await secs(0.6)
		await pic("isle_" + q[0], {"pitch": q[5], "dist": 7.0})
