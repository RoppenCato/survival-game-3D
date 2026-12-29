class_name UiRuneFlap
extends UiFlap
## The flap "Runes" of the Tab screen. The frame is Keith's (ui/flap.gd, ui/bag.gd); what is on it is Ron's.
## Until FILLED is true a press on the flap opens the older board of the runes (ui/runes.gd) instead.

const FILLED := false

static func there() -> bool: return not Runes.list().is_empty()
