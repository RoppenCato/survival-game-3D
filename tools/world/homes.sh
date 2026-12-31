#!/bin/sh
# All the villages' houses built anew out of the player's own pieces, as they are today, and set down in the world:  sh tools/world/homes.sh [long1,house1]     (a quarter of an hour for all of them; docs/state/world.md, "The villages' houses")
cd "$(dirname "$0")/../.." || exit 1
o=$(mktemp -d)
GODOT="--fixed-fps 60" W=480 H=270 L=600 T=3000 sh tools/run.sh ground=build bot=homes_make view=none bake=write out="$o" most=2900 ${1:+only=$1} | grep -v "no room for beam" | tee "$o/said.txt"
grep -q "^\[.*written:" "$o/said.txt" || { echo "HOMES: nothing written, the world is as it was"; exit 1; }
python tools/world/homes.py shapes && sh tools/world/world.sh
