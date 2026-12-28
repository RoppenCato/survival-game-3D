#!/bin/sh
# Sets every thing of home water on its ground (game/tests/settle.gd), after pack_home.js:  sh tools/export/settle.sh ; then  sh tools/run.sh bot=footing  measures it
cd "$(dirname "$0")/../.." || exit 1
L=900 T=110 sh tools/run.sh bot=settle most=100 2>&1 | grep "^\[\|SCRIPT\|ERROR\|BOT"
