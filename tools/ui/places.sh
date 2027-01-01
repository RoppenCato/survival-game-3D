#!/bin/sh
# The pictures of the book's places (game/ui/place/<place>.webp, 888 by 524), cut out of the game's own map in every water. After the land or a village has been changed:  sh tools/ui/places.sh [home south north]
# Of a home water made out of a number (docs/generated-home.md), into its own folder:  sh tools/ui/places.sh world=7
# Then import once (not for those) (engine/Godot_v4.8-stable_win64_console.exe --path game --headless --import).
cd "$(dirname "$0")/../.." || exit 1
O=$(pwd -W 2>/dev/null || pwd)/game/ui/place; mkdir -p "$O"
for w in ${*:-home south north}; do
  a="water=$w"; [ "$w" = home ] && a=
  case "$w" in world=*) a=$w; O=$(pwd -W 2>/dev/null || pwd)/game/data/home${w#world=}/place; mkdir -p "$O";; esac
  T=200 L=200 W=900 H=540 sh tools/run.sh bot=places_cut $a out="$O" most=60 | grep '^\[\|BOT\|ERROR\|!!'
done
