#!/bin/sh
# One piece of the film:   sh tools/film/shot.sh beach C:/folder [w=1920 h=1080] [arguments for the game: hour=, water=, ground= ...]
# Godot's movie writer draws every frame at its own pace and lays the sound beside it; nothing is heard and no window is in the way.
here=$(cd "$(dirname "$0")/.." && pwd); s=$1; out=$2; shift 2; mkdir -p "$out"
# the size of the film is the project's own, so it is said over that for as long as filming goes on (tools/film/done.sh takes it away; never in git)
printf '[display]\nwindow/size/viewport_width=%s\nwindow/size/viewport_height=%s\n[editor]\nmovie_writer/mjpeg_quality=0.96\n' ${W:-1920} ${H:-1080} > "$here/../game/override.cfg"
AS=${AS:-$s}; rm -f "$out/$AS.avi"
W=${W:-1920} H=${H:-1080} T=${T:-500} L=400 GODOT="--fixed-fps 60 --audio-driver Dummy --write-movie $out/$AS.avi $GODOT" sh "$here/run.sh" bot=${BOT:-film} film=1 only=$s out="$out" most=${T:-480} "$@" > "$out/$AS.txt" 2>&1
grep -E "FILM|!!|SCRIPT ERROR|^BOT" "$out/$AS.txt" | cut -c1-220; ls -la "$out/$AS.avi" 2>/dev/null | awk '{print $5}'
