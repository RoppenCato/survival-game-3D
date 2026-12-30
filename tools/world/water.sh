#!/bin/sh
# Lays a water in game/data/<water>/ out of its script (docs/state/waters.md):  sh tools/world/water.sh south [C:/folder/picture]     <water>_lay.py if there is one, else <water>.py
cd "$(dirname "$0")/../.." || exit 1
. tools/gate.sh; gate 2
f=tools/world/$1_lay.py; [ -f "$f" ] || f=tools/world/$1.py
[ -f "$f" ] || { echo "there is no $f"; exit 1; }
w=$1; shift; python "$f" "$@" && { [ ! -f "game/data/$w/home.json.gz" ] || { python tools/world/rivers.py "$w" && python tools/world/heights.py "$w"; }; }
