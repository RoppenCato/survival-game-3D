#!/bin/sh
# The mended steading anew out of the browser version:  sh tools/export/steading.sh
cd "$(dirname "$0")/../.." || exit 1
R="$(pwd -W 2>/dev/null || pwd)"
G=engine/Godot_v4.8-stable_win64_console.exe; [ -f "$G" ] || G="C:/dev/SG 3D/$G"
[ -f build/x3.html ] || node tools/export/build.js build/x3.html >/dev/null 2>&1
PAGE="$R/build/x3.html" T=50 node tools/export/page.js build/raw/steading tools/export/steading.js "at=0,0&clock=11" | tail -3 | cut -c1-900
"$G" --path game --headless --script "$R/tools/export/steading.gd" -- "$R/build/raw/steading" 2>&1 | grep "steading:\|ERROR"
