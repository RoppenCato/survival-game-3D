#!/bin/sh
# For Angus, GD, in the main folder: as bring.sh, but a whole round comes to `main` as ONE commit. For rounds in which houses were baked again and again: every bake is some hundred megabytes,
# and only the last of them belongs on GitHub. All the steps stay on `trunk`, on this computer.   sh tools/bring_one.sh <file with the message> [the commit on trunk that was tested, when trunk has gone on since]
cd "$(dirname "$0")/.." || exit 1
[ "$(git rev-parse --abbrev-ref HEAD)" = main ] || { echo "BRING: only from main"; exit 1; }
[ -f "$1" ] || { echo "BRING: a file with the message, please"; exit 1; }
[ -z "$(git status --porcelain --untracked-files=no)" ] || { echo "BRING: commit first"; git status --short | head; exit 1; }
old=$(git rev-parse --verify "${2:-refs/heads/trunk}^{commit}") || exit 1
git merge-base --is-ancestor "$old" refs/heads/trunk || { echo "BRING: that commit is not on trunk"; exit 1; }
git merge-base --is-ancestor main "$old" || { echo "BRING: main has what trunk has not; land that first"; exit 1; }
one=$(git commit-tree "$old^{tree}" -p main -F "$1") || exit 1
git merge --ff-only "$one" 2>&1 | tail -1
sh tools/check.sh || { echo "BRING: not brought further: main stands on it here, nothing is pushed"; exit 1; }
# trunk knows main's commit from now on; whoever landed meanwhile is kept
for i in 1 2 3 4 5; do
  now=$(git rev-parse refs/heads/trunk)
  tree="$now^{tree}"      # what was tested is all in it already, and what others landed since; merging the two would meet the same changes twice
  both=$(git commit-tree "$tree" -p "$now" -p "$one" -m "main's one commit of the round, known on trunk")
  git update-ref refs/heads/trunk "$both" "$now" 2>/dev/null && { git push -q origin main && echo "BRING: pushed $(git log --oneline -1)"; exit 0; }
done; echo "BRING: trunk kept moving; run again"; exit 1
