#!/bin/sh
# The same eye in both versions, side by side:  tools/both.sh <out dir> <clock> name:x,y,z,yaw,pitch ...
cd "$(dirname "$0")/.."; O=$1; C=$2; shift 2; mkdir -p "$O"; J=""; F=""
for q in "$@"; do n=${q%%:*}; v=${q#*:}; J="$J['$n',$v],"; F="$F$q;"; [ -z "$A" ] && A=$(echo $v | awk -F, '{print $1","$3}'); done
( echo "const EYES=[$J];"; cat tools/export/look.js ) > "$O/look_run.js"
[ -n "$NOWEB" ] || W=1600 H=900 T=80 node tools/export/page.js "$O" "$O/look_run.js" "at=$A&clock=$C&hud=0" &
sh tools/run.sh "looks=$F" "out=$O" clock=$C; wait
for q in "$@"; do n=${q%%:*}; python -I - "$O" "$n" <<'P'
import sys,os
from PIL import Image
o,n=sys.argv[1:]; a,b=[Image.open(f'{o}/{n}_{k}.png').convert('RGB') for k in('web','godot')]
w=Image.new('RGB',(a.width,a.height+b.height)); w.paste(a,(0,0)); w.paste(b,(0,a.height)); w.save(f'{o}/{n}.png')
P
done
