extends "res://tests/fight_test.gd"
## Armour as points (Robin, 2026-12-30: "It should be armor numbers"), and that he is as hard to hurt in every set as he was when a thing worn took a share of a blow:
##   sh tools/run.sh bot=armour_test [only=sets,men,card out=C:/folder]      The numbers are for docs/state/arms.md.

## What each set kept off a blow, of 100, until 2026-12-30; and how many blows of 9, 16, 24, 28 and 40 he stood in it.
const WAS := {"rags": 0, "leather": 25, "wolf": 44, "bear": 51, "padded": 45, "plates": 49, "mail": 50, "long": 59, "jarl": 64, "north": 42, "troll": 56}
const MIXED := {"a leather tunic alone": [["tunic"], 12], "wolf-skin, bare head and shoulders": [["wolfTunic", "trousers", "shoes"], 31], "the bear cape over a mail shirt": [["mailShirt", "boundLegs", "highBoots", "nasalHelm", "bracers", "bearCape"], 64],
	"the best of everything": [["jarlCoat", "boundLegs", "highBoots", "jarlHelm", "bracers", "bearCape"], 72]}
const BLOWS := [9.0, 16.0, 24.0, 28.0, 40.0]

func play() -> void:
	Fight.start()
	Beasts.tick(0.0)
	Arena.O.wear = "rags"
	Arena.O.arms = ["woodSword"]
	Arena.start()
	for p: String in String(main.args.get("only", "sets,men")).split(","):
		say("== " + p)
		await call("_" + p)

## Struck by a man again and again until the next would fell him (he is not let die: that would wake him at home), no shield up; a blow his helm turned is not counted.
func _stands(d: float) -> int:
	var b := Beasts.make("axeman", main.hero.p.x, main.hero.p.z + 1.2, {"once": true, "dummy": true})
	Play.S.hp = 100.0
	var n := 0
	var most := 0.0
	for i in 400:
		var was: float = Play.S.hp
		if most > 0.0 and was <= most + 0.001: break
		if d * (1.0 - Garb.worn()) >= was: break
		main.hero.one = {}
		main.hero.dash = {}
		main.hero.down = false
		Fight.struck(d, b, {})
		var took: float = was - Play.S.hp
		if Garb.helm_on() and took < d * (1.0 - Garb.worn()) * 0.6:      # it slid off the helm
			Play.S.hp = was
			continue
		most = maxf(most, took)
		n += 1
	Beasts.gone(b)
	Play.S.hp = 100.0
	return n + 1

func _sets() -> void:
	row(["Worn", "armour", "off a blow", "it was"] + BLOWS)
	var all := {}
	for w: String in WAS: all[w] = [Arena.WEAR[w], WAS[w]]
	for w: String in MIXED:
		var on := {}
		for k: String in MIXED[w][0]: on[Play.ITEM[k].gear] = k
		all[w] = [on, MIXED[w][1]]
	for w: String in all:
		he(["woodSword"], "rags", false)
		for g: String in UiBag.SIDES: Play.S.gear.erase(g)
		Play.S.gear.merge(all[w][0], true)
		var off := Garb.worn() * 100.0
		row([w, Garb.armour(), "%.1f" % off, all[w][1]] + BLOWS.map(func(d: float) -> int: return _stands(d)))
		if WAS.has(w): want(absf(off - all[w][1]) < 1.0, "%s keeps off what it did: %.1f, it was %d" % [w, off, all[w][1]])

## What the clothes of the men took off a blow until then, by name and way of dressing; and how many blows of the hero's fell one of them, then and now.
const MEN_WERE := {"guard": [0.210, 0.165, 0.220], "spearguard": [0.230, 0.215], "housecarl": [0.265, 0.280], "jarl": [0.320], "raider": [0.155, 0.180, 0.095, 0.065], "reaver": [0.250, 0.230], "captain": [0.280], "bowman": [0.080],
	"northman": [0.200, 0.190], "trollvin": [0.215, 0.245], "fellow": [0.060, 0.145, 0.070], "fellow2": [0.210, 0.235], "fellow3": [0.250, 0.245]}

func _men() -> void:
	row(["Men", "off a blow", "it was", "blows of 10, 13, 16 and 20 for 70 health", "it was"])
	for n: String in Garb.MEN: for i in Garb.MEN[n].size():
		var now: float = Garb.dressed(Garb.MEN[n][i], 0, "head_m1").mail
		var was: float = MEN_WERE[n][i]
		var falls := func(m: float) -> String: return "/".join([10.0, 13.0, 16.0, 20.0].map(func(d: float) -> String: return str(ceili(70.0 / (d * (1.0 - m))))))
		row(["%s %d" % [n, i], "%.1f" % (now * 100.0), "%.1f" % (was * 100.0), falls.call(now), falls.call(was)])
		want(absf((1.0 - now) / (1.0 - was) - 1.0) < 0.05, "%s %d is as hard to fell as he was, within one part in twenty" % [n, i])

func shot(n: String) -> void:
	for i in 30:
		main.step(1.0 / 60.0)
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, n])

func gear(page := "Gear") -> void:
	UI.shut(true)
	for i in 40: main.step(1.0 / 60.0)
	UI.open("bag")
	var B: UiBag = UI.it.panels.bag
	B.page = page
	B._lay_out()
	B._show_making()
	B.refresh()

## The card of a coat he has beside the one he wears, the sheet beside him, and the page of numbers in the older way of laying it out.
func _card() -> void:
	main.hud.visible = true
	he(["ironSword"], "leather", true)
	Arena.clear()
	for k: String in ["wolfTunic", "mailShirt", "ironCap", "bearCape"]: Play.give(k, 1, true)
	gear()
	await shot("sheet_leather")
	var B: UiBag = UI.it.panels.bag
	for k: String in ["wolfTunic", "mailShirt", "ironCap", "bearCape"]:
		for i in Play.S.slots.size(): if Play.S.slots[i] and Play.S.slots[i].it == k: B.over = {"k": "bag", "i": i}
		await shot("card_" + k)
	he(["ironSword"], "jarl", true)
	gear()
	await shot("sheet_jarl")
	he(["ironSword"], "rags", true)
	gear()
	await shot("sheet_rags")
	UI.shut(true)
	var way: String = UI.choices.bags
	UI.choices.bags = "left"
	he(["ironSword"], "mail", true)
	gear("Stats")
	await shot("stats_mail")
	UI.shut(true)
	UI.choices.bags = way
