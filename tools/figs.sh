#!/bin/sh
# Sheets of pictures of any figure doing any movement, in the game's own light and line (game/src/lookfig.gd says what can be asked):
#   sh tools/figs.sh figs="wolf run; bear attack; man walk; woman idle" out=C:/folder n=8 views=side,front,eye
#   sh tools/figs.sh figs=list            every figure and its movements
cd "$(dirname "$0")/.." || exit 1
GODOT="--fixed-fps 60 res://lookfig.tscn" L=${L:-200} sh tools/run.sh "$@"
