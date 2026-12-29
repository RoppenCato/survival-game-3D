#!/bin/sh
# The maps of what he can stand on (game/src/tops.gd), made from the shapes: after a shape in Tops.KINDS has changed or come new.  sh tools/world/tops.sh [folder for pictures]
# (A shape without a map, or changed since, gets one as he comes near: some 20 ms each. This saves him that.)
L=300 T=170 sh "$(dirname "$0")/../run.sh" bot=tops_make ${1:+out="$1"}
