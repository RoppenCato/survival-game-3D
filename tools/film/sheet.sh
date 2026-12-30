#!/bin/sh
# Twelve pictures out of a piece of film on one sheet:  sh tools/film/sheet.sh C:/folder shot...
o=$1; shift; for s in "$@"; do
  a=$(grep -a "FILM: from" "$o/$s.txt" | sed 's/.*from //'); b=$(grep -a "FILM: to" "$o/$s.txt" | sed 's/.*to //'); [ -z "$b" ] && continue
  n=$(awk "BEGIN{print 11.99/($b-$a)}"); ffmpeg -hide_banner -loglevel error -y -ss "$a" -to "$b" -i "$o/$s.avi" -vf "fps=$n,scale=640:-1,tile=4x3" -frames:v 1 "$o/$s.jpg"; echo "$s: $a to $b"; done
