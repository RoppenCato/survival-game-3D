#!/bin/sh
# The whole world made anew from assets/world/:  sh tools/world/world.sh     (a minute)
cd "$(dirname "$0")/../.." || exit 1
# Robin keeps this world ("since i like it", 2027-01-01) and has houses in it; and made anew it does not come out as it stands (97 things on the big island lay otherwise that day)
[ "$FIRST" = yes ] || { echo "WORLD: this lays Robin's own world anew, and it would not be quite the same. If that is meant: FIRST=yes sh tools/world/world.sh, then look at git diff --stat game/data and try it against a save (bot=old_save)"; exit 1; }
was=$(mktemp); git show HEAD:game/data/home/home.json.gz > "$was" 2>/dev/null      # as the game has it: what stands where it stood keeps its number, or a bush he has taken in his save is another one (keep.py)
python tools/world/make.py && { sh tools/export/settle.sh; python tools/world/heights.py home; [ ! -s "$was" ] || python tools/world/keep.py home "$was"; python tools/world/wayside.py home; }      # who is met in the wild, last: by where everything else stands
e=$?; rm -f "$was"; exit $e
