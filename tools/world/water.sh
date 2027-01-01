#!/bin/sh
# Lays a water in game/data/<water>/ out of its script (docs/state/waters.md):  sh tools/world/water.sh south [C:/folder/picture]     <water>_lay.py if there is one, else <water>.py
cd "$(dirname "$0")/../.." || exit 1
. tools/gate.sh; gate 2
f=tools/world/$1_lay.py; [ -f "$f" ] || f=tools/world/$1.py
[ -f "$f" ] || { echo "there is no $f"; exit 1; }
w=$1; shift; was=$(mktemp); d="game/data/$w/home.json.gz"      # as it is played, what stands where it stood keeps its number (keep.py): main's, for his saves know no other; a trial laid before this one, or a branch's own, has given numbers nobody has
git show "main:$d" > "$was" 2>/dev/null || git show "HEAD:$d" > "$was" 2>/dev/null || cp "$d" "$was" 2>/dev/null || : > "$was"
python "$f" "$@" && { [ ! -f "game/data/$w/home.json.gz" ] || { python tools/world/rivers.py "$w" && python tools/world/heights.py "$w" && { [ ! -s "$was" ] || python tools/world/keep.py "$w" "$was"; python tools/world/wayside.py "$w"; }; }; }      # (wayside.py: who is met in the wild, by where everything else stands)
e=$?; rm -f "$was"; exit $e
