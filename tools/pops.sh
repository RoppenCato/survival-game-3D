# What jumps before his eyes as he runs (game/tests/pops.gd, tools/pops.py): sh tools/pops.sh C:/folder
for q in "start 78,8/-70,-20" "big 440,140/560,200" "sea 130,10/330,70"; do
  set -- "$1" $q; mkdir -p "$1/$2"; W=1720 H=720 L=200 T=400 sh tools/run.sh bot=pops most=390 way=$3 out="$1/$2" 2>&1 | grep "\[\]\|SCRIPT\|!!" &
done; wait
python tools/pops.py "$1/start" "$1/big" "$1/sea"
