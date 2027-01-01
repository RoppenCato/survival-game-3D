#!/bin/sh
# All the villages' houses built anew out of the player's own pieces, as they are today, and set down in the world:  sh tools/world/homes.sh [long1,house1]     (a quarter of an hour for all of them, three bakers side by side; docs/state/world.md, "The villages' houses")
cd "$(dirname "$0")/../.." || exit 1
o=$(mktemp -d); w=$(cygpath -m "$o" 2>/dev/null || echo "$o")
bake() { L=900 T=3600 sh tools/run.sh ground=build bot=homes_make view=none out="$w" most=3500 "$@" 2>&1 | grep -v "no room for beam"; }
if [ -n "$1" ]; then GODOT="--fixed-fps 60" W=480 H=270 bake bake=write only="$1" | tee "$o/said.txt"      # some: the others go on using the sheets there are
else
  GODOT="--fixed-fps 60" W=480 H=270 bake bake=sheets | grep "sheets\|!!\|ERR"      # every roof drawn from above, in the one order all three then use (this needs the card)
  GODOT="--headless --fixed-fps 60" bake bake=write part=a only=long2,turf1,store3,long4,broad2,gable2,cot2,hut1,byre2t,boathouse1t,hall1 > "$o/a.txt" &      # what is under sod shares most of its pieces
  GODOT="--headless --fixed-fps 60" bake bake=write part=b only=house1,store1,byre1,veranda1,lean1,veranda2,house2,store4,store5,store6,byre2,smithy1,boathouse1,long3,farm2,gable4,fish1,fish2 > "$o/b.txt" &
  GODOT="--headless --fixed-fps 60" bake bake=write part=c only=long1,store2,loft1,cross1,veranda3,inn1,farm1,farm3,broad1,broad3,gable1,gable3,cot1,cot3 > "$o/c.txt" &      # and these have clay
  wait; grep -h "!!\|ERR\|BOT" "$o"/[abc].txt
  LIGHT=1 GODOT="--headless" bake bake=join | tee "$o/said.txt"      # a house left out of the three lists above is named here
fi
grep -q "^\[.*written:" "$o/said.txt" || { echo "HOMES: nothing written, the world is as it was"; exit 1; }
python tools/world/homes.py shapes && sh tools/world/world.sh      # the last lays Robin's own world anew: only with FIRST=yes before the command
