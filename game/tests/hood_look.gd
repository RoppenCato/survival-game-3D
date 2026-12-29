extends Sheet
## His hood that lies down (Robin, 2026-12-29: "The wool hood you get should be more discreet and basic. And be down so you can see his head/hair"): over each coat and under each cloak, standing, looking
## about, running, striking, sitting, seen from behind, aside, before, and as Robin sees him.
##   GODOT="--fixed-fps 60" T=170 W=700 H=700 sh tools/run.sh bot=hood_look most=160 out=C:/folder [only=coats,cloaks,moves,blows,game] [hood=woolHood] [tag=_old]
## One sheet a set: a row for each coat or cloak, a column for each side.

const FROM := {"back": [PI, 1.35, 0.35], "slant": [2.4, 1.35, 0.55], "side": [-1.57, 1.35, 0.15], "front": [0.45, 1.35, 0.2]}
const COATS := ["", "tunic", "wolfTunic", "paddedCoat", "lamellarCoat", "mailShirt", "mailCoat", "jarlCoat", "reindeerCoat", "trollCoat"]
const CLOAKS := ["wolfCloak", "bearCape", "woolCloak", "jarlCloak"]

var hood: Variant

func dress(w: Dictionary) -> void:
	Play.S.gear.merge({"tunic": "tunic", "trousers": "trousers", "shoes": "shoes", "hood": hood, "cloak": null, "quiver": null, "shield": null, "hands": null}.merged(w, true), true)
	Play.wear()
	ticks(30)

## His upper half from one side, cut square.
func shot(side: String) -> Image:
	var a: Array = FROM[side]
	eye = [a[0], a[1], 1.42 + a[2] * 0.6, 1.42]
	lens = 34.0
	ticks(2)
	return await picture()

func rows_(name_: String, all: Array, wide := 360) -> void:
	var o := Image.create_empty(wide * FROM.size(), wide * all.size(), false, Image.FORMAT_RGB8)
	for r in all.size():
		(all[r] as Callable).call()
		var c := 0
		for side: String in FROM:
			var m := await shot(side)
			m.convert(Image.FORMAT_RGB8)
			m.resize(wide, wide, Image.INTERPOLATE_LANCZOS)
			o.blit_rect(m, Rect2i(0, 0, wide, wide), Vector2i(c * wide, r * wide))
			c += 1
	o.save_png("%s/hood_%s%s.png" % [out, name_, main.args.get("tag", "")])
	eye = null

func play() -> void:
	var h: Hero = main.hero
	h.one = {}
	h.fixed = null
	main.hud.visible = false
	hood = main.args.get("hood", "woolHood") if main.args.get("hood", "") != "none" else null
	Sky3.to(11.0)
	Play.S.hand = Play.S.slots.find(null)
	set_at(h.p.x, h.p.z, 0.6)
	if on("coats"):
		await rows_("coats1", COATS.slice(0, 5).map(func(c: String) -> Callable: return func() -> void: dress({"tunic": c if c else null})))
		await rows_("coats2", COATS.slice(5).map(func(c: String) -> Callable: return func() -> void: dress({"tunic": c})))
	if on("cloaks"): await rows_("cloaks", CLOAKS.map(func(c: String) -> Callable: return func() -> void: dress({"cloak": c, "tunic": "mailShirt" if c == "jarlCloak" else "tunic"})))
	if on("moves"):
		dress({})
		var L: Array = []
		for w: String in ["run", "sprint"]:
			L.append(func() -> void:
				hold("w")
				if w == "sprint": hold("shift")
				ticks(70))
		await rows_("runs", L)
		hold("w", 0.0)
		hold("shift", 0.0)
		ticks(40)
		var at := h.p
		var acts: Array = []
		for f: Dictionary in [{"clip": "sit"}, {"clip": "row", "rate": 0.5}]:
			acts.append(func() -> void:
				h.fixed = {"x": at.x, "y": at.y, "z": at.z, "yaw": 0.6}.merged(f)
				ticks(60))
		await rows_("acts", acts)
		h.fixed = null
		ticks(20)
	if on("blows"):      # his arms high and across him: the cape goes with his shoulders
		dress({})
		Play.S.slots[1] = {"it": "plainSword", "n": 1}
		Play.S.hand = 1
		Play.wear()
		ticks(30)
		await rows_("blows", [10, 9, 9, 9].map(func(n: int) -> Callable: return func() -> void:
			if n == 10:
				Fight.press(true)
				ticks(1)
				Fight.press(false)
			ticks(n)))
		ticks(60)
	if on("game"):
		eye = null
		main.free_eye = false
		main.view.pitch = 0.12
		dress({})
		ticks(60)
		(await picture()).save_png("%s/hood_game%s.png" % [out, main.args.get("tag", "")])
