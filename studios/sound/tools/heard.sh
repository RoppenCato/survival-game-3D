#!/bin/sh
# Every scene of game/tests/heard.gd in eight goes of under two minutes, then the table:   sh studios/sound/tools/heard.sh C:/folder
# Silent; the last lines are the faults. Run it in the background: about eleven minutes, more when others test too.
here="$(cd "$(dirname "$0")/../../.." && pwd -W 2>/dev/null || pwd)"
out="${1:-$here/studios/sound/work/heard}"
mkdir -p "$out"; rm -f "$out"/heard_*.json; cd "$here"
for part in shore,wood,tree,boar,bow swim,build,fire,house,village rowing,sailing,storm,start cavern,rite,wolves trunk,farm,snow frozen,shadow critters,places layers; do
	N=90 MOST=110 T=140 sh tools/play.sh heard "$part" "$out"
done
python studios/sound/tools/heard.py "$out" "$out/heard.txt"
