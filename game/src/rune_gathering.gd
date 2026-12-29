class_name RuneGathering
extends RefCounted
## What the runes of gathering do (their list, their words and their numbers: Runes.DEF). None of them gives more of what he gathers (Robin, 2026-12-29: "They shouldnt be overpowered and shouldnt affect
## increased gathering"). The Clean Cut is asked for where a beast is cut up (butchery.gd), Bear strength where he goes with something on his shoulders (hero.gd), the Keen Eye by the small map (ui/mini.gd).

## Something is in his hand (Gather.take): a berry quickens his step for a while.
static func picked(k: String) -> void:
	if k != "berry" or not Runes.on("sugar"): return
	var b: Dictionary = Play.S.buffs.get("berries", {"hp": 0, "st": 0, "t": 0.0})
	if not b.has("run"): RuneFx.sound("sugar", Main.it.hero.p, [["rise", 0.6, 1.4]])
	b.run = Runes.num("sugar", "run")
	b.t = maxf(b.t, Runes.num("sugar", "secs"))
	b.long = maxf(b.t, float(b.get("long", 0.0)))
	Play.S.buffs.berries = b

## How much faster he goes.
static func quick() -> float: return 1.0 + float(Play.S.buffs.get("berries", {}).get("run", 0.0))
