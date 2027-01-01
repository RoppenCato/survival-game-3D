#!/bin/sh
# The whole world made anew from assets/world/:  sh tools/world/world.sh     (a minute)
cd "$(dirname "$0")/../.." || exit 1
was=$(mktemp); git show HEAD:game/data/home/home.json.gz > "$was" 2>/dev/null      # as the game has it: what stands where it stood keeps its number, or a bush he has taken in his save is another one (keep.py)
python tools/world/make.py && { sh tools/export/settle.sh; python tools/world/heights.py home; [ ! -s "$was" ] || python tools/world/keep.py home "$was"; python tools/world/wayside.py home; }      # who is met in the wild, last: by where everything else stands
e=$?; rm -f "$was"; exit $e
