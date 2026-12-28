#!/bin/sh
# For Angus, GD, in the main folder: brings `trunk` to `main`, reads every script (which also imports what is new), moves `trunk` on to it and pushes. Commit first.   sh tools/bring.sh
# The tests come after this, never between the merge and the moving of trunk: whoever landed in those minutes fell off it (seven times on 2026-12-28; nothing was lost).
cd "$(dirname "$0")/.." || exit 1
[ "$(git rev-parse --abbrev-ref HEAD)" = main ] || { echo "BRING: only from main"; exit 1; }
[ -z "$(git status --porcelain --untracked-files=no)" ] || { echo "BRING: commit first"; git status --short | head; exit 1; }
for i in 1 2 3 4 5; do
  old=$(git rev-parse refs/heads/trunk)
  git merge --no-edit trunk 2>&1 | tail -1; [ -z "$(git ls-files -u)" ] || { echo "BRING: a conflict; solve it, commit, run again"; exit 1; }
  sh tools/check.sh || { echo "BRING: not brought"; exit 1; }
  git merge-base --is-ancestor "$old" HEAD || { echo "BRING: trunk could not be merged in"; exit 1; }
  git update-ref refs/heads/trunk HEAD "$old" 2>/dev/null && { git push -q origin main && echo "BRING: pushed $(git log --oneline -1)"; exit 0; }
done; echo "BRING: trunk kept moving; run again"; exit 1
