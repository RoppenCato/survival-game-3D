#!/bin/sh
# Plays a home water made out of a number (docs/generated-home.md) as far as scripts can: whether its land, doors, beds, lakes and ways hold, and chapters 0 and 1 part by part, without a picture and so three times as fast.
#   sh tools/world/try.sh 7 C:/folder [part ...]       four parts at a time (N=); what each said is in <folder>/7/<part>.txt, and at the end one line for each that found something.      7 = 0: the world that has always stood
n=$1; O=$2/$n; shift 2; mkdir -p "$O"; cd "$(dirname "$0")/../.." || exit 1
export LIGHT=1 GATE_WAIT=2400 GODOT="--headless --fixed-fps 60"; W="world=$n"; [ "$n" = 0 ] && W=
what=${*:-"words world footing lakes climb village_ways heights_test charts shore house boar deer night row village back cave blot home altar arnor ice made mountain pines isles old pack ship"}
one() {
  p=$1; T=420
  case $p in words) a="bot=worlds_test";; world|footing|lakes|climb|village_ways|heights_test|charts) a="bot=$p most=400";; shore|house|boar|deer|night|row) a="bot=play0 only=$p most=300";; *) a="bot=play1 only=$p most=300";; esac
  T=$T L=300 nice -n 10 sh tools/run.sh $a $W out="$O" > "$O/$p.txt" 2>&1 < /dev/null
  f=$(grep -c '!!\|SCRIPT ERROR' "$O/$p.txt"); grep -q '^BOT' "$O/$p.txt" || f="$f, and it fell over"
  [ "$f" = 0 ] && echo "$p ok" >> "$O/sum" || { echo "$p: $f"; grep '!!\|SCRIPT ERROR' "$O/$p.txt" | cut -c1-220 | head -${E:-5}; } >> "$O/sum"
}
: > "$O/sum"; : > "$O/left"; for p in $what; do echo $p >> "$O/left"; done
hand() { while :; do until mkdir "$O/lock" 2>/dev/null; do sleep 0.1; done; p=$(head -n 1 "$O/left"); sed -i 1d "$O/left"; rmdir "$O/lock"; [ -n "$p" ] || return; one $p; done; }
i=0; while [ $i -lt ${N:-4} ]; do hand & i=$((i+1)); sleep 0.3; done; wait
echo "== world $n: $(grep -c ' ok$' "$O/sum") of $(echo $what | wc -w) without a fault"; grep -v ' ok$' "$O/sum"
