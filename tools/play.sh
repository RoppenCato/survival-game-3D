#!/bin/sh
# Plays one part and shows only what matters: what it said, and each script error once with where it was:   sh tools/play.sh play0 shore C:/folder [more=...]
b=$1; p=$2; out=$3; shift 3; mkdir -p "$out"
L=2000 T=${T:-85} sh "$(dirname "$0")/run.sh" bot=$b only=$p out="$out" most=${MOST:-60} "$@" > "$out/$p.txt" 2>&1
grep '^\[ *[0-9.]*\] \|^ *\"\|^BOT\|^!!\|^== ' "$out/$p.txt" | awk -v m=${N:-60} '++n <= m || /!!|^BOT/'      # the faults and the verdict are never cut off
grep -A1 'SCRIPT ERROR\|SHADER ERROR' "$out/$p.txt" | grep -v '^--' | awk '!s[$0]++' | head -${E:-12}
