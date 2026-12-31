extends Bot
## A game saved in Steinborg's castle before it was built anew opens within its gate, once; one saved there since opens where he stood:   T=90 sh tools/run.sh water=south bot=castle_saved most=80 out=C:/folder

static var leg := 0
static var was := Vector3.ZERO

func play() -> void:
	leg += 1
	if leg == 1:
		Play.trial = true
		DirAccess.make_dir_recursive_absolute(Play.folder())
		await until(func(): return not h().one.get("root", false), 20.0)
		h().one = {}
		h().fixed = null
		Play.S.seen.erase("newcastle")
		await _save_at(Vector3(6.0, 76.0, 32.0))          # in the hall's old yard: the keep stands there now
	elif leg == 2:
		await secs(1.0)
		want(Vector2(h().p.x - 34.5, h().p.z - 46.5).length() < 2.0, "the old game opens within the gate: %s" % h().p.snappedf(0.1))
		want(absf(h().p.y - Land.height(h().p.x, h().p.z)) < 0.4, "on the ground")
		want(await go(28.0, 56.2, 0.8, 8.0), "and he goes on into the yard")
		await _save_at(Vector3(-2.9, Land.height(-2.9, 40.0), 40.0))
	else:
		await secs(1.0)
		want(h().p.distance_to(was) < 1.5, "the next one where he stood: %s" % h().p.snappedf(0.1))

func _save_at(p: Vector3) -> void:
	h().p = p
	h().drawn = p.y
	h().v = Vector3.ZERO
	Play.S.p = [p.x, p.y, p.z, 0.0]
	was = p
	Play.save()
	Play.S.p = [p.x, p.y, p.z, 0.0]
	main.load_game(Play.slot)
