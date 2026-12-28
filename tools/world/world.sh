#!/bin/sh
# The whole world made anew from assets/world/:  sh tools/world/world.sh     (half a minute)
cd "$(dirname "$0")/../.." || exit 1
python tools/world/make.py && sh tools/export/settle.sh
