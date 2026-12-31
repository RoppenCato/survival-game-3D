#!/bin/sh
# A water itself and a day in every place of it (bot=world), in four shares side by side, without a window; every fault, and a line for each share. Whoever plays meanwhile is not disturbed.
#   sh tools/world4.sh south [C:/folder] [shares]          home by itself with "home"
here=$(cd "$(dirname "$0")" && pwd); w=${1:-south}; out=${2:-${TEMP:-/tmp}/world4}; n=${3:-4}; mkdir -p "$out"
[ "$w" = home ] && at= || at="water=$w"
i=1; while [ $i -le $n ]; do
  LIGHT=1 GODOT="--headless" L=2000 T=${T:-600} nice -n ${NICE:-15} sh "$here/run.sh" $at bot=world share=$i/$n most=$((${T:-600} - 20)) > "$out/$w-$i.txt" 2>&1 &
  i=$((i + 1))
done; wait
i=1; while [ $i -le $n ]; do
  f="$out/$w-$i.txt"; r=$(grep -a '^BOT' "$f" | tail -1)
  echo "$i/$n: ${r:-!! did not come to its end}; $(grep -a -o '[0-9]* of [0-9]* places: .*' "$f")"
  grep -a '!!\|SCRIPT ERROR' "$f" | cut -c1-400
  i=$((i + 1))
done
