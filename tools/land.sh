#!/bin/sh
# Brings a worktree's finished work onto the shared branch `trunk`: trunk is merged in, every script is read, and trunk moves on to it.
# Commit first; on a conflict solve it, commit, and run again.  sh tools/land.sh
cd "$(dirname "$0")/.." || exit 1
[ -z "$(git status --porcelain --untracked-files=no)" ] || { echo "LAND: commit first"; git status --short | head; exit 1; }
for i in 1 2 3 4 5; do
  old=$(git rev-parse refs/heads/trunk)
  git merge --no-edit trunk 2>&1 | tail -4; [ -z "$(git ls-files -u)" ] || { echo "LAND: a conflict; solve it, commit, run again"; exit 1; }
  sh tools/check.sh || { echo "LAND: not landed"; exit 1; }
  # never backwards: if the merge above failed for whatever reason, what others have landed would drop off
  git merge-base --is-ancestor "$old" HEAD || { echo "LAND: trunk could not be merged in; not landed"; exit 1; }
  git update-ref refs/heads/trunk HEAD "$old" 2>/dev/null && { echo "LAND: landed $(git log --oneline -1)"; exit 0; }
done; echo "LAND: trunk kept moving; run again"; exit 1
