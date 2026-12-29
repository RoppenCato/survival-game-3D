#!/bin/sh
# Every script of the game read by Godot once: prints what does not parse, and ends with 1 if anything does not.  sh tools/check.sh
cd "$(dirname "$0")/.." || exit 1
G=engine/Godot_v4.8-stable_win64_console.exe; [ -f "$G" ] || G="C:/dev/SG 3D/$G"
. tools/gate.sh; LIGHT=1; gate 6; renice -n 15 $$ >/dev/null 2>&1
O=$(timeout 100 "$G" --path game --headless --import 2>&1 | grep -A3 -E 'SCRIPT ERROR|Parse Error|SHADER ERROR|Failed to load script|Could not (find|resolve)' | awk '!s[$0]++' | head -60)
P=$(timeout 60 "$G" --path game --headless --script res://src/parse.gd 2>&1 | grep -A3 -E 'SCRIPT ERROR|Parse Error|Compile Error|does not parse' | awk '!s[$0]++' | head -60)
if [ -n "$O$P" ]; then echo "$O"; echo "$P"; echo "CHECK: faults"; exit 1; fi
echo "CHECK: every script parses"
