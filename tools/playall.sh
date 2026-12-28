#!/bin/sh
# Plays both chapters in their parts, three at a time, each part a game of its own:   sh tools/playall.sh C:/folder [0|1|"part part ..."]
# What each said is in <folder>/<part>.txt, its pictures in <folder>/<part>/; the end of each is printed.
out=$1; which=${2:-"0 1"}; mkdir -p "$out"; here=$(dirname "$0")
c0="shore house boar deer night row"; c1="village back cave blot home altar arnor ice made mountain pines isles old pack ship"
want=$(echo "$which" | sed "s/\b0\b/$c0/; s/\b1\b/$c1/")
one() { p=$1; case " $c0 " in *" $p "*) b=play0;; *) b=play1;; esac; mkdir -p "$out/$p"; L=400 T=120 sh "$here/run.sh" bot=$b only=$p out="$out/$p" most=100 > "$out/$p.txt" 2>&1; echo "$p: $(grep '^BOT' "$out/$p.txt" || echo 'fell over')  $(grep -c 'SCRIPT ERROR' "$out/$p.txt") script errors"; }
n=0; for p in $want; do one $p & n=$((n+1)); [ $((n % ${N:-3})) = 0 ] && wait; done; wait
