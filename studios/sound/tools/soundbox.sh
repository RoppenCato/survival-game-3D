#!/bin/sh
# The only way a sound model is started here: one at a time, in its turn among the games (tools/gate.sh), only while there is room for all of it, and gone when the batch is done. Doug, SD's.
#   sh studios/sound/tools/soundbox.sh ask LIST.txt               clips     (ask_soundbox.py; soundbox's server is started for it and ended after)
#   sh studios/sound/tools/soundbox.sh cover title LIST.txt       a song    (cover.py make)
# A model takes 10 to 13 GB. With less memory (NEED, MB) or disk (DISK, MB: the page file grows on it) free it does not start and says so. A batch has 12 minutes; what is there already is not made again, so ask again for the rest.
cd "$(dirname "$0")/../../.." || exit 1
HERE=$(pwd); PORT=17555; what=$1; [ $# -gt 1 ] || { sed -n 3,4p "$0"; exit 1; }; shift
. tools/gate.sh
room() {
  free=$(_mem | cut -d' ' -f1); disk=$(df -m /c | awk 'END { print $4 }')
  [ "${free:-0}" -ge "${NEED:-15000}" ] && [ "${disk:-0}" -ge "${DISK:-25000}" ] && return 0
  echo "SOUNDBOX: not started: $free MB of memory and $disk MB of disk free, it wants ${NEED:-15000} and ${DISK:-25000}"; return 1
}
answers() { curl -s -o /dev/null --max-time 2 "http://127.0.0.1:$PORT/"; }
SERVER=
# What this start brought up: whoever listens at the port (nobody did before), the shell that began it, and any model of ours younger than the start.
end() {
  if [ -n "$SERVER" ]; then
    kill "$SERVER" 2>/dev/null
    powershell -NoProfile -c "
      Get-NetTCPConnection -LocalPort $PORT -State Listen -ErrorAction SilentlyContinue | ForEach-Object { \$o = Get-CimInstance Win32_Process -Filter \"ProcessId=\$(\$_.OwningProcess)\"; if (\$o.CommandLine -like '*server/src/cli.ts*') { taskkill /T /F /PID \$o.ProcessId; taskkill /T /F /PID \$o.ParentProcessId } }
      Get-CimInstance Win32_Process -Filter \"Name like 'audiocpp%'\" | Where-Object { \$_.CreationDate -ge [DateTimeOffset]::FromUnixTimeSeconds($SINCE).LocalDateTime -and \$_.ExecutablePath -like '*worktrees*sound*work*mirli*' } | ForEach-Object { taskkill /T /F /PID \$_.ProcessId }" >/dev/null 2>&1
    SERVER=; sleep 1; answers && echo "SOUNDBOX: something still answers at $PORT: look at it"
  fi
  _gate_drop
}
room || exit 1
gate 1; [ -n "$_GATE" ] || { echo "SOUNDBOX: no place; ask again later"; exit 1; }
trap end EXIT; trap 'exit 1' INT TERM
room || exit 1
export SOUNDBOX_TURN=1
case $what in
ask)
  answers && { echo "SOUNDBOX: a server is running at $PORT already, not started by this: left alone"; exit 1; }
  SINCE=$(date +%s)
  sh studios/sound/work/mirli.sh --port $PORT --no-ui > studios/sound/work/soundbox.log 2>&1 &
  SERVER=$!
  i=0; until answers; do i=$((i + 1)); [ $i -gt 40 ] && { echo "SOUNDBOX: the server did not come up: studios/sound/work/soundbox.log"; exit 1; }; sleep 1; done
  timeout 720 python studios/sound/tools/ask_soundbox.py "$1" ;;
cover) python studios/sound/tools/cover.py make "$@" ;;
*) echo "ask or cover"; exit 1 ;;
esac
