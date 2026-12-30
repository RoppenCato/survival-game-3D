extends RaidBot
## The numbers of his blows in the thick of a raid, his fellows beside him (src/ui/numbers.gd):
##   GODOT="--fixed-fps 60" W=3440 H=1440 sh tools/run.sh ground=raid place=skarvik hour=17 crew=5 bot=numbers_raid out=C:/folder most=150
## Only what he does himself is told, never what his fellows do; and none lies on a sign over a head for more than a moment.

func play() -> void:
	await secs(1.0)
	await go(g.x - 6.0, g.y + 22.0, 1.0)
	Play.S.slots[0] = {"it": "ironSword", "n": 1}
	await hand("ironSword")
	Fight.stat.dealt = 0.0
	var told := 0.0
	var n := 0
	var over := 0
	var all := 0
	var shots := 0
	var hp := {}
	var t := 0.0
	while t < 26.0:
		Play.S.hp = 100.0
		Play.S.st = 100.0
		var L := Beasts.list.filter(func(b: Foe) -> bool: return b.alive and b.K.has("man") and b.team == 0 and b.K.get("foe", false))
		L.sort_custom(func(a: Foe, b: Foe) -> bool: return a.d < b.d)
		if L.size():
			var b: Foe = L[0]
			look(b.p.x, b.p.z)
			if b.d > 1.9: key(KEY_W)
			else:
				key(KEY_W, false)
				button(MOUSE_BUTTON_LEFT, true)
				await step(2)
				button(MOUSE_BUTTON_LEFT, false)
		for i in 14:
			await step()
			t += F
			await get_tree().process_frame
			for q: Dictionary in UiNumbers.list:
				if q.has("told"): continue
				q.told = true
				told += q.v
				n += 1
			for q: Dictionary in UiNumbers.shown:
				all += 1
				if UiSides.shown.any(func(s: Dictionary) -> bool: return (s.r as Rect2).grow(-3.0).intersects(q.r) or s.has("text") and (s.text as Rect2).grow(-3.0).intersects(q.r)): over += 1
		if UiNumbers.shown.size() >= 1 and UiNumbers.list[-1].t < 0.4 and shots < 5:
			shots += 1
			await pic("raid_%d" % shots)
	key(KEY_W, false)
	want(n >= 4, "%d numbers in 26 s, %.0f told, %.0f dealt by his blows" % [n, told, Fight.stat.dealt])
	want(told >= Fight.stat.dealt * 0.98 - 1.0, "all he did is told")
	want(over <= all * 0.1, "%d of %d pictures had one on a sign over a head" % [over, all])
