#!/bin/sh
# So that many builders at once do not fill the computer: whoever wants to run the game or Blender takes one of a few places, and waits while memory is short.
#   . tools/gate.sh ; gate <how many places> ; ... ; the place is given back when the script ends.          GATE=0 goes by (one's own risk)
# The places are folders with the owner's process id in them; one whose owner is gone, or older than a quarter of an hour, is free again.
GATE_AT="${LOCALAPPDATA:-/tmp}/Temp/skargard_places"
_gate_drop() { [ -n "$_GATE" ] && rm -rf "$_GATE"; _GATE=; }
_mem() { awk '/MemFree/ {m=$2} /SwapFree/ {s=$2} END {print int(m/1024), int(s/1024)}' /proc/meminfo; }      # megabytes free: of memory, of the page file
gate() {
  [ "$GATE" = 0 ] && return 0
  mkdir -p "$GATE_AT" 2>/dev/null
  _t=0
  while [ $_t -lt ${GATE_WAIT:-900} ]; do
    set -- "$1" $(_mem)
    if [ "$2" -gt 2500 ] && [ "$3" -gt 4000 ] || [ $_t -gt 600 ]; then
      i=1
      while [ $i -le "$1" ]; do
        q="$GATE_AT/$i"
        if [ -d "$q" ]; then
          p=$(cat "$q/pid" 2>/dev/null)
          [ -n "$p" ] && ! kill -0 "$p" 2>/dev/null && rm -rf "$q"
          [ -n "$(find "$q" -maxdepth 0 -mmin +15 2>/dev/null)" ] && rm -rf "$q"
        fi
        if mkdir "$q" 2>/dev/null; then
          echo $$ > "$q/pid"; _GATE="$q"; trap _gate_drop EXIT INT TERM
          [ $_t -gt 20 ] && echo "GATE: waited $_t s for a place" >&2
          return 0
        fi
        i=$((i + 1))
      done
    fi
    sleep 2; _t=$((_t + 2))
  done
  echo "GATE: no place in $_t s; going on" >&2
}
