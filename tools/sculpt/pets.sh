#!/bin/sh
# The dogs and the cats out of their scripts (pets.py, cat.py) into the game:   sh tools/sculpt/pets.sh [dog|cat ...]     (then: sh tools/check.sh, which brings them in)
cd "$(dirname "$0")/../.." || exit 1
. tools/gate.sh; gate 5
mkdir -p build/raw
for k in ${@:-dog cat}; do "C:/Program Files/Blender Foundation/Blender 5.2/blender.exe" -b --factory-startup -P tools/sculpt/$(case $k in cat) echo cat;; *) echo pets;; esac).py -- $k build/raw/$k.glb 2>&1 | grep "BODY\|CLIP\|REACH\|FIGURE\|Error\|error\|line " && { [ $k = cat ] && cp build/raw/$k.glb game/models/$k.glb || python tools/sculpt/tread.py build/raw/$k.glb game/models/$k.glb mend; }; done      # the dog's feet are put in a dog's order (tread.py); the cat's are so already
