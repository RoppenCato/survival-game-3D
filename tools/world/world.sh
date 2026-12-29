#!/bin/sh
# The whole world made anew from assets/world/:  sh tools/world/world.sh     (a minute)
cd "$(dirname "$0")/../.." || exit 1
python tools/world/make.py && { sh tools/export/settle.sh; python tools/world/heights.py home; }
