#!/bin/sh
# Every named sound, the beds and the crossfades, with no sound driver (nothing can be heard):  sh studios/sound/tools/test_snd.sh
cd "$(dirname "$0")/../../.." || exit 1
G=engine/Godot_v4.8-stable_win64_console.exe; [ -f "$G" ] || G="C:/dev/SG 3D/$G"
T="$PWD/studios/sound/tools/${1:-test_snd.gd}"; T=$(cygpath -m "$T" 2>/dev/null || echo "$T")
timeout ${T2:-170} "$G" --path game --headless --audio-driver Dummy --script "$T" 2>&1 | grep -v '^$\|RIDs of type\|_free_rids' | awk '!s[$0]++' | head -${L:-120}
