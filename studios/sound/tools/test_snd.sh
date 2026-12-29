#!/bin/sh
# Every named sound, the beds, the crossfades and the pieces that come and go, with no sound driver (nothing can be heard):
#   sh studios/sound/tools/test_snd.sh            its six parts side by side      PART=quiet sh ... one of them (names, places, quiet, menu, often, raid)
#   sh studios/sound/tools/test_snd.sh test_loop.gd      another script
cd "$(dirname "$0")/../../.." || exit 1
# (not the _console one: that only starts the real one, which then runs on when the time is up)
G=engine/Godot_v4.8-stable_win64.exe; [ -f "$G" ] || G="C:/dev/SG 3D/$G"
T="$PWD/studios/sound/tools/${1:-test_snd.gd}"; T=$(cygpath -m "$T" 2>/dev/null || echo "$T")
one() { PART=$1 timeout "${T2:-200}" "$G" --path game --headless --audio-driver Dummy --script "$T" 2>&1 | grep -v '^$\|RIDs of type\|RID allocations\|_free_rids\|Unreferenced static\|string_name.cpp\|PagedAllocator\|paged_allocator\|Thread object\|wait_to_finish\|core/os/thread\|^Godot Engine' | head -"${L:-120}"; }
if [ -n "$1" ] || [ -n "$PART" ]; then one "$PART"; exit; fi
for p in names places quiet menu often raid; do one $p > "${TMPDIR:-/tmp}/snd_$p.txt" & done; wait
cat "${TMPDIR:-/tmp}/snd_names.txt" "${TMPDIR:-/tmp}/snd_places.txt" "${TMPDIR:-/tmp}/snd_quiet.txt" "${TMPDIR:-/tmp}/snd_menu.txt" "${TMPDIR:-/tmp}/snd_often.txt" "${TMPDIR:-/tmp}/snd_raid.txt"
