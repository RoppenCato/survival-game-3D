extends Sheet
## What hangs at his belt: every blade worn and drawn, from behind and from the side, standing, running, creeping, in each set of clothes.
##   W=1300 H=1300 T=300 sh tools/run.sh bot=scabbards out=C:/folder [only=worn,drawn,wear,run,two,rules] [arms=plainSword,seax]

const BLADES := ["woodSword", "ironSword", "plainSword", "waveSword", "jarlSword", "seax", "shortSeax"]
const YARD := [60.0, 4.0, -1.4]

func has_(things: Array, hand_ := 0) -> void:
	for i in Play.S.slots.size(): Play.S.slots[i] = null
	for i in things.size(): Play.S.slots[i] = {"it": things[i], "n": 1} if things[i] else null
	Play.S.hand = hand_
	Play.S.away = false
	Play.wear()

func dressed(w: Dictionary, shield := false) -> void:
	for g in ["tunic", "trousers", "shoes", "hood", "cloak", "hands", "shield", "quiver"]: Play.S.gear[g] = w.get(g)
	if shield: Play.S.gear.shield = "shield"
	Play.wear()

func play() -> void:
	ticks(5)
	main.hero.one = {}
	main.hero.fixed = null
	main.hud.visible = false
	lens = 34.0
	cell = 640
	set_at(YARD[0], YARD[1], YARD[2])
	var arms: Array = str(main.args.arms).split(",") if main.args.has("arms") else BLADES
	dressed(Arena.WEAR.leather)
	for how in ["worn", "drawn"]:
		if not on(how): continue
		for a: String in arms:
			has_([a, null], 1 if how == "worn" else 0)
			ticks(30)
			for v in [["behind", [PI, 3.2, 1.35]], ["side", [2.1, 2.4, 1.2, 0.85]]]:
				eye = v[1]
				await strip("%s_%s_%s" % [how, a, v[0]], 1, 2)
	if on("wear"):
		has_([arms[0], null, "stoneAxe"], 1)
		for w: String in Arena.WEAR:
			dressed(Arena.WEAR[w])
			ticks(40)
			for v in [["behind", [PI, 3.2, 1.35]], ["side", [2.1, 2.4, 1.2, 0.85]], ["right", [-2.1, 2.4, 1.2, 0.85]]]:
				eye = v[1]
				await strip("wear_%s_%s" % [w, v[0]], 1, 2)
	if on("run"):
		dressed(Arena.WEAR[str(main.args.get("in", "leather"))])
		for a: String in arms:
			has_([a, null], 1)
			eye = [2.3, 3.0, 1.25, 0.8]
			set_at(YARD[0], YARD[1], YARD[2])
			hold("w")
			ticks(40)
			await strip("run_" + a, 10, 3)
			hold("w", 0.0)
	if on("two"):
		dressed(Arena.WEAR.leather, true)
		for q in [["axe_in_hand", ["stoneAxe", "plainSword"], 0], ["bow_in_hand", ["bow", "plainSword", "flintAxe"], 0], ["sword_in_hand", ["plainSword", "flintAxe"], 0], ["empty", [null, "seax", "raidAxe"], 0], ["axe_only", [null, "flintAxe"], 0]]:
			has_(q[1], q[2])
			ticks(30)
			for v in [["left", [2.1, 2.6, 1.2, 0.85]], ["right", [-2.1, 2.6, 1.2, 0.85]]]:
				eye = v[1]
				await strip("two_%s_%s" % [q[0], v[0]], 1, 2)
	if on("rules"): _rules()

## What is worn follows what he holds, and nothing is worn twice.
func _rules() -> void:
	var h: Hero = main.hero
	var axe: String = Play.ITEM.stoneAxe.model
	dressed(Arena.WEAR.leather)
	for a: String in Hero.SHEATH:
		var m: String = Play.ITEM[a].model
		want(Data.mesh(Hero.SHEATH[a]) != null, "%s has something to be worn in" % a)
		has_([a, null, "stoneAxe"], 0)
		want(h.in_hand.get("R") == m and h.in_hand.get("hip") == Hero.SHEATH[a] and h.in_hand.get("hipR") == axe, "%s in his hand: its scabbard is empty at his left, the axe at his right (%s)" % [a, h.in_hand])
		want(not h.fig.parts.loop.visible, "and no ring for it")
		Play.S.hand = 1
		Play.wear()
		want(not h.in_hand.has("R") and h.in_hand.get("hip") == m + "+" + Hero.SHEATH[a], "%s put away: it is in its scabbard" % a)
		Play.S.hand = 2
		Play.wear()
		want(h.in_hand.get("R") == axe and h.in_hand.get("hip") == m + "+" + Hero.SHEATH[a] and not h.in_hand.has("hipR"), "the axe in his hand: the blade stays in its scabbard, no axe at his belt")
	has_(["woodSword", null], 1)
	want(h.in_hand.get("hip") == Play.ITEM.woodSword.model and h.fig.parts.loop.visible, "the wooden sword hangs in the ring")
	has_([null, "stoneAxe"], 0)
	want(h.in_hand.get("hip") == axe and not h.in_hand.has("hipR"), "an axe alone hangs in the ring at his left")
	has_([null], 0)
	want(not h.in_hand.has("hip") and not h.in_hand.has("hipR") and not h.fig.parts.loop.visible, "nothing to wear, nothing worn")
