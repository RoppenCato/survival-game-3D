#!/bin/sh
# Lays the browser 3D version ready for the scripts here, in build/browser3d of the main folder (not in git, 0.5 GB):  sh tools/export/browser.sh
# It lives on the branch 3d-island of the 2D project (https and on this computer), no longer in that project's folder, which went back to `main` on 2026-12-28 (Clive, GD). This only reads there:
# what the branch holds is taken out of git, and what was never in git (the packed island and models, a few .glb, esbuild) is copied from the folder. Nobody switches the branch over there.
S="C:/dev/SG/Game Developer"; O="C:/dev/SG 3D/build/browser3d"; mkdir -p "$O" || exit 1
git -C "$S" archive 3d-island 3d src dist/island3d.html assets/fonts | tar -x -C "$O" || { echo "BROWSER: the branch 3d-island could not be read"; exit 1; }
for d in data models node_modules; do [ -d "$S/3d/$d" ] && cp -rn "$S/3d/$d" "$O/3d/"; done
for f in dist/island3d.html src/weather.js 3d/src/main.js 3d/tools/build.js 3d/data/sounds.json 3d/data/island.bin 3d/data/models.bin 3d/node_modules/esbuild/package.json; do [ -f "$O/$f" ] || { echo "BROWSER: $f is missing"; bad=1; }; done
[ -z "$bad" ] && echo "BROWSER: ready in $O, $(du -sh "$O" | cut -f1)"
